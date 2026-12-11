{
  "format": "factoria.shader/1",
  "engine": "0.55.0",
  "template": "1b17f85e66d62f33f6fb898f0b6ade923de7878e63787bba1e71c134113eaf73",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4975[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8132;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8132 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8132 = uv;\n    }\n    return _8132;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1659 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1666;\n    if (!_1659)\n    {\n        _1666 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1666 = _1659;\n    }\n    bool _1674;\n    if (!_1666)\n    {\n        _1674 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1674 = _1666;\n    }\n    bool _1681;\n    if (!_1674)\n    {\n        _1681 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1681 = _1674;\n    }\n    bool _1688;\n    if (!_1681)\n    {\n        _1688 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1688 = _1681;\n    }\n    if (_1688)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1698 = vec4(world_pos, 1.0);\n    float _1704 = dot(fa_mesh_fs_params[16], _1698);\n    if (!(_1704 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1726 = vec2(dot(fa_mesh_fs_params[14], _1698), dot(fa_mesh_fs_params[15], _1698)) / vec2(_1704);\n    int _1730 = int(fa_mesh_fs_params[18].x);\n    int _1734 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1734) + clamp(int(floor(((_1726.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1734 - 1)) * _1730)) + clamp(int(floor(((_1726.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1730 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1810 = fa_cluster_texel(param);\n    return ivec2(int(_1810.x), int(_1810.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6904 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6907 = fwidth(_6904);\n    bool _6910 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6917;\n    if (!_6910)\n    {\n        _6917 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6917 = _6910;\n    }\n    if (_6917)\n    {\n        fa_rt_slope = min(1.5 * _6907, 0.100000001490116119384765625 * _6904);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6933 = fa_cluster_lookup(param);\n    fa_cl_slot = _6933.x;\n    fa_cl_local = _6933.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8116 = fa_linear_to_srgb(param);\n        c = _8116;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8124 = fa_srgb_to_linear(param_1);\n            c = _8124;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _561;\n    if (i.front_facing)\n    {\n        _561 = i.world_normal;\n    }\n    else\n    {\n        _561 = -i.world_normal;\n    }\n    vec3 _585 = normalize(i.world_tangent.xyz - (_561 * dot(_561, i.world_tangent.xyz)));\n    vec3 _612 = normalize(((_585 * m.x) + ((cross(_561, _585) * i.world_tangent.w) * m.y)) + (_561 * m.z));\n    vec3 _615;\n    if (i.front_facing)\n    {\n        _615 = _612;\n    }\n    else\n    {\n        _615 = -_612;\n    }\n    return _615;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8264 = fa_tex_fix(param_2, param_3);\n    vec4 _10787 = base_t;\n    _10787.x = _8264.x;\n    _10787.y = _8264.y;\n    _10787.z = _8264.z;\n    base_t = _10787;\n    vec4 _8278 = (_10787 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10514 = i.world_normal;\n    vec2 _10537 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8313 * 2.0) - vec3(1.0);\n        bool _8320 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8327;\n        if (_8320)\n        {\n            _8327 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8327 = _8320;\n        }\n        if (_8327)\n        {\n            _10537 = m.xy;\n        }\n        else\n        {\n            vec3 _8336 = m;\n            vec2 _8338 = _8336.xy * fa_mesh_fs_params[6].x;\n            vec3 _10795 = _8336;\n            _10795.x = _8338.x;\n            _10795.y = _8338.y;\n            m = _10795;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10795;\n            _10514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8368 = fa_tex_fix(param_12, param_13);\n    vec4 _10798 = mrt;\n    _10798.x = _8368.x;\n    _10798.y = _8368.y;\n    _10798.z = _8368.z;\n    mrt = _10798;\n    vec4 _8398 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8398.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8441 = fa_tex_fix(param_20, param_21);\n    float _10519 = fa_mesh_fs_params[20].x;\n    float _10520 = fa_mesh_fs_params[20].y;\n    float _10523 = fa_mesh_fs_params[20].z;\n    float _10522 = fa_mesh_fs_params[21].w;\n    float _10525 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10519 *= _8409.y;\n            _10520 *= _8409.z;\n            _10522 *= _8398.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10523 *= mrt.x;\n            _10525 *= mrt.w;\n        }\n    }\n    return Surface(_8278.xyz, _8278.w, _10514, clamp(fa_mesh_fs_params[5].x * _8368.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8368.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8441), _10519, _10520, fa_mesh_fs_params[21].xyz, _10522, _10523, fa_mesh_fs_params[20].w, _10525, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10537);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1890 = rect.zw - rect.xy;\n    vec2 _1894 = _1890 * atlas;\n    vec2 _1898 = ddx * _1894;\n    vec2 _1902 = ddy * _1894;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1890), clamp(0.5 * log2(max(max(dot(_1898, _1898), dot(_1902, _1902)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1935 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1942;\n    if (!_1935)\n    {\n        _1942 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1942 = _1935;\n    }\n    if (_1942)\n    {\n        return;\n    }\n    vec3 _1948 = dFdx(world_pos);\n    vec3 _1951 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1955 = fa_cluster_texel(param);\n    int _1959 = int(_1955.w);\n    if (_1959 < 1)\n    {\n        return;\n    }\n    int _1969 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1969;\n    vec4 _1973 = fa_light_texel(param_1);\n    vec2 _1976 = _1973.yz;\n    int _1980 = int(_1973.w);\n    int param_2 = _1969 + 1;\n    vec4 _1985 = fa_light_texel(param_2);\n    float _1986 = _1985.x;\n    int _1992 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1996 = int(_1955.z);\n    vec3 _2261;\n    for (int k = 0; k < _1959; k++)\n    {\n        int _2009 = _1996 + k;\n        int param_3 = _1980 + (_2009 >> 2);\n        int _2026 = (_1969 + 2) + (int(fa_light_texel(param_3)[_2009 & 3]) * 7);\n        int param_4 = _2026 + 6;\n        vec4 _2031 = fa_light_texel(param_4);\n        if (((int(_2031.w + 0.5) >> _1992) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2026;\n        vec4 _2046 = fa_light_texel(param_5);\n        int param_6 = _2026 + 1;\n        vec4 _2051 = fa_light_texel(param_6);\n        int param_7 = _2026 + 2;\n        vec4 _2056 = fa_light_texel(param_7);\n        vec3 _2059 = _2046.xyz;\n        float _2064 = dot(_2059, world_pos) + _2046.w;\n        vec3 _2066 = _2051.xyz;\n        float _2071 = dot(_2066, world_pos) + _2051.w;\n        vec3 _2073 = _2056.xyz;\n        float _2078 = dot(_2073, world_pos) + _2056.w;\n        bool _2083 = abs(_2064) > 0.5;\n        bool _2091;\n        if (!_2083)\n        {\n            _2091 = abs(_2071) > 0.5;\n        }\n        else\n        {\n            _2091 = _2083;\n        }\n        bool _2099;\n        if (!_2091)\n        {\n            _2099 = abs(_2078) > 0.5;\n        }\n        else\n        {\n            _2099 = _2091;\n        }\n        if (_2099)\n        {\n            continue;\n        }\n        float _2114 = clamp(dot(geo_normal, normalize(_2073)) * _2031.z, 0.0, 1.0);\n        if (_2114 <= 0.0)\n        {\n            continue;\n        }\n        float _2134 = (clamp((0.5 - abs(_2078)) * 10.0, 0.0, 1.0) * _2114) * _2031.x;\n        vec2 _2142 = vec2(_2064 + 0.5, 0.5 - _2071);\n        vec2 _2152 = vec2(dot(_2059, _1948), dot(_2066, _1948));\n        vec2 _2162 = vec2(dot(_2059, _1951), dot(_2066, _1951));\n        int param_8 = _2026 + 5;\n        vec4 _2167 = fa_light_texel(param_8);\n        int param_9 = _2026 + 3;\n        vec4 _2172 = fa_light_texel(param_9);\n        int param_10 = _2026 + 4;\n        vec4 _2177 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2167.xyz;\n        bool _2187 = _2172.z > _2172.x;\n        if (_2187)\n        {\n            vec4 param_11 = _2172;\n            vec2 param_12 = _2142;\n            vec2 param_13 = _1976;\n            vec2 param_14 = _2152;\n            vec2 param_15 = _2162;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1986 > 0.5) && (_1986 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2213 = fa_dc_to_linear(param_16);\n                vec4 _10614 = tx;\n                _10614.x = _2213.x;\n                _10614.y = _2213.y;\n                _10614.z = _2213.z;\n                tx = _10614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2134 * tex_a) * _2167.w, 0.0, 1.0)));\n        if (_2177.z > _2177.x)\n        {\n            vec4 param_17 = _2177;\n            vec2 param_18 = _2142;\n            vec2 param_19 = _1976;\n            vec2 param_20 = _2152;\n            vec2 param_21 = _2162;\n            vec4 _2257 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1986 > 1.5)\n            {\n                vec3 param_22 = _2257.xyz;\n                vec3 _2267 = fa_dc_to_srgb(param_22);\n                _2261 = _2267;\n            }\n            else\n            {\n                _2261 = _2257.xyz;\n            }\n            vec3 _2276 = (_2261 * 2.0) - vec3(1.0);\n            vec2 _2281 = _2276.xy * _2031.y;\n            vec3 _2303 = (normalize(_2059) * _2281.x) + (normalize(_2066) * _2281.y);\n            vec3 _2306 = normalize(normal);\n            normal = normalize(mix(_2306, normalize((_2306 * max(_2276.z, 0.0500000007450580596923828125)) + (_2303 - (_2306 * dot(_2306, _2303)))), vec3(clamp(_2134 * (_2187 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _655 = fa_dither_noise();\n        bool _658;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _658 = _655 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _658 = _655 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_658)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4900 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4908 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4911 = int(_4900);\n    int _4914 = int(_4908);\n    float _4924 = _4908 - float(_4914);\n    int _4979 = (_4911 * 9) + _4914;\n    int _4999 = ((_4911 + 1) * 9) + _4914;\n    return mix(mix(_4975[_4979], _4975[_4979 + 1], _4924), mix(_4975[_4999], _4975[_4999 + 1], _4924), _4900 - float(_4911));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10423 = false;\n    float _10424 = 1.0;\n    float _10425 = 1.0;\n    float _10426 = 1.0;\n    float _10427 = 0.0;\n    float _10428 = 0.0;\n    float _10429 = 0.0;\n    float _10430 = 0.0;\n    float _10432 = 1.0;\n    bool _10433 = false;\n    vec3 _10434 = vec3(0.0);\n    float _10435 = 1.0;\n    float _10436 = 1.0;\n    float _10437 = 1.0;\n    float _10438 = 0.0;\n    float _10439 = 0.0;\n    vec3 _10440 = vec3(1.0, 0.0, 0.0);\n    vec3 _10441 = vec3(0.0, 0.0, 1.0);\n    float _10442 = 1.0;\n    float _10443 = 1.0;\n    bool _10444 = false;\n    float _10445 = 0.0;\n    vec3 _10446 = vec3(1.0, 0.0, 0.0);\n    float _10447 = 0.0;\n    float _10448 = 0.0;\n    vec3 _10449 = vec3(1.0);\n    float _10450 = 0.0;\n    float _5059 = clamp(s.specular, 0.0, 1.0);\n    float _5063 = clamp(s.ior, 1.0, 3.0);\n    bool _5068 = (_5059 != 1.0) || (_5063 != 1.5);\n    bool _5077;\n    if (!_5068)\n    {\n        _5077 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5077 = _5068;\n    }\n    if (_5077)\n    {\n        float _5085 = (_5063 - 1.0) / (_5063 + 1.0);\n        f0 = mix(min(vec3(_5085 * _5085) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5059, s.albedo, vec3(metallic));\n        _10424 = mix(_5059, 1.0, metallic);\n        _10423 = true;\n    }\n    float _5112 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5112 > 0.0)\n    {\n        float _5120 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10427 = _5112;\n        _10428 = _5120;\n        float _5127 = _5120 * _5120;\n        _10429 = _5127;\n        _10430 = _5127 * _5127;\n        float _5139 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10432 = _5139;\n        _10425 = 1.0 - (_5112 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5139, 0.0, 1.0), 5.0))));\n        _10423 = true;\n    }\n    vec3 _5158 = max(s.sheen_color, vec3(0.0));\n    float _5167 = max(_5158.x, max(_5158.y, _5158.z));\n    if (_5167 > 0.0)\n    {\n        float _5175 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10433 = true;\n        _10434 = _5158;\n        _10435 = _5175;\n        _10436 = _5175 * _5175;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5175;\n        float _5192 = fa_sheen_albedo(param, param_1);\n        _10438 = _5192;\n        _10437 = 1.0 - min(_5167 * _5192, 1.0);\n        _10423 = true;\n    }\n    _10426 = _10425 * _10437;\n    float _5211 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5211 != 0.0)\n    {\n        vec3 _5226 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5226;\n        if (dot(_5226, _5226) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5238 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5238.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5238.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5238.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5242 = t;\n        vec3 _5243 = normalize(_5242);\n        t = _5243;\n        vec3 _5268 = normalize((_5243 * cos(s.anisotropy_rotation)) + ((cross(n, _5243) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10440 = _5268;\n        _10441 = cross(n, _5268);\n        float _5278 = roughness * roughness;\n        float _5284 = mix(_5278, 1.0, _5211 * _5211);\n        bool _5286 = _5211 > 0.0;\n        _10442 = _5286 ? _5284 : _5278;\n        _10443 = _5286 ? _5278 : _5284;\n        _10439 = _5211;\n        _10423 = true;\n    }\n    float _5303 = clamp(s.hair, 0.0, 1.0);\n    if (_5303 > 0.0)\n    {\n        vec3 _5318 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5318;\n        if (dot(_5318, _5318) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5329 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5329.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5329.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5329.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5333 = t_1;\n        vec3 _5334 = normalize(_5333);\n        t_1 = _5334;\n        vec3 _5343 = cross(n, _5334) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10446 = normalize((t_1 * s.hair_flow.x) + (_5343 * s.hair_flow.y));\n        }\n        else\n        {\n            _10446 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5343 * sin(s.anisotropy_rotation)));\n        }\n        _10444 = true;\n        _10445 = _5303;\n        _10447 = clamp(s.hair_shift, -1.0, 1.0);\n        _10448 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10449 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10450 = clamp(s.hair_wrap, 0.0, 1.0) * _5303;\n        _10423 = true;\n    }\n    return FaLayers(_10423, _10424, _10425, _10426, _10427, _10428, _10429, _10430, i.world_normal, _10432, _10433, _10434, _10435, _10436, _10437, _10438, _10439, _10440, _10441, _10442, _10443, _10444, _10445, _10446, _10447, _10448, _10449, _10450);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4067 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4067;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4713 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4718 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4713 > 0.0005000000237487256526947021484375)\n    {\n        if (_4718)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4713;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4713;\n        }\n    }\n    bool _4769 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4769)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4800 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4800)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4718 || _4769) || _4800)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4087 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4090 = _4087.x;\n    float _4092 = _4087.z;\n    vec2 e = vec2(_4090, _4092);\n    if (_4087.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4092)) * ((_4090 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4090)) * ((_4092 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8564 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8569 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8574 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8579 = fa_light_texel(param_3);\n    bool _8582 = _8579.z < 0.5;\n    bool _8590;\n    if (!_8582)\n    {\n        _8590 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8590 = _8582;\n    }\n    if (_8590)\n    {\n        return vec3(0.0);\n    }\n    float _8597 = max(_8564.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8600 = _8569.xyz;\n    vec3 _8604 = _8564.xyz;\n    vec3 _8608 = (fa_world_pos - _8604) / vec3(_8597);\n    vec3 _8617 = min(_8608 + vec3(0.5), (_8600 - vec3(0.5)) - _8608);\n    float _8626 = min(_8617.x, min(_8617.y, _8617.z));\n    if (!(_8626 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8641 = _8600 - vec3(1.0);\n    vec3 _8642 = clamp(_8608, vec3(0.0), _8641);\n    vec3 _8650 = min(floor(_8642), max(_8600 - vec3(2.0), vec3(0.0)));\n    vec3 _8654 = _8642 - _8650;\n    vec3 _8665 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8597));\n    int _8670 = int(_8574.y + 0.5);\n    float _8675 = 0.3257350027561187744140625 * n.y;\n    float _8679 = 0.3257350027561187744140625 * n.z;\n    float _8683 = 0.3257350027561187744140625 * n.x;\n    float _8690 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8697 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8706 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8713 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8726 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8733 = 8 + int(_8579.w);\n    float _8760;\n    float _8773;\n    float _8787;\n    for (int k = 0; k < _8733; k++)\n    {\n        float _8746 = float(k & 1);\n        float _8750 = float((k >> 1) & 1);\n        float _8754 = float((k >> 2) & 1);\n        if (_8746 > 0.5)\n        {\n            _8760 = _8654.x;\n        }\n        else\n        {\n            _8760 = 1.0 - _8654.x;\n        }\n        if (_8750 > 0.5)\n        {\n            _8773 = _8654.y;\n        }\n        else\n        {\n            _8773 = 1.0 - _8654.y;\n        }\n        if (_8754 > 0.5)\n        {\n            _8787 = _8654.z;\n        }\n        else\n        {\n            _8787 = 1.0 - _8654.z;\n        }\n        float _8797 = (_8760 * _8773) * _8787;\n        if (!(_8797 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8810 = min(_8650 + vec3(_8746, _8750, _8754), _8641);\n        int _8830 = int(((_8574.x + _8810.x) + (_8569.x * (_8810.y + (_8569.y * _8810.z)))) + 0.5);\n        vec2 _8845 = vec2(float(_8830 % _8670) * 10.0, 1024.0 + (float(_8830 / _8670) * 11.0));\n        vec2 param_4 = _8845 + vec2(9.5, 10.5);\n        vec4 _8853 = fa_gi_fetch(param_4);\n        bool _8856 = _8853.y < 0.5;\n        bool _8865;\n        if (!_8856)\n        {\n            _8865 = _8853.x > _8579.y;\n        }\n        else\n        {\n            _8865 = _8856;\n        }\n        if (_8865)\n        {\n            continue;\n        }\n        vec3 _8877 = _8665 - (_8604 + (_8810 * _8597));\n        float _8880 = length(_8877);\n        vec3 _8886 = _8877 / vec3(max(_8880, 9.9999997473787516355514526367188e-05));\n        float _8896 = max(9.9999997473787516355514526367188e-05, (dot(-_8886, n) + 1.0) * 0.5);\n        float w = _8797 * (_8896 * _8896);\n        vec3 param_5 = _8886;\n        vec2 param_6 = (_8845 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8915 = fa_gi_fetch(param_6);\n        float _8922 = _8880 / max(_8574.z, 9.9999997473787516355514526367188e-05);\n        float _8925 = _8915.x;\n        if (_8922 > _8925)\n        {\n            float _8938 = max(_8915.y - (_8925 * _8925), 0.0);\n            float _8943 = _8922 - _8925;\n            float _8952 = _8938 / max(_8938 + (_8943 * _8943), 9.9999999600419720025001879548654e-13);\n            w *= ((_8952 * _8952) * _8952);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8845 + vec2(0.5, 10.5);\n        vec2 param_8 = _8845 + vec2(1.5, 10.5);\n        vec2 param_9 = _8845 + vec2(2.5, 10.5);\n        vec2 param_10 = _8845 + vec2(3.5, 10.5);\n        vec2 param_11 = _8845 + vec2(4.5, 10.5);\n        vec2 param_12 = _8845 + vec2(5.5, 10.5);\n        vec2 param_13 = _8845 + vec2(6.5, 10.5);\n        vec2 param_14 = _8845 + vec2(7.5, 10.5);\n        vec2 param_15 = _8845 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8675)) + (fa_gi_fetch(param_9).xyz * _8679)) + (fa_gi_fetch(param_10).xyz * _8683)) + (fa_gi_fetch(param_11).xyz * _8690)) + (fa_gi_fetch(param_12).xyz * _8697)) + (fa_gi_fetch(param_13).xyz * _8706)) + (fa_gi_fetch(param_14).xyz * _8713)) + (fa_gi_fetch(param_15).xyz * _8726)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8626 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9076;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9076 = _8579.x;\n    }\n    else\n    {\n        _9076 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8574.w * _9076);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9100 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9105 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9110 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9110) && (k < 8); k++)\n    {\n        int param = _9105 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9100;\n        vec3 _9135 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9140 = param_3 * left;\n        acc += (_9135 * _9140);\n        left -= _9140;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9169 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9169;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9211 = vec4(fa_world_pos, 1.0);\n        vec2 _9230 = vec2(dot(fa_mesh_fs_params[26], _9211), dot(fa_mesh_fs_params[27], _9211)) / vec2(max(dot(fa_mesh_fs_params[28], _9211), 9.9999997473787516355514526367188e-05));\n        float _9239;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9239 = (_9230.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9239 = 0.5 - (_9230.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9230.x * 0.5) + 0.5, _9239) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6874;\n    if (fa_lm.z > 0.5)\n    {\n        _6874 = 0.0;\n    }\n    else\n    {\n        _6874 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6885 = _6874 < 1.0;\n    bool _6891;\n    if (_6885)\n    {\n        int param = li;\n        _6891 = fa_light_baked(param);\n    }\n    else\n    {\n        _6891 = _6885;\n    }\n    return _6891 ? _6874 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _908 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _921 = (c - (ru * hx)) - p;\n        vec3 _927 = ru * (2.0 * hx);\n        float _933 = max(dot(_927, _927), 9.9999999392252902907785028219223e-09);\n        float _937 = dot(_921, _927);\n        float t = clamp((-_937) / _933, 0.0, 1.0);\n        if (_908)\n        {\n            float _952 = dot(r, _927);\n            float _958 = _933 - (_952 * _952);\n            if (abs(_958) > (9.9999997473787516355514526367188e-06 * _933))\n            {\n                t = clamp(((dot(r, _921) * _952) - _937) / _958, 0.0, 1.0);\n            }\n        }\n        return (p + _921) + (_927 * t);\n    }\n    vec3 q = p;\n    float _990 = dot(r, axis);\n    bool _998;\n    if (_908)\n    {\n        _998 = abs(_990) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _998 = _908;\n    }\n    if (_998)\n    {\n        float _1008 = dot(c - p, axis) / _990;\n        if (_1008 > 0.0)\n        {\n            q = p + (r * _1008);\n        }\n    }\n    vec3 _1021 = q - c;\n    vec2 xy = vec2(dot(_1021, ru), dot(_1021, uu));\n    if (shape > 0.5)\n    {\n        float _1036 = length(xy);\n        if (_1036 > hx)\n        {\n            xy *= (hx / _1036);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _675 = abs(d);\n    float _677 = _675.x;\n    float _679 = _675.y;\n    bool _680 = _677 >= _679;\n    bool _688;\n    if (_680)\n    {\n        _688 = _677 >= _675.z;\n    }\n    else\n    {\n        _688 = _680;\n    }\n    int _689;\n    if (_688)\n    {\n        _689 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _703;\n        if (_679 >= _675.z)\n        {\n            _703 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _703 = (d.z > 0.0) ? 4 : 5;\n        }\n        _689 = _703;\n    }\n    return _689;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _828 = dot(d, right);\n    float _832 = dot(d, up);\n    float _843;\n    if (((_828 * _828) + (_832 * _832)) > 1.0000000133514319600180897396058e-10)\n    {\n        _843 = atan(_832, _828) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _843 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_843 - floor(_843)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1074 = fa_light_base(param);\n    bool _1078 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1074;\n    vec4 _1082 = fa_light_texel(param_1);\n    int param_2 = _1074 + 1;\n    vec4 _1087 = fa_light_texel(param_2);\n    float _1090 = _1087.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1102 = _1078 && (_1090 > 2.5);\n    fa_light_is_area = _1102;\n    bool _1104 = _1090 < 0.5;\n    vec3 l;\n    if (_1104)\n    {\n        l = normalize(_1082.xyz);\n        if (_1078)\n        {\n            int param_3 = _1074 + 6;\n            vec4 _1118 = fa_light_texel(param_3);\n            if (_1118.z > 0.5)\n            {\n                int param_4 = _1074 + 4;\n                vec4 _1128 = fa_light_texel(param_4);\n                int param_5 = _1074 + 5;\n                vec4 _1133 = fa_light_texel(param_5);\n                vec2 param_6 = _1118.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1128.xyz) * _1128.w, (-dot(world_pos, _1133.xyz)) * _1133.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1163 = _1082.xyz;\n        vec3 _1165 = _1163 - world_pos;\n        vec3 to_light = _1165;\n        float _1168 = length(_1165);\n        float reach = _1168;\n        bool front = true;\n        if (_1102)\n        {\n            int param_8 = _1074 + 7;\n            reach = max(_1168 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1074 + 4;\n            vec4 _1192 = fa_light_texel(param_9);\n            int param_10 = _1074 + 5;\n            vec4 _1197 = fa_light_texel(param_10);\n            int param_11 = _1074 + 6;\n            vec4 _1202 = fa_light_texel(param_11);\n            float _1203 = _1202.w;\n            int param_12 = _1074 + 2;\n            vec3 _1210 = normalize(fa_light_texel(param_12).xyz);\n            bool _1212 = _1203 > 1.5;\n            bool _1220;\n            if (!_1212)\n            {\n                _1220 = dot(_1210, to_light) < 0.0;\n            }\n            else\n            {\n                _1220 = _1212;\n            }\n            front = _1220;\n            vec3 r = vec3(0.0);\n            vec3 _1229 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1233 = dot(n, n) > 0.5;\n            bool _1241;\n            if (_1233)\n            {\n                _1241 = dot(_1229, _1229) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1241 = _1233;\n            }\n            if (_1241)\n            {\n                r = reflect(-normalize(_1229), normalize(n));\n            }\n            vec3 param_13 = _1163;\n            vec3 param_14 = _1210;\n            vec3 param_15 = _1192.xyz;\n            vec3 param_16 = _1197.xyz;\n            float param_17 = _1192.w;\n            float param_18 = _1197.w;\n            float param_19 = _1203;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1277 = length(to_light);\n        dist = _1277;\n        l = to_light / vec3(max(_1277, 9.9999997473787516355514526367188e-05));\n        float _1291 = reach / max(_1082.w, 0.001000000047497451305389404296875);\n        float _1297 = clamp(1.0 - (_1291 * _1291), 0.0, 1.0);\n        float _1299;\n        if (front)\n        {\n            _1299 = _1297 * _1297;\n        }\n        else\n        {\n            _1299 = 0.0;\n        }\n        atten = _1299;\n        bool _1310 = _1090 < 2.5;\n        if ((_1090 > 1.5) && _1310)\n        {\n            int param_22 = _1074 + 2;\n            vec4 _1318 = fa_light_texel(param_22);\n            float _1328 = _1318.w;\n            int param_23 = _1074 + 3;\n            vec4 _1333 = fa_light_texel(param_23);\n            float _1334 = _1333.x;\n            float cos_inner = _1334;\n            if (_1334 > 1.5)\n            {\n                cos_inner = mix(_1328, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1328, cos_inner, dot(-l, normalize(_1318.xyz)));\n        }\n        if (_1078 && (_1090 < 1.5))\n        {\n            int param_24 = _1074 + 6;\n            vec4 _1358 = fa_light_texel(param_24);\n            if (_1358.z > 0.5)\n            {\n                vec3 _1366 = -to_light;\n                int param_25 = _1074 + 4;\n                int param_26 = _1074 + 5;\n                vec3 _1380 = fa_light_texel(param_25).xyz;\n                vec3 _1384 = fa_light_texel(param_26).xyz;\n                vec3 _1393 = vec3(dot(_1366, _1380), dot(_1366, _1384), dot(_1366, cross(_1380, _1384)));\n                vec3 param_27 = _1393;\n                int _1397 = fa_cube_face(param_27);\n                int param_28 = _1397;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1424 = vec2(dot(_1393, cross(param_29, param_30)), dot(_1393, param_30)) / vec2(max(dot(_1393, param_29), 9.9999997473787516355514526367188e-05));\n                int _1428 = _1397 / 3;\n                vec2 param_31 = _1358.xy + (vec2(float(_1397 - (_1428 * 3)), float(_1428)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1424.x), 0.5 - (0.5 * _1424.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1074 + 7;\n            vec4 _1458 = fa_light_texel(param_33);\n            if (_1458.z > 0.5)\n            {\n                int param_34 = _1074 + 2;\n                int param_35 = _1074 + 4;\n                int param_36 = _1074 + 5;\n                vec2 param_37 = _1458.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1078 && _1310)\n            {\n                int param_42 = _1074 + 6;\n                vec4 _1505 = fa_light_texel(param_42);\n                int param_43 = _1074 + 7;\n                vec4 _1510 = fa_light_texel(param_43);\n                bool _1513 = _1505.z > 0.5;\n                bool _1520;\n                if (!_1513)\n                {\n                    _1520 = _1510.z > 0.5;\n                }\n                else\n                {\n                    _1520 = _1513;\n                }\n                if (_1520)\n                {\n                    int param_44 = _1074 + 2;\n                    vec4 _1527 = fa_light_texel(param_44);\n                    vec3 _1531 = normalize(_1527.xyz);\n                    int param_45 = _1074 + 4;\n                    vec4 _1536 = fa_light_texel(param_45);\n                    int param_46 = _1074 + 5;\n                    vec4 _1541 = fa_light_texel(param_46);\n                    if (_1513)\n                    {\n                        vec3 _1549 = -to_light;\n                        float _1556 = _1527.w;\n                        float _1572 = 0.5 / max(dot(_1549, _1531) * (sqrt(max(1.0 - (_1556 * _1556), 0.0)) / max(_1556, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1505.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1549, _1536.xyz) * _1572), 0.5 - (dot(_1549, _1541.xyz) * _1572));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1510.z > 0.5)\n                    {\n                        vec2 param_49 = _1510.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1531;\n                        vec3 param_52 = _1536.xyz;\n                        vec3 param_53 = _1541.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10411 = _1087.xyz * atten;\n    if (_1078)\n    {\n        _10411 *= fa_light_tint;\n    }\n    int _1641;\n    if (_1104)\n    {\n        _1641 = 0;\n    }\n    else\n    {\n        _1641 = ((_1090 > 1.5) && (_1090 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10411, atten, 1.0, dist, _1641);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2367;\n    if (i == 0)\n    {\n        _2367 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2383;\n        if (i == 1)\n        {\n            _2383 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2391;\n            if (i == 2)\n            {\n                _2391 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2391 = fa_shadows[24].w;\n            }\n            _2383 = _2391;\n        }\n        _2367 = _2383;\n    }\n    return _2367;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2424 = fa_shadow_depth(param, param_1);\n    float _2428;\n    if (conv.x < 0.5)\n    {\n        _2428 = _2424;\n    }\n    else\n    {\n        _2428 = (conv.y * conv.z) / (conv.z - (_2424 * (conv.z - conv.y)));\n    }\n    return _2428;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2474 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2480 = vec2(cos(_2474), sin(_2474));\n    vec2 dir = _2480;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2489;\n        if (k < 0.0)\n        {\n            _2489 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2489 = k;\n        }\n        float _2508 = clamp((_2489 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2527 = sqrt((float(i) + 0.5) * 0.0625) * _2508;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2527));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2541 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2541 < (zr - (_2527 * plane)))\n            {\n                sum += _2541;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2569 = sum / cnt;\n        float _2579;\n        if (k < 0.0)\n        {\n            _2579 = (-k) / max(_2569, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2579 = k;\n        }\n        radius = clamp(((max(zr - _2569, 0.0) * unit) * _2579) / texel_m, 1.5, 16.0);\n        dir = _2480;\n    }\n    float lit = 0.0;\n    int _2605 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2605; i_1++)\n    {\n        float _2624 = sqrt((float(i_1) + 0.5) / float(_2605)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2624));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2624 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2605);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2670 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2675 = clamp(dot(n, l), 0.0, 1.0);\n    float _2681 = sqrt(1.0 - (_2675 * _2675));\n    float _2689 = min(_2681 / max(_2675, 0.20000000298023223876953125), 4.0);\n    float _2694;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2694 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2694 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2719 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2694 * _2681)), 1.0);\n    float _2726 = _2719.x;\n    bool _2729 = _2726 < fa_shadows[ci * 1 + 16].x;\n    bool _2738;\n    if (!_2729)\n    {\n        _2738 = _2726 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2738 = _2729;\n    }\n    bool _2747;\n    if (!_2738)\n    {\n        _2747 = _2719.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2747 = _2738;\n    }\n    bool _2756;\n    if (!_2747)\n    {\n        _2756 = _2719.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2756 = _2747;\n    }\n    bool _2763;\n    if (!_2756)\n    {\n        _2763 = _2719.z > 1.0;\n    }\n    else\n    {\n        _2763 = _2756;\n    }\n    if (_2763)\n    {\n        return -1.0;\n    }\n    float _2771;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2771 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2771 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2719.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2719.z - ((_2771 * (1.0 + (0.5 * _2689))) / _2670);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2670;\n    float param_5 = _2670 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2689, 3.0)) * 0.5) / _2670;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3149 = int(fa_shadows[25].x + 0.5);\n    if (_3149 < 1)\n    {\n        return 1.0;\n    }\n    float _3164 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3149 - 1;\n    if (_3164 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3176 = _3149 > 1;\n    bool _3183;\n    if (_3176)\n    {\n        _3183 = _3164 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3183 = _3176;\n    }\n    if (_3183)\n    {\n        ci = 1;\n    }\n    bool _3187 = _3149 > 2;\n    bool _3194;\n    if (_3187)\n    {\n        _3194 = _3164 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3194 = _3187;\n    }\n    if (_3194)\n    {\n        ci = 2;\n    }\n    bool _3198 = _3149 > 3;\n    bool _3205;\n    if (_3198)\n    {\n        _3205 = _3164 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3205 = _3198;\n    }\n    if (_3205)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3216 = min(_3149, 4);\n    float _3257;\n    for (int c = ci; c < _3216; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3236 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3236;\n            break;\n        }\n        if (_3236 < 0.0)\n        {\n            continue;\n        }\n        s = _3236;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3257 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3257 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3276 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3257, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3164 - (fa_shadow_split_at(param_7) - _3276)) / _3276, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3308;\n        if ((ci + 1) < _3149)\n        {\n            _3308 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3308 = 1.0;\n        }\n        s = mix(s, _3308, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3416 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3422;\n    if (_3416)\n    {\n        _3422 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3422 = _3416;\n    }\n    if (_3422)\n    {\n        float _3436 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3444 = vec4(fa_world_pos, 1.0);\n        float _3450 = dot(fa_mesh_fs_params[28], _3444);\n        if (_3450 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3469 = vec2(dot(fa_mesh_fs_params[26], _3444), dot(fa_mesh_fs_params[27], _3444)) / vec2(_3450);\n            float _3474 = (_3469.x * 0.5) + 0.5;\n            float _3478;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3478 = (_3469.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3478 = 0.5 - (_3469.y * 0.5);\n            }\n            bool _3494 = _3474 >= 0.0;\n            bool _3500;\n            if (_3494)\n            {\n                _3500 = _3474 < 1.0;\n            }\n            else\n            {\n                _3500 = _3494;\n            }\n            bool _3506;\n            if (_3500)\n            {\n                _3506 = _3478 >= 0.0;\n            }\n            else\n            {\n                _3506 = _3500;\n            }\n            bool _3512;\n            if (_3506)\n            {\n                _3512 = _3478 < 1.0;\n            }\n            else\n            {\n                _3512 = _3506;\n            }\n            if (_3512)\n            {\n                vec4 _3537 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3474, _3478) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3540 = _3537.w > 0.5;\n                bool _3556;\n                if (_3540)\n                {\n                    _3556 = abs(_3436 - _3537.x) <= (((0.00200000009499490261077880859375 * _3436) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3556 = _3540;\n                }\n                if (_3556)\n                {\n                    rt_hit = true;\n                    rt_vis = _3537.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3563 = !rt_hit;\n    bool _3570;\n    if (!_3563)\n    {\n        _3570 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3570 = _3563;\n    }\n    if (_3570)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3586;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3586 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3586 = rt_vis;\n        }\n        return _3586;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3609 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3612 = _3609.w > 0.5;\n    bool _3622;\n    if (_3612)\n    {\n        _3622 = abs(d - _3609.x) <= tol;\n    }\n    else\n    {\n        _3622 = _3612;\n    }\n    if (_3622)\n    {\n        best = min(best, mod(floor(_3609.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2829 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2836;\n    if (!_2829)\n    {\n        _2836 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2836 = _2829;\n    }\n    if (_2836)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2849 = fa_light_texel(param);\n    float _2850 = _2849.x;\n    if (_2850 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2859 = int(_2850 + 0.5);\n    int param_1 = _2859;\n    vec4 _2863 = fa_light_texel(param_1);\n    int param_2 = _2859 + 1;\n    vec4 _2868 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2871 = _2863.y;\n    if (_2871 > 0.0)\n    {\n        float _2888 = 1.0 - smoothstep(0.75 * _2871, _2871, length(world - fa_shadows[27].xyz));\n        fade = _2888;\n        if (_2888 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2863.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2912 = (_2859 + 2) + (face * 6);\n    int param_4 = _2912;\n    int param_5 = _2912 + 1;\n    int param_6 = _2912 + 3;\n    vec4 _2926 = fa_light_texel(param_6);\n    int param_7 = _2912 + 4;\n    vec4 _2931 = fa_light_texel(param_7);\n    int param_8 = _2912 + 5;\n    vec4 _2936 = fa_light_texel(param_8);\n    float _2948 = _2936.x * max(dot(_2926, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2953 = clamp(dot(n, l), 0.0, 1.0);\n    float _2976 = clamp(dot(n, _2926.xyz), -1.0, 1.0);\n    float _2995 = min(sqrt(1.0 - (_2976 * _2976)) / max(abs(dot(n, world - lpos)) / max(dot(_2926, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2998 = _2868.y;\n    float _3000;\n    if (_2998 > 0.0)\n    {\n        _3000 = _2998;\n    }\n    else\n    {\n        _3000 = 1.5 * _2948;\n    }\n    vec4 _3020 = vec4(world + (n * (_3000 * sqrt(1.0 - (_2953 * _2953)))), 1.0);\n    float _3024 = dot(_2926, _3020);\n    float _3027 = _2936.y;\n    if (_3024 < _3027)\n    {\n        return 1.0;\n    }\n    vec2 _3042 = vec2(dot(fa_light_texel(param_4), _3020), dot(fa_light_texel(param_5), _3020)) / vec2(_3024);\n    float _3044 = _3042.x;\n    bool _3047 = _3044 < _2931.x;\n    bool _3056;\n    if (!_3047)\n    {\n        _3056 = _3044 > _2931.z;\n    }\n    else\n    {\n        _3056 = _3047;\n    }\n    bool _3065;\n    if (!_3056)\n    {\n        _3065 = _3042.y < _2931.y;\n    }\n    else\n    {\n        _3065 = _3056;\n    }\n    bool _3074;\n    if (!_3065)\n    {\n        _3074 = _3042.y > _2931.w;\n    }\n    else\n    {\n        _3074 = _3065;\n    }\n    if (_3074)\n    {\n        return 1.0;\n    }\n    float _3080 = _2868.x;\n    float _3082;\n    if (_3080 > 0.0)\n    {\n        _3082 = _3080;\n    }\n    else\n    {\n        _3082 = 1.5 * _2948;\n    }\n    vec2 param_9 = _3042;\n    vec4 param_10 = _2931;\n    float param_11 = _3024 - (_3082 * (1.0 + (0.5 * _2995)));\n    float param_12 = _2948;\n    float param_13 = 1.0;\n    float param_14 = _2936.z * 0.25;\n    float param_15 = (_2948 * min(_2995, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3027, _2936.z);\n    int param_17 = int(_2863.z + 0.5);\n    float param_18 = _2863.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3642 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3648;\n    if (_3642)\n    {\n        _3648 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3648 = _3642;\n    }\n    bool _3654;\n    if (_3648)\n    {\n        _3654 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3654 = _3648;\n    }\n    if (_3654)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3666 = fa_light_texel(param);\n        float _3667 = _3666.z;\n        if (_3667 > 0.5)\n        {\n            traced = true;\n            float _3680 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3686 = ((0.00200000009499490261077880859375 * _3680) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3692 = vec4(world, 1.0);\n            float _3697 = dot(fa_mesh_fs_params[28], _3692);\n            if (_3697 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3714 = vec2(dot(fa_mesh_fs_params[26], _3692), dot(fa_mesh_fs_params[27], _3692)) / vec2(_3697);\n                float _3719 = (_3714.x * 0.5) + 0.5;\n                float _3723;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3723 = (_3714.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3723 = 0.5 - (_3714.y * 0.5);\n                }\n                bool _3739 = _3719 >= 0.0;\n                bool _3745;\n                if (_3739)\n                {\n                    _3745 = _3719 < 1.0;\n                }\n                else\n                {\n                    _3745 = _3739;\n                }\n                bool _3751;\n                if (_3745)\n                {\n                    _3751 = _3723 >= 0.0;\n                }\n                else\n                {\n                    _3751 = _3745;\n                }\n                bool _3757;\n                if (_3751)\n                {\n                    _3757 = _3723 < 1.0;\n                }\n                else\n                {\n                    _3757 = _3751;\n                }\n                if (_3757)\n                {\n                    ivec2 _3764 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3775 = clamp(ivec2(vec2(_3719, _3723) * fa_mesh_fs_params[24].zw), ivec2(0), _3764 - ivec2(1));\n                    float _3779;\n                    if (_3667 < 1.5)\n                    {\n                        _3779 = 1.0;\n                    }\n                    else\n                    {\n                        _3779 = (_3667 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3794 = texelFetch(fa_screen_tex_fa_shadow_smp, _3775, 0);\n                    bool _3797 = _3794.w > 0.5;\n                    bool _3807;\n                    if (_3797)\n                    {\n                        _3807 = abs(_3680 - _3794.x) <= _3686;\n                    }\n                    else\n                    {\n                        _3807 = _3797;\n                    }\n                    if (_3807)\n                    {\n                        best = mod(floor(_3794.z / _3779), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3775 + ivec2(-1);\n                        ivec2 param_2 = _3764;\n                        float param_3 = _3680;\n                        float param_4 = _3686;\n                        float param_5 = _3779;\n                        float param_6 = best;\n                        float _3833 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3833;\n                        ivec2 param_7 = _3775 + ivec2(0, -1);\n                        ivec2 param_8 = _3764;\n                        float param_9 = _3680;\n                        float param_10 = _3686;\n                        float param_11 = _3779;\n                        float param_12 = _3833;\n                        float _3848 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3848;\n                        ivec2 param_13 = _3775 + ivec2(1, -1);\n                        ivec2 param_14 = _3764;\n                        float param_15 = _3680;\n                        float param_16 = _3686;\n                        float param_17 = _3779;\n                        float param_18 = _3848;\n                        float _3863 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3863;\n                        ivec2 param_19 = _3775 + ivec2(-1, 0);\n                        ivec2 param_20 = _3764;\n                        float param_21 = _3680;\n                        float param_22 = _3686;\n                        float param_23 = _3779;\n                        float param_24 = _3863;\n                        float _3878 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3878;\n                        ivec2 param_25 = _3775 + ivec2(1, 0);\n                        ivec2 param_26 = _3764;\n                        float param_27 = _3680;\n                        float param_28 = _3686;\n                        float param_29 = _3779;\n                        float param_30 = _3878;\n                        float _3893 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3893;\n                        ivec2 param_31 = _3775 + ivec2(-1, 1);\n                        ivec2 param_32 = _3764;\n                        float param_33 = _3680;\n                        float param_34 = _3686;\n                        float param_35 = _3779;\n                        float param_36 = _3893;\n                        float _3908 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3908;\n                        ivec2 param_37 = _3775 + ivec2(0, 1);\n                        ivec2 param_38 = _3764;\n                        float param_39 = _3680;\n                        float param_40 = _3686;\n                        float param_41 = _3779;\n                        float param_42 = _3908;\n                        float _3923 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3923;\n                        ivec2 param_43 = _3775 + ivec2(1);\n                        ivec2 param_44 = _3764;\n                        float param_45 = _3680;\n                        float param_46 = _3686;\n                        float param_47 = _3779;\n                        float param_48 = _3923;\n                        float _3938 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3938;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3941 = !traced;\n    bool _3948;\n    if (!_3941)\n    {\n        _3948 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3948 = _3941;\n    }\n    if (_3948)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6088 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6095;\n    if (!_6088)\n    {\n        _6095 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6095 = _6088;\n    }\n    if (_6095)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6108 = fa_light_texel(param);\n    float _6109 = _6108.y;\n    float len = _6109;\n    if (_6109 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6121 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6130 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6121);\n    if (_6130 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6136 = len;\n    float _6139 = min(_6136, 0.89999997615814208984375 * dist);\n    len = _6139;\n    float _6144 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6121);\n    float _6149 = _6144 + (0.5 * _6139);\n    vec3 _6155 = world + (gn * _6144);\n    float _6157 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6218;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6172 = (float(k) + _6157) * 0.083333335816860198974609375;\n        vec3 _6180 = _6155 + (l * (_6172 * len));\n        vec4 _6186 = vec4(_6180, 1.0);\n        float _6191 = dot(fa_mesh_fs_params[28], _6186);\n        if (_6191 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6209 = vec2(dot(fa_mesh_fs_params[26], _6186), dot(fa_mesh_fs_params[27], _6186)) / vec2(_6191);\n        float _6213 = _6209.x * 0.5;\n        float _6214 = _6213 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6218 = (_6209.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6218 = 0.5 - (_6209.y * 0.5);\n        }\n        bool _6234 = _6214 < 0.0;\n        bool _6241;\n        if (!_6234)\n        {\n            _6241 = _6214 >= 1.0;\n        }\n        else\n        {\n            _6241 = _6234;\n        }\n        bool _6248;\n        if (!_6241)\n        {\n            _6248 = _6218 < 0.0;\n        }\n        else\n        {\n            _6248 = _6241;\n        }\n        bool _6255;\n        if (!_6248)\n        {\n            _6255 = _6218 >= 1.0;\n        }\n        else\n        {\n            _6255 = _6248;\n        }\n        if (_6255)\n        {\n            break;\n        }\n        vec4 _6279 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6214, _6218) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6279.w < 0.5)\n        {\n            continue;\n        }\n        float _6297 = (dot(fa_mesh_fs_params[29].xyz, _6180) + fa_mesh_fs_params[29].w) - _6279.x;\n        if ((_6297 > _6144) && (_6297 < _6149))\n        {\n            occ = max(occ, (1.0 - (_6172 * _6172)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6214, 0.5 - _6213), min(_6218, 1.0 - _6218))));\n        }\n    }\n    return 1.0 - (occ * _6130);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6959 = fa_baked_keep(param);\n    if (_6959 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6985 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10494 = _6985.color;\n    float _10495 = _6985.attenuation;\n    float _10496 = _6985.shadow;\n    bool _6988 = _6985.type == 0;\n    if (_6988 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6985.direction;\n        float _6999 = fa_shadow_factor(param_5, param_6);\n        _10496 = _6999;\n        _10494 *= _6999;\n    }\n    else\n    {\n        bool _7010 = _6985.type != 0;\n        bool _7016;\n        if (_7010)\n        {\n            _7016 = _10495 > 0.0;\n        }\n        else\n        {\n            _7016 = _7010;\n        }\n        if (_7016)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6985.direction;\n            float _7035 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10496 = _7035;\n            _10494 *= _7035;\n        }\n    }\n    bool _7045 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7051;\n    if (_7045)\n    {\n        _7051 = _10495 > 0.0;\n    }\n    else\n    {\n        _7051 = _7045;\n    }\n    if (_7051)\n    {\n        float _7058;\n        if (_6988)\n        {\n            _7058 = 1000000000.0;\n        }\n        else\n        {\n            _7058 = _6985._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6985.direction;\n        float param_18 = _7058;\n        float _7076 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10496 *= _7076;\n        _10494 *= _7076;\n    }\n    float _7089 = _10495;\n    float _7090 = _7089 * _6959;\n    _10495 = _7090;\n    vec3 _7094 = _10494;\n    vec3 _7095 = _7094 * _6959;\n    _10494 = _7095;\n    return LightSample(_6985.direction, _7095, _7090, _10496, _6985._distance, _6985.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7129 = v - (n * dot(v, n));\n    vec3 t = _7129;\n    float _7133 = dot(_7129, _7129);\n    float l2 = _7133;\n    if (_7133 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7143;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7143 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7143 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7143;\n        l2 = dot(_7143, _7143);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7530;\n    if ((j == 0) || (j == 7))\n    {\n        _7530 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7540;\n        if ((j == 3) || (j == 4))\n        {\n            _7540 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7540 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7530 = _7540;\n    }\n    float _7561;\n    if ((j == 1) || (j == 2))\n    {\n        _7561 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7570;\n        if ((j == 5) || (j == 6))\n        {\n            _7570 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7570 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7561 = _7570;\n    }\n    return (pc + (ex * _7530)) + (ey * _7561);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7178 = dot(a, a);\n    float _7182 = dot(b, b);\n    if ((_7178 < 1.0000000195414813782625560981111e-24) || (_7182 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7196 = a * inversesqrt(_7178);\n    vec3 _7201 = b * inversesqrt(_7182);\n    float _7205 = dot(_7196, _7201);\n    float _7208 = abs(_7205);\n    float g = (((((((((((0.0416471660137176513671875 * _7208) - 0.1924748718738555908203125) * _7208) + 0.4179156124591827392578125) * _7208) - 0.616057217121124267578125) * _7208) + 0.777722418308258056640625) * _7208) - 0.999542415142059326171875) * _7208) + 1.570791721343994140625;\n    if (_7205 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7205 * _7205), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7196, _7201) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7265 = a.z > 0.0;\n    bool _7269 = b.z > 0.0;\n    if (_7265 && _7269)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7265 != _7269)\n        {\n            vec3 _7304 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7304.z = 0.0;\n            if (_7265)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7304;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7304;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7304;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7304;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7353 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7379 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7405 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7431 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7353;\n    vec3 param_1 = _7379;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7379;\n    vec3 param_7 = _7405;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7405;\n    vec3 param_13 = _7431;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7431;\n    vec3 param_19 = _7353;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7599 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7617;\n    for (int k = 0; k < (2 * _7599); k++)\n    {\n        bool _7614 = k >= _7599;\n        if (_7614)\n        {\n            _7617 = k - _7599;\n        }\n        else\n        {\n            _7617 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7599 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7663 = 2 * _7617;\n            int param_4 = _7663 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7663 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7663 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7700 = bvec4(_7614);\n        vec4 param_16 = vec4(_7700.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7700.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7700.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7700.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7711 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7614)\n        {\n            vec2 _10764 = sum;\n            _10764.y = _10764.y + _7711;\n            sum = _10764;\n        }\n        else\n        {\n            vec2 _10767 = sum;\n            _10767.x = _10767.x + _7711;\n            sum = _10767;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7735 = fa_light_base(param);\n    int param_1 = _7735;\n    int param_2 = _7735 + 1;\n    int param_3 = _7735 + 2;\n    int param_4 = _7735 + 4;\n    vec4 _7757 = fa_light_texel(param_4);\n    int param_5 = _7735 + 5;\n    vec4 _7762 = fa_light_texel(param_5);\n    int param_6 = _7735 + 6;\n    vec4 _7767 = fa_light_texel(param_6);\n    float _7768 = _7767.w;\n    vec3 _7773 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7775 = _7768 < 1.5;\n    bool _7782;\n    if (_7775)\n    {\n        _7782 = dot(normalize(fa_light_texel(param_3).xyz), _7773) >= 0.0;\n    }\n    else\n    {\n        _7782 = _7775;\n    }\n    if (_7782)\n    {\n        return vec3(0.0);\n    }\n    bool _7791 = (_7768 > 0.5) && _7775;\n    float _7795 = _7791 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7798 = _7757.xyz;\n    float _7800 = _7757.w;\n    vec3 _7806 = _7762.xyz;\n    float _7808 = _7762.w;\n    vec3 up = _7806 * (_7808 * _7795);\n    float _7814;\n    if (_7791)\n    {\n        _7814 = (3.1415927410125732421875 * _7800) * _7800;\n    }\n    else\n    {\n        _7814 = (4.0 * _7800) * _7808;\n    }\n    if (_7768 > 1.5)\n    {\n        vec3 _7840 = cross(_7798, -_7773);\n        vec3 perp = _7840;\n        float _7844 = dot(_7840, _7840);\n        vec3 _7847;\n        if (_7844 > 1.0000000133514319600180897396058e-10)\n        {\n            _7847 = perp * inversesqrt(_7844);\n        }\n        else\n        {\n            _7847 = _7806;\n        }\n        perp = _7847;\n        up = _7847 * _7808;\n    }\n    float _7868 = max(_7814, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7878 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7878;\n    vec3 param_10 = n;\n    vec3 param_11 = _7773;\n    vec3 param_12 = _7878;\n    vec3 param_13 = n;\n    vec3 param_14 = _7798 * (_7800 * _7795);\n    vec3 param_15 = _7878;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7909 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7909;\n    vec2 param_21 = _7909 + vec2(64.0, 0.0);\n    vec4 _7919 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7768;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7931 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7931.x) + (((f0 * _7919.x) + ((vec3(f90) - f0) * _7919.y)) * _7931.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7773, _7773)) + _7868) / _7868) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5699 = 1.0 / alpha;\n    return ((2.0 + _5699) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5699)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5734 = max(dot(L.nc, l), 0.0);\n    float _5740 = max(dot(L.nc, h), 0.0);\n    float _5749 = ((_5740 * _5740) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5749) * _5749)) * (0.5 / max(mix((2.0 * _5734) * L.coat_ndv, _5734 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5734)) * _5734;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7968;\n    if (L.sheen_on)\n    {\n        _7968 = L.sheen_scale;\n    }\n    else\n    {\n        _7968 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7968);\n    vec3 _7981 = normalize(l + v);\n    int param = li;\n    vec3 _7992 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8001 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7981), 0.0);\n        float param_3 = _8001;\n        float param_4 = ndv;\n        result += ((L.sheen * _7992) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8001)) * _8001) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7981;\n        float param_8 = max(dot(v, _7981), 0.0);\n        result += (_7992 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5602 = tdh / at;\n    float _5606 = bdh / ab;\n    float _5618 = ((_5602 * _5602) + (_5606 * _5606)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5618) * _5618);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5802 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5806 = max(_5802 * 0.25, 1.0);\n    float _5828 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5832 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5828) * pow(sqrt(max(1.0 - (_5828 * _5828), 0.0)), _5802)) * (_5802 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5832) * pow(sqrt(max(1.0 - (_5832 * _5832), 0.0)), _5806)) * (_5806 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5879 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5892 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5958 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5958) * _5958);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5892 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5879);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5892;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5892 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5879, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5879));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4864 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4867 = _4864.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4867 * _4867, exp2((-9.27999973297119140625) * ndv)) * _4867) + _4864.y)) + _4864.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4307 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4314 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4321 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4327 = dot(bx.xyz, d);\n    float _4331 = dot(by.xyz, d);\n    float _4335 = dot(bz.xyz, d);\n    float _4341;\n    if (_4327 > 9.9999999747524270787835121154785e-07)\n    {\n        _4341 = (1.0 - _4307) / _4327;\n    }\n    else\n    {\n        float _4355;\n        if (_4327 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4355 = ((-1.0) - _4307) / _4327;\n        }\n        else\n        {\n            _4355 = 1000000015047466219876688855040.0;\n        }\n        _4341 = _4355;\n    }\n    float tx = _4341;\n    float _4372;\n    if (_4331 > 9.9999999747524270787835121154785e-07)\n    {\n        _4372 = (1.0 - _4314) / _4331;\n    }\n    else\n    {\n        float _4385;\n        if (_4331 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4385 = ((-1.0) - _4314) / _4331;\n        }\n        else\n        {\n            _4385 = 1000000015047466219876688855040.0;\n        }\n        _4372 = _4385;\n    }\n    float ty = _4372;\n    float _4401;\n    if (_4335 > 9.9999999747524270787835121154785e-07)\n    {\n        _4401 = (1.0 - _4321) / _4335;\n    }\n    else\n    {\n        float _4414;\n        if (_4335 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4414 = ((-1.0) - _4321) / _4335;\n        }\n        else\n        {\n            _4414 = 1000000015047466219876688855040.0;\n        }\n        _4401 = _4414;\n    }\n    float _4426 = tx;\n    float _4429 = (_4426 > 0.0) ? _4426 : 1000000015047466219876688855040.0;\n    tx = _4429;\n    float _4430 = ty;\n    float _4433 = (_4430 > 0.0) ? _4430 : 1000000015047466219876688855040.0;\n    ty = _4433;\n    float _4443 = min(_4429, min(_4433, (_4401 > 0.0) ? _4401 : 1000000015047466219876688855040.0));\n    if (_4443 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4459 = (fa_world_pos + (d * _4443)) - posw.xyz;\n    vec3 _4464;\n    if (dot(_4459, _4459) > 1.0000000133514319600180897396058e-10)\n    {\n        _4464 = normalize(_4459);\n    }\n    else\n    {\n        _4464 = d;\n    }\n    return _4464;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4139;\n    if (lv == 0)\n    {\n        _4139 = 0.0;\n    }\n    else\n    {\n        _4139 = res + 2.0;\n    }\n    float _4149;\n    if (lv == 0)\n    {\n        _4149 = 0.0;\n    }\n    else\n    {\n        _4149 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4139, _4149)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4195;\n    if (res > 64.5)\n    {\n        _4195 = 5.0;\n    }\n    else\n    {\n        _4195 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4210 = clamp(rough, 0.0, 1.0) * (_4195 - 1.0);\n    int _4217 = int(min(floor(_4210), _4195 - 2.0));\n    float _4222 = _4210 - float(_4217);\n    vec3 param = d;\n    vec2 _4226 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4217;\n    vec2 param_4 = _4226;\n    vec3 _4236 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4222 < 0.00200000009499490261077880859375)\n    {\n        return _4236;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4217 + 1;\n    vec2 param_8 = _4226;\n    return mix(_4236, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4222));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4482 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4486 = _4482 > 0.0005000000237487256526947021484375;\n    bool _4493;\n    if (_4486)\n    {\n        _4493 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4493 = _4486;\n    }\n    if (_4493)\n    {\n        float _4499 = rough * rough;\n        float _4530 = 0.60000002384185791015625 * _4499;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4499)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4530, 0.0500000007450580596923828125 + _4530, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4499 * 0.60000002384185791015625)) * _4482;\n    }\n    vec4 _4594;\n    vec4 _4615;\n    vec4 _4629;\n    vec4 _4643;\n    vec4 _4657;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4482;\n        bool _4584;\n        if (_4486)\n        {\n            _4584 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4584 = _4486;\n        }\n        bool run = _4584;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4594 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4594 = fa_mesh_fs_params[47];\n            }\n            origin = _4594.xy;\n            res = _4594.z;\n            wgt = _4594.w;\n            run = _4594.w > 0.0;\n            if (t == 1)\n            {\n                _4615 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4615 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4629 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4629 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4643 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4643 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4657 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4657 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4615;\n                vec4 param_2 = _4629;\n                vec4 param_3 = _4643;\n                vec4 param_4 = _4657;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5422 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5422, _5422) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5422), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5450;\n            if (L.aniso >= 0.0)\n            {\n                _5450 = L.b;\n            }\n            else\n            {\n                _5450 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5450, v), _5450), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5481 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5481.x) + (vec3(L.f90) * _5481.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5551 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5551.x) + _5551.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6401 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6405 = fa_xm_origin(param_1);\n    vec2 _6411 = (uv * _6401) - vec2(0.5);\n    vec2 _6414 = fract(_6411);\n    vec2 _6417 = floor(_6411);\n    vec2 param_2 = _6401;\n    vec2 param_3 = _6405;\n    vec2 param_4 = _6417;\n    vec2 param_5 = _6401;\n    vec2 param_6 = _6405;\n    vec2 param_7 = _6417 + vec2(1.0, 0.0);\n    vec2 param_8 = _6401;\n    vec2 param_9 = _6405;\n    vec2 param_10 = _6417 + vec2(0.0, 1.0);\n    vec2 param_11 = _6401;\n    vec2 param_12 = _6405;\n    vec2 param_13 = _6417 + vec2(1.0);\n    vec3 _6459 = vec3(_6414.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6459), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6459), vec3(_6414.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6478 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6482 = clamp(lod, 0.0, _6478);\n    int _6486 = int(floor(_6482));\n    int param = _6486;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6496 = float(_6486);\n    float _6497 = _6482 - _6496;\n    bool _6499 = _6497 > 0.001000000047497451305389404296875;\n    bool _6506;\n    if (_6499)\n    {\n        _6506 = _6496 < _6478;\n    }\n    else\n    {\n        _6506 = _6499;\n    }\n    if (_6506)\n    {\n        int param_2 = _6486 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6497));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6532 = fa_env_brdf(param, param_1);\n    vec3 _6556 = ((vec3(1.0) - clamp((f0 * _6532.x) + (vec3(f90) * _6532.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6556;\n    float _6562 = max(s.thickness, 0.0);\n    bool _6567 = _6562 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6567)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6562);\n    }\n    bool _6592 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6598;\n    if (_6592)\n    {\n        _6598 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6598 = _6592;\n    }\n    bool _6605;\n    if (!_6598)\n    {\n        _6605 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6605 = _6598;\n    }\n    if (_6605)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6620 = vec4(fa_world_pos, 1.0);\n    float _6625 = dot(fa_mesh_fs_params[28], _6620);\n    vec2 uv0 = vec2(0.5);\n    if (_6625 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6643 = vec2(dot(fa_mesh_fs_params[26], _6620), dot(fa_mesh_fs_params[27], _6620)) / vec2(_6625);\n        float _6651;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6651 = (_6643.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6651 = 0.5 - (_6643.y * 0.5);\n        }\n        uv0 = vec2((_6643.x * 0.5) + 0.5, _6651);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6672 = fa_xm_size(param_2);\n        vec2 _6680 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6672);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6680), 0).w > 0.5)\n        {\n            int _6700 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6723 = abs(dx) > _6700;\n                    bool _6731;\n                    if (!_6723)\n                    {\n                        _6731 = abs(dy) > _6700;\n                    }\n                    else\n                    {\n                        _6731 = _6723;\n                    }\n                    if (_6731)\n                    {\n                        continue;\n                    }\n                    vec4 _6752 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6680 + vec2(float(dx), float(dy)), vec2(0.0), _6672 - vec2(1.0))), 0);\n                    if (_6752.w > 0.5)\n                    {\n                        acc += _6752.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6556 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6567)\n    {\n        vec4 _6800 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6562), 1.0);\n        float _6805 = dot(fa_mesh_fs_params[28], _6800);\n        uv = vec2(0.5);\n        if (_6805 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6822 = vec2(dot(fa_mesh_fs_params[26], _6800), dot(fa_mesh_fs_params[27], _6800)) / vec2(_6805);\n            float _6830;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6830 = (_6822.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6830 = 0.5 - (_6822.y * 0.5);\n            }\n            uv = vec2((_6822.x * 0.5) + 0.5, _6830);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3336 = int(fa_shadows[25].x + 0.5);\n    float _3346 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3351 = _3336 > 0;\n    bool _3360;\n    if (_3351)\n    {\n        int param = _3336 - 1;\n        _3360 = _3346 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3360 = _3351;\n    }\n    if (_3360)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3366 = _3336 > 1;\n        bool _3373;\n        if (_3366)\n        {\n            _3373 = _3346 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3373 = _3366;\n        }\n        if (_3373)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3379 = _3336 > 2;\n        bool _3386;\n        if (_3379)\n        {\n            _3386 = _3346 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3386 = _3379;\n        }\n        if (_3386)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3392 = _3336 > 3;\n        bool _3399;\n        if (_3392)\n        {\n            _3399 = _3346 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3399 = _3392;\n        }\n        if (_3399)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8148 = ivec2(frag) & ivec2(3);\n    int _8151 = _8148.x;\n    int _8154 = _8148.y;\n    int _8155 = _8154 & 1;\n    int _8168 = _8154 >> 1;\n    return (float((4 * ((2 * ((_8151 & 1) ^ _8155)) + _8155)) + ((2 * ((_8151 >> 1) ^ _8168)) + _8168)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8191 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8191)\n    {\n        vec3 param = c;\n        vec3 _8196 = fa_linear_to_srgb(param);\n        c = _8196;\n    }\n    float _8201 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8206;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8206 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8206 = 0.5;\n    }\n    c = floor((c * _8201) + vec3(_8206)) / vec3(_8201);\n    if (_8191)\n    {\n        vec3 param_2 = c;\n        vec3 _8232 = fa_srgb_to_linear(param_2);\n        c = _8232;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10068 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10068 = -_10068;\n    }\n    vec2 param = fa_uv;\n    vec2 _9344 = fa_retro_uv(param);\n    vec3 _9354 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n    Surface _9362 = fa_standard_surface(param_2);\n    vec3 _10099 = _9362.albedo;\n    float _10100 = _9362.alpha;\n    vec3 _10101 = _9362.normal;\n    float _10102 = _9362.metallic;\n    float _10103 = _9362.roughness;\n    float _10104 = _9362.occlusion;\n    vec3 _10105 = _9362.emission;\n    float _10106 = _9362.clearcoat;\n    float _10107 = _9362.clearcoat_roughness;\n    vec3 _10108 = _9362.sheen_color;\n    float _10109 = _9362.sheen_roughness;\n    float _10110 = _9362.anisotropy;\n    float _10111 = _9362.anisotropy_rotation;\n    float _10112 = _9362.specular;\n    float _10113 = _9362.ior;\n    vec3 _10114 = _9362.specular_color;\n    float _10115 = _9362.transmission;\n    float _10116 = _9362.thickness;\n    vec3 _10117 = _9362.attenuation_color;\n    float _10118 = _9362.attenuation_distance;\n    float _10119 = _9362.hair;\n    float _10120 = _9362.hair_shift;\n    float _10121 = _9362.hair_secondary_shift;\n    vec3 _10122 = _9362.hair_secondary_color;\n    float _10123 = _9362.hair_wrap;\n    vec2 _10124 = _9362.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n    Surface param_4 = _9362;\n    surface(param_3, param_4);\n    _10099 = param_4.albedo;\n    _10100 = param_4.alpha;\n    _10101 = param_4.normal;\n    _10102 = param_4.metallic;\n    _10103 = param_4.roughness;\n    _10104 = param_4.occlusion;\n    _10105 = param_4.emission;\n    _10106 = param_4.clearcoat;\n    _10107 = param_4.clearcoat_roughness;\n    _10108 = param_4.sheen_color;\n    _10109 = param_4.sheen_roughness;\n    _10110 = param_4.anisotropy;\n    _10111 = param_4.anisotropy_rotation;\n    _10112 = param_4.specular;\n    _10113 = param_4.ior;\n    _10114 = param_4.specular_color;\n    _10115 = param_4.transmission;\n    _10116 = param_4.thickness;\n    _10117 = param_4.attenuation_color;\n    _10118 = param_4.attenuation_distance;\n    _10119 = param_4.hair;\n    _10120 = param_4.hair_shift;\n    _10121 = param_4.hair_secondary_shift;\n    _10122 = param_4.hair_secondary_color;\n    _10123 = param_4.hair_wrap;\n    _10124 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10068;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10099 = param_7;\n    _10101 = param_8;\n    float param_9 = _10100;\n    float _9389 = fa_alpha_clip(param_9);\n    _10100 = _9389;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10099;\n    }\n    else\n    {\n        vec3 _9408 = normalize(_10101);\n        float _9415 = clamp(_10102, 0.0, 1.0);\n        float _9419 = clamp(_10103, 0.0500000007450580596923828125, 1.0);\n        float _9423 = _9419 * _9419;\n        float _9427 = _9423 * _9423;\n        float _9432 = max(dot(_9408, _9354), 9.9999997473787516355514526367188e-05);\n        float _9438 = 1.0 - _9415;\n        float _9439 = clamp(_10115, 0.0, 1.0) * _9438;\n        vec3 _9448 = (_10099 * _9438) * (1.0 - _9439);\n        vec3 _9455 = mix(vec3(0.039999999105930328369140625), _10099, vec3(_9415));\n        vec3 f0 = _9455;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n        Surface param_11 = Surface(_10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107, _10108, _10109, _10110, _10111, _10112, _10113, _10114, _10115, _10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124);\n        vec3 param_12 = _9408;\n        vec3 param_13 = _9354;\n        float param_14 = _9415;\n        float param_15 = _9419;\n        vec3 param_16 = _9455;\n        FaLayers _9471 = fa_layers_setup(param_10, param_11, param_12, param_13, param_14, param_15, param_16);\n        f0 = param_16;\n        vec3 param_17 = _9408;\n        vec3 lit = (fa_indirect_diffuse(param_17) * _9448) * _10104;\n        if (_9471.on)\n        {\n            lit *= _9471.base_scale;\n        }\n        int _9493 = fa_cl_ndir + fa_cl_local;\n        float _9558;\n        for (int ln = 0; ln < _9493; ln++)\n        {\n            int param_18 = ln;\n            int _9506 = fa_cl_light(param_18);\n            int param_19 = _9506;\n            if (fa_baked_keep(param_19) <= 0.0)\n            {\n                continue;\n            }\n            int param_20 = _9506;\n            vec3 param_21 = fa_world_pos;\n            vec3 param_22 = _10068;\n            LightSample _9522 = fa_light_shadowed(param_20, param_21, param_22);\n            float _9530 = max(dot(_9408, _9522.direction), 0.0);\n            float _9536 = _9522.attenuation * _9522.shadow;\n            vec3 _9541 = normalize(_9522.direction + _9354);\n            float _9546 = max(dot(_9408, _9541), 0.0);\n            float _9551 = max(dot(_9354, _9541), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9471.on)\n                {\n                    _9558 = _9471.f90;\n                }\n                else\n                {\n                    _9558 = 1.0;\n                }\n                int param_23 = _9506;\n                vec3 param_24 = fa_world_pos;\n                vec3 param_25 = _9408;\n                vec3 param_26 = _9354;\n                vec3 param_27 = _9448;\n                vec3 param_28 = f0;\n                float param_29 = _9558;\n                float param_30 = _9419;\n                float param_31 = _9432;\n                float param_32 = _9536;\n                vec3 area = fa_area_shade(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32);\n                if (_9471.on)\n                {\n                    FaLayers param_33 = _9471;\n                    vec3 param_34 = area;\n                    int param_35 = _9506;\n                    vec3 param_36 = _9408;\n                    vec3 param_37 = _9354;\n                    vec3 param_38 = _9522.direction;\n                    float param_39 = _9432;\n                    float param_40 = _9536;\n                    area = fa_area_layers(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9471.on)\n                {\n                    FaLayers param_41 = _9471;\n                    vec3 param_42 = _9448;\n                    vec3 param_43 = f0;\n                    vec3 param_44 = _9408;\n                    vec3 param_45 = _9354;\n                    vec3 param_46 = _9522.direction;\n                    vec3 param_47 = _9541;\n                    float param_48 = _9530;\n                    float param_49 = _9432;\n                    float param_50 = _9546;\n                    float param_51 = _9551;\n                    float param_52 = _9423;\n                    float param_53 = _9427;\n                    int param_54 = _9506;\n                    lit += (fa_layers_light(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53) * ((fa_light_rgb(param_54) * fa_light_tint) * _9536));\n                }\n                else\n                {\n                    float _9660 = ((_9546 * _9546) * (_9427 - 1.0)) + 1.0;\n                    int param_55 = _9506;\n                    lit += (((_9448 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9551, 5.0))) * (((_9427 / ((3.1415927410125732421875 * _9660) * _9660)) * (0.5 / max(mix((2.0 * _9530) * _9432, _9530 + _9432, _9423), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9530))) * (fa_light_rgb(param_55) * fa_light_tint)) * (_9530 * _9536));\n                }\n            }\n        }\n        FaLayers param_56 = _9471;\n        vec3 param_57 = _9408;\n        vec3 param_58 = _9354;\n        vec3 param_59 = f0;\n        float param_60 = _9419;\n        float param_61 = _10104;\n        lit += fa_layers_ibl(param_56, param_57, param_58, param_59, param_60, param_61);\n        if (_9439 > 0.0)\n        {\n            float _9739;\n            if (_9471.on)\n            {\n                _9739 = _9471.f90;\n            }\n            else\n            {\n                _9739 = 1.0;\n            }\n            float _9747;\n            if (_9471.on)\n            {\n                _9747 = _9471.base_scale;\n            }\n            else\n            {\n                _9747 = 1.0;\n            }\n            Surface param_62 = Surface(_10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107, _10108, _10109, _10110, _10111, _10112, _10113, _10114, _10115, _10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124);\n            vec3 param_63 = _9408;\n            vec3 param_64 = _9354;\n            float param_65 = _9419;\n            vec3 param_66 = f0;\n            float param_67 = _9739;\n            float param_68 = _9747;\n            float param_69 = _9439;\n            float param_70 = fa_tr_blend;\n            vec3 _9771 = fa_transmitted(param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70);\n            fa_tr_blend = param_70;\n            lit += _9771;\n        }\n        result = lit;\n    }\n    vec3 _9778 = result;\n    vec3 _9779 = _9778 + _10105;\n    result = _9779;\n    vec3 param_71 = _9779;\n    vec3 param_72 = fa_world_pos;\n    result = fa_shadow_debug(param_71, param_72);\n    bool _9788 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9795;\n    if (!_9788)\n    {\n        _9795 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9795 = _9788;\n    }\n    if (_9795)\n    {\n        vec3 _9804 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9810 = dot(_9804, fa_mesh_fs_params[9].xyz);\n        bool _9814 = fa_mesh_fs_params[9].w > 0.5;\n        float _9815;\n        if (_9814)\n        {\n            _9815 = _9810;\n        }\n        else\n        {\n            _9815 = length(_9804);\n        }\n        float _9827 = _9815 - fa_mesh_fs_params[8].x;\n        if (_9827 > 0.0)\n        {\n            float _9836 = fa_mesh_fs_params[7].w * _9827;\n            float tau = _9836 * _9836;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9852;\n                if (_9814)\n                {\n                    _9852 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9810);\n                }\n                else\n                {\n                    _9852 = fa_mesh_fs_params[0].y;\n                }\n                float _9873 = mix(_9852, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9815, 0.0, 1.0));\n                float _9877 = fa_world_pos.y - _9873;\n                float _9882 = _9873 - fa_mesh_fs_params[8].z;\n                float _9887 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9890 = _9882 <= 0.0;\n                bool _9891 = !_9890;\n                bool _9897;\n                if (_9891)\n                {\n                    _9897 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9897 = _9890;\n                }\n                float _9898;\n                if (_9897)\n                {\n                    _9898 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9898 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9882, 80.0));\n                }\n                bool _9925;\n                if (_9891)\n                {\n                    _9925 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9925 = _9890;\n                }\n                float _9926;\n                if (_9925)\n                {\n                    _9926 = fa_mesh_fs_params[8].y * _9882;\n                }\n                else\n                {\n                    _9926 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9882, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9951 = _9887 <= 0.0;\n                bool _9958;\n                if (!_9951)\n                {\n                    _9958 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9958 = _9951;\n                }\n                float _9959;\n                if (_9958)\n                {\n                    _9959 = fa_mesh_fs_params[8].y * _9887;\n                }\n                else\n                {\n                    _9959 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9887, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9986;\n                if (abs(_9877) < 0.001000000047497451305389404296875)\n                {\n                    _9986 = _9898;\n                }\n                else\n                {\n                    _9986 = (_9959 - _9926) / _9877;\n                }\n                tau += (_9827 * max(_9986, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9815 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10039 = 1.0 - fa_tr_blend;\n        result /= vec3(_10039);\n        _10100 *= _10039;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_73 = result;\n        vec3 _10056 = fa_retro_depth(param_73);\n        result = _10056;\n    }\n    fa_frag_color = vec4(result, _10100);\n}\n\n",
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
            "inst_name": "_645",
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
            "inst_name": "_2377",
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
            "inst_name": "_8070",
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
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _284 = int(fa_skin[0].y);\n    if (_284 < 0)\n    {\n        return;\n    }\n    int param = _284;\n    vec4 _293 = fa_pal_texel(param);\n    int _299 = min(int(_293.x), 64);\n    int _303 = int(_293.y);\n    int _308 = max(int(_293.z), 1);\n    int _312 = int(_293.w);\n    int _315 = _312 & 1;\n    int _316 = 1 + _315;\n    int _320 = _316 + ((_312 >> 1) & 1);\n    if (gl_VertexID >= _303)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _360;\n    for (int i = 0; i < _299; i++)\n    {\n        int param_1 = (_284 + 1) + (i >> 1);\n        vec4 _355 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _360 = _355.xy;\n        }\n        else\n        {\n            _360 = _355.zw;\n        }\n        int _378 = ((int(_360.x) * _303) + gl_VertexID) * _320;\n        int param_2 = _378;\n        int param_3 = _308;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _360.y);\n        if (shading)\n        {\n            if (_315 != 0)\n            {\n                int param_4 = _378 + 1;\n                int param_5 = _308;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _360.y);\n            }\n            if ((_312 & 2) != 0)\n            {\n                int param_6 = _378 + _316;\n                int param_7 = _308;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _360.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _437 = tangent;\n    vec3 _439 = _437.xyz + dt;\n    tangent.x = _439.x;\n    tangent.y = _439.y;\n    tangent.z = _439.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _174 = cross(model[1].xyz, model[2].xyz);\n    float _178 = (dot(model[0].xyz, _174) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_174 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _178, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _178), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _81 = fa_mesh_vs_params[11].x > 0.0;\n    bool _89;\n    if (_81)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _81;\n    }\n    if (_89)\n    {\n        vec2 _103 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        vec2 _119 = (floor(((_104.xy / vec2(_107)) * _103) + vec2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _131;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _471 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _606 = _471.world_pos;\n    fa_world_pos = _606;\n    fa_world_normal = _471.world_normal;\n    fa_world_tangent = _471.world_tangent;\n    fa_vertex_color = _471.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_606, 1.0);\n    vec4 _500 = fa_retro_snap(param_6);\n    vec2 param_7 = _471.uv;\n    vec4 param_8 = _500;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _500;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4975[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8132;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8132 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8132 = uv;\n    }\n    return _8132;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1659 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1666;\n    if (!_1659)\n    {\n        _1666 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1666 = _1659;\n    }\n    bool _1674;\n    if (!_1666)\n    {\n        _1674 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1674 = _1666;\n    }\n    bool _1681;\n    if (!_1674)\n    {\n        _1681 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1681 = _1674;\n    }\n    bool _1688;\n    if (!_1681)\n    {\n        _1688 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1688 = _1681;\n    }\n    if (_1688)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1698 = vec4(world_pos, 1.0);\n    float _1704 = dot(fa_mesh_fs_params[16], _1698);\n    if (!(_1704 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1726 = vec2(dot(fa_mesh_fs_params[14], _1698), dot(fa_mesh_fs_params[15], _1698)) / vec2(_1704);\n    int _1730 = int(fa_mesh_fs_params[18].x);\n    int _1734 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1734) + clamp(int(floor(((_1726.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1734 - 1)) * _1730)) + clamp(int(floor(((_1726.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1730 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1810 = fa_cluster_texel(param);\n    return ivec2(int(_1810.x), int(_1810.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6904 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6907 = fwidth(_6904);\n    bool _6910 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6917;\n    if (!_6910)\n    {\n        _6917 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6917 = _6910;\n    }\n    if (_6917)\n    {\n        fa_rt_slope = min(1.5 * _6907, 0.100000001490116119384765625 * _6904);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6933 = fa_cluster_lookup(param);\n    fa_cl_slot = _6933.x;\n    fa_cl_local = _6933.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8116 = fa_linear_to_srgb(param);\n        c = _8116;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8124 = fa_srgb_to_linear(param_1);\n            c = _8124;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _561;\n    if (i.front_facing)\n    {\n        _561 = i.world_normal;\n    }\n    else\n    {\n        _561 = -i.world_normal;\n    }\n    vec3 _585 = normalize(i.world_tangent.xyz - (_561 * dot(_561, i.world_tangent.xyz)));\n    vec3 _612 = normalize(((_585 * m.x) + ((cross(_561, _585) * i.world_tangent.w) * m.y)) + (_561 * m.z));\n    vec3 _615;\n    if (i.front_facing)\n    {\n        _615 = _612;\n    }\n    else\n    {\n        _615 = -_612;\n    }\n    return _615;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8264 = fa_tex_fix(param_2, param_3);\n    vec4 _10787 = base_t;\n    _10787.x = _8264.x;\n    _10787.y = _8264.y;\n    _10787.z = _8264.z;\n    base_t = _10787;\n    vec4 _8278 = (_10787 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10514 = i.world_normal;\n    vec2 _10537 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8313 * 2.0) - vec3(1.0);\n        bool _8320 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8327;\n        if (_8320)\n        {\n            _8327 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8327 = _8320;\n        }\n        if (_8327)\n        {\n            _10537 = m.xy;\n        }\n        else\n        {\n            vec3 _8336 = m;\n            vec2 _8338 = _8336.xy * fa_mesh_fs_params[6].x;\n            vec3 _10795 = _8336;\n            _10795.x = _8338.x;\n            _10795.y = _8338.y;\n            m = _10795;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10795;\n            _10514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8368 = fa_tex_fix(param_12, param_13);\n    vec4 _10798 = mrt;\n    _10798.x = _8368.x;\n    _10798.y = _8368.y;\n    _10798.z = _8368.z;\n    mrt = _10798;\n    vec4 _8398 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8398.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8441 = fa_tex_fix(param_20, param_21);\n    float _10519 = fa_mesh_fs_params[20].x;\n    float _10520 = fa_mesh_fs_params[20].y;\n    float _10523 = fa_mesh_fs_params[20].z;\n    float _10522 = fa_mesh_fs_params[21].w;\n    float _10525 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10519 *= _8409.y;\n            _10520 *= _8409.z;\n            _10522 *= _8398.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10523 *= mrt.x;\n            _10525 *= mrt.w;\n        }\n    }\n    return Surface(_8278.xyz, _8278.w, _10514, clamp(fa_mesh_fs_params[5].x * _8368.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8368.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8441), _10519, _10520, fa_mesh_fs_params[21].xyz, _10522, _10523, fa_mesh_fs_params[20].w, _10525, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10537);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1890 = rect.zw - rect.xy;\n    vec2 _1894 = _1890 * atlas;\n    vec2 _1898 = ddx * _1894;\n    vec2 _1902 = ddy * _1894;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1890), clamp(0.5 * log2(max(max(dot(_1898, _1898), dot(_1902, _1902)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1935 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1942;\n    if (!_1935)\n    {\n        _1942 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1942 = _1935;\n    }\n    if (_1942)\n    {\n        return;\n    }\n    vec3 _1948 = dFdx(world_pos);\n    vec3 _1951 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1955 = fa_cluster_texel(param);\n    int _1959 = int(_1955.w);\n    if (_1959 < 1)\n    {\n        return;\n    }\n    int _1969 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1969;\n    vec4 _1973 = fa_light_texel(param_1);\n    vec2 _1976 = _1973.yz;\n    int _1980 = int(_1973.w);\n    int param_2 = _1969 + 1;\n    vec4 _1985 = fa_light_texel(param_2);\n    float _1986 = _1985.x;\n    int _1992 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1996 = int(_1955.z);\n    vec3 _2261;\n    for (int k = 0; k < _1959; k++)\n    {\n        int _2009 = _1996 + k;\n        int param_3 = _1980 + (_2009 >> 2);\n        int _2026 = (_1969 + 2) + (int(fa_light_texel(param_3)[_2009 & 3]) * 7);\n        int param_4 = _2026 + 6;\n        vec4 _2031 = fa_light_texel(param_4);\n        if (((int(_2031.w + 0.5) >> _1992) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2026;\n        vec4 _2046 = fa_light_texel(param_5);\n        int param_6 = _2026 + 1;\n        vec4 _2051 = fa_light_texel(param_6);\n        int param_7 = _2026 + 2;\n        vec4 _2056 = fa_light_texel(param_7);\n        vec3 _2059 = _2046.xyz;\n        float _2064 = dot(_2059, world_pos) + _2046.w;\n        vec3 _2066 = _2051.xyz;\n        float _2071 = dot(_2066, world_pos) + _2051.w;\n        vec3 _2073 = _2056.xyz;\n        float _2078 = dot(_2073, world_pos) + _2056.w;\n        bool _2083 = abs(_2064) > 0.5;\n        bool _2091;\n        if (!_2083)\n        {\n            _2091 = abs(_2071) > 0.5;\n        }\n        else\n        {\n            _2091 = _2083;\n        }\n        bool _2099;\n        if (!_2091)\n        {\n            _2099 = abs(_2078) > 0.5;\n        }\n        else\n        {\n            _2099 = _2091;\n        }\n        if (_2099)\n        {\n            continue;\n        }\n        float _2114 = clamp(dot(geo_normal, normalize(_2073)) * _2031.z, 0.0, 1.0);\n        if (_2114 <= 0.0)\n        {\n            continue;\n        }\n        float _2134 = (clamp((0.5 - abs(_2078)) * 10.0, 0.0, 1.0) * _2114) * _2031.x;\n        vec2 _2142 = vec2(_2064 + 0.5, 0.5 - _2071);\n        vec2 _2152 = vec2(dot(_2059, _1948), dot(_2066, _1948));\n        vec2 _2162 = vec2(dot(_2059, _1951), dot(_2066, _1951));\n        int param_8 = _2026 + 5;\n        vec4 _2167 = fa_light_texel(param_8);\n        int param_9 = _2026 + 3;\n        vec4 _2172 = fa_light_texel(param_9);\n        int param_10 = _2026 + 4;\n        vec4 _2177 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2167.xyz;\n        bool _2187 = _2172.z > _2172.x;\n        if (_2187)\n        {\n            vec4 param_11 = _2172;\n            vec2 param_12 = _2142;\n            vec2 param_13 = _1976;\n            vec2 param_14 = _2152;\n            vec2 param_15 = _2162;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1986 > 0.5) && (_1986 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2213 = fa_dc_to_linear(param_16);\n                vec4 _10614 = tx;\n                _10614.x = _2213.x;\n                _10614.y = _2213.y;\n                _10614.z = _2213.z;\n                tx = _10614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2134 * tex_a) * _2167.w, 0.0, 1.0)));\n        if (_2177.z > _2177.x)\n        {\n            vec4 param_17 = _2177;\n            vec2 param_18 = _2142;\n            vec2 param_19 = _1976;\n            vec2 param_20 = _2152;\n            vec2 param_21 = _2162;\n            vec4 _2257 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1986 > 1.5)\n            {\n                vec3 param_22 = _2257.xyz;\n                vec3 _2267 = fa_dc_to_srgb(param_22);\n                _2261 = _2267;\n            }\n            else\n            {\n                _2261 = _2257.xyz;\n            }\n            vec3 _2276 = (_2261 * 2.0) - vec3(1.0);\n            vec2 _2281 = _2276.xy * _2031.y;\n            vec3 _2303 = (normalize(_2059) * _2281.x) + (normalize(_2066) * _2281.y);\n            vec3 _2306 = normalize(normal);\n            normal = normalize(mix(_2306, normalize((_2306 * max(_2276.z, 0.0500000007450580596923828125)) + (_2303 - (_2306 * dot(_2306, _2303)))), vec3(clamp(_2134 * (_2187 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _655 = fa_dither_noise();\n        bool _658;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _658 = _655 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _658 = _655 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_658)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4900 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4908 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4911 = int(_4900);\n    int _4914 = int(_4908);\n    float _4924 = _4908 - float(_4914);\n    int _4979 = (_4911 * 9) + _4914;\n    int _4999 = ((_4911 + 1) * 9) + _4914;\n    return mix(mix(_4975[_4979], _4975[_4979 + 1], _4924), mix(_4975[_4999], _4975[_4999 + 1], _4924), _4900 - float(_4911));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10423 = false;\n    float _10424 = 1.0;\n    float _10425 = 1.0;\n    float _10426 = 1.0;\n    float _10427 = 0.0;\n    float _10428 = 0.0;\n    float _10429 = 0.0;\n    float _10430 = 0.0;\n    float _10432 = 1.0;\n    bool _10433 = false;\n    vec3 _10434 = vec3(0.0);\n    float _10435 = 1.0;\n    float _10436 = 1.0;\n    float _10437 = 1.0;\n    float _10438 = 0.0;\n    float _10439 = 0.0;\n    vec3 _10440 = vec3(1.0, 0.0, 0.0);\n    vec3 _10441 = vec3(0.0, 0.0, 1.0);\n    float _10442 = 1.0;\n    float _10443 = 1.0;\n    bool _10444 = false;\n    float _10445 = 0.0;\n    vec3 _10446 = vec3(1.0, 0.0, 0.0);\n    float _10447 = 0.0;\n    float _10448 = 0.0;\n    vec3 _10449 = vec3(1.0);\n    float _10450 = 0.0;\n    float _5059 = clamp(s.specular, 0.0, 1.0);\n    float _5063 = clamp(s.ior, 1.0, 3.0);\n    bool _5068 = (_5059 != 1.0) || (_5063 != 1.5);\n    bool _5077;\n    if (!_5068)\n    {\n        _5077 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5077 = _5068;\n    }\n    if (_5077)\n    {\n        float _5085 = (_5063 - 1.0) / (_5063 + 1.0);\n        f0 = mix(min(vec3(_5085 * _5085) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5059, s.albedo, vec3(metallic));\n        _10424 = mix(_5059, 1.0, metallic);\n        _10423 = true;\n    }\n    float _5112 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5112 > 0.0)\n    {\n        float _5120 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10427 = _5112;\n        _10428 = _5120;\n        float _5127 = _5120 * _5120;\n        _10429 = _5127;\n        _10430 = _5127 * _5127;\n        float _5139 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10432 = _5139;\n        _10425 = 1.0 - (_5112 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5139, 0.0, 1.0), 5.0))));\n        _10423 = true;\n    }\n    vec3 _5158 = max(s.sheen_color, vec3(0.0));\n    float _5167 = max(_5158.x, max(_5158.y, _5158.z));\n    if (_5167 > 0.0)\n    {\n        float _5175 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10433 = true;\n        _10434 = _5158;\n        _10435 = _5175;\n        _10436 = _5175 * _5175;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5175;\n        float _5192 = fa_sheen_albedo(param, param_1);\n        _10438 = _5192;\n        _10437 = 1.0 - min(_5167 * _5192, 1.0);\n        _10423 = true;\n    }\n    _10426 = _10425 * _10437;\n    float _5211 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5211 != 0.0)\n    {\n        vec3 _5226 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5226;\n        if (dot(_5226, _5226) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5238 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5238.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5238.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5238.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5242 = t;\n        vec3 _5243 = normalize(_5242);\n        t = _5243;\n        vec3 _5268 = normalize((_5243 * cos(s.anisotropy_rotation)) + ((cross(n, _5243) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10440 = _5268;\n        _10441 = cross(n, _5268);\n        float _5278 = roughness * roughness;\n        float _5284 = mix(_5278, 1.0, _5211 * _5211);\n        bool _5286 = _5211 > 0.0;\n        _10442 = _5286 ? _5284 : _5278;\n        _10443 = _5286 ? _5278 : _5284;\n        _10439 = _5211;\n        _10423 = true;\n    }\n    float _5303 = clamp(s.hair, 0.0, 1.0);\n    if (_5303 > 0.0)\n    {\n        vec3 _5318 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5318;\n        if (dot(_5318, _5318) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5329 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5329.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5329.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5329.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5333 = t_1;\n        vec3 _5334 = normalize(_5333);\n        t_1 = _5334;\n        vec3 _5343 = cross(n, _5334) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10446 = normalize((t_1 * s.hair_flow.x) + (_5343 * s.hair_flow.y));\n        }\n        else\n        {\n            _10446 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5343 * sin(s.anisotropy_rotation)));\n        }\n        _10444 = true;\n        _10445 = _5303;\n        _10447 = clamp(s.hair_shift, -1.0, 1.0);\n        _10448 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10449 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10450 = clamp(s.hair_wrap, 0.0, 1.0) * _5303;\n        _10423 = true;\n    }\n    return FaLayers(_10423, _10424, _10425, _10426, _10427, _10428, _10429, _10430, i.world_normal, _10432, _10433, _10434, _10435, _10436, _10437, _10438, _10439, _10440, _10441, _10442, _10443, _10444, _10445, _10446, _10447, _10448, _10449, _10450);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4067 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4067;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4713 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4718 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4713 > 0.0005000000237487256526947021484375)\n    {\n        if (_4718)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4713;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4713;\n        }\n    }\n    bool _4769 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4769)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4800 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4800)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4718 || _4769) || _4800)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4087 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4090 = _4087.x;\n    float _4092 = _4087.z;\n    vec2 e = vec2(_4090, _4092);\n    if (_4087.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4092)) * ((_4090 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4090)) * ((_4092 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8564 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8569 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8574 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8579 = fa_light_texel(param_3);\n    bool _8582 = _8579.z < 0.5;\n    bool _8590;\n    if (!_8582)\n    {\n        _8590 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8590 = _8582;\n    }\n    if (_8590)\n    {\n        return vec3(0.0);\n    }\n    float _8597 = max(_8564.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8600 = _8569.xyz;\n    vec3 _8604 = _8564.xyz;\n    vec3 _8608 = (fa_world_pos - _8604) / vec3(_8597);\n    vec3 _8617 = min(_8608 + vec3(0.5), (_8600 - vec3(0.5)) - _8608);\n    float _8626 = min(_8617.x, min(_8617.y, _8617.z));\n    if (!(_8626 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8641 = _8600 - vec3(1.0);\n    vec3 _8642 = clamp(_8608, vec3(0.0), _8641);\n    vec3 _8650 = min(floor(_8642), max(_8600 - vec3(2.0), vec3(0.0)));\n    vec3 _8654 = _8642 - _8650;\n    vec3 _8665 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8597));\n    int _8670 = int(_8574.y + 0.5);\n    float _8675 = 0.3257350027561187744140625 * n.y;\n    float _8679 = 0.3257350027561187744140625 * n.z;\n    float _8683 = 0.3257350027561187744140625 * n.x;\n    float _8690 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8697 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8706 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8713 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8726 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8733 = 8 + int(_8579.w);\n    float _8760;\n    float _8773;\n    float _8787;\n    for (int k = 0; k < _8733; k++)\n    {\n        float _8746 = float(k & 1);\n        float _8750 = float((k >> 1) & 1);\n        float _8754 = float((k >> 2) & 1);\n        if (_8746 > 0.5)\n        {\n            _8760 = _8654.x;\n        }\n        else\n        {\n            _8760 = 1.0 - _8654.x;\n        }\n        if (_8750 > 0.5)\n        {\n            _8773 = _8654.y;\n        }\n        else\n        {\n            _8773 = 1.0 - _8654.y;\n        }\n        if (_8754 > 0.5)\n        {\n            _8787 = _8654.z;\n        }\n        else\n        {\n            _8787 = 1.0 - _8654.z;\n        }\n        float _8797 = (_8760 * _8773) * _8787;\n        if (!(_8797 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8810 = min(_8650 + vec3(_8746, _8750, _8754), _8641);\n        int _8830 = int(((_8574.x + _8810.x) + (_8569.x * (_8810.y + (_8569.y * _8810.z)))) + 0.5);\n        vec2 _8845 = vec2(float(_8830 % _8670) * 10.0, 1024.0 + (float(_8830 / _8670) * 11.0));\n        vec2 param_4 = _8845 + vec2(9.5, 10.5);\n        vec4 _8853 = fa_gi_fetch(param_4);\n        bool _8856 = _8853.y < 0.5;\n        bool _8865;\n        if (!_8856)\n        {\n            _8865 = _8853.x > _8579.y;\n        }\n        else\n        {\n            _8865 = _8856;\n        }\n        if (_8865)\n        {\n            continue;\n        }\n        vec3 _8877 = _8665 - (_8604 + (_8810 * _8597));\n        float _8880 = length(_8877);\n        vec3 _8886 = _8877 / vec3(max(_8880, 9.9999997473787516355514526367188e-05));\n        float _8896 = max(9.9999997473787516355514526367188e-05, (dot(-_8886, n) + 1.0) * 0.5);\n        float w = _8797 * (_8896 * _8896);\n        vec3 param_5 = _8886;\n        vec2 param_6 = (_8845 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8915 = fa_gi_fetch(param_6);\n        float _8922 = _8880 / max(_8574.z, 9.9999997473787516355514526367188e-05);\n        float _8925 = _8915.x;\n        if (_8922 > _8925)\n        {\n            float _8938 = max(_8915.y - (_8925 * _8925), 0.0);\n            float _8943 = _8922 - _8925;\n            float _8952 = _8938 / max(_8938 + (_8943 * _8943), 9.9999999600419720025001879548654e-13);\n            w *= ((_8952 * _8952) * _8952);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8845 + vec2(0.5, 10.5);\n        vec2 param_8 = _8845 + vec2(1.5, 10.5);\n        vec2 param_9 = _8845 + vec2(2.5, 10.5);\n        vec2 param_10 = _8845 + vec2(3.5, 10.5);\n        vec2 param_11 = _8845 + vec2(4.5, 10.5);\n        vec2 param_12 = _8845 + vec2(5.5, 10.5);\n        vec2 param_13 = _8845 + vec2(6.5, 10.5);\n        vec2 param_14 = _8845 + vec2(7.5, 10.5);\n        vec2 param_15 = _8845 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8675)) + (fa_gi_fetch(param_9).xyz * _8679)) + (fa_gi_fetch(param_10).xyz * _8683)) + (fa_gi_fetch(param_11).xyz * _8690)) + (fa_gi_fetch(param_12).xyz * _8697)) + (fa_gi_fetch(param_13).xyz * _8706)) + (fa_gi_fetch(param_14).xyz * _8713)) + (fa_gi_fetch(param_15).xyz * _8726)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8626 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9076;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9076 = _8579.x;\n    }\n    else\n    {\n        _9076 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8574.w * _9076);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9100 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9105 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9110 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9110) && (k < 8); k++)\n    {\n        int param = _9105 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9100;\n        vec3 _9135 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9140 = param_3 * left;\n        acc += (_9135 * _9140);\n        left -= _9140;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9169 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9169;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9211 = vec4(fa_world_pos, 1.0);\n        vec2 _9230 = vec2(dot(fa_mesh_fs_params[26], _9211), dot(fa_mesh_fs_params[27], _9211)) / vec2(max(dot(fa_mesh_fs_params[28], _9211), 9.9999997473787516355514526367188e-05));\n        float _9239;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9239 = (_9230.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9239 = 0.5 - (_9230.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9230.x * 0.5) + 0.5, _9239) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6874;\n    if (fa_lm.z > 0.5)\n    {\n        _6874 = 0.0;\n    }\n    else\n    {\n        _6874 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6885 = _6874 < 1.0;\n    bool _6891;\n    if (_6885)\n    {\n        int param = li;\n        _6891 = fa_light_baked(param);\n    }\n    else\n    {\n        _6891 = _6885;\n    }\n    return _6891 ? _6874 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _908 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _921 = (c - (ru * hx)) - p;\n        vec3 _927 = ru * (2.0 * hx);\n        float _933 = max(dot(_927, _927), 9.9999999392252902907785028219223e-09);\n        float _937 = dot(_921, _927);\n        float t = clamp((-_937) / _933, 0.0, 1.0);\n        if (_908)\n        {\n            float _952 = dot(r, _927);\n            float _958 = _933 - (_952 * _952);\n            if (abs(_958) > (9.9999997473787516355514526367188e-06 * _933))\n            {\n                t = clamp(((dot(r, _921) * _952) - _937) / _958, 0.0, 1.0);\n            }\n        }\n        return (p + _921) + (_927 * t);\n    }\n    vec3 q = p;\n    float _990 = dot(r, axis);\n    bool _998;\n    if (_908)\n    {\n        _998 = abs(_990) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _998 = _908;\n    }\n    if (_998)\n    {\n        float _1008 = dot(c - p, axis) / _990;\n        if (_1008 > 0.0)\n        {\n            q = p + (r * _1008);\n        }\n    }\n    vec3 _1021 = q - c;\n    vec2 xy = vec2(dot(_1021, ru), dot(_1021, uu));\n    if (shape > 0.5)\n    {\n        float _1036 = length(xy);\n        if (_1036 > hx)\n        {\n            xy *= (hx / _1036);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _675 = abs(d);\n    float _677 = _675.x;\n    float _679 = _675.y;\n    bool _680 = _677 >= _679;\n    bool _688;\n    if (_680)\n    {\n        _688 = _677 >= _675.z;\n    }\n    else\n    {\n        _688 = _680;\n    }\n    int _689;\n    if (_688)\n    {\n        _689 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _703;\n        if (_679 >= _675.z)\n        {\n            _703 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _703 = (d.z > 0.0) ? 4 : 5;\n        }\n        _689 = _703;\n    }\n    return _689;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _828 = dot(d, right);\n    float _832 = dot(d, up);\n    float _843;\n    if (((_828 * _828) + (_832 * _832)) > 1.0000000133514319600180897396058e-10)\n    {\n        _843 = atan(_832, _828) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _843 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_843 - floor(_843)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1074 = fa_light_base(param);\n    bool _1078 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1074;\n    vec4 _1082 = fa_light_texel(param_1);\n    int param_2 = _1074 + 1;\n    vec4 _1087 = fa_light_texel(param_2);\n    float _1090 = _1087.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1102 = _1078 && (_1090 > 2.5);\n    fa_light_is_area = _1102;\n    bool _1104 = _1090 < 0.5;\n    vec3 l;\n    if (_1104)\n    {\n        l = normalize(_1082.xyz);\n        if (_1078)\n        {\n            int param_3 = _1074 + 6;\n            vec4 _1118 = fa_light_texel(param_3);\n            if (_1118.z > 0.5)\n            {\n                int param_4 = _1074 + 4;\n                vec4 _1128 = fa_light_texel(param_4);\n                int param_5 = _1074 + 5;\n                vec4 _1133 = fa_light_texel(param_5);\n                vec2 param_6 = _1118.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1128.xyz) * _1128.w, (-dot(world_pos, _1133.xyz)) * _1133.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1163 = _1082.xyz;\n        vec3 _1165 = _1163 - world_pos;\n        vec3 to_light = _1165;\n        float _1168 = length(_1165);\n        float reach = _1168;\n        bool front = true;\n        if (_1102)\n        {\n            int param_8 = _1074 + 7;\n            reach = max(_1168 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1074 + 4;\n            vec4 _1192 = fa_light_texel(param_9);\n            int param_10 = _1074 + 5;\n            vec4 _1197 = fa_light_texel(param_10);\n            int param_11 = _1074 + 6;\n            vec4 _1202 = fa_light_texel(param_11);\n            float _1203 = _1202.w;\n            int param_12 = _1074 + 2;\n            vec3 _1210 = normalize(fa_light_texel(param_12).xyz);\n            bool _1212 = _1203 > 1.5;\n            bool _1220;\n            if (!_1212)\n            {\n                _1220 = dot(_1210, to_light) < 0.0;\n            }\n            else\n            {\n                _1220 = _1212;\n            }\n            front = _1220;\n            vec3 r = vec3(0.0);\n            vec3 _1229 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1233 = dot(n, n) > 0.5;\n            bool _1241;\n            if (_1233)\n            {\n                _1241 = dot(_1229, _1229) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1241 = _1233;\n            }\n            if (_1241)\n            {\n                r = reflect(-normalize(_1229), normalize(n));\n            }\n            vec3 param_13 = _1163;\n            vec3 param_14 = _1210;\n            vec3 param_15 = _1192.xyz;\n            vec3 param_16 = _1197.xyz;\n            float param_17 = _1192.w;\n            float param_18 = _1197.w;\n            float param_19 = _1203;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1277 = length(to_light);\n        dist = _1277;\n        l = to_light / vec3(max(_1277, 9.9999997473787516355514526367188e-05));\n        float _1291 = reach / max(_1082.w, 0.001000000047497451305389404296875);\n        float _1297 = clamp(1.0 - (_1291 * _1291), 0.0, 1.0);\n        float _1299;\n        if (front)\n        {\n            _1299 = _1297 * _1297;\n        }\n        else\n        {\n            _1299 = 0.0;\n        }\n        atten = _1299;\n        bool _1310 = _1090 < 2.5;\n        if ((_1090 > 1.5) && _1310)\n        {\n            int param_22 = _1074 + 2;\n            vec4 _1318 = fa_light_texel(param_22);\n            float _1328 = _1318.w;\n            int param_23 = _1074 + 3;\n            vec4 _1333 = fa_light_texel(param_23);\n            float _1334 = _1333.x;\n            float cos_inner = _1334;\n            if (_1334 > 1.5)\n            {\n                cos_inner = mix(_1328, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1328, cos_inner, dot(-l, normalize(_1318.xyz)));\n        }\n        if (_1078 && (_1090 < 1.5))\n        {\n            int param_24 = _1074 + 6;\n            vec4 _1358 = fa_light_texel(param_24);\n            if (_1358.z > 0.5)\n            {\n                vec3 _1366 = -to_light;\n                int param_25 = _1074 + 4;\n                int param_26 = _1074 + 5;\n                vec3 _1380 = fa_light_texel(param_25).xyz;\n                vec3 _1384 = fa_light_texel(param_26).xyz;\n                vec3 _1393 = vec3(dot(_1366, _1380), dot(_1366, _1384), dot(_1366, cross(_1380, _1384)));\n                vec3 param_27 = _1393;\n                int _1397 = fa_cube_face(param_27);\n                int param_28 = _1397;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1424 = vec2(dot(_1393, cross(param_29, param_30)), dot(_1393, param_30)) / vec2(max(dot(_1393, param_29), 9.9999997473787516355514526367188e-05));\n                int _1428 = _1397 / 3;\n                vec2 param_31 = _1358.xy + (vec2(float(_1397 - (_1428 * 3)), float(_1428)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1424.x), 0.5 - (0.5 * _1424.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1074 + 7;\n            vec4 _1458 = fa_light_texel(param_33);\n            if (_1458.z > 0.5)\n            {\n                int param_34 = _1074 + 2;\n                int param_35 = _1074 + 4;\n                int param_36 = _1074 + 5;\n                vec2 param_37 = _1458.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1078 && _1310)\n            {\n                int param_42 = _1074 + 6;\n                vec4 _1505 = fa_light_texel(param_42);\n                int param_43 = _1074 + 7;\n                vec4 _1510 = fa_light_texel(param_43);\n                bool _1513 = _1505.z > 0.5;\n                bool _1520;\n                if (!_1513)\n                {\n                    _1520 = _1510.z > 0.5;\n                }\n                else\n                {\n                    _1520 = _1513;\n                }\n                if (_1520)\n                {\n                    int param_44 = _1074 + 2;\n                    vec4 _1527 = fa_light_texel(param_44);\n                    vec3 _1531 = normalize(_1527.xyz);\n                    int param_45 = _1074 + 4;\n                    vec4 _1536 = fa_light_texel(param_45);\n                    int param_46 = _1074 + 5;\n                    vec4 _1541 = fa_light_texel(param_46);\n                    if (_1513)\n                    {\n                        vec3 _1549 = -to_light;\n                        float _1556 = _1527.w;\n                        float _1572 = 0.5 / max(dot(_1549, _1531) * (sqrt(max(1.0 - (_1556 * _1556), 0.0)) / max(_1556, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1505.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1549, _1536.xyz) * _1572), 0.5 - (dot(_1549, _1541.xyz) * _1572));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1510.z > 0.5)\n                    {\n                        vec2 param_49 = _1510.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1531;\n                        vec3 param_52 = _1536.xyz;\n                        vec3 param_53 = _1541.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10411 = _1087.xyz * atten;\n    if (_1078)\n    {\n        _10411 *= fa_light_tint;\n    }\n    int _1641;\n    if (_1104)\n    {\n        _1641 = 0;\n    }\n    else\n    {\n        _1641 = ((_1090 > 1.5) && (_1090 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10411, atten, 1.0, dist, _1641);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2367;\n    if (i == 0)\n    {\n        _2367 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2383;\n        if (i == 1)\n        {\n            _2383 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2391;\n            if (i == 2)\n            {\n                _2391 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2391 = fa_shadows[24].w;\n            }\n            _2383 = _2391;\n        }\n        _2367 = _2383;\n    }\n    return _2367;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2424 = fa_shadow_depth(param, param_1);\n    float _2428;\n    if (conv.x < 0.5)\n    {\n        _2428 = _2424;\n    }\n    else\n    {\n        _2428 = (conv.y * conv.z) / (conv.z - (_2424 * (conv.z - conv.y)));\n    }\n    return _2428;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2474 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2480 = vec2(cos(_2474), sin(_2474));\n    vec2 dir = _2480;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2489;\n        if (k < 0.0)\n        {\n            _2489 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2489 = k;\n        }\n        float _2508 = clamp((_2489 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2527 = sqrt((float(i) + 0.5) * 0.0625) * _2508;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2527));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2541 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2541 < (zr - (_2527 * plane)))\n            {\n                sum += _2541;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2569 = sum / cnt;\n        float _2579;\n        if (k < 0.0)\n        {\n            _2579 = (-k) / max(_2569, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2579 = k;\n        }\n        radius = clamp(((max(zr - _2569, 0.0) * unit) * _2579) / texel_m, 1.5, 16.0);\n        dir = _2480;\n    }\n    float lit = 0.0;\n    int _2605 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2605; i_1++)\n    {\n        float _2624 = sqrt((float(i_1) + 0.5) / float(_2605)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2624));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2624 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2605);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2670 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2675 = clamp(dot(n, l), 0.0, 1.0);\n    float _2681 = sqrt(1.0 - (_2675 * _2675));\n    float _2689 = min(_2681 / max(_2675, 0.20000000298023223876953125), 4.0);\n    float _2694;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2694 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2694 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2719 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2694 * _2681)), 1.0);\n    float _2726 = _2719.x;\n    bool _2729 = _2726 < fa_shadows[ci * 1 + 16].x;\n    bool _2738;\n    if (!_2729)\n    {\n        _2738 = _2726 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2738 = _2729;\n    }\n    bool _2747;\n    if (!_2738)\n    {\n        _2747 = _2719.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2747 = _2738;\n    }\n    bool _2756;\n    if (!_2747)\n    {\n        _2756 = _2719.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2756 = _2747;\n    }\n    bool _2763;\n    if (!_2756)\n    {\n        _2763 = _2719.z > 1.0;\n    }\n    else\n    {\n        _2763 = _2756;\n    }\n    if (_2763)\n    {\n        return -1.0;\n    }\n    float _2771;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2771 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2771 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2719.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2719.z - ((_2771 * (1.0 + (0.5 * _2689))) / _2670);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2670;\n    float param_5 = _2670 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2689, 3.0)) * 0.5) / _2670;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3149 = int(fa_shadows[25].x + 0.5);\n    if (_3149 < 1)\n    {\n        return 1.0;\n    }\n    float _3164 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3149 - 1;\n    if (_3164 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3176 = _3149 > 1;\n    bool _3183;\n    if (_3176)\n    {\n        _3183 = _3164 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3183 = _3176;\n    }\n    if (_3183)\n    {\n        ci = 1;\n    }\n    bool _3187 = _3149 > 2;\n    bool _3194;\n    if (_3187)\n    {\n        _3194 = _3164 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3194 = _3187;\n    }\n    if (_3194)\n    {\n        ci = 2;\n    }\n    bool _3198 = _3149 > 3;\n    bool _3205;\n    if (_3198)\n    {\n        _3205 = _3164 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3205 = _3198;\n    }\n    if (_3205)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3216 = min(_3149, 4);\n    float _3257;\n    for (int c = ci; c < _3216; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3236 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3236;\n            break;\n        }\n        if (_3236 < 0.0)\n        {\n            continue;\n        }\n        s = _3236;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3257 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3257 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3276 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3257, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3164 - (fa_shadow_split_at(param_7) - _3276)) / _3276, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3308;\n        if ((ci + 1) < _3149)\n        {\n            _3308 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3308 = 1.0;\n        }\n        s = mix(s, _3308, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3416 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3422;\n    if (_3416)\n    {\n        _3422 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3422 = _3416;\n    }\n    if (_3422)\n    {\n        float _3436 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3444 = vec4(fa_world_pos, 1.0);\n        float _3450 = dot(fa_mesh_fs_params[28], _3444);\n        if (_3450 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3469 = vec2(dot(fa_mesh_fs_params[26], _3444), dot(fa_mesh_fs_params[27], _3444)) / vec2(_3450);\n            float _3474 = (_3469.x * 0.5) + 0.5;\n            float _3478;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3478 = (_3469.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3478 = 0.5 - (_3469.y * 0.5);\n            }\n            bool _3494 = _3474 >= 0.0;\n            bool _3500;\n            if (_3494)\n            {\n                _3500 = _3474 < 1.0;\n            }\n            else\n            {\n                _3500 = _3494;\n            }\n            bool _3506;\n            if (_3500)\n            {\n                _3506 = _3478 >= 0.0;\n            }\n            else\n            {\n                _3506 = _3500;\n            }\n            bool _3512;\n            if (_3506)\n            {\n                _3512 = _3478 < 1.0;\n            }\n            else\n            {\n                _3512 = _3506;\n            }\n            if (_3512)\n            {\n                vec4 _3537 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3474, _3478) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3540 = _3537.w > 0.5;\n                bool _3556;\n                if (_3540)\n                {\n                    _3556 = abs(_3436 - _3537.x) <= (((0.00200000009499490261077880859375 * _3436) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3556 = _3540;\n                }\n                if (_3556)\n                {\n                    rt_hit = true;\n                    rt_vis = _3537.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3563 = !rt_hit;\n    bool _3570;\n    if (!_3563)\n    {\n        _3570 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3570 = _3563;\n    }\n    if (_3570)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3586;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3586 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3586 = rt_vis;\n        }\n        return _3586;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3609 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3612 = _3609.w > 0.5;\n    bool _3622;\n    if (_3612)\n    {\n        _3622 = abs(d - _3609.x) <= tol;\n    }\n    else\n    {\n        _3622 = _3612;\n    }\n    if (_3622)\n    {\n        best = min(best, mod(floor(_3609.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2829 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2836;\n    if (!_2829)\n    {\n        _2836 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2836 = _2829;\n    }\n    if (_2836)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2849 = fa_light_texel(param);\n    float _2850 = _2849.x;\n    if (_2850 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2859 = int(_2850 + 0.5);\n    int param_1 = _2859;\n    vec4 _2863 = fa_light_texel(param_1);\n    int param_2 = _2859 + 1;\n    vec4 _2868 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2871 = _2863.y;\n    if (_2871 > 0.0)\n    {\n        float _2888 = 1.0 - smoothstep(0.75 * _2871, _2871, length(world - fa_shadows[27].xyz));\n        fade = _2888;\n        if (_2888 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2863.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2912 = (_2859 + 2) + (face * 6);\n    int param_4 = _2912;\n    int param_5 = _2912 + 1;\n    int param_6 = _2912 + 3;\n    vec4 _2926 = fa_light_texel(param_6);\n    int param_7 = _2912 + 4;\n    vec4 _2931 = fa_light_texel(param_7);\n    int param_8 = _2912 + 5;\n    vec4 _2936 = fa_light_texel(param_8);\n    float _2948 = _2936.x * max(dot(_2926, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2953 = clamp(dot(n, l), 0.0, 1.0);\n    float _2976 = clamp(dot(n, _2926.xyz), -1.0, 1.0);\n    float _2995 = min(sqrt(1.0 - (_2976 * _2976)) / max(abs(dot(n, world - lpos)) / max(dot(_2926, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2998 = _2868.y;\n    float _3000;\n    if (_2998 > 0.0)\n    {\n        _3000 = _2998;\n    }\n    else\n    {\n        _3000 = 1.5 * _2948;\n    }\n    vec4 _3020 = vec4(world + (n * (_3000 * sqrt(1.0 - (_2953 * _2953)))), 1.0);\n    float _3024 = dot(_2926, _3020);\n    float _3027 = _2936.y;\n    if (_3024 < _3027)\n    {\n        return 1.0;\n    }\n    vec2 _3042 = vec2(dot(fa_light_texel(param_4), _3020), dot(fa_light_texel(param_5), _3020)) / vec2(_3024);\n    float _3044 = _3042.x;\n    bool _3047 = _3044 < _2931.x;\n    bool _3056;\n    if (!_3047)\n    {\n        _3056 = _3044 > _2931.z;\n    }\n    else\n    {\n        _3056 = _3047;\n    }\n    bool _3065;\n    if (!_3056)\n    {\n        _3065 = _3042.y < _2931.y;\n    }\n    else\n    {\n        _3065 = _3056;\n    }\n    bool _3074;\n    if (!_3065)\n    {\n        _3074 = _3042.y > _2931.w;\n    }\n    else\n    {\n        _3074 = _3065;\n    }\n    if (_3074)\n    {\n        return 1.0;\n    }\n    float _3080 = _2868.x;\n    float _3082;\n    if (_3080 > 0.0)\n    {\n        _3082 = _3080;\n    }\n    else\n    {\n        _3082 = 1.5 * _2948;\n    }\n    vec2 param_9 = _3042;\n    vec4 param_10 = _2931;\n    float param_11 = _3024 - (_3082 * (1.0 + (0.5 * _2995)));\n    float param_12 = _2948;\n    float param_13 = 1.0;\n    float param_14 = _2936.z * 0.25;\n    float param_15 = (_2948 * min(_2995, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3027, _2936.z);\n    int param_17 = int(_2863.z + 0.5);\n    float param_18 = _2863.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3642 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3648;\n    if (_3642)\n    {\n        _3648 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3648 = _3642;\n    }\n    bool _3654;\n    if (_3648)\n    {\n        _3654 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3654 = _3648;\n    }\n    if (_3654)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3666 = fa_light_texel(param);\n        float _3667 = _3666.z;\n        if (_3667 > 0.5)\n        {\n            traced = true;\n            float _3680 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3686 = ((0.00200000009499490261077880859375 * _3680) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3692 = vec4(world, 1.0);\n            float _3697 = dot(fa_mesh_fs_params[28], _3692);\n            if (_3697 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3714 = vec2(dot(fa_mesh_fs_params[26], _3692), dot(fa_mesh_fs_params[27], _3692)) / vec2(_3697);\n                float _3719 = (_3714.x * 0.5) + 0.5;\n                float _3723;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3723 = (_3714.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3723 = 0.5 - (_3714.y * 0.5);\n                }\n                bool _3739 = _3719 >= 0.0;\n                bool _3745;\n                if (_3739)\n                {\n                    _3745 = _3719 < 1.0;\n                }\n                else\n                {\n                    _3745 = _3739;\n                }\n                bool _3751;\n                if (_3745)\n                {\n                    _3751 = _3723 >= 0.0;\n                }\n                else\n                {\n                    _3751 = _3745;\n                }\n                bool _3757;\n                if (_3751)\n                {\n                    _3757 = _3723 < 1.0;\n                }\n                else\n                {\n                    _3757 = _3751;\n                }\n                if (_3757)\n                {\n                    ivec2 _3764 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3775 = clamp(ivec2(vec2(_3719, _3723) * fa_mesh_fs_params[24].zw), ivec2(0), _3764 - ivec2(1));\n                    float _3779;\n                    if (_3667 < 1.5)\n                    {\n                        _3779 = 1.0;\n                    }\n                    else\n                    {\n                        _3779 = (_3667 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3794 = texelFetch(fa_screen_tex_fa_shadow_smp, _3775, 0);\n                    bool _3797 = _3794.w > 0.5;\n                    bool _3807;\n                    if (_3797)\n                    {\n                        _3807 = abs(_3680 - _3794.x) <= _3686;\n                    }\n                    else\n                    {\n                        _3807 = _3797;\n                    }\n                    if (_3807)\n                    {\n                        best = mod(floor(_3794.z / _3779), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3775 + ivec2(-1);\n                        ivec2 param_2 = _3764;\n                        float param_3 = _3680;\n                        float param_4 = _3686;\n                        float param_5 = _3779;\n                        float param_6 = best;\n                        float _3833 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3833;\n                        ivec2 param_7 = _3775 + ivec2(0, -1);\n                        ivec2 param_8 = _3764;\n                        float param_9 = _3680;\n                        float param_10 = _3686;\n                        float param_11 = _3779;\n                        float param_12 = _3833;\n                        float _3848 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3848;\n                        ivec2 param_13 = _3775 + ivec2(1, -1);\n                        ivec2 param_14 = _3764;\n                        float param_15 = _3680;\n                        float param_16 = _3686;\n                        float param_17 = _3779;\n                        float param_18 = _3848;\n                        float _3863 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3863;\n                        ivec2 param_19 = _3775 + ivec2(-1, 0);\n                        ivec2 param_20 = _3764;\n                        float param_21 = _3680;\n                        float param_22 = _3686;\n                        float param_23 = _3779;\n                        float param_24 = _3863;\n                        float _3878 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3878;\n                        ivec2 param_25 = _3775 + ivec2(1, 0);\n                        ivec2 param_26 = _3764;\n                        float param_27 = _3680;\n                        float param_28 = _3686;\n                        float param_29 = _3779;\n                        float param_30 = _3878;\n                        float _3893 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3893;\n                        ivec2 param_31 = _3775 + ivec2(-1, 1);\n                        ivec2 param_32 = _3764;\n                        float param_33 = _3680;\n                        float param_34 = _3686;\n                        float param_35 = _3779;\n                        float param_36 = _3893;\n                        float _3908 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3908;\n                        ivec2 param_37 = _3775 + ivec2(0, 1);\n                        ivec2 param_38 = _3764;\n                        float param_39 = _3680;\n                        float param_40 = _3686;\n                        float param_41 = _3779;\n                        float param_42 = _3908;\n                        float _3923 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3923;\n                        ivec2 param_43 = _3775 + ivec2(1);\n                        ivec2 param_44 = _3764;\n                        float param_45 = _3680;\n                        float param_46 = _3686;\n                        float param_47 = _3779;\n                        float param_48 = _3923;\n                        float _3938 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3938;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3941 = !traced;\n    bool _3948;\n    if (!_3941)\n    {\n        _3948 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3948 = _3941;\n    }\n    if (_3948)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6088 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6095;\n    if (!_6088)\n    {\n        _6095 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6095 = _6088;\n    }\n    if (_6095)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6108 = fa_light_texel(param);\n    float _6109 = _6108.y;\n    float len = _6109;\n    if (_6109 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6121 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6130 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6121);\n    if (_6130 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6136 = len;\n    float _6139 = min(_6136, 0.89999997615814208984375 * dist);\n    len = _6139;\n    float _6144 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6121);\n    float _6149 = _6144 + (0.5 * _6139);\n    vec3 _6155 = world + (gn * _6144);\n    float _6157 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6218;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6172 = (float(k) + _6157) * 0.083333335816860198974609375;\n        vec3 _6180 = _6155 + (l * (_6172 * len));\n        vec4 _6186 = vec4(_6180, 1.0);\n        float _6191 = dot(fa_mesh_fs_params[28], _6186);\n        if (_6191 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6209 = vec2(dot(fa_mesh_fs_params[26], _6186), dot(fa_mesh_fs_params[27], _6186)) / vec2(_6191);\n        float _6213 = _6209.x * 0.5;\n        float _6214 = _6213 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6218 = (_6209.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6218 = 0.5 - (_6209.y * 0.5);\n        }\n        bool _6234 = _6214 < 0.0;\n        bool _6241;\n        if (!_6234)\n        {\n            _6241 = _6214 >= 1.0;\n        }\n        else\n        {\n            _6241 = _6234;\n        }\n        bool _6248;\n        if (!_6241)\n        {\n            _6248 = _6218 < 0.0;\n        }\n        else\n        {\n            _6248 = _6241;\n        }\n        bool _6255;\n        if (!_6248)\n        {\n            _6255 = _6218 >= 1.0;\n        }\n        else\n        {\n            _6255 = _6248;\n        }\n        if (_6255)\n        {\n            break;\n        }\n        vec4 _6279 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6214, _6218) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6279.w < 0.5)\n        {\n            continue;\n        }\n        float _6297 = (dot(fa_mesh_fs_params[29].xyz, _6180) + fa_mesh_fs_params[29].w) - _6279.x;\n        if ((_6297 > _6144) && (_6297 < _6149))\n        {\n            occ = max(occ, (1.0 - (_6172 * _6172)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6214, 0.5 - _6213), min(_6218, 1.0 - _6218))));\n        }\n    }\n    return 1.0 - (occ * _6130);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6959 = fa_baked_keep(param);\n    if (_6959 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6985 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10494 = _6985.color;\n    float _10495 = _6985.attenuation;\n    float _10496 = _6985.shadow;\n    bool _6988 = _6985.type == 0;\n    if (_6988 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6985.direction;\n        float _6999 = fa_shadow_factor(param_5, param_6);\n        _10496 = _6999;\n        _10494 *= _6999;\n    }\n    else\n    {\n        bool _7010 = _6985.type != 0;\n        bool _7016;\n        if (_7010)\n        {\n            _7016 = _10495 > 0.0;\n        }\n        else\n        {\n            _7016 = _7010;\n        }\n        if (_7016)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6985.direction;\n            float _7035 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10496 = _7035;\n            _10494 *= _7035;\n        }\n    }\n    bool _7045 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7051;\n    if (_7045)\n    {\n        _7051 = _10495 > 0.0;\n    }\n    else\n    {\n        _7051 = _7045;\n    }\n    if (_7051)\n    {\n        float _7058;\n        if (_6988)\n        {\n            _7058 = 1000000000.0;\n        }\n        else\n        {\n            _7058 = _6985._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6985.direction;\n        float param_18 = _7058;\n        float _7076 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10496 *= _7076;\n        _10494 *= _7076;\n    }\n    float _7089 = _10495;\n    float _7090 = _7089 * _6959;\n    _10495 = _7090;\n    vec3 _7094 = _10494;\n    vec3 _7095 = _7094 * _6959;\n    _10494 = _7095;\n    return LightSample(_6985.direction, _7095, _7090, _10496, _6985._distance, _6985.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7129 = v - (n * dot(v, n));\n    vec3 t = _7129;\n    float _7133 = dot(_7129, _7129);\n    float l2 = _7133;\n    if (_7133 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7143;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7143 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7143 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7143;\n        l2 = dot(_7143, _7143);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7530;\n    if ((j == 0) || (j == 7))\n    {\n        _7530 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7540;\n        if ((j == 3) || (j == 4))\n        {\n            _7540 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7540 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7530 = _7540;\n    }\n    float _7561;\n    if ((j == 1) || (j == 2))\n    {\n        _7561 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7570;\n        if ((j == 5) || (j == 6))\n        {\n            _7570 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7570 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7561 = _7570;\n    }\n    return (pc + (ex * _7530)) + (ey * _7561);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7178 = dot(a, a);\n    float _7182 = dot(b, b);\n    if ((_7178 < 1.0000000195414813782625560981111e-24) || (_7182 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7196 = a * inversesqrt(_7178);\n    vec3 _7201 = b * inversesqrt(_7182);\n    float _7205 = dot(_7196, _7201);\n    float _7208 = abs(_7205);\n    float g = (((((((((((0.0416471660137176513671875 * _7208) - 0.1924748718738555908203125) * _7208) + 0.4179156124591827392578125) * _7208) - 0.616057217121124267578125) * _7208) + 0.777722418308258056640625) * _7208) - 0.999542415142059326171875) * _7208) + 1.570791721343994140625;\n    if (_7205 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7205 * _7205), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7196, _7201) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7265 = a.z > 0.0;\n    bool _7269 = b.z > 0.0;\n    if (_7265 && _7269)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7265 != _7269)\n        {\n            vec3 _7304 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7304.z = 0.0;\n            if (_7265)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7304;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7304;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7304;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7304;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7353 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7379 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7405 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7431 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7353;\n    vec3 param_1 = _7379;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7379;\n    vec3 param_7 = _7405;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7405;\n    vec3 param_13 = _7431;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7431;\n    vec3 param_19 = _7353;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7599 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7617;\n    for (int k = 0; k < (2 * _7599); k++)\n    {\n        bool _7614 = k >= _7599;\n        if (_7614)\n        {\n            _7617 = k - _7599;\n        }\n        else\n        {\n            _7617 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7599 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7663 = 2 * _7617;\n            int param_4 = _7663 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7663 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7663 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7700 = bvec4(_7614);\n        vec4 param_16 = vec4(_7700.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7700.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7700.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7700.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7711 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7614)\n        {\n            vec2 _10764 = sum;\n            _10764.y = _10764.y + _7711;\n            sum = _10764;\n        }\n        else\n        {\n            vec2 _10767 = sum;\n            _10767.x = _10767.x + _7711;\n            sum = _10767;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7735 = fa_light_base(param);\n    int param_1 = _7735;\n    int param_2 = _7735 + 1;\n    int param_3 = _7735 + 2;\n    int param_4 = _7735 + 4;\n    vec4 _7757 = fa_light_texel(param_4);\n    int param_5 = _7735 + 5;\n    vec4 _7762 = fa_light_texel(param_5);\n    int param_6 = _7735 + 6;\n    vec4 _7767 = fa_light_texel(param_6);\n    float _7768 = _7767.w;\n    vec3 _7773 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7775 = _7768 < 1.5;\n    bool _7782;\n    if (_7775)\n    {\n        _7782 = dot(normalize(fa_light_texel(param_3).xyz), _7773) >= 0.0;\n    }\n    else\n    {\n        _7782 = _7775;\n    }\n    if (_7782)\n    {\n        return vec3(0.0);\n    }\n    bool _7791 = (_7768 > 0.5) && _7775;\n    float _7795 = _7791 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7798 = _7757.xyz;\n    float _7800 = _7757.w;\n    vec3 _7806 = _7762.xyz;\n    float _7808 = _7762.w;\n    vec3 up = _7806 * (_7808 * _7795);\n    float _7814;\n    if (_7791)\n    {\n        _7814 = (3.1415927410125732421875 * _7800) * _7800;\n    }\n    else\n    {\n        _7814 = (4.0 * _7800) * _7808;\n    }\n    if (_7768 > 1.5)\n    {\n        vec3 _7840 = cross(_7798, -_7773);\n        vec3 perp = _7840;\n        float _7844 = dot(_7840, _7840);\n        vec3 _7847;\n        if (_7844 > 1.0000000133514319600180897396058e-10)\n        {\n            _7847 = perp * inversesqrt(_7844);\n        }\n        else\n        {\n            _7847 = _7806;\n        }\n        perp = _7847;\n        up = _7847 * _7808;\n    }\n    float _7868 = max(_7814, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7878 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7878;\n    vec3 param_10 = n;\n    vec3 param_11 = _7773;\n    vec3 param_12 = _7878;\n    vec3 param_13 = n;\n    vec3 param_14 = _7798 * (_7800 * _7795);\n    vec3 param_15 = _7878;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7909 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7909;\n    vec2 param_21 = _7909 + vec2(64.0, 0.0);\n    vec4 _7919 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7768;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7931 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7931.x) + (((f0 * _7919.x) + ((vec3(f90) - f0) * _7919.y)) * _7931.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7773, _7773)) + _7868) / _7868) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5699 = 1.0 / alpha;\n    return ((2.0 + _5699) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5699)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5734 = max(dot(L.nc, l), 0.0);\n    float _5740 = max(dot(L.nc, h), 0.0);\n    float _5749 = ((_5740 * _5740) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5749) * _5749)) * (0.5 / max(mix((2.0 * _5734) * L.coat_ndv, _5734 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5734)) * _5734;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7968;\n    if (L.sheen_on)\n    {\n        _7968 = L.sheen_scale;\n    }\n    else\n    {\n        _7968 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7968);\n    vec3 _7981 = normalize(l + v);\n    int param = li;\n    vec3 _7992 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8001 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7981), 0.0);\n        float param_3 = _8001;\n        float param_4 = ndv;\n        result += ((L.sheen * _7992) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8001)) * _8001) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7981;\n        float param_8 = max(dot(v, _7981), 0.0);\n        result += (_7992 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5602 = tdh / at;\n    float _5606 = bdh / ab;\n    float _5618 = ((_5602 * _5602) + (_5606 * _5606)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5618) * _5618);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5802 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5806 = max(_5802 * 0.25, 1.0);\n    float _5828 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5832 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5828) * pow(sqrt(max(1.0 - (_5828 * _5828), 0.0)), _5802)) * (_5802 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5832) * pow(sqrt(max(1.0 - (_5832 * _5832), 0.0)), _5806)) * (_5806 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5879 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5892 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5958 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5958) * _5958);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5892 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5879);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5892;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5892 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5879, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5879));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4864 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4867 = _4864.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4867 * _4867, exp2((-9.27999973297119140625) * ndv)) * _4867) + _4864.y)) + _4864.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4307 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4314 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4321 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4327 = dot(bx.xyz, d);\n    float _4331 = dot(by.xyz, d);\n    float _4335 = dot(bz.xyz, d);\n    float _4341;\n    if (_4327 > 9.9999999747524270787835121154785e-07)\n    {\n        _4341 = (1.0 - _4307) / _4327;\n    }\n    else\n    {\n        float _4355;\n        if (_4327 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4355 = ((-1.0) - _4307) / _4327;\n        }\n        else\n        {\n            _4355 = 1000000015047466219876688855040.0;\n        }\n        _4341 = _4355;\n    }\n    float tx = _4341;\n    float _4372;\n    if (_4331 > 9.9999999747524270787835121154785e-07)\n    {\n        _4372 = (1.0 - _4314) / _4331;\n    }\n    else\n    {\n        float _4385;\n        if (_4331 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4385 = ((-1.0) - _4314) / _4331;\n        }\n        else\n        {\n            _4385 = 1000000015047466219876688855040.0;\n        }\n        _4372 = _4385;\n    }\n    float ty = _4372;\n    float _4401;\n    if (_4335 > 9.9999999747524270787835121154785e-07)\n    {\n        _4401 = (1.0 - _4321) / _4335;\n    }\n    else\n    {\n        float _4414;\n        if (_4335 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4414 = ((-1.0) - _4321) / _4335;\n        }\n        else\n        {\n            _4414 = 1000000015047466219876688855040.0;\n        }\n        _4401 = _4414;\n    }\n    float _4426 = tx;\n    float _4429 = (_4426 > 0.0) ? _4426 : 1000000015047466219876688855040.0;\n    tx = _4429;\n    float _4430 = ty;\n    float _4433 = (_4430 > 0.0) ? _4430 : 1000000015047466219876688855040.0;\n    ty = _4433;\n    float _4443 = min(_4429, min(_4433, (_4401 > 0.0) ? _4401 : 1000000015047466219876688855040.0));\n    if (_4443 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4459 = (fa_world_pos + (d * _4443)) - posw.xyz;\n    vec3 _4464;\n    if (dot(_4459, _4459) > 1.0000000133514319600180897396058e-10)\n    {\n        _4464 = normalize(_4459);\n    }\n    else\n    {\n        _4464 = d;\n    }\n    return _4464;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4139;\n    if (lv == 0)\n    {\n        _4139 = 0.0;\n    }\n    else\n    {\n        _4139 = res + 2.0;\n    }\n    float _4149;\n    if (lv == 0)\n    {\n        _4149 = 0.0;\n    }\n    else\n    {\n        _4149 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4139, _4149)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4195;\n    if (res > 64.5)\n    {\n        _4195 = 5.0;\n    }\n    else\n    {\n        _4195 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4210 = clamp(rough, 0.0, 1.0) * (_4195 - 1.0);\n    int _4217 = int(min(floor(_4210), _4195 - 2.0));\n    float _4222 = _4210 - float(_4217);\n    vec3 param = d;\n    vec2 _4226 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4217;\n    vec2 param_4 = _4226;\n    vec3 _4236 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4222 < 0.00200000009499490261077880859375)\n    {\n        return _4236;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4217 + 1;\n    vec2 param_8 = _4226;\n    return mix(_4236, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4222));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4482 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4486 = _4482 > 0.0005000000237487256526947021484375;\n    bool _4493;\n    if (_4486)\n    {\n        _4493 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4493 = _4486;\n    }\n    if (_4493)\n    {\n        float _4499 = rough * rough;\n        float _4530 = 0.60000002384185791015625 * _4499;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4499)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4530, 0.0500000007450580596923828125 + _4530, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4499 * 0.60000002384185791015625)) * _4482;\n    }\n    vec4 _4594;\n    vec4 _4615;\n    vec4 _4629;\n    vec4 _4643;\n    vec4 _4657;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4482;\n        bool _4584;\n        if (_4486)\n        {\n            _4584 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4584 = _4486;\n        }\n        bool run = _4584;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4594 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4594 = fa_mesh_fs_params[47];\n            }\n            origin = _4594.xy;\n            res = _4594.z;\n            wgt = _4594.w;\n            run = _4594.w > 0.0;\n            if (t == 1)\n            {\n                _4615 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4615 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4629 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4629 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4643 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4643 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4657 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4657 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4615;\n                vec4 param_2 = _4629;\n                vec4 param_3 = _4643;\n                vec4 param_4 = _4657;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5422 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5422, _5422) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5422), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5450;\n            if (L.aniso >= 0.0)\n            {\n                _5450 = L.b;\n            }\n            else\n            {\n                _5450 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5450, v), _5450), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5481 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5481.x) + (vec3(L.f90) * _5481.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5551 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5551.x) + _5551.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6401 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6405 = fa_xm_origin(param_1);\n    vec2 _6411 = (uv * _6401) - vec2(0.5);\n    vec2 _6414 = fract(_6411);\n    vec2 _6417 = floor(_6411);\n    vec2 param_2 = _6401;\n    vec2 param_3 = _6405;\n    vec2 param_4 = _6417;\n    vec2 param_5 = _6401;\n    vec2 param_6 = _6405;\n    vec2 param_7 = _6417 + vec2(1.0, 0.0);\n    vec2 param_8 = _6401;\n    vec2 param_9 = _6405;\n    vec2 param_10 = _6417 + vec2(0.0, 1.0);\n    vec2 param_11 = _6401;\n    vec2 param_12 = _6405;\n    vec2 param_13 = _6417 + vec2(1.0);\n    vec3 _6459 = vec3(_6414.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6459), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6459), vec3(_6414.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6478 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6482 = clamp(lod, 0.0, _6478);\n    int _6486 = int(floor(_6482));\n    int param = _6486;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6496 = float(_6486);\n    float _6497 = _6482 - _6496;\n    bool _6499 = _6497 > 0.001000000047497451305389404296875;\n    bool _6506;\n    if (_6499)\n    {\n        _6506 = _6496 < _6478;\n    }\n    else\n    {\n        _6506 = _6499;\n    }\n    if (_6506)\n    {\n        int param_2 = _6486 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6497));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6532 = fa_env_brdf(param, param_1);\n    vec3 _6556 = ((vec3(1.0) - clamp((f0 * _6532.x) + (vec3(f90) * _6532.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6556;\n    float _6562 = max(s.thickness, 0.0);\n    bool _6567 = _6562 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6567)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6562);\n    }\n    bool _6592 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6598;\n    if (_6592)\n    {\n        _6598 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6598 = _6592;\n    }\n    bool _6605;\n    if (!_6598)\n    {\n        _6605 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6605 = _6598;\n    }\n    if (_6605)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6620 = vec4(fa_world_pos, 1.0);\n    float _6625 = dot(fa_mesh_fs_params[28], _6620);\n    vec2 uv0 = vec2(0.5);\n    if (_6625 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6643 = vec2(dot(fa_mesh_fs_params[26], _6620), dot(fa_mesh_fs_params[27], _6620)) / vec2(_6625);\n        float _6651;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6651 = (_6643.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6651 = 0.5 - (_6643.y * 0.5);\n        }\n        uv0 = vec2((_6643.x * 0.5) + 0.5, _6651);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6672 = fa_xm_size(param_2);\n        vec2 _6680 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6672);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6680), 0).w > 0.5)\n        {\n            int _6700 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6723 = abs(dx) > _6700;\n                    bool _6731;\n                    if (!_6723)\n                    {\n                        _6731 = abs(dy) > _6700;\n                    }\n                    else\n                    {\n                        _6731 = _6723;\n                    }\n                    if (_6731)\n                    {\n                        continue;\n                    }\n                    vec4 _6752 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6680 + vec2(float(dx), float(dy)), vec2(0.0), _6672 - vec2(1.0))), 0);\n                    if (_6752.w > 0.5)\n                    {\n                        acc += _6752.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6556 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6567)\n    {\n        vec4 _6800 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6562), 1.0);\n        float _6805 = dot(fa_mesh_fs_params[28], _6800);\n        uv = vec2(0.5);\n        if (_6805 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6822 = vec2(dot(fa_mesh_fs_params[26], _6800), dot(fa_mesh_fs_params[27], _6800)) / vec2(_6805);\n            float _6830;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6830 = (_6822.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6830 = 0.5 - (_6822.y * 0.5);\n            }\n            uv = vec2((_6822.x * 0.5) + 0.5, _6830);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3336 = int(fa_shadows[25].x + 0.5);\n    float _3346 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3351 = _3336 > 0;\n    bool _3360;\n    if (_3351)\n    {\n        int param = _3336 - 1;\n        _3360 = _3346 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3360 = _3351;\n    }\n    if (_3360)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3366 = _3336 > 1;\n        bool _3373;\n        if (_3366)\n        {\n            _3373 = _3346 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3373 = _3366;\n        }\n        if (_3373)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3379 = _3336 > 2;\n        bool _3386;\n        if (_3379)\n        {\n            _3386 = _3346 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3386 = _3379;\n        }\n        if (_3386)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3392 = _3336 > 3;\n        bool _3399;\n        if (_3392)\n        {\n            _3399 = _3346 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3399 = _3392;\n        }\n        if (_3399)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8148 = ivec2(frag) & ivec2(3);\n    int _8151 = _8148.x;\n    int _8154 = _8148.y;\n    int _8155 = _8154 & 1;\n    int _8168 = _8154 >> 1;\n    return (float((4 * ((2 * ((_8151 & 1) ^ _8155)) + _8155)) + ((2 * ((_8151 >> 1) ^ _8168)) + _8168)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8191 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8191)\n    {\n        vec3 param = c;\n        vec3 _8196 = fa_linear_to_srgb(param);\n        c = _8196;\n    }\n    float _8201 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8206;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8206 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8206 = 0.5;\n    }\n    c = floor((c * _8201) + vec3(_8206)) / vec3(_8201);\n    if (_8191)\n    {\n        vec3 param_2 = c;\n        vec3 _8232 = fa_srgb_to_linear(param_2);\n        c = _8232;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10068 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10068 = -_10068;\n    }\n    vec2 param = fa_uv;\n    vec2 _9344 = fa_retro_uv(param);\n    vec3 _9354 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n    Surface _9362 = fa_standard_surface(param_2);\n    vec3 _10099 = _9362.albedo;\n    float _10100 = _9362.alpha;\n    vec3 _10101 = _9362.normal;\n    float _10102 = _9362.metallic;\n    float _10103 = _9362.roughness;\n    float _10104 = _9362.occlusion;\n    vec3 _10105 = _9362.emission;\n    float _10106 = _9362.clearcoat;\n    float _10107 = _9362.clearcoat_roughness;\n    vec3 _10108 = _9362.sheen_color;\n    float _10109 = _9362.sheen_roughness;\n    float _10110 = _9362.anisotropy;\n    float _10111 = _9362.anisotropy_rotation;\n    float _10112 = _9362.specular;\n    float _10113 = _9362.ior;\n    vec3 _10114 = _9362.specular_color;\n    float _10115 = _9362.transmission;\n    float _10116 = _9362.thickness;\n    vec3 _10117 = _9362.attenuation_color;\n    float _10118 = _9362.attenuation_distance;\n    float _10119 = _9362.hair;\n    float _10120 = _9362.hair_shift;\n    float _10121 = _9362.hair_secondary_shift;\n    vec3 _10122 = _9362.hair_secondary_color;\n    float _10123 = _9362.hair_wrap;\n    vec2 _10124 = _9362.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n    Surface param_4 = _9362;\n    surface(param_3, param_4);\n    _10099 = param_4.albedo;\n    _10100 = param_4.alpha;\n    _10101 = param_4.normal;\n    _10102 = param_4.metallic;\n    _10103 = param_4.roughness;\n    _10104 = param_4.occlusion;\n    _10105 = param_4.emission;\n    _10106 = param_4.clearcoat;\n    _10107 = param_4.clearcoat_roughness;\n    _10108 = param_4.sheen_color;\n    _10109 = param_4.sheen_roughness;\n    _10110 = param_4.anisotropy;\n    _10111 = param_4.anisotropy_rotation;\n    _10112 = param_4.specular;\n    _10113 = param_4.ior;\n    _10114 = param_4.specular_color;\n    _10115 = param_4.transmission;\n    _10116 = param_4.thickness;\n    _10117 = param_4.attenuation_color;\n    _10118 = param_4.attenuation_distance;\n    _10119 = param_4.hair;\n    _10120 = param_4.hair_shift;\n    _10121 = param_4.hair_secondary_shift;\n    _10122 = param_4.hair_secondary_color;\n    _10123 = param_4.hair_wrap;\n    _10124 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10068;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10099 = param_7;\n    _10101 = param_8;\n    float param_9 = _10100;\n    float _9389 = fa_alpha_clip(param_9);\n    _10100 = _9389;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10099;\n    }\n    else\n    {\n        vec3 _9408 = normalize(_10101);\n        float _9415 = clamp(_10102, 0.0, 1.0);\n        float _9419 = clamp(_10103, 0.0500000007450580596923828125, 1.0);\n        float _9423 = _9419 * _9419;\n        float _9427 = _9423 * _9423;\n        float _9432 = max(dot(_9408, _9354), 9.9999997473787516355514526367188e-05);\n        float _9438 = 1.0 - _9415;\n        float _9439 = clamp(_10115, 0.0, 1.0) * _9438;\n        vec3 _9448 = (_10099 * _9438) * (1.0 - _9439);\n        vec3 _9455 = mix(vec3(0.039999999105930328369140625), _10099, vec3(_9415));\n        vec3 f0 = _9455;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n        Surface param_11 = Surface(_10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107, _10108, _10109, _10110, _10111, _10112, _10113, _10114, _10115, _10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124);\n        vec3 param_12 = _9408;\n        vec3 param_13 = _9354;\n        float param_14 = _9415;\n        float param_15 = _9419;\n        vec3 param_16 = _9455;\n        FaLayers _9471 = fa_layers_setup(param_10, param_11, param_12, param_13, param_14, param_15, param_16);\n        f0 = param_16;\n        vec3 param_17 = _9408;\n        vec3 lit = (fa_indirect_diffuse(param_17) * _9448) * _10104;\n        if (_9471.on)\n        {\n            lit *= _9471.base_scale;\n        }\n        int _9493 = fa_cl_ndir + fa_cl_local;\n        float _9558;\n        for (int ln = 0; ln < _9493; ln++)\n        {\n            int param_18 = ln;\n            int _9506 = fa_cl_light(param_18);\n            int param_19 = _9506;\n            if (fa_baked_keep(param_19) <= 0.0)\n            {\n                continue;\n            }\n            int param_20 = _9506;\n            vec3 param_21 = fa_world_pos;\n            vec3 param_22 = _10068;\n            LightSample _9522 = fa_light_shadowed(param_20, param_21, param_22);\n            float _9530 = max(dot(_9408, _9522.direction), 0.0);\n            float _9536 = _9522.attenuation * _9522.shadow;\n            vec3 _9541 = normalize(_9522.direction + _9354);\n            float _9546 = max(dot(_9408, _9541), 0.0);\n            float _9551 = max(dot(_9354, _9541), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9471.on)\n                {\n                    _9558 = _9471.f90;\n                }\n                else\n                {\n                    _9558 = 1.0;\n                }\n                int param_23 = _9506;\n                vec3 param_24 = fa_world_pos;\n                vec3 param_25 = _9408;\n                vec3 param_26 = _9354;\n                vec3 param_27 = _9448;\n                vec3 param_28 = f0;\n                float param_29 = _9558;\n                float param_30 = _9419;\n                float param_31 = _9432;\n                float param_32 = _9536;\n                vec3 area = fa_area_shade(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32);\n                if (_9471.on)\n                {\n                    FaLayers param_33 = _9471;\n                    vec3 param_34 = area;\n                    int param_35 = _9506;\n                    vec3 param_36 = _9408;\n                    vec3 param_37 = _9354;\n                    vec3 param_38 = _9522.direction;\n                    float param_39 = _9432;\n                    float param_40 = _9536;\n                    area = fa_area_layers(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9471.on)\n                {\n                    FaLayers param_41 = _9471;\n                    vec3 param_42 = _9448;\n                    vec3 param_43 = f0;\n                    vec3 param_44 = _9408;\n                    vec3 param_45 = _9354;\n                    vec3 param_46 = _9522.direction;\n                    vec3 param_47 = _9541;\n                    float param_48 = _9530;\n                    float param_49 = _9432;\n                    float param_50 = _9546;\n                    float param_51 = _9551;\n                    float param_52 = _9423;\n                    float param_53 = _9427;\n                    int param_54 = _9506;\n                    lit += (fa_layers_light(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53) * ((fa_light_rgb(param_54) * fa_light_tint) * _9536));\n                }\n                else\n                {\n                    float _9660 = ((_9546 * _9546) * (_9427 - 1.0)) + 1.0;\n                    int param_55 = _9506;\n                    lit += (((_9448 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9551, 5.0))) * (((_9427 / ((3.1415927410125732421875 * _9660) * _9660)) * (0.5 / max(mix((2.0 * _9530) * _9432, _9530 + _9432, _9423), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9530))) * (fa_light_rgb(param_55) * fa_light_tint)) * (_9530 * _9536));\n                }\n            }\n        }\n        FaLayers param_56 = _9471;\n        vec3 param_57 = _9408;\n        vec3 param_58 = _9354;\n        vec3 param_59 = f0;\n        float param_60 = _9419;\n        float param_61 = _10104;\n        lit += fa_layers_ibl(param_56, param_57, param_58, param_59, param_60, param_61);\n        if (_9439 > 0.0)\n        {\n            float _9739;\n            if (_9471.on)\n            {\n                _9739 = _9471.f90;\n            }\n            else\n            {\n                _9739 = 1.0;\n            }\n            float _9747;\n            if (_9471.on)\n            {\n                _9747 = _9471.base_scale;\n            }\n            else\n            {\n                _9747 = 1.0;\n            }\n            Surface param_62 = Surface(_10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107, _10108, _10109, _10110, _10111, _10112, _10113, _10114, _10115, _10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124);\n            vec3 param_63 = _9408;\n            vec3 param_64 = _9354;\n            float param_65 = _9419;\n            vec3 param_66 = f0;\n            float param_67 = _9739;\n            float param_68 = _9747;\n            float param_69 = _9439;\n            float param_70 = fa_tr_blend;\n            vec3 _9771 = fa_transmitted(param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70);\n            fa_tr_blend = param_70;\n            lit += _9771;\n        }\n        result = lit;\n    }\n    vec3 _9778 = result;\n    vec3 _9779 = _9778 + _10105;\n    result = _9779;\n    vec3 param_71 = _9779;\n    vec3 param_72 = fa_world_pos;\n    result = fa_shadow_debug(param_71, param_72);\n    bool _9788 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9795;\n    if (!_9788)\n    {\n        _9795 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9795 = _9788;\n    }\n    if (_9795)\n    {\n        vec3 _9804 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9810 = dot(_9804, fa_mesh_fs_params[9].xyz);\n        bool _9814 = fa_mesh_fs_params[9].w > 0.5;\n        float _9815;\n        if (_9814)\n        {\n            _9815 = _9810;\n        }\n        else\n        {\n            _9815 = length(_9804);\n        }\n        float _9827 = _9815 - fa_mesh_fs_params[8].x;\n        if (_9827 > 0.0)\n        {\n            float _9836 = fa_mesh_fs_params[7].w * _9827;\n            float tau = _9836 * _9836;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9852;\n                if (_9814)\n                {\n                    _9852 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9810);\n                }\n                else\n                {\n                    _9852 = fa_mesh_fs_params[0].y;\n                }\n                float _9873 = mix(_9852, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9815, 0.0, 1.0));\n                float _9877 = fa_world_pos.y - _9873;\n                float _9882 = _9873 - fa_mesh_fs_params[8].z;\n                float _9887 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9890 = _9882 <= 0.0;\n                bool _9891 = !_9890;\n                bool _9897;\n                if (_9891)\n                {\n                    _9897 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9897 = _9890;\n                }\n                float _9898;\n                if (_9897)\n                {\n                    _9898 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9898 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9882, 80.0));\n                }\n                bool _9925;\n                if (_9891)\n                {\n                    _9925 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9925 = _9890;\n                }\n                float _9926;\n                if (_9925)\n                {\n                    _9926 = fa_mesh_fs_params[8].y * _9882;\n                }\n                else\n                {\n                    _9926 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9882, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9951 = _9887 <= 0.0;\n                bool _9958;\n                if (!_9951)\n                {\n                    _9958 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9958 = _9951;\n                }\n                float _9959;\n                if (_9958)\n                {\n                    _9959 = fa_mesh_fs_params[8].y * _9887;\n                }\n                else\n                {\n                    _9959 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9887, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9986;\n                if (abs(_9877) < 0.001000000047497451305389404296875)\n                {\n                    _9986 = _9898;\n                }\n                else\n                {\n                    _9986 = (_9959 - _9926) / _9877;\n                }\n                tau += (_9827 * max(_9986, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9815 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10039 = 1.0 - fa_tr_blend;\n        result /= vec3(_10039);\n        _10100 *= _10039;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_73 = result;\n        vec3 _10056 = fa_retro_depth(param_73);\n        result = _10056;\n    }\n    fa_frag_color = vec4(result, _10100);\n}\n\n",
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
            "inst_name": "_73",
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
            "inst_name": "_281",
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
            "inst_name": "_645",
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
            "inst_name": "_2377",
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
            "inst_name": "_8070",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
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
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _255 = int(fa_skin[0].x);\n    if (_255 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _290 = _255 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _290;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _290 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _290 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _164 = (dot(model[0].xyz, _160) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _164, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _164), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _67 = fa_mesh_vs_params[11].x > 0.0;\n    bool _75;\n    if (_67)\n    {\n        _75 = p.w > 0.0;\n    }\n    else\n    {\n        _75 = _67;\n    }\n    if (_75)\n    {\n        vec2 _89 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _90 = p;\n        float _93 = p.w;\n        float _104 = p.w;\n        vec2 _105 = (floor(((_90.xy / vec2(_93)) * _89) + vec2(0.5)) / _89) * _104;\n        p.x = _105.x;\n        p.y = _105.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _117;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _117 = uv * p.w;\n    }\n    else\n    {\n        _117 = uv;\n    }\n    return _117;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _384 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _512 = _384.world_pos;\n    fa_world_pos = _512;\n    fa_world_normal = _384.world_normal;\n    fa_world_tangent = _384.world_tangent;\n    fa_vertex_color = _384.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_512, 1.0);\n    vec4 _413 = fa_retro_snap(param_6);\n    vec2 param_7 = _384.uv;\n    vec4 param_8 = _413;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _413;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4975[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8132;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8132 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8132 = uv;\n    }\n    return _8132;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1659 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1666;\n    if (!_1659)\n    {\n        _1666 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1666 = _1659;\n    }\n    bool _1674;\n    if (!_1666)\n    {\n        _1674 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1674 = _1666;\n    }\n    bool _1681;\n    if (!_1674)\n    {\n        _1681 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1681 = _1674;\n    }\n    bool _1688;\n    if (!_1681)\n    {\n        _1688 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1688 = _1681;\n    }\n    if (_1688)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1698 = vec4(world_pos, 1.0);\n    float _1704 = dot(fa_mesh_fs_params[16], _1698);\n    if (!(_1704 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1726 = vec2(dot(fa_mesh_fs_params[14], _1698), dot(fa_mesh_fs_params[15], _1698)) / vec2(_1704);\n    int _1730 = int(fa_mesh_fs_params[18].x);\n    int _1734 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1734) + clamp(int(floor(((_1726.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1734 - 1)) * _1730)) + clamp(int(floor(((_1726.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1730 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1810 = fa_cluster_texel(param);\n    return ivec2(int(_1810.x), int(_1810.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6904 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6907 = fwidth(_6904);\n    bool _6910 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6917;\n    if (!_6910)\n    {\n        _6917 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6917 = _6910;\n    }\n    if (_6917)\n    {\n        fa_rt_slope = min(1.5 * _6907, 0.100000001490116119384765625 * _6904);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6933 = fa_cluster_lookup(param);\n    fa_cl_slot = _6933.x;\n    fa_cl_local = _6933.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8116 = fa_linear_to_srgb(param);\n        c = _8116;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8124 = fa_srgb_to_linear(param_1);\n            c = _8124;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _561;\n    if (i.front_facing)\n    {\n        _561 = i.world_normal;\n    }\n    else\n    {\n        _561 = -i.world_normal;\n    }\n    vec3 _585 = normalize(i.world_tangent.xyz - (_561 * dot(_561, i.world_tangent.xyz)));\n    vec3 _612 = normalize(((_585 * m.x) + ((cross(_561, _585) * i.world_tangent.w) * m.y)) + (_561 * m.z));\n    vec3 _615;\n    if (i.front_facing)\n    {\n        _615 = _612;\n    }\n    else\n    {\n        _615 = -_612;\n    }\n    return _615;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8264 = fa_tex_fix(param_2, param_3);\n    vec4 _10787 = base_t;\n    _10787.x = _8264.x;\n    _10787.y = _8264.y;\n    _10787.z = _8264.z;\n    base_t = _10787;\n    vec4 _8278 = (_10787 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10514 = i.world_normal;\n    vec2 _10537 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8313 * 2.0) - vec3(1.0);\n        bool _8320 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8327;\n        if (_8320)\n        {\n            _8327 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8327 = _8320;\n        }\n        if (_8327)\n        {\n            _10537 = m.xy;\n        }\n        else\n        {\n            vec3 _8336 = m;\n            vec2 _8338 = _8336.xy * fa_mesh_fs_params[6].x;\n            vec3 _10795 = _8336;\n            _10795.x = _8338.x;\n            _10795.y = _8338.y;\n            m = _10795;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10795;\n            _10514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8368 = fa_tex_fix(param_12, param_13);\n    vec4 _10798 = mrt;\n    _10798.x = _8368.x;\n    _10798.y = _8368.y;\n    _10798.z = _8368.z;\n    mrt = _10798;\n    vec4 _8398 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8398.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8441 = fa_tex_fix(param_20, param_21);\n    float _10519 = fa_mesh_fs_params[20].x;\n    float _10520 = fa_mesh_fs_params[20].y;\n    float _10523 = fa_mesh_fs_params[20].z;\n    float _10522 = fa_mesh_fs_params[21].w;\n    float _10525 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10519 *= _8409.y;\n            _10520 *= _8409.z;\n            _10522 *= _8398.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10523 *= mrt.x;\n            _10525 *= mrt.w;\n        }\n    }\n    return Surface(_8278.xyz, _8278.w, _10514, clamp(fa_mesh_fs_params[5].x * _8368.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8368.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8441), _10519, _10520, fa_mesh_fs_params[21].xyz, _10522, _10523, fa_mesh_fs_params[20].w, _10525, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10537);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1890 = rect.zw - rect.xy;\n    vec2 _1894 = _1890 * atlas;\n    vec2 _1898 = ddx * _1894;\n    vec2 _1902 = ddy * _1894;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1890), clamp(0.5 * log2(max(max(dot(_1898, _1898), dot(_1902, _1902)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1935 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1942;\n    if (!_1935)\n    {\n        _1942 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1942 = _1935;\n    }\n    if (_1942)\n    {\n        return;\n    }\n    vec3 _1948 = dFdx(world_pos);\n    vec3 _1951 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1955 = fa_cluster_texel(param);\n    int _1959 = int(_1955.w);\n    if (_1959 < 1)\n    {\n        return;\n    }\n    int _1969 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1969;\n    vec4 _1973 = fa_light_texel(param_1);\n    vec2 _1976 = _1973.yz;\n    int _1980 = int(_1973.w);\n    int param_2 = _1969 + 1;\n    vec4 _1985 = fa_light_texel(param_2);\n    float _1986 = _1985.x;\n    int _1992 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1996 = int(_1955.z);\n    vec3 _2261;\n    for (int k = 0; k < _1959; k++)\n    {\n        int _2009 = _1996 + k;\n        int param_3 = _1980 + (_2009 >> 2);\n        int _2026 = (_1969 + 2) + (int(fa_light_texel(param_3)[_2009 & 3]) * 7);\n        int param_4 = _2026 + 6;\n        vec4 _2031 = fa_light_texel(param_4);\n        if (((int(_2031.w + 0.5) >> _1992) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2026;\n        vec4 _2046 = fa_light_texel(param_5);\n        int param_6 = _2026 + 1;\n        vec4 _2051 = fa_light_texel(param_6);\n        int param_7 = _2026 + 2;\n        vec4 _2056 = fa_light_texel(param_7);\n        vec3 _2059 = _2046.xyz;\n        float _2064 = dot(_2059, world_pos) + _2046.w;\n        vec3 _2066 = _2051.xyz;\n        float _2071 = dot(_2066, world_pos) + _2051.w;\n        vec3 _2073 = _2056.xyz;\n        float _2078 = dot(_2073, world_pos) + _2056.w;\n        bool _2083 = abs(_2064) > 0.5;\n        bool _2091;\n        if (!_2083)\n        {\n            _2091 = abs(_2071) > 0.5;\n        }\n        else\n        {\n            _2091 = _2083;\n        }\n        bool _2099;\n        if (!_2091)\n        {\n            _2099 = abs(_2078) > 0.5;\n        }\n        else\n        {\n            _2099 = _2091;\n        }\n        if (_2099)\n        {\n            continue;\n        }\n        float _2114 = clamp(dot(geo_normal, normalize(_2073)) * _2031.z, 0.0, 1.0);\n        if (_2114 <= 0.0)\n        {\n            continue;\n        }\n        float _2134 = (clamp((0.5 - abs(_2078)) * 10.0, 0.0, 1.0) * _2114) * _2031.x;\n        vec2 _2142 = vec2(_2064 + 0.5, 0.5 - _2071);\n        vec2 _2152 = vec2(dot(_2059, _1948), dot(_2066, _1948));\n        vec2 _2162 = vec2(dot(_2059, _1951), dot(_2066, _1951));\n        int param_8 = _2026 + 5;\n        vec4 _2167 = fa_light_texel(param_8);\n        int param_9 = _2026 + 3;\n        vec4 _2172 = fa_light_texel(param_9);\n        int param_10 = _2026 + 4;\n        vec4 _2177 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2167.xyz;\n        bool _2187 = _2172.z > _2172.x;\n        if (_2187)\n        {\n            vec4 param_11 = _2172;\n            vec2 param_12 = _2142;\n            vec2 param_13 = _1976;\n            vec2 param_14 = _2152;\n            vec2 param_15 = _2162;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1986 > 0.5) && (_1986 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2213 = fa_dc_to_linear(param_16);\n                vec4 _10614 = tx;\n                _10614.x = _2213.x;\n                _10614.y = _2213.y;\n                _10614.z = _2213.z;\n                tx = _10614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2134 * tex_a) * _2167.w, 0.0, 1.0)));\n        if (_2177.z > _2177.x)\n        {\n            vec4 param_17 = _2177;\n            vec2 param_18 = _2142;\n            vec2 param_19 = _1976;\n            vec2 param_20 = _2152;\n            vec2 param_21 = _2162;\n            vec4 _2257 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1986 > 1.5)\n            {\n                vec3 param_22 = _2257.xyz;\n                vec3 _2267 = fa_dc_to_srgb(param_22);\n                _2261 = _2267;\n            }\n            else\n            {\n                _2261 = _2257.xyz;\n            }\n            vec3 _2276 = (_2261 * 2.0) - vec3(1.0);\n            vec2 _2281 = _2276.xy * _2031.y;\n            vec3 _2303 = (normalize(_2059) * _2281.x) + (normalize(_2066) * _2281.y);\n            vec3 _2306 = normalize(normal);\n            normal = normalize(mix(_2306, normalize((_2306 * max(_2276.z, 0.0500000007450580596923828125)) + (_2303 - (_2306 * dot(_2306, _2303)))), vec3(clamp(_2134 * (_2187 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _655 = fa_dither_noise();\n        bool _658;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _658 = _655 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _658 = _655 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_658)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4900 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4908 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4911 = int(_4900);\n    int _4914 = int(_4908);\n    float _4924 = _4908 - float(_4914);\n    int _4979 = (_4911 * 9) + _4914;\n    int _4999 = ((_4911 + 1) * 9) + _4914;\n    return mix(mix(_4975[_4979], _4975[_4979 + 1], _4924), mix(_4975[_4999], _4975[_4999 + 1], _4924), _4900 - float(_4911));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10423 = false;\n    float _10424 = 1.0;\n    float _10425 = 1.0;\n    float _10426 = 1.0;\n    float _10427 = 0.0;\n    float _10428 = 0.0;\n    float _10429 = 0.0;\n    float _10430 = 0.0;\n    float _10432 = 1.0;\n    bool _10433 = false;\n    vec3 _10434 = vec3(0.0);\n    float _10435 = 1.0;\n    float _10436 = 1.0;\n    float _10437 = 1.0;\n    float _10438 = 0.0;\n    float _10439 = 0.0;\n    vec3 _10440 = vec3(1.0, 0.0, 0.0);\n    vec3 _10441 = vec3(0.0, 0.0, 1.0);\n    float _10442 = 1.0;\n    float _10443 = 1.0;\n    bool _10444 = false;\n    float _10445 = 0.0;\n    vec3 _10446 = vec3(1.0, 0.0, 0.0);\n    float _10447 = 0.0;\n    float _10448 = 0.0;\n    vec3 _10449 = vec3(1.0);\n    float _10450 = 0.0;\n    float _5059 = clamp(s.specular, 0.0, 1.0);\n    float _5063 = clamp(s.ior, 1.0, 3.0);\n    bool _5068 = (_5059 != 1.0) || (_5063 != 1.5);\n    bool _5077;\n    if (!_5068)\n    {\n        _5077 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5077 = _5068;\n    }\n    if (_5077)\n    {\n        float _5085 = (_5063 - 1.0) / (_5063 + 1.0);\n        f0 = mix(min(vec3(_5085 * _5085) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5059, s.albedo, vec3(metallic));\n        _10424 = mix(_5059, 1.0, metallic);\n        _10423 = true;\n    }\n    float _5112 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5112 > 0.0)\n    {\n        float _5120 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10427 = _5112;\n        _10428 = _5120;\n        float _5127 = _5120 * _5120;\n        _10429 = _5127;\n        _10430 = _5127 * _5127;\n        float _5139 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10432 = _5139;\n        _10425 = 1.0 - (_5112 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5139, 0.0, 1.0), 5.0))));\n        _10423 = true;\n    }\n    vec3 _5158 = max(s.sheen_color, vec3(0.0));\n    float _5167 = max(_5158.x, max(_5158.y, _5158.z));\n    if (_5167 > 0.0)\n    {\n        float _5175 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10433 = true;\n        _10434 = _5158;\n        _10435 = _5175;\n        _10436 = _5175 * _5175;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5175;\n        float _5192 = fa_sheen_albedo(param, param_1);\n        _10438 = _5192;\n        _10437 = 1.0 - min(_5167 * _5192, 1.0);\n        _10423 = true;\n    }\n    _10426 = _10425 * _10437;\n    float _5211 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5211 != 0.0)\n    {\n        vec3 _5226 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5226;\n        if (dot(_5226, _5226) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5238 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5238.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5238.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5238.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5242 = t;\n        vec3 _5243 = normalize(_5242);\n        t = _5243;\n        vec3 _5268 = normalize((_5243 * cos(s.anisotropy_rotation)) + ((cross(n, _5243) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10440 = _5268;\n        _10441 = cross(n, _5268);\n        float _5278 = roughness * roughness;\n        float _5284 = mix(_5278, 1.0, _5211 * _5211);\n        bool _5286 = _5211 > 0.0;\n        _10442 = _5286 ? _5284 : _5278;\n        _10443 = _5286 ? _5278 : _5284;\n        _10439 = _5211;\n        _10423 = true;\n    }\n    float _5303 = clamp(s.hair, 0.0, 1.0);\n    if (_5303 > 0.0)\n    {\n        vec3 _5318 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5318;\n        if (dot(_5318, _5318) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5329 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5329.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5329.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5329.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5333 = t_1;\n        vec3 _5334 = normalize(_5333);\n        t_1 = _5334;\n        vec3 _5343 = cross(n, _5334) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10446 = normalize((t_1 * s.hair_flow.x) + (_5343 * s.hair_flow.y));\n        }\n        else\n        {\n            _10446 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5343 * sin(s.anisotropy_rotation)));\n        }\n        _10444 = true;\n        _10445 = _5303;\n        _10447 = clamp(s.hair_shift, -1.0, 1.0);\n        _10448 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10449 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10450 = clamp(s.hair_wrap, 0.0, 1.0) * _5303;\n        _10423 = true;\n    }\n    return FaLayers(_10423, _10424, _10425, _10426, _10427, _10428, _10429, _10430, i.world_normal, _10432, _10433, _10434, _10435, _10436, _10437, _10438, _10439, _10440, _10441, _10442, _10443, _10444, _10445, _10446, _10447, _10448, _10449, _10450);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4067 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4067;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4713 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4718 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4713 > 0.0005000000237487256526947021484375)\n    {\n        if (_4718)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4713;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4713;\n        }\n    }\n    bool _4769 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4769)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4800 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4800)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4718 || _4769) || _4800)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4087 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4090 = _4087.x;\n    float _4092 = _4087.z;\n    vec2 e = vec2(_4090, _4092);\n    if (_4087.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4092)) * ((_4090 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4090)) * ((_4092 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8564 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8569 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8574 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8579 = fa_light_texel(param_3);\n    bool _8582 = _8579.z < 0.5;\n    bool _8590;\n    if (!_8582)\n    {\n        _8590 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8590 = _8582;\n    }\n    if (_8590)\n    {\n        return vec3(0.0);\n    }\n    float _8597 = max(_8564.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8600 = _8569.xyz;\n    vec3 _8604 = _8564.xyz;\n    vec3 _8608 = (fa_world_pos - _8604) / vec3(_8597);\n    vec3 _8617 = min(_8608 + vec3(0.5), (_8600 - vec3(0.5)) - _8608);\n    float _8626 = min(_8617.x, min(_8617.y, _8617.z));\n    if (!(_8626 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8641 = _8600 - vec3(1.0);\n    vec3 _8642 = clamp(_8608, vec3(0.0), _8641);\n    vec3 _8650 = min(floor(_8642), max(_8600 - vec3(2.0), vec3(0.0)));\n    vec3 _8654 = _8642 - _8650;\n    vec3 _8665 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8597));\n    int _8670 = int(_8574.y + 0.5);\n    float _8675 = 0.3257350027561187744140625 * n.y;\n    float _8679 = 0.3257350027561187744140625 * n.z;\n    float _8683 = 0.3257350027561187744140625 * n.x;\n    float _8690 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8697 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8706 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8713 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8726 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8733 = 8 + int(_8579.w);\n    float _8760;\n    float _8773;\n    float _8787;\n    for (int k = 0; k < _8733; k++)\n    {\n        float _8746 = float(k & 1);\n        float _8750 = float((k >> 1) & 1);\n        float _8754 = float((k >> 2) & 1);\n        if (_8746 > 0.5)\n        {\n            _8760 = _8654.x;\n        }\n        else\n        {\n            _8760 = 1.0 - _8654.x;\n        }\n        if (_8750 > 0.5)\n        {\n            _8773 = _8654.y;\n        }\n        else\n        {\n            _8773 = 1.0 - _8654.y;\n        }\n        if (_8754 > 0.5)\n        {\n            _8787 = _8654.z;\n        }\n        else\n        {\n            _8787 = 1.0 - _8654.z;\n        }\n        float _8797 = (_8760 * _8773) * _8787;\n        if (!(_8797 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8810 = min(_8650 + vec3(_8746, _8750, _8754), _8641);\n        int _8830 = int(((_8574.x + _8810.x) + (_8569.x * (_8810.y + (_8569.y * _8810.z)))) + 0.5);\n        vec2 _8845 = vec2(float(_8830 % _8670) * 10.0, 1024.0 + (float(_8830 / _8670) * 11.0));\n        vec2 param_4 = _8845 + vec2(9.5, 10.5);\n        vec4 _8853 = fa_gi_fetch(param_4);\n        bool _8856 = _8853.y < 0.5;\n        bool _8865;\n        if (!_8856)\n        {\n            _8865 = _8853.x > _8579.y;\n        }\n        else\n        {\n            _8865 = _8856;\n        }\n        if (_8865)\n        {\n            continue;\n        }\n        vec3 _8877 = _8665 - (_8604 + (_8810 * _8597));\n        float _8880 = length(_8877);\n        vec3 _8886 = _8877 / vec3(max(_8880, 9.9999997473787516355514526367188e-05));\n        float _8896 = max(9.9999997473787516355514526367188e-05, (dot(-_8886, n) + 1.0) * 0.5);\n        float w = _8797 * (_8896 * _8896);\n        vec3 param_5 = _8886;\n        vec2 param_6 = (_8845 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8915 = fa_gi_fetch(param_6);\n        float _8922 = _8880 / max(_8574.z, 9.9999997473787516355514526367188e-05);\n        float _8925 = _8915.x;\n        if (_8922 > _8925)\n        {\n            float _8938 = max(_8915.y - (_8925 * _8925), 0.0);\n            float _8943 = _8922 - _8925;\n            float _8952 = _8938 / max(_8938 + (_8943 * _8943), 9.9999999600419720025001879548654e-13);\n            w *= ((_8952 * _8952) * _8952);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8845 + vec2(0.5, 10.5);\n        vec2 param_8 = _8845 + vec2(1.5, 10.5);\n        vec2 param_9 = _8845 + vec2(2.5, 10.5);\n        vec2 param_10 = _8845 + vec2(3.5, 10.5);\n        vec2 param_11 = _8845 + vec2(4.5, 10.5);\n        vec2 param_12 = _8845 + vec2(5.5, 10.5);\n        vec2 param_13 = _8845 + vec2(6.5, 10.5);\n        vec2 param_14 = _8845 + vec2(7.5, 10.5);\n        vec2 param_15 = _8845 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8675)) + (fa_gi_fetch(param_9).xyz * _8679)) + (fa_gi_fetch(param_10).xyz * _8683)) + (fa_gi_fetch(param_11).xyz * _8690)) + (fa_gi_fetch(param_12).xyz * _8697)) + (fa_gi_fetch(param_13).xyz * _8706)) + (fa_gi_fetch(param_14).xyz * _8713)) + (fa_gi_fetch(param_15).xyz * _8726)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8626 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9076;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9076 = _8579.x;\n    }\n    else\n    {\n        _9076 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8574.w * _9076);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9100 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9105 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9110 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9110) && (k < 8); k++)\n    {\n        int param = _9105 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9100;\n        vec3 _9135 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9140 = param_3 * left;\n        acc += (_9135 * _9140);\n        left -= _9140;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9169 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9169;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9211 = vec4(fa_world_pos, 1.0);\n        vec2 _9230 = vec2(dot(fa_mesh_fs_params[26], _9211), dot(fa_mesh_fs_params[27], _9211)) / vec2(max(dot(fa_mesh_fs_params[28], _9211), 9.9999997473787516355514526367188e-05));\n        float _9239;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9239 = (_9230.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9239 = 0.5 - (_9230.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9230.x * 0.5) + 0.5, _9239) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6874;\n    if (fa_lm.z > 0.5)\n    {\n        _6874 = 0.0;\n    }\n    else\n    {\n        _6874 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6885 = _6874 < 1.0;\n    bool _6891;\n    if (_6885)\n    {\n        int param = li;\n        _6891 = fa_light_baked(param);\n    }\n    else\n    {\n        _6891 = _6885;\n    }\n    return _6891 ? _6874 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _908 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _921 = (c - (ru * hx)) - p;\n        vec3 _927 = ru * (2.0 * hx);\n        float _933 = max(dot(_927, _927), 9.9999999392252902907785028219223e-09);\n        float _937 = dot(_921, _927);\n        float t = clamp((-_937) / _933, 0.0, 1.0);\n        if (_908)\n        {\n            float _952 = dot(r, _927);\n            float _958 = _933 - (_952 * _952);\n            if (abs(_958) > (9.9999997473787516355514526367188e-06 * _933))\n            {\n                t = clamp(((dot(r, _921) * _952) - _937) / _958, 0.0, 1.0);\n            }\n        }\n        return (p + _921) + (_927 * t);\n    }\n    vec3 q = p;\n    float _990 = dot(r, axis);\n    bool _998;\n    if (_908)\n    {\n        _998 = abs(_990) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _998 = _908;\n    }\n    if (_998)\n    {\n        float _1008 = dot(c - p, axis) / _990;\n        if (_1008 > 0.0)\n        {\n            q = p + (r * _1008);\n        }\n    }\n    vec3 _1021 = q - c;\n    vec2 xy = vec2(dot(_1021, ru), dot(_1021, uu));\n    if (shape > 0.5)\n    {\n        float _1036 = length(xy);\n        if (_1036 > hx)\n        {\n            xy *= (hx / _1036);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _675 = abs(d);\n    float _677 = _675.x;\n    float _679 = _675.y;\n    bool _680 = _677 >= _679;\n    bool _688;\n    if (_680)\n    {\n        _688 = _677 >= _675.z;\n    }\n    else\n    {\n        _688 = _680;\n    }\n    int _689;\n    if (_688)\n    {\n        _689 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _703;\n        if (_679 >= _675.z)\n        {\n            _703 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _703 = (d.z > 0.0) ? 4 : 5;\n        }\n        _689 = _703;\n    }\n    return _689;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _828 = dot(d, right);\n    float _832 = dot(d, up);\n    float _843;\n    if (((_828 * _828) + (_832 * _832)) > 1.0000000133514319600180897396058e-10)\n    {\n        _843 = atan(_832, _828) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _843 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_843 - floor(_843)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1074 = fa_light_base(param);\n    bool _1078 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1074;\n    vec4 _1082 = fa_light_texel(param_1);\n    int param_2 = _1074 + 1;\n    vec4 _1087 = fa_light_texel(param_2);\n    float _1090 = _1087.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1102 = _1078 && (_1090 > 2.5);\n    fa_light_is_area = _1102;\n    bool _1104 = _1090 < 0.5;\n    vec3 l;\n    if (_1104)\n    {\n        l = normalize(_1082.xyz);\n        if (_1078)\n        {\n            int param_3 = _1074 + 6;\n            vec4 _1118 = fa_light_texel(param_3);\n            if (_1118.z > 0.5)\n            {\n                int param_4 = _1074 + 4;\n                vec4 _1128 = fa_light_texel(param_4);\n                int param_5 = _1074 + 5;\n                vec4 _1133 = fa_light_texel(param_5);\n                vec2 param_6 = _1118.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1128.xyz) * _1128.w, (-dot(world_pos, _1133.xyz)) * _1133.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1163 = _1082.xyz;\n        vec3 _1165 = _1163 - world_pos;\n        vec3 to_light = _1165;\n        float _1168 = length(_1165);\n        float reach = _1168;\n        bool front = true;\n        if (_1102)\n        {\n            int param_8 = _1074 + 7;\n            reach = max(_1168 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1074 + 4;\n            vec4 _1192 = fa_light_texel(param_9);\n            int param_10 = _1074 + 5;\n            vec4 _1197 = fa_light_texel(param_10);\n            int param_11 = _1074 + 6;\n            vec4 _1202 = fa_light_texel(param_11);\n            float _1203 = _1202.w;\n            int param_12 = _1074 + 2;\n            vec3 _1210 = normalize(fa_light_texel(param_12).xyz);\n            bool _1212 = _1203 > 1.5;\n            bool _1220;\n            if (!_1212)\n            {\n                _1220 = dot(_1210, to_light) < 0.0;\n            }\n            else\n            {\n                _1220 = _1212;\n            }\n            front = _1220;\n            vec3 r = vec3(0.0);\n            vec3 _1229 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1233 = dot(n, n) > 0.5;\n            bool _1241;\n            if (_1233)\n            {\n                _1241 = dot(_1229, _1229) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1241 = _1233;\n            }\n            if (_1241)\n            {\n                r = reflect(-normalize(_1229), normalize(n));\n            }\n            vec3 param_13 = _1163;\n            vec3 param_14 = _1210;\n            vec3 param_15 = _1192.xyz;\n            vec3 param_16 = _1197.xyz;\n            float param_17 = _1192.w;\n            float param_18 = _1197.w;\n            float param_19 = _1203;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1277 = length(to_light);\n        dist = _1277;\n        l = to_light / vec3(max(_1277, 9.9999997473787516355514526367188e-05));\n        float _1291 = reach / max(_1082.w, 0.001000000047497451305389404296875);\n        float _1297 = clamp(1.0 - (_1291 * _1291), 0.0, 1.0);\n        float _1299;\n        if (front)\n        {\n            _1299 = _1297 * _1297;\n        }\n        else\n        {\n            _1299 = 0.0;\n        }\n        atten = _1299;\n        bool _1310 = _1090 < 2.5;\n        if ((_1090 > 1.5) && _1310)\n        {\n            int param_22 = _1074 + 2;\n            vec4 _1318 = fa_light_texel(param_22);\n            float _1328 = _1318.w;\n            int param_23 = _1074 + 3;\n            vec4 _1333 = fa_light_texel(param_23);\n            float _1334 = _1333.x;\n            float cos_inner = _1334;\n            if (_1334 > 1.5)\n            {\n                cos_inner = mix(_1328, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1328, cos_inner, dot(-l, normalize(_1318.xyz)));\n        }\n        if (_1078 && (_1090 < 1.5))\n        {\n            int param_24 = _1074 + 6;\n            vec4 _1358 = fa_light_texel(param_24);\n            if (_1358.z > 0.5)\n            {\n                vec3 _1366 = -to_light;\n                int param_25 = _1074 + 4;\n                int param_26 = _1074 + 5;\n                vec3 _1380 = fa_light_texel(param_25).xyz;\n                vec3 _1384 = fa_light_texel(param_26).xyz;\n                vec3 _1393 = vec3(dot(_1366, _1380), dot(_1366, _1384), dot(_1366, cross(_1380, _1384)));\n                vec3 param_27 = _1393;\n                int _1397 = fa_cube_face(param_27);\n                int param_28 = _1397;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1424 = vec2(dot(_1393, cross(param_29, param_30)), dot(_1393, param_30)) / vec2(max(dot(_1393, param_29), 9.9999997473787516355514526367188e-05));\n                int _1428 = _1397 / 3;\n                vec2 param_31 = _1358.xy + (vec2(float(_1397 - (_1428 * 3)), float(_1428)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1424.x), 0.5 - (0.5 * _1424.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1074 + 7;\n            vec4 _1458 = fa_light_texel(param_33);\n            if (_1458.z > 0.5)\n            {\n                int param_34 = _1074 + 2;\n                int param_35 = _1074 + 4;\n                int param_36 = _1074 + 5;\n                vec2 param_37 = _1458.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1078 && _1310)\n            {\n                int param_42 = _1074 + 6;\n                vec4 _1505 = fa_light_texel(param_42);\n                int param_43 = _1074 + 7;\n                vec4 _1510 = fa_light_texel(param_43);\n                bool _1513 = _1505.z > 0.5;\n                bool _1520;\n                if (!_1513)\n                {\n                    _1520 = _1510.z > 0.5;\n                }\n                else\n                {\n                    _1520 = _1513;\n                }\n                if (_1520)\n                {\n                    int param_44 = _1074 + 2;\n                    vec4 _1527 = fa_light_texel(param_44);\n                    vec3 _1531 = normalize(_1527.xyz);\n                    int param_45 = _1074 + 4;\n                    vec4 _1536 = fa_light_texel(param_45);\n                    int param_46 = _1074 + 5;\n                    vec4 _1541 = fa_light_texel(param_46);\n                    if (_1513)\n                    {\n                        vec3 _1549 = -to_light;\n                        float _1556 = _1527.w;\n                        float _1572 = 0.5 / max(dot(_1549, _1531) * (sqrt(max(1.0 - (_1556 * _1556), 0.0)) / max(_1556, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1505.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1549, _1536.xyz) * _1572), 0.5 - (dot(_1549, _1541.xyz) * _1572));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1510.z > 0.5)\n                    {\n                        vec2 param_49 = _1510.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1531;\n                        vec3 param_52 = _1536.xyz;\n                        vec3 param_53 = _1541.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10411 = _1087.xyz * atten;\n    if (_1078)\n    {\n        _10411 *= fa_light_tint;\n    }\n    int _1641;\n    if (_1104)\n    {\n        _1641 = 0;\n    }\n    else\n    {\n        _1641 = ((_1090 > 1.5) && (_1090 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10411, atten, 1.0, dist, _1641);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2367;\n    if (i == 0)\n    {\n        _2367 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2383;\n        if (i == 1)\n        {\n            _2383 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2391;\n            if (i == 2)\n            {\n                _2391 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2391 = fa_shadows[24].w;\n            }\n            _2383 = _2391;\n        }\n        _2367 = _2383;\n    }\n    return _2367;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2424 = fa_shadow_depth(param, param_1);\n    float _2428;\n    if (conv.x < 0.5)\n    {\n        _2428 = _2424;\n    }\n    else\n    {\n        _2428 = (conv.y * conv.z) / (conv.z - (_2424 * (conv.z - conv.y)));\n    }\n    return _2428;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2474 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2480 = vec2(cos(_2474), sin(_2474));\n    vec2 dir = _2480;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2489;\n        if (k < 0.0)\n        {\n            _2489 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2489 = k;\n        }\n        float _2508 = clamp((_2489 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2527 = sqrt((float(i) + 0.5) * 0.0625) * _2508;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2527));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2541 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2541 < (zr - (_2527 * plane)))\n            {\n                sum += _2541;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2569 = sum / cnt;\n        float _2579;\n        if (k < 0.0)\n        {\n            _2579 = (-k) / max(_2569, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2579 = k;\n        }\n        radius = clamp(((max(zr - _2569, 0.0) * unit) * _2579) / texel_m, 1.5, 16.0);\n        dir = _2480;\n    }\n    float lit = 0.0;\n    int _2605 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2605; i_1++)\n    {\n        float _2624 = sqrt((float(i_1) + 0.5) / float(_2605)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2624));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2624 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2605);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2670 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2675 = clamp(dot(n, l), 0.0, 1.0);\n    float _2681 = sqrt(1.0 - (_2675 * _2675));\n    float _2689 = min(_2681 / max(_2675, 0.20000000298023223876953125), 4.0);\n    float _2694;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2694 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2694 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2719 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2694 * _2681)), 1.0);\n    float _2726 = _2719.x;\n    bool _2729 = _2726 < fa_shadows[ci * 1 + 16].x;\n    bool _2738;\n    if (!_2729)\n    {\n        _2738 = _2726 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2738 = _2729;\n    }\n    bool _2747;\n    if (!_2738)\n    {\n        _2747 = _2719.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2747 = _2738;\n    }\n    bool _2756;\n    if (!_2747)\n    {\n        _2756 = _2719.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2756 = _2747;\n    }\n    bool _2763;\n    if (!_2756)\n    {\n        _2763 = _2719.z > 1.0;\n    }\n    else\n    {\n        _2763 = _2756;\n    }\n    if (_2763)\n    {\n        return -1.0;\n    }\n    float _2771;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2771 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2771 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2719.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2719.z - ((_2771 * (1.0 + (0.5 * _2689))) / _2670);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2670;\n    float param_5 = _2670 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2689, 3.0)) * 0.5) / _2670;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3149 = int(fa_shadows[25].x + 0.5);\n    if (_3149 < 1)\n    {\n        return 1.0;\n    }\n    float _3164 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3149 - 1;\n    if (_3164 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3176 = _3149 > 1;\n    bool _3183;\n    if (_3176)\n    {\n        _3183 = _3164 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3183 = _3176;\n    }\n    if (_3183)\n    {\n        ci = 1;\n    }\n    bool _3187 = _3149 > 2;\n    bool _3194;\n    if (_3187)\n    {\n        _3194 = _3164 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3194 = _3187;\n    }\n    if (_3194)\n    {\n        ci = 2;\n    }\n    bool _3198 = _3149 > 3;\n    bool _3205;\n    if (_3198)\n    {\n        _3205 = _3164 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3205 = _3198;\n    }\n    if (_3205)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3216 = min(_3149, 4);\n    float _3257;\n    for (int c = ci; c < _3216; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3236 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3236;\n            break;\n        }\n        if (_3236 < 0.0)\n        {\n            continue;\n        }\n        s = _3236;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3257 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3257 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3276 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3257, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3164 - (fa_shadow_split_at(param_7) - _3276)) / _3276, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3308;\n        if ((ci + 1) < _3149)\n        {\n            _3308 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3308 = 1.0;\n        }\n        s = mix(s, _3308, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3416 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3422;\n    if (_3416)\n    {\n        _3422 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3422 = _3416;\n    }\n    if (_3422)\n    {\n        float _3436 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3444 = vec4(fa_world_pos, 1.0);\n        float _3450 = dot(fa_mesh_fs_params[28], _3444);\n        if (_3450 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3469 = vec2(dot(fa_mesh_fs_params[26], _3444), dot(fa_mesh_fs_params[27], _3444)) / vec2(_3450);\n            float _3474 = (_3469.x * 0.5) + 0.5;\n            float _3478;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3478 = (_3469.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3478 = 0.5 - (_3469.y * 0.5);\n            }\n            bool _3494 = _3474 >= 0.0;\n            bool _3500;\n            if (_3494)\n            {\n                _3500 = _3474 < 1.0;\n            }\n            else\n            {\n                _3500 = _3494;\n            }\n            bool _3506;\n            if (_3500)\n            {\n                _3506 = _3478 >= 0.0;\n            }\n            else\n            {\n                _3506 = _3500;\n            }\n            bool _3512;\n            if (_3506)\n            {\n                _3512 = _3478 < 1.0;\n            }\n            else\n            {\n                _3512 = _3506;\n            }\n            if (_3512)\n            {\n                vec4 _3537 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3474, _3478) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3540 = _3537.w > 0.5;\n                bool _3556;\n                if (_3540)\n                {\n                    _3556 = abs(_3436 - _3537.x) <= (((0.00200000009499490261077880859375 * _3436) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3556 = _3540;\n                }\n                if (_3556)\n                {\n                    rt_hit = true;\n                    rt_vis = _3537.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3563 = !rt_hit;\n    bool _3570;\n    if (!_3563)\n    {\n        _3570 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3570 = _3563;\n    }\n    if (_3570)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3586;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3586 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3586 = rt_vis;\n        }\n        return _3586;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3609 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3612 = _3609.w > 0.5;\n    bool _3622;\n    if (_3612)\n    {\n        _3622 = abs(d - _3609.x) <= tol;\n    }\n    else\n    {\n        _3622 = _3612;\n    }\n    if (_3622)\n    {\n        best = min(best, mod(floor(_3609.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2829 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2836;\n    if (!_2829)\n    {\n        _2836 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2836 = _2829;\n    }\n    if (_2836)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2849 = fa_light_texel(param);\n    float _2850 = _2849.x;\n    if (_2850 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2859 = int(_2850 + 0.5);\n    int param_1 = _2859;\n    vec4 _2863 = fa_light_texel(param_1);\n    int param_2 = _2859 + 1;\n    vec4 _2868 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2871 = _2863.y;\n    if (_2871 > 0.0)\n    {\n        float _2888 = 1.0 - smoothstep(0.75 * _2871, _2871, length(world - fa_shadows[27].xyz));\n        fade = _2888;\n        if (_2888 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2863.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2912 = (_2859 + 2) + (face * 6);\n    int param_4 = _2912;\n    int param_5 = _2912 + 1;\n    int param_6 = _2912 + 3;\n    vec4 _2926 = fa_light_texel(param_6);\n    int param_7 = _2912 + 4;\n    vec4 _2931 = fa_light_texel(param_7);\n    int param_8 = _2912 + 5;\n    vec4 _2936 = fa_light_texel(param_8);\n    float _2948 = _2936.x * max(dot(_2926, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2953 = clamp(dot(n, l), 0.0, 1.0);\n    float _2976 = clamp(dot(n, _2926.xyz), -1.0, 1.0);\n    float _2995 = min(sqrt(1.0 - (_2976 * _2976)) / max(abs(dot(n, world - lpos)) / max(dot(_2926, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2998 = _2868.y;\n    float _3000;\n    if (_2998 > 0.0)\n    {\n        _3000 = _2998;\n    }\n    else\n    {\n        _3000 = 1.5 * _2948;\n    }\n    vec4 _3020 = vec4(world + (n * (_3000 * sqrt(1.0 - (_2953 * _2953)))), 1.0);\n    float _3024 = dot(_2926, _3020);\n    float _3027 = _2936.y;\n    if (_3024 < _3027)\n    {\n        return 1.0;\n    }\n    vec2 _3042 = vec2(dot(fa_light_texel(param_4), _3020), dot(fa_light_texel(param_5), _3020)) / vec2(_3024);\n    float _3044 = _3042.x;\n    bool _3047 = _3044 < _2931.x;\n    bool _3056;\n    if (!_3047)\n    {\n        _3056 = _3044 > _2931.z;\n    }\n    else\n    {\n        _3056 = _3047;\n    }\n    bool _3065;\n    if (!_3056)\n    {\n        _3065 = _3042.y < _2931.y;\n    }\n    else\n    {\n        _3065 = _3056;\n    }\n    bool _3074;\n    if (!_3065)\n    {\n        _3074 = _3042.y > _2931.w;\n    }\n    else\n    {\n        _3074 = _3065;\n    }\n    if (_3074)\n    {\n        return 1.0;\n    }\n    float _3080 = _2868.x;\n    float _3082;\n    if (_3080 > 0.0)\n    {\n        _3082 = _3080;\n    }\n    else\n    {\n        _3082 = 1.5 * _2948;\n    }\n    vec2 param_9 = _3042;\n    vec4 param_10 = _2931;\n    float param_11 = _3024 - (_3082 * (1.0 + (0.5 * _2995)));\n    float param_12 = _2948;\n    float param_13 = 1.0;\n    float param_14 = _2936.z * 0.25;\n    float param_15 = (_2948 * min(_2995, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3027, _2936.z);\n    int param_17 = int(_2863.z + 0.5);\n    float param_18 = _2863.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3642 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3648;\n    if (_3642)\n    {\n        _3648 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3648 = _3642;\n    }\n    bool _3654;\n    if (_3648)\n    {\n        _3654 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3654 = _3648;\n    }\n    if (_3654)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3666 = fa_light_texel(param);\n        float _3667 = _3666.z;\n        if (_3667 > 0.5)\n        {\n            traced = true;\n            float _3680 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3686 = ((0.00200000009499490261077880859375 * _3680) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3692 = vec4(world, 1.0);\n            float _3697 = dot(fa_mesh_fs_params[28], _3692);\n            if (_3697 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3714 = vec2(dot(fa_mesh_fs_params[26], _3692), dot(fa_mesh_fs_params[27], _3692)) / vec2(_3697);\n                float _3719 = (_3714.x * 0.5) + 0.5;\n                float _3723;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3723 = (_3714.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3723 = 0.5 - (_3714.y * 0.5);\n                }\n                bool _3739 = _3719 >= 0.0;\n                bool _3745;\n                if (_3739)\n                {\n                    _3745 = _3719 < 1.0;\n                }\n                else\n                {\n                    _3745 = _3739;\n                }\n                bool _3751;\n                if (_3745)\n                {\n                    _3751 = _3723 >= 0.0;\n                }\n                else\n                {\n                    _3751 = _3745;\n                }\n                bool _3757;\n                if (_3751)\n                {\n                    _3757 = _3723 < 1.0;\n                }\n                else\n                {\n                    _3757 = _3751;\n                }\n                if (_3757)\n                {\n                    ivec2 _3764 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3775 = clamp(ivec2(vec2(_3719, _3723) * fa_mesh_fs_params[24].zw), ivec2(0), _3764 - ivec2(1));\n                    float _3779;\n                    if (_3667 < 1.5)\n                    {\n                        _3779 = 1.0;\n                    }\n                    else\n                    {\n                        _3779 = (_3667 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3794 = texelFetch(fa_screen_tex_fa_shadow_smp, _3775, 0);\n                    bool _3797 = _3794.w > 0.5;\n                    bool _3807;\n                    if (_3797)\n                    {\n                        _3807 = abs(_3680 - _3794.x) <= _3686;\n                    }\n                    else\n                    {\n                        _3807 = _3797;\n                    }\n                    if (_3807)\n                    {\n                        best = mod(floor(_3794.z / _3779), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3775 + ivec2(-1);\n                        ivec2 param_2 = _3764;\n                        float param_3 = _3680;\n                        float param_4 = _3686;\n                        float param_5 = _3779;\n                        float param_6 = best;\n                        float _3833 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3833;\n                        ivec2 param_7 = _3775 + ivec2(0, -1);\n                        ivec2 param_8 = _3764;\n                        float param_9 = _3680;\n                        float param_10 = _3686;\n                        float param_11 = _3779;\n                        float param_12 = _3833;\n                        float _3848 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3848;\n                        ivec2 param_13 = _3775 + ivec2(1, -1);\n                        ivec2 param_14 = _3764;\n                        float param_15 = _3680;\n                        float param_16 = _3686;\n                        float param_17 = _3779;\n                        float param_18 = _3848;\n                        float _3863 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3863;\n                        ivec2 param_19 = _3775 + ivec2(-1, 0);\n                        ivec2 param_20 = _3764;\n                        float param_21 = _3680;\n                        float param_22 = _3686;\n                        float param_23 = _3779;\n                        float param_24 = _3863;\n                        float _3878 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3878;\n                        ivec2 param_25 = _3775 + ivec2(1, 0);\n                        ivec2 param_26 = _3764;\n                        float param_27 = _3680;\n                        float param_28 = _3686;\n                        float param_29 = _3779;\n                        float param_30 = _3878;\n                        float _3893 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3893;\n                        ivec2 param_31 = _3775 + ivec2(-1, 1);\n                        ivec2 param_32 = _3764;\n                        float param_33 = _3680;\n                        float param_34 = _3686;\n                        float param_35 = _3779;\n                        float param_36 = _3893;\n                        float _3908 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3908;\n                        ivec2 param_37 = _3775 + ivec2(0, 1);\n                        ivec2 param_38 = _3764;\n                        float param_39 = _3680;\n                        float param_40 = _3686;\n                        float param_41 = _3779;\n                        float param_42 = _3908;\n                        float _3923 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3923;\n                        ivec2 param_43 = _3775 + ivec2(1);\n                        ivec2 param_44 = _3764;\n                        float param_45 = _3680;\n                        float param_46 = _3686;\n                        float param_47 = _3779;\n                        float param_48 = _3923;\n                        float _3938 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3938;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3941 = !traced;\n    bool _3948;\n    if (!_3941)\n    {\n        _3948 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3948 = _3941;\n    }\n    if (_3948)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6088 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6095;\n    if (!_6088)\n    {\n        _6095 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6095 = _6088;\n    }\n    if (_6095)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6108 = fa_light_texel(param);\n    float _6109 = _6108.y;\n    float len = _6109;\n    if (_6109 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6121 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6130 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6121);\n    if (_6130 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6136 = len;\n    float _6139 = min(_6136, 0.89999997615814208984375 * dist);\n    len = _6139;\n    float _6144 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6121);\n    float _6149 = _6144 + (0.5 * _6139);\n    vec3 _6155 = world + (gn * _6144);\n    float _6157 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6218;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6172 = (float(k) + _6157) * 0.083333335816860198974609375;\n        vec3 _6180 = _6155 + (l * (_6172 * len));\n        vec4 _6186 = vec4(_6180, 1.0);\n        float _6191 = dot(fa_mesh_fs_params[28], _6186);\n        if (_6191 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6209 = vec2(dot(fa_mesh_fs_params[26], _6186), dot(fa_mesh_fs_params[27], _6186)) / vec2(_6191);\n        float _6213 = _6209.x * 0.5;\n        float _6214 = _6213 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6218 = (_6209.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6218 = 0.5 - (_6209.y * 0.5);\n        }\n        bool _6234 = _6214 < 0.0;\n        bool _6241;\n        if (!_6234)\n        {\n            _6241 = _6214 >= 1.0;\n        }\n        else\n        {\n            _6241 = _6234;\n        }\n        bool _6248;\n        if (!_6241)\n        {\n            _6248 = _6218 < 0.0;\n        }\n        else\n        {\n            _6248 = _6241;\n        }\n        bool _6255;\n        if (!_6248)\n        {\n            _6255 = _6218 >= 1.0;\n        }\n        else\n        {\n            _6255 = _6248;\n        }\n        if (_6255)\n        {\n            break;\n        }\n        vec4 _6279 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6214, _6218) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6279.w < 0.5)\n        {\n            continue;\n        }\n        float _6297 = (dot(fa_mesh_fs_params[29].xyz, _6180) + fa_mesh_fs_params[29].w) - _6279.x;\n        if ((_6297 > _6144) && (_6297 < _6149))\n        {\n            occ = max(occ, (1.0 - (_6172 * _6172)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6214, 0.5 - _6213), min(_6218, 1.0 - _6218))));\n        }\n    }\n    return 1.0 - (occ * _6130);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6959 = fa_baked_keep(param);\n    if (_6959 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6985 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10494 = _6985.color;\n    float _10495 = _6985.attenuation;\n    float _10496 = _6985.shadow;\n    bool _6988 = _6985.type == 0;\n    if (_6988 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6985.direction;\n        float _6999 = fa_shadow_factor(param_5, param_6);\n        _10496 = _6999;\n        _10494 *= _6999;\n    }\n    else\n    {\n        bool _7010 = _6985.type != 0;\n        bool _7016;\n        if (_7010)\n        {\n            _7016 = _10495 > 0.0;\n        }\n        else\n        {\n            _7016 = _7010;\n        }\n        if (_7016)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6985.direction;\n            float _7035 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10496 = _7035;\n            _10494 *= _7035;\n        }\n    }\n    bool _7045 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7051;\n    if (_7045)\n    {\n        _7051 = _10495 > 0.0;\n    }\n    else\n    {\n        _7051 = _7045;\n    }\n    if (_7051)\n    {\n        float _7058;\n        if (_6988)\n        {\n            _7058 = 1000000000.0;\n        }\n        else\n        {\n            _7058 = _6985._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6985.direction;\n        float param_18 = _7058;\n        float _7076 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10496 *= _7076;\n        _10494 *= _7076;\n    }\n    float _7089 = _10495;\n    float _7090 = _7089 * _6959;\n    _10495 = _7090;\n    vec3 _7094 = _10494;\n    vec3 _7095 = _7094 * _6959;\n    _10494 = _7095;\n    return LightSample(_6985.direction, _7095, _7090, _10496, _6985._distance, _6985.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7129 = v - (n * dot(v, n));\n    vec3 t = _7129;\n    float _7133 = dot(_7129, _7129);\n    float l2 = _7133;\n    if (_7133 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7143;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7143 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7143 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7143;\n        l2 = dot(_7143, _7143);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7530;\n    if ((j == 0) || (j == 7))\n    {\n        _7530 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7540;\n        if ((j == 3) || (j == 4))\n        {\n            _7540 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7540 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7530 = _7540;\n    }\n    float _7561;\n    if ((j == 1) || (j == 2))\n    {\n        _7561 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7570;\n        if ((j == 5) || (j == 6))\n        {\n            _7570 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7570 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7561 = _7570;\n    }\n    return (pc + (ex * _7530)) + (ey * _7561);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7178 = dot(a, a);\n    float _7182 = dot(b, b);\n    if ((_7178 < 1.0000000195414813782625560981111e-24) || (_7182 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7196 = a * inversesqrt(_7178);\n    vec3 _7201 = b * inversesqrt(_7182);\n    float _7205 = dot(_7196, _7201);\n    float _7208 = abs(_7205);\n    float g = (((((((((((0.0416471660137176513671875 * _7208) - 0.1924748718738555908203125) * _7208) + 0.4179156124591827392578125) * _7208) - 0.616057217121124267578125) * _7208) + 0.777722418308258056640625) * _7208) - 0.999542415142059326171875) * _7208) + 1.570791721343994140625;\n    if (_7205 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7205 * _7205), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7196, _7201) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7265 = a.z > 0.0;\n    bool _7269 = b.z > 0.0;\n    if (_7265 && _7269)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7265 != _7269)\n        {\n            vec3 _7304 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7304.z = 0.0;\n            if (_7265)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7304;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7304;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7304;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7304;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7353 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7379 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7405 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7431 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7353;\n    vec3 param_1 = _7379;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7379;\n    vec3 param_7 = _7405;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7405;\n    vec3 param_13 = _7431;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7431;\n    vec3 param_19 = _7353;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7599 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7617;\n    for (int k = 0; k < (2 * _7599); k++)\n    {\n        bool _7614 = k >= _7599;\n        if (_7614)\n        {\n            _7617 = k - _7599;\n        }\n        else\n        {\n            _7617 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7599 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7663 = 2 * _7617;\n            int param_4 = _7663 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7663 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7663 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7700 = bvec4(_7614);\n        vec4 param_16 = vec4(_7700.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7700.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7700.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7700.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7711 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7614)\n        {\n            vec2 _10764 = sum;\n            _10764.y = _10764.y + _7711;\n            sum = _10764;\n        }\n        else\n        {\n            vec2 _10767 = sum;\n            _10767.x = _10767.x + _7711;\n            sum = _10767;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7735 = fa_light_base(param);\n    int param_1 = _7735;\n    int param_2 = _7735 + 1;\n    int param_3 = _7735 + 2;\n    int param_4 = _7735 + 4;\n    vec4 _7757 = fa_light_texel(param_4);\n    int param_5 = _7735 + 5;\n    vec4 _7762 = fa_light_texel(param_5);\n    int param_6 = _7735 + 6;\n    vec4 _7767 = fa_light_texel(param_6);\n    float _7768 = _7767.w;\n    vec3 _7773 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7775 = _7768 < 1.5;\n    bool _7782;\n    if (_7775)\n    {\n        _7782 = dot(normalize(fa_light_texel(param_3).xyz), _7773) >= 0.0;\n    }\n    else\n    {\n        _7782 = _7775;\n    }\n    if (_7782)\n    {\n        return vec3(0.0);\n    }\n    bool _7791 = (_7768 > 0.5) && _7775;\n    float _7795 = _7791 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7798 = _7757.xyz;\n    float _7800 = _7757.w;\n    vec3 _7806 = _7762.xyz;\n    float _7808 = _7762.w;\n    vec3 up = _7806 * (_7808 * _7795);\n    float _7814;\n    if (_7791)\n    {\n        _7814 = (3.1415927410125732421875 * _7800) * _7800;\n    }\n    else\n    {\n        _7814 = (4.0 * _7800) * _7808;\n    }\n    if (_7768 > 1.5)\n    {\n        vec3 _7840 = cross(_7798, -_7773);\n        vec3 perp = _7840;\n        float _7844 = dot(_7840, _7840);\n        vec3 _7847;\n        if (_7844 > 1.0000000133514319600180897396058e-10)\n        {\n            _7847 = perp * inversesqrt(_7844);\n        }\n        else\n        {\n            _7847 = _7806;\n        }\n        perp = _7847;\n        up = _7847 * _7808;\n    }\n    float _7868 = max(_7814, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7878 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7878;\n    vec3 param_10 = n;\n    vec3 param_11 = _7773;\n    vec3 param_12 = _7878;\n    vec3 param_13 = n;\n    vec3 param_14 = _7798 * (_7800 * _7795);\n    vec3 param_15 = _7878;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7909 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7909;\n    vec2 param_21 = _7909 + vec2(64.0, 0.0);\n    vec4 _7919 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7768;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7931 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7931.x) + (((f0 * _7919.x) + ((vec3(f90) - f0) * _7919.y)) * _7931.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7773, _7773)) + _7868) / _7868) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5699 = 1.0 / alpha;\n    return ((2.0 + _5699) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5699)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5734 = max(dot(L.nc, l), 0.0);\n    float _5740 = max(dot(L.nc, h), 0.0);\n    float _5749 = ((_5740 * _5740) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5749) * _5749)) * (0.5 / max(mix((2.0 * _5734) * L.coat_ndv, _5734 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5734)) * _5734;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7968;\n    if (L.sheen_on)\n    {\n        _7968 = L.sheen_scale;\n    }\n    else\n    {\n        _7968 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7968);\n    vec3 _7981 = normalize(l + v);\n    int param = li;\n    vec3 _7992 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8001 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7981), 0.0);\n        float param_3 = _8001;\n        float param_4 = ndv;\n        result += ((L.sheen * _7992) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8001)) * _8001) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7981;\n        float param_8 = max(dot(v, _7981), 0.0);\n        result += (_7992 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5602 = tdh / at;\n    float _5606 = bdh / ab;\n    float _5618 = ((_5602 * _5602) + (_5606 * _5606)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5618) * _5618);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5802 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5806 = max(_5802 * 0.25, 1.0);\n    float _5828 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5832 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5828) * pow(sqrt(max(1.0 - (_5828 * _5828), 0.0)), _5802)) * (_5802 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5832) * pow(sqrt(max(1.0 - (_5832 * _5832), 0.0)), _5806)) * (_5806 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5879 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5892 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5958 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5958) * _5958);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5892 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5879);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5892;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5892 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5879, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5879));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4864 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4867 = _4864.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4867 * _4867, exp2((-9.27999973297119140625) * ndv)) * _4867) + _4864.y)) + _4864.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4307 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4314 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4321 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4327 = dot(bx.xyz, d);\n    float _4331 = dot(by.xyz, d);\n    float _4335 = dot(bz.xyz, d);\n    float _4341;\n    if (_4327 > 9.9999999747524270787835121154785e-07)\n    {\n        _4341 = (1.0 - _4307) / _4327;\n    }\n    else\n    {\n        float _4355;\n        if (_4327 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4355 = ((-1.0) - _4307) / _4327;\n        }\n        else\n        {\n            _4355 = 1000000015047466219876688855040.0;\n        }\n        _4341 = _4355;\n    }\n    float tx = _4341;\n    float _4372;\n    if (_4331 > 9.9999999747524270787835121154785e-07)\n    {\n        _4372 = (1.0 - _4314) / _4331;\n    }\n    else\n    {\n        float _4385;\n        if (_4331 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4385 = ((-1.0) - _4314) / _4331;\n        }\n        else\n        {\n            _4385 = 1000000015047466219876688855040.0;\n        }\n        _4372 = _4385;\n    }\n    float ty = _4372;\n    float _4401;\n    if (_4335 > 9.9999999747524270787835121154785e-07)\n    {\n        _4401 = (1.0 - _4321) / _4335;\n    }\n    else\n    {\n        float _4414;\n        if (_4335 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4414 = ((-1.0) - _4321) / _4335;\n        }\n        else\n        {\n            _4414 = 1000000015047466219876688855040.0;\n        }\n        _4401 = _4414;\n    }\n    float _4426 = tx;\n    float _4429 = (_4426 > 0.0) ? _4426 : 1000000015047466219876688855040.0;\n    tx = _4429;\n    float _4430 = ty;\n    float _4433 = (_4430 > 0.0) ? _4430 : 1000000015047466219876688855040.0;\n    ty = _4433;\n    float _4443 = min(_4429, min(_4433, (_4401 > 0.0) ? _4401 : 1000000015047466219876688855040.0));\n    if (_4443 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4459 = (fa_world_pos + (d * _4443)) - posw.xyz;\n    vec3 _4464;\n    if (dot(_4459, _4459) > 1.0000000133514319600180897396058e-10)\n    {\n        _4464 = normalize(_4459);\n    }\n    else\n    {\n        _4464 = d;\n    }\n    return _4464;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4139;\n    if (lv == 0)\n    {\n        _4139 = 0.0;\n    }\n    else\n    {\n        _4139 = res + 2.0;\n    }\n    float _4149;\n    if (lv == 0)\n    {\n        _4149 = 0.0;\n    }\n    else\n    {\n        _4149 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4139, _4149)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4195;\n    if (res > 64.5)\n    {\n        _4195 = 5.0;\n    }\n    else\n    {\n        _4195 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4210 = clamp(rough, 0.0, 1.0) * (_4195 - 1.0);\n    int _4217 = int(min(floor(_4210), _4195 - 2.0));\n    float _4222 = _4210 - float(_4217);\n    vec3 param = d;\n    vec2 _4226 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4217;\n    vec2 param_4 = _4226;\n    vec3 _4236 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4222 < 0.00200000009499490261077880859375)\n    {\n        return _4236;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4217 + 1;\n    vec2 param_8 = _4226;\n    return mix(_4236, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4222));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4482 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4486 = _4482 > 0.0005000000237487256526947021484375;\n    bool _4493;\n    if (_4486)\n    {\n        _4493 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4493 = _4486;\n    }\n    if (_4493)\n    {\n        float _4499 = rough * rough;\n        float _4530 = 0.60000002384185791015625 * _4499;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4499)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4530, 0.0500000007450580596923828125 + _4530, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4499 * 0.60000002384185791015625)) * _4482;\n    }\n    vec4 _4594;\n    vec4 _4615;\n    vec4 _4629;\n    vec4 _4643;\n    vec4 _4657;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4482;\n        bool _4584;\n        if (_4486)\n        {\n            _4584 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4584 = _4486;\n        }\n        bool run = _4584;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4594 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4594 = fa_mesh_fs_params[47];\n            }\n            origin = _4594.xy;\n            res = _4594.z;\n            wgt = _4594.w;\n            run = _4594.w > 0.0;\n            if (t == 1)\n            {\n                _4615 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4615 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4629 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4629 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4643 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4643 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4657 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4657 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4615;\n                vec4 param_2 = _4629;\n                vec4 param_3 = _4643;\n                vec4 param_4 = _4657;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5422 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5422, _5422) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5422), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5450;\n            if (L.aniso >= 0.0)\n            {\n                _5450 = L.b;\n            }\n            else\n            {\n                _5450 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5450, v), _5450), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5481 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5481.x) + (vec3(L.f90) * _5481.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5551 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5551.x) + _5551.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6401 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6405 = fa_xm_origin(param_1);\n    vec2 _6411 = (uv * _6401) - vec2(0.5);\n    vec2 _6414 = fract(_6411);\n    vec2 _6417 = floor(_6411);\n    vec2 param_2 = _6401;\n    vec2 param_3 = _6405;\n    vec2 param_4 = _6417;\n    vec2 param_5 = _6401;\n    vec2 param_6 = _6405;\n    vec2 param_7 = _6417 + vec2(1.0, 0.0);\n    vec2 param_8 = _6401;\n    vec2 param_9 = _6405;\n    vec2 param_10 = _6417 + vec2(0.0, 1.0);\n    vec2 param_11 = _6401;\n    vec2 param_12 = _6405;\n    vec2 param_13 = _6417 + vec2(1.0);\n    vec3 _6459 = vec3(_6414.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6459), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6459), vec3(_6414.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6478 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6482 = clamp(lod, 0.0, _6478);\n    int _6486 = int(floor(_6482));\n    int param = _6486;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6496 = float(_6486);\n    float _6497 = _6482 - _6496;\n    bool _6499 = _6497 > 0.001000000047497451305389404296875;\n    bool _6506;\n    if (_6499)\n    {\n        _6506 = _6496 < _6478;\n    }\n    else\n    {\n        _6506 = _6499;\n    }\n    if (_6506)\n    {\n        int param_2 = _6486 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6497));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6532 = fa_env_brdf(param, param_1);\n    vec3 _6556 = ((vec3(1.0) - clamp((f0 * _6532.x) + (vec3(f90) * _6532.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6556;\n    float _6562 = max(s.thickness, 0.0);\n    bool _6567 = _6562 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6567)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6562);\n    }\n    bool _6592 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6598;\n    if (_6592)\n    {\n        _6598 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6598 = _6592;\n    }\n    bool _6605;\n    if (!_6598)\n    {\n        _6605 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6605 = _6598;\n    }\n    if (_6605)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6620 = vec4(fa_world_pos, 1.0);\n    float _6625 = dot(fa_mesh_fs_params[28], _6620);\n    vec2 uv0 = vec2(0.5);\n    if (_6625 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6643 = vec2(dot(fa_mesh_fs_params[26], _6620), dot(fa_mesh_fs_params[27], _6620)) / vec2(_6625);\n        float _6651;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6651 = (_6643.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6651 = 0.5 - (_6643.y * 0.5);\n        }\n        uv0 = vec2((_6643.x * 0.5) + 0.5, _6651);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6672 = fa_xm_size(param_2);\n        vec2 _6680 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6672);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6680), 0).w > 0.5)\n        {\n            int _6700 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6723 = abs(dx) > _6700;\n                    bool _6731;\n                    if (!_6723)\n                    {\n                        _6731 = abs(dy) > _6700;\n                    }\n                    else\n                    {\n                        _6731 = _6723;\n                    }\n                    if (_6731)\n                    {\n                        continue;\n                    }\n                    vec4 _6752 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6680 + vec2(float(dx), float(dy)), vec2(0.0), _6672 - vec2(1.0))), 0);\n                    if (_6752.w > 0.5)\n                    {\n                        acc += _6752.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6556 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6567)\n    {\n        vec4 _6800 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6562), 1.0);\n        float _6805 = dot(fa_mesh_fs_params[28], _6800);\n        uv = vec2(0.5);\n        if (_6805 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6822 = vec2(dot(fa_mesh_fs_params[26], _6800), dot(fa_mesh_fs_params[27], _6800)) / vec2(_6805);\n            float _6830;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6830 = (_6822.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6830 = 0.5 - (_6822.y * 0.5);\n            }\n            uv = vec2((_6822.x * 0.5) + 0.5, _6830);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3336 = int(fa_shadows[25].x + 0.5);\n    float _3346 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3351 = _3336 > 0;\n    bool _3360;\n    if (_3351)\n    {\n        int param = _3336 - 1;\n        _3360 = _3346 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3360 = _3351;\n    }\n    if (_3360)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3366 = _3336 > 1;\n        bool _3373;\n        if (_3366)\n        {\n            _3373 = _3346 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3373 = _3366;\n        }\n        if (_3373)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3379 = _3336 > 2;\n        bool _3386;\n        if (_3379)\n        {\n            _3386 = _3346 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3386 = _3379;\n        }\n        if (_3386)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3392 = _3336 > 3;\n        bool _3399;\n        if (_3392)\n        {\n            _3399 = _3346 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3399 = _3392;\n        }\n        if (_3399)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8148 = ivec2(frag) & ivec2(3);\n    int _8151 = _8148.x;\n    int _8154 = _8148.y;\n    int _8155 = _8154 & 1;\n    int _8168 = _8154 >> 1;\n    return (float((4 * ((2 * ((_8151 & 1) ^ _8155)) + _8155)) + ((2 * ((_8151 >> 1) ^ _8168)) + _8168)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8191 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8191)\n    {\n        vec3 param = c;\n        vec3 _8196 = fa_linear_to_srgb(param);\n        c = _8196;\n    }\n    float _8201 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8206;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8206 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8206 = 0.5;\n    }\n    c = floor((c * _8201) + vec3(_8206)) / vec3(_8201);\n    if (_8191)\n    {\n        vec3 param_2 = c;\n        vec3 _8232 = fa_srgb_to_linear(param_2);\n        c = _8232;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10068 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10068 = -_10068;\n    }\n    vec2 param = fa_uv;\n    vec2 _9344 = fa_retro_uv(param);\n    vec3 _9354 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n    Surface _9362 = fa_standard_surface(param_2);\n    vec3 _10099 = _9362.albedo;\n    float _10100 = _9362.alpha;\n    vec3 _10101 = _9362.normal;\n    float _10102 = _9362.metallic;\n    float _10103 = _9362.roughness;\n    float _10104 = _9362.occlusion;\n    vec3 _10105 = _9362.emission;\n    float _10106 = _9362.clearcoat;\n    float _10107 = _9362.clearcoat_roughness;\n    vec3 _10108 = _9362.sheen_color;\n    float _10109 = _9362.sheen_roughness;\n    float _10110 = _9362.anisotropy;\n    float _10111 = _9362.anisotropy_rotation;\n    float _10112 = _9362.specular;\n    float _10113 = _9362.ior;\n    vec3 _10114 = _9362.specular_color;\n    float _10115 = _9362.transmission;\n    float _10116 = _9362.thickness;\n    vec3 _10117 = _9362.attenuation_color;\n    float _10118 = _9362.attenuation_distance;\n    float _10119 = _9362.hair;\n    float _10120 = _9362.hair_shift;\n    float _10121 = _9362.hair_secondary_shift;\n    vec3 _10122 = _9362.hair_secondary_color;\n    float _10123 = _9362.hair_wrap;\n    vec2 _10124 = _9362.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n    Surface param_4 = _9362;\n    surface(param_3, param_4);\n    _10099 = param_4.albedo;\n    _10100 = param_4.alpha;\n    _10101 = param_4.normal;\n    _10102 = param_4.metallic;\n    _10103 = param_4.roughness;\n    _10104 = param_4.occlusion;\n    _10105 = param_4.emission;\n    _10106 = param_4.clearcoat;\n    _10107 = param_4.clearcoat_roughness;\n    _10108 = param_4.sheen_color;\n    _10109 = param_4.sheen_roughness;\n    _10110 = param_4.anisotropy;\n    _10111 = param_4.anisotropy_rotation;\n    _10112 = param_4.specular;\n    _10113 = param_4.ior;\n    _10114 = param_4.specular_color;\n    _10115 = param_4.transmission;\n    _10116 = param_4.thickness;\n    _10117 = param_4.attenuation_color;\n    _10118 = param_4.attenuation_distance;\n    _10119 = param_4.hair;\n    _10120 = param_4.hair_shift;\n    _10121 = param_4.hair_secondary_shift;\n    _10122 = param_4.hair_secondary_color;\n    _10123 = param_4.hair_wrap;\n    _10124 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10068;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10099 = param_7;\n    _10101 = param_8;\n    float param_9 = _10100;\n    float _9389 = fa_alpha_clip(param_9);\n    _10100 = _9389;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10099;\n    }\n    else\n    {\n        vec3 _9408 = normalize(_10101);\n        float _9415 = clamp(_10102, 0.0, 1.0);\n        float _9419 = clamp(_10103, 0.0500000007450580596923828125, 1.0);\n        float _9423 = _9419 * _9419;\n        float _9427 = _9423 * _9423;\n        float _9432 = max(dot(_9408, _9354), 9.9999997473787516355514526367188e-05);\n        float _9438 = 1.0 - _9415;\n        float _9439 = clamp(_10115, 0.0, 1.0) * _9438;\n        vec3 _9448 = (_10099 * _9438) * (1.0 - _9439);\n        vec3 _9455 = mix(vec3(0.039999999105930328369140625), _10099, vec3(_9415));\n        vec3 f0 = _9455;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n        Surface param_11 = Surface(_10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107, _10108, _10109, _10110, _10111, _10112, _10113, _10114, _10115, _10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124);\n        vec3 param_12 = _9408;\n        vec3 param_13 = _9354;\n        float param_14 = _9415;\n        float param_15 = _9419;\n        vec3 param_16 = _9455;\n        FaLayers _9471 = fa_layers_setup(param_10, param_11, param_12, param_13, param_14, param_15, param_16);\n        f0 = param_16;\n        vec3 param_17 = _9408;\n        vec3 lit = (fa_indirect_diffuse(param_17) * _9448) * _10104;\n        if (_9471.on)\n        {\n            lit *= _9471.base_scale;\n        }\n        int _9493 = fa_cl_ndir + fa_cl_local;\n        float _9558;\n        for (int ln = 0; ln < _9493; ln++)\n        {\n            int param_18 = ln;\n            int _9506 = fa_cl_light(param_18);\n            int param_19 = _9506;\n            if (fa_baked_keep(param_19) <= 0.0)\n            {\n                continue;\n            }\n            int param_20 = _9506;\n            vec3 param_21 = fa_world_pos;\n            vec3 param_22 = _10068;\n            LightSample _9522 = fa_light_shadowed(param_20, param_21, param_22);\n            float _9530 = max(dot(_9408, _9522.direction), 0.0);\n            float _9536 = _9522.attenuation * _9522.shadow;\n            vec3 _9541 = normalize(_9522.direction + _9354);\n            float _9546 = max(dot(_9408, _9541), 0.0);\n            float _9551 = max(dot(_9354, _9541), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9471.on)\n                {\n                    _9558 = _9471.f90;\n                }\n                else\n                {\n                    _9558 = 1.0;\n                }\n                int param_23 = _9506;\n                vec3 param_24 = fa_world_pos;\n                vec3 param_25 = _9408;\n                vec3 param_26 = _9354;\n                vec3 param_27 = _9448;\n                vec3 param_28 = f0;\n                float param_29 = _9558;\n                float param_30 = _9419;\n                float param_31 = _9432;\n                float param_32 = _9536;\n                vec3 area = fa_area_shade(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32);\n                if (_9471.on)\n                {\n                    FaLayers param_33 = _9471;\n                    vec3 param_34 = area;\n                    int param_35 = _9506;\n                    vec3 param_36 = _9408;\n                    vec3 param_37 = _9354;\n                    vec3 param_38 = _9522.direction;\n                    float param_39 = _9432;\n                    float param_40 = _9536;\n                    area = fa_area_layers(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9471.on)\n                {\n                    FaLayers param_41 = _9471;\n                    vec3 param_42 = _9448;\n                    vec3 param_43 = f0;\n                    vec3 param_44 = _9408;\n                    vec3 param_45 = _9354;\n                    vec3 param_46 = _9522.direction;\n                    vec3 param_47 = _9541;\n                    float param_48 = _9530;\n                    float param_49 = _9432;\n                    float param_50 = _9546;\n                    float param_51 = _9551;\n                    float param_52 = _9423;\n                    float param_53 = _9427;\n                    int param_54 = _9506;\n                    lit += (fa_layers_light(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53) * ((fa_light_rgb(param_54) * fa_light_tint) * _9536));\n                }\n                else\n                {\n                    float _9660 = ((_9546 * _9546) * (_9427 - 1.0)) + 1.0;\n                    int param_55 = _9506;\n                    lit += (((_9448 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9551, 5.0))) * (((_9427 / ((3.1415927410125732421875 * _9660) * _9660)) * (0.5 / max(mix((2.0 * _9530) * _9432, _9530 + _9432, _9423), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9530))) * (fa_light_rgb(param_55) * fa_light_tint)) * (_9530 * _9536));\n                }\n            }\n        }\n        FaLayers param_56 = _9471;\n        vec3 param_57 = _9408;\n        vec3 param_58 = _9354;\n        vec3 param_59 = f0;\n        float param_60 = _9419;\n        float param_61 = _10104;\n        lit += fa_layers_ibl(param_56, param_57, param_58, param_59, param_60, param_61);\n        if (_9439 > 0.0)\n        {\n            float _9739;\n            if (_9471.on)\n            {\n                _9739 = _9471.f90;\n            }\n            else\n            {\n                _9739 = 1.0;\n            }\n            float _9747;\n            if (_9471.on)\n            {\n                _9747 = _9471.base_scale;\n            }\n            else\n            {\n                _9747 = 1.0;\n            }\n            Surface param_62 = Surface(_10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107, _10108, _10109, _10110, _10111, _10112, _10113, _10114, _10115, _10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124);\n            vec3 param_63 = _9408;\n            vec3 param_64 = _9354;\n            float param_65 = _9419;\n            vec3 param_66 = f0;\n            float param_67 = _9739;\n            float param_68 = _9747;\n            float param_69 = _9439;\n            float param_70 = fa_tr_blend;\n            vec3 _9771 = fa_transmitted(param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70);\n            fa_tr_blend = param_70;\n            lit += _9771;\n        }\n        result = lit;\n    }\n    vec3 _9778 = result;\n    vec3 _9779 = _9778 + _10105;\n    result = _9779;\n    vec3 param_71 = _9779;\n    vec3 param_72 = fa_world_pos;\n    result = fa_shadow_debug(param_71, param_72);\n    bool _9788 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9795;\n    if (!_9788)\n    {\n        _9795 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9795 = _9788;\n    }\n    if (_9795)\n    {\n        vec3 _9804 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9810 = dot(_9804, fa_mesh_fs_params[9].xyz);\n        bool _9814 = fa_mesh_fs_params[9].w > 0.5;\n        float _9815;\n        if (_9814)\n        {\n            _9815 = _9810;\n        }\n        else\n        {\n            _9815 = length(_9804);\n        }\n        float _9827 = _9815 - fa_mesh_fs_params[8].x;\n        if (_9827 > 0.0)\n        {\n            float _9836 = fa_mesh_fs_params[7].w * _9827;\n            float tau = _9836 * _9836;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9852;\n                if (_9814)\n                {\n                    _9852 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9810);\n                }\n                else\n                {\n                    _9852 = fa_mesh_fs_params[0].y;\n                }\n                float _9873 = mix(_9852, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9815, 0.0, 1.0));\n                float _9877 = fa_world_pos.y - _9873;\n                float _9882 = _9873 - fa_mesh_fs_params[8].z;\n                float _9887 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9890 = _9882 <= 0.0;\n                bool _9891 = !_9890;\n                bool _9897;\n                if (_9891)\n                {\n                    _9897 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9897 = _9890;\n                }\n                float _9898;\n                if (_9897)\n                {\n                    _9898 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9898 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9882, 80.0));\n                }\n                bool _9925;\n                if (_9891)\n                {\n                    _9925 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9925 = _9890;\n                }\n                float _9926;\n                if (_9925)\n                {\n                    _9926 = fa_mesh_fs_params[8].y * _9882;\n                }\n                else\n                {\n                    _9926 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9882, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9951 = _9887 <= 0.0;\n                bool _9958;\n                if (!_9951)\n                {\n                    _9958 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9958 = _9951;\n                }\n                float _9959;\n                if (_9958)\n                {\n                    _9959 = fa_mesh_fs_params[8].y * _9887;\n                }\n                else\n                {\n                    _9959 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9887, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9986;\n                if (abs(_9877) < 0.001000000047497451305389404296875)\n                {\n                    _9986 = _9898;\n                }\n                else\n                {\n                    _9986 = (_9959 - _9926) / _9877;\n                }\n                tau += (_9827 * max(_9986, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9815 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10039 = 1.0 - fa_tr_blend;\n        result /= vec3(_10039);\n        _10100 *= _10039;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_73 = result;\n        vec3 _10056 = fa_retro_depth(param_73);\n        result = _10056;\n    }\n    fa_frag_color = vec4(result, _10100);\n}\n\n",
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
            "inst_name": "_645",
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
            "inst_name": "_2377",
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
            "inst_name": "_8070",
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
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _408 = int(fa_skin[0].y);\n    if (_408 < 0)\n    {\n        return;\n    }\n    int param = _408;\n    vec4 _417 = fa_pal_texel(param);\n    int _423 = min(int(_417.x), 64);\n    int _427 = int(_417.y);\n    int _432 = max(int(_417.z), 1);\n    int _436 = int(_417.w);\n    int _439 = _436 & 1;\n    int _440 = 1 + _439;\n    int _444 = _440 + ((_436 >> 1) & 1);\n    if (gl_VertexID >= _427)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _484;\n    for (int i = 0; i < _423; i++)\n    {\n        int param_1 = (_408 + 1) + (i >> 1);\n        vec4 _479 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _484 = _479.xy;\n        }\n        else\n        {\n            _484 = _479.zw;\n        }\n        int _502 = ((int(_484.x) * _427) + gl_VertexID) * _444;\n        int param_2 = _502;\n        int param_3 = _432;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _484.y);\n        if (shading)\n        {\n            if (_439 != 0)\n            {\n                int param_4 = _502 + 1;\n                int param_5 = _432;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _484.y);\n            }\n            if ((_436 & 2) != 0)\n            {\n                int param_6 = _502 + _440;\n                int param_7 = _432;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _484.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _561 = tangent;\n    vec3 _563 = _561.xyz + dt;\n    tangent.x = _563.x;\n    tangent.y = _563.y;\n    tangent.z = _563.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _274 = int(fa_skin[0].x);\n    if (_274 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _309 = _274 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _309;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _309 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _309 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _179 = cross(model[1].xyz, model[2].xyz);\n    float _183 = (dot(model[0].xyz, _179) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_179 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _183, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _183), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _94;\n    if (_86)\n    {\n        _94 = p.w > 0.0;\n    }\n    else\n    {\n        _94 = _86;\n    }\n    if (_94)\n    {\n        vec2 _108 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _109 = p;\n        float _112 = p.w;\n        float _123 = p.w;\n        vec2 _124 = (floor(((_109.xy / vec2(_112)) * _108) + vec2(0.5)) / _108) * _123;\n        p.x = _124.x;\n        p.y = _124.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _136;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _136 = uv * p.w;\n    }\n    else\n    {\n        _136 = uv;\n    }\n    return _136;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _738 = _595.world_pos;\n    fa_world_pos = _738;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_738, 1.0);\n    vec4 _624 = fa_retro_snap(param_6);\n    vec2 param_7 = _595.uv;\n    vec4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _624;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    fa_shade_vertex(param_5, param_6, param_7, param_8, param_9, param_10);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4975[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8132;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8132 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8132 = uv;\n    }\n    return _8132;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1659 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1666;\n    if (!_1659)\n    {\n        _1666 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1666 = _1659;\n    }\n    bool _1674;\n    if (!_1666)\n    {\n        _1674 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1674 = _1666;\n    }\n    bool _1681;\n    if (!_1674)\n    {\n        _1681 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1681 = _1674;\n    }\n    bool _1688;\n    if (!_1681)\n    {\n        _1688 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1688 = _1681;\n    }\n    if (_1688)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1698 = vec4(world_pos, 1.0);\n    float _1704 = dot(fa_mesh_fs_params[16], _1698);\n    if (!(_1704 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1726 = vec2(dot(fa_mesh_fs_params[14], _1698), dot(fa_mesh_fs_params[15], _1698)) / vec2(_1704);\n    int _1730 = int(fa_mesh_fs_params[18].x);\n    int _1734 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1734) + clamp(int(floor(((_1726.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1734 - 1)) * _1730)) + clamp(int(floor(((_1726.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1730 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1810 = fa_cluster_texel(param);\n    return ivec2(int(_1810.x), int(_1810.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6904 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6907 = fwidth(_6904);\n    bool _6910 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6917;\n    if (!_6910)\n    {\n        _6917 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6917 = _6910;\n    }\n    if (_6917)\n    {\n        fa_rt_slope = min(1.5 * _6907, 0.100000001490116119384765625 * _6904);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6933 = fa_cluster_lookup(param);\n    fa_cl_slot = _6933.x;\n    fa_cl_local = _6933.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8116 = fa_linear_to_srgb(param);\n        c = _8116;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8124 = fa_srgb_to_linear(param_1);\n            c = _8124;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _561;\n    if (i.front_facing)\n    {\n        _561 = i.world_normal;\n    }\n    else\n    {\n        _561 = -i.world_normal;\n    }\n    vec3 _585 = normalize(i.world_tangent.xyz - (_561 * dot(_561, i.world_tangent.xyz)));\n    vec3 _612 = normalize(((_585 * m.x) + ((cross(_561, _585) * i.world_tangent.w) * m.y)) + (_561 * m.z));\n    vec3 _615;\n    if (i.front_facing)\n    {\n        _615 = _612;\n    }\n    else\n    {\n        _615 = -_612;\n    }\n    return _615;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8264 = fa_tex_fix(param_2, param_3);\n    vec4 _10787 = base_t;\n    _10787.x = _8264.x;\n    _10787.y = _8264.y;\n    _10787.z = _8264.z;\n    base_t = _10787;\n    vec4 _8278 = (_10787 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10514 = i.world_normal;\n    vec2 _10537 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8313 * 2.0) - vec3(1.0);\n        bool _8320 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8327;\n        if (_8320)\n        {\n            _8327 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8327 = _8320;\n        }\n        if (_8327)\n        {\n            _10537 = m.xy;\n        }\n        else\n        {\n            vec3 _8336 = m;\n            vec2 _8338 = _8336.xy * fa_mesh_fs_params[6].x;\n            vec3 _10795 = _8336;\n            _10795.x = _8338.x;\n            _10795.y = _8338.y;\n            m = _10795;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10795;\n            _10514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8368 = fa_tex_fix(param_12, param_13);\n    vec4 _10798 = mrt;\n    _10798.x = _8368.x;\n    _10798.y = _8368.y;\n    _10798.z = _8368.z;\n    mrt = _10798;\n    vec4 _8398 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8398.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8441 = fa_tex_fix(param_20, param_21);\n    float _10519 = fa_mesh_fs_params[20].x;\n    float _10520 = fa_mesh_fs_params[20].y;\n    float _10523 = fa_mesh_fs_params[20].z;\n    float _10522 = fa_mesh_fs_params[21].w;\n    float _10525 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10519 *= _8409.y;\n            _10520 *= _8409.z;\n            _10522 *= _8398.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10523 *= mrt.x;\n            _10525 *= mrt.w;\n        }\n    }\n    return Surface(_8278.xyz, _8278.w, _10514, clamp(fa_mesh_fs_params[5].x * _8368.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8368.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8441), _10519, _10520, fa_mesh_fs_params[21].xyz, _10522, _10523, fa_mesh_fs_params[20].w, _10525, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10537);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1890 = rect.zw - rect.xy;\n    vec2 _1894 = _1890 * atlas;\n    vec2 _1898 = ddx * _1894;\n    vec2 _1902 = ddy * _1894;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1890), clamp(0.5 * log2(max(max(dot(_1898, _1898), dot(_1902, _1902)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1935 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1942;\n    if (!_1935)\n    {\n        _1942 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1942 = _1935;\n    }\n    if (_1942)\n    {\n        return;\n    }\n    vec3 _1948 = dFdx(world_pos);\n    vec3 _1951 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1955 = fa_cluster_texel(param);\n    int _1959 = int(_1955.w);\n    if (_1959 < 1)\n    {\n        return;\n    }\n    int _1969 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1969;\n    vec4 _1973 = fa_light_texel(param_1);\n    vec2 _1976 = _1973.yz;\n    int _1980 = int(_1973.w);\n    int param_2 = _1969 + 1;\n    vec4 _1985 = fa_light_texel(param_2);\n    float _1986 = _1985.x;\n    int _1992 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1996 = int(_1955.z);\n    vec3 _2261;\n    for (int k = 0; k < _1959; k++)\n    {\n        int _2009 = _1996 + k;\n        int param_3 = _1980 + (_2009 >> 2);\n        int _2026 = (_1969 + 2) + (int(fa_light_texel(param_3)[_2009 & 3]) * 7);\n        int param_4 = _2026 + 6;\n        vec4 _2031 = fa_light_texel(param_4);\n        if (((int(_2031.w + 0.5) >> _1992) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2026;\n        vec4 _2046 = fa_light_texel(param_5);\n        int param_6 = _2026 + 1;\n        vec4 _2051 = fa_light_texel(param_6);\n        int param_7 = _2026 + 2;\n        vec4 _2056 = fa_light_texel(param_7);\n        vec3 _2059 = _2046.xyz;\n        float _2064 = dot(_2059, world_pos) + _2046.w;\n        vec3 _2066 = _2051.xyz;\n        float _2071 = dot(_2066, world_pos) + _2051.w;\n        vec3 _2073 = _2056.xyz;\n        float _2078 = dot(_2073, world_pos) + _2056.w;\n        bool _2083 = abs(_2064) > 0.5;\n        bool _2091;\n        if (!_2083)\n        {\n            _2091 = abs(_2071) > 0.5;\n        }\n        else\n        {\n            _2091 = _2083;\n        }\n        bool _2099;\n        if (!_2091)\n        {\n            _2099 = abs(_2078) > 0.5;\n        }\n        else\n        {\n            _2099 = _2091;\n        }\n        if (_2099)\n        {\n            continue;\n        }\n        float _2114 = clamp(dot(geo_normal, normalize(_2073)) * _2031.z, 0.0, 1.0);\n        if (_2114 <= 0.0)\n        {\n            continue;\n        }\n        float _2134 = (clamp((0.5 - abs(_2078)) * 10.0, 0.0, 1.0) * _2114) * _2031.x;\n        vec2 _2142 = vec2(_2064 + 0.5, 0.5 - _2071);\n        vec2 _2152 = vec2(dot(_2059, _1948), dot(_2066, _1948));\n        vec2 _2162 = vec2(dot(_2059, _1951), dot(_2066, _1951));\n        int param_8 = _2026 + 5;\n        vec4 _2167 = fa_light_texel(param_8);\n        int param_9 = _2026 + 3;\n        vec4 _2172 = fa_light_texel(param_9);\n        int param_10 = _2026 + 4;\n        vec4 _2177 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2167.xyz;\n        bool _2187 = _2172.z > _2172.x;\n        if (_2187)\n        {\n            vec4 param_11 = _2172;\n            vec2 param_12 = _2142;\n            vec2 param_13 = _1976;\n            vec2 param_14 = _2152;\n            vec2 param_15 = _2162;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1986 > 0.5) && (_1986 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2213 = fa_dc_to_linear(param_16);\n                vec4 _10614 = tx;\n                _10614.x = _2213.x;\n                _10614.y = _2213.y;\n                _10614.z = _2213.z;\n                tx = _10614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2134 * tex_a) * _2167.w, 0.0, 1.0)));\n        if (_2177.z > _2177.x)\n        {\n            vec4 param_17 = _2177;\n            vec2 param_18 = _2142;\n            vec2 param_19 = _1976;\n            vec2 param_20 = _2152;\n            vec2 param_21 = _2162;\n            vec4 _2257 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1986 > 1.5)\n            {\n                vec3 param_22 = _2257.xyz;\n                vec3 _2267 = fa_dc_to_srgb(param_22);\n                _2261 = _2267;\n            }\n            else\n            {\n                _2261 = _2257.xyz;\n            }\n            vec3 _2276 = (_2261 * 2.0) - vec3(1.0);\n            vec2 _2281 = _2276.xy * _2031.y;\n            vec3 _2303 = (normalize(_2059) * _2281.x) + (normalize(_2066) * _2281.y);\n            vec3 _2306 = normalize(normal);\n            normal = normalize(mix(_2306, normalize((_2306 * max(_2276.z, 0.0500000007450580596923828125)) + (_2303 - (_2306 * dot(_2306, _2303)))), vec3(clamp(_2134 * (_2187 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _655 = fa_dither_noise();\n        bool _658;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _658 = _655 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _658 = _655 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_658)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4900 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4908 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4911 = int(_4900);\n    int _4914 = int(_4908);\n    float _4924 = _4908 - float(_4914);\n    int _4979 = (_4911 * 9) + _4914;\n    int _4999 = ((_4911 + 1) * 9) + _4914;\n    return mix(mix(_4975[_4979], _4975[_4979 + 1], _4924), mix(_4975[_4999], _4975[_4999 + 1], _4924), _4900 - float(_4911));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10423 = false;\n    float _10424 = 1.0;\n    float _10425 = 1.0;\n    float _10426 = 1.0;\n    float _10427 = 0.0;\n    float _10428 = 0.0;\n    float _10429 = 0.0;\n    float _10430 = 0.0;\n    float _10432 = 1.0;\n    bool _10433 = false;\n    vec3 _10434 = vec3(0.0);\n    float _10435 = 1.0;\n    float _10436 = 1.0;\n    float _10437 = 1.0;\n    float _10438 = 0.0;\n    float _10439 = 0.0;\n    vec3 _10440 = vec3(1.0, 0.0, 0.0);\n    vec3 _10441 = vec3(0.0, 0.0, 1.0);\n    float _10442 = 1.0;\n    float _10443 = 1.0;\n    bool _10444 = false;\n    float _10445 = 0.0;\n    vec3 _10446 = vec3(1.0, 0.0, 0.0);\n    float _10447 = 0.0;\n    float _10448 = 0.0;\n    vec3 _10449 = vec3(1.0);\n    float _10450 = 0.0;\n    float _5059 = clamp(s.specular, 0.0, 1.0);\n    float _5063 = clamp(s.ior, 1.0, 3.0);\n    bool _5068 = (_5059 != 1.0) || (_5063 != 1.5);\n    bool _5077;\n    if (!_5068)\n    {\n        _5077 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5077 = _5068;\n    }\n    if (_5077)\n    {\n        float _5085 = (_5063 - 1.0) / (_5063 + 1.0);\n        f0 = mix(min(vec3(_5085 * _5085) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5059, s.albedo, vec3(metallic));\n        _10424 = mix(_5059, 1.0, metallic);\n        _10423 = true;\n    }\n    float _5112 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5112 > 0.0)\n    {\n        float _5120 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10427 = _5112;\n        _10428 = _5120;\n        float _5127 = _5120 * _5120;\n        _10429 = _5127;\n        _10430 = _5127 * _5127;\n        float _5139 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10432 = _5139;\n        _10425 = 1.0 - (_5112 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5139, 0.0, 1.0), 5.0))));\n        _10423 = true;\n    }\n    vec3 _5158 = max(s.sheen_color, vec3(0.0));\n    float _5167 = max(_5158.x, max(_5158.y, _5158.z));\n    if (_5167 > 0.0)\n    {\n        float _5175 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10433 = true;\n        _10434 = _5158;\n        _10435 = _5175;\n        _10436 = _5175 * _5175;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5175;\n        float _5192 = fa_sheen_albedo(param, param_1);\n        _10438 = _5192;\n        _10437 = 1.0 - min(_5167 * _5192, 1.0);\n        _10423 = true;\n    }\n    _10426 = _10425 * _10437;\n    float _5211 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5211 != 0.0)\n    {\n        vec3 _5226 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5226;\n        if (dot(_5226, _5226) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5238 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5238.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5238.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5238.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5242 = t;\n        vec3 _5243 = normalize(_5242);\n        t = _5243;\n        vec3 _5268 = normalize((_5243 * cos(s.anisotropy_rotation)) + ((cross(n, _5243) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10440 = _5268;\n        _10441 = cross(n, _5268);\n        float _5278 = roughness * roughness;\n        float _5284 = mix(_5278, 1.0, _5211 * _5211);\n        bool _5286 = _5211 > 0.0;\n        _10442 = _5286 ? _5284 : _5278;\n        _10443 = _5286 ? _5278 : _5284;\n        _10439 = _5211;\n        _10423 = true;\n    }\n    float _5303 = clamp(s.hair, 0.0, 1.0);\n    if (_5303 > 0.0)\n    {\n        vec3 _5318 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5318;\n        if (dot(_5318, _5318) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5329 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5329.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5329.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5329.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5333 = t_1;\n        vec3 _5334 = normalize(_5333);\n        t_1 = _5334;\n        vec3 _5343 = cross(n, _5334) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10446 = normalize((t_1 * s.hair_flow.x) + (_5343 * s.hair_flow.y));\n        }\n        else\n        {\n            _10446 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5343 * sin(s.anisotropy_rotation)));\n        }\n        _10444 = true;\n        _10445 = _5303;\n        _10447 = clamp(s.hair_shift, -1.0, 1.0);\n        _10448 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10449 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10450 = clamp(s.hair_wrap, 0.0, 1.0) * _5303;\n        _10423 = true;\n    }\n    return FaLayers(_10423, _10424, _10425, _10426, _10427, _10428, _10429, _10430, i.world_normal, _10432, _10433, _10434, _10435, _10436, _10437, _10438, _10439, _10440, _10441, _10442, _10443, _10444, _10445, _10446, _10447, _10448, _10449, _10450);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4067 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4067;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4713 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4718 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4713 > 0.0005000000237487256526947021484375)\n    {\n        if (_4718)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4713;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4713;\n        }\n    }\n    bool _4769 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4769)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4800 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4800)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4718 || _4769) || _4800)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4087 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4090 = _4087.x;\n    float _4092 = _4087.z;\n    vec2 e = vec2(_4090, _4092);\n    if (_4087.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4092)) * ((_4090 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4090)) * ((_4092 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8564 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8569 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8574 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8579 = fa_light_texel(param_3);\n    bool _8582 = _8579.z < 0.5;\n    bool _8590;\n    if (!_8582)\n    {\n        _8590 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8590 = _8582;\n    }\n    if (_8590)\n    {\n        return vec3(0.0);\n    }\n    float _8597 = max(_8564.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8600 = _8569.xyz;\n    vec3 _8604 = _8564.xyz;\n    vec3 _8608 = (fa_world_pos - _8604) / vec3(_8597);\n    vec3 _8617 = min(_8608 + vec3(0.5), (_8600 - vec3(0.5)) - _8608);\n    float _8626 = min(_8617.x, min(_8617.y, _8617.z));\n    if (!(_8626 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8641 = _8600 - vec3(1.0);\n    vec3 _8642 = clamp(_8608, vec3(0.0), _8641);\n    vec3 _8650 = min(floor(_8642), max(_8600 - vec3(2.0), vec3(0.0)));\n    vec3 _8654 = _8642 - _8650;\n    vec3 _8665 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8597));\n    int _8670 = int(_8574.y + 0.5);\n    float _8675 = 0.3257350027561187744140625 * n.y;\n    float _8679 = 0.3257350027561187744140625 * n.z;\n    float _8683 = 0.3257350027561187744140625 * n.x;\n    float _8690 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8697 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8706 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8713 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8726 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8733 = 8 + int(_8579.w);\n    float _8760;\n    float _8773;\n    float _8787;\n    for (int k = 0; k < _8733; k++)\n    {\n        float _8746 = float(k & 1);\n        float _8750 = float((k >> 1) & 1);\n        float _8754 = float((k >> 2) & 1);\n        if (_8746 > 0.5)\n        {\n            _8760 = _8654.x;\n        }\n        else\n        {\n            _8760 = 1.0 - _8654.x;\n        }\n        if (_8750 > 0.5)\n        {\n            _8773 = _8654.y;\n        }\n        else\n        {\n            _8773 = 1.0 - _8654.y;\n        }\n        if (_8754 > 0.5)\n        {\n            _8787 = _8654.z;\n        }\n        else\n        {\n            _8787 = 1.0 - _8654.z;\n        }\n        float _8797 = (_8760 * _8773) * _8787;\n        if (!(_8797 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8810 = min(_8650 + vec3(_8746, _8750, _8754), _8641);\n        int _8830 = int(((_8574.x + _8810.x) + (_8569.x * (_8810.y + (_8569.y * _8810.z)))) + 0.5);\n        vec2 _8845 = vec2(float(_8830 % _8670) * 10.0, 1024.0 + (float(_8830 / _8670) * 11.0));\n        vec2 param_4 = _8845 + vec2(9.5, 10.5);\n        vec4 _8853 = fa_gi_fetch(param_4);\n        bool _8856 = _8853.y < 0.5;\n        bool _8865;\n        if (!_8856)\n        {\n            _8865 = _8853.x > _8579.y;\n        }\n        else\n        {\n            _8865 = _8856;\n        }\n        if (_8865)\n        {\n            continue;\n        }\n        vec3 _8877 = _8665 - (_8604 + (_8810 * _8597));\n        float _8880 = length(_8877);\n        vec3 _8886 = _8877 / vec3(max(_8880, 9.9999997473787516355514526367188e-05));\n        float _8896 = max(9.9999997473787516355514526367188e-05, (dot(-_8886, n) + 1.0) * 0.5);\n        float w = _8797 * (_8896 * _8896);\n        vec3 param_5 = _8886;\n        vec2 param_6 = (_8845 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8915 = fa_gi_fetch(param_6);\n        float _8922 = _8880 / max(_8574.z, 9.9999997473787516355514526367188e-05);\n        float _8925 = _8915.x;\n        if (_8922 > _8925)\n        {\n            float _8938 = max(_8915.y - (_8925 * _8925), 0.0);\n            float _8943 = _8922 - _8925;\n            float _8952 = _8938 / max(_8938 + (_8943 * _8943), 9.9999999600419720025001879548654e-13);\n            w *= ((_8952 * _8952) * _8952);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8845 + vec2(0.5, 10.5);\n        vec2 param_8 = _8845 + vec2(1.5, 10.5);\n        vec2 param_9 = _8845 + vec2(2.5, 10.5);\n        vec2 param_10 = _8845 + vec2(3.5, 10.5);\n        vec2 param_11 = _8845 + vec2(4.5, 10.5);\n        vec2 param_12 = _8845 + vec2(5.5, 10.5);\n        vec2 param_13 = _8845 + vec2(6.5, 10.5);\n        vec2 param_14 = _8845 + vec2(7.5, 10.5);\n        vec2 param_15 = _8845 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8675)) + (fa_gi_fetch(param_9).xyz * _8679)) + (fa_gi_fetch(param_10).xyz * _8683)) + (fa_gi_fetch(param_11).xyz * _8690)) + (fa_gi_fetch(param_12).xyz * _8697)) + (fa_gi_fetch(param_13).xyz * _8706)) + (fa_gi_fetch(param_14).xyz * _8713)) + (fa_gi_fetch(param_15).xyz * _8726)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8626 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9076;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9076 = _8579.x;\n    }\n    else\n    {\n        _9076 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8574.w * _9076);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9100 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9105 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9110 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9110) && (k < 8); k++)\n    {\n        int param = _9105 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9100;\n        vec3 _9135 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9140 = param_3 * left;\n        acc += (_9135 * _9140);\n        left -= _9140;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9169 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9169;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9211 = vec4(fa_world_pos, 1.0);\n        vec2 _9230 = vec2(dot(fa_mesh_fs_params[26], _9211), dot(fa_mesh_fs_params[27], _9211)) / vec2(max(dot(fa_mesh_fs_params[28], _9211), 9.9999997473787516355514526367188e-05));\n        float _9239;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9239 = (_9230.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9239 = 0.5 - (_9230.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9230.x * 0.5) + 0.5, _9239) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6874;\n    if (fa_lm.z > 0.5)\n    {\n        _6874 = 0.0;\n    }\n    else\n    {\n        _6874 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6885 = _6874 < 1.0;\n    bool _6891;\n    if (_6885)\n    {\n        int param = li;\n        _6891 = fa_light_baked(param);\n    }\n    else\n    {\n        _6891 = _6885;\n    }\n    return _6891 ? _6874 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _908 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _921 = (c - (ru * hx)) - p;\n        vec3 _927 = ru * (2.0 * hx);\n        float _933 = max(dot(_927, _927), 9.9999999392252902907785028219223e-09);\n        float _937 = dot(_921, _927);\n        float t = clamp((-_937) / _933, 0.0, 1.0);\n        if (_908)\n        {\n            float _952 = dot(r, _927);\n            float _958 = _933 - (_952 * _952);\n            if (abs(_958) > (9.9999997473787516355514526367188e-06 * _933))\n            {\n                t = clamp(((dot(r, _921) * _952) - _937) / _958, 0.0, 1.0);\n            }\n        }\n        return (p + _921) + (_927 * t);\n    }\n    vec3 q = p;\n    float _990 = dot(r, axis);\n    bool _998;\n    if (_908)\n    {\n        _998 = abs(_990) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _998 = _908;\n    }\n    if (_998)\n    {\n        float _1008 = dot(c - p, axis) / _990;\n        if (_1008 > 0.0)\n        {\n            q = p + (r * _1008);\n        }\n    }\n    vec3 _1021 = q - c;\n    vec2 xy = vec2(dot(_1021, ru), dot(_1021, uu));\n    if (shape > 0.5)\n    {\n        float _1036 = length(xy);\n        if (_1036 > hx)\n        {\n            xy *= (hx / _1036);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _675 = abs(d);\n    float _677 = _675.x;\n    float _679 = _675.y;\n    bool _680 = _677 >= _679;\n    bool _688;\n    if (_680)\n    {\n        _688 = _677 >= _675.z;\n    }\n    else\n    {\n        _688 = _680;\n    }\n    int _689;\n    if (_688)\n    {\n        _689 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _703;\n        if (_679 >= _675.z)\n        {\n            _703 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _703 = (d.z > 0.0) ? 4 : 5;\n        }\n        _689 = _703;\n    }\n    return _689;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _828 = dot(d, right);\n    float _832 = dot(d, up);\n    float _843;\n    if (((_828 * _828) + (_832 * _832)) > 1.0000000133514319600180897396058e-10)\n    {\n        _843 = atan(_832, _828) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _843 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_843 - floor(_843)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1074 = fa_light_base(param);\n    bool _1078 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1074;\n    vec4 _1082 = fa_light_texel(param_1);\n    int param_2 = _1074 + 1;\n    vec4 _1087 = fa_light_texel(param_2);\n    float _1090 = _1087.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1102 = _1078 && (_1090 > 2.5);\n    fa_light_is_area = _1102;\n    bool _1104 = _1090 < 0.5;\n    vec3 l;\n    if (_1104)\n    {\n        l = normalize(_1082.xyz);\n        if (_1078)\n        {\n            int param_3 = _1074 + 6;\n            vec4 _1118 = fa_light_texel(param_3);\n            if (_1118.z > 0.5)\n            {\n                int param_4 = _1074 + 4;\n                vec4 _1128 = fa_light_texel(param_4);\n                int param_5 = _1074 + 5;\n                vec4 _1133 = fa_light_texel(param_5);\n                vec2 param_6 = _1118.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1128.xyz) * _1128.w, (-dot(world_pos, _1133.xyz)) * _1133.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1163 = _1082.xyz;\n        vec3 _1165 = _1163 - world_pos;\n        vec3 to_light = _1165;\n        float _1168 = length(_1165);\n        float reach = _1168;\n        bool front = true;\n        if (_1102)\n        {\n            int param_8 = _1074 + 7;\n            reach = max(_1168 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1074 + 4;\n            vec4 _1192 = fa_light_texel(param_9);\n            int param_10 = _1074 + 5;\n            vec4 _1197 = fa_light_texel(param_10);\n            int param_11 = _1074 + 6;\n            vec4 _1202 = fa_light_texel(param_11);\n            float _1203 = _1202.w;\n            int param_12 = _1074 + 2;\n            vec3 _1210 = normalize(fa_light_texel(param_12).xyz);\n            bool _1212 = _1203 > 1.5;\n            bool _1220;\n            if (!_1212)\n            {\n                _1220 = dot(_1210, to_light) < 0.0;\n            }\n            else\n            {\n                _1220 = _1212;\n            }\n            front = _1220;\n            vec3 r = vec3(0.0);\n            vec3 _1229 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1233 = dot(n, n) > 0.5;\n            bool _1241;\n            if (_1233)\n            {\n                _1241 = dot(_1229, _1229) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1241 = _1233;\n            }\n            if (_1241)\n            {\n                r = reflect(-normalize(_1229), normalize(n));\n            }\n            vec3 param_13 = _1163;\n            vec3 param_14 = _1210;\n            vec3 param_15 = _1192.xyz;\n            vec3 param_16 = _1197.xyz;\n            float param_17 = _1192.w;\n            float param_18 = _1197.w;\n            float param_19 = _1203;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1277 = length(to_light);\n        dist = _1277;\n        l = to_light / vec3(max(_1277, 9.9999997473787516355514526367188e-05));\n        float _1291 = reach / max(_1082.w, 0.001000000047497451305389404296875);\n        float _1297 = clamp(1.0 - (_1291 * _1291), 0.0, 1.0);\n        float _1299;\n        if (front)\n        {\n            _1299 = _1297 * _1297;\n        }\n        else\n        {\n            _1299 = 0.0;\n        }\n        atten = _1299;\n        bool _1310 = _1090 < 2.5;\n        if ((_1090 > 1.5) && _1310)\n        {\n            int param_22 = _1074 + 2;\n            vec4 _1318 = fa_light_texel(param_22);\n            float _1328 = _1318.w;\n            int param_23 = _1074 + 3;\n            vec4 _1333 = fa_light_texel(param_23);\n            float _1334 = _1333.x;\n            float cos_inner = _1334;\n            if (_1334 > 1.5)\n            {\n                cos_inner = mix(_1328, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1328, cos_inner, dot(-l, normalize(_1318.xyz)));\n        }\n        if (_1078 && (_1090 < 1.5))\n        {\n            int param_24 = _1074 + 6;\n            vec4 _1358 = fa_light_texel(param_24);\n            if (_1358.z > 0.5)\n            {\n                vec3 _1366 = -to_light;\n                int param_25 = _1074 + 4;\n                int param_26 = _1074 + 5;\n                vec3 _1380 = fa_light_texel(param_25).xyz;\n                vec3 _1384 = fa_light_texel(param_26).xyz;\n                vec3 _1393 = vec3(dot(_1366, _1380), dot(_1366, _1384), dot(_1366, cross(_1380, _1384)));\n                vec3 param_27 = _1393;\n                int _1397 = fa_cube_face(param_27);\n                int param_28 = _1397;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1424 = vec2(dot(_1393, cross(param_29, param_30)), dot(_1393, param_30)) / vec2(max(dot(_1393, param_29), 9.9999997473787516355514526367188e-05));\n                int _1428 = _1397 / 3;\n                vec2 param_31 = _1358.xy + (vec2(float(_1397 - (_1428 * 3)), float(_1428)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1424.x), 0.5 - (0.5 * _1424.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1074 + 7;\n            vec4 _1458 = fa_light_texel(param_33);\n            if (_1458.z > 0.5)\n            {\n                int param_34 = _1074 + 2;\n                int param_35 = _1074 + 4;\n                int param_36 = _1074 + 5;\n                vec2 param_37 = _1458.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1078 && _1310)\n            {\n                int param_42 = _1074 + 6;\n                vec4 _1505 = fa_light_texel(param_42);\n                int param_43 = _1074 + 7;\n                vec4 _1510 = fa_light_texel(param_43);\n                bool _1513 = _1505.z > 0.5;\n                bool _1520;\n                if (!_1513)\n                {\n                    _1520 = _1510.z > 0.5;\n                }\n                else\n                {\n                    _1520 = _1513;\n                }\n                if (_1520)\n                {\n                    int param_44 = _1074 + 2;\n                    vec4 _1527 = fa_light_texel(param_44);\n                    vec3 _1531 = normalize(_1527.xyz);\n                    int param_45 = _1074 + 4;\n                    vec4 _1536 = fa_light_texel(param_45);\n                    int param_46 = _1074 + 5;\n                    vec4 _1541 = fa_light_texel(param_46);\n                    if (_1513)\n                    {\n                        vec3 _1549 = -to_light;\n                        float _1556 = _1527.w;\n                        float _1572 = 0.5 / max(dot(_1549, _1531) * (sqrt(max(1.0 - (_1556 * _1556), 0.0)) / max(_1556, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1505.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1549, _1536.xyz) * _1572), 0.5 - (dot(_1549, _1541.xyz) * _1572));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1510.z > 0.5)\n                    {\n                        vec2 param_49 = _1510.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1531;\n                        vec3 param_52 = _1536.xyz;\n                        vec3 param_53 = _1541.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10411 = _1087.xyz * atten;\n    if (_1078)\n    {\n        _10411 *= fa_light_tint;\n    }\n    int _1641;\n    if (_1104)\n    {\n        _1641 = 0;\n    }\n    else\n    {\n        _1641 = ((_1090 > 1.5) && (_1090 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10411, atten, 1.0, dist, _1641);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2367;\n    if (i == 0)\n    {\n        _2367 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2383;\n        if (i == 1)\n        {\n            _2383 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2391;\n            if (i == 2)\n            {\n                _2391 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2391 = fa_shadows[24].w;\n            }\n            _2383 = _2391;\n        }\n        _2367 = _2383;\n    }\n    return _2367;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2424 = fa_shadow_depth(param, param_1);\n    float _2428;\n    if (conv.x < 0.5)\n    {\n        _2428 = _2424;\n    }\n    else\n    {\n        _2428 = (conv.y * conv.z) / (conv.z - (_2424 * (conv.z - conv.y)));\n    }\n    return _2428;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2474 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2480 = vec2(cos(_2474), sin(_2474));\n    vec2 dir = _2480;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2489;\n        if (k < 0.0)\n        {\n            _2489 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2489 = k;\n        }\n        float _2508 = clamp((_2489 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2527 = sqrt((float(i) + 0.5) * 0.0625) * _2508;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2527));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2541 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2541 < (zr - (_2527 * plane)))\n            {\n                sum += _2541;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2569 = sum / cnt;\n        float _2579;\n        if (k < 0.0)\n        {\n            _2579 = (-k) / max(_2569, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2579 = k;\n        }\n        radius = clamp(((max(zr - _2569, 0.0) * unit) * _2579) / texel_m, 1.5, 16.0);\n        dir = _2480;\n    }\n    float lit = 0.0;\n    int _2605 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2605; i_1++)\n    {\n        float _2624 = sqrt((float(i_1) + 0.5) / float(_2605)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2624));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2624 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2605);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2670 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2675 = clamp(dot(n, l), 0.0, 1.0);\n    float _2681 = sqrt(1.0 - (_2675 * _2675));\n    float _2689 = min(_2681 / max(_2675, 0.20000000298023223876953125), 4.0);\n    float _2694;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2694 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2694 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2719 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2694 * _2681)), 1.0);\n    float _2726 = _2719.x;\n    bool _2729 = _2726 < fa_shadows[ci * 1 + 16].x;\n    bool _2738;\n    if (!_2729)\n    {\n        _2738 = _2726 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2738 = _2729;\n    }\n    bool _2747;\n    if (!_2738)\n    {\n        _2747 = _2719.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2747 = _2738;\n    }\n    bool _2756;\n    if (!_2747)\n    {\n        _2756 = _2719.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2756 = _2747;\n    }\n    bool _2763;\n    if (!_2756)\n    {\n        _2763 = _2719.z > 1.0;\n    }\n    else\n    {\n        _2763 = _2756;\n    }\n    if (_2763)\n    {\n        return -1.0;\n    }\n    float _2771;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2771 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2771 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2719.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2719.z - ((_2771 * (1.0 + (0.5 * _2689))) / _2670);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2670;\n    float param_5 = _2670 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2689, 3.0)) * 0.5) / _2670;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3149 = int(fa_shadows[25].x + 0.5);\n    if (_3149 < 1)\n    {\n        return 1.0;\n    }\n    float _3164 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3149 - 1;\n    if (_3164 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3176 = _3149 > 1;\n    bool _3183;\n    if (_3176)\n    {\n        _3183 = _3164 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3183 = _3176;\n    }\n    if (_3183)\n    {\n        ci = 1;\n    }\n    bool _3187 = _3149 > 2;\n    bool _3194;\n    if (_3187)\n    {\n        _3194 = _3164 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3194 = _3187;\n    }\n    if (_3194)\n    {\n        ci = 2;\n    }\n    bool _3198 = _3149 > 3;\n    bool _3205;\n    if (_3198)\n    {\n        _3205 = _3164 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3205 = _3198;\n    }\n    if (_3205)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3216 = min(_3149, 4);\n    float _3257;\n    for (int c = ci; c < _3216; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3236 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3236;\n            break;\n        }\n        if (_3236 < 0.0)\n        {\n            continue;\n        }\n        s = _3236;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3257 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3257 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3276 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3257, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3164 - (fa_shadow_split_at(param_7) - _3276)) / _3276, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3308;\n        if ((ci + 1) < _3149)\n        {\n            _3308 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3308 = 1.0;\n        }\n        s = mix(s, _3308, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3416 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3422;\n    if (_3416)\n    {\n        _3422 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3422 = _3416;\n    }\n    if (_3422)\n    {\n        float _3436 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3444 = vec4(fa_world_pos, 1.0);\n        float _3450 = dot(fa_mesh_fs_params[28], _3444);\n        if (_3450 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3469 = vec2(dot(fa_mesh_fs_params[26], _3444), dot(fa_mesh_fs_params[27], _3444)) / vec2(_3450);\n            float _3474 = (_3469.x * 0.5) + 0.5;\n            float _3478;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3478 = (_3469.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3478 = 0.5 - (_3469.y * 0.5);\n            }\n            bool _3494 = _3474 >= 0.0;\n            bool _3500;\n            if (_3494)\n            {\n                _3500 = _3474 < 1.0;\n            }\n            else\n            {\n                _3500 = _3494;\n            }\n            bool _3506;\n            if (_3500)\n            {\n                _3506 = _3478 >= 0.0;\n            }\n            else\n            {\n                _3506 = _3500;\n            }\n            bool _3512;\n            if (_3506)\n            {\n                _3512 = _3478 < 1.0;\n            }\n            else\n            {\n                _3512 = _3506;\n            }\n            if (_3512)\n            {\n                vec4 _3537 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3474, _3478) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3540 = _3537.w > 0.5;\n                bool _3556;\n                if (_3540)\n                {\n                    _3556 = abs(_3436 - _3537.x) <= (((0.00200000009499490261077880859375 * _3436) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3556 = _3540;\n                }\n                if (_3556)\n                {\n                    rt_hit = true;\n                    rt_vis = _3537.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3563 = !rt_hit;\n    bool _3570;\n    if (!_3563)\n    {\n        _3570 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3570 = _3563;\n    }\n    if (_3570)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3586;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3586 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3586 = rt_vis;\n        }\n        return _3586;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3609 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3612 = _3609.w > 0.5;\n    bool _3622;\n    if (_3612)\n    {\n        _3622 = abs(d - _3609.x) <= tol;\n    }\n    else\n    {\n        _3622 = _3612;\n    }\n    if (_3622)\n    {\n        best = min(best, mod(floor(_3609.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2829 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2836;\n    if (!_2829)\n    {\n        _2836 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2836 = _2829;\n    }\n    if (_2836)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2849 = fa_light_texel(param);\n    float _2850 = _2849.x;\n    if (_2850 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2859 = int(_2850 + 0.5);\n    int param_1 = _2859;\n    vec4 _2863 = fa_light_texel(param_1);\n    int param_2 = _2859 + 1;\n    vec4 _2868 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2871 = _2863.y;\n    if (_2871 > 0.0)\n    {\n        float _2888 = 1.0 - smoothstep(0.75 * _2871, _2871, length(world - fa_shadows[27].xyz));\n        fade = _2888;\n        if (_2888 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2863.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2912 = (_2859 + 2) + (face * 6);\n    int param_4 = _2912;\n    int param_5 = _2912 + 1;\n    int param_6 = _2912 + 3;\n    vec4 _2926 = fa_light_texel(param_6);\n    int param_7 = _2912 + 4;\n    vec4 _2931 = fa_light_texel(param_7);\n    int param_8 = _2912 + 5;\n    vec4 _2936 = fa_light_texel(param_8);\n    float _2948 = _2936.x * max(dot(_2926, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2953 = clamp(dot(n, l), 0.0, 1.0);\n    float _2976 = clamp(dot(n, _2926.xyz), -1.0, 1.0);\n    float _2995 = min(sqrt(1.0 - (_2976 * _2976)) / max(abs(dot(n, world - lpos)) / max(dot(_2926, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2998 = _2868.y;\n    float _3000;\n    if (_2998 > 0.0)\n    {\n        _3000 = _2998;\n    }\n    else\n    {\n        _3000 = 1.5 * _2948;\n    }\n    vec4 _3020 = vec4(world + (n * (_3000 * sqrt(1.0 - (_2953 * _2953)))), 1.0);\n    float _3024 = dot(_2926, _3020);\n    float _3027 = _2936.y;\n    if (_3024 < _3027)\n    {\n        return 1.0;\n    }\n    vec2 _3042 = vec2(dot(fa_light_texel(param_4), _3020), dot(fa_light_texel(param_5), _3020)) / vec2(_3024);\n    float _3044 = _3042.x;\n    bool _3047 = _3044 < _2931.x;\n    bool _3056;\n    if (!_3047)\n    {\n        _3056 = _3044 > _2931.z;\n    }\n    else\n    {\n        _3056 = _3047;\n    }\n    bool _3065;\n    if (!_3056)\n    {\n        _3065 = _3042.y < _2931.y;\n    }\n    else\n    {\n        _3065 = _3056;\n    }\n    bool _3074;\n    if (!_3065)\n    {\n        _3074 = _3042.y > _2931.w;\n    }\n    else\n    {\n        _3074 = _3065;\n    }\n    if (_3074)\n    {\n        return 1.0;\n    }\n    float _3080 = _2868.x;\n    float _3082;\n    if (_3080 > 0.0)\n    {\n        _3082 = _3080;\n    }\n    else\n    {\n        _3082 = 1.5 * _2948;\n    }\n    vec2 param_9 = _3042;\n    vec4 param_10 = _2931;\n    float param_11 = _3024 - (_3082 * (1.0 + (0.5 * _2995)));\n    float param_12 = _2948;\n    float param_13 = 1.0;\n    float param_14 = _2936.z * 0.25;\n    float param_15 = (_2948 * min(_2995, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3027, _2936.z);\n    int param_17 = int(_2863.z + 0.5);\n    float param_18 = _2863.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3642 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3648;\n    if (_3642)\n    {\n        _3648 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3648 = _3642;\n    }\n    bool _3654;\n    if (_3648)\n    {\n        _3654 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3654 = _3648;\n    }\n    if (_3654)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3666 = fa_light_texel(param);\n        float _3667 = _3666.z;\n        if (_3667 > 0.5)\n        {\n            traced = true;\n            float _3680 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3686 = ((0.00200000009499490261077880859375 * _3680) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3692 = vec4(world, 1.0);\n            float _3697 = dot(fa_mesh_fs_params[28], _3692);\n            if (_3697 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3714 = vec2(dot(fa_mesh_fs_params[26], _3692), dot(fa_mesh_fs_params[27], _3692)) / vec2(_3697);\n                float _3719 = (_3714.x * 0.5) + 0.5;\n                float _3723;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3723 = (_3714.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3723 = 0.5 - (_3714.y * 0.5);\n                }\n                bool _3739 = _3719 >= 0.0;\n                bool _3745;\n                if (_3739)\n                {\n                    _3745 = _3719 < 1.0;\n                }\n                else\n                {\n                    _3745 = _3739;\n                }\n                bool _3751;\n                if (_3745)\n                {\n                    _3751 = _3723 >= 0.0;\n                }\n                else\n                {\n                    _3751 = _3745;\n                }\n                bool _3757;\n                if (_3751)\n                {\n                    _3757 = _3723 < 1.0;\n                }\n                else\n                {\n                    _3757 = _3751;\n                }\n                if (_3757)\n                {\n                    ivec2 _3764 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3775 = clamp(ivec2(vec2(_3719, _3723) * fa_mesh_fs_params[24].zw), ivec2(0), _3764 - ivec2(1));\n                    float _3779;\n                    if (_3667 < 1.5)\n                    {\n                        _3779 = 1.0;\n                    }\n                    else\n                    {\n                        _3779 = (_3667 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3794 = texelFetch(fa_screen_tex_fa_shadow_smp, _3775, 0);\n                    bool _3797 = _3794.w > 0.5;\n                    bool _3807;\n                    if (_3797)\n                    {\n                        _3807 = abs(_3680 - _3794.x) <= _3686;\n                    }\n                    else\n                    {\n                        _3807 = _3797;\n                    }\n                    if (_3807)\n                    {\n                        best = mod(floor(_3794.z / _3779), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3775 + ivec2(-1);\n                        ivec2 param_2 = _3764;\n                        float param_3 = _3680;\n                        float param_4 = _3686;\n                        float param_5 = _3779;\n                        float param_6 = best;\n                        float _3833 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3833;\n                        ivec2 param_7 = _3775 + ivec2(0, -1);\n                        ivec2 param_8 = _3764;\n                        float param_9 = _3680;\n                        float param_10 = _3686;\n                        float param_11 = _3779;\n                        float param_12 = _3833;\n                        float _3848 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3848;\n                        ivec2 param_13 = _3775 + ivec2(1, -1);\n                        ivec2 param_14 = _3764;\n                        float param_15 = _3680;\n                        float param_16 = _3686;\n                        float param_17 = _3779;\n                        float param_18 = _3848;\n                        float _3863 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3863;\n                        ivec2 param_19 = _3775 + ivec2(-1, 0);\n                        ivec2 param_20 = _3764;\n                        float param_21 = _3680;\n                        float param_22 = _3686;\n                        float param_23 = _3779;\n                        float param_24 = _3863;\n                        float _3878 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3878;\n                        ivec2 param_25 = _3775 + ivec2(1, 0);\n                        ivec2 param_26 = _3764;\n                        float param_27 = _3680;\n                        float param_28 = _3686;\n                        float param_29 = _3779;\n                        float param_30 = _3878;\n                        float _3893 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3893;\n                        ivec2 param_31 = _3775 + ivec2(-1, 1);\n                        ivec2 param_32 = _3764;\n                        float param_33 = _3680;\n                        float param_34 = _3686;\n                        float param_35 = _3779;\n                        float param_36 = _3893;\n                        float _3908 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3908;\n                        ivec2 param_37 = _3775 + ivec2(0, 1);\n                        ivec2 param_38 = _3764;\n                        float param_39 = _3680;\n                        float param_40 = _3686;\n                        float param_41 = _3779;\n                        float param_42 = _3908;\n                        float _3923 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3923;\n                        ivec2 param_43 = _3775 + ivec2(1);\n                        ivec2 param_44 = _3764;\n                        float param_45 = _3680;\n                        float param_46 = _3686;\n                        float param_47 = _3779;\n                        float param_48 = _3923;\n                        float _3938 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3938;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3941 = !traced;\n    bool _3948;\n    if (!_3941)\n    {\n        _3948 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3948 = _3941;\n    }\n    if (_3948)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6088 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6095;\n    if (!_6088)\n    {\n        _6095 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6095 = _6088;\n    }\n    if (_6095)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6108 = fa_light_texel(param);\n    float _6109 = _6108.y;\n    float len = _6109;\n    if (_6109 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6121 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6130 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6121);\n    if (_6130 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6136 = len;\n    float _6139 = min(_6136, 0.89999997615814208984375 * dist);\n    len = _6139;\n    float _6144 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6121);\n    float _6149 = _6144 + (0.5 * _6139);\n    vec3 _6155 = world + (gn * _6144);\n    float _6157 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6218;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6172 = (float(k) + _6157) * 0.083333335816860198974609375;\n        vec3 _6180 = _6155 + (l * (_6172 * len));\n        vec4 _6186 = vec4(_6180, 1.0);\n        float _6191 = dot(fa_mesh_fs_params[28], _6186);\n        if (_6191 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6209 = vec2(dot(fa_mesh_fs_params[26], _6186), dot(fa_mesh_fs_params[27], _6186)) / vec2(_6191);\n        float _6213 = _6209.x * 0.5;\n        float _6214 = _6213 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6218 = (_6209.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6218 = 0.5 - (_6209.y * 0.5);\n        }\n        bool _6234 = _6214 < 0.0;\n        bool _6241;\n        if (!_6234)\n        {\n            _6241 = _6214 >= 1.0;\n        }\n        else\n        {\n            _6241 = _6234;\n        }\n        bool _6248;\n        if (!_6241)\n        {\n            _6248 = _6218 < 0.0;\n        }\n        else\n        {\n            _6248 = _6241;\n        }\n        bool _6255;\n        if (!_6248)\n        {\n            _6255 = _6218 >= 1.0;\n        }\n        else\n        {\n            _6255 = _6248;\n        }\n        if (_6255)\n        {\n            break;\n        }\n        vec4 _6279 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6214, _6218) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6279.w < 0.5)\n        {\n            continue;\n        }\n        float _6297 = (dot(fa_mesh_fs_params[29].xyz, _6180) + fa_mesh_fs_params[29].w) - _6279.x;\n        if ((_6297 > _6144) && (_6297 < _6149))\n        {\n            occ = max(occ, (1.0 - (_6172 * _6172)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6214, 0.5 - _6213), min(_6218, 1.0 - _6218))));\n        }\n    }\n    return 1.0 - (occ * _6130);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6959 = fa_baked_keep(param);\n    if (_6959 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6985 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10494 = _6985.color;\n    float _10495 = _6985.attenuation;\n    float _10496 = _6985.shadow;\n    bool _6988 = _6985.type == 0;\n    if (_6988 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6985.direction;\n        float _6999 = fa_shadow_factor(param_5, param_6);\n        _10496 = _6999;\n        _10494 *= _6999;\n    }\n    else\n    {\n        bool _7010 = _6985.type != 0;\n        bool _7016;\n        if (_7010)\n        {\n            _7016 = _10495 > 0.0;\n        }\n        else\n        {\n            _7016 = _7010;\n        }\n        if (_7016)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6985.direction;\n            float _7035 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10496 = _7035;\n            _10494 *= _7035;\n        }\n    }\n    bool _7045 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7051;\n    if (_7045)\n    {\n        _7051 = _10495 > 0.0;\n    }\n    else\n    {\n        _7051 = _7045;\n    }\n    if (_7051)\n    {\n        float _7058;\n        if (_6988)\n        {\n            _7058 = 1000000000.0;\n        }\n        else\n        {\n            _7058 = _6985._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6985.direction;\n        float param_18 = _7058;\n        float _7076 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10496 *= _7076;\n        _10494 *= _7076;\n    }\n    float _7089 = _10495;\n    float _7090 = _7089 * _6959;\n    _10495 = _7090;\n    vec3 _7094 = _10494;\n    vec3 _7095 = _7094 * _6959;\n    _10494 = _7095;\n    return LightSample(_6985.direction, _7095, _7090, _10496, _6985._distance, _6985.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7129 = v - (n * dot(v, n));\n    vec3 t = _7129;\n    float _7133 = dot(_7129, _7129);\n    float l2 = _7133;\n    if (_7133 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7143;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7143 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7143 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7143;\n        l2 = dot(_7143, _7143);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7530;\n    if ((j == 0) || (j == 7))\n    {\n        _7530 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7540;\n        if ((j == 3) || (j == 4))\n        {\n            _7540 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7540 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7530 = _7540;\n    }\n    float _7561;\n    if ((j == 1) || (j == 2))\n    {\n        _7561 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7570;\n        if ((j == 5) || (j == 6))\n        {\n            _7570 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7570 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7561 = _7570;\n    }\n    return (pc + (ex * _7530)) + (ey * _7561);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7178 = dot(a, a);\n    float _7182 = dot(b, b);\n    if ((_7178 < 1.0000000195414813782625560981111e-24) || (_7182 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7196 = a * inversesqrt(_7178);\n    vec3 _7201 = b * inversesqrt(_7182);\n    float _7205 = dot(_7196, _7201);\n    float _7208 = abs(_7205);\n    float g = (((((((((((0.0416471660137176513671875 * _7208) - 0.1924748718738555908203125) * _7208) + 0.4179156124591827392578125) * _7208) - 0.616057217121124267578125) * _7208) + 0.777722418308258056640625) * _7208) - 0.999542415142059326171875) * _7208) + 1.570791721343994140625;\n    if (_7205 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7205 * _7205), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7196, _7201) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7265 = a.z > 0.0;\n    bool _7269 = b.z > 0.0;\n    if (_7265 && _7269)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7265 != _7269)\n        {\n            vec3 _7304 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7304.z = 0.0;\n            if (_7265)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7304;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7304;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7304;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7304;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7353 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7379 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7405 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7431 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7353;\n    vec3 param_1 = _7379;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7379;\n    vec3 param_7 = _7405;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7405;\n    vec3 param_13 = _7431;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7431;\n    vec3 param_19 = _7353;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7599 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7617;\n    for (int k = 0; k < (2 * _7599); k++)\n    {\n        bool _7614 = k >= _7599;\n        if (_7614)\n        {\n            _7617 = k - _7599;\n        }\n        else\n        {\n            _7617 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7599 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7663 = 2 * _7617;\n            int param_4 = _7663 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7663 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7663 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7700 = bvec4(_7614);\n        vec4 param_16 = vec4(_7700.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7700.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7700.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7700.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7711 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7614)\n        {\n            vec2 _10764 = sum;\n            _10764.y = _10764.y + _7711;\n            sum = _10764;\n        }\n        else\n        {\n            vec2 _10767 = sum;\n            _10767.x = _10767.x + _7711;\n            sum = _10767;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7735 = fa_light_base(param);\n    int param_1 = _7735;\n    int param_2 = _7735 + 1;\n    int param_3 = _7735 + 2;\n    int param_4 = _7735 + 4;\n    vec4 _7757 = fa_light_texel(param_4);\n    int param_5 = _7735 + 5;\n    vec4 _7762 = fa_light_texel(param_5);\n    int param_6 = _7735 + 6;\n    vec4 _7767 = fa_light_texel(param_6);\n    float _7768 = _7767.w;\n    vec3 _7773 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7775 = _7768 < 1.5;\n    bool _7782;\n    if (_7775)\n    {\n        _7782 = dot(normalize(fa_light_texel(param_3).xyz), _7773) >= 0.0;\n    }\n    else\n    {\n        _7782 = _7775;\n    }\n    if (_7782)\n    {\n        return vec3(0.0);\n    }\n    bool _7791 = (_7768 > 0.5) && _7775;\n    float _7795 = _7791 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7798 = _7757.xyz;\n    float _7800 = _7757.w;\n    vec3 _7806 = _7762.xyz;\n    float _7808 = _7762.w;\n    vec3 up = _7806 * (_7808 * _7795);\n    float _7814;\n    if (_7791)\n    {\n        _7814 = (3.1415927410125732421875 * _7800) * _7800;\n    }\n    else\n    {\n        _7814 = (4.0 * _7800) * _7808;\n    }\n    if (_7768 > 1.5)\n    {\n        vec3 _7840 = cross(_7798, -_7773);\n        vec3 perp = _7840;\n        float _7844 = dot(_7840, _7840);\n        vec3 _7847;\n        if (_7844 > 1.0000000133514319600180897396058e-10)\n        {\n            _7847 = perp * inversesqrt(_7844);\n        }\n        else\n        {\n            _7847 = _7806;\n        }\n        perp = _7847;\n        up = _7847 * _7808;\n    }\n    float _7868 = max(_7814, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7878 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7878;\n    vec3 param_10 = n;\n    vec3 param_11 = _7773;\n    vec3 param_12 = _7878;\n    vec3 param_13 = n;\n    vec3 param_14 = _7798 * (_7800 * _7795);\n    vec3 param_15 = _7878;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7909 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7909;\n    vec2 param_21 = _7909 + vec2(64.0, 0.0);\n    vec4 _7919 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7768;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7931 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7931.x) + (((f0 * _7919.x) + ((vec3(f90) - f0) * _7919.y)) * _7931.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7773, _7773)) + _7868) / _7868) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5699 = 1.0 / alpha;\n    return ((2.0 + _5699) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5699)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5734 = max(dot(L.nc, l), 0.0);\n    float _5740 = max(dot(L.nc, h), 0.0);\n    float _5749 = ((_5740 * _5740) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5749) * _5749)) * (0.5 / max(mix((2.0 * _5734) * L.coat_ndv, _5734 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5734)) * _5734;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7968;\n    if (L.sheen_on)\n    {\n        _7968 = L.sheen_scale;\n    }\n    else\n    {\n        _7968 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7968);\n    vec3 _7981 = normalize(l + v);\n    int param = li;\n    vec3 _7992 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8001 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7981), 0.0);\n        float param_3 = _8001;\n        float param_4 = ndv;\n        result += ((L.sheen * _7992) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8001)) * _8001) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7981;\n        float param_8 = max(dot(v, _7981), 0.0);\n        result += (_7992 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5602 = tdh / at;\n    float _5606 = bdh / ab;\n    float _5618 = ((_5602 * _5602) + (_5606 * _5606)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5618) * _5618);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5802 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5806 = max(_5802 * 0.25, 1.0);\n    float _5828 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5832 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5828) * pow(sqrt(max(1.0 - (_5828 * _5828), 0.0)), _5802)) * (_5802 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5832) * pow(sqrt(max(1.0 - (_5832 * _5832), 0.0)), _5806)) * (_5806 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5879 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5892 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5958 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5958) * _5958);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5892 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5879);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5892;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5892 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5879, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5879));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4864 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4867 = _4864.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4867 * _4867, exp2((-9.27999973297119140625) * ndv)) * _4867) + _4864.y)) + _4864.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4307 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4314 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4321 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4327 = dot(bx.xyz, d);\n    float _4331 = dot(by.xyz, d);\n    float _4335 = dot(bz.xyz, d);\n    float _4341;\n    if (_4327 > 9.9999999747524270787835121154785e-07)\n    {\n        _4341 = (1.0 - _4307) / _4327;\n    }\n    else\n    {\n        float _4355;\n        if (_4327 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4355 = ((-1.0) - _4307) / _4327;\n        }\n        else\n        {\n            _4355 = 1000000015047466219876688855040.0;\n        }\n        _4341 = _4355;\n    }\n    float tx = _4341;\n    float _4372;\n    if (_4331 > 9.9999999747524270787835121154785e-07)\n    {\n        _4372 = (1.0 - _4314) / _4331;\n    }\n    else\n    {\n        float _4385;\n        if (_4331 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4385 = ((-1.0) - _4314) / _4331;\n        }\n        else\n        {\n            _4385 = 1000000015047466219876688855040.0;\n        }\n        _4372 = _4385;\n    }\n    float ty = _4372;\n    float _4401;\n    if (_4335 > 9.9999999747524270787835121154785e-07)\n    {\n        _4401 = (1.0 - _4321) / _4335;\n    }\n    else\n    {\n        float _4414;\n        if (_4335 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4414 = ((-1.0) - _4321) / _4335;\n        }\n        else\n        {\n            _4414 = 1000000015047466219876688855040.0;\n        }\n        _4401 = _4414;\n    }\n    float _4426 = tx;\n    float _4429 = (_4426 > 0.0) ? _4426 : 1000000015047466219876688855040.0;\n    tx = _4429;\n    float _4430 = ty;\n    float _4433 = (_4430 > 0.0) ? _4430 : 1000000015047466219876688855040.0;\n    ty = _4433;\n    float _4443 = min(_4429, min(_4433, (_4401 > 0.0) ? _4401 : 1000000015047466219876688855040.0));\n    if (_4443 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4459 = (fa_world_pos + (d * _4443)) - posw.xyz;\n    vec3 _4464;\n    if (dot(_4459, _4459) > 1.0000000133514319600180897396058e-10)\n    {\n        _4464 = normalize(_4459);\n    }\n    else\n    {\n        _4464 = d;\n    }\n    return _4464;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4139;\n    if (lv == 0)\n    {\n        _4139 = 0.0;\n    }\n    else\n    {\n        _4139 = res + 2.0;\n    }\n    float _4149;\n    if (lv == 0)\n    {\n        _4149 = 0.0;\n    }\n    else\n    {\n        _4149 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4139, _4149)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4195;\n    if (res > 64.5)\n    {\n        _4195 = 5.0;\n    }\n    else\n    {\n        _4195 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4210 = clamp(rough, 0.0, 1.0) * (_4195 - 1.0);\n    int _4217 = int(min(floor(_4210), _4195 - 2.0));\n    float _4222 = _4210 - float(_4217);\n    vec3 param = d;\n    vec2 _4226 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4217;\n    vec2 param_4 = _4226;\n    vec3 _4236 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4222 < 0.00200000009499490261077880859375)\n    {\n        return _4236;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4217 + 1;\n    vec2 param_8 = _4226;\n    return mix(_4236, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4222));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4482 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4486 = _4482 > 0.0005000000237487256526947021484375;\n    bool _4493;\n    if (_4486)\n    {\n        _4493 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4493 = _4486;\n    }\n    if (_4493)\n    {\n        float _4499 = rough * rough;\n        float _4530 = 0.60000002384185791015625 * _4499;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4499)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4530, 0.0500000007450580596923828125 + _4530, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4499 * 0.60000002384185791015625)) * _4482;\n    }\n    vec4 _4594;\n    vec4 _4615;\n    vec4 _4629;\n    vec4 _4643;\n    vec4 _4657;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4482;\n        bool _4584;\n        if (_4486)\n        {\n            _4584 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4584 = _4486;\n        }\n        bool run = _4584;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4594 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4594 = fa_mesh_fs_params[47];\n            }\n            origin = _4594.xy;\n            res = _4594.z;\n            wgt = _4594.w;\n            run = _4594.w > 0.0;\n            if (t == 1)\n            {\n                _4615 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4615 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4629 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4629 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4643 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4643 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4657 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4657 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4615;\n                vec4 param_2 = _4629;\n                vec4 param_3 = _4643;\n                vec4 param_4 = _4657;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5422 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5422, _5422) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5422), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5450;\n            if (L.aniso >= 0.0)\n            {\n                _5450 = L.b;\n            }\n            else\n            {\n                _5450 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5450, v), _5450), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5481 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5481.x) + (vec3(L.f90) * _5481.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5551 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5551.x) + _5551.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6401 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6405 = fa_xm_origin(param_1);\n    vec2 _6411 = (uv * _6401) - vec2(0.5);\n    vec2 _6414 = fract(_6411);\n    vec2 _6417 = floor(_6411);\n    vec2 param_2 = _6401;\n    vec2 param_3 = _6405;\n    vec2 param_4 = _6417;\n    vec2 param_5 = _6401;\n    vec2 param_6 = _6405;\n    vec2 param_7 = _6417 + vec2(1.0, 0.0);\n    vec2 param_8 = _6401;\n    vec2 param_9 = _6405;\n    vec2 param_10 = _6417 + vec2(0.0, 1.0);\n    vec2 param_11 = _6401;\n    vec2 param_12 = _6405;\n    vec2 param_13 = _6417 + vec2(1.0);\n    vec3 _6459 = vec3(_6414.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6459), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6459), vec3(_6414.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6478 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6482 = clamp(lod, 0.0, _6478);\n    int _6486 = int(floor(_6482));\n    int param = _6486;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6496 = float(_6486);\n    float _6497 = _6482 - _6496;\n    bool _6499 = _6497 > 0.001000000047497451305389404296875;\n    bool _6506;\n    if (_6499)\n    {\n        _6506 = _6496 < _6478;\n    }\n    else\n    {\n        _6506 = _6499;\n    }\n    if (_6506)\n    {\n        int param_2 = _6486 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6497));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6532 = fa_env_brdf(param, param_1);\n    vec3 _6556 = ((vec3(1.0) - clamp((f0 * _6532.x) + (vec3(f90) * _6532.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6556;\n    float _6562 = max(s.thickness, 0.0);\n    bool _6567 = _6562 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6567)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6562);\n    }\n    bool _6592 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6598;\n    if (_6592)\n    {\n        _6598 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6598 = _6592;\n    }\n    bool _6605;\n    if (!_6598)\n    {\n        _6605 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6605 = _6598;\n    }\n    if (_6605)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6620 = vec4(fa_world_pos, 1.0);\n    float _6625 = dot(fa_mesh_fs_params[28], _6620);\n    vec2 uv0 = vec2(0.5);\n    if (_6625 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6643 = vec2(dot(fa_mesh_fs_params[26], _6620), dot(fa_mesh_fs_params[27], _6620)) / vec2(_6625);\n        float _6651;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6651 = (_6643.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6651 = 0.5 - (_6643.y * 0.5);\n        }\n        uv0 = vec2((_6643.x * 0.5) + 0.5, _6651);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6672 = fa_xm_size(param_2);\n        vec2 _6680 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6672);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6680), 0).w > 0.5)\n        {\n            int _6700 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6723 = abs(dx) > _6700;\n                    bool _6731;\n                    if (!_6723)\n                    {\n                        _6731 = abs(dy) > _6700;\n                    }\n                    else\n                    {\n                        _6731 = _6723;\n                    }\n                    if (_6731)\n                    {\n                        continue;\n                    }\n                    vec4 _6752 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6680 + vec2(float(dx), float(dy)), vec2(0.0), _6672 - vec2(1.0))), 0);\n                    if (_6752.w > 0.5)\n                    {\n                        acc += _6752.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6556 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6567)\n    {\n        vec4 _6800 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6562), 1.0);\n        float _6805 = dot(fa_mesh_fs_params[28], _6800);\n        uv = vec2(0.5);\n        if (_6805 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6822 = vec2(dot(fa_mesh_fs_params[26], _6800), dot(fa_mesh_fs_params[27], _6800)) / vec2(_6805);\n            float _6830;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6830 = (_6822.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6830 = 0.5 - (_6822.y * 0.5);\n            }\n            uv = vec2((_6822.x * 0.5) + 0.5, _6830);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3336 = int(fa_shadows[25].x + 0.5);\n    float _3346 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3351 = _3336 > 0;\n    bool _3360;\n    if (_3351)\n    {\n        int param = _3336 - 1;\n        _3360 = _3346 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3360 = _3351;\n    }\n    if (_3360)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3366 = _3336 > 1;\n        bool _3373;\n        if (_3366)\n        {\n            _3373 = _3346 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3373 = _3366;\n        }\n        if (_3373)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3379 = _3336 > 2;\n        bool _3386;\n        if (_3379)\n        {\n            _3386 = _3346 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3386 = _3379;\n        }\n        if (_3386)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3392 = _3336 > 3;\n        bool _3399;\n        if (_3392)\n        {\n            _3399 = _3346 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3399 = _3392;\n        }\n        if (_3399)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8148 = ivec2(frag) & ivec2(3);\n    int _8151 = _8148.x;\n    int _8154 = _8148.y;\n    int _8155 = _8154 & 1;\n    int _8168 = _8154 >> 1;\n    return (float((4 * ((2 * ((_8151 & 1) ^ _8155)) + _8155)) + ((2 * ((_8151 >> 1) ^ _8168)) + _8168)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8191 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8191)\n    {\n        vec3 param = c;\n        vec3 _8196 = fa_linear_to_srgb(param);\n        c = _8196;\n    }\n    float _8201 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8206;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8206 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8206 = 0.5;\n    }\n    c = floor((c * _8201) + vec3(_8206)) / vec3(_8201);\n    if (_8191)\n    {\n        vec3 param_2 = c;\n        vec3 _8232 = fa_srgb_to_linear(param_2);\n        c = _8232;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10068 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10068 = -_10068;\n    }\n    vec2 param = fa_uv;\n    vec2 _9344 = fa_retro_uv(param);\n    vec3 _9354 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n    Surface _9362 = fa_standard_surface(param_2);\n    vec3 _10099 = _9362.albedo;\n    float _10100 = _9362.alpha;\n    vec3 _10101 = _9362.normal;\n    float _10102 = _9362.metallic;\n    float _10103 = _9362.roughness;\n    float _10104 = _9362.occlusion;\n    vec3 _10105 = _9362.emission;\n    float _10106 = _9362.clearcoat;\n    float _10107 = _9362.clearcoat_roughness;\n    vec3 _10108 = _9362.sheen_color;\n    float _10109 = _9362.sheen_roughness;\n    float _10110 = _9362.anisotropy;\n    float _10111 = _9362.anisotropy_rotation;\n    float _10112 = _9362.specular;\n    float _10113 = _9362.ior;\n    vec3 _10114 = _9362.specular_color;\n    float _10115 = _9362.transmission;\n    float _10116 = _9362.thickness;\n    vec3 _10117 = _9362.attenuation_color;\n    float _10118 = _9362.attenuation_distance;\n    float _10119 = _9362.hair;\n    float _10120 = _9362.hair_shift;\n    float _10121 = _9362.hair_secondary_shift;\n    vec3 _10122 = _9362.hair_secondary_color;\n    float _10123 = _9362.hair_wrap;\n    vec2 _10124 = _9362.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n    Surface param_4 = _9362;\n    surface(param_3, param_4);\n    _10099 = param_4.albedo;\n    _10100 = param_4.alpha;\n    _10101 = param_4.normal;\n    _10102 = param_4.metallic;\n    _10103 = param_4.roughness;\n    _10104 = param_4.occlusion;\n    _10105 = param_4.emission;\n    _10106 = param_4.clearcoat;\n    _10107 = param_4.clearcoat_roughness;\n    _10108 = param_4.sheen_color;\n    _10109 = param_4.sheen_roughness;\n    _10110 = param_4.anisotropy;\n    _10111 = param_4.anisotropy_rotation;\n    _10112 = param_4.specular;\n    _10113 = param_4.ior;\n    _10114 = param_4.specular_color;\n    _10115 = param_4.transmission;\n    _10116 = param_4.thickness;\n    _10117 = param_4.attenuation_color;\n    _10118 = param_4.attenuation_distance;\n    _10119 = param_4.hair;\n    _10120 = param_4.hair_shift;\n    _10121 = param_4.hair_secondary_shift;\n    _10122 = param_4.hair_secondary_color;\n    _10123 = param_4.hair_wrap;\n    _10124 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10068;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10099 = param_7;\n    _10101 = param_8;\n    float param_9 = _10100;\n    float _9389 = fa_alpha_clip(param_9);\n    _10100 = _9389;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10099;\n    }\n    else\n    {\n        vec3 _9408 = normalize(_10101);\n        float _9415 = clamp(_10102, 0.0, 1.0);\n        float _9419 = clamp(_10103, 0.0500000007450580596923828125, 1.0);\n        float _9423 = _9419 * _9419;\n        float _9427 = _9423 * _9423;\n        float _9432 = max(dot(_9408, _9354), 9.9999997473787516355514526367188e-05);\n        float _9438 = 1.0 - _9415;\n        float _9439 = clamp(_10115, 0.0, 1.0) * _9438;\n        vec3 _9448 = (_10099 * _9438) * (1.0 - _9439);\n        vec3 _9455 = mix(vec3(0.039999999105930328369140625), _10099, vec3(_9415));\n        vec3 f0 = _9455;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _10068, fa_world_tangent, _9344, fa_vertex_color, _9354, gl_FrontFacing);\n        Surface param_11 = Surface(_10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107, _10108, _10109, _10110, _10111, _10112, _10113, _10114, _10115, _10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124);\n        vec3 param_12 = _9408;\n        vec3 param_13 = _9354;\n        float param_14 = _9415;\n        float param_15 = _9419;\n        vec3 param_16 = _9455;\n        FaLayers _9471 = fa_layers_setup(param_10, param_11, param_12, param_13, param_14, param_15, param_16);\n        f0 = param_16;\n        vec3 param_17 = _9408;\n        vec3 lit = (fa_indirect_diffuse(param_17) * _9448) * _10104;\n        if (_9471.on)\n        {\n            lit *= _9471.base_scale;\n        }\n        int _9493 = fa_cl_ndir + fa_cl_local;\n        float _9558;\n        for (int ln = 0; ln < _9493; ln++)\n        {\n            int param_18 = ln;\n            int _9506 = fa_cl_light(param_18);\n            int param_19 = _9506;\n            if (fa_baked_keep(param_19) <= 0.0)\n            {\n                continue;\n            }\n            int param_20 = _9506;\n            vec3 param_21 = fa_world_pos;\n            vec3 param_22 = _10068;\n            LightSample _9522 = fa_light_shadowed(param_20, param_21, param_22);\n            float _9530 = max(dot(_9408, _9522.direction), 0.0);\n            float _9536 = _9522.attenuation * _9522.shadow;\n            vec3 _9541 = normalize(_9522.direction + _9354);\n            float _9546 = max(dot(_9408, _9541), 0.0);\n            float _9551 = max(dot(_9354, _9541), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9471.on)\n                {\n                    _9558 = _9471.f90;\n                }\n                else\n                {\n                    _9558 = 1.0;\n                }\n                int param_23 = _9506;\n                vec3 param_24 = fa_world_pos;\n                vec3 param_25 = _9408;\n                vec3 param_26 = _9354;\n                vec3 param_27 = _9448;\n                vec3 param_28 = f0;\n                float param_29 = _9558;\n                float param_30 = _9419;\n                float param_31 = _9432;\n                float param_32 = _9536;\n                vec3 area = fa_area_shade(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32);\n                if (_9471.on)\n                {\n                    FaLayers param_33 = _9471;\n                    vec3 param_34 = area;\n                    int param_35 = _9506;\n                    vec3 param_36 = _9408;\n                    vec3 param_37 = _9354;\n                    vec3 param_38 = _9522.direction;\n                    float param_39 = _9432;\n                    float param_40 = _9536;\n                    area = fa_area_layers(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9471.on)\n                {\n                    FaLayers param_41 = _9471;\n                    vec3 param_42 = _9448;\n                    vec3 param_43 = f0;\n                    vec3 param_44 = _9408;\n                    vec3 param_45 = _9354;\n                    vec3 param_46 = _9522.direction;\n                    vec3 param_47 = _9541;\n                    float param_48 = _9530;\n                    float param_49 = _9432;\n                    float param_50 = _9546;\n                    float param_51 = _9551;\n                    float param_52 = _9423;\n                    float param_53 = _9427;\n                    int param_54 = _9506;\n                    lit += (fa_layers_light(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53) * ((fa_light_rgb(param_54) * fa_light_tint) * _9536));\n                }\n                else\n                {\n                    float _9660 = ((_9546 * _9546) * (_9427 - 1.0)) + 1.0;\n                    int param_55 = _9506;\n                    lit += (((_9448 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9551, 5.0))) * (((_9427 / ((3.1415927410125732421875 * _9660) * _9660)) * (0.5 / max(mix((2.0 * _9530) * _9432, _9530 + _9432, _9423), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9530))) * (fa_light_rgb(param_55) * fa_light_tint)) * (_9530 * _9536));\n                }\n            }\n        }\n        FaLayers param_56 = _9471;\n        vec3 param_57 = _9408;\n        vec3 param_58 = _9354;\n        vec3 param_59 = f0;\n        float param_60 = _9419;\n        float param_61 = _10104;\n        lit += fa_layers_ibl(param_56, param_57, param_58, param_59, param_60, param_61);\n        if (_9439 > 0.0)\n        {\n            float _9739;\n            if (_9471.on)\n            {\n                _9739 = _9471.f90;\n            }\n            else\n            {\n                _9739 = 1.0;\n            }\n            float _9747;\n            if (_9471.on)\n            {\n                _9747 = _9471.base_scale;\n            }\n            else\n            {\n                _9747 = 1.0;\n            }\n            Surface param_62 = Surface(_10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107, _10108, _10109, _10110, _10111, _10112, _10113, _10114, _10115, _10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124);\n            vec3 param_63 = _9408;\n            vec3 param_64 = _9354;\n            float param_65 = _9419;\n            vec3 param_66 = f0;\n            float param_67 = _9739;\n            float param_68 = _9747;\n            float param_69 = _9439;\n            float param_70 = fa_tr_blend;\n            vec3 _9771 = fa_transmitted(param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70);\n            fa_tr_blend = param_70;\n            lit += _9771;\n        }\n        result = lit;\n    }\n    vec3 _9778 = result;\n    vec3 _9779 = _9778 + _10105;\n    result = _9779;\n    vec3 param_71 = _9779;\n    vec3 param_72 = fa_world_pos;\n    result = fa_shadow_debug(param_71, param_72);\n    bool _9788 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9795;\n    if (!_9788)\n    {\n        _9795 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9795 = _9788;\n    }\n    if (_9795)\n    {\n        vec3 _9804 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9810 = dot(_9804, fa_mesh_fs_params[9].xyz);\n        bool _9814 = fa_mesh_fs_params[9].w > 0.5;\n        float _9815;\n        if (_9814)\n        {\n            _9815 = _9810;\n        }\n        else\n        {\n            _9815 = length(_9804);\n        }\n        float _9827 = _9815 - fa_mesh_fs_params[8].x;\n        if (_9827 > 0.0)\n        {\n            float _9836 = fa_mesh_fs_params[7].w * _9827;\n            float tau = _9836 * _9836;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9852;\n                if (_9814)\n                {\n                    _9852 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9810);\n                }\n                else\n                {\n                    _9852 = fa_mesh_fs_params[0].y;\n                }\n                float _9873 = mix(_9852, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9815, 0.0, 1.0));\n                float _9877 = fa_world_pos.y - _9873;\n                float _9882 = _9873 - fa_mesh_fs_params[8].z;\n                float _9887 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9890 = _9882 <= 0.0;\n                bool _9891 = !_9890;\n                bool _9897;\n                if (_9891)\n                {\n                    _9897 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9897 = _9890;\n                }\n                float _9898;\n                if (_9897)\n                {\n                    _9898 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9898 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9882, 80.0));\n                }\n                bool _9925;\n                if (_9891)\n                {\n                    _9925 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9925 = _9890;\n                }\n                float _9926;\n                if (_9925)\n                {\n                    _9926 = fa_mesh_fs_params[8].y * _9882;\n                }\n                else\n                {\n                    _9926 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9882, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9951 = _9887 <= 0.0;\n                bool _9958;\n                if (!_9951)\n                {\n                    _9958 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9958 = _9951;\n                }\n                float _9959;\n                if (_9958)\n                {\n                    _9959 = fa_mesh_fs_params[8].y * _9887;\n                }\n                else\n                {\n                    _9959 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9887, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9986;\n                if (abs(_9877) < 0.001000000047497451305389404296875)\n                {\n                    _9986 = _9898;\n                }\n                else\n                {\n                    _9986 = (_9959 - _9926) / _9877;\n                }\n                tau += (_9827 * max(_9986, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9815 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10039 = 1.0 - fa_tr_blend;\n        result /= vec3(_10039);\n        _10100 *= _10039;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_73 = result;\n        vec3 _10056 = fa_retro_depth(param_73);\n        result = _10056;\n    }\n    fa_frag_color = vec4(result, _10100);\n}\n\n",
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
            "inst_name": "_78",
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
            "inst_name": "_271",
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
            "inst_name": "_645",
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
            "inst_name": "_2377",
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
            "inst_name": "_8070",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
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
      }
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _177 = (dot(model[0].xyz, _173) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _177, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _177), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _74 = fa_mesh_vs_params[11].x > 0.0;\n    bool _82;\n    if (_74)\n    {\n        _82 = p.w > 0.0;\n    }\n    else\n    {\n        _82 = _74;\n    }\n    if (_82)\n    {\n        vec2 _96 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _97 = p;\n        float _100 = p.w;\n        float _111 = p.w;\n        vec2 _112 = (floor(((_97.xy / vec2(_100)) * _96) + vec2(0.5)) / _96) * _111;\n        p.x = _112.x;\n        p.y = _112.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _124;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _124 = uv * p.w;\n    }\n    else\n    {\n        _124 = uv;\n    }\n    return _124;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _299;\n    if (has_prev)\n    {\n        _299 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _299 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _314 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _540 = _314.world_pos;\n    mat4 _318 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _325 = vec4(_540, 1.0);\n    fa_world_pos = _540;\n    fa_world_normal = _314.world_normal;\n    fa_world_tangent = _314.world_tangent;\n    fa_vertex_color = _314.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _325;\n    vec4 _346 = fa_retro_snap(param_6);\n    vec2 param_7 = _314.uv;\n    vec4 param_8 = _346;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_318 * _325).z;\n    fa_pre_r0 = vec3(_318[0].x, _318[1].x, _318[2].x);\n    fa_pre_r1 = vec3(_318[0].y, _318[1].y, _318[2].y);\n    fa_pre_r2 = vec3(_318[0].z, _318[1].z, _318[2].z);\n    gl_Position = _346;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_299)\n    {\n        vec4 _406 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _325).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_540 + (fa_prev_model() * _406).xyz) - (model * _406).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _284;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _284 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _284 = uv;\n    }\n    return _284;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _267 = fa_linear_to_srgb(param);\n        c = _267;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _276 = fa_srgb_to_linear(param_1);\n            c = _276;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _70;\n    if (i.front_facing)\n    {\n        _70 = i.world_normal;\n    }\n    else\n    {\n        _70 = -i.world_normal;\n    }\n    vec3 _95 = normalize(i.world_tangent.xyz - (_70 * dot(_70, i.world_tangent.xyz)));\n    vec3 _123 = normalize(((_95 * m.x) + ((cross(_70, _95) * i.world_tangent.w) * m.y)) + (_70 * m.z));\n    vec3 _126;\n    if (i.front_facing)\n    {\n        _126 = _123;\n    }\n    else\n    {\n        _126 = -_123;\n    }\n    return _126;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _329 = fa_tex_fix(param_2, param_3);\n    vec4 _1015 = base_t;\n    _1015.x = _329.x;\n    _1015.y = _329.y;\n    _1015.z = _329.z;\n    base_t = _1015;\n    vec4 _345 = (_1015 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _958 = i.world_normal;\n    vec2 _981 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _383 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_383 * 2.0) - vec3(1.0);\n        bool _390 = fa_mesh_fs_params[57].w > 0.5;\n        bool _397;\n        if (_390)\n        {\n            _397 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _397 = _390;\n        }\n        if (_397)\n        {\n            _981 = m.xy;\n        }\n        else\n        {\n            vec3 _406 = m;\n            vec2 _408 = _406.xy * fa_mesh_fs_params[6].x;\n            vec3 _1023 = _406;\n            _1023.x = _408.x;\n            _1023.y = _408.y;\n            m = _1023;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1023;\n            _958 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _439 = fa_tex_fix(param_12, param_13);\n    vec4 _1026 = mrt;\n    _1026.x = _439.x;\n    _1026.y = _439.y;\n    _1026.z = _439.z;\n    mrt = _1026;\n    vec4 _471 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _471.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _483 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _515 = fa_tex_fix(param_20, param_21);\n    float _963 = fa_mesh_fs_params[20].x;\n    float _964 = fa_mesh_fs_params[20].y;\n    float _967 = fa_mesh_fs_params[20].z;\n    float _966 = fa_mesh_fs_params[21].w;\n    float _969 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _963 *= _483.y;\n            _964 *= _483.z;\n            _966 *= _471.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _967 *= mrt.x;\n            _969 *= mrt.w;\n        }\n    }\n    return Surface(_345.xyz, _345.w, _958, clamp(fa_mesh_fs_params[5].x * _439.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _439.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_483.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _515), _963, _964, fa_mesh_fs_params[21].xyz, _966, _967, fa_mesh_fs_params[20].w, _969, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _981);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _168 = fa_dither_noise();\n        bool _171;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _171 = _168 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _171 = _168 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_171)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _829 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _829 = -_829;\n    }\n    vec2 param = fa_uv;\n    vec2 _675 = fa_retro_uv(param);\n    vec3 _685 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing);\n    Surface _690 = fa_standard_surface(param_1);\n    vec3 _853 = _690.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing);\n    Surface param_3 = _690;\n    surface(param_2, param_3);\n    _853 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _700 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _706 = normalize(_853);\n    vec3 _721 = normalize(vec3(dot(fa_pre_r0, _706), dot(fa_pre_r1, _706), dot(fa_pre_r2, _706)));\n    float _733 = _721.z;\n    vec2 e = _721.xy / vec2((abs(_721.x) + abs(_721.y)) + abs(_733));\n    if (_733 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _776 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _783;\n    if (_776)\n    {\n        _783 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _783 = _776;\n    }\n    if (_783)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_157",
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
            "inst_name": "_207",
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
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _310 = int(fa_skin[0].y);\n    if (_310 < 0)\n    {\n        return;\n    }\n    int param = _310;\n    vec4 _319 = fa_pal_texel(param);\n    int _325 = min(int(_319.x), 64);\n    int _329 = int(_319.y);\n    int _334 = max(int(_319.z), 1);\n    int _338 = int(_319.w);\n    int _341 = _338 & 1;\n    int _342 = 1 + _341;\n    int _346 = _342 + ((_338 >> 1) & 1);\n    if (gl_VertexID >= _329)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _386;\n    for (int i = 0; i < _325; i++)\n    {\n        int param_1 = (_310 + 1) + (i >> 1);\n        vec4 _381 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _386 = _381.xy;\n        }\n        else\n        {\n            _386 = _381.zw;\n        }\n        int _404 = ((int(_386.x) * _329) + gl_VertexID) * _346;\n        int param_2 = _404;\n        int param_3 = _334;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _386.y);\n        if (shading)\n        {\n            if (_341 != 0)\n            {\n                int param_4 = _404 + 1;\n                int param_5 = _334;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _386.y);\n            }\n            if ((_338 & 2) != 0)\n            {\n                int param_6 = _404 + _342;\n                int param_7 = _334;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _386.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _463 = tangent;\n    vec3 _465 = _463.xyz + dt;\n    tangent.x = _465.x;\n    tangent.y = _465.y;\n    tangent.z = _465.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _202 = cross(model[1].xyz, model[2].xyz);\n    float _206 = (dot(model[0].xyz, _202) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_202 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _206, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _206), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _103 = fa_mesh_vs_params[11].x > 0.0;\n    bool _111;\n    if (_103)\n    {\n        _111 = p.w > 0.0;\n    }\n    else\n    {\n        _111 = _103;\n    }\n    if (_111)\n    {\n        vec2 _125 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        vec2 _141 = (floor(((_126.xy / vec2(_129)) * _125) + vec2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _153;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _492 = fa_pal_texel(param);\n    int _497 = min(int(_492.x), 64);\n    int _501 = int(_492.y);\n    int _506 = max(int(_492.z), 1);\n    int _510 = int(_492.w);\n    int _518 = (1 + (_510 & 1)) + ((_510 >> 1) & 1);\n    if (gl_VertexID >= _501)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _549;\n    for (int i = 0; i < _497; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _544 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _549 = _544.xy;\n        }\n        else\n        {\n            _549 = _544.zw;\n        }\n        int param_2 = ((int(_549.x) * _501) + gl_VertexID) * _518;\n        int param_3 = _506;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _549.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _585 = int(fa_skin[0].z);\n    if (_585 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _585;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _695;\n    if (has_prev)\n    {\n        _695 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _695 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _710 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _948 = _710.world_pos;\n    mat4 _714 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _721 = vec4(_948, 1.0);\n    fa_world_pos = _948;\n    fa_world_normal = _710.world_normal;\n    fa_world_tangent = _710.world_tangent;\n    fa_vertex_color = _710.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _721;\n    vec4 _742 = fa_retro_snap(param_6);\n    vec2 param_7 = _710.uv;\n    vec4 param_8 = _742;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_714 * _721).z;\n    fa_pre_r0 = vec3(_714[0].x, _714[1].x, _714[2].x);\n    fa_pre_r1 = vec3(_714[0].y, _714[1].y, _714[2].y);\n    fa_pre_r2 = vec3(_714[0].z, _714[1].z, _714[2].z);\n    gl_Position = _742;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_695)\n    {\n        vec4 _801 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _721).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_948 + (fa_prev_model() * _801).xyz) - (model * _801).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _284;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _284 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _284 = uv;\n    }\n    return _284;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _267 = fa_linear_to_srgb(param);\n        c = _267;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _276 = fa_srgb_to_linear(param_1);\n            c = _276;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _70;\n    if (i.front_facing)\n    {\n        _70 = i.world_normal;\n    }\n    else\n    {\n        _70 = -i.world_normal;\n    }\n    vec3 _95 = normalize(i.world_tangent.xyz - (_70 * dot(_70, i.world_tangent.xyz)));\n    vec3 _123 = normalize(((_95 * m.x) + ((cross(_70, _95) * i.world_tangent.w) * m.y)) + (_70 * m.z));\n    vec3 _126;\n    if (i.front_facing)\n    {\n        _126 = _123;\n    }\n    else\n    {\n        _126 = -_123;\n    }\n    return _126;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _329 = fa_tex_fix(param_2, param_3);\n    vec4 _1015 = base_t;\n    _1015.x = _329.x;\n    _1015.y = _329.y;\n    _1015.z = _329.z;\n    base_t = _1015;\n    vec4 _345 = (_1015 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _958 = i.world_normal;\n    vec2 _981 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _383 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_383 * 2.0) - vec3(1.0);\n        bool _390 = fa_mesh_fs_params[57].w > 0.5;\n        bool _397;\n        if (_390)\n        {\n            _397 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _397 = _390;\n        }\n        if (_397)\n        {\n            _981 = m.xy;\n        }\n        else\n        {\n            vec3 _406 = m;\n            vec2 _408 = _406.xy * fa_mesh_fs_params[6].x;\n            vec3 _1023 = _406;\n            _1023.x = _408.x;\n            _1023.y = _408.y;\n            m = _1023;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1023;\n            _958 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _439 = fa_tex_fix(param_12, param_13);\n    vec4 _1026 = mrt;\n    _1026.x = _439.x;\n    _1026.y = _439.y;\n    _1026.z = _439.z;\n    mrt = _1026;\n    vec4 _471 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _471.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _483 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _515 = fa_tex_fix(param_20, param_21);\n    float _963 = fa_mesh_fs_params[20].x;\n    float _964 = fa_mesh_fs_params[20].y;\n    float _967 = fa_mesh_fs_params[20].z;\n    float _966 = fa_mesh_fs_params[21].w;\n    float _969 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _963 *= _483.y;\n            _964 *= _483.z;\n            _966 *= _471.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _967 *= mrt.x;\n            _969 *= mrt.w;\n        }\n    }\n    return Surface(_345.xyz, _345.w, _958, clamp(fa_mesh_fs_params[5].x * _439.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _439.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_483.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _515), _963, _964, fa_mesh_fs_params[21].xyz, _966, _967, fa_mesh_fs_params[20].w, _969, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _981);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _168 = fa_dither_noise();\n        bool _171;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _171 = _168 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _171 = _168 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_171)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _829 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _829 = -_829;\n    }\n    vec2 param = fa_uv;\n    vec2 _675 = fa_retro_uv(param);\n    vec3 _685 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing);\n    Surface _690 = fa_standard_surface(param_1);\n    vec3 _853 = _690.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing);\n    Surface param_3 = _690;\n    surface(param_2, param_3);\n    _853 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _700 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _706 = normalize(_853);\n    vec3 _721 = normalize(vec3(dot(fa_pre_r0, _706), dot(fa_pre_r1, _706), dot(fa_pre_r2, _706)));\n    float _733 = _721.z;\n    vec2 e = _721.xy / vec2((abs(_721.x) + abs(_721.y)) + abs(_733));\n    if (_733 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _776 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _783;\n    if (_776)\n    {\n        _783 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _783 = _776;\n    }\n    if (_783)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_96",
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
            "inst_name": "_307",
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
            "inst_name": "_691",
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
            "inst_name": "_157",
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
            "inst_name": "_207",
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
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _285 = int(fa_skin[0].x);\n    if (_285 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _319 = _285 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _319;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _319 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _319 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _192 = cross(model[1].xyz, model[2].xyz);\n    float _196 = (dot(model[0].xyz, _192) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_192 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _196, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _196), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_93)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _93;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _434 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _434;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _434 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _434 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _576;\n    if (has_prev)\n    {\n        _576 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _576 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _591 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _834 = _591.world_pos;\n    mat4 _595 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _602 = vec4(_834, 1.0);\n    fa_world_pos = _834;\n    fa_world_normal = _591.world_normal;\n    fa_world_tangent = _591.world_tangent;\n    fa_vertex_color = _591.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _602;\n    vec4 _623 = fa_retro_snap(param_6);\n    vec2 param_7 = _591.uv;\n    vec4 param_8 = _623;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_595 * _602).z;\n    fa_pre_r0 = vec3(_595[0].x, _595[1].x, _595[2].x);\n    fa_pre_r1 = vec3(_595[0].y, _595[1].y, _595[2].y);\n    fa_pre_r2 = vec3(_595[0].z, _595[1].z, _595[2].z);\n    gl_Position = _623;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_576)\n    {\n        vec4 _683 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _602).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_834 + (fa_prev_model() * _683).xyz) - (model * _683).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _284;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _284 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _284 = uv;\n    }\n    return _284;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _267 = fa_linear_to_srgb(param);\n        c = _267;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _276 = fa_srgb_to_linear(param_1);\n            c = _276;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _70;\n    if (i.front_facing)\n    {\n        _70 = i.world_normal;\n    }\n    else\n    {\n        _70 = -i.world_normal;\n    }\n    vec3 _95 = normalize(i.world_tangent.xyz - (_70 * dot(_70, i.world_tangent.xyz)));\n    vec3 _123 = normalize(((_95 * m.x) + ((cross(_70, _95) * i.world_tangent.w) * m.y)) + (_70 * m.z));\n    vec3 _126;\n    if (i.front_facing)\n    {\n        _126 = _123;\n    }\n    else\n    {\n        _126 = -_123;\n    }\n    return _126;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _329 = fa_tex_fix(param_2, param_3);\n    vec4 _1015 = base_t;\n    _1015.x = _329.x;\n    _1015.y = _329.y;\n    _1015.z = _329.z;\n    base_t = _1015;\n    vec4 _345 = (_1015 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _958 = i.world_normal;\n    vec2 _981 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _383 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_383 * 2.0) - vec3(1.0);\n        bool _390 = fa_mesh_fs_params[57].w > 0.5;\n        bool _397;\n        if (_390)\n        {\n            _397 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _397 = _390;\n        }\n        if (_397)\n        {\n            _981 = m.xy;\n        }\n        else\n        {\n            vec3 _406 = m;\n            vec2 _408 = _406.xy * fa_mesh_fs_params[6].x;\n            vec3 _1023 = _406;\n            _1023.x = _408.x;\n            _1023.y = _408.y;\n            m = _1023;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1023;\n            _958 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _439 = fa_tex_fix(param_12, param_13);\n    vec4 _1026 = mrt;\n    _1026.x = _439.x;\n    _1026.y = _439.y;\n    _1026.z = _439.z;\n    mrt = _1026;\n    vec4 _471 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _471.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _483 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _515 = fa_tex_fix(param_20, param_21);\n    float _963 = fa_mesh_fs_params[20].x;\n    float _964 = fa_mesh_fs_params[20].y;\n    float _967 = fa_mesh_fs_params[20].z;\n    float _966 = fa_mesh_fs_params[21].w;\n    float _969 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _963 *= _483.y;\n            _964 *= _483.z;\n            _966 *= _471.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _967 *= mrt.x;\n            _969 *= mrt.w;\n        }\n    }\n    return Surface(_345.xyz, _345.w, _958, clamp(fa_mesh_fs_params[5].x * _439.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _439.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_483.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _515), _963, _964, fa_mesh_fs_params[21].xyz, _966, _967, fa_mesh_fs_params[20].w, _969, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _981);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _168 = fa_dither_noise();\n        bool _171;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _171 = _168 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _171 = _168 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_171)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _829 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _829 = -_829;\n    }\n    vec2 param = fa_uv;\n    vec2 _675 = fa_retro_uv(param);\n    vec3 _685 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing);\n    Surface _690 = fa_standard_surface(param_1);\n    vec3 _853 = _690.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing);\n    Surface param_3 = _690;\n    surface(param_2, param_3);\n    _853 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _700 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _706 = normalize(_853);\n    vec3 _721 = normalize(vec3(dot(fa_pre_r0, _706), dot(fa_pre_r1, _706), dot(fa_pre_r2, _706)));\n    float _733 = _721.z;\n    vec2 e = _721.xy / vec2((abs(_721.x) + abs(_721.y)) + abs(_733));\n    if (_733 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _776 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _783;\n    if (_776)\n    {\n        _783 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _783 = _776;\n    }\n    if (_783)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_157",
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
            "inst_name": "_207",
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
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _557 = int(fa_skin[0].y);\n    if (_557 < 0)\n    {\n        return;\n    }\n    int param = _557;\n    vec4 _566 = fa_pal_texel(param);\n    int _572 = min(int(_566.x), 64);\n    int _576 = int(_566.y);\n    int _581 = max(int(_566.z), 1);\n    int _585 = int(_566.w);\n    int _588 = _585 & 1;\n    int _589 = 1 + _588;\n    int _593 = _589 + ((_585 >> 1) & 1);\n    if (gl_VertexID >= _576)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _633;\n    for (int i = 0; i < _572; i++)\n    {\n        int param_1 = (_557 + 1) + (i >> 1);\n        vec4 _628 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _633 = _628.xy;\n        }\n        else\n        {\n            _633 = _628.zw;\n        }\n        int _651 = ((int(_633.x) * _576) + gl_VertexID) * _593;\n        int param_2 = _651;\n        int param_3 = _581;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _633.y);\n        if (shading)\n        {\n            if (_588 != 0)\n            {\n                int param_4 = _651 + 1;\n                int param_5 = _581;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _633.y);\n            }\n            if ((_585 & 2) != 0)\n            {\n                int param_6 = _651 + _589;\n                int param_7 = _581;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _633.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _710 = tangent;\n    vec3 _712 = _710.xyz + dt;\n    tangent.x = _712.x;\n    tangent.y = _712.y;\n    tangent.z = _712.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _309 = int(fa_skin[0].x);\n    if (_309 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _343 = _309 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _343;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _343 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _343 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _216 = cross(model[1].xyz, model[2].xyz);\n    float _220 = (dot(model[0].xyz, _216) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_216 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _220, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _220), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _125;\n    if (_117)\n    {\n        _125 = p.w > 0.0;\n    }\n    else\n    {\n        _125 = _117;\n    }\n    if (_125)\n    {\n        vec2 _139 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _140 = p;\n        float _143 = p.w;\n        float _154 = p.w;\n        vec2 _155 = (floor(((_140.xy / vec2(_143)) * _139) + vec2(0.5)) / _139) * _154;\n        p.x = _155.x;\n        p.y = _155.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _167;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _167 = uv * p.w;\n    }\n    else\n    {\n        _167 = uv;\n    }\n    return _167;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _458 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _458;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _458 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _458 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _739 = fa_pal_texel(param);\n    int _744 = min(int(_739.x), 64);\n    int _748 = int(_739.y);\n    int _753 = max(int(_739.z), 1);\n    int _757 = int(_739.w);\n    int _765 = (1 + (_757 & 1)) + ((_757 >> 1) & 1);\n    if (gl_VertexID >= _748)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _796;\n    for (int i = 0; i < _744; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _791 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _796 = _791.xy;\n        }\n        else\n        {\n            _796 = _791.zw;\n        }\n        int param_2 = ((int(_796.x) * _748) + gl_VertexID) * _765;\n        int param_3 = _753;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _796.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _832 = int(fa_skin[0].z);\n    if (_832 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _832;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5)) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _937;\n    if (has_prev)\n    {\n        _937 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _937 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _952 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1212 = _952.world_pos;\n    mat4 _956 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _963 = vec4(_1212, 1.0);\n    fa_world_pos = _1212;\n    fa_world_normal = _952.world_normal;\n    fa_world_tangent = _952.world_tangent;\n    fa_vertex_color = _952.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _963;\n    vec4 _984 = fa_retro_snap(param_6);\n    vec2 param_7 = _952.uv;\n    vec4 param_8 = _984;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_956 * _963).z;\n    fa_pre_r0 = vec3(_956[0].x, _956[1].x, _956[2].x);\n    fa_pre_r1 = vec3(_956[0].y, _956[1].y, _956[2].y);\n    fa_pre_r2 = vec3(_956[0].z, _956[1].z, _956[2].z);\n    gl_Position = _984;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_937)\n    {\n        vec4 _1043 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _963).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1212 + (fa_prev_model() * _1043).xyz) - (model * _1043).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    bool param_11 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_5, param_6, param_7, param_8, param_9, param_10, param_11);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _284;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _284 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _284 = uv;\n    }\n    return _284;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _267 = fa_linear_to_srgb(param);\n        c = _267;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _276 = fa_srgb_to_linear(param_1);\n            c = _276;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _70;\n    if (i.front_facing)\n    {\n        _70 = i.world_normal;\n    }\n    else\n    {\n        _70 = -i.world_normal;\n    }\n    vec3 _95 = normalize(i.world_tangent.xyz - (_70 * dot(_70, i.world_tangent.xyz)));\n    vec3 _123 = normalize(((_95 * m.x) + ((cross(_70, _95) * i.world_tangent.w) * m.y)) + (_70 * m.z));\n    vec3 _126;\n    if (i.front_facing)\n    {\n        _126 = _123;\n    }\n    else\n    {\n        _126 = -_123;\n    }\n    return _126;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _329 = fa_tex_fix(param_2, param_3);\n    vec4 _1015 = base_t;\n    _1015.x = _329.x;\n    _1015.y = _329.y;\n    _1015.z = _329.z;\n    base_t = _1015;\n    vec4 _345 = (_1015 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _958 = i.world_normal;\n    vec2 _981 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _383 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_383 * 2.0) - vec3(1.0);\n        bool _390 = fa_mesh_fs_params[57].w > 0.5;\n        bool _397;\n        if (_390)\n        {\n            _397 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _397 = _390;\n        }\n        if (_397)\n        {\n            _981 = m.xy;\n        }\n        else\n        {\n            vec3 _406 = m;\n            vec2 _408 = _406.xy * fa_mesh_fs_params[6].x;\n            vec3 _1023 = _406;\n            _1023.x = _408.x;\n            _1023.y = _408.y;\n            m = _1023;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1023;\n            _958 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _439 = fa_tex_fix(param_12, param_13);\n    vec4 _1026 = mrt;\n    _1026.x = _439.x;\n    _1026.y = _439.y;\n    _1026.z = _439.z;\n    mrt = _1026;\n    vec4 _471 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _471.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _483 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _515 = fa_tex_fix(param_20, param_21);\n    float _963 = fa_mesh_fs_params[20].x;\n    float _964 = fa_mesh_fs_params[20].y;\n    float _967 = fa_mesh_fs_params[20].z;\n    float _966 = fa_mesh_fs_params[21].w;\n    float _969 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _963 *= _483.y;\n            _964 *= _483.z;\n            _966 *= _471.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _967 *= mrt.x;\n            _969 *= mrt.w;\n        }\n    }\n    return Surface(_345.xyz, _345.w, _958, clamp(fa_mesh_fs_params[5].x * _439.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _439.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_483.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _515), _963, _964, fa_mesh_fs_params[21].xyz, _966, _967, fa_mesh_fs_params[20].w, _969, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _981);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _168 = fa_dither_noise();\n        bool _171;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _171 = _168 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _171 = _168 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_171)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _829 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _829 = -_829;\n    }\n    vec2 param = fa_uv;\n    vec2 _675 = fa_retro_uv(param);\n    vec3 _685 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing);\n    Surface _690 = fa_standard_surface(param_1);\n    vec3 _853 = _690.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing);\n    Surface param_3 = _690;\n    surface(param_2, param_3);\n    _853 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _700 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _706 = normalize(_853);\n    vec3 _721 = normalize(vec3(dot(fa_pre_r0, _706), dot(fa_pre_r1, _706), dot(fa_pre_r2, _706)));\n    float _733 = _721.z;\n    vec2 e = _721.xy / vec2((abs(_721.x) + abs(_721.y)) + abs(_733));\n    if (_733 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _776 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _783;\n    if (_776)\n    {\n        _783 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _783 = _776;\n    }\n    if (_783)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_110",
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
            "inst_name": "_306",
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
            "inst_name": "_933",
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
            "inst_name": "_157",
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
            "inst_name": "_207",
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
          },
          {
            "slot": 8,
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
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _206 = int(fa_skin[0].y);\n    if (_206 < 0)\n    {\n        return;\n    }\n    int param = _206;\n    vec4 _215 = fa_pal_texel(param);\n    int _221 = min(int(_215.x), 64);\n    int _225 = int(_215.y);\n    int _230 = max(int(_215.z), 1);\n    int _234 = int(_215.w);\n    int _237 = _234 & 1;\n    int _238 = 1 + _237;\n    int _242 = _238 + ((_234 >> 1) & 1);\n    if (gl_VertexID >= _225)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _282;\n    for (int i = 0; i < _221; i++)\n    {\n        int param_1 = (_206 + 1) + (i >> 1);\n        vec4 _277 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _282 = _277.xy;\n        }\n        else\n        {\n            _282 = _277.zw;\n        }\n        int _300 = ((int(_282.x) * _225) + gl_VertexID) * _242;\n        int param_2 = _300;\n        int param_3 = _230;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _282.y);\n        if (shading)\n        {\n            if (_237 != 0)\n            {\n                int param_4 = _300 + 1;\n                int param_5 = _230;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _282.y);\n            }\n            if ((_234 & 2) != 0)\n            {\n                int param_6 = _300 + _238;\n                int param_7 = _230;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _282.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _359 = tangent;\n    vec3 _361 = _359.xyz + dt;\n    tangent.x = _361.x;\n    tangent.y = _361.y;\n    tangent.z = _361.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _85 = cross(model[1].xyz, model[2].xyz);\n    float _90 = (dot(model[0].xyz, _85) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_85 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _90, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _90), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid main()\n{\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _448 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _493 = _448.world_pos;\n    fa_world_pos = _493;\n    fa_world_normal = _448.world_normal;\n    fa_world_tangent = _448.world_tangent;\n    fa_uv = _448.uv;\n    fa_vertex_color = _448.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_493, 1.0);\n}\n\n",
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
            "inst_name": "_146",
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
            "inst_name": "_202",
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
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _196 = int(fa_skin[0].x);\n    if (_196 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _232 = _196 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _232;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _232 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _232 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _331 = int(fa_skin[0].y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    vec4 _340 = fa_pal_texel(param);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (gl_VertexID >= _350)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _407;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        vec4 _402 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _407 = _402.xy;\n        }\n        else\n        {\n            _407 = _402.zw;\n        }\n        int _425 = ((int(_407.x) * _350) + gl_VertexID) * _367;\n        int param_2 = _425;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _407.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _425 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _407.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _425 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _407.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _484 = tangent;\n    vec3 _486 = _484.xyz + dt;\n    tangent.x = _486.x;\n    tangent.y = _486.y;\n    tangent.z = _486.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _90 = cross(model[1].xyz, model[2].xyz);\n    float _95 = (dot(model[0].xyz, _90) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_90 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _95, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _95), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid main()\n{\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_2 = p;\n    vec3 param_3 = fa_normal;\n    vec4 param_4 = fa_tangent;\n    fa_morph(param_2, param_3, param_4);\n    p = param_2;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_6 = param_2;\n    vec3 param_7 = param_3;\n    vec4 param_8 = param_4;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    VertexData _581 = fa_vertex_data(param_5, param_6, param_7, param_8, param_9, param_10);\n    vec3 _626 = _581.world_pos;\n    fa_world_pos = _626;\n    fa_world_normal = _581.world_normal;\n    fa_world_tangent = _581.world_tangent;\n    fa_uv = _581.uv;\n    fa_vertex_color = _581.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_626, 1.0);\n}\n\n",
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
            "inst_name": "_151",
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
            "inst_name": "_192",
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
    }
  }
}
