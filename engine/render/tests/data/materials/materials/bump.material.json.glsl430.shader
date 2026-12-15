{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "14911ea5853d7589e5a4aa9c397a8a56377cc5d02d84e86220e3280e5445d13c",
  "slang": "glsl430",
  "params": [
    "lift"
  ],
  "textures": [
    "height"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_material_vs[1];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _306 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _447 = _306.uv;\n    VertexData param_6 = _306;\n    vertex(param_6);\n    _447 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _339 = fa_retro_snap(param_7);\n    vec2 param_8 = _447;\n    vec4 param_9 = _339;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _339;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4972[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[61];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D height_height_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8119;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8119 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8119 = uv;\n    }\n    return _8119;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1638 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1645;\n    if (!_1638)\n    {\n        _1645 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1645 = _1638;\n    }\n    bool _1653;\n    if (!_1645)\n    {\n        _1653 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1653 = _1645;\n    }\n    bool _1660;\n    if (!_1653)\n    {\n        _1660 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1660 = _1653;\n    }\n    bool _1667;\n    if (!_1660)\n    {\n        _1667 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1667 = _1660;\n    }\n    if (_1667)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1677 = vec4(world_pos, 1.0);\n    float _1683 = dot(fa_mesh_fs_params[16], _1677);\n    if (!(_1683 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1705 = vec2(dot(fa_mesh_fs_params[14], _1677), dot(fa_mesh_fs_params[15], _1677)) / vec2(_1683);\n    int _1709 = int(fa_mesh_fs_params[18].x);\n    int _1713 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1713) + clamp(int(floor(((_1705.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1713 - 1)) * _1709)) + clamp(int(floor(((_1705.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1709 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1789 = fa_cluster_texel(param);\n    return ivec2(int(_1789.x), int(_1789.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6901 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6904 = fwidth(_6901);\n    bool _6907 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6914;\n    if (!_6907)\n    {\n        _6914 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6914 = _6907;\n    }\n    if (_6914)\n    {\n        fa_rt_slope = min(1.5 * _6904, 0.100000001490116119384765625 * _6901);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6930 = fa_cluster_lookup(param);\n    fa_cl_slot = _6930.x;\n    fa_cl_local = _6930.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8103 = fa_linear_to_srgb(param);\n        c = _8103;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8111 = fa_srgb_to_linear(param_1);\n            c = _8111;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _583;\n    if (i.front_facing)\n    {\n        _583 = i.world_normal;\n    }\n    else\n    {\n        _583 = -i.world_normal;\n    }\n    vec3 _607 = normalize(i.world_tangent.xyz - (_583 * dot(_583, i.world_tangent.xyz)));\n    vec3 _634 = normalize(((_607 * m.x) + ((cross(_583, _607) * i.world_tangent.w) * m.y)) + (_583 * m.z));\n    vec3 _637;\n    if (i.front_facing)\n    {\n        _637 = _634;\n    }\n    else\n    {\n        _637 = -_634;\n    }\n    return _637;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8251 = fa_tex_fix(param_2, param_3);\n    vec4 _11462 = base_t;\n    _11462.x = _8251.x;\n    _11462.y = _8251.y;\n    _11462.z = _8251.z;\n    base_t = _11462;\n    vec4 _8265 = (_11462 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11189 = i.world_normal;\n    vec2 _11212 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8300 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8300 * 2.0) - vec3(1.0);\n        bool _8307 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8314;\n        if (_8307)\n        {\n            _8314 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8314 = _8307;\n        }\n        if (_8314)\n        {\n            _11212 = m.xy;\n        }\n        else\n        {\n            vec3 _8323 = m;\n            vec2 _8325 = _8323.xy * fa_mesh_fs_params[6].x;\n            vec3 _11470 = _8323;\n            _11470.x = _8325.x;\n            _11470.y = _8325.y;\n            m = _11470;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11470;\n            _11189 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8355 = fa_tex_fix(param_12, param_13);\n    vec4 _11473 = mrt;\n    _11473.x = _8355.x;\n    _11473.y = _8355.y;\n    _11473.z = _8355.z;\n    mrt = _11473;\n    vec4 _8385 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8385.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8396 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8428 = fa_tex_fix(param_20, param_21);\n    float _11194 = fa_mesh_fs_params[20].x;\n    float _11195 = fa_mesh_fs_params[20].y;\n    float _11198 = fa_mesh_fs_params[20].z;\n    float _11197 = fa_mesh_fs_params[21].w;\n    float _11200 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11194 *= _8396.y;\n            _11195 *= _8396.z;\n            _11197 *= _8385.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11198 *= mrt.x;\n            _11200 *= mrt.w;\n        }\n    }\n    return Surface(_8265.xyz, _8265.w, _11189, clamp(fa_mesh_fs_params[5].x * _8355.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8355.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8396.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8428), _11194, _11195, fa_mesh_fs_params[21].xyz, _11197, _11198, fa_mesh_fs_params[20].w, _11200, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11212);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1869 = rect.zw - rect.xy;\n    vec2 _1873 = _1869 * atlas;\n    vec2 _1877 = ddx * _1873;\n    vec2 _1881 = ddy * _1873;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1869), clamp(0.5 * log2(max(max(dot(_1877, _1877), dot(_1881, _1881)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1914 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1921;\n    if (!_1914)\n    {\n        _1921 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1921 = _1914;\n    }\n    if (_1921)\n    {\n        return;\n    }\n    vec3 _1927 = dFdx(world_pos);\n    vec3 _1930 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1934 = fa_cluster_texel(param);\n    int _1938 = int(_1934.w);\n    if (_1938 < 1)\n    {\n        return;\n    }\n    int _1948 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1948;\n    vec4 _1952 = fa_light_texel(param_1);\n    vec2 _1955 = _1952.yz;\n    int _1959 = int(_1952.w);\n    int param_2 = _1948 + 1;\n    vec4 _1964 = fa_light_texel(param_2);\n    float _1965 = _1964.x;\n    int _1971 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1975 = int(_1934.z);\n    vec3 _2240;\n    for (int k = 0; k < _1938; k++)\n    {\n        int _1988 = _1975 + k;\n        int param_3 = _1959 + (_1988 >> 2);\n        int _2005 = (_1948 + 2) + (int(fa_light_texel(param_3)[_1988 & 3]) * 7);\n        int param_4 = _2005 + 6;\n        vec4 _2010 = fa_light_texel(param_4);\n        if (((int(_2010.w + 0.5) >> _1971) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2005;\n        vec4 _2025 = fa_light_texel(param_5);\n        int param_6 = _2005 + 1;\n        vec4 _2030 = fa_light_texel(param_6);\n        int param_7 = _2005 + 2;\n        vec4 _2035 = fa_light_texel(param_7);\n        vec3 _2038 = _2025.xyz;\n        float _2043 = dot(_2038, world_pos) + _2025.w;\n        vec3 _2045 = _2030.xyz;\n        float _2050 = dot(_2045, world_pos) + _2030.w;\n        vec3 _2052 = _2035.xyz;\n        float _2057 = dot(_2052, world_pos) + _2035.w;\n        bool _2062 = abs(_2043) > 0.5;\n        bool _2070;\n        if (!_2062)\n        {\n            _2070 = abs(_2050) > 0.5;\n        }\n        else\n        {\n            _2070 = _2062;\n        }\n        bool _2078;\n        if (!_2070)\n        {\n            _2078 = abs(_2057) > 0.5;\n        }\n        else\n        {\n            _2078 = _2070;\n        }\n        if (_2078)\n        {\n            continue;\n        }\n        float _2093 = clamp(dot(geo_normal, normalize(_2052)) * _2010.z, 0.0, 1.0);\n        if (_2093 <= 0.0)\n        {\n            continue;\n        }\n        float _2113 = (clamp((0.5 - abs(_2057)) * 10.0, 0.0, 1.0) * _2093) * _2010.x;\n        vec2 _2121 = vec2(_2043 + 0.5, 0.5 - _2050);\n        vec2 _2131 = vec2(dot(_2038, _1927), dot(_2045, _1927));\n        vec2 _2141 = vec2(dot(_2038, _1930), dot(_2045, _1930));\n        int param_8 = _2005 + 5;\n        vec4 _2146 = fa_light_texel(param_8);\n        int param_9 = _2005 + 3;\n        vec4 _2151 = fa_light_texel(param_9);\n        int param_10 = _2005 + 4;\n        vec4 _2156 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2146.xyz;\n        bool _2166 = _2151.z > _2151.x;\n        if (_2166)\n        {\n            vec4 param_11 = _2151;\n            vec2 param_12 = _2121;\n            vec2 param_13 = _1955;\n            vec2 param_14 = _2131;\n            vec2 param_15 = _2141;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1965 > 0.5) && (_1965 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2192 = fa_dc_to_linear(param_16);\n                vec4 _11289 = tx;\n                _11289.x = _2192.x;\n                _11289.y = _2192.y;\n                _11289.z = _2192.z;\n                tx = _11289;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2113 * tex_a) * _2146.w, 0.0, 1.0)));\n        if (_2156.z > _2156.x)\n        {\n            vec4 param_17 = _2156;\n            vec2 param_18 = _2121;\n            vec2 param_19 = _1955;\n            vec2 param_20 = _2131;\n            vec2 param_21 = _2141;\n            vec4 _2236 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1965 > 1.5)\n            {\n                vec3 param_22 = _2236.xyz;\n                vec3 _2246 = fa_dc_to_srgb(param_22);\n                _2240 = _2246;\n            }\n            else\n            {\n                _2240 = _2236.xyz;\n            }\n            vec3 _2255 = (_2240 * 2.0) - vec3(1.0);\n            vec2 _2260 = _2255.xy * _2010.y;\n            vec3 _2282 = (normalize(_2038) * _2260.x) + (normalize(_2045) * _2260.y);\n            vec3 _2285 = normalize(normal);\n            normal = normalize(mix(_2285, normalize((_2285 * max(_2255.z, 0.0500000007450580596923828125)) + (_2282 - (_2285 * dot(_2285, _2282)))), vec3(clamp(_2113 * (_2166 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8706 = ix < org.x;\n    bool _8715;\n    if (!_8706)\n    {\n        _8715 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8715 = _8706;\n    }\n    bool _8723;\n    if (!_8715)\n    {\n        _8723 = iz < org.y;\n    }\n    else\n    {\n        _8723 = _8715;\n    }\n    bool _8732;\n    if (!_8723)\n    {\n        _8732 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8732 = _8723;\n    }\n    if (_8732)\n    {\n        return 0.0;\n    }\n    int _8742 = ((ix & 31) * 32) + (iz & 31);\n    int _8747 = base + (_8742 >> 2);\n    vec4 _8758 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8747 & 1023, _8747 >> 10), 0);\n    int _8761 = _8742 & 3;\n    float _8765;\n    if (_8761 == 0)\n    {\n        _8765 = _8758.x;\n    }\n    else\n    {\n        float _8773;\n        if (_8761 == 1)\n        {\n            _8773 = _8758.y;\n        }\n        else\n        {\n            float _8781;\n            if (_8761 == 2)\n            {\n                _8781 = _8758.z;\n            }\n            else\n            {\n                _8781 = _8758.w;\n            }\n            _8773 = _8781;\n        }\n        _8765 = _8773;\n    }\n    return float(y < (_8765 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[60].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8811 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8816 = _8811.xz - vec2(0.5);\n    vec2 _8819 = floor(_8816);\n    vec2 _8823 = _8816 - _8819;\n    int _8827 = int(_8819.x);\n    int _8831 = int(_8819.y);\n    int _8835 = int(fa_mesh_fs_params[60].x);\n    ivec2 _8843 = ivec2(int(fa_mesh_fs_params[60].y), int(fa_mesh_fs_params[60].z));\n    int param = _8827;\n    int param_1 = _8831;\n    float _8851 = _8811.y;\n    float param_2 = _8851;\n    int param_3 = _8835;\n    ivec2 param_4 = _8843;\n    int _8859 = _8827 + 1;\n    int param_5 = _8859;\n    int param_6 = _8831;\n    float param_7 = _8851;\n    int param_8 = _8835;\n    ivec2 param_9 = _8843;\n    int _8873 = _8831 + 1;\n    int param_10 = _8827;\n    int param_11 = _8873;\n    float param_12 = _8851;\n    int param_13 = _8835;\n    ivec2 param_14 = _8843;\n    int param_15 = _8859;\n    int param_16 = _8873;\n    float param_17 = _8851;\n    int param_18 = _8835;\n    ivec2 param_19 = _8843;\n    float _8903 = _8823.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8903), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8903), _8823.y));\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8544 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8554 = _8544 + vec3(dot(_8544, _8544.yzx + vec3(33.3300018310546875)));\n    return fract((_8554.x + _8554.y) * _8554.z);\n}\n\nfloat fa_vnoise(vec2 p)\n{\n    vec2 _8568 = floor(p);\n    vec2 _8571 = fract(p);\n    vec2 _8579 = (_8571 * _8571) * (vec2(3.0) - (_8571 * 2.0));\n    vec2 param = _8568;\n    vec2 param_1 = _8568 + vec2(1.0, 0.0);\n    float _8588 = _8579.x;\n    vec2 param_2 = _8568 + vec2(0.0, 1.0);\n    vec2 param_3 = _8568 + vec2(1.0);\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8588), mix(fa_hash21(param_2), fa_hash21(param_3), _8588), _8579.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain)\n{\n    vec2 _8608 = xz * 3.0;\n    vec2 _8611 = floor(_8608);\n    vec2 param = _8611 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8629 = fract(_8608) - vec2(0.5);\n    vec2 param_1 = _8611 + vec2(3.0);\n    vec2 param_2 = _8611 + vec2(29.0);\n    vec2 _8647 = _8629 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8611 + vec2(17.0);\n    float _8659 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8662 = length(_8647);\n    float _8667 = _8662 - (_8659 * 0.3499999940395355224609375);\n    return (_8647 / vec2(max(_8662, 9.9999997473787516355514526367188e-05))) * (sin(_8667 * 70.0) * (((1.0 - _8659) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8667)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8629.x), abs(_8629.y)))));\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8919 = clamp(fa_mesh_fs_params[58].x, 0.0, 1.0);\n    float wet = _8919;\n    float _8923 = clamp(fa_mesh_fs_params[58].y, 0.0, 1.0);\n    float snow = _8923;\n    float _8927 = clamp(fa_mesh_fs_params[58].w, 0.0, 1.0);\n    float pud = _8927;\n    if (((_8919 <= 0.0) && (_8923 <= 0.0)) && (_8927 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8943 = 1.0 - fa_shelter(param);\n    float _8945 = wet;\n    float _8946 = _8945 * _8943;\n    wet = _8946;\n    float _8948 = snow;\n    float _8949 = _8948 * _8943;\n    snow = _8949;\n    float _8951 = pud;\n    float _8952 = _8951 * _8943;\n    pud = _8952;\n    if (((_8946 <= 0.0) && (_8949 <= 0.0)) && (_8952 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8967 = s.normal;\n    float _8971 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8967).y);\n    float _8974 = s.metallic;\n    float _8976 = 1.0 - clamp(_8974, 0.0, 1.0);\n    float _8980 = 1.0 - _8971;\n    float _8981 = wet * _8980;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8981) * _8976));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8981);\n    float _9004 = (0.300000011920928955078125 * _8981) * _8976;\n    if (_9004 > s.clearcoat)\n    {\n        s.clearcoat = _9004;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9017;\n    if (pud > 0.0)\n    {\n        _9017 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9017 = 0.0;\n    }\n    if (_9017 > 0.0)\n    {\n        vec2 param_1 = fa_world_pos.xz * 0.4000000059604644775390625;\n        vec2 param_2 = (fa_world_pos.xz * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float _9063 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1) * 0.64999997615814208984375) + (fa_vnoise(param_2) * 0.3499999940395355224609375))) * _9017) * _8980;\n        if (_9063 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9063));\n            float _9078 = clamp(fa_mesh_fs_params[59].x, 0.0, 1.0);\n            if (_9078 > 0.0)\n            {\n                vec2 param_3 = fa_world_pos.xz;\n                float param_4 = _9078;\n                vec2 _9088 = fa_ripples(param_3, param_4);\n                n += (vec3(_9088.x, 0.0, _9088.y) * _9063);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9063));\n            s.metallic *= (1.0 - _9063);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9063);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9063);\n            s.clearcoat = max(s.clearcoat, _9063);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8971 * 0.949999988079071044921875));\n    s.metallic *= _8980;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8971);\n    s.clearcoat *= _8980;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4897 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4905 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4908 = int(_4897);\n    int _4911 = int(_4905);\n    float _4921 = _4905 - float(_4911);\n    int _4976 = (_4908 * 9) + _4911;\n    int _4996 = ((_4908 + 1) * 9) + _4911;\n    return mix(mix(_4972[_4976], _4972[_4976 + 1], _4921), mix(_4972[_4996], _4972[_4996 + 1], _4921), _4897 - float(_4908));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11098 = false;\n    float _11099 = 1.0;\n    float _11100 = 1.0;\n    float _11101 = 1.0;\n    float _11102 = 0.0;\n    float _11103 = 0.0;\n    float _11104 = 0.0;\n    float _11105 = 0.0;\n    float _11107 = 1.0;\n    bool _11108 = false;\n    vec3 _11109 = vec3(0.0);\n    float _11110 = 1.0;\n    float _11111 = 1.0;\n    float _11112 = 1.0;\n    float _11113 = 0.0;\n    float _11114 = 0.0;\n    vec3 _11115 = vec3(1.0, 0.0, 0.0);\n    vec3 _11116 = vec3(0.0, 0.0, 1.0);\n    float _11117 = 1.0;\n    float _11118 = 1.0;\n    bool _11119 = false;\n    float _11120 = 0.0;\n    vec3 _11121 = vec3(1.0, 0.0, 0.0);\n    float _11122 = 0.0;\n    float _11123 = 0.0;\n    vec3 _11124 = vec3(1.0);\n    float _11125 = 0.0;\n    float _5056 = clamp(s.specular, 0.0, 1.0);\n    float _5060 = clamp(s.ior, 1.0, 3.0);\n    bool _5065 = (_5056 != 1.0) || (_5060 != 1.5);\n    bool _5074;\n    if (!_5065)\n    {\n        _5074 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5074 = _5065;\n    }\n    if (_5074)\n    {\n        float _5082 = (_5060 - 1.0) / (_5060 + 1.0);\n        f0 = mix(min(vec3(_5082 * _5082) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5056, s.albedo, vec3(metallic));\n        _11099 = mix(_5056, 1.0, metallic);\n        _11098 = true;\n    }\n    float _5109 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5109 > 0.0)\n    {\n        float _5117 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11102 = _5109;\n        _11103 = _5117;\n        float _5124 = _5117 * _5117;\n        _11104 = _5124;\n        _11105 = _5124 * _5124;\n        float _5136 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11107 = _5136;\n        _11100 = 1.0 - (_5109 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5136, 0.0, 1.0), 5.0))));\n        _11098 = true;\n    }\n    vec3 _5155 = max(s.sheen_color, vec3(0.0));\n    float _5164 = max(_5155.x, max(_5155.y, _5155.z));\n    if (_5164 > 0.0)\n    {\n        float _5172 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11108 = true;\n        _11109 = _5155;\n        _11110 = _5172;\n        _11111 = _5172 * _5172;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5172;\n        float _5189 = fa_sheen_albedo(param, param_1);\n        _11113 = _5189;\n        _11112 = 1.0 - min(_5164 * _5189, 1.0);\n        _11098 = true;\n    }\n    _11101 = _11100 * _11112;\n    float _5208 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5208 != 0.0)\n    {\n        vec3 _5223 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5223;\n        if (dot(_5223, _5223) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5235 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5235.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5235.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5235.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5239 = t;\n        vec3 _5240 = normalize(_5239);\n        t = _5240;\n        vec3 _5265 = normalize((_5240 * cos(s.anisotropy_rotation)) + ((cross(n, _5240) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11115 = _5265;\n        _11116 = cross(n, _5265);\n        float _5275 = roughness * roughness;\n        float _5281 = mix(_5275, 1.0, _5208 * _5208);\n        bool _5283 = _5208 > 0.0;\n        _11117 = _5283 ? _5281 : _5275;\n        _11118 = _5283 ? _5275 : _5281;\n        _11114 = _5208;\n        _11098 = true;\n    }\n    float _5300 = clamp(s.hair, 0.0, 1.0);\n    if (_5300 > 0.0)\n    {\n        vec3 _5315 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5315;\n        if (dot(_5315, _5315) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5326 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5326.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5326.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5326.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5330 = t_1;\n        vec3 _5331 = normalize(_5330);\n        t_1 = _5331;\n        vec3 _5340 = cross(n, _5331) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11121 = normalize((t_1 * s.hair_flow.x) + (_5340 * s.hair_flow.y));\n        }\n        else\n        {\n            _11121 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5340 * sin(s.anisotropy_rotation)));\n        }\n        _11119 = true;\n        _11120 = _5300;\n        _11122 = clamp(s.hair_shift, -1.0, 1.0);\n        _11123 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11124 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11125 = clamp(s.hair_wrap, 0.0, 1.0) * _5300;\n        _11098 = true;\n    }\n    return FaLayers(_11098, _11099, _11100, _11101, _11102, _11103, _11104, _11105, i.world_normal, _11107, _11108, _11109, _11110, _11111, _11112, _11113, _11114, _11115, _11116, _11117, _11118, _11119, _11120, _11121, _11122, _11123, _11124, _11125);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4052 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4052;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[58].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4708 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4713 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4708 > 0.0005000000237487256526947021484375)\n    {\n        if (_4713)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4708;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4708;\n        }\n    }\n    bool _4764 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4764)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4795 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4795)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4713 || _4764) || _4795)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4072 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4075 = _4072.x;\n    float _4077 = _4072.z;\n    vec2 e = vec2(_4075, _4077);\n    if (_4072.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4077)) * ((_4075 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4075)) * ((_4077 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9177 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9182 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9187 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9192 = fa_light_texel(param_3);\n    bool _9195 = _9192.z < 0.5;\n    bool _9203;\n    if (!_9195)\n    {\n        _9203 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9203 = _9195;\n    }\n    if (_9203)\n    {\n        return vec3(0.0);\n    }\n    float _9210 = max(_9177.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9213 = _9182.xyz;\n    vec3 _9217 = _9177.xyz;\n    vec3 _9221 = (fa_world_pos - _9217) / vec3(_9210);\n    vec3 _9230 = min(_9221 + vec3(0.5), (_9213 - vec3(0.5)) - _9221);\n    float _9239 = min(_9230.x, min(_9230.y, _9230.z));\n    if (!(_9239 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9254 = _9213 - vec3(1.0);\n    vec3 _9255 = clamp(_9221, vec3(0.0), _9254);\n    vec3 _9263 = min(floor(_9255), max(_9213 - vec3(2.0), vec3(0.0)));\n    vec3 _9267 = _9255 - _9263;\n    vec3 _9278 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9210));\n    int _9283 = int(_9187.y + 0.5);\n    float _9288 = 0.3257350027561187744140625 * n.y;\n    float _9292 = 0.3257350027561187744140625 * n.z;\n    float _9296 = 0.3257350027561187744140625 * n.x;\n    float _9303 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9310 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9319 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9326 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9339 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9346 = 8 + int(_9192.w);\n    float _9373;\n    float _9386;\n    float _9400;\n    for (int k = 0; k < _9346; k++)\n    {\n        float _9359 = float(k & 1);\n        float _9363 = float((k >> 1) & 1);\n        float _9367 = float((k >> 2) & 1);\n        if (_9359 > 0.5)\n        {\n            _9373 = _9267.x;\n        }\n        else\n        {\n            _9373 = 1.0 - _9267.x;\n        }\n        if (_9363 > 0.5)\n        {\n            _9386 = _9267.y;\n        }\n        else\n        {\n            _9386 = 1.0 - _9267.y;\n        }\n        if (_9367 > 0.5)\n        {\n            _9400 = _9267.z;\n        }\n        else\n        {\n            _9400 = 1.0 - _9267.z;\n        }\n        float _9410 = (_9373 * _9386) * _9400;\n        if (!(_9410 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9423 = min(_9263 + vec3(_9359, _9363, _9367), _9254);\n        int _9443 = int(((_9187.x + _9423.x) + (_9182.x * (_9423.y + (_9182.y * _9423.z)))) + 0.5);\n        vec2 _9458 = vec2(float(_9443 % _9283) * 10.0, 1024.0 + (float(_9443 / _9283) * 11.0));\n        vec2 param_4 = _9458 + vec2(9.5, 10.5);\n        vec4 _9466 = fa_gi_fetch(param_4);\n        bool _9469 = _9466.y < 0.5;\n        bool _9478;\n        if (!_9469)\n        {\n            _9478 = _9466.x > _9192.y;\n        }\n        else\n        {\n            _9478 = _9469;\n        }\n        if (_9478)\n        {\n            continue;\n        }\n        vec3 _9490 = _9278 - (_9217 + (_9423 * _9210));\n        float _9493 = length(_9490);\n        vec3 _9499 = _9490 / vec3(max(_9493, 9.9999997473787516355514526367188e-05));\n        float _9509 = max(9.9999997473787516355514526367188e-05, (dot(-_9499, n) + 1.0) * 0.5);\n        float w = _9410 * (_9509 * _9509);\n        vec3 param_5 = _9499;\n        vec2 param_6 = (_9458 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9528 = fa_gi_fetch(param_6);\n        float _9535 = _9493 / max(_9187.z, 9.9999997473787516355514526367188e-05);\n        float _9538 = _9528.x;\n        if (_9535 > _9538)\n        {\n            float _9551 = max(_9528.y - (_9538 * _9538), 0.0);\n            float _9556 = _9535 - _9538;\n            float _9565 = _9551 / max(_9551 + (_9556 * _9556), 9.9999999600419720025001879548654e-13);\n            w *= ((_9565 * _9565) * _9565);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9458 + vec2(0.5, 10.5);\n        vec2 param_8 = _9458 + vec2(1.5, 10.5);\n        vec2 param_9 = _9458 + vec2(2.5, 10.5);\n        vec2 param_10 = _9458 + vec2(3.5, 10.5);\n        vec2 param_11 = _9458 + vec2(4.5, 10.5);\n        vec2 param_12 = _9458 + vec2(5.5, 10.5);\n        vec2 param_13 = _9458 + vec2(6.5, 10.5);\n        vec2 param_14 = _9458 + vec2(7.5, 10.5);\n        vec2 param_15 = _9458 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9288)) + (fa_gi_fetch(param_9).xyz * _9292)) + (fa_gi_fetch(param_10).xyz * _9296)) + (fa_gi_fetch(param_11).xyz * _9303)) + (fa_gi_fetch(param_12).xyz * _9310)) + (fa_gi_fetch(param_13).xyz * _9319)) + (fa_gi_fetch(param_14).xyz * _9326)) + (fa_gi_fetch(param_15).xyz * _9339)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9239 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9689;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9689 = _9192.x;\n    }\n    else\n    {\n        _9689 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9187.w * _9689);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9713 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9718 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9723 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9723) && (k < 8); k++)\n    {\n        int param = _9718 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9713;\n        vec3 _9748 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9753 = param_3 * left;\n        acc += (_9748 * _9753);\n        left -= _9753;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9782 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9782;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9824 = vec4(fa_world_pos, 1.0);\n        vec2 _9843 = vec2(dot(fa_mesh_fs_params[26], _9824), dot(fa_mesh_fs_params[27], _9824)) / vec2(max(dot(fa_mesh_fs_params[28], _9824), 9.9999997473787516355514526367188e-05));\n        float _9852;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9852 = (_9843.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9852 = 0.5 - (_9843.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9843.x * 0.5) + 0.5, _9852) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6871;\n    if (fa_lm.z > 0.5)\n    {\n        _6871 = 0.0;\n    }\n    else\n    {\n        _6871 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6882 = _6871 < 1.0;\n    bool _6888;\n    if (_6882)\n    {\n        int param = li;\n        _6888 = fa_light_baked(param);\n    }\n    else\n    {\n        _6888 = _6882;\n    }\n    return _6888 ? _6871 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _887 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _900 = (c - (ru * hx)) - p;\n        vec3 _906 = ru * (2.0 * hx);\n        float _912 = max(dot(_906, _906), 9.9999999392252902907785028219223e-09);\n        float _916 = dot(_900, _906);\n        float t = clamp((-_916) / _912, 0.0, 1.0);\n        if (_887)\n        {\n            float _931 = dot(r, _906);\n            float _937 = _912 - (_931 * _931);\n            if (abs(_937) > (9.9999997473787516355514526367188e-06 * _912))\n            {\n                t = clamp(((dot(r, _900) * _931) - _916) / _937, 0.0, 1.0);\n            }\n        }\n        return (p + _900) + (_906 * t);\n    }\n    vec3 q = p;\n    float _969 = dot(r, axis);\n    bool _977;\n    if (_887)\n    {\n        _977 = abs(_969) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _977 = _887;\n    }\n    if (_977)\n    {\n        float _987 = dot(c - p, axis) / _969;\n        if (_987 > 0.0)\n        {\n            q = p + (r * _987);\n        }\n    }\n    vec3 _1000 = q - c;\n    vec2 xy = vec2(dot(_1000, ru), dot(_1000, uu));\n    if (shape > 0.5)\n    {\n        float _1015 = length(xy);\n        if (_1015 > hx)\n        {\n            xy *= (hx / _1015);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _649 = abs(d);\n    float _651 = _649.x;\n    float _653 = _649.y;\n    bool _654 = _651 >= _653;\n    bool _662;\n    if (_654)\n    {\n        _662 = _651 >= _649.z;\n    }\n    else\n    {\n        _662 = _654;\n    }\n    int _663;\n    if (_662)\n    {\n        _663 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _677;\n        if (_653 >= _649.z)\n        {\n            _677 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _677 = (d.z > 0.0) ? 4 : 5;\n        }\n        _663 = _677;\n    }\n    return _663;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _807 = dot(d, right);\n    float _811 = dot(d, up);\n    float _822;\n    if (((_807 * _807) + (_811 * _811)) > 1.0000000133514319600180897396058e-10)\n    {\n        _822 = atan(_811, _807) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _822 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_822 - floor(_822)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1053 = fa_light_base(param);\n    bool _1057 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1053;\n    vec4 _1061 = fa_light_texel(param_1);\n    int param_2 = _1053 + 1;\n    vec4 _1066 = fa_light_texel(param_2);\n    float _1069 = _1066.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1081 = _1057 && (_1069 > 2.5);\n    fa_light_is_area = _1081;\n    bool _1083 = _1069 < 0.5;\n    vec3 l;\n    if (_1083)\n    {\n        l = normalize(_1061.xyz);\n        if (_1057)\n        {\n            int param_3 = _1053 + 6;\n            vec4 _1097 = fa_light_texel(param_3);\n            if (_1097.z > 0.5)\n            {\n                int param_4 = _1053 + 4;\n                vec4 _1107 = fa_light_texel(param_4);\n                int param_5 = _1053 + 5;\n                vec4 _1112 = fa_light_texel(param_5);\n                vec2 param_6 = _1097.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1107.xyz) * _1107.w, (-dot(world_pos, _1112.xyz)) * _1112.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1142 = _1061.xyz;\n        vec3 _1144 = _1142 - world_pos;\n        vec3 to_light = _1144;\n        float _1147 = length(_1144);\n        float reach = _1147;\n        bool front = true;\n        if (_1081)\n        {\n            int param_8 = _1053 + 7;\n            reach = max(_1147 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1053 + 4;\n            vec4 _1171 = fa_light_texel(param_9);\n            int param_10 = _1053 + 5;\n            vec4 _1176 = fa_light_texel(param_10);\n            int param_11 = _1053 + 6;\n            vec4 _1181 = fa_light_texel(param_11);\n            float _1182 = _1181.w;\n            int param_12 = _1053 + 2;\n            vec3 _1189 = normalize(fa_light_texel(param_12).xyz);\n            bool _1191 = _1182 > 1.5;\n            bool _1199;\n            if (!_1191)\n            {\n                _1199 = dot(_1189, to_light) < 0.0;\n            }\n            else\n            {\n                _1199 = _1191;\n            }\n            front = _1199;\n            vec3 r = vec3(0.0);\n            vec3 _1208 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1212 = dot(n, n) > 0.5;\n            bool _1220;\n            if (_1212)\n            {\n                _1220 = dot(_1208, _1208) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1220 = _1212;\n            }\n            if (_1220)\n            {\n                r = reflect(-normalize(_1208), normalize(n));\n            }\n            vec3 param_13 = _1142;\n            vec3 param_14 = _1189;\n            vec3 param_15 = _1171.xyz;\n            vec3 param_16 = _1176.xyz;\n            float param_17 = _1171.w;\n            float param_18 = _1176.w;\n            float param_19 = _1182;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1256 = length(to_light);\n        dist = _1256;\n        l = to_light / vec3(max(_1256, 9.9999997473787516355514526367188e-05));\n        float _1270 = reach / max(_1061.w, 0.001000000047497451305389404296875);\n        float _1276 = clamp(1.0 - (_1270 * _1270), 0.0, 1.0);\n        float _1278;\n        if (front)\n        {\n            _1278 = _1276 * _1276;\n        }\n        else\n        {\n            _1278 = 0.0;\n        }\n        atten = _1278;\n        bool _1289 = _1069 < 2.5;\n        if ((_1069 > 1.5) && _1289)\n        {\n            int param_22 = _1053 + 2;\n            vec4 _1297 = fa_light_texel(param_22);\n            float _1307 = _1297.w;\n            int param_23 = _1053 + 3;\n            vec4 _1312 = fa_light_texel(param_23);\n            float _1313 = _1312.x;\n            float cos_inner = _1313;\n            if (_1313 > 1.5)\n            {\n                cos_inner = mix(_1307, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1307, cos_inner, dot(-l, normalize(_1297.xyz)));\n        }\n        if (_1057 && (_1069 < 1.5))\n        {\n            int param_24 = _1053 + 6;\n            vec4 _1337 = fa_light_texel(param_24);\n            if (_1337.z > 0.5)\n            {\n                vec3 _1345 = -to_light;\n                int param_25 = _1053 + 4;\n                int param_26 = _1053 + 5;\n                vec3 _1359 = fa_light_texel(param_25).xyz;\n                vec3 _1363 = fa_light_texel(param_26).xyz;\n                vec3 _1372 = vec3(dot(_1345, _1359), dot(_1345, _1363), dot(_1345, cross(_1359, _1363)));\n                vec3 param_27 = _1372;\n                int _1376 = fa_cube_face(param_27);\n                int param_28 = _1376;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1403 = vec2(dot(_1372, cross(param_29, param_30)), dot(_1372, param_30)) / vec2(max(dot(_1372, param_29), 9.9999997473787516355514526367188e-05));\n                int _1407 = _1376 / 3;\n                vec2 param_31 = _1337.xy + (vec2(float(_1376 - (_1407 * 3)), float(_1407)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1403.x), 0.5 - (0.5 * _1403.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1053 + 7;\n            vec4 _1437 = fa_light_texel(param_33);\n            if (_1437.z > 0.5)\n            {\n                int param_34 = _1053 + 2;\n                int param_35 = _1053 + 4;\n                int param_36 = _1053 + 5;\n                vec2 param_37 = _1437.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1057 && _1289)\n            {\n                int param_42 = _1053 + 6;\n                vec4 _1484 = fa_light_texel(param_42);\n                int param_43 = _1053 + 7;\n                vec4 _1489 = fa_light_texel(param_43);\n                bool _1492 = _1484.z > 0.5;\n                bool _1499;\n                if (!_1492)\n                {\n                    _1499 = _1489.z > 0.5;\n                }\n                else\n                {\n                    _1499 = _1492;\n                }\n                if (_1499)\n                {\n                    int param_44 = _1053 + 2;\n                    vec4 _1506 = fa_light_texel(param_44);\n                    vec3 _1510 = normalize(_1506.xyz);\n                    int param_45 = _1053 + 4;\n                    vec4 _1515 = fa_light_texel(param_45);\n                    int param_46 = _1053 + 5;\n                    vec4 _1520 = fa_light_texel(param_46);\n                    if (_1492)\n                    {\n                        vec3 _1528 = -to_light;\n                        float _1535 = _1506.w;\n                        float _1551 = 0.5 / max(dot(_1528, _1510) * (sqrt(max(1.0 - (_1535 * _1535), 0.0)) / max(_1535, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1484.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1528, _1515.xyz) * _1551), 0.5 - (dot(_1528, _1520.xyz) * _1551));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1489.z > 0.5)\n                    {\n                        vec2 param_49 = _1489.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1510;\n                        vec3 param_52 = _1515.xyz;\n                        vec3 param_53 = _1520.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11086 = _1066.xyz * atten;\n    if (_1057)\n    {\n        _11086 *= fa_light_tint;\n    }\n    int _1620;\n    if (_1083)\n    {\n        _1620 = 0;\n    }\n    else\n    {\n        _1620 = ((_1069 > 1.5) && (_1069 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11086, atten, 1.0, dist, _1620);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2352;\n    if (i == 0)\n    {\n        _2352 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2368;\n        if (i == 1)\n        {\n            _2368 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2376;\n            if (i == 2)\n            {\n                _2376 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2376 = fa_shadows[24].w;\n            }\n            _2368 = _2376;\n        }\n        _2352 = _2368;\n    }\n    return _2352;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2409 = fa_shadow_depth(param, param_1);\n    float _2413;\n    if (conv.x < 0.5)\n    {\n        _2413 = _2409;\n    }\n    else\n    {\n        _2413 = (conv.y * conv.z) / (conv.z - (_2409 * (conv.z - conv.y)));\n    }\n    return _2413;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2459 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2465 = vec2(cos(_2459), sin(_2459));\n    vec2 dir = _2465;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2474;\n        if (k < 0.0)\n        {\n            _2474 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2474 = k;\n        }\n        float _2493 = clamp((_2474 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2512 = sqrt((float(i) + 0.5) * 0.0625) * _2493;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2512));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2526 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2526 < (zr - (_2512 * plane)))\n            {\n                sum += _2526;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2554 = sum / cnt;\n        float _2564;\n        if (k < 0.0)\n        {\n            _2564 = (-k) / max(_2554, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2564 = k;\n        }\n        radius = clamp(((max(zr - _2554, 0.0) * unit) * _2564) / texel_m, 1.5, 16.0);\n        dir = _2465;\n    }\n    float lit = 0.0;\n    int _2590 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2590; i_1++)\n    {\n        float _2609 = sqrt((float(i_1) + 0.5) / float(_2590)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2609));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2609 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2590);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2655 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2660 = clamp(dot(n, l), 0.0, 1.0);\n    float _2666 = sqrt(1.0 - (_2660 * _2660));\n    float _2674 = min(_2666 / max(_2660, 0.20000000298023223876953125), 4.0);\n    float _2679;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2679 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2679 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2704 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2679 * _2666)), 1.0);\n    float _2711 = _2704.x;\n    bool _2714 = _2711 < fa_shadows[ci * 1 + 16].x;\n    bool _2723;\n    if (!_2714)\n    {\n        _2723 = _2711 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2723 = _2714;\n    }\n    bool _2732;\n    if (!_2723)\n    {\n        _2732 = _2704.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2732 = _2723;\n    }\n    bool _2741;\n    if (!_2732)\n    {\n        _2741 = _2704.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2741 = _2732;\n    }\n    bool _2748;\n    if (!_2741)\n    {\n        _2748 = _2704.z > 1.0;\n    }\n    else\n    {\n        _2748 = _2741;\n    }\n    if (_2748)\n    {\n        return -1.0;\n    }\n    float _2756;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2756 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2756 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2704.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2704.z - ((_2756 * (1.0 + (0.5 * _2674))) / _2655);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2655;\n    float param_5 = _2655 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2674, 3.0)) * 0.5) / _2655;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3134 = int(fa_shadows[25].x + 0.5);\n    if (_3134 < 1)\n    {\n        return 1.0;\n    }\n    float _3149 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3134 - 1;\n    if (_3149 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3161 = _3134 > 1;\n    bool _3168;\n    if (_3161)\n    {\n        _3168 = _3149 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3168 = _3161;\n    }\n    if (_3168)\n    {\n        ci = 1;\n    }\n    bool _3172 = _3134 > 2;\n    bool _3179;\n    if (_3172)\n    {\n        _3179 = _3149 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3179 = _3172;\n    }\n    if (_3179)\n    {\n        ci = 2;\n    }\n    bool _3183 = _3134 > 3;\n    bool _3190;\n    if (_3183)\n    {\n        _3190 = _3149 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3190 = _3183;\n    }\n    if (_3190)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3201 = min(_3134, 4);\n    float _3242;\n    for (int c = ci; c < _3201; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3221 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3221;\n            break;\n        }\n        if (_3221 < 0.0)\n        {\n            continue;\n        }\n        s = _3221;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3242 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3242 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3261 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3242, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3149 - (fa_shadow_split_at(param_7) - _3261)) / _3261, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3293;\n        if ((ci + 1) < _3134)\n        {\n            _3293 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3293 = 1.0;\n        }\n        s = mix(s, _3293, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3401 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3407;\n    if (_3401)\n    {\n        _3407 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3407 = _3401;\n    }\n    if (_3407)\n    {\n        float _3421 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3429 = vec4(fa_world_pos, 1.0);\n        float _3435 = dot(fa_mesh_fs_params[28], _3429);\n        if (_3435 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3454 = vec2(dot(fa_mesh_fs_params[26], _3429), dot(fa_mesh_fs_params[27], _3429)) / vec2(_3435);\n            float _3459 = (_3454.x * 0.5) + 0.5;\n            float _3463;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3463 = (_3454.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3463 = 0.5 - (_3454.y * 0.5);\n            }\n            bool _3479 = _3459 >= 0.0;\n            bool _3485;\n            if (_3479)\n            {\n                _3485 = _3459 < 1.0;\n            }\n            else\n            {\n                _3485 = _3479;\n            }\n            bool _3491;\n            if (_3485)\n            {\n                _3491 = _3463 >= 0.0;\n            }\n            else\n            {\n                _3491 = _3485;\n            }\n            bool _3497;\n            if (_3491)\n            {\n                _3497 = _3463 < 1.0;\n            }\n            else\n            {\n                _3497 = _3491;\n            }\n            if (_3497)\n            {\n                vec4 _3522 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3459, _3463) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3525 = _3522.w > 0.5;\n                bool _3541;\n                if (_3525)\n                {\n                    _3541 = abs(_3421 - _3522.x) <= (((0.00200000009499490261077880859375 * _3421) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3541 = _3525;\n                }\n                if (_3541)\n                {\n                    rt_hit = true;\n                    rt_vis = _3522.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3548 = !rt_hit;\n    bool _3555;\n    if (!_3548)\n    {\n        _3555 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3555 = _3548;\n    }\n    if (_3555)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3571;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3571 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3571 = rt_vis;\n        }\n        return _3571;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3594 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3597 = _3594.w > 0.5;\n    bool _3607;\n    if (_3597)\n    {\n        _3607 = abs(d - _3594.x) <= tol;\n    }\n    else\n    {\n        _3607 = _3597;\n    }\n    if (_3607)\n    {\n        best = min(best, mod(floor(_3594.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2814 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2821;\n    if (!_2814)\n    {\n        _2821 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2821 = _2814;\n    }\n    if (_2821)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2834 = fa_light_texel(param);\n    float _2835 = _2834.x;\n    if (_2835 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2844 = int(_2835 + 0.5);\n    int param_1 = _2844;\n    vec4 _2848 = fa_light_texel(param_1);\n    int param_2 = _2844 + 1;\n    vec4 _2853 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2856 = _2848.y;\n    if (_2856 > 0.0)\n    {\n        float _2873 = 1.0 - smoothstep(0.75 * _2856, _2856, length(world - fa_shadows[27].xyz));\n        fade = _2873;\n        if (_2873 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2848.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2897 = (_2844 + 2) + (face * 6);\n    int param_4 = _2897;\n    int param_5 = _2897 + 1;\n    int param_6 = _2897 + 3;\n    vec4 _2911 = fa_light_texel(param_6);\n    int param_7 = _2897 + 4;\n    vec4 _2916 = fa_light_texel(param_7);\n    int param_8 = _2897 + 5;\n    vec4 _2921 = fa_light_texel(param_8);\n    float _2933 = _2921.x * max(dot(_2911, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2938 = clamp(dot(n, l), 0.0, 1.0);\n    float _2961 = clamp(dot(n, _2911.xyz), -1.0, 1.0);\n    float _2980 = min(sqrt(1.0 - (_2961 * _2961)) / max(abs(dot(n, world - lpos)) / max(dot(_2911, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2983 = _2853.y;\n    float _2985;\n    if (_2983 > 0.0)\n    {\n        _2985 = _2983;\n    }\n    else\n    {\n        _2985 = 1.5 * _2933;\n    }\n    vec4 _3005 = vec4(world + (n * (_2985 * sqrt(1.0 - (_2938 * _2938)))), 1.0);\n    float _3009 = dot(_2911, _3005);\n    float _3012 = _2921.y;\n    if (_3009 < _3012)\n    {\n        return 1.0;\n    }\n    vec2 _3027 = vec2(dot(fa_light_texel(param_4), _3005), dot(fa_light_texel(param_5), _3005)) / vec2(_3009);\n    float _3029 = _3027.x;\n    bool _3032 = _3029 < _2916.x;\n    bool _3041;\n    if (!_3032)\n    {\n        _3041 = _3029 > _2916.z;\n    }\n    else\n    {\n        _3041 = _3032;\n    }\n    bool _3050;\n    if (!_3041)\n    {\n        _3050 = _3027.y < _2916.y;\n    }\n    else\n    {\n        _3050 = _3041;\n    }\n    bool _3059;\n    if (!_3050)\n    {\n        _3059 = _3027.y > _2916.w;\n    }\n    else\n    {\n        _3059 = _3050;\n    }\n    if (_3059)\n    {\n        return 1.0;\n    }\n    float _3065 = _2853.x;\n    float _3067;\n    if (_3065 > 0.0)\n    {\n        _3067 = _3065;\n    }\n    else\n    {\n        _3067 = 1.5 * _2933;\n    }\n    vec2 param_9 = _3027;\n    vec4 param_10 = _2916;\n    float param_11 = _3009 - (_3067 * (1.0 + (0.5 * _2980)));\n    float param_12 = _2933;\n    float param_13 = 1.0;\n    float param_14 = _2921.z * 0.25;\n    float param_15 = (_2933 * min(_2980, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3012, _2921.z);\n    int param_17 = int(_2848.z + 0.5);\n    float param_18 = _2848.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3627 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3633;\n    if (_3627)\n    {\n        _3633 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3633 = _3627;\n    }\n    bool _3639;\n    if (_3633)\n    {\n        _3639 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3639 = _3633;\n    }\n    if (_3639)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3651 = fa_light_texel(param);\n        float _3652 = _3651.z;\n        if (_3652 > 0.5)\n        {\n            traced = true;\n            float _3665 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3671 = ((0.00200000009499490261077880859375 * _3665) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3677 = vec4(world, 1.0);\n            float _3682 = dot(fa_mesh_fs_params[28], _3677);\n            if (_3682 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3699 = vec2(dot(fa_mesh_fs_params[26], _3677), dot(fa_mesh_fs_params[27], _3677)) / vec2(_3682);\n                float _3704 = (_3699.x * 0.5) + 0.5;\n                float _3708;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3708 = (_3699.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3708 = 0.5 - (_3699.y * 0.5);\n                }\n                bool _3724 = _3704 >= 0.0;\n                bool _3730;\n                if (_3724)\n                {\n                    _3730 = _3704 < 1.0;\n                }\n                else\n                {\n                    _3730 = _3724;\n                }\n                bool _3736;\n                if (_3730)\n                {\n                    _3736 = _3708 >= 0.0;\n                }\n                else\n                {\n                    _3736 = _3730;\n                }\n                bool _3742;\n                if (_3736)\n                {\n                    _3742 = _3708 < 1.0;\n                }\n                else\n                {\n                    _3742 = _3736;\n                }\n                if (_3742)\n                {\n                    ivec2 _3749 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3760 = clamp(ivec2(vec2(_3704, _3708) * fa_mesh_fs_params[24].zw), ivec2(0), _3749 - ivec2(1));\n                    float _3764;\n                    if (_3652 < 1.5)\n                    {\n                        _3764 = 1.0;\n                    }\n                    else\n                    {\n                        _3764 = (_3652 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3779 = texelFetch(fa_screen_tex_fa_shadow_smp, _3760, 0);\n                    bool _3782 = _3779.w > 0.5;\n                    bool _3792;\n                    if (_3782)\n                    {\n                        _3792 = abs(_3665 - _3779.x) <= _3671;\n                    }\n                    else\n                    {\n                        _3792 = _3782;\n                    }\n                    if (_3792)\n                    {\n                        best = mod(floor(_3779.z / _3764), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3760 + ivec2(-1);\n                        ivec2 param_2 = _3749;\n                        float param_3 = _3665;\n                        float param_4 = _3671;\n                        float param_5 = _3764;\n                        float param_6 = best;\n                        float _3818 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3818;\n                        ivec2 param_7 = _3760 + ivec2(0, -1);\n                        ivec2 param_8 = _3749;\n                        float param_9 = _3665;\n                        float param_10 = _3671;\n                        float param_11 = _3764;\n                        float param_12 = _3818;\n                        float _3833 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3833;\n                        ivec2 param_13 = _3760 + ivec2(1, -1);\n                        ivec2 param_14 = _3749;\n                        float param_15 = _3665;\n                        float param_16 = _3671;\n                        float param_17 = _3764;\n                        float param_18 = _3833;\n                        float _3848 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3848;\n                        ivec2 param_19 = _3760 + ivec2(-1, 0);\n                        ivec2 param_20 = _3749;\n                        float param_21 = _3665;\n                        float param_22 = _3671;\n                        float param_23 = _3764;\n                        float param_24 = _3848;\n                        float _3863 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3863;\n                        ivec2 param_25 = _3760 + ivec2(1, 0);\n                        ivec2 param_26 = _3749;\n                        float param_27 = _3665;\n                        float param_28 = _3671;\n                        float param_29 = _3764;\n                        float param_30 = _3863;\n                        float _3878 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3878;\n                        ivec2 param_31 = _3760 + ivec2(-1, 1);\n                        ivec2 param_32 = _3749;\n                        float param_33 = _3665;\n                        float param_34 = _3671;\n                        float param_35 = _3764;\n                        float param_36 = _3878;\n                        float _3893 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3893;\n                        ivec2 param_37 = _3760 + ivec2(0, 1);\n                        ivec2 param_38 = _3749;\n                        float param_39 = _3665;\n                        float param_40 = _3671;\n                        float param_41 = _3764;\n                        float param_42 = _3893;\n                        float _3908 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3908;\n                        ivec2 param_43 = _3760 + ivec2(1);\n                        ivec2 param_44 = _3749;\n                        float param_45 = _3665;\n                        float param_46 = _3671;\n                        float param_47 = _3764;\n                        float param_48 = _3908;\n                        float _3923 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3923;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3926 = !traced;\n    bool _3933;\n    if (!_3926)\n    {\n        _3933 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3933 = _3926;\n    }\n    if (_3933)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6085 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6092;\n    if (!_6085)\n    {\n        _6092 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6092 = _6085;\n    }\n    if (_6092)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6105 = fa_light_texel(param);\n    float _6106 = _6105.y;\n    float len = _6106;\n    if (_6106 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6118 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6127 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6118);\n    if (_6127 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6133 = len;\n    float _6136 = min(_6133, 0.89999997615814208984375 * dist);\n    len = _6136;\n    float _6141 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6118);\n    float _6146 = _6141 + (0.5 * _6136);\n    vec3 _6152 = world + (gn * _6141);\n    float _6154 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6215;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6169 = (float(k) + _6154) * 0.083333335816860198974609375;\n        vec3 _6177 = _6152 + (l * (_6169 * len));\n        vec4 _6183 = vec4(_6177, 1.0);\n        float _6188 = dot(fa_mesh_fs_params[28], _6183);\n        if (_6188 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6206 = vec2(dot(fa_mesh_fs_params[26], _6183), dot(fa_mesh_fs_params[27], _6183)) / vec2(_6188);\n        float _6210 = _6206.x * 0.5;\n        float _6211 = _6210 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6215 = (_6206.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6215 = 0.5 - (_6206.y * 0.5);\n        }\n        bool _6231 = _6211 < 0.0;\n        bool _6238;\n        if (!_6231)\n        {\n            _6238 = _6211 >= 1.0;\n        }\n        else\n        {\n            _6238 = _6231;\n        }\n        bool _6245;\n        if (!_6238)\n        {\n            _6245 = _6215 < 0.0;\n        }\n        else\n        {\n            _6245 = _6238;\n        }\n        bool _6252;\n        if (!_6245)\n        {\n            _6252 = _6215 >= 1.0;\n        }\n        else\n        {\n            _6252 = _6245;\n        }\n        if (_6252)\n        {\n            break;\n        }\n        vec4 _6276 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6211, _6215) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6276.w < 0.5)\n        {\n            continue;\n        }\n        float _6294 = (dot(fa_mesh_fs_params[29].xyz, _6177) + fa_mesh_fs_params[29].w) - _6276.x;\n        if ((_6294 > _6141) && (_6294 < _6146))\n        {\n            occ = max(occ, (1.0 - (_6169 * _6169)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6211, 0.5 - _6210), min(_6215, 1.0 - _6215))));\n        }\n    }\n    return 1.0 - (occ * _6127);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6956 = fa_baked_keep(param);\n    if (_6956 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6982 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11169 = _6982.color;\n    float _11170 = _6982.attenuation;\n    float _11171 = _6982.shadow;\n    bool _6985 = _6982.type == 0;\n    if (_6985 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6982.direction;\n        float _6996 = fa_shadow_factor(param_5, param_6);\n        _11171 = _6996;\n        _11169 *= _6996;\n    }\n    else\n    {\n        bool _7007 = _6982.type != 0;\n        bool _7013;\n        if (_7007)\n        {\n            _7013 = _11170 > 0.0;\n        }\n        else\n        {\n            _7013 = _7007;\n        }\n        if (_7013)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6982.direction;\n            float _7032 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11171 = _7032;\n            _11169 *= _7032;\n        }\n    }\n    bool _7042 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7048;\n    if (_7042)\n    {\n        _7048 = _11170 > 0.0;\n    }\n    else\n    {\n        _7048 = _7042;\n    }\n    if (_7048)\n    {\n        float _7055;\n        if (_6985)\n        {\n            _7055 = 1000000000.0;\n        }\n        else\n        {\n            _7055 = _6982._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6982.direction;\n        float param_18 = _7055;\n        float _7073 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11171 *= _7073;\n        _11169 *= _7073;\n    }\n    float _7086 = _11170;\n    float _7087 = _7086 * _6956;\n    _11170 = _7087;\n    vec3 _7091 = _11169;\n    vec3 _7092 = _7091 * _6956;\n    _11169 = _7092;\n    return LightSample(_6982.direction, _7092, _7087, _11171, _6982._distance, _6982.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7126 = v - (n * dot(v, n));\n    vec3 t = _7126;\n    float _7130 = dot(_7126, _7126);\n    float l2 = _7130;\n    if (_7130 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7140;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7140 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7140 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7140;\n        l2 = dot(_7140, _7140);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7527;\n    if ((j == 0) || (j == 7))\n    {\n        _7527 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7537;\n        if ((j == 3) || (j == 4))\n        {\n            _7537 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7537 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7527 = _7537;\n    }\n    float _7558;\n    if ((j == 1) || (j == 2))\n    {\n        _7558 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7567;\n        if ((j == 5) || (j == 6))\n        {\n            _7567 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7567 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7558 = _7567;\n    }\n    return (pc + (ex * _7527)) + (ey * _7558);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7175 = dot(a, a);\n    float _7179 = dot(b, b);\n    if ((_7175 < 1.0000000195414813782625560981111e-24) || (_7179 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7193 = a * inversesqrt(_7175);\n    vec3 _7198 = b * inversesqrt(_7179);\n    float _7202 = dot(_7193, _7198);\n    float _7205 = abs(_7202);\n    float g = (((((((((((0.0416471660137176513671875 * _7205) - 0.1924748718738555908203125) * _7205) + 0.4179156124591827392578125) * _7205) - 0.616057217121124267578125) * _7205) + 0.777722418308258056640625) * _7205) - 0.999542415142059326171875) * _7205) + 1.570791721343994140625;\n    if (_7202 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7202 * _7202), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7193, _7198) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7262 = a.z > 0.0;\n    bool _7266 = b.z > 0.0;\n    if (_7262 && _7266)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7262 != _7266)\n        {\n            vec3 _7301 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7301.z = 0.0;\n            if (_7262)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7301;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7301;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7301;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7301;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7350 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7376 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7402 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7428 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7350;\n    vec3 param_1 = _7376;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7376;\n    vec3 param_7 = _7402;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7402;\n    vec3 param_13 = _7428;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7428;\n    vec3 param_19 = _7350;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7596 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7614;\n    for (int k = 0; k < (2 * _7596); k++)\n    {\n        bool _7611 = k >= _7596;\n        if (_7611)\n        {\n            _7614 = k - _7596;\n        }\n        else\n        {\n            _7614 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7596 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7660 = 2 * _7614;\n            int param_4 = _7660 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7660 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7660 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7697 = bvec4(_7611);\n        vec4 param_16 = vec4(_7697.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7697.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7697.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7697.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7708 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7611)\n        {\n            vec2 _11439 = sum;\n            _11439.y = _11439.y + _7708;\n            sum = _11439;\n        }\n        else\n        {\n            vec2 _11442 = sum;\n            _11442.x = _11442.x + _7708;\n            sum = _11442;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7732 = fa_light_base(param);\n    int param_1 = _7732;\n    int param_2 = _7732 + 1;\n    int param_3 = _7732 + 2;\n    int param_4 = _7732 + 4;\n    vec4 _7754 = fa_light_texel(param_4);\n    int param_5 = _7732 + 5;\n    vec4 _7759 = fa_light_texel(param_5);\n    int param_6 = _7732 + 6;\n    vec4 _7764 = fa_light_texel(param_6);\n    float _7765 = _7764.w;\n    vec3 _7770 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7772 = _7765 < 1.5;\n    bool _7779;\n    if (_7772)\n    {\n        _7779 = dot(normalize(fa_light_texel(param_3).xyz), _7770) >= 0.0;\n    }\n    else\n    {\n        _7779 = _7772;\n    }\n    if (_7779)\n    {\n        return vec3(0.0);\n    }\n    bool _7788 = (_7765 > 0.5) && _7772;\n    float _7792 = _7788 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7795 = _7754.xyz;\n    float _7797 = _7754.w;\n    vec3 _7803 = _7759.xyz;\n    float _7805 = _7759.w;\n    vec3 up = _7803 * (_7805 * _7792);\n    float _7811;\n    if (_7788)\n    {\n        _7811 = (3.1415927410125732421875 * _7797) * _7797;\n    }\n    else\n    {\n        _7811 = (4.0 * _7797) * _7805;\n    }\n    if (_7765 > 1.5)\n    {\n        vec3 _7837 = cross(_7795, -_7770);\n        vec3 perp = _7837;\n        float _7841 = dot(_7837, _7837);\n        vec3 _7844;\n        if (_7841 > 1.0000000133514319600180897396058e-10)\n        {\n            _7844 = perp * inversesqrt(_7841);\n        }\n        else\n        {\n            _7844 = _7803;\n        }\n        perp = _7844;\n        up = _7844 * _7805;\n    }\n    float _7865 = max(_7811, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7875 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7875;\n    vec3 param_10 = n;\n    vec3 param_11 = _7770;\n    vec3 param_12 = _7875;\n    vec3 param_13 = n;\n    vec3 param_14 = _7795 * (_7797 * _7792);\n    vec3 param_15 = _7875;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7906 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7906;\n    vec2 param_21 = _7906 + vec2(64.0, 0.0);\n    vec4 _7916 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7765;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7928 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7928.x) + (((f0 * _7916.x) + ((vec3(f90) - f0) * _7916.y)) * _7928.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7770, _7770)) + _7865) / _7865) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5696 = 1.0 / alpha;\n    return ((2.0 + _5696) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5696)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5731 = max(dot(L.nc, l), 0.0);\n    float _5737 = max(dot(L.nc, h), 0.0);\n    float _5746 = ((_5737 * _5737) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5746) * _5746)) * (0.5 / max(mix((2.0 * _5731) * L.coat_ndv, _5731 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5731)) * _5731;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7965;\n    if (L.sheen_on)\n    {\n        _7965 = L.sheen_scale;\n    }\n    else\n    {\n        _7965 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7965);\n    vec3 _7978 = normalize(l + v);\n    int param = li;\n    vec3 _7989 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7998 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7978), 0.0);\n        float param_3 = _7998;\n        float param_4 = ndv;\n        result += ((L.sheen * _7989) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7998)) * _7998) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7978;\n        float param_8 = max(dot(v, _7978), 0.0);\n        result += (_7989 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5599 = tdh / at;\n    float _5603 = bdh / ab;\n    float _5615 = ((_5599 * _5599) + (_5603 * _5603)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5615) * _5615);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5799 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5803 = max(_5799 * 0.25, 1.0);\n    float _5825 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5829 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5825) * pow(sqrt(max(1.0 - (_5825 * _5825), 0.0)), _5799)) * (_5799 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5829) * pow(sqrt(max(1.0 - (_5829 * _5829), 0.0)), _5803)) * (_5803 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5876 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5889 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5955 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5955) * _5955);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5889 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5876);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5889;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5889 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5876, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5876));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4861 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4864 = _4861.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4864 * _4864, exp2((-9.27999973297119140625) * ndv)) * _4864) + _4861.y)) + _4861.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4292 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4299 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4306 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4312 = dot(bx.xyz, d);\n    float _4316 = dot(by.xyz, d);\n    float _4320 = dot(bz.xyz, d);\n    float _4326;\n    if (_4312 > 9.9999999747524270787835121154785e-07)\n    {\n        _4326 = (1.0 - _4292) / _4312;\n    }\n    else\n    {\n        float _4340;\n        if (_4312 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4340 = ((-1.0) - _4292) / _4312;\n        }\n        else\n        {\n            _4340 = 1000000015047466219876688855040.0;\n        }\n        _4326 = _4340;\n    }\n    float tx = _4326;\n    float _4357;\n    if (_4316 > 9.9999999747524270787835121154785e-07)\n    {\n        _4357 = (1.0 - _4299) / _4316;\n    }\n    else\n    {\n        float _4370;\n        if (_4316 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4370 = ((-1.0) - _4299) / _4316;\n        }\n        else\n        {\n            _4370 = 1000000015047466219876688855040.0;\n        }\n        _4357 = _4370;\n    }\n    float ty = _4357;\n    float _4386;\n    if (_4320 > 9.9999999747524270787835121154785e-07)\n    {\n        _4386 = (1.0 - _4306) / _4320;\n    }\n    else\n    {\n        float _4399;\n        if (_4320 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4399 = ((-1.0) - _4306) / _4320;\n        }\n        else\n        {\n            _4399 = 1000000015047466219876688855040.0;\n        }\n        _4386 = _4399;\n    }\n    float _4411 = tx;\n    float _4414 = (_4411 > 0.0) ? _4411 : 1000000015047466219876688855040.0;\n    tx = _4414;\n    float _4415 = ty;\n    float _4418 = (_4415 > 0.0) ? _4415 : 1000000015047466219876688855040.0;\n    ty = _4418;\n    float _4428 = min(_4414, min(_4418, (_4386 > 0.0) ? _4386 : 1000000015047466219876688855040.0));\n    if (_4428 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4444 = (fa_world_pos + (d * _4428)) - posw.xyz;\n    vec3 _4449;\n    if (dot(_4444, _4444) > 1.0000000133514319600180897396058e-10)\n    {\n        _4449 = normalize(_4444);\n    }\n    else\n    {\n        _4449 = d;\n    }\n    return _4449;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4124;\n    if (lv == 0)\n    {\n        _4124 = 0.0;\n    }\n    else\n    {\n        _4124 = res + 2.0;\n    }\n    float _4134;\n    if (lv == 0)\n    {\n        _4134 = 0.0;\n    }\n    else\n    {\n        _4134 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4124, _4134)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4180;\n    if (res > 64.5)\n    {\n        _4180 = 5.0;\n    }\n    else\n    {\n        _4180 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4195 = clamp(rough, 0.0, 1.0) * (_4180 - 1.0);\n    int _4202 = int(min(floor(_4195), _4180 - 2.0));\n    float _4207 = _4195 - float(_4202);\n    vec3 param = d;\n    vec2 _4211 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4202;\n    vec2 param_4 = _4211;\n    vec3 _4221 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4207 < 0.00200000009499490261077880859375)\n    {\n        return _4221;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4202 + 1;\n    vec2 param_8 = _4211;\n    return mix(_4221, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4207));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4475 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4479 = _4475 > 0.0005000000237487256526947021484375;\n    bool _4486;\n    if (_4479)\n    {\n        _4486 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4486 = _4479;\n    }\n    if (_4486)\n    {\n        float _4492 = rough * rough;\n        float _4523 = 0.60000002384185791015625 * _4492;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4492)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4523, 0.0500000007450580596923828125 + _4523, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4492 * 0.60000002384185791015625)) * _4475;\n    }\n    vec4 _4587;\n    vec4 _4608;\n    vec4 _4622;\n    vec4 _4636;\n    vec4 _4650;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4475;\n        bool _4577;\n        if (_4479)\n        {\n            _4577 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4577 = _4479;\n        }\n        bool run = _4577;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4587 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4587 = fa_mesh_fs_params[47];\n            }\n            origin = _4587.xy;\n            res = _4587.z;\n            wgt = _4587.w;\n            run = _4587.w > 0.0;\n            if (t == 1)\n            {\n                _4608 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4608 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4622 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4622 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4636 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4636 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4650 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4650 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4608;\n                vec4 param_2 = _4622;\n                vec4 param_3 = _4636;\n                vec4 param_4 = _4650;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5419 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5419, _5419) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5419), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5447;\n            if (L.aniso >= 0.0)\n            {\n                _5447 = L.b;\n            }\n            else\n            {\n                _5447 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5447, v), _5447), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5478 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5478.x) + (vec3(L.f90) * _5478.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5548 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5548.x) + _5548.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6398 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6402 = fa_xm_origin(param_1);\n    vec2 _6408 = (uv * _6398) - vec2(0.5);\n    vec2 _6411 = fract(_6408);\n    vec2 _6414 = floor(_6408);\n    vec2 param_2 = _6398;\n    vec2 param_3 = _6402;\n    vec2 param_4 = _6414;\n    vec2 param_5 = _6398;\n    vec2 param_6 = _6402;\n    vec2 param_7 = _6414 + vec2(1.0, 0.0);\n    vec2 param_8 = _6398;\n    vec2 param_9 = _6402;\n    vec2 param_10 = _6414 + vec2(0.0, 1.0);\n    vec2 param_11 = _6398;\n    vec2 param_12 = _6402;\n    vec2 param_13 = _6414 + vec2(1.0);\n    vec3 _6456 = vec3(_6411.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6456), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6456), vec3(_6411.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6475 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6479 = clamp(lod, 0.0, _6475);\n    int _6483 = int(floor(_6479));\n    int param = _6483;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6493 = float(_6483);\n    float _6494 = _6479 - _6493;\n    bool _6496 = _6494 > 0.001000000047497451305389404296875;\n    bool _6503;\n    if (_6496)\n    {\n        _6503 = _6493 < _6475;\n    }\n    else\n    {\n        _6503 = _6496;\n    }\n    if (_6503)\n    {\n        int param_2 = _6483 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6494));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6529 = fa_env_brdf(param, param_1);\n    vec3 _6553 = ((vec3(1.0) - clamp((f0 * _6529.x) + (vec3(f90) * _6529.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6553;\n    float _6559 = max(s.thickness, 0.0);\n    bool _6564 = _6559 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6564)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6559);\n    }\n    bool _6589 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6595;\n    if (_6589)\n    {\n        _6595 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6595 = _6589;\n    }\n    bool _6602;\n    if (!_6595)\n    {\n        _6602 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6602 = _6595;\n    }\n    if (_6602)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6617 = vec4(fa_world_pos, 1.0);\n    float _6622 = dot(fa_mesh_fs_params[28], _6617);\n    vec2 uv0 = vec2(0.5);\n    if (_6622 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6640 = vec2(dot(fa_mesh_fs_params[26], _6617), dot(fa_mesh_fs_params[27], _6617)) / vec2(_6622);\n        float _6648;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6648 = (_6640.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6648 = 0.5 - (_6640.y * 0.5);\n        }\n        uv0 = vec2((_6640.x * 0.5) + 0.5, _6648);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6669 = fa_xm_size(param_2);\n        vec2 _6677 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6669);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6677), 0).w > 0.5)\n        {\n            int _6697 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6720 = abs(dx) > _6697;\n                    bool _6728;\n                    if (!_6720)\n                    {\n                        _6728 = abs(dy) > _6697;\n                    }\n                    else\n                    {\n                        _6728 = _6720;\n                    }\n                    if (_6728)\n                    {\n                        continue;\n                    }\n                    vec4 _6749 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6677 + vec2(float(dx), float(dy)), vec2(0.0), _6669 - vec2(1.0))), 0);\n                    if (_6749.w > 0.5)\n                    {\n                        acc += _6749.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6553 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6564)\n    {\n        vec4 _6797 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6559), 1.0);\n        float _6802 = dot(fa_mesh_fs_params[28], _6797);\n        uv = vec2(0.5);\n        if (_6802 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6819 = vec2(dot(fa_mesh_fs_params[26], _6797), dot(fa_mesh_fs_params[27], _6797)) / vec2(_6802);\n            float _6827;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6827 = (_6819.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6827 = 0.5 - (_6819.y * 0.5);\n            }\n            uv = vec2((_6819.x * 0.5) + 0.5, _6827);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3321 = int(fa_shadows[25].x + 0.5);\n    float _3331 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3336 = _3321 > 0;\n    bool _3345;\n    if (_3336)\n    {\n        int param = _3321 - 1;\n        _3345 = _3331 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3345 = _3336;\n    }\n    if (_3345)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3351 = _3321 > 1;\n        bool _3358;\n        if (_3351)\n        {\n            _3358 = _3331 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3358 = _3351;\n        }\n        if (_3358)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3364 = _3321 > 2;\n        bool _3371;\n        if (_3364)\n        {\n            _3371 = _3331 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3371 = _3364;\n        }\n        if (_3371)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3377 = _3321 > 3;\n        bool _3384;\n        if (_3377)\n        {\n            _3384 = _3331 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3384 = _3377;\n        }\n        if (_3384)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8135 = ivec2(frag) & ivec2(3);\n    int _8138 = _8135.x;\n    int _8141 = _8135.y;\n    int _8142 = _8141 & 1;\n    int _8155 = _8141 >> 1;\n    return (float((4 * ((2 * ((_8138 & 1) ^ _8142)) + _8142)) + ((2 * ((_8138 >> 1) ^ _8155)) + _8155)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8178 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8178)\n    {\n        vec3 param = c;\n        vec3 _8183 = fa_linear_to_srgb(param);\n        c = _8183;\n    }\n    float _8188 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8193;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8193 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8193 = 0.5;\n    }\n    c = floor((c * _8188) + vec3(_8193)) / vec3(_8188);\n    if (_8178)\n    {\n        vec3 param_2 = c;\n        vec3 _8219 = fa_srgb_to_linear(param_2);\n        c = _8219;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10690 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10690 = -_10690;\n    }\n    vec2 param = fa_uv;\n    vec2 _9957 = fa_retro_uv(param);\n    vec3 _9967 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10690, fa_world_tangent, _9957, fa_vertex_color, _9967, gl_FrontFacing);\n    Surface _9975 = fa_standard_surface(param_2);\n    vec3 _10721 = _9975.albedo;\n    float _10722 = _9975.alpha;\n    vec3 _10723 = _9975.normal;\n    float _10724 = _9975.metallic;\n    float _10725 = _9975.roughness;\n    float _10726 = _9975.occlusion;\n    vec3 _10727 = _9975.emission;\n    float _10728 = _9975.clearcoat;\n    float _10729 = _9975.clearcoat_roughness;\n    vec3 _10730 = _9975.sheen_color;\n    float _10731 = _9975.sheen_roughness;\n    float _10732 = _9975.anisotropy;\n    float _10733 = _9975.anisotropy_rotation;\n    float _10734 = _9975.specular;\n    float _10735 = _9975.ior;\n    vec3 _10736 = _9975.specular_color;\n    float _10737 = _9975.transmission;\n    float _10738 = _9975.thickness;\n    vec3 _10739 = _9975.attenuation_color;\n    float _10740 = _9975.attenuation_distance;\n    float _10741 = _9975.hair;\n    float _10742 = _9975.hair_shift;\n    float _10743 = _9975.hair_secondary_shift;\n    vec3 _10744 = _9975.hair_secondary_color;\n    float _10745 = _9975.hair_wrap;\n    vec2 _10746 = _9975.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10690, fa_world_tangent, _9957, fa_vertex_color, _9967, gl_FrontFacing);\n    Surface param_4 = _9975;\n    surface(param_3, param_4);\n    _10721 = param_4.albedo;\n    _10722 = param_4.alpha;\n    _10723 = param_4.normal;\n    _10724 = param_4.metallic;\n    _10725 = param_4.roughness;\n    _10726 = param_4.occlusion;\n    _10727 = param_4.emission;\n    _10728 = param_4.clearcoat;\n    _10729 = param_4.clearcoat_roughness;\n    _10730 = param_4.sheen_color;\n    _10731 = param_4.sheen_roughness;\n    _10732 = param_4.anisotropy;\n    _10733 = param_4.anisotropy_rotation;\n    _10734 = param_4.specular;\n    _10735 = param_4.ior;\n    _10736 = param_4.specular_color;\n    _10737 = param_4.transmission;\n    _10738 = param_4.thickness;\n    _10739 = param_4.attenuation_color;\n    _10740 = param_4.attenuation_distance;\n    _10741 = param_4.hair;\n    _10742 = param_4.hair_shift;\n    _10743 = param_4.hair_secondary_shift;\n    _10744 = param_4.hair_secondary_color;\n    _10745 = param_4.hair_wrap;\n    _10746 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10690;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10721 = param_7;\n    _10723 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10721, _10722, _10723, _10724, _10725, _10726, _10727, _10728, _10729, _10730, _10731, _10732, _10733, _10734, _10735, _10736, _10737, _10738, _10739, _10740, _10741, _10742, _10743, _10744, _10745, _10746);\n        vec3 param_10 = _10690;\n        fa_apply_weather(param_9, param_10);\n        _10721 = param_9.albedo;\n        _10722 = param_9.alpha;\n        _10723 = param_9.normal;\n        _10724 = param_9.metallic;\n        _10725 = param_9.roughness;\n        _10726 = param_9.occlusion;\n        _10727 = param_9.emission;\n        _10728 = param_9.clearcoat;\n        _10729 = param_9.clearcoat_roughness;\n        _10730 = param_9.sheen_color;\n        _10731 = param_9.sheen_roughness;\n        _10732 = param_9.anisotropy;\n        _10733 = param_9.anisotropy_rotation;\n        _10734 = param_9.specular;\n        _10735 = param_9.ior;\n        _10736 = param_9.specular_color;\n        _10737 = param_9.transmission;\n        _10738 = param_9.thickness;\n        _10739 = param_9.attenuation_color;\n        _10740 = param_9.attenuation_distance;\n        _10741 = param_9.hair;\n        _10742 = param_9.hair_shift;\n        _10743 = param_9.hair_secondary_shift;\n        _10744 = param_9.hair_secondary_color;\n        _10745 = param_9.hair_wrap;\n        _10746 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10721;\n    }\n    else\n    {\n        vec3 _10027 = normalize(_10723);\n        float _10034 = clamp(_10724, 0.0, 1.0);\n        float _10038 = clamp(_10725, 0.0500000007450580596923828125, 1.0);\n        float _10042 = _10038 * _10038;\n        float _10046 = _10042 * _10042;\n        float _10051 = max(dot(_10027, _9967), 9.9999997473787516355514526367188e-05);\n        float _10057 = 1.0 - _10034;\n        float _10058 = clamp(_10737, 0.0, 1.0) * _10057;\n        vec3 _10067 = (_10721 * _10057) * (1.0 - _10058);\n        vec3 _10074 = mix(vec3(0.039999999105930328369140625), _10721, vec3(_10034));\n        vec3 f0 = _10074;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _10690, fa_world_tangent, _9957, fa_vertex_color, _9967, gl_FrontFacing);\n        Surface param_12 = Surface(_10721, _10722, _10723, _10724, _10725, _10726, _10727, _10728, _10729, _10730, _10731, _10732, _10733, _10734, _10735, _10736, _10737, _10738, _10739, _10740, _10741, _10742, _10743, _10744, _10745, _10746);\n        vec3 param_13 = _10027;\n        vec3 param_14 = _9967;\n        float param_15 = _10034;\n        float param_16 = _10038;\n        vec3 param_17 = _10074;\n        FaLayers _10090 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _10027;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _10067) * _10726;\n        if (_10090.on)\n        {\n            lit *= _10090.base_scale;\n        }\n        int _10112 = fa_cl_ndir + fa_cl_local;\n        float _10177;\n        for (int ln = 0; ln < _10112; ln++)\n        {\n            int param_19 = ln;\n            int _10125 = fa_cl_light(param_19);\n            int param_20 = _10125;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _10125;\n            vec3 param_22 = fa_world_pos;\n            vec3 param_23 = _10690;\n            LightSample _10141 = fa_light_shadowed(param_21, param_22, param_23);\n            float _10149 = max(dot(_10027, _10141.direction), 0.0);\n            float _10155 = _10141.attenuation * _10141.shadow;\n            vec3 _10160 = normalize(_10141.direction + _9967);\n            float _10165 = max(dot(_10027, _10160), 0.0);\n            float _10170 = max(dot(_9967, _10160), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10090.on)\n                {\n                    _10177 = _10090.f90;\n                }\n                else\n                {\n                    _10177 = 1.0;\n                }\n                int param_24 = _10125;\n                vec3 param_25 = fa_world_pos;\n                vec3 param_26 = _10027;\n                vec3 param_27 = _9967;\n                vec3 param_28 = _10067;\n                vec3 param_29 = f0;\n                float param_30 = _10177;\n                float param_31 = _10038;\n                float param_32 = _10051;\n                float param_33 = _10155;\n                vec3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_10090.on)\n                {\n                    FaLayers param_34 = _10090;\n                    vec3 param_35 = area;\n                    int param_36 = _10125;\n                    vec3 param_37 = _10027;\n                    vec3 param_38 = _9967;\n                    vec3 param_39 = _10141.direction;\n                    float param_40 = _10051;\n                    float param_41 = _10155;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10090.on)\n                {\n                    FaLayers param_42 = _10090;\n                    vec3 param_43 = _10067;\n                    vec3 param_44 = f0;\n                    vec3 param_45 = _10027;\n                    vec3 param_46 = _9967;\n                    vec3 param_47 = _10141.direction;\n                    vec3 param_48 = _10160;\n                    float param_49 = _10149;\n                    float param_50 = _10051;\n                    float param_51 = _10165;\n                    float param_52 = _10170;\n                    float param_53 = _10042;\n                    float param_54 = _10046;\n                    int param_55 = _10125;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _10155));\n                }\n                else\n                {\n                    float _10279 = ((_10165 * _10165) * (_10046 - 1.0)) + 1.0;\n                    int param_56 = _10125;\n                    lit += (((_10067 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10170, 5.0))) * (((_10046 / ((3.1415927410125732421875 * _10279) * _10279)) * (0.5 / max(mix((2.0 * _10149) * _10051, _10149 + _10051, _10042), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10149))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_10149 * _10155));\n                }\n            }\n        }\n        FaLayers param_57 = _10090;\n        vec3 param_58 = _10027;\n        vec3 param_59 = _9967;\n        vec3 param_60 = f0;\n        float param_61 = _10038;\n        float param_62 = _10726;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_10058 > 0.0)\n        {\n            float _10358;\n            if (_10090.on)\n            {\n                _10358 = _10090.f90;\n            }\n            else\n            {\n                _10358 = 1.0;\n            }\n            float _10366;\n            if (_10090.on)\n            {\n                _10366 = _10090.base_scale;\n            }\n            else\n            {\n                _10366 = 1.0;\n            }\n            Surface param_63 = Surface(_10721, _10722, _10723, _10724, _10725, _10726, _10727, _10728, _10729, _10730, _10731, _10732, _10733, _10734, _10735, _10736, _10737, _10738, _10739, _10740, _10741, _10742, _10743, _10744, _10745, _10746);\n            vec3 param_64 = _10027;\n            vec3 param_65 = _9967;\n            float param_66 = _10038;\n            vec3 param_67 = f0;\n            float param_68 = _10358;\n            float param_69 = _10366;\n            float param_70 = _10058;\n            float param_71 = fa_tr_blend;\n            vec3 _10390 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _10390;\n        }\n        result = lit;\n    }\n    vec3 _10397 = result;\n    vec3 _10398 = _10397 + _10727;\n    result = _10398;\n    vec3 param_72 = _10398;\n    vec3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _10407 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10414;\n    if (!_10407)\n    {\n        _10414 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10414 = _10407;\n    }\n    if (_10414)\n    {\n        vec3 _10423 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _10429 = dot(_10423, fa_mesh_fs_params[9].xyz);\n        bool _10433 = fa_mesh_fs_params[9].w > 0.5;\n        float _10434;\n        if (_10433)\n        {\n            _10434 = _10429;\n        }\n        else\n        {\n            _10434 = length(_10423);\n        }\n        float _10446 = _10434 - fa_mesh_fs_params[8].x;\n        if (_10446 > 0.0)\n        {\n            float _10455 = fa_mesh_fs_params[7].w * _10446;\n            float tau = _10455 * _10455;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10471;\n                if (_10433)\n                {\n                    _10471 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10429);\n                }\n                else\n                {\n                    _10471 = fa_mesh_fs_params[0].y;\n                }\n                float _10492 = mix(_10471, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10434, 0.0, 1.0));\n                float _10496 = fa_world_pos.y - _10492;\n                float _10501 = _10492 - fa_mesh_fs_params[8].z;\n                float _10506 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10509 = _10501 <= 0.0;\n                bool _10510 = !_10509;\n                bool _10516;\n                if (_10510)\n                {\n                    _10516 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10516 = _10509;\n                }\n                float _10517;\n                if (_10516)\n                {\n                    _10517 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10517 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10501, 80.0));\n                }\n                bool _10544;\n                if (_10510)\n                {\n                    _10544 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10544 = _10509;\n                }\n                float _10545;\n                if (_10544)\n                {\n                    _10545 = fa_mesh_fs_params[8].y * _10501;\n                }\n                else\n                {\n                    _10545 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10501, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10570 = _10506 <= 0.0;\n                bool _10577;\n                if (!_10570)\n                {\n                    _10577 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10577 = _10570;\n                }\n                float _10578;\n                if (_10577)\n                {\n                    _10578 = fa_mesh_fs_params[8].y * _10506;\n                }\n                else\n                {\n                    _10578 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10506, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10605;\n                if (abs(_10496) < 0.001000000047497451305389404296875)\n                {\n                    _10605 = _10517;\n                }\n                else\n                {\n                    _10605 = (_10578 - _10545) / _10496;\n                }\n                tau += (_10446 * max(_10605, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10434 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10658 = 1.0 - fa_tr_blend;\n        result /= vec3(_10658);\n        _10722 *= _10658;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_74 = result;\n        vec3 _10675 = fa_retro_depth(param_74);\n        result = _10675;\n    }\n    fa_frag_color = vec4(result, _10722);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_62",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
            "inst_name": "_2362",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _354 = int(fa_skin[0].y);\n    if (_354 < 0)\n    {\n        return;\n    }\n    int param = _354;\n    vec4 _363 = fa_pal_texel(param);\n    int _369 = min(int(_363.x), 64);\n    int _373 = int(_363.y);\n    int _378 = max(int(_363.z), 1);\n    int _382 = int(_363.w);\n    int _385 = _382 & 1;\n    int _386 = 1 + _385;\n    int _390 = _386 + ((_382 >> 1) & 1);\n    if (gl_VertexID >= _373)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _430;\n    for (int i = 0; i < _369; i++)\n    {\n        int param_1 = (_354 + 1) + (i >> 1);\n        vec4 _425 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _430 = _425.xy;\n        }\n        else\n        {\n            _430 = _425.zw;\n        }\n        int _448 = ((int(_430.x) * _373) + gl_VertexID) * _390;\n        int param_2 = _448;\n        int param_3 = _378;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _430.y);\n        if (shading)\n        {\n            if (_385 != 0)\n            {\n                int param_4 = _448 + 1;\n                int param_5 = _378;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _430.y);\n            }\n            if ((_382 & 2) != 0)\n            {\n                int param_6 = _448 + _386;\n                int param_7 = _378;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _430.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _507 = tangent;\n    vec3 _509 = _507.xyz + dt;\n    tangent.x = _509.x;\n    tangent.y = _509.y;\n    tangent.z = _509.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _95 = fa_mesh_vs_params[11].x > 0.0;\n    bool _102;\n    if (_95)\n    {\n        _102 = p.w > 0.0;\n    }\n    else\n    {\n        _102 = _95;\n    }\n    if (_102)\n    {\n        vec2 _116 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _117 = p;\n        float _120 = p.w;\n        float _131 = p.w;\n        vec2 _132 = (floor(((_117.xy / vec2(_120)) * _116) + vec2(0.5)) / _116) * _131;\n        p.x = _132.x;\n        p.y = _132.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _144;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _144 = uv * p.w;\n    }\n    else\n    {\n        _144 = uv;\n    }\n    return _144;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _541 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _697 = _541.uv;\n    VertexData param_6 = _541;\n    vertex(param_6);\n    _697 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _574 = fa_retro_snap(param_7);\n    vec2 param_8 = _697;\n    vec4 param_9 = _574;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _574;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_87",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_205",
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
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_351",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
            "inst_name": "_2362",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _154 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_154 >> 16) & 255), float((_154 >> 8) & 255), float(_154 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _361 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _361;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _361 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _361 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _228 = cross(model[1].xyz, model[2].xyz);\n    float _232 = (dot(model[0].xyz, _228) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_228 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _232, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _232), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _82 = fa_mesh_vs_params[11].x > 0.0;\n    bool _89;\n    if (_82)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _82;\n    }\n    if (_89)\n    {\n        vec2 _103 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        vec2 _119 = (floor(((_104.xy / vec2(_107)) * _103) + vec2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _131;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _455 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _608 = _455.uv;\n    VertexData param_6 = _455;\n    vertex(param_6);\n    _608 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _488 = fa_retro_snap(param_7);\n    vec2 param_8 = _608;\n    vec4 param_9 = _488;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _488;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _569 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _569;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_74",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_192",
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
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_332",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
            "inst_name": "_2362",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _479 = int(fa_skin[0].y);\n    if (_479 < 0)\n    {\n        return;\n    }\n    int param = _479;\n    vec4 _488 = fa_pal_texel(param);\n    int _494 = min(int(_488.x), 64);\n    int _498 = int(_488.y);\n    int _503 = max(int(_488.z), 1);\n    int _507 = int(_488.w);\n    int _510 = _507 & 1;\n    int _511 = 1 + _510;\n    int _515 = _511 + ((_507 >> 1) & 1);\n    if (gl_VertexID >= _498)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _555;\n    for (int i = 0; i < _494; i++)\n    {\n        int param_1 = (_479 + 1) + (i >> 1);\n        vec4 _550 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _555 = _550.xy;\n        }\n        else\n        {\n            _555 = _550.zw;\n        }\n        int _573 = ((int(_555.x) * _498) + gl_VertexID) * _515;\n        int param_2 = _573;\n        int param_3 = _503;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _555.y);\n        if (shading)\n        {\n            if (_510 != 0)\n            {\n                int param_4 = _573 + 1;\n                int param_5 = _503;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _555.y);\n            }\n            if ((_507 & 2) != 0)\n            {\n                int param_6 = _573 + _511;\n                int param_7 = _503;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _555.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _632 = tangent;\n    vec3 _634 = _632.xyz + dt;\n    tangent.x = _634.x;\n    tangent.y = _634.y;\n    tangent.z = _634.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _380 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _380;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _380 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _380 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _101 = fa_mesh_vs_params[11].x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        vec2 _122 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        vec2 _138 = (floor(((_123.xy / vec2(_126)) * _122) + vec2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _150;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _666 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _834 = _666.uv;\n    VertexData param_6 = _666;\n    vertex(param_6);\n    _834 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _699 = fa_retro_snap(param_7);\n    vec2 param_8 = _834;\n    vec4 param_9 = _699;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _699;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _800 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _800;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_93",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_211",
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
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_351",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
            "inst_name": "_2362",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _375;\n    if (has_prev)\n    {\n        _375 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _375 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _390 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _639 = _390.uv;\n    VertexData param_6 = _390;\n    vertex(param_6);\n    _639 = param_6.uv;\n    mat4 _398 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _405 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _405;\n    vec4 _426 = fa_retro_snap(param_7);\n    vec2 param_8 = _639;\n    vec4 param_9 = _426;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_398 * _405).z;\n    fa_pre_r0 = vec3(_398[0].x, _398[1].x, _398[2].x);\n    fa_pre_r1 = vec3(_398[0].y, _398[1].y, _398[2].y);\n    fa_pre_r2 = vec3(_398[0].z, _398[1].z, _398[2].z);\n    gl_Position = _426;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_375)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _405).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[61];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D height_height_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _222;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _222 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _200 = fa_linear_to_srgb(param);\n        c = _200;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _208 = fa_srgb_to_linear(param_1);\n            c = _208;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _268 = fa_tex_fix(param_2, param_3);\n    vec4 _952 = base_t;\n    _952.x = _268.x;\n    _952.y = _268.y;\n    _952.z = _268.z;\n    base_t = _952;\n    vec4 _284 = (_952 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _895 = i.world_normal;\n    vec2 _918 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _322 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_322 * 2.0) - vec3(1.0);\n        bool _330 = fa_mesh_fs_params[57].w > 0.5;\n        bool _337;\n        if (_330)\n        {\n            _337 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _337 = _330;\n        }\n        if (_337)\n        {\n            _918 = m.xy;\n        }\n        else\n        {\n            vec3 _346 = m;\n            vec2 _348 = _346.xy * fa_mesh_fs_params[6].x;\n            vec3 _960 = _346;\n            _960.x = _348.x;\n            _960.y = _348.y;\n            m = _960;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _960;\n            _895 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _379 = fa_tex_fix(param_12, param_13);\n    vec4 _963 = mrt;\n    _963.x = _379.x;\n    _963.y = _379.y;\n    _963.z = _379.z;\n    mrt = _963;\n    vec4 _411 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _411.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _423 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _455 = fa_tex_fix(param_20, param_21);\n    float _900 = fa_mesh_fs_params[20].x;\n    float _901 = fa_mesh_fs_params[20].y;\n    float _904 = fa_mesh_fs_params[20].z;\n    float _903 = fa_mesh_fs_params[21].w;\n    float _906 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _900 *= _423.y;\n            _901 *= _423.z;\n            _903 *= _411.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _904 *= mrt.x;\n            _906 *= mrt.w;\n        }\n    }\n    return Surface(_284.xyz, _284.w, _895, clamp(fa_mesh_fs_params[5].x * _379.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _379.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_423.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _455), _900, _901, fa_mesh_fs_params[21].xyz, _903, _904, fa_mesh_fs_params[20].w, _906, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _918);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _766 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _766 = -_766;\n    }\n    vec2 param = fa_uv;\n    vec2 _615 = fa_retro_uv(param);\n    vec3 _625 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _766, fa_world_tangent, _615, fa_vertex_color, _625, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _766, fa_world_tangent, _615, fa_vertex_color, _625, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _640 = normalize(param_3.normal);\n    vec3 _655 = normalize(vec3(dot(fa_pre_r0, _640), dot(fa_pre_r1, _640), dot(fa_pre_r2, _640)));\n    float _667 = _655.z;\n    vec2 e = _655.xy / vec2((abs(_655.x) + abs(_655.y)) + abs(_667));\n    if (_667 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _710 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _717;\n    if (_710)\n    {\n        _717 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _717 = _710;\n    }\n    if (_717)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_80",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _380 = int(fa_skin[0].y);\n    if (_380 < 0)\n    {\n        return;\n    }\n    int param = _380;\n    vec4 _389 = fa_pal_texel(param);\n    int _395 = min(int(_389.x), 64);\n    int _399 = int(_389.y);\n    int _404 = max(int(_389.z), 1);\n    int _408 = int(_389.w);\n    int _411 = _408 & 1;\n    int _412 = 1 + _411;\n    int _416 = _412 + ((_408 >> 1) & 1);\n    if (gl_VertexID >= _399)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _456;\n    for (int i = 0; i < _395; i++)\n    {\n        int param_1 = (_380 + 1) + (i >> 1);\n        vec4 _451 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _456 = _451.xy;\n        }\n        else\n        {\n            _456 = _451.zw;\n        }\n        int _474 = ((int(_456.x) * _399) + gl_VertexID) * _416;\n        int param_2 = _474;\n        int param_3 = _404;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _456.y);\n        if (shading)\n        {\n            if (_411 != 0)\n            {\n                int param_4 = _474 + 1;\n                int param_5 = _404;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _456.y);\n            }\n            if ((_408 & 2) != 0)\n            {\n                int param_6 = _474 + _412;\n                int param_7 = _404;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _456.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _533 = tangent;\n    vec3 _535 = _533.xyz + dt;\n    tangent.x = _535.x;\n    tangent.y = _535.y;\n    tangent.z = _535.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _562 = fa_pal_texel(param);\n    int _567 = min(int(_562.x), 64);\n    int _571 = int(_562.y);\n    int _576 = max(int(_562.z), 1);\n    int _580 = int(_562.w);\n    int _588 = (1 + (_580 & 1)) + ((_580 >> 1) & 1);\n    if (gl_VertexID >= _571)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _619;\n    for (int i = 0; i < _567; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _614 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _619 = _614.xy;\n        }\n        else\n        {\n            _619 = _614.zw;\n        }\n        int param_2 = ((int(_619.x) * _571) + gl_VertexID) * _588;\n        int param_3 = _576;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _619.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _655 = int(fa_skin[0].z);\n    if (_655 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _655;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _765;\n    if (has_prev)\n    {\n        _765 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _765 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _780 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1045 = _780.uv;\n    VertexData param_6 = _780;\n    vertex(param_6);\n    _1045 = param_6.uv;\n    mat4 _788 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _795 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _795;\n    vec4 _816 = fa_retro_snap(param_7);\n    vec2 param_8 = _1045;\n    vec4 param_9 = _816;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_788 * _795).z;\n    fa_pre_r0 = vec3(_788[0].x, _788[1].x, _788[2].x);\n    fa_pre_r1 = vec3(_788[0].y, _788[1].y, _788[2].y);\n    fa_pre_r2 = vec3(_788[0].z, _788[1].z, _788[2].z);\n    gl_Position = _816;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_765)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _795).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_232",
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
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_377",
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
            "inst_name": "_761",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _389 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _389;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _389 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _389 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _107 = fa_mesh_vs_params[11].x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        vec2 _128 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        vec2 _144 = (floor(((_129.xy / vec2(_132)) * _128) + vec2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _156;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _509 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _509;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _509 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _509 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _838 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _838;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _651;\n    if (has_prev)\n    {\n        _651 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _651 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _666 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _940 = _666.uv;\n    VertexData param_6 = _666;\n    vertex(param_6);\n    _940 = param_6.uv;\n    mat4 _674 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _681 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _681;\n    vec4 _702 = fa_retro_snap(param_7);\n    vec2 param_8 = _940;\n    vec4 param_9 = _702;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_674 * _681).z;\n    fa_pre_r0 = vec3(_674[0].x, _674[1].x, _674[2].x);\n    fa_pre_r1 = vec3(_674[0].y, _674[1].y, _674[2].y);\n    fa_pre_r2 = vec3(_674[0].z, _674[1].z, _674[2].z);\n    gl_Position = _702;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_651)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _681).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _898 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _898;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_100",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_222",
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
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_361",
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
            "inst_name": "_647",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\nlayout(binding = 3) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _203 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_203 >> 16) & 255), float((_203 >> 8) & 255), float(_203 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _632 = int(fa_skin[0].y);\n    if (_632 < 0)\n    {\n        return;\n    }\n    int param = _632;\n    vec4 _641 = fa_pal_texel(param);\n    int _647 = min(int(_641.x), 64);\n    int _651 = int(_641.y);\n    int _656 = max(int(_641.z), 1);\n    int _660 = int(_641.w);\n    int _663 = _660 & 1;\n    int _664 = 1 + _663;\n    int _668 = _664 + ((_660 >> 1) & 1);\n    if (gl_VertexID >= _651)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _708;\n    for (int i = 0; i < _647; i++)\n    {\n        int param_1 = (_632 + 1) + (i >> 1);\n        vec4 _703 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _708 = _703.xy;\n        }\n        else\n        {\n            _708 = _703.zw;\n        }\n        int _726 = ((int(_708.x) * _651) + gl_VertexID) * _668;\n        int param_2 = _726;\n        int param_3 = _656;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _708.y);\n        if (shading)\n        {\n            if (_663 != 0)\n            {\n                int param_4 = _726 + 1;\n                int param_5 = _656;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _708.y);\n            }\n            if ((_660 & 2) != 0)\n            {\n                int param_6 = _726 + _664;\n                int param_7 = _656;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _708.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _785 = tangent;\n    vec3 _787 = _785.xyz + dt;\n    tangent.x = _787.x;\n    tangent.y = _787.y;\n    tangent.z = _787.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _413 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _413;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _413 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _413 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _131 = fa_mesh_vs_params[11].x > 0.0;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        vec2 _152 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _153 = p;\n        float _156 = p.w;\n        float _167 = p.w;\n        vec2 _168 = (floor(((_153.xy / vec2(_156)) * _152) + vec2(0.5)) / _152) * _167;\n        p.x = _168.x;\n        p.y = _168.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _180;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _180 = uv * p.w;\n    }\n    else\n    {\n        _180 = uv;\n    }\n    return _180;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _533 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _533;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _533 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _533 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _814 = fa_pal_texel(param);\n    int _819 = min(int(_814.x), 64);\n    int _823 = int(_814.y);\n    int _828 = max(int(_814.z), 1);\n    int _832 = int(_814.w);\n    int _840 = (1 + (_832 & 1)) + ((_832 >> 1) & 1);\n    if (gl_VertexID >= _823)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _871;\n    for (int i = 0; i < _819; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _866 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _871 = _866.xy;\n        }\n        else\n        {\n            _871 = _866.zw;\n        }\n        int param_2 = ((int(_871.x) * _823) + gl_VertexID) * _840;\n        int param_3 = _828;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _871.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _907 = int(fa_skin[0].z);\n    if (_907 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _907;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1198 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1198) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1012;\n    if (has_prev)\n    {\n        _1012 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1012 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1027 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1318 = _1027.uv;\n    VertexData param_6 = _1027;\n    vertex(param_6);\n    _1318 = param_6.uv;\n    mat4 _1035 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1042 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1042;\n    vec4 _1063 = fa_retro_snap(param_7);\n    vec2 param_8 = _1318;\n    vec4 param_9 = _1063;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1035 * _1042).z;\n    fa_pre_r0 = vec3(_1035[0].x, _1035[1].x, _1035[2].x);\n    fa_pre_r1 = vec3(_1035[0].y, _1035[1].y, _1035[2].y);\n    fa_pre_r2 = vec3(_1035[0].z, _1035[1].z, _1035[2].z);\n    gl_Position = _1063;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1012)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1042).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1280 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1280;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_124",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_246",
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
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_385",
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
            "inst_name": "_1008",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[14];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_191",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _79 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_79 >> 16) & 255), float((_79 >> 8) & 255), float(_79 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _277 = int(fa_skin[0].y);\n    if (_277 < 0)\n    {\n        return;\n    }\n    int param = _277;\n    vec4 _286 = fa_pal_texel(param);\n    int _292 = min(int(_286.x), 64);\n    int _296 = int(_286.y);\n    int _301 = max(int(_286.z), 1);\n    int _305 = int(_286.w);\n    int _308 = _305 & 1;\n    int _309 = 1 + _308;\n    int _313 = _309 + ((_305 >> 1) & 1);\n    if (gl_VertexID >= _296)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _353;\n    for (int i = 0; i < _292; i++)\n    {\n        int param_1 = (_277 + 1) + (i >> 1);\n        vec4 _348 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _353 = _348.xy;\n        }\n        else\n        {\n            _353 = _348.zw;\n        }\n        int _371 = ((int(_353.x) * _296) + gl_VertexID) * _313;\n        int param_2 = _371;\n        int param_3 = _301;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _353.y);\n        if (shading)\n        {\n            if (_308 != 0)\n            {\n                int param_4 = _371 + 1;\n                int param_5 = _301;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _353.y);\n            }\n            if ((_305 & 2) != 0)\n            {\n                int param_6 = _371 + _309;\n                int param_7 = _301;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _353.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _430 = tangent;\n    vec3 _432 = _430.xyz + dt;\n    tangent.x = _432.x;\n    tangent.y = _432.y;\n    tangent.z = _432.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _158 = cross(model[1].xyz, model[2].xyz);\n    float _162 = (dot(model[0].xyz, _158) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_158 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _162, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _162), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_120",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_214",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_274",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _284 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _284;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _284 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _284 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _66 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_66 >> 16) & 255), float((_66 >> 8) & 255), float(_66 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _149 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _149, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _149), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _431 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _431;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_201",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_255",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _303 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _303;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _303 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _303 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _402 = int(fa_skin[0].y);\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    vec4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexID >= _421)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _478;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        vec4 _473 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _478 = _473.xy;\n        }\n        else\n        {\n            _478 = _473.zw;\n        }\n        int _496 = ((int(_478.x) * _421) + gl_VertexID) * _438;\n        int param_2 = _496;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _478.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _496 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _478.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _496 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _478.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _555 = tangent;\n    vec3 _557 = _555.xyz + dt;\n    tangent.x = _557.x;\n    tangent.y = _557.y;\n    tangent.z = _557.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _164 = cross(model[1].xyz, model[2].xyz);\n    float _168 = (dot(model[0].xyz, _164) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_164 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _168, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _168), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _642 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _642;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_126",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_220",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_274",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
