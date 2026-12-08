{
  "format": "factoria.shader/1",
  "engine": "0.47.0",
  "template": "0b7f4d342a4143f73707df86edefce92ea987a30b90b2da31045636eb178eca7",
  "slang": "glsl430",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _150 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _150) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_150 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _57 = fa_mesh_vs_params[11].x > 0.0;\n    bool _65;\n    if (_57)\n    {\n        _65 = p.w > 0.0;\n    }\n    else\n    {\n        _65 = _57;\n    }\n    if (_65)\n    {\n        vec2 _79 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _80 = p;\n        float _83 = p.w;\n        float _94 = p.w;\n        vec2 _95 = (floor(((_80.xy / vec2(_83)) * _79) + vec2(0.5)) / _79) * _94;\n        p.x = _95.x;\n        p.y = _95.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _107;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _107 = uv * p.w;\n    }\n    else\n    {\n        _107 = uv;\n    }\n    return _107;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _230 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _354 = _230.world_pos;\n    fa_world_pos = _354;\n    fa_world_normal = _230.world_normal;\n    fa_world_tangent = _230.world_tangent;\n    fa_vertex_color = _230.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_354, 1.0);\n    vec4 _259 = fa_retro_snap(param_6);\n    vec2 param_7 = _230.uv;\n    vec4 param_8 = _259;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _259;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4964[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8108;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8108 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8108 = uv;\n    }\n    return _8108;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1648 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1655;\n    if (!_1648)\n    {\n        _1655 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1655 = _1648;\n    }\n    bool _1663;\n    if (!_1655)\n    {\n        _1663 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1663 = _1655;\n    }\n    bool _1670;\n    if (!_1663)\n    {\n        _1670 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1670 = _1663;\n    }\n    bool _1677;\n    if (!_1670)\n    {\n        _1677 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1677 = _1670;\n    }\n    if (_1677)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1687 = vec4(world_pos, 1.0);\n    float _1693 = dot(fa_mesh_fs_params[16], _1687);\n    if (!(_1693 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1715 = vec2(dot(fa_mesh_fs_params[14], _1687), dot(fa_mesh_fs_params[15], _1687)) / vec2(_1693);\n    int _1719 = int(fa_mesh_fs_params[18].x);\n    int _1723 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1723) + clamp(int(floor(((_1715.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1723 - 1)) * _1719)) + clamp(int(floor(((_1715.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1719 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1799 = fa_cluster_texel(param);\n    return ivec2(int(_1799.x), int(_1799.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6893 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6896 = fwidth(_6893);\n    bool _6899 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6906;\n    if (!_6899)\n    {\n        _6906 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6906 = _6899;\n    }\n    if (_6906)\n    {\n        fa_rt_slope = min(1.5 * _6896, 0.100000001490116119384765625 * _6893);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6922 = fa_cluster_lookup(param);\n    fa_cl_slot = _6922.x;\n    fa_cl_local = _6922.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8092 = fa_linear_to_srgb(param);\n        c = _8092;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8100 = fa_srgb_to_linear(param_1);\n            c = _8100;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _555;\n    if (i.front_facing)\n    {\n        _555 = i.world_normal;\n    }\n    else\n    {\n        _555 = -i.world_normal;\n    }\n    vec3 _579 = normalize(i.world_tangent.xyz - (_555 * dot(_555, i.world_tangent.xyz)));\n    vec3 _606 = normalize(((_579 * m.x) + ((cross(_555, _579) * i.world_tangent.w) * m.y)) + (_555 * m.z));\n    vec3 _609;\n    if (i.front_facing)\n    {\n        _609 = _606;\n    }\n    else\n    {\n        _609 = -_606;\n    }\n    return _609;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8240 = fa_tex_fix(param_2, param_3);\n    vec4 _10769 = base_t;\n    _10769.x = _8240.x;\n    _10769.y = _8240.y;\n    _10769.z = _8240.z;\n    base_t = _10769;\n    vec4 _8254 = (_10769 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10496 = i.world_normal;\n    vec2 _10519 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8289 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8289 * 2.0) - vec3(1.0);\n        bool _8296 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8303;\n        if (_8296)\n        {\n            _8303 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8303 = _8296;\n        }\n        if (_8303)\n        {\n            _10519 = m.xy;\n        }\n        else\n        {\n            vec3 _8312 = m;\n            vec2 _8314 = _8312.xy * fa_mesh_fs_params[6].x;\n            vec3 _10777 = _8312;\n            _10777.x = _8314.x;\n            _10777.y = _8314.y;\n            m = _10777;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10777;\n            _10496 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8344 = fa_tex_fix(param_12, param_13);\n    vec4 _10780 = mrt;\n    _10780.x = _8344.x;\n    _10780.y = _8344.y;\n    _10780.z = _8344.z;\n    mrt = _10780;\n    vec4 _8374 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8374.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8385 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8417 = fa_tex_fix(param_20, param_21);\n    float _10501 = fa_mesh_fs_params[20].x;\n    float _10502 = fa_mesh_fs_params[20].y;\n    float _10505 = fa_mesh_fs_params[20].z;\n    float _10504 = fa_mesh_fs_params[21].w;\n    float _10507 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10501 *= _8385.y;\n            _10502 *= _8385.z;\n            _10504 *= _8374.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10505 *= mrt.x;\n            _10507 *= mrt.w;\n        }\n    }\n    return Surface(_8254.xyz, _8254.w, _10496, clamp(fa_mesh_fs_params[5].x * _8344.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8344.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8385.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8417), _10501, _10502, fa_mesh_fs_params[21].xyz, _10504, _10505, fa_mesh_fs_params[20].w, _10507, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10519);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1879 = rect.zw - rect.xy;\n    vec2 _1883 = _1879 * atlas;\n    vec2 _1887 = ddx * _1883;\n    vec2 _1891 = ddy * _1883;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1879), clamp(0.5 * log2(max(max(dot(_1887, _1887), dot(_1891, _1891)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1924 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1931;\n    if (!_1924)\n    {\n        _1931 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1931 = _1924;\n    }\n    if (_1931)\n    {\n        return;\n    }\n    vec3 _1937 = dFdx(world_pos);\n    vec3 _1940 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1944 = fa_cluster_texel(param);\n    int _1948 = int(_1944.w);\n    if (_1948 < 1)\n    {\n        return;\n    }\n    int _1958 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1958;\n    vec4 _1962 = fa_light_texel(param_1);\n    vec2 _1965 = _1962.yz;\n    int _1969 = int(_1962.w);\n    int param_2 = _1958 + 1;\n    vec4 _1974 = fa_light_texel(param_2);\n    float _1975 = _1974.x;\n    int _1981 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1985 = int(_1944.z);\n    vec3 _2250;\n    for (int k = 0; k < _1948; k++)\n    {\n        int _1998 = _1985 + k;\n        int param_3 = _1969 + (_1998 >> 2);\n        int _2015 = (_1958 + 2) + (int(fa_light_texel(param_3)[_1998 & 3]) * 7);\n        int param_4 = _2015 + 6;\n        vec4 _2020 = fa_light_texel(param_4);\n        if (((int(_2020.w + 0.5) >> _1981) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2015;\n        vec4 _2035 = fa_light_texel(param_5);\n        int param_6 = _2015 + 1;\n        vec4 _2040 = fa_light_texel(param_6);\n        int param_7 = _2015 + 2;\n        vec4 _2045 = fa_light_texel(param_7);\n        vec3 _2048 = _2035.xyz;\n        float _2053 = dot(_2048, world_pos) + _2035.w;\n        vec3 _2055 = _2040.xyz;\n        float _2060 = dot(_2055, world_pos) + _2040.w;\n        vec3 _2062 = _2045.xyz;\n        float _2067 = dot(_2062, world_pos) + _2045.w;\n        bool _2072 = abs(_2053) > 0.5;\n        bool _2080;\n        if (!_2072)\n        {\n            _2080 = abs(_2060) > 0.5;\n        }\n        else\n        {\n            _2080 = _2072;\n        }\n        bool _2088;\n        if (!_2080)\n        {\n            _2088 = abs(_2067) > 0.5;\n        }\n        else\n        {\n            _2088 = _2080;\n        }\n        if (_2088)\n        {\n            continue;\n        }\n        float _2103 = clamp(dot(geo_normal, normalize(_2062)) * _2020.z, 0.0, 1.0);\n        if (_2103 <= 0.0)\n        {\n            continue;\n        }\n        float _2123 = (clamp((0.5 - abs(_2067)) * 10.0, 0.0, 1.0) * _2103) * _2020.x;\n        vec2 _2131 = vec2(_2053 + 0.5, 0.5 - _2060);\n        vec2 _2141 = vec2(dot(_2048, _1937), dot(_2055, _1937));\n        vec2 _2151 = vec2(dot(_2048, _1940), dot(_2055, _1940));\n        int param_8 = _2015 + 5;\n        vec4 _2156 = fa_light_texel(param_8);\n        int param_9 = _2015 + 3;\n        vec4 _2161 = fa_light_texel(param_9);\n        int param_10 = _2015 + 4;\n        vec4 _2166 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2156.xyz;\n        bool _2176 = _2161.z > _2161.x;\n        if (_2176)\n        {\n            vec4 param_11 = _2161;\n            vec2 param_12 = _2131;\n            vec2 param_13 = _1965;\n            vec2 param_14 = _2141;\n            vec2 param_15 = _2151;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1975 > 0.5) && (_1975 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2202 = fa_dc_to_linear(param_16);\n                vec4 _10596 = tx;\n                _10596.x = _2202.x;\n                _10596.y = _2202.y;\n                _10596.z = _2202.z;\n                tx = _10596;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2123 * tex_a) * _2156.w, 0.0, 1.0)));\n        if (_2166.z > _2166.x)\n        {\n            vec4 param_17 = _2166;\n            vec2 param_18 = _2131;\n            vec2 param_19 = _1965;\n            vec2 param_20 = _2141;\n            vec2 param_21 = _2151;\n            vec4 _2246 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1975 > 1.5)\n            {\n                vec3 param_22 = _2246.xyz;\n                vec3 _2256 = fa_dc_to_srgb(param_22);\n                _2250 = _2256;\n            }\n            else\n            {\n                _2250 = _2246.xyz;\n            }\n            vec3 _2265 = (_2250 * 2.0) - vec3(1.0);\n            vec2 _2270 = _2265.xy * _2020.y;\n            vec3 _2292 = (normalize(_2048) * _2270.x) + (normalize(_2055) * _2270.y);\n            vec3 _2295 = normalize(normal);\n            normal = normalize(mix(_2295, normalize((_2295 * max(_2265.z, 0.0500000007450580596923828125)) + (_2292 - (_2295 * dot(_2295, _2292)))), vec3(clamp(_2123 * (_2176 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _644 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _647;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _647 = _644 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _647 = _644 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_647)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4889 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4897 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4900 = int(_4889);\n    int _4903 = int(_4897);\n    float _4913 = _4897 - float(_4903);\n    int _4968 = (_4900 * 9) + _4903;\n    int _4988 = ((_4900 + 1) * 9) + _4903;\n    return mix(mix(_4964[_4968], _4964[_4968 + 1], _4913), mix(_4964[_4988], _4964[_4988 + 1], _4913), _4889 - float(_4900));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10405 = false;\n    float _10406 = 1.0;\n    float _10407 = 1.0;\n    float _10408 = 1.0;\n    float _10409 = 0.0;\n    float _10410 = 0.0;\n    float _10411 = 0.0;\n    float _10412 = 0.0;\n    float _10414 = 1.0;\n    bool _10415 = false;\n    vec3 _10416 = vec3(0.0);\n    float _10417 = 1.0;\n    float _10418 = 1.0;\n    float _10419 = 1.0;\n    float _10420 = 0.0;\n    float _10421 = 0.0;\n    vec3 _10422 = vec3(1.0, 0.0, 0.0);\n    vec3 _10423 = vec3(0.0, 0.0, 1.0);\n    float _10424 = 1.0;\n    float _10425 = 1.0;\n    bool _10426 = false;\n    float _10427 = 0.0;\n    vec3 _10428 = vec3(1.0, 0.0, 0.0);\n    float _10429 = 0.0;\n    float _10430 = 0.0;\n    vec3 _10431 = vec3(1.0);\n    float _10432 = 0.0;\n    float _5048 = clamp(s.specular, 0.0, 1.0);\n    float _5052 = clamp(s.ior, 1.0, 3.0);\n    bool _5057 = (_5048 != 1.0) || (_5052 != 1.5);\n    bool _5066;\n    if (!_5057)\n    {\n        _5066 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5066 = _5057;\n    }\n    if (_5066)\n    {\n        float _5074 = (_5052 - 1.0) / (_5052 + 1.0);\n        f0 = mix(min(vec3(_5074 * _5074) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5048, s.albedo, vec3(metallic));\n        _10406 = mix(_5048, 1.0, metallic);\n        _10405 = true;\n    }\n    float _5101 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5101 > 0.0)\n    {\n        float _5109 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10409 = _5101;\n        _10410 = _5109;\n        float _5116 = _5109 * _5109;\n        _10411 = _5116;\n        _10412 = _5116 * _5116;\n        float _5128 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10414 = _5128;\n        _10407 = 1.0 - (_5101 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5128, 0.0, 1.0), 5.0))));\n        _10405 = true;\n    }\n    vec3 _5147 = max(s.sheen_color, vec3(0.0));\n    float _5156 = max(_5147.x, max(_5147.y, _5147.z));\n    if (_5156 > 0.0)\n    {\n        float _5164 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10415 = true;\n        _10416 = _5147;\n        _10417 = _5164;\n        _10418 = _5164 * _5164;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5164;\n        float _5181 = fa_sheen_albedo(param, param_1);\n        _10420 = _5181;\n        _10419 = 1.0 - min(_5156 * _5181, 1.0);\n        _10405 = true;\n    }\n    _10408 = _10407 * _10419;\n    float _5200 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5200 != 0.0)\n    {\n        vec3 _5215 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5215;\n        if (dot(_5215, _5215) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5227 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5227.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5227.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5227.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5231 = t;\n        vec3 _5232 = normalize(_5231);\n        t = _5232;\n        vec3 _5257 = normalize((_5232 * cos(s.anisotropy_rotation)) + ((cross(n, _5232) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10422 = _5257;\n        _10423 = cross(n, _5257);\n        float _5267 = roughness * roughness;\n        float _5273 = mix(_5267, 1.0, _5200 * _5200);\n        bool _5275 = _5200 > 0.0;\n        _10424 = _5275 ? _5273 : _5267;\n        _10425 = _5275 ? _5267 : _5273;\n        _10421 = _5200;\n        _10405 = true;\n    }\n    float _5292 = clamp(s.hair, 0.0, 1.0);\n    if (_5292 > 0.0)\n    {\n        vec3 _5307 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5307;\n        if (dot(_5307, _5307) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5318 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5318.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5318.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5318.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5322 = t_1;\n        vec3 _5323 = normalize(_5322);\n        t_1 = _5323;\n        vec3 _5332 = cross(n, _5323) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10428 = normalize((t_1 * s.hair_flow.x) + (_5332 * s.hair_flow.y));\n        }\n        else\n        {\n            _10428 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5332 * sin(s.anisotropy_rotation)));\n        }\n        _10426 = true;\n        _10427 = _5292;\n        _10429 = clamp(s.hair_shift, -1.0, 1.0);\n        _10430 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10431 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10432 = clamp(s.hair_wrap, 0.0, 1.0) * _5292;\n        _10405 = true;\n    }\n    return FaLayers(_10405, _10406, _10407, _10408, _10409, _10410, _10411, _10412, i.world_normal, _10414, _10415, _10416, _10417, _10418, _10419, _10420, _10421, _10422, _10423, _10424, _10425, _10426, _10427, _10428, _10429, _10430, _10431, _10432);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4056 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4056;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4702 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4707 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4702 > 0.0005000000237487256526947021484375)\n    {\n        if (_4707)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4702;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4702;\n        }\n    }\n    bool _4758 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4758)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4789 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4789)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4707 || _4758) || _4789)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4076 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4079 = _4076.x;\n    float _4081 = _4076.z;\n    vec2 e = vec2(_4079, _4081);\n    if (_4076.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4081)) * ((_4079 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4079)) * ((_4081 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8540 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8545 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8550 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8555 = fa_light_texel(param_3);\n    bool _8558 = _8555.z < 0.5;\n    bool _8566;\n    if (!_8558)\n    {\n        _8566 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8566 = _8558;\n    }\n    if (_8566)\n    {\n        return vec3(0.0);\n    }\n    float _8573 = max(_8540.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8576 = _8545.xyz;\n    vec3 _8580 = _8540.xyz;\n    vec3 _8584 = (fa_world_pos - _8580) / vec3(_8573);\n    vec3 _8593 = min(_8584 + vec3(0.5), (_8576 - vec3(0.5)) - _8584);\n    float _8602 = min(_8593.x, min(_8593.y, _8593.z));\n    if (!(_8602 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8617 = _8576 - vec3(1.0);\n    vec3 _8618 = clamp(_8584, vec3(0.0), _8617);\n    vec3 _8626 = min(floor(_8618), max(_8576 - vec3(2.0), vec3(0.0)));\n    vec3 _8630 = _8618 - _8626;\n    vec3 _8641 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8573));\n    int _8646 = int(_8550.y + 0.5);\n    float _8651 = 0.3257350027561187744140625 * n.y;\n    float _8655 = 0.3257350027561187744140625 * n.z;\n    float _8659 = 0.3257350027561187744140625 * n.x;\n    float _8666 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8673 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8682 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8689 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8702 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8709 = 8 + int(_8555.w);\n    float _8736;\n    float _8749;\n    float _8763;\n    for (int k = 0; k < _8709; k++)\n    {\n        float _8722 = float(k & 1);\n        float _8726 = float((k >> 1) & 1);\n        float _8730 = float((k >> 2) & 1);\n        if (_8722 > 0.5)\n        {\n            _8736 = _8630.x;\n        }\n        else\n        {\n            _8736 = 1.0 - _8630.x;\n        }\n        if (_8726 > 0.5)\n        {\n            _8749 = _8630.y;\n        }\n        else\n        {\n            _8749 = 1.0 - _8630.y;\n        }\n        if (_8730 > 0.5)\n        {\n            _8763 = _8630.z;\n        }\n        else\n        {\n            _8763 = 1.0 - _8630.z;\n        }\n        float _8773 = (_8736 * _8749) * _8763;\n        if (!(_8773 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8786 = min(_8626 + vec3(_8722, _8726, _8730), _8617);\n        int _8806 = int(((_8550.x + _8786.x) + (_8545.x * (_8786.y + (_8545.y * _8786.z)))) + 0.5);\n        vec2 _8821 = vec2(float(_8806 % _8646) * 10.0, 1024.0 + (float(_8806 / _8646) * 11.0));\n        vec2 param_4 = _8821 + vec2(9.5, 10.5);\n        vec4 _8829 = fa_gi_fetch(param_4);\n        bool _8832 = _8829.y < 0.5;\n        bool _8841;\n        if (!_8832)\n        {\n            _8841 = _8829.x > _8555.y;\n        }\n        else\n        {\n            _8841 = _8832;\n        }\n        if (_8841)\n        {\n            continue;\n        }\n        vec3 _8853 = _8641 - (_8580 + (_8786 * _8573));\n        float _8856 = length(_8853);\n        vec3 _8862 = _8853 / vec3(max(_8856, 9.9999997473787516355514526367188e-05));\n        float _8872 = max(9.9999997473787516355514526367188e-05, (dot(-_8862, n) + 1.0) * 0.5);\n        float w = _8773 * (_8872 * _8872);\n        vec3 param_5 = _8862;\n        vec2 param_6 = (_8821 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8891 = fa_gi_fetch(param_6);\n        float _8898 = _8856 / max(_8550.z, 9.9999997473787516355514526367188e-05);\n        float _8901 = _8891.x;\n        if (_8898 > _8901)\n        {\n            float _8914 = max(_8891.y - (_8901 * _8901), 0.0);\n            float _8919 = _8898 - _8901;\n            float _8928 = _8914 / max(_8914 + (_8919 * _8919), 9.9999999600419720025001879548654e-13);\n            w *= ((_8928 * _8928) * _8928);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8821 + vec2(0.5, 10.5);\n        vec2 param_8 = _8821 + vec2(1.5, 10.5);\n        vec2 param_9 = _8821 + vec2(2.5, 10.5);\n        vec2 param_10 = _8821 + vec2(3.5, 10.5);\n        vec2 param_11 = _8821 + vec2(4.5, 10.5);\n        vec2 param_12 = _8821 + vec2(5.5, 10.5);\n        vec2 param_13 = _8821 + vec2(6.5, 10.5);\n        vec2 param_14 = _8821 + vec2(7.5, 10.5);\n        vec2 param_15 = _8821 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8651)) + (fa_gi_fetch(param_9).xyz * _8655)) + (fa_gi_fetch(param_10).xyz * _8659)) + (fa_gi_fetch(param_11).xyz * _8666)) + (fa_gi_fetch(param_12).xyz * _8673)) + (fa_gi_fetch(param_13).xyz * _8682)) + (fa_gi_fetch(param_14).xyz * _8689)) + (fa_gi_fetch(param_15).xyz * _8702)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8602 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9052;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9052 = _8555.x;\n    }\n    else\n    {\n        _9052 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8550.w * _9052);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9076 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9081 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9086 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9086) && (k < 8); k++)\n    {\n        int param = _9081 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9076;\n        vec3 _9111 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9116 = param_3 * left;\n        acc += (_9111 * _9116);\n        left -= _9116;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9145 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9145;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9187 = vec4(fa_world_pos, 1.0);\n        vec2 _9206 = vec2(dot(fa_mesh_fs_params[26], _9187), dot(fa_mesh_fs_params[27], _9187)) / vec2(max(dot(fa_mesh_fs_params[28], _9187), 9.9999997473787516355514526367188e-05));\n        float _9215;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9215 = (_9206.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9215 = 0.5 - (_9206.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9206.x * 0.5) + 0.5, _9215) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6863;\n    if (fa_lm.z > 0.5)\n    {\n        _6863 = 0.0;\n    }\n    else\n    {\n        _6863 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6874 = _6863 < 1.0;\n    bool _6880;\n    if (_6874)\n    {\n        int param = li;\n        _6880 = fa_light_baked(param);\n    }\n    else\n    {\n        _6880 = _6874;\n    }\n    return _6880 ? _6863 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _897 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _910 = (c - (ru * hx)) - p;\n        vec3 _916 = ru * (2.0 * hx);\n        float _922 = max(dot(_916, _916), 9.9999999392252902907785028219223e-09);\n        float _926 = dot(_910, _916);\n        float t = clamp((-_926) / _922, 0.0, 1.0);\n        if (_897)\n        {\n            float _941 = dot(r, _916);\n            float _947 = _922 - (_941 * _941);\n            if (abs(_947) > (9.9999997473787516355514526367188e-06 * _922))\n            {\n                t = clamp(((dot(r, _910) * _941) - _926) / _947, 0.0, 1.0);\n            }\n        }\n        return (p + _910) + (_916 * t);\n    }\n    vec3 q = p;\n    float _979 = dot(r, axis);\n    bool _987;\n    if (_897)\n    {\n        _987 = abs(_979) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _987 = _897;\n    }\n    if (_987)\n    {\n        float _997 = dot(c - p, axis) / _979;\n        if (_997 > 0.0)\n        {\n            q = p + (r * _997);\n        }\n    }\n    vec3 _1010 = q - c;\n    vec2 xy = vec2(dot(_1010, ru), dot(_1010, uu));\n    if (shape > 0.5)\n    {\n        float _1025 = length(xy);\n        if (_1025 > hx)\n        {\n            xy *= (hx / _1025);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _664 = abs(d);\n    float _666 = _664.x;\n    float _668 = _664.y;\n    bool _669 = _666 >= _668;\n    bool _677;\n    if (_669)\n    {\n        _677 = _666 >= _664.z;\n    }\n    else\n    {\n        _677 = _669;\n    }\n    int _678;\n    if (_677)\n    {\n        _678 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _692;\n        if (_668 >= _664.z)\n        {\n            _692 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _692 = (d.z > 0.0) ? 4 : 5;\n        }\n        _678 = _692;\n    }\n    return _678;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _817 = dot(d, right);\n    float _821 = dot(d, up);\n    float _832;\n    if (((_817 * _817) + (_821 * _821)) > 1.0000000133514319600180897396058e-10)\n    {\n        _832 = atan(_821, _817) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _832 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_832 - floor(_832)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1063 = fa_light_base(param);\n    bool _1067 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1063;\n    vec4 _1071 = fa_light_texel(param_1);\n    int param_2 = _1063 + 1;\n    vec4 _1076 = fa_light_texel(param_2);\n    float _1079 = _1076.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1091 = _1067 && (_1079 > 2.5);\n    fa_light_is_area = _1091;\n    bool _1093 = _1079 < 0.5;\n    vec3 l;\n    if (_1093)\n    {\n        l = normalize(_1071.xyz);\n        if (_1067)\n        {\n            int param_3 = _1063 + 6;\n            vec4 _1107 = fa_light_texel(param_3);\n            if (_1107.z > 0.5)\n            {\n                int param_4 = _1063 + 4;\n                vec4 _1117 = fa_light_texel(param_4);\n                int param_5 = _1063 + 5;\n                vec4 _1122 = fa_light_texel(param_5);\n                vec2 param_6 = _1107.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1117.xyz) * _1117.w, (-dot(world_pos, _1122.xyz)) * _1122.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1152 = _1071.xyz;\n        vec3 _1154 = _1152 - world_pos;\n        vec3 to_light = _1154;\n        float _1157 = length(_1154);\n        float reach = _1157;\n        bool front = true;\n        if (_1091)\n        {\n            int param_8 = _1063 + 7;\n            reach = max(_1157 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1063 + 4;\n            vec4 _1181 = fa_light_texel(param_9);\n            int param_10 = _1063 + 5;\n            vec4 _1186 = fa_light_texel(param_10);\n            int param_11 = _1063 + 6;\n            vec4 _1191 = fa_light_texel(param_11);\n            float _1192 = _1191.w;\n            int param_12 = _1063 + 2;\n            vec3 _1199 = normalize(fa_light_texel(param_12).xyz);\n            bool _1201 = _1192 > 1.5;\n            bool _1209;\n            if (!_1201)\n            {\n                _1209 = dot(_1199, to_light) < 0.0;\n            }\n            else\n            {\n                _1209 = _1201;\n            }\n            front = _1209;\n            vec3 r = vec3(0.0);\n            vec3 _1218 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1222 = dot(n, n) > 0.5;\n            bool _1230;\n            if (_1222)\n            {\n                _1230 = dot(_1218, _1218) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1230 = _1222;\n            }\n            if (_1230)\n            {\n                r = reflect(-normalize(_1218), normalize(n));\n            }\n            vec3 param_13 = _1152;\n            vec3 param_14 = _1199;\n            vec3 param_15 = _1181.xyz;\n            vec3 param_16 = _1186.xyz;\n            float param_17 = _1181.w;\n            float param_18 = _1186.w;\n            float param_19 = _1192;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1266 = length(to_light);\n        dist = _1266;\n        l = to_light / vec3(max(_1266, 9.9999997473787516355514526367188e-05));\n        float _1280 = reach / max(_1071.w, 0.001000000047497451305389404296875);\n        float _1286 = clamp(1.0 - (_1280 * _1280), 0.0, 1.0);\n        float _1288;\n        if (front)\n        {\n            _1288 = _1286 * _1286;\n        }\n        else\n        {\n            _1288 = 0.0;\n        }\n        atten = _1288;\n        bool _1299 = _1079 < 2.5;\n        if ((_1079 > 1.5) && _1299)\n        {\n            int param_22 = _1063 + 2;\n            vec4 _1307 = fa_light_texel(param_22);\n            float _1317 = _1307.w;\n            int param_23 = _1063 + 3;\n            vec4 _1322 = fa_light_texel(param_23);\n            float _1323 = _1322.x;\n            float cos_inner = _1323;\n            if (_1323 > 1.5)\n            {\n                cos_inner = mix(_1317, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1317, cos_inner, dot(-l, normalize(_1307.xyz)));\n        }\n        if (_1067 && (_1079 < 1.5))\n        {\n            int param_24 = _1063 + 6;\n            vec4 _1347 = fa_light_texel(param_24);\n            if (_1347.z > 0.5)\n            {\n                vec3 _1355 = -to_light;\n                int param_25 = _1063 + 4;\n                int param_26 = _1063 + 5;\n                vec3 _1369 = fa_light_texel(param_25).xyz;\n                vec3 _1373 = fa_light_texel(param_26).xyz;\n                vec3 _1382 = vec3(dot(_1355, _1369), dot(_1355, _1373), dot(_1355, cross(_1369, _1373)));\n                vec3 param_27 = _1382;\n                int _1386 = fa_cube_face(param_27);\n                int param_28 = _1386;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1413 = vec2(dot(_1382, cross(param_29, param_30)), dot(_1382, param_30)) / vec2(max(dot(_1382, param_29), 9.9999997473787516355514526367188e-05));\n                int _1417 = _1386 / 3;\n                vec2 param_31 = _1347.xy + (vec2(float(_1386 - (_1417 * 3)), float(_1417)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1413.x), 0.5 - (0.5 * _1413.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1063 + 7;\n            vec4 _1447 = fa_light_texel(param_33);\n            if (_1447.z > 0.5)\n            {\n                int param_34 = _1063 + 2;\n                int param_35 = _1063 + 4;\n                int param_36 = _1063 + 5;\n                vec2 param_37 = _1447.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1067 && _1299)\n            {\n                int param_42 = _1063 + 6;\n                vec4 _1494 = fa_light_texel(param_42);\n                int param_43 = _1063 + 7;\n                vec4 _1499 = fa_light_texel(param_43);\n                bool _1502 = _1494.z > 0.5;\n                bool _1509;\n                if (!_1502)\n                {\n                    _1509 = _1499.z > 0.5;\n                }\n                else\n                {\n                    _1509 = _1502;\n                }\n                if (_1509)\n                {\n                    int param_44 = _1063 + 2;\n                    vec4 _1516 = fa_light_texel(param_44);\n                    vec3 _1520 = normalize(_1516.xyz);\n                    int param_45 = _1063 + 4;\n                    vec4 _1525 = fa_light_texel(param_45);\n                    int param_46 = _1063 + 5;\n                    vec4 _1530 = fa_light_texel(param_46);\n                    if (_1502)\n                    {\n                        vec3 _1538 = -to_light;\n                        float _1545 = _1516.w;\n                        float _1561 = 0.5 / max(dot(_1538, _1520) * (sqrt(max(1.0 - (_1545 * _1545), 0.0)) / max(_1545, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1494.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1538, _1525.xyz) * _1561), 0.5 - (dot(_1538, _1530.xyz) * _1561));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1499.z > 0.5)\n                    {\n                        vec2 param_49 = _1499.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1520;\n                        vec3 param_52 = _1525.xyz;\n                        vec3 param_53 = _1530.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10393 = _1076.xyz * atten;\n    if (_1067)\n    {\n        _10393 *= fa_light_tint;\n    }\n    int _1630;\n    if (_1093)\n    {\n        _1630 = 0;\n    }\n    else\n    {\n        _1630 = ((_1079 > 1.5) && (_1079 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10393, atten, 1.0, dist, _1630);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2356;\n    if (i == 0)\n    {\n        _2356 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2372;\n        if (i == 1)\n        {\n            _2372 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2380;\n            if (i == 2)\n            {\n                _2380 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2380 = fa_shadows[24].w;\n            }\n            _2372 = _2380;\n        }\n        _2356 = _2372;\n    }\n    return _2356;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2413 = fa_shadow_depth(param, param_1);\n    float _2417;\n    if (conv.x < 0.5)\n    {\n        _2417 = _2413;\n    }\n    else\n    {\n        _2417 = (conv.y * conv.z) / (conv.z - (_2413 * (conv.z - conv.y)));\n    }\n    return _2417;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2463 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2469 = vec2(cos(_2463), sin(_2463));\n    vec2 dir = _2469;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2478;\n        if (k < 0.0)\n        {\n            _2478 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2478 = k;\n        }\n        float _2497 = clamp((_2478 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2516 = sqrt((float(i) + 0.5) * 0.0625) * _2497;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2516));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2530 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2530 < (zr - (_2516 * plane)))\n            {\n                sum += _2530;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2558 = sum / cnt;\n        float _2568;\n        if (k < 0.0)\n        {\n            _2568 = (-k) / max(_2558, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2568 = k;\n        }\n        radius = clamp(((max(zr - _2558, 0.0) * unit) * _2568) / texel_m, 1.5, 16.0);\n        dir = _2469;\n    }\n    float lit = 0.0;\n    int _2594 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2594; i_1++)\n    {\n        float _2613 = sqrt((float(i_1) + 0.5) / float(_2594)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2613));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2613 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2594);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2659 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2664 = clamp(dot(n, l), 0.0, 1.0);\n    float _2670 = sqrt(1.0 - (_2664 * _2664));\n    float _2678 = min(_2670 / max(_2664, 0.20000000298023223876953125), 4.0);\n    float _2683;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2683 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2683 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2708 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2683 * _2670)), 1.0);\n    float _2715 = _2708.x;\n    bool _2718 = _2715 < fa_shadows[ci * 1 + 16].x;\n    bool _2727;\n    if (!_2718)\n    {\n        _2727 = _2715 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2727 = _2718;\n    }\n    bool _2736;\n    if (!_2727)\n    {\n        _2736 = _2708.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2736 = _2727;\n    }\n    bool _2745;\n    if (!_2736)\n    {\n        _2745 = _2708.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2745 = _2736;\n    }\n    bool _2752;\n    if (!_2745)\n    {\n        _2752 = _2708.z > 1.0;\n    }\n    else\n    {\n        _2752 = _2745;\n    }\n    if (_2752)\n    {\n        return -1.0;\n    }\n    float _2760;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2760 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2760 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2708.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2708.z - ((_2760 * (1.0 + (0.5 * _2678))) / _2659);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2659;\n    float param_5 = _2659 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2678, 3.0)) * 0.5) / _2659;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3138 = int(fa_shadows[25].x + 0.5);\n    if (_3138 < 1)\n    {\n        return 1.0;\n    }\n    float _3153 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3138 - 1;\n    if (_3153 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3165 = _3138 > 1;\n    bool _3172;\n    if (_3165)\n    {\n        _3172 = _3153 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3172 = _3165;\n    }\n    if (_3172)\n    {\n        ci = 1;\n    }\n    bool _3176 = _3138 > 2;\n    bool _3183;\n    if (_3176)\n    {\n        _3183 = _3153 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3183 = _3176;\n    }\n    if (_3183)\n    {\n        ci = 2;\n    }\n    bool _3187 = _3138 > 3;\n    bool _3194;\n    if (_3187)\n    {\n        _3194 = _3153 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3194 = _3187;\n    }\n    if (_3194)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3205 = min(_3138, 4);\n    float _3246;\n    for (int c = ci; c < _3205; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3225 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3225;\n            break;\n        }\n        if (_3225 < 0.0)\n        {\n            continue;\n        }\n        s = _3225;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3246 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3246 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3265 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3246, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3153 - (fa_shadow_split_at(param_7) - _3265)) / _3265, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3297;\n        if ((ci + 1) < _3138)\n        {\n            _3297 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3297 = 1.0;\n        }\n        s = mix(s, _3297, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3405 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3411;\n    if (_3405)\n    {\n        _3411 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3411 = _3405;\n    }\n    if (_3411)\n    {\n        float _3425 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3433 = vec4(fa_world_pos, 1.0);\n        float _3439 = dot(fa_mesh_fs_params[28], _3433);\n        if (_3439 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3458 = vec2(dot(fa_mesh_fs_params[26], _3433), dot(fa_mesh_fs_params[27], _3433)) / vec2(_3439);\n            float _3463 = (_3458.x * 0.5) + 0.5;\n            float _3467;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3467 = (_3458.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3467 = 0.5 - (_3458.y * 0.5);\n            }\n            bool _3483 = _3463 >= 0.0;\n            bool _3489;\n            if (_3483)\n            {\n                _3489 = _3463 < 1.0;\n            }\n            else\n            {\n                _3489 = _3483;\n            }\n            bool _3495;\n            if (_3489)\n            {\n                _3495 = _3467 >= 0.0;\n            }\n            else\n            {\n                _3495 = _3489;\n            }\n            bool _3501;\n            if (_3495)\n            {\n                _3501 = _3467 < 1.0;\n            }\n            else\n            {\n                _3501 = _3495;\n            }\n            if (_3501)\n            {\n                vec4 _3526 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3463, _3467) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3529 = _3526.w > 0.5;\n                bool _3545;\n                if (_3529)\n                {\n                    _3545 = abs(_3425 - _3526.x) <= (((0.00200000009499490261077880859375 * _3425) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3545 = _3529;\n                }\n                if (_3545)\n                {\n                    rt_hit = true;\n                    rt_vis = _3526.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3552 = !rt_hit;\n    bool _3559;\n    if (!_3552)\n    {\n        _3559 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3559 = _3552;\n    }\n    if (_3559)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3575;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3575 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3575 = rt_vis;\n        }\n        return _3575;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3598 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3601 = _3598.w > 0.5;\n    bool _3611;\n    if (_3601)\n    {\n        _3611 = abs(d - _3598.x) <= tol;\n    }\n    else\n    {\n        _3611 = _3601;\n    }\n    if (_3611)\n    {\n        best = min(best, mod(floor(_3598.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2818 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2825;\n    if (!_2818)\n    {\n        _2825 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2825 = _2818;\n    }\n    if (_2825)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2838 = fa_light_texel(param);\n    float _2839 = _2838.x;\n    if (_2839 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2848 = int(_2839 + 0.5);\n    int param_1 = _2848;\n    vec4 _2852 = fa_light_texel(param_1);\n    int param_2 = _2848 + 1;\n    vec4 _2857 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2860 = _2852.y;\n    if (_2860 > 0.0)\n    {\n        float _2877 = 1.0 - smoothstep(0.75 * _2860, _2860, length(world - fa_shadows[27].xyz));\n        fade = _2877;\n        if (_2877 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2852.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2901 = (_2848 + 2) + (face * 6);\n    int param_4 = _2901;\n    int param_5 = _2901 + 1;\n    int param_6 = _2901 + 3;\n    vec4 _2915 = fa_light_texel(param_6);\n    int param_7 = _2901 + 4;\n    vec4 _2920 = fa_light_texel(param_7);\n    int param_8 = _2901 + 5;\n    vec4 _2925 = fa_light_texel(param_8);\n    float _2937 = _2925.x * max(dot(_2915, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2942 = clamp(dot(n, l), 0.0, 1.0);\n    float _2965 = clamp(dot(n, _2915.xyz), -1.0, 1.0);\n    float _2984 = min(sqrt(1.0 - (_2965 * _2965)) / max(abs(dot(n, world - lpos)) / max(dot(_2915, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2987 = _2857.y;\n    float _2989;\n    if (_2987 > 0.0)\n    {\n        _2989 = _2987;\n    }\n    else\n    {\n        _2989 = 1.5 * _2937;\n    }\n    vec4 _3009 = vec4(world + (n * (_2989 * sqrt(1.0 - (_2942 * _2942)))), 1.0);\n    float _3013 = dot(_2915, _3009);\n    float _3016 = _2925.y;\n    if (_3013 < _3016)\n    {\n        return 1.0;\n    }\n    vec2 _3031 = vec2(dot(fa_light_texel(param_4), _3009), dot(fa_light_texel(param_5), _3009)) / vec2(_3013);\n    float _3033 = _3031.x;\n    bool _3036 = _3033 < _2920.x;\n    bool _3045;\n    if (!_3036)\n    {\n        _3045 = _3033 > _2920.z;\n    }\n    else\n    {\n        _3045 = _3036;\n    }\n    bool _3054;\n    if (!_3045)\n    {\n        _3054 = _3031.y < _2920.y;\n    }\n    else\n    {\n        _3054 = _3045;\n    }\n    bool _3063;\n    if (!_3054)\n    {\n        _3063 = _3031.y > _2920.w;\n    }\n    else\n    {\n        _3063 = _3054;\n    }\n    if (_3063)\n    {\n        return 1.0;\n    }\n    float _3069 = _2857.x;\n    float _3071;\n    if (_3069 > 0.0)\n    {\n        _3071 = _3069;\n    }\n    else\n    {\n        _3071 = 1.5 * _2937;\n    }\n    vec2 param_9 = _3031;\n    vec4 param_10 = _2920;\n    float param_11 = _3013 - (_3071 * (1.0 + (0.5 * _2984)));\n    float param_12 = _2937;\n    float param_13 = 1.0;\n    float param_14 = _2925.z * 0.25;\n    float param_15 = (_2937 * min(_2984, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3016, _2925.z);\n    int param_17 = int(_2852.z + 0.5);\n    float param_18 = _2852.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3631 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3637;\n    if (_3631)\n    {\n        _3637 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3637 = _3631;\n    }\n    bool _3643;\n    if (_3637)\n    {\n        _3643 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3643 = _3637;\n    }\n    if (_3643)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3655 = fa_light_texel(param);\n        float _3656 = _3655.z;\n        if (_3656 > 0.5)\n        {\n            traced = true;\n            float _3669 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3675 = ((0.00200000009499490261077880859375 * _3669) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3681 = vec4(world, 1.0);\n            float _3686 = dot(fa_mesh_fs_params[28], _3681);\n            if (_3686 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3703 = vec2(dot(fa_mesh_fs_params[26], _3681), dot(fa_mesh_fs_params[27], _3681)) / vec2(_3686);\n                float _3708 = (_3703.x * 0.5) + 0.5;\n                float _3712;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3712 = (_3703.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3712 = 0.5 - (_3703.y * 0.5);\n                }\n                bool _3728 = _3708 >= 0.0;\n                bool _3734;\n                if (_3728)\n                {\n                    _3734 = _3708 < 1.0;\n                }\n                else\n                {\n                    _3734 = _3728;\n                }\n                bool _3740;\n                if (_3734)\n                {\n                    _3740 = _3712 >= 0.0;\n                }\n                else\n                {\n                    _3740 = _3734;\n                }\n                bool _3746;\n                if (_3740)\n                {\n                    _3746 = _3712 < 1.0;\n                }\n                else\n                {\n                    _3746 = _3740;\n                }\n                if (_3746)\n                {\n                    ivec2 _3753 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3764 = clamp(ivec2(vec2(_3708, _3712) * fa_mesh_fs_params[24].zw), ivec2(0), _3753 - ivec2(1));\n                    float _3768;\n                    if (_3656 < 1.5)\n                    {\n                        _3768 = 1.0;\n                    }\n                    else\n                    {\n                        _3768 = (_3656 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3783 = texelFetch(fa_screen_tex_fa_shadow_smp, _3764, 0);\n                    bool _3786 = _3783.w > 0.5;\n                    bool _3796;\n                    if (_3786)\n                    {\n                        _3796 = abs(_3669 - _3783.x) <= _3675;\n                    }\n                    else\n                    {\n                        _3796 = _3786;\n                    }\n                    if (_3796)\n                    {\n                        best = mod(floor(_3783.z / _3768), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3764 + ivec2(-1);\n                        ivec2 param_2 = _3753;\n                        float param_3 = _3669;\n                        float param_4 = _3675;\n                        float param_5 = _3768;\n                        float param_6 = best;\n                        float _3822 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3822;\n                        ivec2 param_7 = _3764 + ivec2(0, -1);\n                        ivec2 param_8 = _3753;\n                        float param_9 = _3669;\n                        float param_10 = _3675;\n                        float param_11 = _3768;\n                        float param_12 = _3822;\n                        float _3837 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3837;\n                        ivec2 param_13 = _3764 + ivec2(1, -1);\n                        ivec2 param_14 = _3753;\n                        float param_15 = _3669;\n                        float param_16 = _3675;\n                        float param_17 = _3768;\n                        float param_18 = _3837;\n                        float _3852 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3852;\n                        ivec2 param_19 = _3764 + ivec2(-1, 0);\n                        ivec2 param_20 = _3753;\n                        float param_21 = _3669;\n                        float param_22 = _3675;\n                        float param_23 = _3768;\n                        float param_24 = _3852;\n                        float _3867 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3867;\n                        ivec2 param_25 = _3764 + ivec2(1, 0);\n                        ivec2 param_26 = _3753;\n                        float param_27 = _3669;\n                        float param_28 = _3675;\n                        float param_29 = _3768;\n                        float param_30 = _3867;\n                        float _3882 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3882;\n                        ivec2 param_31 = _3764 + ivec2(-1, 1);\n                        ivec2 param_32 = _3753;\n                        float param_33 = _3669;\n                        float param_34 = _3675;\n                        float param_35 = _3768;\n                        float param_36 = _3882;\n                        float _3897 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3897;\n                        ivec2 param_37 = _3764 + ivec2(0, 1);\n                        ivec2 param_38 = _3753;\n                        float param_39 = _3669;\n                        float param_40 = _3675;\n                        float param_41 = _3768;\n                        float param_42 = _3897;\n                        float _3912 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3912;\n                        ivec2 param_43 = _3764 + ivec2(1);\n                        ivec2 param_44 = _3753;\n                        float param_45 = _3669;\n                        float param_46 = _3675;\n                        float param_47 = _3768;\n                        float param_48 = _3912;\n                        float _3927 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3927;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3930 = !traced;\n    bool _3937;\n    if (!_3930)\n    {\n        _3937 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3937 = _3930;\n    }\n    if (_3937)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6077 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6084;\n    if (!_6077)\n    {\n        _6084 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6084 = _6077;\n    }\n    if (_6084)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6097 = fa_light_texel(param);\n    float _6098 = _6097.y;\n    float len = _6098;\n    if (_6098 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6110 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6119 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6110);\n    if (_6119 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6125 = len;\n    float _6128 = min(_6125, 0.89999997615814208984375 * dist);\n    len = _6128;\n    float _6133 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6110);\n    float _6138 = _6133 + (0.5 * _6128);\n    vec3 _6144 = world + (gn * _6133);\n    float _6146 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6207;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6161 = (float(k) + _6146) * 0.083333335816860198974609375;\n        vec3 _6169 = _6144 + (l * (_6161 * len));\n        vec4 _6175 = vec4(_6169, 1.0);\n        float _6180 = dot(fa_mesh_fs_params[28], _6175);\n        if (_6180 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6198 = vec2(dot(fa_mesh_fs_params[26], _6175), dot(fa_mesh_fs_params[27], _6175)) / vec2(_6180);\n        float _6202 = _6198.x * 0.5;\n        float _6203 = _6202 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6207 = (_6198.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6207 = 0.5 - (_6198.y * 0.5);\n        }\n        bool _6223 = _6203 < 0.0;\n        bool _6230;\n        if (!_6223)\n        {\n            _6230 = _6203 >= 1.0;\n        }\n        else\n        {\n            _6230 = _6223;\n        }\n        bool _6237;\n        if (!_6230)\n        {\n            _6237 = _6207 < 0.0;\n        }\n        else\n        {\n            _6237 = _6230;\n        }\n        bool _6244;\n        if (!_6237)\n        {\n            _6244 = _6207 >= 1.0;\n        }\n        else\n        {\n            _6244 = _6237;\n        }\n        if (_6244)\n        {\n            break;\n        }\n        vec4 _6268 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6203, _6207) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6268.w < 0.5)\n        {\n            continue;\n        }\n        float _6286 = (dot(fa_mesh_fs_params[29].xyz, _6169) + fa_mesh_fs_params[29].w) - _6268.x;\n        if ((_6286 > _6133) && (_6286 < _6138))\n        {\n            occ = max(occ, (1.0 - (_6161 * _6161)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6203, 0.5 - _6202), min(_6207, 1.0 - _6207))));\n        }\n    }\n    return 1.0 - (occ * _6119);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6948 = fa_baked_keep(param);\n    if (_6948 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6974 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10476 = _6974.color;\n    float _10477 = _6974.attenuation;\n    float _10478 = _6974.shadow;\n    bool _6977 = _6974.type == 0;\n    if (_6977 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6974.direction;\n        float _6988 = fa_shadow_factor(param_5, param_6);\n        _10478 = _6988;\n        _10476 *= _6988;\n    }\n    else\n    {\n        bool _6999 = _6974.type != 0;\n        bool _7005;\n        if (_6999)\n        {\n            _7005 = _10477 > 0.0;\n        }\n        else\n        {\n            _7005 = _6999;\n        }\n        if (_7005)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6974.direction;\n            float _7024 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10478 = _7024;\n            _10476 *= _7024;\n        }\n    }\n    bool _7034 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7040;\n    if (_7034)\n    {\n        _7040 = _10477 > 0.0;\n    }\n    else\n    {\n        _7040 = _7034;\n    }\n    if (_7040)\n    {\n        float _7047;\n        if (_6977)\n        {\n            _7047 = 1000000000.0;\n        }\n        else\n        {\n            _7047 = _6974._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6974.direction;\n        float param_18 = _7047;\n        float _7065 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10478 *= _7065;\n        _10476 *= _7065;\n    }\n    float _7078 = _10477;\n    float _7079 = _7078 * _6948;\n    _10477 = _7079;\n    vec3 _7083 = _10476;\n    vec3 _7084 = _7083 * _6948;\n    _10476 = _7084;\n    return LightSample(_6974.direction, _7084, _7079, _10478, _6974._distance, _6974.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7118 = v - (n * dot(v, n));\n    vec3 t = _7118;\n    float _7122 = dot(_7118, _7118);\n    float l2 = _7122;\n    if (_7122 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7132;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7132 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7132 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7132;\n        l2 = dot(_7132, _7132);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7519;\n    if ((j == 0) || (j == 7))\n    {\n        _7519 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7529;\n        if ((j == 3) || (j == 4))\n        {\n            _7529 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7529 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7519 = _7529;\n    }\n    float _7550;\n    if ((j == 1) || (j == 2))\n    {\n        _7550 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7559;\n        if ((j == 5) || (j == 6))\n        {\n            _7559 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7559 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7550 = _7559;\n    }\n    return (pc + (ex * _7519)) + (ey * _7550);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7167 = dot(a, a);\n    float _7171 = dot(b, b);\n    if ((_7167 < 1.0000000195414813782625560981111e-24) || (_7171 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7185 = a * inversesqrt(_7167);\n    vec3 _7190 = b * inversesqrt(_7171);\n    float _7194 = dot(_7185, _7190);\n    float _7197 = abs(_7194);\n    float g = (((((((((((0.0416471660137176513671875 * _7197) - 0.1924748718738555908203125) * _7197) + 0.4179156124591827392578125) * _7197) - 0.616057217121124267578125) * _7197) + 0.777722418308258056640625) * _7197) - 0.999542415142059326171875) * _7197) + 1.570791721343994140625;\n    if (_7194 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7194 * _7194), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7185, _7190) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7254 = a.z > 0.0;\n    bool _7258 = b.z > 0.0;\n    if (_7254 && _7258)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7254 != _7258)\n        {\n            vec3 _7293 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7293.z = 0.0;\n            if (_7254)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7293;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7293;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7293;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7293;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7342 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7368 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7394 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7420 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7342;\n    vec3 param_1 = _7368;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7368;\n    vec3 param_7 = _7394;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7394;\n    vec3 param_13 = _7420;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7420;\n    vec3 param_19 = _7342;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7588 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7606;\n    for (int k = 0; k < (2 * _7588); k++)\n    {\n        bool _7603 = k >= _7588;\n        if (_7603)\n        {\n            _7606 = k - _7588;\n        }\n        else\n        {\n            _7606 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7588 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7652 = 2 * _7606;\n            int param_4 = _7652 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7652 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7652 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7689 = bvec4(_7603);\n        vec4 param_16 = vec4(_7689.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7689.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7689.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7689.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7700 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7603)\n        {\n            vec2 _10746 = sum;\n            _10746.y = _10746.y + _7700;\n            sum = _10746;\n        }\n        else\n        {\n            vec2 _10749 = sum;\n            _10749.x = _10749.x + _7700;\n            sum = _10749;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7724 = fa_light_base(param);\n    int param_1 = _7724;\n    int param_2 = _7724 + 1;\n    int param_3 = _7724 + 2;\n    int param_4 = _7724 + 4;\n    vec4 _7746 = fa_light_texel(param_4);\n    int param_5 = _7724 + 5;\n    vec4 _7751 = fa_light_texel(param_5);\n    int param_6 = _7724 + 6;\n    vec4 _7756 = fa_light_texel(param_6);\n    float _7757 = _7756.w;\n    vec3 _7762 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7764 = _7757 < 1.5;\n    bool _7771;\n    if (_7764)\n    {\n        _7771 = dot(normalize(fa_light_texel(param_3).xyz), _7762) >= 0.0;\n    }\n    else\n    {\n        _7771 = _7764;\n    }\n    if (_7771)\n    {\n        return vec3(0.0);\n    }\n    bool _7780 = (_7757 > 0.5) && _7764;\n    float _7784 = _7780 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7787 = _7746.xyz;\n    float _7789 = _7746.w;\n    vec3 _7795 = _7751.xyz;\n    float _7797 = _7751.w;\n    vec3 up = _7795 * (_7797 * _7784);\n    float _7803;\n    if (_7780)\n    {\n        _7803 = (3.1415927410125732421875 * _7789) * _7789;\n    }\n    else\n    {\n        _7803 = (4.0 * _7789) * _7797;\n    }\n    if (_7757 > 1.5)\n    {\n        vec3 _7829 = cross(_7787, -_7762);\n        vec3 perp = _7829;\n        float _7833 = dot(_7829, _7829);\n        vec3 _7836;\n        if (_7833 > 1.0000000133514319600180897396058e-10)\n        {\n            _7836 = perp * inversesqrt(_7833);\n        }\n        else\n        {\n            _7836 = _7795;\n        }\n        perp = _7836;\n        up = _7836 * _7797;\n    }\n    float _7857 = max(_7803, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7867 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7867;\n    vec3 param_10 = n;\n    vec3 param_11 = _7762;\n    vec3 param_12 = _7867;\n    vec3 param_13 = n;\n    vec3 param_14 = _7787 * (_7789 * _7784);\n    vec3 param_15 = _7867;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7898 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7898;\n    vec2 param_21 = _7898 + vec2(64.0, 0.0);\n    vec4 _7908 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7757;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7920 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7920.x) + (((f0 * _7908.x) + ((vec3(f90) - f0) * _7908.y)) * _7920.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7762, _7762)) + _7857) / _7857) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5688 = 1.0 / alpha;\n    return ((2.0 + _5688) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5688)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5723 = max(dot(L.nc, l), 0.0);\n    float _5729 = max(dot(L.nc, h), 0.0);\n    float _5738 = ((_5729 * _5729) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5738) * _5738)) * (0.5 / max(mix((2.0 * _5723) * L.coat_ndv, _5723 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5723)) * _5723;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7957;\n    if (L.sheen_on)\n    {\n        _7957 = L.sheen_scale;\n    }\n    else\n    {\n        _7957 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7957);\n    vec3 _7970 = normalize(l + v);\n    int param = li;\n    vec3 _7981 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7990 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7970), 0.0);\n        float param_3 = _7990;\n        float param_4 = ndv;\n        result += ((L.sheen * _7981) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7990)) * _7990) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7970;\n        float param_8 = max(dot(v, _7970), 0.0);\n        result += (_7981 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5591 = tdh / at;\n    float _5595 = bdh / ab;\n    float _5607 = ((_5591 * _5591) + (_5595 * _5595)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5607) * _5607);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5791 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5795 = max(_5791 * 0.25, 1.0);\n    float _5817 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5821 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5817) * pow(sqrt(max(1.0 - (_5817 * _5817), 0.0)), _5791)) * (_5791 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5821) * pow(sqrt(max(1.0 - (_5821 * _5821), 0.0)), _5795)) * (_5795 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5868 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5881 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5947 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5947) * _5947);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5881 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5868);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5881;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5881 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5868, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5868));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4853 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4856 = _4853.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4856 * _4856, exp2((-9.27999973297119140625) * ndv)) * _4856) + _4853.y)) + _4853.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4296 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4303 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4310 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4316 = dot(bx.xyz, d);\n    float _4320 = dot(by.xyz, d);\n    float _4324 = dot(bz.xyz, d);\n    float _4330;\n    if (_4316 > 9.9999999747524270787835121154785e-07)\n    {\n        _4330 = (1.0 - _4296) / _4316;\n    }\n    else\n    {\n        float _4344;\n        if (_4316 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4344 = ((-1.0) - _4296) / _4316;\n        }\n        else\n        {\n            _4344 = 1000000015047466219876688855040.0;\n        }\n        _4330 = _4344;\n    }\n    float tx = _4330;\n    float _4361;\n    if (_4320 > 9.9999999747524270787835121154785e-07)\n    {\n        _4361 = (1.0 - _4303) / _4320;\n    }\n    else\n    {\n        float _4374;\n        if (_4320 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4374 = ((-1.0) - _4303) / _4320;\n        }\n        else\n        {\n            _4374 = 1000000015047466219876688855040.0;\n        }\n        _4361 = _4374;\n    }\n    float ty = _4361;\n    float _4390;\n    if (_4324 > 9.9999999747524270787835121154785e-07)\n    {\n        _4390 = (1.0 - _4310) / _4324;\n    }\n    else\n    {\n        float _4403;\n        if (_4324 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4403 = ((-1.0) - _4310) / _4324;\n        }\n        else\n        {\n            _4403 = 1000000015047466219876688855040.0;\n        }\n        _4390 = _4403;\n    }\n    float _4415 = tx;\n    float _4418 = (_4415 > 0.0) ? _4415 : 1000000015047466219876688855040.0;\n    tx = _4418;\n    float _4419 = ty;\n    float _4422 = (_4419 > 0.0) ? _4419 : 1000000015047466219876688855040.0;\n    ty = _4422;\n    float _4432 = min(_4418, min(_4422, (_4390 > 0.0) ? _4390 : 1000000015047466219876688855040.0));\n    if (_4432 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4448 = (fa_world_pos + (d * _4432)) - posw.xyz;\n    vec3 _4453;\n    if (dot(_4448, _4448) > 1.0000000133514319600180897396058e-10)\n    {\n        _4453 = normalize(_4448);\n    }\n    else\n    {\n        _4453 = d;\n    }\n    return _4453;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4128;\n    if (lv == 0)\n    {\n        _4128 = 0.0;\n    }\n    else\n    {\n        _4128 = res + 2.0;\n    }\n    float _4138;\n    if (lv == 0)\n    {\n        _4138 = 0.0;\n    }\n    else\n    {\n        _4138 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4128, _4138)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4184;\n    if (res > 64.5)\n    {\n        _4184 = 5.0;\n    }\n    else\n    {\n        _4184 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4199 = clamp(rough, 0.0, 1.0) * (_4184 - 1.0);\n    int _4206 = int(min(floor(_4199), _4184 - 2.0));\n    float _4211 = _4199 - float(_4206);\n    vec3 param = d;\n    vec2 _4215 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4206;\n    vec2 param_4 = _4215;\n    vec3 _4225 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4211 < 0.00200000009499490261077880859375)\n    {\n        return _4225;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4206 + 1;\n    vec2 param_8 = _4215;\n    return mix(_4225, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4211));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4471 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4475 = _4471 > 0.0005000000237487256526947021484375;\n    bool _4482;\n    if (_4475)\n    {\n        _4482 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4482 = _4475;\n    }\n    if (_4482)\n    {\n        float _4488 = rough * rough;\n        float _4519 = 0.60000002384185791015625 * _4488;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4488)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4519, 0.0500000007450580596923828125 + _4519, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4488 * 0.60000002384185791015625)) * _4471;\n    }\n    vec4 _4583;\n    vec4 _4604;\n    vec4 _4618;\n    vec4 _4632;\n    vec4 _4646;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4471;\n        bool _4573;\n        if (_4475)\n        {\n            _4573 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4573 = _4475;\n        }\n        bool run = _4573;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4583 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4583 = fa_mesh_fs_params[47];\n            }\n            origin = _4583.xy;\n            res = _4583.z;\n            wgt = _4583.w;\n            run = _4583.w > 0.0;\n            if (t == 1)\n            {\n                _4604 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4604 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4618 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4618 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4632 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4632 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4646 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4646 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4604;\n                vec4 param_2 = _4618;\n                vec4 param_3 = _4632;\n                vec4 param_4 = _4646;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5411 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5411, _5411) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5411), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5439;\n            if (L.aniso >= 0.0)\n            {\n                _5439 = L.b;\n            }\n            else\n            {\n                _5439 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5439, v), _5439), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5470 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5470.x) + (vec3(L.f90) * _5470.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5540 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5540.x) + _5540.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6390 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6394 = fa_xm_origin(param_1);\n    vec2 _6400 = (uv * _6390) - vec2(0.5);\n    vec2 _6403 = fract(_6400);\n    vec2 _6406 = floor(_6400);\n    vec2 param_2 = _6390;\n    vec2 param_3 = _6394;\n    vec2 param_4 = _6406;\n    vec2 param_5 = _6390;\n    vec2 param_6 = _6394;\n    vec2 param_7 = _6406 + vec2(1.0, 0.0);\n    vec2 param_8 = _6390;\n    vec2 param_9 = _6394;\n    vec2 param_10 = _6406 + vec2(0.0, 1.0);\n    vec2 param_11 = _6390;\n    vec2 param_12 = _6394;\n    vec2 param_13 = _6406 + vec2(1.0);\n    vec3 _6448 = vec3(_6403.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6448), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6448), vec3(_6403.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6467 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6471 = clamp(lod, 0.0, _6467);\n    int _6475 = int(floor(_6471));\n    int param = _6475;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6485 = float(_6475);\n    float _6486 = _6471 - _6485;\n    bool _6488 = _6486 > 0.001000000047497451305389404296875;\n    bool _6495;\n    if (_6488)\n    {\n        _6495 = _6485 < _6467;\n    }\n    else\n    {\n        _6495 = _6488;\n    }\n    if (_6495)\n    {\n        int param_2 = _6475 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6486));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6521 = fa_env_brdf(param, param_1);\n    vec3 _6545 = ((vec3(1.0) - clamp((f0 * _6521.x) + (vec3(f90) * _6521.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6545;\n    float _6551 = max(s.thickness, 0.0);\n    bool _6556 = _6551 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6556)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6551);\n    }\n    bool _6581 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6587;\n    if (_6581)\n    {\n        _6587 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6587 = _6581;\n    }\n    bool _6594;\n    if (!_6587)\n    {\n        _6594 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6594 = _6587;\n    }\n    if (_6594)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6609 = vec4(fa_world_pos, 1.0);\n    float _6614 = dot(fa_mesh_fs_params[28], _6609);\n    vec2 uv0 = vec2(0.5);\n    if (_6614 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6632 = vec2(dot(fa_mesh_fs_params[26], _6609), dot(fa_mesh_fs_params[27], _6609)) / vec2(_6614);\n        float _6640;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6640 = (_6632.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6640 = 0.5 - (_6632.y * 0.5);\n        }\n        uv0 = vec2((_6632.x * 0.5) + 0.5, _6640);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6661 = fa_xm_size(param_2);\n        vec2 _6669 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6661);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6669), 0).w > 0.5)\n        {\n            int _6689 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6712 = abs(dx) > _6689;\n                    bool _6720;\n                    if (!_6712)\n                    {\n                        _6720 = abs(dy) > _6689;\n                    }\n                    else\n                    {\n                        _6720 = _6712;\n                    }\n                    if (_6720)\n                    {\n                        continue;\n                    }\n                    vec4 _6741 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6669 + vec2(float(dx), float(dy)), vec2(0.0), _6661 - vec2(1.0))), 0);\n                    if (_6741.w > 0.5)\n                    {\n                        acc += _6741.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6545 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6556)\n    {\n        vec4 _6789 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6551), 1.0);\n        float _6794 = dot(fa_mesh_fs_params[28], _6789);\n        uv = vec2(0.5);\n        if (_6794 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6811 = vec2(dot(fa_mesh_fs_params[26], _6789), dot(fa_mesh_fs_params[27], _6789)) / vec2(_6794);\n            float _6819;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6819 = (_6811.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6819 = 0.5 - (_6811.y * 0.5);\n            }\n            uv = vec2((_6811.x * 0.5) + 0.5, _6819);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3325 = int(fa_shadows[25].x + 0.5);\n    float _3335 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3340 = _3325 > 0;\n    bool _3349;\n    if (_3340)\n    {\n        int param = _3325 - 1;\n        _3349 = _3335 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3349 = _3340;\n    }\n    if (_3349)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3355 = _3325 > 1;\n        bool _3362;\n        if (_3355)\n        {\n            _3362 = _3335 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3362 = _3355;\n        }\n        if (_3362)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3368 = _3325 > 2;\n        bool _3375;\n        if (_3368)\n        {\n            _3375 = _3335 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3375 = _3368;\n        }\n        if (_3375)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3381 = _3325 > 3;\n        bool _3388;\n        if (_3381)\n        {\n            _3388 = _3335 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3388 = _3381;\n        }\n        if (_3388)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8124 = ivec2(frag) & ivec2(3);\n    int _8127 = _8124.x;\n    int _8130 = _8124.y;\n    int _8131 = _8130 & 1;\n    int _8144 = _8130 >> 1;\n    return (float((4 * ((2 * ((_8127 & 1) ^ _8131)) + _8131)) + ((2 * ((_8127 >> 1) ^ _8144)) + _8144)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8167 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8167)\n    {\n        vec3 param = c;\n        vec3 _8172 = fa_linear_to_srgb(param);\n        c = _8172;\n    }\n    float _8177 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8182;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8182 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8182 = 0.5;\n    }\n    c = floor((c * _8177) + vec3(_8182)) / vec3(_8177);\n    if (_8167)\n    {\n        vec3 param_2 = c;\n        vec3 _8208 = fa_srgb_to_linear(param_2);\n        c = _8208;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10050 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10050 = -_10050;\n    }\n    vec2 param = fa_uv;\n    vec2 _9320 = fa_retro_uv(param);\n    vec3 _9330 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10050, fa_world_tangent, _9320, fa_vertex_color, _9330, gl_FrontFacing);\n    Surface _9338 = fa_standard_surface(param_2);\n    vec3 _10081 = _9338.albedo;\n    float _10082 = _9338.alpha;\n    vec3 _10083 = _9338.normal;\n    float _10084 = _9338.metallic;\n    float _10085 = _9338.roughness;\n    float _10086 = _9338.occlusion;\n    vec3 _10087 = _9338.emission;\n    float _10088 = _9338.clearcoat;\n    float _10089 = _9338.clearcoat_roughness;\n    vec3 _10090 = _9338.sheen_color;\n    float _10091 = _9338.sheen_roughness;\n    float _10092 = _9338.anisotropy;\n    float _10093 = _9338.anisotropy_rotation;\n    float _10094 = _9338.specular;\n    float _10095 = _9338.ior;\n    vec3 _10096 = _9338.specular_color;\n    float _10097 = _9338.transmission;\n    float _10098 = _9338.thickness;\n    vec3 _10099 = _9338.attenuation_color;\n    float _10100 = _9338.attenuation_distance;\n    float _10101 = _9338.hair;\n    float _10102 = _9338.hair_shift;\n    float _10103 = _9338.hair_secondary_shift;\n    vec3 _10104 = _9338.hair_secondary_color;\n    float _10105 = _9338.hair_wrap;\n    vec2 _10106 = _9338.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10050, fa_world_tangent, _9320, fa_vertex_color, _9330, gl_FrontFacing);\n    Surface param_4 = _9338;\n    surface(param_3, param_4);\n    _10081 = param_4.albedo;\n    _10082 = param_4.alpha;\n    _10083 = param_4.normal;\n    _10084 = param_4.metallic;\n    _10085 = param_4.roughness;\n    _10086 = param_4.occlusion;\n    _10087 = param_4.emission;\n    _10088 = param_4.clearcoat;\n    _10089 = param_4.clearcoat_roughness;\n    _10090 = param_4.sheen_color;\n    _10091 = param_4.sheen_roughness;\n    _10092 = param_4.anisotropy;\n    _10093 = param_4.anisotropy_rotation;\n    _10094 = param_4.specular;\n    _10095 = param_4.ior;\n    _10096 = param_4.specular_color;\n    _10097 = param_4.transmission;\n    _10098 = param_4.thickness;\n    _10099 = param_4.attenuation_color;\n    _10100 = param_4.attenuation_distance;\n    _10101 = param_4.hair;\n    _10102 = param_4.hair_shift;\n    _10103 = param_4.hair_secondary_shift;\n    _10104 = param_4.hair_secondary_color;\n    _10105 = param_4.hair_wrap;\n    _10106 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10050;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10081 = param_7;\n    _10083 = param_8;\n    if (_10082 < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10081;\n    }\n    else\n    {\n        vec3 _9390 = normalize(_10083);\n        float _9397 = clamp(_10084, 0.0, 1.0);\n        float _9401 = clamp(_10085, 0.0500000007450580596923828125, 1.0);\n        float _9405 = _9401 * _9401;\n        float _9409 = _9405 * _9405;\n        float _9414 = max(dot(_9390, _9330), 9.9999997473787516355514526367188e-05);\n        float _9420 = 1.0 - _9397;\n        float _9421 = clamp(_10097, 0.0, 1.0) * _9420;\n        vec3 _9430 = (_10081 * _9420) * (1.0 - _9421);\n        vec3 _9437 = mix(vec3(0.039999999105930328369140625), _10081, vec3(_9397));\n        vec3 f0 = _9437;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _10050, fa_world_tangent, _9320, fa_vertex_color, _9330, gl_FrontFacing);\n        Surface param_10 = Surface(_10081, _10082, _10083, _10084, _10085, _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106);\n        vec3 param_11 = _9390;\n        vec3 param_12 = _9330;\n        float param_13 = _9397;\n        float param_14 = _9401;\n        vec3 param_15 = _9437;\n        FaLayers _9453 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9390;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9430) * _10086;\n        if (_9453.on)\n        {\n            lit *= _9453.base_scale;\n        }\n        int _9475 = fa_cl_ndir + fa_cl_local;\n        float _9540;\n        for (int ln = 0; ln < _9475; ln++)\n        {\n            int param_17 = ln;\n            int _9488 = fa_cl_light(param_17);\n            int param_18 = _9488;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9488;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10050;\n            LightSample _9504 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9512 = max(dot(_9390, _9504.direction), 0.0);\n            float _9518 = _9504.attenuation * _9504.shadow;\n            vec3 _9523 = normalize(_9504.direction + _9330);\n            float _9528 = max(dot(_9390, _9523), 0.0);\n            float _9533 = max(dot(_9330, _9523), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9453.on)\n                {\n                    _9540 = _9453.f90;\n                }\n                else\n                {\n                    _9540 = 1.0;\n                }\n                int param_22 = _9488;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9390;\n                vec3 param_25 = _9330;\n                vec3 param_26 = _9430;\n                vec3 param_27 = f0;\n                float param_28 = _9540;\n                float param_29 = _9401;\n                float param_30 = _9414;\n                float param_31 = _9518;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9453.on)\n                {\n                    FaLayers param_32 = _9453;\n                    vec3 param_33 = area;\n                    int param_34 = _9488;\n                    vec3 param_35 = _9390;\n                    vec3 param_36 = _9330;\n                    vec3 param_37 = _9504.direction;\n                    float param_38 = _9414;\n                    float param_39 = _9518;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9453.on)\n                {\n                    FaLayers param_40 = _9453;\n                    vec3 param_41 = _9430;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9390;\n                    vec3 param_44 = _9330;\n                    vec3 param_45 = _9504.direction;\n                    vec3 param_46 = _9523;\n                    float param_47 = _9512;\n                    float param_48 = _9414;\n                    float param_49 = _9528;\n                    float param_50 = _9533;\n                    float param_51 = _9405;\n                    float param_52 = _9409;\n                    int param_53 = _9488;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9518));\n                }\n                else\n                {\n                    float _9642 = ((_9528 * _9528) * (_9409 - 1.0)) + 1.0;\n                    int param_54 = _9488;\n                    lit += (((_9430 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9533, 5.0))) * (((_9409 / ((3.1415927410125732421875 * _9642) * _9642)) * (0.5 / max(mix((2.0 * _9512) * _9414, _9512 + _9414, _9405), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9512))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9512 * _9518));\n                }\n            }\n        }\n        FaLayers param_55 = _9453;\n        vec3 param_56 = _9390;\n        vec3 param_57 = _9330;\n        vec3 param_58 = f0;\n        float param_59 = _9401;\n        float param_60 = _10086;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9421 > 0.0)\n        {\n            float _9721;\n            if (_9453.on)\n            {\n                _9721 = _9453.f90;\n            }\n            else\n            {\n                _9721 = 1.0;\n            }\n            float _9729;\n            if (_9453.on)\n            {\n                _9729 = _9453.base_scale;\n            }\n            else\n            {\n                _9729 = 1.0;\n            }\n            Surface param_61 = Surface(_10081, _10082, _10083, _10084, _10085, _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106);\n            vec3 param_62 = _9390;\n            vec3 param_63 = _9330;\n            float param_64 = _9401;\n            vec3 param_65 = f0;\n            float param_66 = _9721;\n            float param_67 = _9729;\n            float param_68 = _9421;\n            float param_69 = fa_tr_blend;\n            vec3 _9753 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9753;\n        }\n        result = lit;\n    }\n    vec3 _9760 = result;\n    vec3 _9761 = _9760 + _10087;\n    result = _9761;\n    vec3 param_70 = _9761;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9770 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9777;\n    if (!_9770)\n    {\n        _9777 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9777 = _9770;\n    }\n    if (_9777)\n    {\n        vec3 _9786 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9792 = dot(_9786, fa_mesh_fs_params[9].xyz);\n        bool _9796 = fa_mesh_fs_params[9].w > 0.5;\n        float _9797;\n        if (_9796)\n        {\n            _9797 = _9792;\n        }\n        else\n        {\n            _9797 = length(_9786);\n        }\n        float _9809 = _9797 - fa_mesh_fs_params[8].x;\n        if (_9809 > 0.0)\n        {\n            float _9818 = fa_mesh_fs_params[7].w * _9809;\n            float tau = _9818 * _9818;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9834;\n                if (_9796)\n                {\n                    _9834 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9792);\n                }\n                else\n                {\n                    _9834 = fa_mesh_fs_params[0].y;\n                }\n                float _9855 = mix(_9834, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9797, 0.0, 1.0));\n                float _9859 = fa_world_pos.y - _9855;\n                float _9864 = _9855 - fa_mesh_fs_params[8].z;\n                float _9869 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9872 = _9864 <= 0.0;\n                bool _9873 = !_9872;\n                bool _9879;\n                if (_9873)\n                {\n                    _9879 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9879 = _9872;\n                }\n                float _9880;\n                if (_9879)\n                {\n                    _9880 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9880 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9864, 80.0));\n                }\n                bool _9907;\n                if (_9873)\n                {\n                    _9907 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9907 = _9872;\n                }\n                float _9908;\n                if (_9907)\n                {\n                    _9908 = fa_mesh_fs_params[8].y * _9864;\n                }\n                else\n                {\n                    _9908 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9864, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9933 = _9869 <= 0.0;\n                bool _9940;\n                if (!_9933)\n                {\n                    _9940 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9940 = _9933;\n                }\n                float _9941;\n                if (_9940)\n                {\n                    _9941 = fa_mesh_fs_params[8].y * _9869;\n                }\n                else\n                {\n                    _9941 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9869, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9968;\n                if (abs(_9859) < 0.001000000047497451305389404296875)\n                {\n                    _9968 = _9880;\n                }\n                else\n                {\n                    _9968 = (_9941 - _9908) / _9859;\n                }\n                tau += (_9809 * max(_9968, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9797 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10021 = 1.0 - fa_tr_blend;\n        result /= vec3(_10021);\n        _10082 *= _10021;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _10038 = fa_retro_depth(param_72);\n        result = _10038;\n    }\n    fa_frag_color = vec4(result, _10082);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_48",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_623",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_2366",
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
            "inst_name": "_9366",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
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
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _255 = int(fa_skin[0].x);\n    if (_255 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _290 = _255 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _290;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _290 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _290 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _164 = (dot(model[0].xyz, _160) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _164, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _164), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _67 = fa_mesh_vs_params[11].x > 0.0;\n    bool _75;\n    if (_67)\n    {\n        _75 = p.w > 0.0;\n    }\n    else\n    {\n        _75 = _67;\n    }\n    if (_75)\n    {\n        vec2 _89 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _90 = p;\n        float _93 = p.w;\n        float _104 = p.w;\n        vec2 _105 = (floor(((_90.xy / vec2(_93)) * _89) + vec2(0.5)) / _89) * _104;\n        p.x = _105.x;\n        p.y = _105.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _117;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _117 = uv * p.w;\n    }\n    else\n    {\n        _117 = uv;\n    }\n    return _117;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _384 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _512 = _384.world_pos;\n    fa_world_pos = _512;\n    fa_world_normal = _384.world_normal;\n    fa_world_tangent = _384.world_tangent;\n    fa_vertex_color = _384.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_512, 1.0);\n    vec4 _413 = fa_retro_snap(param_6);\n    vec2 param_7 = _384.uv;\n    vec4 param_8 = _413;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _413;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4964[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8108;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8108 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8108 = uv;\n    }\n    return _8108;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1648 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1655;\n    if (!_1648)\n    {\n        _1655 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1655 = _1648;\n    }\n    bool _1663;\n    if (!_1655)\n    {\n        _1663 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1663 = _1655;\n    }\n    bool _1670;\n    if (!_1663)\n    {\n        _1670 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1670 = _1663;\n    }\n    bool _1677;\n    if (!_1670)\n    {\n        _1677 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1677 = _1670;\n    }\n    if (_1677)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1687 = vec4(world_pos, 1.0);\n    float _1693 = dot(fa_mesh_fs_params[16], _1687);\n    if (!(_1693 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1715 = vec2(dot(fa_mesh_fs_params[14], _1687), dot(fa_mesh_fs_params[15], _1687)) / vec2(_1693);\n    int _1719 = int(fa_mesh_fs_params[18].x);\n    int _1723 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1723) + clamp(int(floor(((_1715.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1723 - 1)) * _1719)) + clamp(int(floor(((_1715.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1719 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1799 = fa_cluster_texel(param);\n    return ivec2(int(_1799.x), int(_1799.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6893 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6896 = fwidth(_6893);\n    bool _6899 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6906;\n    if (!_6899)\n    {\n        _6906 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6906 = _6899;\n    }\n    if (_6906)\n    {\n        fa_rt_slope = min(1.5 * _6896, 0.100000001490116119384765625 * _6893);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6922 = fa_cluster_lookup(param);\n    fa_cl_slot = _6922.x;\n    fa_cl_local = _6922.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8092 = fa_linear_to_srgb(param);\n        c = _8092;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8100 = fa_srgb_to_linear(param_1);\n            c = _8100;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _555;\n    if (i.front_facing)\n    {\n        _555 = i.world_normal;\n    }\n    else\n    {\n        _555 = -i.world_normal;\n    }\n    vec3 _579 = normalize(i.world_tangent.xyz - (_555 * dot(_555, i.world_tangent.xyz)));\n    vec3 _606 = normalize(((_579 * m.x) + ((cross(_555, _579) * i.world_tangent.w) * m.y)) + (_555 * m.z));\n    vec3 _609;\n    if (i.front_facing)\n    {\n        _609 = _606;\n    }\n    else\n    {\n        _609 = -_606;\n    }\n    return _609;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8240 = fa_tex_fix(param_2, param_3);\n    vec4 _10769 = base_t;\n    _10769.x = _8240.x;\n    _10769.y = _8240.y;\n    _10769.z = _8240.z;\n    base_t = _10769;\n    vec4 _8254 = (_10769 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10496 = i.world_normal;\n    vec2 _10519 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8289 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8289 * 2.0) - vec3(1.0);\n        bool _8296 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8303;\n        if (_8296)\n        {\n            _8303 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8303 = _8296;\n        }\n        if (_8303)\n        {\n            _10519 = m.xy;\n        }\n        else\n        {\n            vec3 _8312 = m;\n            vec2 _8314 = _8312.xy * fa_mesh_fs_params[6].x;\n            vec3 _10777 = _8312;\n            _10777.x = _8314.x;\n            _10777.y = _8314.y;\n            m = _10777;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10777;\n            _10496 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8344 = fa_tex_fix(param_12, param_13);\n    vec4 _10780 = mrt;\n    _10780.x = _8344.x;\n    _10780.y = _8344.y;\n    _10780.z = _8344.z;\n    mrt = _10780;\n    vec4 _8374 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8374.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8385 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8417 = fa_tex_fix(param_20, param_21);\n    float _10501 = fa_mesh_fs_params[20].x;\n    float _10502 = fa_mesh_fs_params[20].y;\n    float _10505 = fa_mesh_fs_params[20].z;\n    float _10504 = fa_mesh_fs_params[21].w;\n    float _10507 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10501 *= _8385.y;\n            _10502 *= _8385.z;\n            _10504 *= _8374.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10505 *= mrt.x;\n            _10507 *= mrt.w;\n        }\n    }\n    return Surface(_8254.xyz, _8254.w, _10496, clamp(fa_mesh_fs_params[5].x * _8344.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8344.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8385.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8417), _10501, _10502, fa_mesh_fs_params[21].xyz, _10504, _10505, fa_mesh_fs_params[20].w, _10507, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10519);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1879 = rect.zw - rect.xy;\n    vec2 _1883 = _1879 * atlas;\n    vec2 _1887 = ddx * _1883;\n    vec2 _1891 = ddy * _1883;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1879), clamp(0.5 * log2(max(max(dot(_1887, _1887), dot(_1891, _1891)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1924 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1931;\n    if (!_1924)\n    {\n        _1931 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1931 = _1924;\n    }\n    if (_1931)\n    {\n        return;\n    }\n    vec3 _1937 = dFdx(world_pos);\n    vec3 _1940 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1944 = fa_cluster_texel(param);\n    int _1948 = int(_1944.w);\n    if (_1948 < 1)\n    {\n        return;\n    }\n    int _1958 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1958;\n    vec4 _1962 = fa_light_texel(param_1);\n    vec2 _1965 = _1962.yz;\n    int _1969 = int(_1962.w);\n    int param_2 = _1958 + 1;\n    vec4 _1974 = fa_light_texel(param_2);\n    float _1975 = _1974.x;\n    int _1981 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1985 = int(_1944.z);\n    vec3 _2250;\n    for (int k = 0; k < _1948; k++)\n    {\n        int _1998 = _1985 + k;\n        int param_3 = _1969 + (_1998 >> 2);\n        int _2015 = (_1958 + 2) + (int(fa_light_texel(param_3)[_1998 & 3]) * 7);\n        int param_4 = _2015 + 6;\n        vec4 _2020 = fa_light_texel(param_4);\n        if (((int(_2020.w + 0.5) >> _1981) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2015;\n        vec4 _2035 = fa_light_texel(param_5);\n        int param_6 = _2015 + 1;\n        vec4 _2040 = fa_light_texel(param_6);\n        int param_7 = _2015 + 2;\n        vec4 _2045 = fa_light_texel(param_7);\n        vec3 _2048 = _2035.xyz;\n        float _2053 = dot(_2048, world_pos) + _2035.w;\n        vec3 _2055 = _2040.xyz;\n        float _2060 = dot(_2055, world_pos) + _2040.w;\n        vec3 _2062 = _2045.xyz;\n        float _2067 = dot(_2062, world_pos) + _2045.w;\n        bool _2072 = abs(_2053) > 0.5;\n        bool _2080;\n        if (!_2072)\n        {\n            _2080 = abs(_2060) > 0.5;\n        }\n        else\n        {\n            _2080 = _2072;\n        }\n        bool _2088;\n        if (!_2080)\n        {\n            _2088 = abs(_2067) > 0.5;\n        }\n        else\n        {\n            _2088 = _2080;\n        }\n        if (_2088)\n        {\n            continue;\n        }\n        float _2103 = clamp(dot(geo_normal, normalize(_2062)) * _2020.z, 0.0, 1.0);\n        if (_2103 <= 0.0)\n        {\n            continue;\n        }\n        float _2123 = (clamp((0.5 - abs(_2067)) * 10.0, 0.0, 1.0) * _2103) * _2020.x;\n        vec2 _2131 = vec2(_2053 + 0.5, 0.5 - _2060);\n        vec2 _2141 = vec2(dot(_2048, _1937), dot(_2055, _1937));\n        vec2 _2151 = vec2(dot(_2048, _1940), dot(_2055, _1940));\n        int param_8 = _2015 + 5;\n        vec4 _2156 = fa_light_texel(param_8);\n        int param_9 = _2015 + 3;\n        vec4 _2161 = fa_light_texel(param_9);\n        int param_10 = _2015 + 4;\n        vec4 _2166 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2156.xyz;\n        bool _2176 = _2161.z > _2161.x;\n        if (_2176)\n        {\n            vec4 param_11 = _2161;\n            vec2 param_12 = _2131;\n            vec2 param_13 = _1965;\n            vec2 param_14 = _2141;\n            vec2 param_15 = _2151;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1975 > 0.5) && (_1975 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2202 = fa_dc_to_linear(param_16);\n                vec4 _10596 = tx;\n                _10596.x = _2202.x;\n                _10596.y = _2202.y;\n                _10596.z = _2202.z;\n                tx = _10596;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2123 * tex_a) * _2156.w, 0.0, 1.0)));\n        if (_2166.z > _2166.x)\n        {\n            vec4 param_17 = _2166;\n            vec2 param_18 = _2131;\n            vec2 param_19 = _1965;\n            vec2 param_20 = _2141;\n            vec2 param_21 = _2151;\n            vec4 _2246 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1975 > 1.5)\n            {\n                vec3 param_22 = _2246.xyz;\n                vec3 _2256 = fa_dc_to_srgb(param_22);\n                _2250 = _2256;\n            }\n            else\n            {\n                _2250 = _2246.xyz;\n            }\n            vec3 _2265 = (_2250 * 2.0) - vec3(1.0);\n            vec2 _2270 = _2265.xy * _2020.y;\n            vec3 _2292 = (normalize(_2048) * _2270.x) + (normalize(_2055) * _2270.y);\n            vec3 _2295 = normalize(normal);\n            normal = normalize(mix(_2295, normalize((_2295 * max(_2265.z, 0.0500000007450580596923828125)) + (_2292 - (_2295 * dot(_2295, _2292)))), vec3(clamp(_2123 * (_2176 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _644 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _647;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _647 = _644 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _647 = _644 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_647)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4889 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4897 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4900 = int(_4889);\n    int _4903 = int(_4897);\n    float _4913 = _4897 - float(_4903);\n    int _4968 = (_4900 * 9) + _4903;\n    int _4988 = ((_4900 + 1) * 9) + _4903;\n    return mix(mix(_4964[_4968], _4964[_4968 + 1], _4913), mix(_4964[_4988], _4964[_4988 + 1], _4913), _4889 - float(_4900));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10405 = false;\n    float _10406 = 1.0;\n    float _10407 = 1.0;\n    float _10408 = 1.0;\n    float _10409 = 0.0;\n    float _10410 = 0.0;\n    float _10411 = 0.0;\n    float _10412 = 0.0;\n    float _10414 = 1.0;\n    bool _10415 = false;\n    vec3 _10416 = vec3(0.0);\n    float _10417 = 1.0;\n    float _10418 = 1.0;\n    float _10419 = 1.0;\n    float _10420 = 0.0;\n    float _10421 = 0.0;\n    vec3 _10422 = vec3(1.0, 0.0, 0.0);\n    vec3 _10423 = vec3(0.0, 0.0, 1.0);\n    float _10424 = 1.0;\n    float _10425 = 1.0;\n    bool _10426 = false;\n    float _10427 = 0.0;\n    vec3 _10428 = vec3(1.0, 0.0, 0.0);\n    float _10429 = 0.0;\n    float _10430 = 0.0;\n    vec3 _10431 = vec3(1.0);\n    float _10432 = 0.0;\n    float _5048 = clamp(s.specular, 0.0, 1.0);\n    float _5052 = clamp(s.ior, 1.0, 3.0);\n    bool _5057 = (_5048 != 1.0) || (_5052 != 1.5);\n    bool _5066;\n    if (!_5057)\n    {\n        _5066 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5066 = _5057;\n    }\n    if (_5066)\n    {\n        float _5074 = (_5052 - 1.0) / (_5052 + 1.0);\n        f0 = mix(min(vec3(_5074 * _5074) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5048, s.albedo, vec3(metallic));\n        _10406 = mix(_5048, 1.0, metallic);\n        _10405 = true;\n    }\n    float _5101 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5101 > 0.0)\n    {\n        float _5109 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10409 = _5101;\n        _10410 = _5109;\n        float _5116 = _5109 * _5109;\n        _10411 = _5116;\n        _10412 = _5116 * _5116;\n        float _5128 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10414 = _5128;\n        _10407 = 1.0 - (_5101 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5128, 0.0, 1.0), 5.0))));\n        _10405 = true;\n    }\n    vec3 _5147 = max(s.sheen_color, vec3(0.0));\n    float _5156 = max(_5147.x, max(_5147.y, _5147.z));\n    if (_5156 > 0.0)\n    {\n        float _5164 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10415 = true;\n        _10416 = _5147;\n        _10417 = _5164;\n        _10418 = _5164 * _5164;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5164;\n        float _5181 = fa_sheen_albedo(param, param_1);\n        _10420 = _5181;\n        _10419 = 1.0 - min(_5156 * _5181, 1.0);\n        _10405 = true;\n    }\n    _10408 = _10407 * _10419;\n    float _5200 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5200 != 0.0)\n    {\n        vec3 _5215 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5215;\n        if (dot(_5215, _5215) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5227 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5227.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5227.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5227.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5231 = t;\n        vec3 _5232 = normalize(_5231);\n        t = _5232;\n        vec3 _5257 = normalize((_5232 * cos(s.anisotropy_rotation)) + ((cross(n, _5232) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10422 = _5257;\n        _10423 = cross(n, _5257);\n        float _5267 = roughness * roughness;\n        float _5273 = mix(_5267, 1.0, _5200 * _5200);\n        bool _5275 = _5200 > 0.0;\n        _10424 = _5275 ? _5273 : _5267;\n        _10425 = _5275 ? _5267 : _5273;\n        _10421 = _5200;\n        _10405 = true;\n    }\n    float _5292 = clamp(s.hair, 0.0, 1.0);\n    if (_5292 > 0.0)\n    {\n        vec3 _5307 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5307;\n        if (dot(_5307, _5307) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5318 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5318.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5318.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5318.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5322 = t_1;\n        vec3 _5323 = normalize(_5322);\n        t_1 = _5323;\n        vec3 _5332 = cross(n, _5323) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10428 = normalize((t_1 * s.hair_flow.x) + (_5332 * s.hair_flow.y));\n        }\n        else\n        {\n            _10428 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5332 * sin(s.anisotropy_rotation)));\n        }\n        _10426 = true;\n        _10427 = _5292;\n        _10429 = clamp(s.hair_shift, -1.0, 1.0);\n        _10430 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10431 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10432 = clamp(s.hair_wrap, 0.0, 1.0) * _5292;\n        _10405 = true;\n    }\n    return FaLayers(_10405, _10406, _10407, _10408, _10409, _10410, _10411, _10412, i.world_normal, _10414, _10415, _10416, _10417, _10418, _10419, _10420, _10421, _10422, _10423, _10424, _10425, _10426, _10427, _10428, _10429, _10430, _10431, _10432);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4056 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4056;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4702 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4707 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4702 > 0.0005000000237487256526947021484375)\n    {\n        if (_4707)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4702;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4702;\n        }\n    }\n    bool _4758 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4758)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4789 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4789)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4707 || _4758) || _4789)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4076 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4079 = _4076.x;\n    float _4081 = _4076.z;\n    vec2 e = vec2(_4079, _4081);\n    if (_4076.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4081)) * ((_4079 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4079)) * ((_4081 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8540 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8545 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8550 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8555 = fa_light_texel(param_3);\n    bool _8558 = _8555.z < 0.5;\n    bool _8566;\n    if (!_8558)\n    {\n        _8566 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8566 = _8558;\n    }\n    if (_8566)\n    {\n        return vec3(0.0);\n    }\n    float _8573 = max(_8540.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8576 = _8545.xyz;\n    vec3 _8580 = _8540.xyz;\n    vec3 _8584 = (fa_world_pos - _8580) / vec3(_8573);\n    vec3 _8593 = min(_8584 + vec3(0.5), (_8576 - vec3(0.5)) - _8584);\n    float _8602 = min(_8593.x, min(_8593.y, _8593.z));\n    if (!(_8602 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8617 = _8576 - vec3(1.0);\n    vec3 _8618 = clamp(_8584, vec3(0.0), _8617);\n    vec3 _8626 = min(floor(_8618), max(_8576 - vec3(2.0), vec3(0.0)));\n    vec3 _8630 = _8618 - _8626;\n    vec3 _8641 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8573));\n    int _8646 = int(_8550.y + 0.5);\n    float _8651 = 0.3257350027561187744140625 * n.y;\n    float _8655 = 0.3257350027561187744140625 * n.z;\n    float _8659 = 0.3257350027561187744140625 * n.x;\n    float _8666 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8673 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8682 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8689 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8702 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8709 = 8 + int(_8555.w);\n    float _8736;\n    float _8749;\n    float _8763;\n    for (int k = 0; k < _8709; k++)\n    {\n        float _8722 = float(k & 1);\n        float _8726 = float((k >> 1) & 1);\n        float _8730 = float((k >> 2) & 1);\n        if (_8722 > 0.5)\n        {\n            _8736 = _8630.x;\n        }\n        else\n        {\n            _8736 = 1.0 - _8630.x;\n        }\n        if (_8726 > 0.5)\n        {\n            _8749 = _8630.y;\n        }\n        else\n        {\n            _8749 = 1.0 - _8630.y;\n        }\n        if (_8730 > 0.5)\n        {\n            _8763 = _8630.z;\n        }\n        else\n        {\n            _8763 = 1.0 - _8630.z;\n        }\n        float _8773 = (_8736 * _8749) * _8763;\n        if (!(_8773 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8786 = min(_8626 + vec3(_8722, _8726, _8730), _8617);\n        int _8806 = int(((_8550.x + _8786.x) + (_8545.x * (_8786.y + (_8545.y * _8786.z)))) + 0.5);\n        vec2 _8821 = vec2(float(_8806 % _8646) * 10.0, 1024.0 + (float(_8806 / _8646) * 11.0));\n        vec2 param_4 = _8821 + vec2(9.5, 10.5);\n        vec4 _8829 = fa_gi_fetch(param_4);\n        bool _8832 = _8829.y < 0.5;\n        bool _8841;\n        if (!_8832)\n        {\n            _8841 = _8829.x > _8555.y;\n        }\n        else\n        {\n            _8841 = _8832;\n        }\n        if (_8841)\n        {\n            continue;\n        }\n        vec3 _8853 = _8641 - (_8580 + (_8786 * _8573));\n        float _8856 = length(_8853);\n        vec3 _8862 = _8853 / vec3(max(_8856, 9.9999997473787516355514526367188e-05));\n        float _8872 = max(9.9999997473787516355514526367188e-05, (dot(-_8862, n) + 1.0) * 0.5);\n        float w = _8773 * (_8872 * _8872);\n        vec3 param_5 = _8862;\n        vec2 param_6 = (_8821 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8891 = fa_gi_fetch(param_6);\n        float _8898 = _8856 / max(_8550.z, 9.9999997473787516355514526367188e-05);\n        float _8901 = _8891.x;\n        if (_8898 > _8901)\n        {\n            float _8914 = max(_8891.y - (_8901 * _8901), 0.0);\n            float _8919 = _8898 - _8901;\n            float _8928 = _8914 / max(_8914 + (_8919 * _8919), 9.9999999600419720025001879548654e-13);\n            w *= ((_8928 * _8928) * _8928);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8821 + vec2(0.5, 10.5);\n        vec2 param_8 = _8821 + vec2(1.5, 10.5);\n        vec2 param_9 = _8821 + vec2(2.5, 10.5);\n        vec2 param_10 = _8821 + vec2(3.5, 10.5);\n        vec2 param_11 = _8821 + vec2(4.5, 10.5);\n        vec2 param_12 = _8821 + vec2(5.5, 10.5);\n        vec2 param_13 = _8821 + vec2(6.5, 10.5);\n        vec2 param_14 = _8821 + vec2(7.5, 10.5);\n        vec2 param_15 = _8821 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8651)) + (fa_gi_fetch(param_9).xyz * _8655)) + (fa_gi_fetch(param_10).xyz * _8659)) + (fa_gi_fetch(param_11).xyz * _8666)) + (fa_gi_fetch(param_12).xyz * _8673)) + (fa_gi_fetch(param_13).xyz * _8682)) + (fa_gi_fetch(param_14).xyz * _8689)) + (fa_gi_fetch(param_15).xyz * _8702)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8602 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9052;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9052 = _8555.x;\n    }\n    else\n    {\n        _9052 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8550.w * _9052);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9076 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9081 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9086 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9086) && (k < 8); k++)\n    {\n        int param = _9081 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9076;\n        vec3 _9111 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9116 = param_3 * left;\n        acc += (_9111 * _9116);\n        left -= _9116;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9145 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9145;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9187 = vec4(fa_world_pos, 1.0);\n        vec2 _9206 = vec2(dot(fa_mesh_fs_params[26], _9187), dot(fa_mesh_fs_params[27], _9187)) / vec2(max(dot(fa_mesh_fs_params[28], _9187), 9.9999997473787516355514526367188e-05));\n        float _9215;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9215 = (_9206.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9215 = 0.5 - (_9206.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9206.x * 0.5) + 0.5, _9215) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6863;\n    if (fa_lm.z > 0.5)\n    {\n        _6863 = 0.0;\n    }\n    else\n    {\n        _6863 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6874 = _6863 < 1.0;\n    bool _6880;\n    if (_6874)\n    {\n        int param = li;\n        _6880 = fa_light_baked(param);\n    }\n    else\n    {\n        _6880 = _6874;\n    }\n    return _6880 ? _6863 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _897 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _910 = (c - (ru * hx)) - p;\n        vec3 _916 = ru * (2.0 * hx);\n        float _922 = max(dot(_916, _916), 9.9999999392252902907785028219223e-09);\n        float _926 = dot(_910, _916);\n        float t = clamp((-_926) / _922, 0.0, 1.0);\n        if (_897)\n        {\n            float _941 = dot(r, _916);\n            float _947 = _922 - (_941 * _941);\n            if (abs(_947) > (9.9999997473787516355514526367188e-06 * _922))\n            {\n                t = clamp(((dot(r, _910) * _941) - _926) / _947, 0.0, 1.0);\n            }\n        }\n        return (p + _910) + (_916 * t);\n    }\n    vec3 q = p;\n    float _979 = dot(r, axis);\n    bool _987;\n    if (_897)\n    {\n        _987 = abs(_979) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _987 = _897;\n    }\n    if (_987)\n    {\n        float _997 = dot(c - p, axis) / _979;\n        if (_997 > 0.0)\n        {\n            q = p + (r * _997);\n        }\n    }\n    vec3 _1010 = q - c;\n    vec2 xy = vec2(dot(_1010, ru), dot(_1010, uu));\n    if (shape > 0.5)\n    {\n        float _1025 = length(xy);\n        if (_1025 > hx)\n        {\n            xy *= (hx / _1025);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _664 = abs(d);\n    float _666 = _664.x;\n    float _668 = _664.y;\n    bool _669 = _666 >= _668;\n    bool _677;\n    if (_669)\n    {\n        _677 = _666 >= _664.z;\n    }\n    else\n    {\n        _677 = _669;\n    }\n    int _678;\n    if (_677)\n    {\n        _678 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _692;\n        if (_668 >= _664.z)\n        {\n            _692 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _692 = (d.z > 0.0) ? 4 : 5;\n        }\n        _678 = _692;\n    }\n    return _678;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _817 = dot(d, right);\n    float _821 = dot(d, up);\n    float _832;\n    if (((_817 * _817) + (_821 * _821)) > 1.0000000133514319600180897396058e-10)\n    {\n        _832 = atan(_821, _817) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _832 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_832 - floor(_832)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1063 = fa_light_base(param);\n    bool _1067 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1063;\n    vec4 _1071 = fa_light_texel(param_1);\n    int param_2 = _1063 + 1;\n    vec4 _1076 = fa_light_texel(param_2);\n    float _1079 = _1076.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1091 = _1067 && (_1079 > 2.5);\n    fa_light_is_area = _1091;\n    bool _1093 = _1079 < 0.5;\n    vec3 l;\n    if (_1093)\n    {\n        l = normalize(_1071.xyz);\n        if (_1067)\n        {\n            int param_3 = _1063 + 6;\n            vec4 _1107 = fa_light_texel(param_3);\n            if (_1107.z > 0.5)\n            {\n                int param_4 = _1063 + 4;\n                vec4 _1117 = fa_light_texel(param_4);\n                int param_5 = _1063 + 5;\n                vec4 _1122 = fa_light_texel(param_5);\n                vec2 param_6 = _1107.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1117.xyz) * _1117.w, (-dot(world_pos, _1122.xyz)) * _1122.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1152 = _1071.xyz;\n        vec3 _1154 = _1152 - world_pos;\n        vec3 to_light = _1154;\n        float _1157 = length(_1154);\n        float reach = _1157;\n        bool front = true;\n        if (_1091)\n        {\n            int param_8 = _1063 + 7;\n            reach = max(_1157 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1063 + 4;\n            vec4 _1181 = fa_light_texel(param_9);\n            int param_10 = _1063 + 5;\n            vec4 _1186 = fa_light_texel(param_10);\n            int param_11 = _1063 + 6;\n            vec4 _1191 = fa_light_texel(param_11);\n            float _1192 = _1191.w;\n            int param_12 = _1063 + 2;\n            vec3 _1199 = normalize(fa_light_texel(param_12).xyz);\n            bool _1201 = _1192 > 1.5;\n            bool _1209;\n            if (!_1201)\n            {\n                _1209 = dot(_1199, to_light) < 0.0;\n            }\n            else\n            {\n                _1209 = _1201;\n            }\n            front = _1209;\n            vec3 r = vec3(0.0);\n            vec3 _1218 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1222 = dot(n, n) > 0.5;\n            bool _1230;\n            if (_1222)\n            {\n                _1230 = dot(_1218, _1218) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1230 = _1222;\n            }\n            if (_1230)\n            {\n                r = reflect(-normalize(_1218), normalize(n));\n            }\n            vec3 param_13 = _1152;\n            vec3 param_14 = _1199;\n            vec3 param_15 = _1181.xyz;\n            vec3 param_16 = _1186.xyz;\n            float param_17 = _1181.w;\n            float param_18 = _1186.w;\n            float param_19 = _1192;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1266 = length(to_light);\n        dist = _1266;\n        l = to_light / vec3(max(_1266, 9.9999997473787516355514526367188e-05));\n        float _1280 = reach / max(_1071.w, 0.001000000047497451305389404296875);\n        float _1286 = clamp(1.0 - (_1280 * _1280), 0.0, 1.0);\n        float _1288;\n        if (front)\n        {\n            _1288 = _1286 * _1286;\n        }\n        else\n        {\n            _1288 = 0.0;\n        }\n        atten = _1288;\n        bool _1299 = _1079 < 2.5;\n        if ((_1079 > 1.5) && _1299)\n        {\n            int param_22 = _1063 + 2;\n            vec4 _1307 = fa_light_texel(param_22);\n            float _1317 = _1307.w;\n            int param_23 = _1063 + 3;\n            vec4 _1322 = fa_light_texel(param_23);\n            float _1323 = _1322.x;\n            float cos_inner = _1323;\n            if (_1323 > 1.5)\n            {\n                cos_inner = mix(_1317, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1317, cos_inner, dot(-l, normalize(_1307.xyz)));\n        }\n        if (_1067 && (_1079 < 1.5))\n        {\n            int param_24 = _1063 + 6;\n            vec4 _1347 = fa_light_texel(param_24);\n            if (_1347.z > 0.5)\n            {\n                vec3 _1355 = -to_light;\n                int param_25 = _1063 + 4;\n                int param_26 = _1063 + 5;\n                vec3 _1369 = fa_light_texel(param_25).xyz;\n                vec3 _1373 = fa_light_texel(param_26).xyz;\n                vec3 _1382 = vec3(dot(_1355, _1369), dot(_1355, _1373), dot(_1355, cross(_1369, _1373)));\n                vec3 param_27 = _1382;\n                int _1386 = fa_cube_face(param_27);\n                int param_28 = _1386;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1413 = vec2(dot(_1382, cross(param_29, param_30)), dot(_1382, param_30)) / vec2(max(dot(_1382, param_29), 9.9999997473787516355514526367188e-05));\n                int _1417 = _1386 / 3;\n                vec2 param_31 = _1347.xy + (vec2(float(_1386 - (_1417 * 3)), float(_1417)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1413.x), 0.5 - (0.5 * _1413.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1063 + 7;\n            vec4 _1447 = fa_light_texel(param_33);\n            if (_1447.z > 0.5)\n            {\n                int param_34 = _1063 + 2;\n                int param_35 = _1063 + 4;\n                int param_36 = _1063 + 5;\n                vec2 param_37 = _1447.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1067 && _1299)\n            {\n                int param_42 = _1063 + 6;\n                vec4 _1494 = fa_light_texel(param_42);\n                int param_43 = _1063 + 7;\n                vec4 _1499 = fa_light_texel(param_43);\n                bool _1502 = _1494.z > 0.5;\n                bool _1509;\n                if (!_1502)\n                {\n                    _1509 = _1499.z > 0.5;\n                }\n                else\n                {\n                    _1509 = _1502;\n                }\n                if (_1509)\n                {\n                    int param_44 = _1063 + 2;\n                    vec4 _1516 = fa_light_texel(param_44);\n                    vec3 _1520 = normalize(_1516.xyz);\n                    int param_45 = _1063 + 4;\n                    vec4 _1525 = fa_light_texel(param_45);\n                    int param_46 = _1063 + 5;\n                    vec4 _1530 = fa_light_texel(param_46);\n                    if (_1502)\n                    {\n                        vec3 _1538 = -to_light;\n                        float _1545 = _1516.w;\n                        float _1561 = 0.5 / max(dot(_1538, _1520) * (sqrt(max(1.0 - (_1545 * _1545), 0.0)) / max(_1545, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1494.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1538, _1525.xyz) * _1561), 0.5 - (dot(_1538, _1530.xyz) * _1561));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1499.z > 0.5)\n                    {\n                        vec2 param_49 = _1499.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1520;\n                        vec3 param_52 = _1525.xyz;\n                        vec3 param_53 = _1530.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10393 = _1076.xyz * atten;\n    if (_1067)\n    {\n        _10393 *= fa_light_tint;\n    }\n    int _1630;\n    if (_1093)\n    {\n        _1630 = 0;\n    }\n    else\n    {\n        _1630 = ((_1079 > 1.5) && (_1079 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10393, atten, 1.0, dist, _1630);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2356;\n    if (i == 0)\n    {\n        _2356 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2372;\n        if (i == 1)\n        {\n            _2372 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2380;\n            if (i == 2)\n            {\n                _2380 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2380 = fa_shadows[24].w;\n            }\n            _2372 = _2380;\n        }\n        _2356 = _2372;\n    }\n    return _2356;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2413 = fa_shadow_depth(param, param_1);\n    float _2417;\n    if (conv.x < 0.5)\n    {\n        _2417 = _2413;\n    }\n    else\n    {\n        _2417 = (conv.y * conv.z) / (conv.z - (_2413 * (conv.z - conv.y)));\n    }\n    return _2417;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2463 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2469 = vec2(cos(_2463), sin(_2463));\n    vec2 dir = _2469;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2478;\n        if (k < 0.0)\n        {\n            _2478 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2478 = k;\n        }\n        float _2497 = clamp((_2478 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2516 = sqrt((float(i) + 0.5) * 0.0625) * _2497;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2516));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2530 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2530 < (zr - (_2516 * plane)))\n            {\n                sum += _2530;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2558 = sum / cnt;\n        float _2568;\n        if (k < 0.0)\n        {\n            _2568 = (-k) / max(_2558, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2568 = k;\n        }\n        radius = clamp(((max(zr - _2558, 0.0) * unit) * _2568) / texel_m, 1.5, 16.0);\n        dir = _2469;\n    }\n    float lit = 0.0;\n    int _2594 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2594; i_1++)\n    {\n        float _2613 = sqrt((float(i_1) + 0.5) / float(_2594)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2613));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2613 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2594);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2659 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2664 = clamp(dot(n, l), 0.0, 1.0);\n    float _2670 = sqrt(1.0 - (_2664 * _2664));\n    float _2678 = min(_2670 / max(_2664, 0.20000000298023223876953125), 4.0);\n    float _2683;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2683 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2683 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2708 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2683 * _2670)), 1.0);\n    float _2715 = _2708.x;\n    bool _2718 = _2715 < fa_shadows[ci * 1 + 16].x;\n    bool _2727;\n    if (!_2718)\n    {\n        _2727 = _2715 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2727 = _2718;\n    }\n    bool _2736;\n    if (!_2727)\n    {\n        _2736 = _2708.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2736 = _2727;\n    }\n    bool _2745;\n    if (!_2736)\n    {\n        _2745 = _2708.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2745 = _2736;\n    }\n    bool _2752;\n    if (!_2745)\n    {\n        _2752 = _2708.z > 1.0;\n    }\n    else\n    {\n        _2752 = _2745;\n    }\n    if (_2752)\n    {\n        return -1.0;\n    }\n    float _2760;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2760 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2760 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2708.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2708.z - ((_2760 * (1.0 + (0.5 * _2678))) / _2659);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2659;\n    float param_5 = _2659 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2678, 3.0)) * 0.5) / _2659;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3138 = int(fa_shadows[25].x + 0.5);\n    if (_3138 < 1)\n    {\n        return 1.0;\n    }\n    float _3153 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3138 - 1;\n    if (_3153 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3165 = _3138 > 1;\n    bool _3172;\n    if (_3165)\n    {\n        _3172 = _3153 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3172 = _3165;\n    }\n    if (_3172)\n    {\n        ci = 1;\n    }\n    bool _3176 = _3138 > 2;\n    bool _3183;\n    if (_3176)\n    {\n        _3183 = _3153 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3183 = _3176;\n    }\n    if (_3183)\n    {\n        ci = 2;\n    }\n    bool _3187 = _3138 > 3;\n    bool _3194;\n    if (_3187)\n    {\n        _3194 = _3153 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3194 = _3187;\n    }\n    if (_3194)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3205 = min(_3138, 4);\n    float _3246;\n    for (int c = ci; c < _3205; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3225 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3225;\n            break;\n        }\n        if (_3225 < 0.0)\n        {\n            continue;\n        }\n        s = _3225;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3246 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3246 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3265 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3246, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3153 - (fa_shadow_split_at(param_7) - _3265)) / _3265, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3297;\n        if ((ci + 1) < _3138)\n        {\n            _3297 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3297 = 1.0;\n        }\n        s = mix(s, _3297, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3405 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3411;\n    if (_3405)\n    {\n        _3411 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3411 = _3405;\n    }\n    if (_3411)\n    {\n        float _3425 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3433 = vec4(fa_world_pos, 1.0);\n        float _3439 = dot(fa_mesh_fs_params[28], _3433);\n        if (_3439 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3458 = vec2(dot(fa_mesh_fs_params[26], _3433), dot(fa_mesh_fs_params[27], _3433)) / vec2(_3439);\n            float _3463 = (_3458.x * 0.5) + 0.5;\n            float _3467;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3467 = (_3458.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3467 = 0.5 - (_3458.y * 0.5);\n            }\n            bool _3483 = _3463 >= 0.0;\n            bool _3489;\n            if (_3483)\n            {\n                _3489 = _3463 < 1.0;\n            }\n            else\n            {\n                _3489 = _3483;\n            }\n            bool _3495;\n            if (_3489)\n            {\n                _3495 = _3467 >= 0.0;\n            }\n            else\n            {\n                _3495 = _3489;\n            }\n            bool _3501;\n            if (_3495)\n            {\n                _3501 = _3467 < 1.0;\n            }\n            else\n            {\n                _3501 = _3495;\n            }\n            if (_3501)\n            {\n                vec4 _3526 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3463, _3467) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3529 = _3526.w > 0.5;\n                bool _3545;\n                if (_3529)\n                {\n                    _3545 = abs(_3425 - _3526.x) <= (((0.00200000009499490261077880859375 * _3425) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3545 = _3529;\n                }\n                if (_3545)\n                {\n                    rt_hit = true;\n                    rt_vis = _3526.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3552 = !rt_hit;\n    bool _3559;\n    if (!_3552)\n    {\n        _3559 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3559 = _3552;\n    }\n    if (_3559)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3575;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3575 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3575 = rt_vis;\n        }\n        return _3575;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3598 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3601 = _3598.w > 0.5;\n    bool _3611;\n    if (_3601)\n    {\n        _3611 = abs(d - _3598.x) <= tol;\n    }\n    else\n    {\n        _3611 = _3601;\n    }\n    if (_3611)\n    {\n        best = min(best, mod(floor(_3598.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2818 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2825;\n    if (!_2818)\n    {\n        _2825 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2825 = _2818;\n    }\n    if (_2825)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2838 = fa_light_texel(param);\n    float _2839 = _2838.x;\n    if (_2839 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2848 = int(_2839 + 0.5);\n    int param_1 = _2848;\n    vec4 _2852 = fa_light_texel(param_1);\n    int param_2 = _2848 + 1;\n    vec4 _2857 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2860 = _2852.y;\n    if (_2860 > 0.0)\n    {\n        float _2877 = 1.0 - smoothstep(0.75 * _2860, _2860, length(world - fa_shadows[27].xyz));\n        fade = _2877;\n        if (_2877 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2852.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2901 = (_2848 + 2) + (face * 6);\n    int param_4 = _2901;\n    int param_5 = _2901 + 1;\n    int param_6 = _2901 + 3;\n    vec4 _2915 = fa_light_texel(param_6);\n    int param_7 = _2901 + 4;\n    vec4 _2920 = fa_light_texel(param_7);\n    int param_8 = _2901 + 5;\n    vec4 _2925 = fa_light_texel(param_8);\n    float _2937 = _2925.x * max(dot(_2915, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2942 = clamp(dot(n, l), 0.0, 1.0);\n    float _2965 = clamp(dot(n, _2915.xyz), -1.0, 1.0);\n    float _2984 = min(sqrt(1.0 - (_2965 * _2965)) / max(abs(dot(n, world - lpos)) / max(dot(_2915, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2987 = _2857.y;\n    float _2989;\n    if (_2987 > 0.0)\n    {\n        _2989 = _2987;\n    }\n    else\n    {\n        _2989 = 1.5 * _2937;\n    }\n    vec4 _3009 = vec4(world + (n * (_2989 * sqrt(1.0 - (_2942 * _2942)))), 1.0);\n    float _3013 = dot(_2915, _3009);\n    float _3016 = _2925.y;\n    if (_3013 < _3016)\n    {\n        return 1.0;\n    }\n    vec2 _3031 = vec2(dot(fa_light_texel(param_4), _3009), dot(fa_light_texel(param_5), _3009)) / vec2(_3013);\n    float _3033 = _3031.x;\n    bool _3036 = _3033 < _2920.x;\n    bool _3045;\n    if (!_3036)\n    {\n        _3045 = _3033 > _2920.z;\n    }\n    else\n    {\n        _3045 = _3036;\n    }\n    bool _3054;\n    if (!_3045)\n    {\n        _3054 = _3031.y < _2920.y;\n    }\n    else\n    {\n        _3054 = _3045;\n    }\n    bool _3063;\n    if (!_3054)\n    {\n        _3063 = _3031.y > _2920.w;\n    }\n    else\n    {\n        _3063 = _3054;\n    }\n    if (_3063)\n    {\n        return 1.0;\n    }\n    float _3069 = _2857.x;\n    float _3071;\n    if (_3069 > 0.0)\n    {\n        _3071 = _3069;\n    }\n    else\n    {\n        _3071 = 1.5 * _2937;\n    }\n    vec2 param_9 = _3031;\n    vec4 param_10 = _2920;\n    float param_11 = _3013 - (_3071 * (1.0 + (0.5 * _2984)));\n    float param_12 = _2937;\n    float param_13 = 1.0;\n    float param_14 = _2925.z * 0.25;\n    float param_15 = (_2937 * min(_2984, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3016, _2925.z);\n    int param_17 = int(_2852.z + 0.5);\n    float param_18 = _2852.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3631 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3637;\n    if (_3631)\n    {\n        _3637 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3637 = _3631;\n    }\n    bool _3643;\n    if (_3637)\n    {\n        _3643 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3643 = _3637;\n    }\n    if (_3643)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3655 = fa_light_texel(param);\n        float _3656 = _3655.z;\n        if (_3656 > 0.5)\n        {\n            traced = true;\n            float _3669 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3675 = ((0.00200000009499490261077880859375 * _3669) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3681 = vec4(world, 1.0);\n            float _3686 = dot(fa_mesh_fs_params[28], _3681);\n            if (_3686 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3703 = vec2(dot(fa_mesh_fs_params[26], _3681), dot(fa_mesh_fs_params[27], _3681)) / vec2(_3686);\n                float _3708 = (_3703.x * 0.5) + 0.5;\n                float _3712;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3712 = (_3703.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3712 = 0.5 - (_3703.y * 0.5);\n                }\n                bool _3728 = _3708 >= 0.0;\n                bool _3734;\n                if (_3728)\n                {\n                    _3734 = _3708 < 1.0;\n                }\n                else\n                {\n                    _3734 = _3728;\n                }\n                bool _3740;\n                if (_3734)\n                {\n                    _3740 = _3712 >= 0.0;\n                }\n                else\n                {\n                    _3740 = _3734;\n                }\n                bool _3746;\n                if (_3740)\n                {\n                    _3746 = _3712 < 1.0;\n                }\n                else\n                {\n                    _3746 = _3740;\n                }\n                if (_3746)\n                {\n                    ivec2 _3753 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3764 = clamp(ivec2(vec2(_3708, _3712) * fa_mesh_fs_params[24].zw), ivec2(0), _3753 - ivec2(1));\n                    float _3768;\n                    if (_3656 < 1.5)\n                    {\n                        _3768 = 1.0;\n                    }\n                    else\n                    {\n                        _3768 = (_3656 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3783 = texelFetch(fa_screen_tex_fa_shadow_smp, _3764, 0);\n                    bool _3786 = _3783.w > 0.5;\n                    bool _3796;\n                    if (_3786)\n                    {\n                        _3796 = abs(_3669 - _3783.x) <= _3675;\n                    }\n                    else\n                    {\n                        _3796 = _3786;\n                    }\n                    if (_3796)\n                    {\n                        best = mod(floor(_3783.z / _3768), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3764 + ivec2(-1);\n                        ivec2 param_2 = _3753;\n                        float param_3 = _3669;\n                        float param_4 = _3675;\n                        float param_5 = _3768;\n                        float param_6 = best;\n                        float _3822 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3822;\n                        ivec2 param_7 = _3764 + ivec2(0, -1);\n                        ivec2 param_8 = _3753;\n                        float param_9 = _3669;\n                        float param_10 = _3675;\n                        float param_11 = _3768;\n                        float param_12 = _3822;\n                        float _3837 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3837;\n                        ivec2 param_13 = _3764 + ivec2(1, -1);\n                        ivec2 param_14 = _3753;\n                        float param_15 = _3669;\n                        float param_16 = _3675;\n                        float param_17 = _3768;\n                        float param_18 = _3837;\n                        float _3852 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3852;\n                        ivec2 param_19 = _3764 + ivec2(-1, 0);\n                        ivec2 param_20 = _3753;\n                        float param_21 = _3669;\n                        float param_22 = _3675;\n                        float param_23 = _3768;\n                        float param_24 = _3852;\n                        float _3867 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3867;\n                        ivec2 param_25 = _3764 + ivec2(1, 0);\n                        ivec2 param_26 = _3753;\n                        float param_27 = _3669;\n                        float param_28 = _3675;\n                        float param_29 = _3768;\n                        float param_30 = _3867;\n                        float _3882 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3882;\n                        ivec2 param_31 = _3764 + ivec2(-1, 1);\n                        ivec2 param_32 = _3753;\n                        float param_33 = _3669;\n                        float param_34 = _3675;\n                        float param_35 = _3768;\n                        float param_36 = _3882;\n                        float _3897 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3897;\n                        ivec2 param_37 = _3764 + ivec2(0, 1);\n                        ivec2 param_38 = _3753;\n                        float param_39 = _3669;\n                        float param_40 = _3675;\n                        float param_41 = _3768;\n                        float param_42 = _3897;\n                        float _3912 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3912;\n                        ivec2 param_43 = _3764 + ivec2(1);\n                        ivec2 param_44 = _3753;\n                        float param_45 = _3669;\n                        float param_46 = _3675;\n                        float param_47 = _3768;\n                        float param_48 = _3912;\n                        float _3927 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3927;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3930 = !traced;\n    bool _3937;\n    if (!_3930)\n    {\n        _3937 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3937 = _3930;\n    }\n    if (_3937)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6077 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6084;\n    if (!_6077)\n    {\n        _6084 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6084 = _6077;\n    }\n    if (_6084)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6097 = fa_light_texel(param);\n    float _6098 = _6097.y;\n    float len = _6098;\n    if (_6098 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6110 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6119 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6110);\n    if (_6119 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6125 = len;\n    float _6128 = min(_6125, 0.89999997615814208984375 * dist);\n    len = _6128;\n    float _6133 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6110);\n    float _6138 = _6133 + (0.5 * _6128);\n    vec3 _6144 = world + (gn * _6133);\n    float _6146 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6207;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6161 = (float(k) + _6146) * 0.083333335816860198974609375;\n        vec3 _6169 = _6144 + (l * (_6161 * len));\n        vec4 _6175 = vec4(_6169, 1.0);\n        float _6180 = dot(fa_mesh_fs_params[28], _6175);\n        if (_6180 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6198 = vec2(dot(fa_mesh_fs_params[26], _6175), dot(fa_mesh_fs_params[27], _6175)) / vec2(_6180);\n        float _6202 = _6198.x * 0.5;\n        float _6203 = _6202 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6207 = (_6198.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6207 = 0.5 - (_6198.y * 0.5);\n        }\n        bool _6223 = _6203 < 0.0;\n        bool _6230;\n        if (!_6223)\n        {\n            _6230 = _6203 >= 1.0;\n        }\n        else\n        {\n            _6230 = _6223;\n        }\n        bool _6237;\n        if (!_6230)\n        {\n            _6237 = _6207 < 0.0;\n        }\n        else\n        {\n            _6237 = _6230;\n        }\n        bool _6244;\n        if (!_6237)\n        {\n            _6244 = _6207 >= 1.0;\n        }\n        else\n        {\n            _6244 = _6237;\n        }\n        if (_6244)\n        {\n            break;\n        }\n        vec4 _6268 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6203, _6207) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6268.w < 0.5)\n        {\n            continue;\n        }\n        float _6286 = (dot(fa_mesh_fs_params[29].xyz, _6169) + fa_mesh_fs_params[29].w) - _6268.x;\n        if ((_6286 > _6133) && (_6286 < _6138))\n        {\n            occ = max(occ, (1.0 - (_6161 * _6161)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6203, 0.5 - _6202), min(_6207, 1.0 - _6207))));\n        }\n    }\n    return 1.0 - (occ * _6119);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6948 = fa_baked_keep(param);\n    if (_6948 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6974 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10476 = _6974.color;\n    float _10477 = _6974.attenuation;\n    float _10478 = _6974.shadow;\n    bool _6977 = _6974.type == 0;\n    if (_6977 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6974.direction;\n        float _6988 = fa_shadow_factor(param_5, param_6);\n        _10478 = _6988;\n        _10476 *= _6988;\n    }\n    else\n    {\n        bool _6999 = _6974.type != 0;\n        bool _7005;\n        if (_6999)\n        {\n            _7005 = _10477 > 0.0;\n        }\n        else\n        {\n            _7005 = _6999;\n        }\n        if (_7005)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6974.direction;\n            float _7024 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10478 = _7024;\n            _10476 *= _7024;\n        }\n    }\n    bool _7034 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7040;\n    if (_7034)\n    {\n        _7040 = _10477 > 0.0;\n    }\n    else\n    {\n        _7040 = _7034;\n    }\n    if (_7040)\n    {\n        float _7047;\n        if (_6977)\n        {\n            _7047 = 1000000000.0;\n        }\n        else\n        {\n            _7047 = _6974._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6974.direction;\n        float param_18 = _7047;\n        float _7065 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10478 *= _7065;\n        _10476 *= _7065;\n    }\n    float _7078 = _10477;\n    float _7079 = _7078 * _6948;\n    _10477 = _7079;\n    vec3 _7083 = _10476;\n    vec3 _7084 = _7083 * _6948;\n    _10476 = _7084;\n    return LightSample(_6974.direction, _7084, _7079, _10478, _6974._distance, _6974.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7118 = v - (n * dot(v, n));\n    vec3 t = _7118;\n    float _7122 = dot(_7118, _7118);\n    float l2 = _7122;\n    if (_7122 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7132;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7132 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7132 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7132;\n        l2 = dot(_7132, _7132);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7519;\n    if ((j == 0) || (j == 7))\n    {\n        _7519 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7529;\n        if ((j == 3) || (j == 4))\n        {\n            _7529 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7529 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7519 = _7529;\n    }\n    float _7550;\n    if ((j == 1) || (j == 2))\n    {\n        _7550 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7559;\n        if ((j == 5) || (j == 6))\n        {\n            _7559 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7559 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7550 = _7559;\n    }\n    return (pc + (ex * _7519)) + (ey * _7550);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7167 = dot(a, a);\n    float _7171 = dot(b, b);\n    if ((_7167 < 1.0000000195414813782625560981111e-24) || (_7171 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7185 = a * inversesqrt(_7167);\n    vec3 _7190 = b * inversesqrt(_7171);\n    float _7194 = dot(_7185, _7190);\n    float _7197 = abs(_7194);\n    float g = (((((((((((0.0416471660137176513671875 * _7197) - 0.1924748718738555908203125) * _7197) + 0.4179156124591827392578125) * _7197) - 0.616057217121124267578125) * _7197) + 0.777722418308258056640625) * _7197) - 0.999542415142059326171875) * _7197) + 1.570791721343994140625;\n    if (_7194 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7194 * _7194), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7185, _7190) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7254 = a.z > 0.0;\n    bool _7258 = b.z > 0.0;\n    if (_7254 && _7258)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7254 != _7258)\n        {\n            vec3 _7293 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7293.z = 0.0;\n            if (_7254)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7293;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7293;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7293;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7293;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7342 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7368 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7394 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7420 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7342;\n    vec3 param_1 = _7368;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7368;\n    vec3 param_7 = _7394;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7394;\n    vec3 param_13 = _7420;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7420;\n    vec3 param_19 = _7342;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7588 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7606;\n    for (int k = 0; k < (2 * _7588); k++)\n    {\n        bool _7603 = k >= _7588;\n        if (_7603)\n        {\n            _7606 = k - _7588;\n        }\n        else\n        {\n            _7606 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7588 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7652 = 2 * _7606;\n            int param_4 = _7652 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7652 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7652 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7689 = bvec4(_7603);\n        vec4 param_16 = vec4(_7689.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7689.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7689.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7689.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7700 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7603)\n        {\n            vec2 _10746 = sum;\n            _10746.y = _10746.y + _7700;\n            sum = _10746;\n        }\n        else\n        {\n            vec2 _10749 = sum;\n            _10749.x = _10749.x + _7700;\n            sum = _10749;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7724 = fa_light_base(param);\n    int param_1 = _7724;\n    int param_2 = _7724 + 1;\n    int param_3 = _7724 + 2;\n    int param_4 = _7724 + 4;\n    vec4 _7746 = fa_light_texel(param_4);\n    int param_5 = _7724 + 5;\n    vec4 _7751 = fa_light_texel(param_5);\n    int param_6 = _7724 + 6;\n    vec4 _7756 = fa_light_texel(param_6);\n    float _7757 = _7756.w;\n    vec3 _7762 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7764 = _7757 < 1.5;\n    bool _7771;\n    if (_7764)\n    {\n        _7771 = dot(normalize(fa_light_texel(param_3).xyz), _7762) >= 0.0;\n    }\n    else\n    {\n        _7771 = _7764;\n    }\n    if (_7771)\n    {\n        return vec3(0.0);\n    }\n    bool _7780 = (_7757 > 0.5) && _7764;\n    float _7784 = _7780 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7787 = _7746.xyz;\n    float _7789 = _7746.w;\n    vec3 _7795 = _7751.xyz;\n    float _7797 = _7751.w;\n    vec3 up = _7795 * (_7797 * _7784);\n    float _7803;\n    if (_7780)\n    {\n        _7803 = (3.1415927410125732421875 * _7789) * _7789;\n    }\n    else\n    {\n        _7803 = (4.0 * _7789) * _7797;\n    }\n    if (_7757 > 1.5)\n    {\n        vec3 _7829 = cross(_7787, -_7762);\n        vec3 perp = _7829;\n        float _7833 = dot(_7829, _7829);\n        vec3 _7836;\n        if (_7833 > 1.0000000133514319600180897396058e-10)\n        {\n            _7836 = perp * inversesqrt(_7833);\n        }\n        else\n        {\n            _7836 = _7795;\n        }\n        perp = _7836;\n        up = _7836 * _7797;\n    }\n    float _7857 = max(_7803, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7867 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7867;\n    vec3 param_10 = n;\n    vec3 param_11 = _7762;\n    vec3 param_12 = _7867;\n    vec3 param_13 = n;\n    vec3 param_14 = _7787 * (_7789 * _7784);\n    vec3 param_15 = _7867;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7898 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7898;\n    vec2 param_21 = _7898 + vec2(64.0, 0.0);\n    vec4 _7908 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7757;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7920 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7920.x) + (((f0 * _7908.x) + ((vec3(f90) - f0) * _7908.y)) * _7920.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7762, _7762)) + _7857) / _7857) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5688 = 1.0 / alpha;\n    return ((2.0 + _5688) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5688)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5723 = max(dot(L.nc, l), 0.0);\n    float _5729 = max(dot(L.nc, h), 0.0);\n    float _5738 = ((_5729 * _5729) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5738) * _5738)) * (0.5 / max(mix((2.0 * _5723) * L.coat_ndv, _5723 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5723)) * _5723;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7957;\n    if (L.sheen_on)\n    {\n        _7957 = L.sheen_scale;\n    }\n    else\n    {\n        _7957 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7957);\n    vec3 _7970 = normalize(l + v);\n    int param = li;\n    vec3 _7981 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7990 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7970), 0.0);\n        float param_3 = _7990;\n        float param_4 = ndv;\n        result += ((L.sheen * _7981) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7990)) * _7990) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7970;\n        float param_8 = max(dot(v, _7970), 0.0);\n        result += (_7981 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5591 = tdh / at;\n    float _5595 = bdh / ab;\n    float _5607 = ((_5591 * _5591) + (_5595 * _5595)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5607) * _5607);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5791 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5795 = max(_5791 * 0.25, 1.0);\n    float _5817 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5821 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5817) * pow(sqrt(max(1.0 - (_5817 * _5817), 0.0)), _5791)) * (_5791 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5821) * pow(sqrt(max(1.0 - (_5821 * _5821), 0.0)), _5795)) * (_5795 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5868 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5881 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5947 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5947) * _5947);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5881 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5868);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5881;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5881 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5868, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5868));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4853 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4856 = _4853.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4856 * _4856, exp2((-9.27999973297119140625) * ndv)) * _4856) + _4853.y)) + _4853.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4296 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4303 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4310 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4316 = dot(bx.xyz, d);\n    float _4320 = dot(by.xyz, d);\n    float _4324 = dot(bz.xyz, d);\n    float _4330;\n    if (_4316 > 9.9999999747524270787835121154785e-07)\n    {\n        _4330 = (1.0 - _4296) / _4316;\n    }\n    else\n    {\n        float _4344;\n        if (_4316 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4344 = ((-1.0) - _4296) / _4316;\n        }\n        else\n        {\n            _4344 = 1000000015047466219876688855040.0;\n        }\n        _4330 = _4344;\n    }\n    float tx = _4330;\n    float _4361;\n    if (_4320 > 9.9999999747524270787835121154785e-07)\n    {\n        _4361 = (1.0 - _4303) / _4320;\n    }\n    else\n    {\n        float _4374;\n        if (_4320 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4374 = ((-1.0) - _4303) / _4320;\n        }\n        else\n        {\n            _4374 = 1000000015047466219876688855040.0;\n        }\n        _4361 = _4374;\n    }\n    float ty = _4361;\n    float _4390;\n    if (_4324 > 9.9999999747524270787835121154785e-07)\n    {\n        _4390 = (1.0 - _4310) / _4324;\n    }\n    else\n    {\n        float _4403;\n        if (_4324 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4403 = ((-1.0) - _4310) / _4324;\n        }\n        else\n        {\n            _4403 = 1000000015047466219876688855040.0;\n        }\n        _4390 = _4403;\n    }\n    float _4415 = tx;\n    float _4418 = (_4415 > 0.0) ? _4415 : 1000000015047466219876688855040.0;\n    tx = _4418;\n    float _4419 = ty;\n    float _4422 = (_4419 > 0.0) ? _4419 : 1000000015047466219876688855040.0;\n    ty = _4422;\n    float _4432 = min(_4418, min(_4422, (_4390 > 0.0) ? _4390 : 1000000015047466219876688855040.0));\n    if (_4432 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4448 = (fa_world_pos + (d * _4432)) - posw.xyz;\n    vec3 _4453;\n    if (dot(_4448, _4448) > 1.0000000133514319600180897396058e-10)\n    {\n        _4453 = normalize(_4448);\n    }\n    else\n    {\n        _4453 = d;\n    }\n    return _4453;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4128;\n    if (lv == 0)\n    {\n        _4128 = 0.0;\n    }\n    else\n    {\n        _4128 = res + 2.0;\n    }\n    float _4138;\n    if (lv == 0)\n    {\n        _4138 = 0.0;\n    }\n    else\n    {\n        _4138 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4128, _4138)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4184;\n    if (res > 64.5)\n    {\n        _4184 = 5.0;\n    }\n    else\n    {\n        _4184 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4199 = clamp(rough, 0.0, 1.0) * (_4184 - 1.0);\n    int _4206 = int(min(floor(_4199), _4184 - 2.0));\n    float _4211 = _4199 - float(_4206);\n    vec3 param = d;\n    vec2 _4215 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4206;\n    vec2 param_4 = _4215;\n    vec3 _4225 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4211 < 0.00200000009499490261077880859375)\n    {\n        return _4225;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4206 + 1;\n    vec2 param_8 = _4215;\n    return mix(_4225, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4211));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4471 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4475 = _4471 > 0.0005000000237487256526947021484375;\n    bool _4482;\n    if (_4475)\n    {\n        _4482 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4482 = _4475;\n    }\n    if (_4482)\n    {\n        float _4488 = rough * rough;\n        float _4519 = 0.60000002384185791015625 * _4488;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4488)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4519, 0.0500000007450580596923828125 + _4519, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4488 * 0.60000002384185791015625)) * _4471;\n    }\n    vec4 _4583;\n    vec4 _4604;\n    vec4 _4618;\n    vec4 _4632;\n    vec4 _4646;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4471;\n        bool _4573;\n        if (_4475)\n        {\n            _4573 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4573 = _4475;\n        }\n        bool run = _4573;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4583 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4583 = fa_mesh_fs_params[47];\n            }\n            origin = _4583.xy;\n            res = _4583.z;\n            wgt = _4583.w;\n            run = _4583.w > 0.0;\n            if (t == 1)\n            {\n                _4604 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4604 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4618 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4618 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4632 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4632 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4646 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4646 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4604;\n                vec4 param_2 = _4618;\n                vec4 param_3 = _4632;\n                vec4 param_4 = _4646;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5411 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5411, _5411) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5411), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5439;\n            if (L.aniso >= 0.0)\n            {\n                _5439 = L.b;\n            }\n            else\n            {\n                _5439 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5439, v), _5439), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5470 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5470.x) + (vec3(L.f90) * _5470.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5540 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5540.x) + _5540.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6390 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6394 = fa_xm_origin(param_1);\n    vec2 _6400 = (uv * _6390) - vec2(0.5);\n    vec2 _6403 = fract(_6400);\n    vec2 _6406 = floor(_6400);\n    vec2 param_2 = _6390;\n    vec2 param_3 = _6394;\n    vec2 param_4 = _6406;\n    vec2 param_5 = _6390;\n    vec2 param_6 = _6394;\n    vec2 param_7 = _6406 + vec2(1.0, 0.0);\n    vec2 param_8 = _6390;\n    vec2 param_9 = _6394;\n    vec2 param_10 = _6406 + vec2(0.0, 1.0);\n    vec2 param_11 = _6390;\n    vec2 param_12 = _6394;\n    vec2 param_13 = _6406 + vec2(1.0);\n    vec3 _6448 = vec3(_6403.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6448), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6448), vec3(_6403.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6467 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6471 = clamp(lod, 0.0, _6467);\n    int _6475 = int(floor(_6471));\n    int param = _6475;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6485 = float(_6475);\n    float _6486 = _6471 - _6485;\n    bool _6488 = _6486 > 0.001000000047497451305389404296875;\n    bool _6495;\n    if (_6488)\n    {\n        _6495 = _6485 < _6467;\n    }\n    else\n    {\n        _6495 = _6488;\n    }\n    if (_6495)\n    {\n        int param_2 = _6475 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6486));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6521 = fa_env_brdf(param, param_1);\n    vec3 _6545 = ((vec3(1.0) - clamp((f0 * _6521.x) + (vec3(f90) * _6521.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6545;\n    float _6551 = max(s.thickness, 0.0);\n    bool _6556 = _6551 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6556)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6551);\n    }\n    bool _6581 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6587;\n    if (_6581)\n    {\n        _6587 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6587 = _6581;\n    }\n    bool _6594;\n    if (!_6587)\n    {\n        _6594 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6594 = _6587;\n    }\n    if (_6594)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6609 = vec4(fa_world_pos, 1.0);\n    float _6614 = dot(fa_mesh_fs_params[28], _6609);\n    vec2 uv0 = vec2(0.5);\n    if (_6614 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6632 = vec2(dot(fa_mesh_fs_params[26], _6609), dot(fa_mesh_fs_params[27], _6609)) / vec2(_6614);\n        float _6640;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6640 = (_6632.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6640 = 0.5 - (_6632.y * 0.5);\n        }\n        uv0 = vec2((_6632.x * 0.5) + 0.5, _6640);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6661 = fa_xm_size(param_2);\n        vec2 _6669 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6661);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6669), 0).w > 0.5)\n        {\n            int _6689 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6712 = abs(dx) > _6689;\n                    bool _6720;\n                    if (!_6712)\n                    {\n                        _6720 = abs(dy) > _6689;\n                    }\n                    else\n                    {\n                        _6720 = _6712;\n                    }\n                    if (_6720)\n                    {\n                        continue;\n                    }\n                    vec4 _6741 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6669 + vec2(float(dx), float(dy)), vec2(0.0), _6661 - vec2(1.0))), 0);\n                    if (_6741.w > 0.5)\n                    {\n                        acc += _6741.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6545 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6556)\n    {\n        vec4 _6789 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6551), 1.0);\n        float _6794 = dot(fa_mesh_fs_params[28], _6789);\n        uv = vec2(0.5);\n        if (_6794 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6811 = vec2(dot(fa_mesh_fs_params[26], _6789), dot(fa_mesh_fs_params[27], _6789)) / vec2(_6794);\n            float _6819;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6819 = (_6811.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6819 = 0.5 - (_6811.y * 0.5);\n            }\n            uv = vec2((_6811.x * 0.5) + 0.5, _6819);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3325 = int(fa_shadows[25].x + 0.5);\n    float _3335 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3340 = _3325 > 0;\n    bool _3349;\n    if (_3340)\n    {\n        int param = _3325 - 1;\n        _3349 = _3335 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3349 = _3340;\n    }\n    if (_3349)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3355 = _3325 > 1;\n        bool _3362;\n        if (_3355)\n        {\n            _3362 = _3335 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3362 = _3355;\n        }\n        if (_3362)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3368 = _3325 > 2;\n        bool _3375;\n        if (_3368)\n        {\n            _3375 = _3335 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3375 = _3368;\n        }\n        if (_3375)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3381 = _3325 > 3;\n        bool _3388;\n        if (_3381)\n        {\n            _3388 = _3335 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3388 = _3381;\n        }\n        if (_3388)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8124 = ivec2(frag) & ivec2(3);\n    int _8127 = _8124.x;\n    int _8130 = _8124.y;\n    int _8131 = _8130 & 1;\n    int _8144 = _8130 >> 1;\n    return (float((4 * ((2 * ((_8127 & 1) ^ _8131)) + _8131)) + ((2 * ((_8127 >> 1) ^ _8144)) + _8144)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8167 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8167)\n    {\n        vec3 param = c;\n        vec3 _8172 = fa_linear_to_srgb(param);\n        c = _8172;\n    }\n    float _8177 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8182;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8182 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8182 = 0.5;\n    }\n    c = floor((c * _8177) + vec3(_8182)) / vec3(_8177);\n    if (_8167)\n    {\n        vec3 param_2 = c;\n        vec3 _8208 = fa_srgb_to_linear(param_2);\n        c = _8208;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10050 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10050 = -_10050;\n    }\n    vec2 param = fa_uv;\n    vec2 _9320 = fa_retro_uv(param);\n    vec3 _9330 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10050, fa_world_tangent, _9320, fa_vertex_color, _9330, gl_FrontFacing);\n    Surface _9338 = fa_standard_surface(param_2);\n    vec3 _10081 = _9338.albedo;\n    float _10082 = _9338.alpha;\n    vec3 _10083 = _9338.normal;\n    float _10084 = _9338.metallic;\n    float _10085 = _9338.roughness;\n    float _10086 = _9338.occlusion;\n    vec3 _10087 = _9338.emission;\n    float _10088 = _9338.clearcoat;\n    float _10089 = _9338.clearcoat_roughness;\n    vec3 _10090 = _9338.sheen_color;\n    float _10091 = _9338.sheen_roughness;\n    float _10092 = _9338.anisotropy;\n    float _10093 = _9338.anisotropy_rotation;\n    float _10094 = _9338.specular;\n    float _10095 = _9338.ior;\n    vec3 _10096 = _9338.specular_color;\n    float _10097 = _9338.transmission;\n    float _10098 = _9338.thickness;\n    vec3 _10099 = _9338.attenuation_color;\n    float _10100 = _9338.attenuation_distance;\n    float _10101 = _9338.hair;\n    float _10102 = _9338.hair_shift;\n    float _10103 = _9338.hair_secondary_shift;\n    vec3 _10104 = _9338.hair_secondary_color;\n    float _10105 = _9338.hair_wrap;\n    vec2 _10106 = _9338.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10050, fa_world_tangent, _9320, fa_vertex_color, _9330, gl_FrontFacing);\n    Surface param_4 = _9338;\n    surface(param_3, param_4);\n    _10081 = param_4.albedo;\n    _10082 = param_4.alpha;\n    _10083 = param_4.normal;\n    _10084 = param_4.metallic;\n    _10085 = param_4.roughness;\n    _10086 = param_4.occlusion;\n    _10087 = param_4.emission;\n    _10088 = param_4.clearcoat;\n    _10089 = param_4.clearcoat_roughness;\n    _10090 = param_4.sheen_color;\n    _10091 = param_4.sheen_roughness;\n    _10092 = param_4.anisotropy;\n    _10093 = param_4.anisotropy_rotation;\n    _10094 = param_4.specular;\n    _10095 = param_4.ior;\n    _10096 = param_4.specular_color;\n    _10097 = param_4.transmission;\n    _10098 = param_4.thickness;\n    _10099 = param_4.attenuation_color;\n    _10100 = param_4.attenuation_distance;\n    _10101 = param_4.hair;\n    _10102 = param_4.hair_shift;\n    _10103 = param_4.hair_secondary_shift;\n    _10104 = param_4.hair_secondary_color;\n    _10105 = param_4.hair_wrap;\n    _10106 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10050;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10081 = param_7;\n    _10083 = param_8;\n    if (_10082 < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10081;\n    }\n    else\n    {\n        vec3 _9390 = normalize(_10083);\n        float _9397 = clamp(_10084, 0.0, 1.0);\n        float _9401 = clamp(_10085, 0.0500000007450580596923828125, 1.0);\n        float _9405 = _9401 * _9401;\n        float _9409 = _9405 * _9405;\n        float _9414 = max(dot(_9390, _9330), 9.9999997473787516355514526367188e-05);\n        float _9420 = 1.0 - _9397;\n        float _9421 = clamp(_10097, 0.0, 1.0) * _9420;\n        vec3 _9430 = (_10081 * _9420) * (1.0 - _9421);\n        vec3 _9437 = mix(vec3(0.039999999105930328369140625), _10081, vec3(_9397));\n        vec3 f0 = _9437;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _10050, fa_world_tangent, _9320, fa_vertex_color, _9330, gl_FrontFacing);\n        Surface param_10 = Surface(_10081, _10082, _10083, _10084, _10085, _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106);\n        vec3 param_11 = _9390;\n        vec3 param_12 = _9330;\n        float param_13 = _9397;\n        float param_14 = _9401;\n        vec3 param_15 = _9437;\n        FaLayers _9453 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9390;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9430) * _10086;\n        if (_9453.on)\n        {\n            lit *= _9453.base_scale;\n        }\n        int _9475 = fa_cl_ndir + fa_cl_local;\n        float _9540;\n        for (int ln = 0; ln < _9475; ln++)\n        {\n            int param_17 = ln;\n            int _9488 = fa_cl_light(param_17);\n            int param_18 = _9488;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9488;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10050;\n            LightSample _9504 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9512 = max(dot(_9390, _9504.direction), 0.0);\n            float _9518 = _9504.attenuation * _9504.shadow;\n            vec3 _9523 = normalize(_9504.direction + _9330);\n            float _9528 = max(dot(_9390, _9523), 0.0);\n            float _9533 = max(dot(_9330, _9523), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9453.on)\n                {\n                    _9540 = _9453.f90;\n                }\n                else\n                {\n                    _9540 = 1.0;\n                }\n                int param_22 = _9488;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9390;\n                vec3 param_25 = _9330;\n                vec3 param_26 = _9430;\n                vec3 param_27 = f0;\n                float param_28 = _9540;\n                float param_29 = _9401;\n                float param_30 = _9414;\n                float param_31 = _9518;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9453.on)\n                {\n                    FaLayers param_32 = _9453;\n                    vec3 param_33 = area;\n                    int param_34 = _9488;\n                    vec3 param_35 = _9390;\n                    vec3 param_36 = _9330;\n                    vec3 param_37 = _9504.direction;\n                    float param_38 = _9414;\n                    float param_39 = _9518;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9453.on)\n                {\n                    FaLayers param_40 = _9453;\n                    vec3 param_41 = _9430;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9390;\n                    vec3 param_44 = _9330;\n                    vec3 param_45 = _9504.direction;\n                    vec3 param_46 = _9523;\n                    float param_47 = _9512;\n                    float param_48 = _9414;\n                    float param_49 = _9528;\n                    float param_50 = _9533;\n                    float param_51 = _9405;\n                    float param_52 = _9409;\n                    int param_53 = _9488;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9518));\n                }\n                else\n                {\n                    float _9642 = ((_9528 * _9528) * (_9409 - 1.0)) + 1.0;\n                    int param_54 = _9488;\n                    lit += (((_9430 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9533, 5.0))) * (((_9409 / ((3.1415927410125732421875 * _9642) * _9642)) * (0.5 / max(mix((2.0 * _9512) * _9414, _9512 + _9414, _9405), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9512))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9512 * _9518));\n                }\n            }\n        }\n        FaLayers param_55 = _9453;\n        vec3 param_56 = _9390;\n        vec3 param_57 = _9330;\n        vec3 param_58 = f0;\n        float param_59 = _9401;\n        float param_60 = _10086;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9421 > 0.0)\n        {\n            float _9721;\n            if (_9453.on)\n            {\n                _9721 = _9453.f90;\n            }\n            else\n            {\n                _9721 = 1.0;\n            }\n            float _9729;\n            if (_9453.on)\n            {\n                _9729 = _9453.base_scale;\n            }\n            else\n            {\n                _9729 = 1.0;\n            }\n            Surface param_61 = Surface(_10081, _10082, _10083, _10084, _10085, _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106);\n            vec3 param_62 = _9390;\n            vec3 param_63 = _9330;\n            float param_64 = _9401;\n            vec3 param_65 = f0;\n            float param_66 = _9721;\n            float param_67 = _9729;\n            float param_68 = _9421;\n            float param_69 = fa_tr_blend;\n            vec3 _9753 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9753;\n        }\n        result = lit;\n    }\n    vec3 _9760 = result;\n    vec3 _9761 = _9760 + _10087;\n    result = _9761;\n    vec3 param_70 = _9761;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9770 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9777;\n    if (!_9770)\n    {\n        _9777 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9777 = _9770;\n    }\n    if (_9777)\n    {\n        vec3 _9786 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9792 = dot(_9786, fa_mesh_fs_params[9].xyz);\n        bool _9796 = fa_mesh_fs_params[9].w > 0.5;\n        float _9797;\n        if (_9796)\n        {\n            _9797 = _9792;\n        }\n        else\n        {\n            _9797 = length(_9786);\n        }\n        float _9809 = _9797 - fa_mesh_fs_params[8].x;\n        if (_9809 > 0.0)\n        {\n            float _9818 = fa_mesh_fs_params[7].w * _9809;\n            float tau = _9818 * _9818;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9834;\n                if (_9796)\n                {\n                    _9834 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9792);\n                }\n                else\n                {\n                    _9834 = fa_mesh_fs_params[0].y;\n                }\n                float _9855 = mix(_9834, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9797, 0.0, 1.0));\n                float _9859 = fa_world_pos.y - _9855;\n                float _9864 = _9855 - fa_mesh_fs_params[8].z;\n                float _9869 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9872 = _9864 <= 0.0;\n                bool _9873 = !_9872;\n                bool _9879;\n                if (_9873)\n                {\n                    _9879 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9879 = _9872;\n                }\n                float _9880;\n                if (_9879)\n                {\n                    _9880 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9880 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9864, 80.0));\n                }\n                bool _9907;\n                if (_9873)\n                {\n                    _9907 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9907 = _9872;\n                }\n                float _9908;\n                if (_9907)\n                {\n                    _9908 = fa_mesh_fs_params[8].y * _9864;\n                }\n                else\n                {\n                    _9908 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9864, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9933 = _9869 <= 0.0;\n                bool _9940;\n                if (!_9933)\n                {\n                    _9940 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9940 = _9933;\n                }\n                float _9941;\n                if (_9940)\n                {\n                    _9941 = fa_mesh_fs_params[8].y * _9869;\n                }\n                else\n                {\n                    _9941 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9869, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9968;\n                if (abs(_9859) < 0.001000000047497451305389404296875)\n                {\n                    _9968 = _9880;\n                }\n                else\n                {\n                    _9968 = (_9941 - _9908) / _9859;\n                }\n                tau += (_9809 * max(_9968, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9797 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10021 = 1.0 - fa_tr_blend;\n        result /= vec3(_10021);\n        _10082 *= _10021;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _10038 = fa_retro_depth(param_72);\n        result = _10038;\n    }\n    fa_frag_color = vec4(result, _10082);\n}\n\n",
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
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_59",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_252",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_623",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_2366",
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
            "inst_name": "_9366",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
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
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _177 = (dot(model[0].xyz, _173) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _177, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _177), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _74 = fa_mesh_vs_params[11].x > 0.0;\n    bool _82;\n    if (_74)\n    {\n        _82 = p.w > 0.0;\n    }\n    else\n    {\n        _82 = _74;\n    }\n    if (_82)\n    {\n        vec2 _96 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _97 = p;\n        float _100 = p.w;\n        float _111 = p.w;\n        vec2 _112 = (floor(((_97.xy / vec2(_100)) * _96) + vec2(0.5)) / _96) * _111;\n        p.x = _112.x;\n        p.y = _112.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _124;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _124 = uv * p.w;\n    }\n    else\n    {\n        _124 = uv;\n    }\n    return _124;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _299;\n    if (has_prev)\n    {\n        _299 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _299 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _314 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _540 = _314.world_pos;\n    mat4 _318 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _325 = vec4(_540, 1.0);\n    fa_world_pos = _540;\n    fa_world_normal = _314.world_normal;\n    fa_world_tangent = _314.world_tangent;\n    fa_vertex_color = _314.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _325;\n    vec4 _346 = fa_retro_snap(param_6);\n    vec2 param_7 = _314.uv;\n    vec4 param_8 = _346;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_318 * _325).z;\n    fa_pre_r0 = vec3(_318[0].x, _318[1].x, _318[2].x);\n    fa_pre_r1 = vec3(_318[0].y, _318[1].y, _318[2].y);\n    fa_pre_r2 = vec3(_318[0].z, _318[1].z, _318[2].z);\n    gl_Position = _346;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_299)\n    {\n        vec4 _406 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _325).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_540 + (fa_prev_model() * _406).xyz) - (model * _406).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _258;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _258 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _258 = uv;\n    }\n    return _258;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _241 = fa_linear_to_srgb(param);\n        c = _241;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _250 = fa_srgb_to_linear(param_1);\n            c = _250;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _63;\n    if (i.front_facing)\n    {\n        _63 = i.world_normal;\n    }\n    else\n    {\n        _63 = -i.world_normal;\n    }\n    vec3 _88 = normalize(i.world_tangent.xyz - (_63 * dot(_63, i.world_tangent.xyz)));\n    vec3 _116 = normalize(((_88 * m.x) + ((cross(_63, _88) * i.world_tangent.w) * m.y)) + (_63 * m.z));\n    vec3 _119;\n    if (i.front_facing)\n    {\n        _119 = _116;\n    }\n    else\n    {\n        _119 = -_116;\n    }\n    return _119;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _303 = fa_tex_fix(param_2, param_3);\n    vec4 _996 = base_t;\n    _996.x = _303.x;\n    _996.y = _303.y;\n    _996.z = _303.z;\n    base_t = _996;\n    vec4 _319 = (_996 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _939 = i.world_normal;\n    vec2 _962 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _358 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_358 * 2.0) - vec3(1.0);\n        bool _365 = fa_mesh_fs_params[57].w > 0.5;\n        bool _372;\n        if (_365)\n        {\n            _372 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _372 = _365;\n        }\n        if (_372)\n        {\n            _962 = m.xy;\n        }\n        else\n        {\n            vec3 _381 = m;\n            vec2 _383 = _381.xy * fa_mesh_fs_params[6].x;\n            vec3 _1004 = _381;\n            _1004.x = _383.x;\n            _1004.y = _383.y;\n            m = _1004;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1004;\n            _939 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _414 = fa_tex_fix(param_12, param_13);\n    vec4 _1007 = mrt;\n    _1007.x = _414.x;\n    _1007.y = _414.y;\n    _1007.z = _414.z;\n    mrt = _1007;\n    vec4 _446 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _446.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _458 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _490 = fa_tex_fix(param_20, param_21);\n    float _944 = fa_mesh_fs_params[20].x;\n    float _945 = fa_mesh_fs_params[20].y;\n    float _948 = fa_mesh_fs_params[20].z;\n    float _947 = fa_mesh_fs_params[21].w;\n    float _950 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _944 *= _458.y;\n            _945 *= _458.z;\n            _947 *= _446.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _948 *= mrt.x;\n            _950 *= mrt.w;\n        }\n    }\n    return Surface(_319.xyz, _319.w, _939, clamp(fa_mesh_fs_params[5].x * _414.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _414.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_458.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _490), _944, _945, fa_mesh_fs_params[21].xyz, _947, _948, fa_mesh_fs_params[20].w, _950, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _962);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _156 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _159;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _159 = _156 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _159 = _156 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_159)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _810 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _810 = -_810;\n    }\n    vec2 param = fa_uv;\n    vec2 _650 = fa_retro_uv(param);\n    vec3 _660 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _810, fa_world_tangent, _650, fa_vertex_color, _660, gl_FrontFacing);\n    Surface _665 = fa_standard_surface(param_1);\n    vec3 _834 = _665.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _810, fa_world_tangent, _650, fa_vertex_color, _660, gl_FrontFacing);\n    Surface param_3 = _665;\n    surface(param_2, param_3);\n    _834 = param_3.normal;\n    if (param_3.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    vec3 _687 = normalize(_834);\n    vec3 _702 = normalize(vec3(dot(fa_pre_r0, _687), dot(fa_pre_r1, _687), dot(fa_pre_r2, _687)));\n    float _714 = _702.z;\n    vec2 e = _702.xy / vec2((abs(_702.x) + abs(_702.y)) + abs(_714));\n    if (_714 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _757 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _764;\n    if (_757)\n    {\n        _764 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _764 = _757;\n    }\n    if (_764)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_66",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_295",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_134",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_676",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _285 = int(fa_skin[0].x);\n    if (_285 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _319 = _285 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _319;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _319 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _319 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _192 = cross(model[1].xyz, model[2].xyz);\n    float _196 = (dot(model[0].xyz, _192) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_192 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _196, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _196), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_93)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _93;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _434 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _434;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _434 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _434 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _576;\n    if (has_prev)\n    {\n        _576 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _576 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _591 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _834 = _591.world_pos;\n    mat4 _595 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _602 = vec4(_834, 1.0);\n    fa_world_pos = _834;\n    fa_world_normal = _591.world_normal;\n    fa_world_tangent = _591.world_tangent;\n    fa_vertex_color = _591.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _602;\n    vec4 _623 = fa_retro_snap(param_6);\n    vec2 param_7 = _591.uv;\n    vec4 param_8 = _623;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_595 * _602).z;\n    fa_pre_r0 = vec3(_595[0].x, _595[1].x, _595[2].x);\n    fa_pre_r1 = vec3(_595[0].y, _595[1].y, _595[2].y);\n    fa_pre_r2 = vec3(_595[0].z, _595[1].z, _595[2].z);\n    gl_Position = _623;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_576)\n    {\n        vec4 _683 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _602).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_834 + (fa_prev_model() * _683).xyz) - (model * _683).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _258;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _258 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _258 = uv;\n    }\n    return _258;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _241 = fa_linear_to_srgb(param);\n        c = _241;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _250 = fa_srgb_to_linear(param_1);\n            c = _250;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _63;\n    if (i.front_facing)\n    {\n        _63 = i.world_normal;\n    }\n    else\n    {\n        _63 = -i.world_normal;\n    }\n    vec3 _88 = normalize(i.world_tangent.xyz - (_63 * dot(_63, i.world_tangent.xyz)));\n    vec3 _116 = normalize(((_88 * m.x) + ((cross(_63, _88) * i.world_tangent.w) * m.y)) + (_63 * m.z));\n    vec3 _119;\n    if (i.front_facing)\n    {\n        _119 = _116;\n    }\n    else\n    {\n        _119 = -_116;\n    }\n    return _119;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _303 = fa_tex_fix(param_2, param_3);\n    vec4 _996 = base_t;\n    _996.x = _303.x;\n    _996.y = _303.y;\n    _996.z = _303.z;\n    base_t = _996;\n    vec4 _319 = (_996 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _939 = i.world_normal;\n    vec2 _962 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _358 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_358 * 2.0) - vec3(1.0);\n        bool _365 = fa_mesh_fs_params[57].w > 0.5;\n        bool _372;\n        if (_365)\n        {\n            _372 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _372 = _365;\n        }\n        if (_372)\n        {\n            _962 = m.xy;\n        }\n        else\n        {\n            vec3 _381 = m;\n            vec2 _383 = _381.xy * fa_mesh_fs_params[6].x;\n            vec3 _1004 = _381;\n            _1004.x = _383.x;\n            _1004.y = _383.y;\n            m = _1004;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1004;\n            _939 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _414 = fa_tex_fix(param_12, param_13);\n    vec4 _1007 = mrt;\n    _1007.x = _414.x;\n    _1007.y = _414.y;\n    _1007.z = _414.z;\n    mrt = _1007;\n    vec4 _446 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _446.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _458 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _490 = fa_tex_fix(param_20, param_21);\n    float _944 = fa_mesh_fs_params[20].x;\n    float _945 = fa_mesh_fs_params[20].y;\n    float _948 = fa_mesh_fs_params[20].z;\n    float _947 = fa_mesh_fs_params[21].w;\n    float _950 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _944 *= _458.y;\n            _945 *= _458.z;\n            _947 *= _446.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _948 *= mrt.x;\n            _950 *= mrt.w;\n        }\n    }\n    return Surface(_319.xyz, _319.w, _939, clamp(fa_mesh_fs_params[5].x * _414.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _414.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_458.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _490), _944, _945, fa_mesh_fs_params[21].xyz, _947, _948, fa_mesh_fs_params[20].w, _950, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _962);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _156 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _159;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _159 = _156 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _159 = _156 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_159)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _810 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _810 = -_810;\n    }\n    vec2 param = fa_uv;\n    vec2 _650 = fa_retro_uv(param);\n    vec3 _660 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _810, fa_world_tangent, _650, fa_vertex_color, _660, gl_FrontFacing);\n    Surface _665 = fa_standard_surface(param_1);\n    vec3 _834 = _665.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _810, fa_world_tangent, _650, fa_vertex_color, _660, gl_FrontFacing);\n    Surface param_3 = _665;\n    surface(param_2, param_3);\n    _834 = param_3.normal;\n    if (param_3.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    vec3 _687 = normalize(_834);\n    vec3 _702 = normalize(vec3(dot(fa_pre_r0, _687), dot(fa_pre_r1, _687), dot(fa_pre_r2, _687)));\n    float _714 = _702.z;\n    vec2 e = _702.xy / vec2((abs(_702.x) + abs(_702.y)) + abs(_714));\n    if (_714 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _757 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _764;\n    if (_757)\n    {\n        _764 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _764 = _757;\n    }\n    if (_764)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_86",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_282",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_572",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_134",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_676",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _60 = cross(model[1].xyz, model[2].xyz);\n    float _66 = (dot(model[0].xyz, _60) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_60 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _66, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _66), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData _190 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _239 = _190.world_pos;\n    fa_world_pos = _239;\n    fa_world_normal = _190.world_normal;\n    fa_world_tangent = _190.world_tangent;\n    fa_uv = _190.uv;\n    fa_vertex_color = _190.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_239, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _191 = fa_linear_to_srgb(param);\n        c = _191;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _200 = fa_srgb_to_linear(param_1);\n            c = _200;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _242 = fa_tex_fix(param_2, param_3);\n    vec4 _817 = base_t;\n    _817.x = _242.x;\n    _817.y = _242.y;\n    _817.z = _242.z;\n    base_t = _817;\n    vec4 _258 = (_817 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _766 = i.world_normal;\n    vec2 _789 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _297 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_297 * 2.0) - vec3(1.0);\n        bool _304 = fa_mesh_fs_params[57].w > 0.5;\n        bool _311;\n        if (_304)\n        {\n            _311 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _311 = _304;\n        }\n        if (_311)\n        {\n            _789 = m.xy;\n        }\n        else\n        {\n            vec3 _320 = m;\n            vec2 _322 = _320.xy * fa_mesh_fs_params[6].x;\n            vec3 _825 = _320;\n            _825.x = _322.x;\n            _825.y = _322.y;\n            m = _825;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _825;\n            _766 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _353 = fa_tex_fix(param_12, param_13);\n    vec4 _828 = mrt;\n    _828.x = _353.x;\n    _828.y = _353.y;\n    _828.z = _353.z;\n    mrt = _828;\n    vec4 _385 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _385.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _397 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _429 = fa_tex_fix(param_20, param_21);\n    float _771 = fa_mesh_fs_params[20].x;\n    float _772 = fa_mesh_fs_params[20].y;\n    float _775 = fa_mesh_fs_params[20].z;\n    float _774 = fa_mesh_fs_params[21].w;\n    float _777 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _771 *= _397.y;\n            _772 *= _397.z;\n            _774 *= _385.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _775 *= mrt.x;\n            _777 *= mrt.w;\n        }\n    }\n    return Surface(_258.xyz, _258.w, _766, clamp(fa_mesh_fs_params[5].x * _353.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _353.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_397.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _429), _771, _772, fa_mesh_fs_params[21].xyz, _774, _775, fa_mesh_fs_params[20].w, _777, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _789);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _637 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _637 = -_637;\n    }\n    vec3 _598 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _637, fa_world_tangent, fa_uv, fa_vertex_color, _598, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _637, fa_world_tangent, fa_uv, fa_vertex_color, _598, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_122",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_614",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _177 = int(fa_skin[0].x);\n    if (_177 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _213 = _177 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _213;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _213 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _213 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _70 = cross(model[1].xyz, model[2].xyz);\n    float _76 = (dot(model[0].xyz, _70) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_70 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _76, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _76), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid main()\n{\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    fa_inst_begin();\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    VertexData _354 = fa_vertex_data(param_2, param_3, param_4, param_5, param_6, param_7);\n    vec3 _399 = _354.world_pos;\n    fa_world_pos = _399;\n    fa_world_normal = _354.world_normal;\n    fa_world_tangent = _354.world_tangent;\n    fa_uv = _354.uv;\n    fa_vertex_color = _354.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_399, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _191 = fa_linear_to_srgb(param);\n        c = _191;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _200 = fa_srgb_to_linear(param_1);\n            c = _200;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _242 = fa_tex_fix(param_2, param_3);\n    vec4 _817 = base_t;\n    _817.x = _242.x;\n    _817.y = _242.y;\n    _817.z = _242.z;\n    base_t = _817;\n    vec4 _258 = (_817 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _766 = i.world_normal;\n    vec2 _789 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _297 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_297 * 2.0) - vec3(1.0);\n        bool _304 = fa_mesh_fs_params[57].w > 0.5;\n        bool _311;\n        if (_304)\n        {\n            _311 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _311 = _304;\n        }\n        if (_311)\n        {\n            _789 = m.xy;\n        }\n        else\n        {\n            vec3 _320 = m;\n            vec2 _322 = _320.xy * fa_mesh_fs_params[6].x;\n            vec3 _825 = _320;\n            _825.x = _322.x;\n            _825.y = _322.y;\n            m = _825;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _825;\n            _766 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _353 = fa_tex_fix(param_12, param_13);\n    vec4 _828 = mrt;\n    _828.x = _353.x;\n    _828.y = _353.y;\n    _828.z = _353.z;\n    mrt = _828;\n    vec4 _385 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _385.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _397 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _429 = fa_tex_fix(param_20, param_21);\n    float _771 = fa_mesh_fs_params[20].x;\n    float _772 = fa_mesh_fs_params[20].y;\n    float _775 = fa_mesh_fs_params[20].z;\n    float _774 = fa_mesh_fs_params[21].w;\n    float _777 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _771 *= _397.y;\n            _772 *= _397.z;\n            _774 *= _385.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _775 *= mrt.x;\n            _777 *= mrt.w;\n        }\n    }\n    return Surface(_258.xyz, _258.w, _766, clamp(fa_mesh_fs_params[5].x * _353.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _353.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_397.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _429), _771, _772, fa_mesh_fs_params[21].xyz, _774, _775, fa_mesh_fs_params[20].w, _777, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _789);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _637 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _637 = -_637;\n    }\n    vec3 _598 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _637, fa_world_tangent, fa_uv, fa_vertex_color, _598, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _637, fa_world_tangent, fa_uv, fa_vertex_color, _598, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_132",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_173",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_614",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    }
  }
}
