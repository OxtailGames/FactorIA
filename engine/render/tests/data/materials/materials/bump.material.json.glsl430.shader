{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "5b788fd37570a1af052bd06552059ff7f47ee1b3e6572d308c358f0e08a9c0a4",
  "slang": "glsl430",
  "params": [
    "lift"
  ],
  "textures": [
    "height"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_material_vs[1];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _306 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _447 = _306.uv;\n    VertexData param_6 = _306;\n    vertex(param_6);\n    _447 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _339 = fa_retro_snap(param_7);\n    vec2 param_8 = _447;\n    vec4 param_9 = _339;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _339;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4948[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[59];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D height_height_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8095;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8095 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8095 = uv;\n    }\n    return _8095;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1614 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1621;\n    if (!_1614)\n    {\n        _1621 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1621 = _1614;\n    }\n    bool _1629;\n    if (!_1621)\n    {\n        _1629 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1629 = _1621;\n    }\n    bool _1636;\n    if (!_1629)\n    {\n        _1636 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1636 = _1629;\n    }\n    bool _1643;\n    if (!_1636)\n    {\n        _1643 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1643 = _1636;\n    }\n    if (_1643)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1653 = vec4(world_pos, 1.0);\n    float _1659 = dot(fa_mesh_fs_params[16], _1653);\n    if (!(_1659 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1681 = vec2(dot(fa_mesh_fs_params[14], _1653), dot(fa_mesh_fs_params[15], _1653)) / vec2(_1659);\n    int _1685 = int(fa_mesh_fs_params[18].x);\n    int _1689 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1689) + clamp(int(floor(((_1681.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1689 - 1)) * _1685)) + clamp(int(floor(((_1681.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1685 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1765 = fa_cluster_texel(param);\n    return ivec2(int(_1765.x), int(_1765.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6877 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6880 = fwidth(_6877);\n    bool _6883 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6890;\n    if (!_6883)\n    {\n        _6890 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6890 = _6883;\n    }\n    if (_6890)\n    {\n        fa_rt_slope = min(1.5 * _6880, 0.100000001490116119384765625 * _6877);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6906 = fa_cluster_lookup(param);\n    fa_cl_slot = _6906.x;\n    fa_cl_local = _6906.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8079 = fa_linear_to_srgb(param);\n        c = _8079;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8087 = fa_srgb_to_linear(param_1);\n            c = _8087;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _559;\n    if (i.front_facing)\n    {\n        _559 = i.world_normal;\n    }\n    else\n    {\n        _559 = -i.world_normal;\n    }\n    vec3 _583 = normalize(i.world_tangent.xyz - (_559 * dot(_559, i.world_tangent.xyz)));\n    vec3 _610 = normalize(((_583 * m.x) + ((cross(_559, _583) * i.world_tangent.w) * m.y)) + (_559 * m.z));\n    vec3 _613;\n    if (i.front_facing)\n    {\n        _613 = _610;\n    }\n    else\n    {\n        _613 = -_610;\n    }\n    return _613;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8227 = fa_tex_fix(param_2, param_3);\n    vec4 _10909 = base_t;\n    _10909.x = _8227.x;\n    _10909.y = _8227.y;\n    _10909.z = _8227.z;\n    base_t = _10909;\n    vec4 _8241 = (_10909 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10636 = i.world_normal;\n    vec2 _10659 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8276 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8276 * 2.0) - vec3(1.0);\n        bool _8283 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8290;\n        if (_8283)\n        {\n            _8290 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8290 = _8283;\n        }\n        if (_8290)\n        {\n            _10659 = m.xy;\n        }\n        else\n        {\n            vec3 _8299 = m;\n            vec2 _8301 = _8299.xy * fa_mesh_fs_params[6].x;\n            vec3 _10917 = _8299;\n            _10917.x = _8301.x;\n            _10917.y = _8301.y;\n            m = _10917;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10917;\n            _10636 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8331 = fa_tex_fix(param_12, param_13);\n    vec4 _10920 = mrt;\n    _10920.x = _8331.x;\n    _10920.y = _8331.y;\n    _10920.z = _8331.z;\n    mrt = _10920;\n    vec4 _8361 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8361.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8372 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8404 = fa_tex_fix(param_20, param_21);\n    float _10641 = fa_mesh_fs_params[20].x;\n    float _10642 = fa_mesh_fs_params[20].y;\n    float _10645 = fa_mesh_fs_params[20].z;\n    float _10644 = fa_mesh_fs_params[21].w;\n    float _10647 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10641 *= _8372.y;\n            _10642 *= _8372.z;\n            _10644 *= _8361.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10645 *= mrt.x;\n            _10647 *= mrt.w;\n        }\n    }\n    return Surface(_8241.xyz, _8241.w, _10636, clamp(fa_mesh_fs_params[5].x * _8331.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8331.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8372.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8404), _10641, _10642, fa_mesh_fs_params[21].xyz, _10644, _10645, fa_mesh_fs_params[20].w, _10647, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10659);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1845 = rect.zw - rect.xy;\n    vec2 _1849 = _1845 * atlas;\n    vec2 _1853 = ddx * _1849;\n    vec2 _1857 = ddy * _1849;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1845), clamp(0.5 * log2(max(max(dot(_1853, _1853), dot(_1857, _1857)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1890 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1897;\n    if (!_1890)\n    {\n        _1897 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1897 = _1890;\n    }\n    if (_1897)\n    {\n        return;\n    }\n    vec3 _1903 = dFdx(world_pos);\n    vec3 _1906 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1910 = fa_cluster_texel(param);\n    int _1914 = int(_1910.w);\n    if (_1914 < 1)\n    {\n        return;\n    }\n    int _1924 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1924;\n    vec4 _1928 = fa_light_texel(param_1);\n    vec2 _1931 = _1928.yz;\n    int _1935 = int(_1928.w);\n    int param_2 = _1924 + 1;\n    vec4 _1940 = fa_light_texel(param_2);\n    float _1941 = _1940.x;\n    int _1947 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1951 = int(_1910.z);\n    vec3 _2216;\n    for (int k = 0; k < _1914; k++)\n    {\n        int _1964 = _1951 + k;\n        int param_3 = _1935 + (_1964 >> 2);\n        int _1981 = (_1924 + 2) + (int(fa_light_texel(param_3)[_1964 & 3]) * 7);\n        int param_4 = _1981 + 6;\n        vec4 _1986 = fa_light_texel(param_4);\n        if (((int(_1986.w + 0.5) >> _1947) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1981;\n        vec4 _2001 = fa_light_texel(param_5);\n        int param_6 = _1981 + 1;\n        vec4 _2006 = fa_light_texel(param_6);\n        int param_7 = _1981 + 2;\n        vec4 _2011 = fa_light_texel(param_7);\n        vec3 _2014 = _2001.xyz;\n        float _2019 = dot(_2014, world_pos) + _2001.w;\n        vec3 _2021 = _2006.xyz;\n        float _2026 = dot(_2021, world_pos) + _2006.w;\n        vec3 _2028 = _2011.xyz;\n        float _2033 = dot(_2028, world_pos) + _2011.w;\n        bool _2038 = abs(_2019) > 0.5;\n        bool _2046;\n        if (!_2038)\n        {\n            _2046 = abs(_2026) > 0.5;\n        }\n        else\n        {\n            _2046 = _2038;\n        }\n        bool _2054;\n        if (!_2046)\n        {\n            _2054 = abs(_2033) > 0.5;\n        }\n        else\n        {\n            _2054 = _2046;\n        }\n        if (_2054)\n        {\n            continue;\n        }\n        float _2069 = clamp(dot(geo_normal, normalize(_2028)) * _1986.z, 0.0, 1.0);\n        if (_2069 <= 0.0)\n        {\n            continue;\n        }\n        float _2089 = (clamp((0.5 - abs(_2033)) * 10.0, 0.0, 1.0) * _2069) * _1986.x;\n        vec2 _2097 = vec2(_2019 + 0.5, 0.5 - _2026);\n        vec2 _2107 = vec2(dot(_2014, _1903), dot(_2021, _1903));\n        vec2 _2117 = vec2(dot(_2014, _1906), dot(_2021, _1906));\n        int param_8 = _1981 + 5;\n        vec4 _2122 = fa_light_texel(param_8);\n        int param_9 = _1981 + 3;\n        vec4 _2127 = fa_light_texel(param_9);\n        int param_10 = _1981 + 4;\n        vec4 _2132 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2122.xyz;\n        bool _2142 = _2127.z > _2127.x;\n        if (_2142)\n        {\n            vec4 param_11 = _2127;\n            vec2 param_12 = _2097;\n            vec2 param_13 = _1931;\n            vec2 param_14 = _2107;\n            vec2 param_15 = _2117;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1941 > 0.5) && (_1941 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2168 = fa_dc_to_linear(param_16);\n                vec4 _10736 = tx;\n                _10736.x = _2168.x;\n                _10736.y = _2168.y;\n                _10736.z = _2168.z;\n                tx = _10736;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2089 * tex_a) * _2122.w, 0.0, 1.0)));\n        if (_2132.z > _2132.x)\n        {\n            vec4 param_17 = _2132;\n            vec2 param_18 = _2097;\n            vec2 param_19 = _1931;\n            vec2 param_20 = _2107;\n            vec2 param_21 = _2117;\n            vec4 _2212 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1941 > 1.5)\n            {\n                vec3 param_22 = _2212.xyz;\n                vec3 _2222 = fa_dc_to_srgb(param_22);\n                _2216 = _2222;\n            }\n            else\n            {\n                _2216 = _2212.xyz;\n            }\n            vec3 _2231 = (_2216 * 2.0) - vec3(1.0);\n            vec2 _2236 = _2231.xy * _1986.y;\n            vec3 _2258 = (normalize(_2014) * _2236.x) + (normalize(_2021) * _2236.y);\n            vec3 _2261 = normalize(normal);\n            normal = normalize(mix(_2261, normalize((_2261 * max(_2231.z, 0.0500000007450580596923828125)) + (_2258 - (_2261 * dot(_2261, _2258)))), vec3(clamp(_2089 * (_2142 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvoid fa_apply_weather(inout Surface s)\n{\n    float _8518 = clamp(fa_mesh_fs_params[58].x, 0.0, 1.0);\n    float _8522 = clamp(fa_mesh_fs_params[58].y, 0.0, 1.0);\n    if ((_8518 <= 0.0) && (_8522 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8534 = s.normal;\n    float _8538 = _8522 * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8534).y);\n    float _8541 = s.metallic;\n    float _8543 = 1.0 - clamp(_8541, 0.0, 1.0);\n    float _8547 = 1.0 - _8538;\n    float _8548 = _8518 * _8547;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8548) * _8543));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8548);\n    float _8571 = (0.300000011920928955078125 * _8548) * _8543;\n    if (_8571 > s.clearcoat)\n    {\n        s.clearcoat = _8571;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8538 * 0.949999988079071044921875));\n    s.metallic *= _8547;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8538);\n    s.clearcoat *= _8547;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4873 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4881 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4884 = int(_4873);\n    int _4887 = int(_4881);\n    float _4897 = _4881 - float(_4887);\n    int _4952 = (_4884 * 9) + _4887;\n    int _4972 = ((_4884 + 1) * 9) + _4887;\n    return mix(mix(_4948[_4952], _4948[_4952 + 1], _4897), mix(_4948[_4972], _4948[_4972 + 1], _4897), _4873 - float(_4884));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10545 = false;\n    float _10546 = 1.0;\n    float _10547 = 1.0;\n    float _10548 = 1.0;\n    float _10549 = 0.0;\n    float _10550 = 0.0;\n    float _10551 = 0.0;\n    float _10552 = 0.0;\n    float _10554 = 1.0;\n    bool _10555 = false;\n    vec3 _10556 = vec3(0.0);\n    float _10557 = 1.0;\n    float _10558 = 1.0;\n    float _10559 = 1.0;\n    float _10560 = 0.0;\n    float _10561 = 0.0;\n    vec3 _10562 = vec3(1.0, 0.0, 0.0);\n    vec3 _10563 = vec3(0.0, 0.0, 1.0);\n    float _10564 = 1.0;\n    float _10565 = 1.0;\n    bool _10566 = false;\n    float _10567 = 0.0;\n    vec3 _10568 = vec3(1.0, 0.0, 0.0);\n    float _10569 = 0.0;\n    float _10570 = 0.0;\n    vec3 _10571 = vec3(1.0);\n    float _10572 = 0.0;\n    float _5032 = clamp(s.specular, 0.0, 1.0);\n    float _5036 = clamp(s.ior, 1.0, 3.0);\n    bool _5041 = (_5032 != 1.0) || (_5036 != 1.5);\n    bool _5050;\n    if (!_5041)\n    {\n        _5050 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5050 = _5041;\n    }\n    if (_5050)\n    {\n        float _5058 = (_5036 - 1.0) / (_5036 + 1.0);\n        f0 = mix(min(vec3(_5058 * _5058) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5032, s.albedo, vec3(metallic));\n        _10546 = mix(_5032, 1.0, metallic);\n        _10545 = true;\n    }\n    float _5085 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5085 > 0.0)\n    {\n        float _5093 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10549 = _5085;\n        _10550 = _5093;\n        float _5100 = _5093 * _5093;\n        _10551 = _5100;\n        _10552 = _5100 * _5100;\n        float _5112 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10554 = _5112;\n        _10547 = 1.0 - (_5085 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5112, 0.0, 1.0), 5.0))));\n        _10545 = true;\n    }\n    vec3 _5131 = max(s.sheen_color, vec3(0.0));\n    float _5140 = max(_5131.x, max(_5131.y, _5131.z));\n    if (_5140 > 0.0)\n    {\n        float _5148 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10555 = true;\n        _10556 = _5131;\n        _10557 = _5148;\n        _10558 = _5148 * _5148;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5148;\n        float _5165 = fa_sheen_albedo(param, param_1);\n        _10560 = _5165;\n        _10559 = 1.0 - min(_5140 * _5165, 1.0);\n        _10545 = true;\n    }\n    _10548 = _10547 * _10559;\n    float _5184 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5184 != 0.0)\n    {\n        vec3 _5199 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5199;\n        if (dot(_5199, _5199) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5211 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5211.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5211.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5211.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5215 = t;\n        vec3 _5216 = normalize(_5215);\n        t = _5216;\n        vec3 _5241 = normalize((_5216 * cos(s.anisotropy_rotation)) + ((cross(n, _5216) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10562 = _5241;\n        _10563 = cross(n, _5241);\n        float _5251 = roughness * roughness;\n        float _5257 = mix(_5251, 1.0, _5184 * _5184);\n        bool _5259 = _5184 > 0.0;\n        _10564 = _5259 ? _5257 : _5251;\n        _10565 = _5259 ? _5251 : _5257;\n        _10561 = _5184;\n        _10545 = true;\n    }\n    float _5276 = clamp(s.hair, 0.0, 1.0);\n    if (_5276 > 0.0)\n    {\n        vec3 _5291 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5291;\n        if (dot(_5291, _5291) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5302 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5302.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5302.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5302.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5306 = t_1;\n        vec3 _5307 = normalize(_5306);\n        t_1 = _5307;\n        vec3 _5316 = cross(n, _5307) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10568 = normalize((t_1 * s.hair_flow.x) + (_5316 * s.hair_flow.y));\n        }\n        else\n        {\n            _10568 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5316 * sin(s.anisotropy_rotation)));\n        }\n        _10566 = true;\n        _10567 = _5276;\n        _10569 = clamp(s.hair_shift, -1.0, 1.0);\n        _10570 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10571 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10572 = clamp(s.hair_wrap, 0.0, 1.0) * _5276;\n        _10545 = true;\n    }\n    return FaLayers(_10545, _10546, _10547, _10548, _10549, _10550, _10551, _10552, i.world_normal, _10554, _10555, _10556, _10557, _10558, _10559, _10560, _10561, _10562, _10563, _10564, _10565, _10566, _10567, _10568, _10569, _10570, _10571, _10572);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4028 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4028;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[58].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4684 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4689 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4684 > 0.0005000000237487256526947021484375)\n    {\n        if (_4689)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4684;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4684;\n        }\n    }\n    bool _4740 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4740)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4771 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4771)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4689 || _4740) || _4771)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4048 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4051 = _4048.x;\n    float _4053 = _4048.z;\n    vec2 e = vec2(_4051, _4053);\n    if (_4048.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4053)) * ((_4051 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4051)) * ((_4053 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8626 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8631 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8636 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8641 = fa_light_texel(param_3);\n    bool _8644 = _8641.z < 0.5;\n    bool _8652;\n    if (!_8644)\n    {\n        _8652 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8652 = _8644;\n    }\n    if (_8652)\n    {\n        return vec3(0.0);\n    }\n    float _8659 = max(_8626.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8662 = _8631.xyz;\n    vec3 _8666 = _8626.xyz;\n    vec3 _8670 = (fa_world_pos - _8666) / vec3(_8659);\n    vec3 _8679 = min(_8670 + vec3(0.5), (_8662 - vec3(0.5)) - _8670);\n    float _8688 = min(_8679.x, min(_8679.y, _8679.z));\n    if (!(_8688 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8703 = _8662 - vec3(1.0);\n    vec3 _8704 = clamp(_8670, vec3(0.0), _8703);\n    vec3 _8712 = min(floor(_8704), max(_8662 - vec3(2.0), vec3(0.0)));\n    vec3 _8716 = _8704 - _8712;\n    vec3 _8727 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8659));\n    int _8732 = int(_8636.y + 0.5);\n    float _8737 = 0.3257350027561187744140625 * n.y;\n    float _8741 = 0.3257350027561187744140625 * n.z;\n    float _8745 = 0.3257350027561187744140625 * n.x;\n    float _8752 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8759 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8768 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8775 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8788 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8795 = 8 + int(_8641.w);\n    float _8822;\n    float _8835;\n    float _8849;\n    for (int k = 0; k < _8795; k++)\n    {\n        float _8808 = float(k & 1);\n        float _8812 = float((k >> 1) & 1);\n        float _8816 = float((k >> 2) & 1);\n        if (_8808 > 0.5)\n        {\n            _8822 = _8716.x;\n        }\n        else\n        {\n            _8822 = 1.0 - _8716.x;\n        }\n        if (_8812 > 0.5)\n        {\n            _8835 = _8716.y;\n        }\n        else\n        {\n            _8835 = 1.0 - _8716.y;\n        }\n        if (_8816 > 0.5)\n        {\n            _8849 = _8716.z;\n        }\n        else\n        {\n            _8849 = 1.0 - _8716.z;\n        }\n        float _8859 = (_8822 * _8835) * _8849;\n        if (!(_8859 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8872 = min(_8712 + vec3(_8808, _8812, _8816), _8703);\n        int _8892 = int(((_8636.x + _8872.x) + (_8631.x * (_8872.y + (_8631.y * _8872.z)))) + 0.5);\n        vec2 _8907 = vec2(float(_8892 % _8732) * 10.0, 1024.0 + (float(_8892 / _8732) * 11.0));\n        vec2 param_4 = _8907 + vec2(9.5, 10.5);\n        vec4 _8915 = fa_gi_fetch(param_4);\n        bool _8918 = _8915.y < 0.5;\n        bool _8927;\n        if (!_8918)\n        {\n            _8927 = _8915.x > _8641.y;\n        }\n        else\n        {\n            _8927 = _8918;\n        }\n        if (_8927)\n        {\n            continue;\n        }\n        vec3 _8939 = _8727 - (_8666 + (_8872 * _8659));\n        float _8942 = length(_8939);\n        vec3 _8948 = _8939 / vec3(max(_8942, 9.9999997473787516355514526367188e-05));\n        float _8958 = max(9.9999997473787516355514526367188e-05, (dot(-_8948, n) + 1.0) * 0.5);\n        float w = _8859 * (_8958 * _8958);\n        vec3 param_5 = _8948;\n        vec2 param_6 = (_8907 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8977 = fa_gi_fetch(param_6);\n        float _8984 = _8942 / max(_8636.z, 9.9999997473787516355514526367188e-05);\n        float _8987 = _8977.x;\n        if (_8984 > _8987)\n        {\n            float _9000 = max(_8977.y - (_8987 * _8987), 0.0);\n            float _9005 = _8984 - _8987;\n            float _9014 = _9000 / max(_9000 + (_9005 * _9005), 9.9999999600419720025001879548654e-13);\n            w *= ((_9014 * _9014) * _9014);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8907 + vec2(0.5, 10.5);\n        vec2 param_8 = _8907 + vec2(1.5, 10.5);\n        vec2 param_9 = _8907 + vec2(2.5, 10.5);\n        vec2 param_10 = _8907 + vec2(3.5, 10.5);\n        vec2 param_11 = _8907 + vec2(4.5, 10.5);\n        vec2 param_12 = _8907 + vec2(5.5, 10.5);\n        vec2 param_13 = _8907 + vec2(6.5, 10.5);\n        vec2 param_14 = _8907 + vec2(7.5, 10.5);\n        vec2 param_15 = _8907 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8737)) + (fa_gi_fetch(param_9).xyz * _8741)) + (fa_gi_fetch(param_10).xyz * _8745)) + (fa_gi_fetch(param_11).xyz * _8752)) + (fa_gi_fetch(param_12).xyz * _8759)) + (fa_gi_fetch(param_13).xyz * _8768)) + (fa_gi_fetch(param_14).xyz * _8775)) + (fa_gi_fetch(param_15).xyz * _8788)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8688 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9139;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9139 = _8641.x;\n    }\n    else\n    {\n        _9139 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8636.w * _9139);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9163 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9168 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9173 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9173) && (k < 8); k++)\n    {\n        int param = _9168 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9163;\n        vec3 _9198 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9203 = param_3 * left;\n        acc += (_9198 * _9203);\n        left -= _9203;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9232 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9232;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9274 = vec4(fa_world_pos, 1.0);\n        vec2 _9293 = vec2(dot(fa_mesh_fs_params[26], _9274), dot(fa_mesh_fs_params[27], _9274)) / vec2(max(dot(fa_mesh_fs_params[28], _9274), 9.9999997473787516355514526367188e-05));\n        float _9302;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9302 = (_9293.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9302 = 0.5 - (_9293.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9293.x * 0.5) + 0.5, _9302) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6847;\n    if (fa_lm.z > 0.5)\n    {\n        _6847 = 0.0;\n    }\n    else\n    {\n        _6847 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6858 = _6847 < 1.0;\n    bool _6864;\n    if (_6858)\n    {\n        int param = li;\n        _6864 = fa_light_baked(param);\n    }\n    else\n    {\n        _6864 = _6858;\n    }\n    return _6864 ? _6847 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _863 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _876 = (c - (ru * hx)) - p;\n        vec3 _882 = ru * (2.0 * hx);\n        float _888 = max(dot(_882, _882), 9.9999999392252902907785028219223e-09);\n        float _892 = dot(_876, _882);\n        float t = clamp((-_892) / _888, 0.0, 1.0);\n        if (_863)\n        {\n            float _907 = dot(r, _882);\n            float _913 = _888 - (_907 * _907);\n            if (abs(_913) > (9.9999997473787516355514526367188e-06 * _888))\n            {\n                t = clamp(((dot(r, _876) * _907) - _892) / _913, 0.0, 1.0);\n            }\n        }\n        return (p + _876) + (_882 * t);\n    }\n    vec3 q = p;\n    float _945 = dot(r, axis);\n    bool _953;\n    if (_863)\n    {\n        _953 = abs(_945) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _953 = _863;\n    }\n    if (_953)\n    {\n        float _963 = dot(c - p, axis) / _945;\n        if (_963 > 0.0)\n        {\n            q = p + (r * _963);\n        }\n    }\n    vec3 _976 = q - c;\n    vec2 xy = vec2(dot(_976, ru), dot(_976, uu));\n    if (shape > 0.5)\n    {\n        float _991 = length(xy);\n        if (_991 > hx)\n        {\n            xy *= (hx / _991);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _625 = abs(d);\n    float _627 = _625.x;\n    float _629 = _625.y;\n    bool _630 = _627 >= _629;\n    bool _638;\n    if (_630)\n    {\n        _638 = _627 >= _625.z;\n    }\n    else\n    {\n        _638 = _630;\n    }\n    int _639;\n    if (_638)\n    {\n        _639 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _653;\n        if (_629 >= _625.z)\n        {\n            _653 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _653 = (d.z > 0.0) ? 4 : 5;\n        }\n        _639 = _653;\n    }\n    return _639;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _783 = dot(d, right);\n    float _787 = dot(d, up);\n    float _798;\n    if (((_783 * _783) + (_787 * _787)) > 1.0000000133514319600180897396058e-10)\n    {\n        _798 = atan(_787, _783) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _798 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_798 - floor(_798)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1029 = fa_light_base(param);\n    bool _1033 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1029;\n    vec4 _1037 = fa_light_texel(param_1);\n    int param_2 = _1029 + 1;\n    vec4 _1042 = fa_light_texel(param_2);\n    float _1045 = _1042.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1057 = _1033 && (_1045 > 2.5);\n    fa_light_is_area = _1057;\n    bool _1059 = _1045 < 0.5;\n    vec3 l;\n    if (_1059)\n    {\n        l = normalize(_1037.xyz);\n        if (_1033)\n        {\n            int param_3 = _1029 + 6;\n            vec4 _1073 = fa_light_texel(param_3);\n            if (_1073.z > 0.5)\n            {\n                int param_4 = _1029 + 4;\n                vec4 _1083 = fa_light_texel(param_4);\n                int param_5 = _1029 + 5;\n                vec4 _1088 = fa_light_texel(param_5);\n                vec2 param_6 = _1073.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1083.xyz) * _1083.w, (-dot(world_pos, _1088.xyz)) * _1088.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1118 = _1037.xyz;\n        vec3 _1120 = _1118 - world_pos;\n        vec3 to_light = _1120;\n        float _1123 = length(_1120);\n        float reach = _1123;\n        bool front = true;\n        if (_1057)\n        {\n            int param_8 = _1029 + 7;\n            reach = max(_1123 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1029 + 4;\n            vec4 _1147 = fa_light_texel(param_9);\n            int param_10 = _1029 + 5;\n            vec4 _1152 = fa_light_texel(param_10);\n            int param_11 = _1029 + 6;\n            vec4 _1157 = fa_light_texel(param_11);\n            float _1158 = _1157.w;\n            int param_12 = _1029 + 2;\n            vec3 _1165 = normalize(fa_light_texel(param_12).xyz);\n            bool _1167 = _1158 > 1.5;\n            bool _1175;\n            if (!_1167)\n            {\n                _1175 = dot(_1165, to_light) < 0.0;\n            }\n            else\n            {\n                _1175 = _1167;\n            }\n            front = _1175;\n            vec3 r = vec3(0.0);\n            vec3 _1184 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1188 = dot(n, n) > 0.5;\n            bool _1196;\n            if (_1188)\n            {\n                _1196 = dot(_1184, _1184) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1196 = _1188;\n            }\n            if (_1196)\n            {\n                r = reflect(-normalize(_1184), normalize(n));\n            }\n            vec3 param_13 = _1118;\n            vec3 param_14 = _1165;\n            vec3 param_15 = _1147.xyz;\n            vec3 param_16 = _1152.xyz;\n            float param_17 = _1147.w;\n            float param_18 = _1152.w;\n            float param_19 = _1158;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1232 = length(to_light);\n        dist = _1232;\n        l = to_light / vec3(max(_1232, 9.9999997473787516355514526367188e-05));\n        float _1246 = reach / max(_1037.w, 0.001000000047497451305389404296875);\n        float _1252 = clamp(1.0 - (_1246 * _1246), 0.0, 1.0);\n        float _1254;\n        if (front)\n        {\n            _1254 = _1252 * _1252;\n        }\n        else\n        {\n            _1254 = 0.0;\n        }\n        atten = _1254;\n        bool _1265 = _1045 < 2.5;\n        if ((_1045 > 1.5) && _1265)\n        {\n            int param_22 = _1029 + 2;\n            vec4 _1273 = fa_light_texel(param_22);\n            float _1283 = _1273.w;\n            int param_23 = _1029 + 3;\n            vec4 _1288 = fa_light_texel(param_23);\n            float _1289 = _1288.x;\n            float cos_inner = _1289;\n            if (_1289 > 1.5)\n            {\n                cos_inner = mix(_1283, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1283, cos_inner, dot(-l, normalize(_1273.xyz)));\n        }\n        if (_1033 && (_1045 < 1.5))\n        {\n            int param_24 = _1029 + 6;\n            vec4 _1313 = fa_light_texel(param_24);\n            if (_1313.z > 0.5)\n            {\n                vec3 _1321 = -to_light;\n                int param_25 = _1029 + 4;\n                int param_26 = _1029 + 5;\n                vec3 _1335 = fa_light_texel(param_25).xyz;\n                vec3 _1339 = fa_light_texel(param_26).xyz;\n                vec3 _1348 = vec3(dot(_1321, _1335), dot(_1321, _1339), dot(_1321, cross(_1335, _1339)));\n                vec3 param_27 = _1348;\n                int _1352 = fa_cube_face(param_27);\n                int param_28 = _1352;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1379 = vec2(dot(_1348, cross(param_29, param_30)), dot(_1348, param_30)) / vec2(max(dot(_1348, param_29), 9.9999997473787516355514526367188e-05));\n                int _1383 = _1352 / 3;\n                vec2 param_31 = _1313.xy + (vec2(float(_1352 - (_1383 * 3)), float(_1383)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1379.x), 0.5 - (0.5 * _1379.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1029 + 7;\n            vec4 _1413 = fa_light_texel(param_33);\n            if (_1413.z > 0.5)\n            {\n                int param_34 = _1029 + 2;\n                int param_35 = _1029 + 4;\n                int param_36 = _1029 + 5;\n                vec2 param_37 = _1413.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1033 && _1265)\n            {\n                int param_42 = _1029 + 6;\n                vec4 _1460 = fa_light_texel(param_42);\n                int param_43 = _1029 + 7;\n                vec4 _1465 = fa_light_texel(param_43);\n                bool _1468 = _1460.z > 0.5;\n                bool _1475;\n                if (!_1468)\n                {\n                    _1475 = _1465.z > 0.5;\n                }\n                else\n                {\n                    _1475 = _1468;\n                }\n                if (_1475)\n                {\n                    int param_44 = _1029 + 2;\n                    vec4 _1482 = fa_light_texel(param_44);\n                    vec3 _1486 = normalize(_1482.xyz);\n                    int param_45 = _1029 + 4;\n                    vec4 _1491 = fa_light_texel(param_45);\n                    int param_46 = _1029 + 5;\n                    vec4 _1496 = fa_light_texel(param_46);\n                    if (_1468)\n                    {\n                        vec3 _1504 = -to_light;\n                        float _1511 = _1482.w;\n                        float _1527 = 0.5 / max(dot(_1504, _1486) * (sqrt(max(1.0 - (_1511 * _1511), 0.0)) / max(_1511, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1460.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1504, _1491.xyz) * _1527), 0.5 - (dot(_1504, _1496.xyz) * _1527));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1465.z > 0.5)\n                    {\n                        vec2 param_49 = _1465.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1486;\n                        vec3 param_52 = _1491.xyz;\n                        vec3 param_53 = _1496.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10533 = _1042.xyz * atten;\n    if (_1033)\n    {\n        _10533 *= fa_light_tint;\n    }\n    int _1596;\n    if (_1059)\n    {\n        _1596 = 0;\n    }\n    else\n    {\n        _1596 = ((_1045 > 1.5) && (_1045 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10533, atten, 1.0, dist, _1596);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2328;\n    if (i == 0)\n    {\n        _2328 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2344;\n        if (i == 1)\n        {\n            _2344 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2352;\n            if (i == 2)\n            {\n                _2352 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2352 = fa_shadows[24].w;\n            }\n            _2344 = _2352;\n        }\n        _2328 = _2344;\n    }\n    return _2328;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2385 = fa_shadow_depth(param, param_1);\n    float _2389;\n    if (conv.x < 0.5)\n    {\n        _2389 = _2385;\n    }\n    else\n    {\n        _2389 = (conv.y * conv.z) / (conv.z - (_2385 * (conv.z - conv.y)));\n    }\n    return _2389;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2435 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2441 = vec2(cos(_2435), sin(_2435));\n    vec2 dir = _2441;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2450;\n        if (k < 0.0)\n        {\n            _2450 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2450 = k;\n        }\n        float _2469 = clamp((_2450 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2488 = sqrt((float(i) + 0.5) * 0.0625) * _2469;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2488));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2502 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2502 < (zr - (_2488 * plane)))\n            {\n                sum += _2502;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2530 = sum / cnt;\n        float _2540;\n        if (k < 0.0)\n        {\n            _2540 = (-k) / max(_2530, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2540 = k;\n        }\n        radius = clamp(((max(zr - _2530, 0.0) * unit) * _2540) / texel_m, 1.5, 16.0);\n        dir = _2441;\n    }\n    float lit = 0.0;\n    int _2566 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2566; i_1++)\n    {\n        float _2585 = sqrt((float(i_1) + 0.5) / float(_2566)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2585));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2585 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2566);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2631 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2636 = clamp(dot(n, l), 0.0, 1.0);\n    float _2642 = sqrt(1.0 - (_2636 * _2636));\n    float _2650 = min(_2642 / max(_2636, 0.20000000298023223876953125), 4.0);\n    float _2655;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2655 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2655 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2680 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2655 * _2642)), 1.0);\n    float _2687 = _2680.x;\n    bool _2690 = _2687 < fa_shadows[ci * 1 + 16].x;\n    bool _2699;\n    if (!_2690)\n    {\n        _2699 = _2687 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2699 = _2690;\n    }\n    bool _2708;\n    if (!_2699)\n    {\n        _2708 = _2680.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2708 = _2699;\n    }\n    bool _2717;\n    if (!_2708)\n    {\n        _2717 = _2680.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2717 = _2708;\n    }\n    bool _2724;\n    if (!_2717)\n    {\n        _2724 = _2680.z > 1.0;\n    }\n    else\n    {\n        _2724 = _2717;\n    }\n    if (_2724)\n    {\n        return -1.0;\n    }\n    float _2732;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2732 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2732 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2680.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2680.z - ((_2732 * (1.0 + (0.5 * _2650))) / _2631);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2631;\n    float param_5 = _2631 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2650, 3.0)) * 0.5) / _2631;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3110 = int(fa_shadows[25].x + 0.5);\n    if (_3110 < 1)\n    {\n        return 1.0;\n    }\n    float _3125 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3110 - 1;\n    if (_3125 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3137 = _3110 > 1;\n    bool _3144;\n    if (_3137)\n    {\n        _3144 = _3125 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3144 = _3137;\n    }\n    if (_3144)\n    {\n        ci = 1;\n    }\n    bool _3148 = _3110 > 2;\n    bool _3155;\n    if (_3148)\n    {\n        _3155 = _3125 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        ci = 2;\n    }\n    bool _3159 = _3110 > 3;\n    bool _3166;\n    if (_3159)\n    {\n        _3166 = _3125 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3166 = _3159;\n    }\n    if (_3166)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3177 = min(_3110, 4);\n    float _3218;\n    for (int c = ci; c < _3177; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3197 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3197;\n            break;\n        }\n        if (_3197 < 0.0)\n        {\n            continue;\n        }\n        s = _3197;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3218 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3218 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3237 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3218, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3125 - (fa_shadow_split_at(param_7) - _3237)) / _3237, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3269;\n        if ((ci + 1) < _3110)\n        {\n            _3269 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3269 = 1.0;\n        }\n        s = mix(s, _3269, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3377 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3383;\n    if (_3377)\n    {\n        _3383 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3383 = _3377;\n    }\n    if (_3383)\n    {\n        float _3397 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3405 = vec4(fa_world_pos, 1.0);\n        float _3411 = dot(fa_mesh_fs_params[28], _3405);\n        if (_3411 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3430 = vec2(dot(fa_mesh_fs_params[26], _3405), dot(fa_mesh_fs_params[27], _3405)) / vec2(_3411);\n            float _3435 = (_3430.x * 0.5) + 0.5;\n            float _3439;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3439 = (_3430.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3439 = 0.5 - (_3430.y * 0.5);\n            }\n            bool _3455 = _3435 >= 0.0;\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3435 < 1.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3439 >= 0.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            bool _3473;\n            if (_3467)\n            {\n                _3473 = _3439 < 1.0;\n            }\n            else\n            {\n                _3473 = _3467;\n            }\n            if (_3473)\n            {\n                vec4 _3498 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3435, _3439) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3501 = _3498.w > 0.5;\n                bool _3517;\n                if (_3501)\n                {\n                    _3517 = abs(_3397 - _3498.x) <= (((0.00200000009499490261077880859375 * _3397) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3517 = _3501;\n                }\n                if (_3517)\n                {\n                    rt_hit = true;\n                    rt_vis = _3498.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3524 = !rt_hit;\n    bool _3531;\n    if (!_3524)\n    {\n        _3531 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3531 = _3524;\n    }\n    if (_3531)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3547;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3547 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3547 = rt_vis;\n        }\n        return _3547;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3570 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3573 = _3570.w > 0.5;\n    bool _3583;\n    if (_3573)\n    {\n        _3583 = abs(d - _3570.x) <= tol;\n    }\n    else\n    {\n        _3583 = _3573;\n    }\n    if (_3583)\n    {\n        best = min(best, mod(floor(_3570.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2790 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2810 = fa_light_texel(param);\n    float _2811 = _2810.x;\n    if (_2811 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2820 = int(_2811 + 0.5);\n    int param_1 = _2820;\n    vec4 _2824 = fa_light_texel(param_1);\n    int param_2 = _2820 + 1;\n    vec4 _2829 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2832 = _2824.y;\n    if (_2832 > 0.0)\n    {\n        float _2849 = 1.0 - smoothstep(0.75 * _2832, _2832, length(world - fa_shadows[27].xyz));\n        fade = _2849;\n        if (_2849 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2824.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2873 = (_2820 + 2) + (face * 6);\n    int param_4 = _2873;\n    int param_5 = _2873 + 1;\n    int param_6 = _2873 + 3;\n    vec4 _2887 = fa_light_texel(param_6);\n    int param_7 = _2873 + 4;\n    vec4 _2892 = fa_light_texel(param_7);\n    int param_8 = _2873 + 5;\n    vec4 _2897 = fa_light_texel(param_8);\n    float _2909 = _2897.x * max(dot(_2887, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2914 = clamp(dot(n, l), 0.0, 1.0);\n    float _2937 = clamp(dot(n, _2887.xyz), -1.0, 1.0);\n    float _2956 = min(sqrt(1.0 - (_2937 * _2937)) / max(abs(dot(n, world - lpos)) / max(dot(_2887, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2959 = _2829.y;\n    float _2961;\n    if (_2959 > 0.0)\n    {\n        _2961 = _2959;\n    }\n    else\n    {\n        _2961 = 1.5 * _2909;\n    }\n    vec4 _2981 = vec4(world + (n * (_2961 * sqrt(1.0 - (_2914 * _2914)))), 1.0);\n    float _2985 = dot(_2887, _2981);\n    float _2988 = _2897.y;\n    if (_2985 < _2988)\n    {\n        return 1.0;\n    }\n    vec2 _3003 = vec2(dot(fa_light_texel(param_4), _2981), dot(fa_light_texel(param_5), _2981)) / vec2(_2985);\n    float _3005 = _3003.x;\n    bool _3008 = _3005 < _2892.x;\n    bool _3017;\n    if (!_3008)\n    {\n        _3017 = _3005 > _2892.z;\n    }\n    else\n    {\n        _3017 = _3008;\n    }\n    bool _3026;\n    if (!_3017)\n    {\n        _3026 = _3003.y < _2892.y;\n    }\n    else\n    {\n        _3026 = _3017;\n    }\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3003.y > _2892.w;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    if (_3035)\n    {\n        return 1.0;\n    }\n    float _3041 = _2829.x;\n    float _3043;\n    if (_3041 > 0.0)\n    {\n        _3043 = _3041;\n    }\n    else\n    {\n        _3043 = 1.5 * _2909;\n    }\n    vec2 param_9 = _3003;\n    vec4 param_10 = _2892;\n    float param_11 = _2985 - (_3043 * (1.0 + (0.5 * _2956)));\n    float param_12 = _2909;\n    float param_13 = 1.0;\n    float param_14 = _2897.z * 0.25;\n    float param_15 = (_2909 * min(_2956, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2988, _2897.z);\n    int param_17 = int(_2824.z + 0.5);\n    float param_18 = _2824.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3603 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    bool _3615;\n    if (_3609)\n    {\n        _3615 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3615 = _3609;\n    }\n    if (_3615)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3627 = fa_light_texel(param);\n        float _3628 = _3627.z;\n        if (_3628 > 0.5)\n        {\n            traced = true;\n            float _3641 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3647 = ((0.00200000009499490261077880859375 * _3641) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3653 = vec4(world, 1.0);\n            float _3658 = dot(fa_mesh_fs_params[28], _3653);\n            if (_3658 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3675 = vec2(dot(fa_mesh_fs_params[26], _3653), dot(fa_mesh_fs_params[27], _3653)) / vec2(_3658);\n                float _3680 = (_3675.x * 0.5) + 0.5;\n                float _3684;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3684 = (_3675.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3684 = 0.5 - (_3675.y * 0.5);\n                }\n                bool _3700 = _3680 >= 0.0;\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3680 < 1.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3684 >= 0.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                bool _3718;\n                if (_3712)\n                {\n                    _3718 = _3684 < 1.0;\n                }\n                else\n                {\n                    _3718 = _3712;\n                }\n                if (_3718)\n                {\n                    ivec2 _3725 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3736 = clamp(ivec2(vec2(_3680, _3684) * fa_mesh_fs_params[24].zw), ivec2(0), _3725 - ivec2(1));\n                    float _3740;\n                    if (_3628 < 1.5)\n                    {\n                        _3740 = 1.0;\n                    }\n                    else\n                    {\n                        _3740 = (_3628 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3755 = texelFetch(fa_screen_tex_fa_shadow_smp, _3736, 0);\n                    bool _3758 = _3755.w > 0.5;\n                    bool _3768;\n                    if (_3758)\n                    {\n                        _3768 = abs(_3641 - _3755.x) <= _3647;\n                    }\n                    else\n                    {\n                        _3768 = _3758;\n                    }\n                    if (_3768)\n                    {\n                        best = mod(floor(_3755.z / _3740), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3736 + ivec2(-1);\n                        ivec2 param_2 = _3725;\n                        float param_3 = _3641;\n                        float param_4 = _3647;\n                        float param_5 = _3740;\n                        float param_6 = best;\n                        float _3794 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3794;\n                        ivec2 param_7 = _3736 + ivec2(0, -1);\n                        ivec2 param_8 = _3725;\n                        float param_9 = _3641;\n                        float param_10 = _3647;\n                        float param_11 = _3740;\n                        float param_12 = _3794;\n                        float _3809 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3809;\n                        ivec2 param_13 = _3736 + ivec2(1, -1);\n                        ivec2 param_14 = _3725;\n                        float param_15 = _3641;\n                        float param_16 = _3647;\n                        float param_17 = _3740;\n                        float param_18 = _3809;\n                        float _3824 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3824;\n                        ivec2 param_19 = _3736 + ivec2(-1, 0);\n                        ivec2 param_20 = _3725;\n                        float param_21 = _3641;\n                        float param_22 = _3647;\n                        float param_23 = _3740;\n                        float param_24 = _3824;\n                        float _3839 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3839;\n                        ivec2 param_25 = _3736 + ivec2(1, 0);\n                        ivec2 param_26 = _3725;\n                        float param_27 = _3641;\n                        float param_28 = _3647;\n                        float param_29 = _3740;\n                        float param_30 = _3839;\n                        float _3854 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3854;\n                        ivec2 param_31 = _3736 + ivec2(-1, 1);\n                        ivec2 param_32 = _3725;\n                        float param_33 = _3641;\n                        float param_34 = _3647;\n                        float param_35 = _3740;\n                        float param_36 = _3854;\n                        float _3869 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3869;\n                        ivec2 param_37 = _3736 + ivec2(0, 1);\n                        ivec2 param_38 = _3725;\n                        float param_39 = _3641;\n                        float param_40 = _3647;\n                        float param_41 = _3740;\n                        float param_42 = _3869;\n                        float _3884 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3884;\n                        ivec2 param_43 = _3736 + ivec2(1);\n                        ivec2 param_44 = _3725;\n                        float param_45 = _3641;\n                        float param_46 = _3647;\n                        float param_47 = _3740;\n                        float param_48 = _3884;\n                        float _3899 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3899;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3902 = !traced;\n    bool _3909;\n    if (!_3902)\n    {\n        _3909 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3909 = _3902;\n    }\n    if (_3909)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6061 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6068;\n    if (!_6061)\n    {\n        _6068 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6068 = _6061;\n    }\n    if (_6068)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6081 = fa_light_texel(param);\n    float _6082 = _6081.y;\n    float len = _6082;\n    if (_6082 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6094 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6103 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6094);\n    if (_6103 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6109 = len;\n    float _6112 = min(_6109, 0.89999997615814208984375 * dist);\n    len = _6112;\n    float _6117 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6094);\n    float _6122 = _6117 + (0.5 * _6112);\n    vec3 _6128 = world + (gn * _6117);\n    float _6130 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6191;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6145 = (float(k) + _6130) * 0.083333335816860198974609375;\n        vec3 _6153 = _6128 + (l * (_6145 * len));\n        vec4 _6159 = vec4(_6153, 1.0);\n        float _6164 = dot(fa_mesh_fs_params[28], _6159);\n        if (_6164 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6182 = vec2(dot(fa_mesh_fs_params[26], _6159), dot(fa_mesh_fs_params[27], _6159)) / vec2(_6164);\n        float _6186 = _6182.x * 0.5;\n        float _6187 = _6186 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6191 = (_6182.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6191 = 0.5 - (_6182.y * 0.5);\n        }\n        bool _6207 = _6187 < 0.0;\n        bool _6214;\n        if (!_6207)\n        {\n            _6214 = _6187 >= 1.0;\n        }\n        else\n        {\n            _6214 = _6207;\n        }\n        bool _6221;\n        if (!_6214)\n        {\n            _6221 = _6191 < 0.0;\n        }\n        else\n        {\n            _6221 = _6214;\n        }\n        bool _6228;\n        if (!_6221)\n        {\n            _6228 = _6191 >= 1.0;\n        }\n        else\n        {\n            _6228 = _6221;\n        }\n        if (_6228)\n        {\n            break;\n        }\n        vec4 _6252 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6187, _6191) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6252.w < 0.5)\n        {\n            continue;\n        }\n        float _6270 = (dot(fa_mesh_fs_params[29].xyz, _6153) + fa_mesh_fs_params[29].w) - _6252.x;\n        if ((_6270 > _6117) && (_6270 < _6122))\n        {\n            occ = max(occ, (1.0 - (_6145 * _6145)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6187, 0.5 - _6186), min(_6191, 1.0 - _6191))));\n        }\n    }\n    return 1.0 - (occ * _6103);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6932 = fa_baked_keep(param);\n    if (_6932 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6958 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10616 = _6958.color;\n    float _10617 = _6958.attenuation;\n    float _10618 = _6958.shadow;\n    bool _6961 = _6958.type == 0;\n    if (_6961 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6958.direction;\n        float _6972 = fa_shadow_factor(param_5, param_6);\n        _10618 = _6972;\n        _10616 *= _6972;\n    }\n    else\n    {\n        bool _6983 = _6958.type != 0;\n        bool _6989;\n        if (_6983)\n        {\n            _6989 = _10617 > 0.0;\n        }\n        else\n        {\n            _6989 = _6983;\n        }\n        if (_6989)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6958.direction;\n            float _7008 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10618 = _7008;\n            _10616 *= _7008;\n        }\n    }\n    bool _7018 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7024;\n    if (_7018)\n    {\n        _7024 = _10617 > 0.0;\n    }\n    else\n    {\n        _7024 = _7018;\n    }\n    if (_7024)\n    {\n        float _7031;\n        if (_6961)\n        {\n            _7031 = 1000000000.0;\n        }\n        else\n        {\n            _7031 = _6958._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6958.direction;\n        float param_18 = _7031;\n        float _7049 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10618 *= _7049;\n        _10616 *= _7049;\n    }\n    float _7062 = _10617;\n    float _7063 = _7062 * _6932;\n    _10617 = _7063;\n    vec3 _7067 = _10616;\n    vec3 _7068 = _7067 * _6932;\n    _10616 = _7068;\n    return LightSample(_6958.direction, _7068, _7063, _10618, _6958._distance, _6958.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7102 = v - (n * dot(v, n));\n    vec3 t = _7102;\n    float _7106 = dot(_7102, _7102);\n    float l2 = _7106;\n    if (_7106 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7116;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7116 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7116 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7116;\n        l2 = dot(_7116, _7116);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7503;\n    if ((j == 0) || (j == 7))\n    {\n        _7503 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7513;\n        if ((j == 3) || (j == 4))\n        {\n            _7513 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7513 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7503 = _7513;\n    }\n    float _7534;\n    if ((j == 1) || (j == 2))\n    {\n        _7534 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7543;\n        if ((j == 5) || (j == 6))\n        {\n            _7543 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7543 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7534 = _7543;\n    }\n    return (pc + (ex * _7503)) + (ey * _7534);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7151 = dot(a, a);\n    float _7155 = dot(b, b);\n    if ((_7151 < 1.0000000195414813782625560981111e-24) || (_7155 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7169 = a * inversesqrt(_7151);\n    vec3 _7174 = b * inversesqrt(_7155);\n    float _7178 = dot(_7169, _7174);\n    float _7181 = abs(_7178);\n    float g = (((((((((((0.0416471660137176513671875 * _7181) - 0.1924748718738555908203125) * _7181) + 0.4179156124591827392578125) * _7181) - 0.616057217121124267578125) * _7181) + 0.777722418308258056640625) * _7181) - 0.999542415142059326171875) * _7181) + 1.570791721343994140625;\n    if (_7178 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7178 * _7178), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7169, _7174) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7238 = a.z > 0.0;\n    bool _7242 = b.z > 0.0;\n    if (_7238 && _7242)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7238 != _7242)\n        {\n            vec3 _7277 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7277.z = 0.0;\n            if (_7238)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7277;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7277;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7277;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7277;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7326 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7352 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7378 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7404 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7326;\n    vec3 param_1 = _7352;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7352;\n    vec3 param_7 = _7378;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7378;\n    vec3 param_13 = _7404;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7404;\n    vec3 param_19 = _7326;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7572 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7590;\n    for (int k = 0; k < (2 * _7572); k++)\n    {\n        bool _7587 = k >= _7572;\n        if (_7587)\n        {\n            _7590 = k - _7572;\n        }\n        else\n        {\n            _7590 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7572 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7636 = 2 * _7590;\n            int param_4 = _7636 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7636 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7636 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7673 = bvec4(_7587);\n        vec4 param_16 = vec4(_7673.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7673.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7673.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7673.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7684 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7587)\n        {\n            vec2 _10886 = sum;\n            _10886.y = _10886.y + _7684;\n            sum = _10886;\n        }\n        else\n        {\n            vec2 _10889 = sum;\n            _10889.x = _10889.x + _7684;\n            sum = _10889;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7708 = fa_light_base(param);\n    int param_1 = _7708;\n    int param_2 = _7708 + 1;\n    int param_3 = _7708 + 2;\n    int param_4 = _7708 + 4;\n    vec4 _7730 = fa_light_texel(param_4);\n    int param_5 = _7708 + 5;\n    vec4 _7735 = fa_light_texel(param_5);\n    int param_6 = _7708 + 6;\n    vec4 _7740 = fa_light_texel(param_6);\n    float _7741 = _7740.w;\n    vec3 _7746 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7748 = _7741 < 1.5;\n    bool _7755;\n    if (_7748)\n    {\n        _7755 = dot(normalize(fa_light_texel(param_3).xyz), _7746) >= 0.0;\n    }\n    else\n    {\n        _7755 = _7748;\n    }\n    if (_7755)\n    {\n        return vec3(0.0);\n    }\n    bool _7764 = (_7741 > 0.5) && _7748;\n    float _7768 = _7764 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7771 = _7730.xyz;\n    float _7773 = _7730.w;\n    vec3 _7779 = _7735.xyz;\n    float _7781 = _7735.w;\n    vec3 up = _7779 * (_7781 * _7768);\n    float _7787;\n    if (_7764)\n    {\n        _7787 = (3.1415927410125732421875 * _7773) * _7773;\n    }\n    else\n    {\n        _7787 = (4.0 * _7773) * _7781;\n    }\n    if (_7741 > 1.5)\n    {\n        vec3 _7813 = cross(_7771, -_7746);\n        vec3 perp = _7813;\n        float _7817 = dot(_7813, _7813);\n        vec3 _7820;\n        if (_7817 > 1.0000000133514319600180897396058e-10)\n        {\n            _7820 = perp * inversesqrt(_7817);\n        }\n        else\n        {\n            _7820 = _7779;\n        }\n        perp = _7820;\n        up = _7820 * _7781;\n    }\n    float _7841 = max(_7787, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7851 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7851;\n    vec3 param_10 = n;\n    vec3 param_11 = _7746;\n    vec3 param_12 = _7851;\n    vec3 param_13 = n;\n    vec3 param_14 = _7771 * (_7773 * _7768);\n    vec3 param_15 = _7851;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7882 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7882;\n    vec2 param_21 = _7882 + vec2(64.0, 0.0);\n    vec4 _7892 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7741;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7904 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7904.x) + (((f0 * _7892.x) + ((vec3(f90) - f0) * _7892.y)) * _7904.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7746, _7746)) + _7841) / _7841) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5672 = 1.0 / alpha;\n    return ((2.0 + _5672) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5672)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5707 = max(dot(L.nc, l), 0.0);\n    float _5713 = max(dot(L.nc, h), 0.0);\n    float _5722 = ((_5713 * _5713) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5722) * _5722)) * (0.5 / max(mix((2.0 * _5707) * L.coat_ndv, _5707 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5707)) * _5707;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7941;\n    if (L.sheen_on)\n    {\n        _7941 = L.sheen_scale;\n    }\n    else\n    {\n        _7941 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7941);\n    vec3 _7954 = normalize(l + v);\n    int param = li;\n    vec3 _7965 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7974 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7954), 0.0);\n        float param_3 = _7974;\n        float param_4 = ndv;\n        result += ((L.sheen * _7965) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7974)) * _7974) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7954;\n        float param_8 = max(dot(v, _7954), 0.0);\n        result += (_7965 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5575 = tdh / at;\n    float _5579 = bdh / ab;\n    float _5591 = ((_5575 * _5575) + (_5579 * _5579)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5591) * _5591);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5775 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5779 = max(_5775 * 0.25, 1.0);\n    float _5801 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5805 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5801) * pow(sqrt(max(1.0 - (_5801 * _5801), 0.0)), _5775)) * (_5775 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5805) * pow(sqrt(max(1.0 - (_5805 * _5805), 0.0)), _5779)) * (_5779 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5852 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5865 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5931 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5931) * _5931);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5865 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5852);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5865;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5865 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5852, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5852));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4837 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4840 = _4837.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4840 * _4840, exp2((-9.27999973297119140625) * ndv)) * _4840) + _4837.y)) + _4837.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4268 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4275 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4282 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4288 = dot(bx.xyz, d);\n    float _4292 = dot(by.xyz, d);\n    float _4296 = dot(bz.xyz, d);\n    float _4302;\n    if (_4288 > 9.9999999747524270787835121154785e-07)\n    {\n        _4302 = (1.0 - _4268) / _4288;\n    }\n    else\n    {\n        float _4316;\n        if (_4288 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4316 = ((-1.0) - _4268) / _4288;\n        }\n        else\n        {\n            _4316 = 1000000015047466219876688855040.0;\n        }\n        _4302 = _4316;\n    }\n    float tx = _4302;\n    float _4333;\n    if (_4292 > 9.9999999747524270787835121154785e-07)\n    {\n        _4333 = (1.0 - _4275) / _4292;\n    }\n    else\n    {\n        float _4346;\n        if (_4292 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4346 = ((-1.0) - _4275) / _4292;\n        }\n        else\n        {\n            _4346 = 1000000015047466219876688855040.0;\n        }\n        _4333 = _4346;\n    }\n    float ty = _4333;\n    float _4362;\n    if (_4296 > 9.9999999747524270787835121154785e-07)\n    {\n        _4362 = (1.0 - _4282) / _4296;\n    }\n    else\n    {\n        float _4375;\n        if (_4296 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4375 = ((-1.0) - _4282) / _4296;\n        }\n        else\n        {\n            _4375 = 1000000015047466219876688855040.0;\n        }\n        _4362 = _4375;\n    }\n    float _4387 = tx;\n    float _4390 = (_4387 > 0.0) ? _4387 : 1000000015047466219876688855040.0;\n    tx = _4390;\n    float _4391 = ty;\n    float _4394 = (_4391 > 0.0) ? _4391 : 1000000015047466219876688855040.0;\n    ty = _4394;\n    float _4404 = min(_4390, min(_4394, (_4362 > 0.0) ? _4362 : 1000000015047466219876688855040.0));\n    if (_4404 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4420 = (fa_world_pos + (d * _4404)) - posw.xyz;\n    vec3 _4425;\n    if (dot(_4420, _4420) > 1.0000000133514319600180897396058e-10)\n    {\n        _4425 = normalize(_4420);\n    }\n    else\n    {\n        _4425 = d;\n    }\n    return _4425;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4100;\n    if (lv == 0)\n    {\n        _4100 = 0.0;\n    }\n    else\n    {\n        _4100 = res + 2.0;\n    }\n    float _4110;\n    if (lv == 0)\n    {\n        _4110 = 0.0;\n    }\n    else\n    {\n        _4110 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4100, _4110)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4156;\n    if (res > 64.5)\n    {\n        _4156 = 5.0;\n    }\n    else\n    {\n        _4156 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4171 = clamp(rough, 0.0, 1.0) * (_4156 - 1.0);\n    int _4178 = int(min(floor(_4171), _4156 - 2.0));\n    float _4183 = _4171 - float(_4178);\n    vec3 param = d;\n    vec2 _4187 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4178;\n    vec2 param_4 = _4187;\n    vec3 _4197 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4183 < 0.00200000009499490261077880859375)\n    {\n        return _4197;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4178 + 1;\n    vec2 param_8 = _4187;\n    return mix(_4197, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4183));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4451 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4455 = _4451 > 0.0005000000237487256526947021484375;\n    bool _4462;\n    if (_4455)\n    {\n        _4462 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4462 = _4455;\n    }\n    if (_4462)\n    {\n        float _4468 = rough * rough;\n        float _4499 = 0.60000002384185791015625 * _4468;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4468)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4499, 0.0500000007450580596923828125 + _4499, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4468 * 0.60000002384185791015625)) * _4451;\n    }\n    vec4 _4563;\n    vec4 _4584;\n    vec4 _4598;\n    vec4 _4612;\n    vec4 _4626;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4451;\n        bool _4553;\n        if (_4455)\n        {\n            _4553 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4553 = _4455;\n        }\n        bool run = _4553;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4563 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4563 = fa_mesh_fs_params[47];\n            }\n            origin = _4563.xy;\n            res = _4563.z;\n            wgt = _4563.w;\n            run = _4563.w > 0.0;\n            if (t == 1)\n            {\n                _4584 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4584 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4598 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4598 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4612 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4612 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4626 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4626 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4584;\n                vec4 param_2 = _4598;\n                vec4 param_3 = _4612;\n                vec4 param_4 = _4626;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5395 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5395, _5395) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5395), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5423;\n            if (L.aniso >= 0.0)\n            {\n                _5423 = L.b;\n            }\n            else\n            {\n                _5423 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5423, v), _5423), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5454 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5454.x) + (vec3(L.f90) * _5454.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5524 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5524.x) + _5524.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6374 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6378 = fa_xm_origin(param_1);\n    vec2 _6384 = (uv * _6374) - vec2(0.5);\n    vec2 _6387 = fract(_6384);\n    vec2 _6390 = floor(_6384);\n    vec2 param_2 = _6374;\n    vec2 param_3 = _6378;\n    vec2 param_4 = _6390;\n    vec2 param_5 = _6374;\n    vec2 param_6 = _6378;\n    vec2 param_7 = _6390 + vec2(1.0, 0.0);\n    vec2 param_8 = _6374;\n    vec2 param_9 = _6378;\n    vec2 param_10 = _6390 + vec2(0.0, 1.0);\n    vec2 param_11 = _6374;\n    vec2 param_12 = _6378;\n    vec2 param_13 = _6390 + vec2(1.0);\n    vec3 _6432 = vec3(_6387.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6432), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6432), vec3(_6387.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6451 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6455 = clamp(lod, 0.0, _6451);\n    int _6459 = int(floor(_6455));\n    int param = _6459;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6469 = float(_6459);\n    float _6470 = _6455 - _6469;\n    bool _6472 = _6470 > 0.001000000047497451305389404296875;\n    bool _6479;\n    if (_6472)\n    {\n        _6479 = _6469 < _6451;\n    }\n    else\n    {\n        _6479 = _6472;\n    }\n    if (_6479)\n    {\n        int param_2 = _6459 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6470));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6505 = fa_env_brdf(param, param_1);\n    vec3 _6529 = ((vec3(1.0) - clamp((f0 * _6505.x) + (vec3(f90) * _6505.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6529;\n    float _6535 = max(s.thickness, 0.0);\n    bool _6540 = _6535 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6540)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6535);\n    }\n    bool _6565 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6571;\n    if (_6565)\n    {\n        _6571 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6571 = _6565;\n    }\n    bool _6578;\n    if (!_6571)\n    {\n        _6578 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6578 = _6571;\n    }\n    if (_6578)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6593 = vec4(fa_world_pos, 1.0);\n    float _6598 = dot(fa_mesh_fs_params[28], _6593);\n    vec2 uv0 = vec2(0.5);\n    if (_6598 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6616 = vec2(dot(fa_mesh_fs_params[26], _6593), dot(fa_mesh_fs_params[27], _6593)) / vec2(_6598);\n        float _6624;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6624 = (_6616.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6624 = 0.5 - (_6616.y * 0.5);\n        }\n        uv0 = vec2((_6616.x * 0.5) + 0.5, _6624);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6645 = fa_xm_size(param_2);\n        vec2 _6653 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6645);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6653), 0).w > 0.5)\n        {\n            int _6673 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6696 = abs(dx) > _6673;\n                    bool _6704;\n                    if (!_6696)\n                    {\n                        _6704 = abs(dy) > _6673;\n                    }\n                    else\n                    {\n                        _6704 = _6696;\n                    }\n                    if (_6704)\n                    {\n                        continue;\n                    }\n                    vec4 _6725 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6653 + vec2(float(dx), float(dy)), vec2(0.0), _6645 - vec2(1.0))), 0);\n                    if (_6725.w > 0.5)\n                    {\n                        acc += _6725.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6529 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6540)\n    {\n        vec4 _6773 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6535), 1.0);\n        float _6778 = dot(fa_mesh_fs_params[28], _6773);\n        uv = vec2(0.5);\n        if (_6778 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6795 = vec2(dot(fa_mesh_fs_params[26], _6773), dot(fa_mesh_fs_params[27], _6773)) / vec2(_6778);\n            float _6803;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6803 = (_6795.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6803 = 0.5 - (_6795.y * 0.5);\n            }\n            uv = vec2((_6795.x * 0.5) + 0.5, _6803);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3297 = int(fa_shadows[25].x + 0.5);\n    float _3307 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3312 = _3297 > 0;\n    bool _3321;\n    if (_3312)\n    {\n        int param = _3297 - 1;\n        _3321 = _3307 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3321 = _3312;\n    }\n    if (_3321)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3327 = _3297 > 1;\n        bool _3334;\n        if (_3327)\n        {\n            _3334 = _3307 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3334 = _3327;\n        }\n        if (_3334)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3340 = _3297 > 2;\n        bool _3347;\n        if (_3340)\n        {\n            _3347 = _3307 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3347 = _3340;\n        }\n        if (_3347)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3353 = _3297 > 3;\n        bool _3360;\n        if (_3353)\n        {\n            _3360 = _3307 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3360 = _3353;\n        }\n        if (_3360)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8111 = ivec2(frag) & ivec2(3);\n    int _8114 = _8111.x;\n    int _8117 = _8111.y;\n    int _8118 = _8117 & 1;\n    int _8131 = _8117 >> 1;\n    return (float((4 * ((2 * ((_8114 & 1) ^ _8118)) + _8118)) + ((2 * ((_8114 >> 1) ^ _8131)) + _8131)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8154 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8154)\n    {\n        vec3 param = c;\n        vec3 _8159 = fa_linear_to_srgb(param);\n        c = _8159;\n    }\n    float _8164 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8169;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8169 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8169 = 0.5;\n    }\n    c = floor((c * _8164) + vec3(_8169)) / vec3(_8164);\n    if (_8154)\n    {\n        vec3 param_2 = c;\n        vec3 _8195 = fa_srgb_to_linear(param_2);\n        c = _8195;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10137 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10137 = -_10137;\n    }\n    vec2 param = fa_uv;\n    vec2 _9407 = fa_retro_uv(param);\n    vec3 _9417 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10137, fa_world_tangent, _9407, fa_vertex_color, _9417, gl_FrontFacing);\n    Surface _9425 = fa_standard_surface(param_2);\n    vec3 _10168 = _9425.albedo;\n    float _10169 = _9425.alpha;\n    vec3 _10170 = _9425.normal;\n    float _10171 = _9425.metallic;\n    float _10172 = _9425.roughness;\n    float _10173 = _9425.occlusion;\n    vec3 _10174 = _9425.emission;\n    float _10175 = _9425.clearcoat;\n    float _10176 = _9425.clearcoat_roughness;\n    vec3 _10177 = _9425.sheen_color;\n    float _10178 = _9425.sheen_roughness;\n    float _10179 = _9425.anisotropy;\n    float _10180 = _9425.anisotropy_rotation;\n    float _10181 = _9425.specular;\n    float _10182 = _9425.ior;\n    vec3 _10183 = _9425.specular_color;\n    float _10184 = _9425.transmission;\n    float _10185 = _9425.thickness;\n    vec3 _10186 = _9425.attenuation_color;\n    float _10187 = _9425.attenuation_distance;\n    float _10188 = _9425.hair;\n    float _10189 = _9425.hair_shift;\n    float _10190 = _9425.hair_secondary_shift;\n    vec3 _10191 = _9425.hair_secondary_color;\n    float _10192 = _9425.hair_wrap;\n    vec2 _10193 = _9425.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10137, fa_world_tangent, _9407, fa_vertex_color, _9417, gl_FrontFacing);\n    Surface param_4 = _9425;\n    surface(param_3, param_4);\n    _10168 = param_4.albedo;\n    _10169 = param_4.alpha;\n    _10170 = param_4.normal;\n    _10171 = param_4.metallic;\n    _10172 = param_4.roughness;\n    _10173 = param_4.occlusion;\n    _10174 = param_4.emission;\n    _10175 = param_4.clearcoat;\n    _10176 = param_4.clearcoat_roughness;\n    _10177 = param_4.sheen_color;\n    _10178 = param_4.sheen_roughness;\n    _10179 = param_4.anisotropy;\n    _10180 = param_4.anisotropy_rotation;\n    _10181 = param_4.specular;\n    _10182 = param_4.ior;\n    _10183 = param_4.specular_color;\n    _10184 = param_4.transmission;\n    _10185 = param_4.thickness;\n    _10186 = param_4.attenuation_color;\n    _10187 = param_4.attenuation_distance;\n    _10188 = param_4.hair;\n    _10189 = param_4.hair_shift;\n    _10190 = param_4.hair_secondary_shift;\n    _10191 = param_4.hair_secondary_color;\n    _10192 = param_4.hair_wrap;\n    _10193 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10137;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10168 = param_7;\n    _10170 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10168, _10169, _10170, _10171, _10172, _10173, _10174, _10175, _10176, _10177, _10178, _10179, _10180, _10181, _10182, _10183, _10184, _10185, _10186, _10187, _10188, _10189, _10190, _10191, _10192, _10193);\n        fa_apply_weather(param_9);\n        _10168 = param_9.albedo;\n        _10169 = param_9.alpha;\n        _10170 = param_9.normal;\n        _10171 = param_9.metallic;\n        _10172 = param_9.roughness;\n        _10173 = param_9.occlusion;\n        _10174 = param_9.emission;\n        _10175 = param_9.clearcoat;\n        _10176 = param_9.clearcoat_roughness;\n        _10177 = param_9.sheen_color;\n        _10178 = param_9.sheen_roughness;\n        _10179 = param_9.anisotropy;\n        _10180 = param_9.anisotropy_rotation;\n        _10181 = param_9.specular;\n        _10182 = param_9.ior;\n        _10183 = param_9.specular_color;\n        _10184 = param_9.transmission;\n        _10185 = param_9.thickness;\n        _10186 = param_9.attenuation_color;\n        _10187 = param_9.attenuation_distance;\n        _10188 = param_9.hair;\n        _10189 = param_9.hair_shift;\n        _10190 = param_9.hair_secondary_shift;\n        _10191 = param_9.hair_secondary_color;\n        _10192 = param_9.hair_wrap;\n        _10193 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10168;\n    }\n    else\n    {\n        vec3 _9474 = normalize(_10170);\n        float _9481 = clamp(_10171, 0.0, 1.0);\n        float _9485 = clamp(_10172, 0.0500000007450580596923828125, 1.0);\n        float _9489 = _9485 * _9485;\n        float _9493 = _9489 * _9489;\n        float _9498 = max(dot(_9474, _9417), 9.9999997473787516355514526367188e-05);\n        float _9504 = 1.0 - _9481;\n        float _9505 = clamp(_10184, 0.0, 1.0) * _9504;\n        vec3 _9514 = (_10168 * _9504) * (1.0 - _9505);\n        vec3 _9521 = mix(vec3(0.039999999105930328369140625), _10168, vec3(_9481));\n        vec3 f0 = _9521;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _10137, fa_world_tangent, _9407, fa_vertex_color, _9417, gl_FrontFacing);\n        Surface param_11 = Surface(_10168, _10169, _10170, _10171, _10172, _10173, _10174, _10175, _10176, _10177, _10178, _10179, _10180, _10181, _10182, _10183, _10184, _10185, _10186, _10187, _10188, _10189, _10190, _10191, _10192, _10193);\n        vec3 param_12 = _9474;\n        vec3 param_13 = _9417;\n        float param_14 = _9481;\n        float param_15 = _9485;\n        vec3 param_16 = _9521;\n        FaLayers _9537 = fa_layers_setup(param_10, param_11, param_12, param_13, param_14, param_15, param_16);\n        f0 = param_16;\n        vec3 param_17 = _9474;\n        vec3 lit = (fa_indirect_diffuse(param_17) * _9514) * _10173;\n        if (_9537.on)\n        {\n            lit *= _9537.base_scale;\n        }\n        int _9559 = fa_cl_ndir + fa_cl_local;\n        float _9624;\n        for (int ln = 0; ln < _9559; ln++)\n        {\n            int param_18 = ln;\n            int _9572 = fa_cl_light(param_18);\n            int param_19 = _9572;\n            if (fa_baked_keep(param_19) <= 0.0)\n            {\n                continue;\n            }\n            int param_20 = _9572;\n            vec3 param_21 = fa_world_pos;\n            vec3 param_22 = _10137;\n            LightSample _9588 = fa_light_shadowed(param_20, param_21, param_22);\n            float _9596 = max(dot(_9474, _9588.direction), 0.0);\n            float _9602 = _9588.attenuation * _9588.shadow;\n            vec3 _9607 = normalize(_9588.direction + _9417);\n            float _9612 = max(dot(_9474, _9607), 0.0);\n            float _9617 = max(dot(_9417, _9607), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9537.on)\n                {\n                    _9624 = _9537.f90;\n                }\n                else\n                {\n                    _9624 = 1.0;\n                }\n                int param_23 = _9572;\n                vec3 param_24 = fa_world_pos;\n                vec3 param_25 = _9474;\n                vec3 param_26 = _9417;\n                vec3 param_27 = _9514;\n                vec3 param_28 = f0;\n                float param_29 = _9624;\n                float param_30 = _9485;\n                float param_31 = _9498;\n                float param_32 = _9602;\n                vec3 area = fa_area_shade(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32);\n                if (_9537.on)\n                {\n                    FaLayers param_33 = _9537;\n                    vec3 param_34 = area;\n                    int param_35 = _9572;\n                    vec3 param_36 = _9474;\n                    vec3 param_37 = _9417;\n                    vec3 param_38 = _9588.direction;\n                    float param_39 = _9498;\n                    float param_40 = _9602;\n                    area = fa_area_layers(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9537.on)\n                {\n                    FaLayers param_41 = _9537;\n                    vec3 param_42 = _9514;\n                    vec3 param_43 = f0;\n                    vec3 param_44 = _9474;\n                    vec3 param_45 = _9417;\n                    vec3 param_46 = _9588.direction;\n                    vec3 param_47 = _9607;\n                    float param_48 = _9596;\n                    float param_49 = _9498;\n                    float param_50 = _9612;\n                    float param_51 = _9617;\n                    float param_52 = _9489;\n                    float param_53 = _9493;\n                    int param_54 = _9572;\n                    lit += (fa_layers_light(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53) * ((fa_light_rgb(param_54) * fa_light_tint) * _9602));\n                }\n                else\n                {\n                    float _9726 = ((_9612 * _9612) * (_9493 - 1.0)) + 1.0;\n                    int param_55 = _9572;\n                    lit += (((_9514 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9617, 5.0))) * (((_9493 / ((3.1415927410125732421875 * _9726) * _9726)) * (0.5 / max(mix((2.0 * _9596) * _9498, _9596 + _9498, _9489), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9596))) * (fa_light_rgb(param_55) * fa_light_tint)) * (_9596 * _9602));\n                }\n            }\n        }\n        FaLayers param_56 = _9537;\n        vec3 param_57 = _9474;\n        vec3 param_58 = _9417;\n        vec3 param_59 = f0;\n        float param_60 = _9485;\n        float param_61 = _10173;\n        lit += fa_layers_ibl(param_56, param_57, param_58, param_59, param_60, param_61);\n        if (_9505 > 0.0)\n        {\n            float _9805;\n            if (_9537.on)\n            {\n                _9805 = _9537.f90;\n            }\n            else\n            {\n                _9805 = 1.0;\n            }\n            float _9813;\n            if (_9537.on)\n            {\n                _9813 = _9537.base_scale;\n            }\n            else\n            {\n                _9813 = 1.0;\n            }\n            Surface param_62 = Surface(_10168, _10169, _10170, _10171, _10172, _10173, _10174, _10175, _10176, _10177, _10178, _10179, _10180, _10181, _10182, _10183, _10184, _10185, _10186, _10187, _10188, _10189, _10190, _10191, _10192, _10193);\n            vec3 param_63 = _9474;\n            vec3 param_64 = _9417;\n            float param_65 = _9485;\n            vec3 param_66 = f0;\n            float param_67 = _9805;\n            float param_68 = _9813;\n            float param_69 = _9505;\n            float param_70 = fa_tr_blend;\n            vec3 _9837 = fa_transmitted(param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70);\n            fa_tr_blend = param_70;\n            lit += _9837;\n        }\n        result = lit;\n    }\n    vec3 _9844 = result;\n    vec3 _9845 = _9844 + _10174;\n    result = _9845;\n    vec3 param_71 = _9845;\n    vec3 param_72 = fa_world_pos;\n    result = fa_shadow_debug(param_71, param_72);\n    bool _9854 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9861;\n    if (!_9854)\n    {\n        _9861 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9861 = _9854;\n    }\n    if (_9861)\n    {\n        vec3 _9870 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9876 = dot(_9870, fa_mesh_fs_params[9].xyz);\n        bool _9880 = fa_mesh_fs_params[9].w > 0.5;\n        float _9881;\n        if (_9880)\n        {\n            _9881 = _9876;\n        }\n        else\n        {\n            _9881 = length(_9870);\n        }\n        float _9893 = _9881 - fa_mesh_fs_params[8].x;\n        if (_9893 > 0.0)\n        {\n            float _9902 = fa_mesh_fs_params[7].w * _9893;\n            float tau = _9902 * _9902;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9918;\n                if (_9880)\n                {\n                    _9918 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9876);\n                }\n                else\n                {\n                    _9918 = fa_mesh_fs_params[0].y;\n                }\n                float _9939 = mix(_9918, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9881, 0.0, 1.0));\n                float _9943 = fa_world_pos.y - _9939;\n                float _9948 = _9939 - fa_mesh_fs_params[8].z;\n                float _9953 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9956 = _9948 <= 0.0;\n                bool _9957 = !_9956;\n                bool _9963;\n                if (_9957)\n                {\n                    _9963 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9963 = _9956;\n                }\n                float _9964;\n                if (_9963)\n                {\n                    _9964 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9964 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9948, 80.0));\n                }\n                bool _9991;\n                if (_9957)\n                {\n                    _9991 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9991 = _9956;\n                }\n                float _9992;\n                if (_9991)\n                {\n                    _9992 = fa_mesh_fs_params[8].y * _9948;\n                }\n                else\n                {\n                    _9992 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9948, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10017 = _9953 <= 0.0;\n                bool _10024;\n                if (!_10017)\n                {\n                    _10024 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10024 = _10017;\n                }\n                float _10025;\n                if (_10024)\n                {\n                    _10025 = fa_mesh_fs_params[8].y * _9953;\n                }\n                else\n                {\n                    _10025 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9953, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10052;\n                if (abs(_9943) < 0.001000000047497451305389404296875)\n                {\n                    _10052 = _9964;\n                }\n                else\n                {\n                    _10052 = (_10025 - _9992) / _9943;\n                }\n                tau += (_9893 * max(_10052, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9881 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10105 = 1.0 - fa_tr_blend;\n        result /= vec3(_10105);\n        _10169 *= _10105;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_73 = result;\n        vec3 _10122 = fa_retro_depth(param_73);\n        result = _10122;\n    }\n    fa_frag_color = vec4(result, _10169);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_62",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 59,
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
            "inst_name": "_2338",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _354 = int(fa_skin[0].y);\n    if (_354 < 0)\n    {\n        return;\n    }\n    int param = _354;\n    vec4 _363 = fa_pal_texel(param);\n    int _369 = min(int(_363.x), 64);\n    int _373 = int(_363.y);\n    int _378 = max(int(_363.z), 1);\n    int _382 = int(_363.w);\n    int _385 = _382 & 1;\n    int _386 = 1 + _385;\n    int _390 = _386 + ((_382 >> 1) & 1);\n    if (gl_VertexID >= _373)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _430;\n    for (int i = 0; i < _369; i++)\n    {\n        int param_1 = (_354 + 1) + (i >> 1);\n        vec4 _425 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _430 = _425.xy;\n        }\n        else\n        {\n            _430 = _425.zw;\n        }\n        int _448 = ((int(_430.x) * _373) + gl_VertexID) * _390;\n        int param_2 = _448;\n        int param_3 = _378;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _430.y);\n        if (shading)\n        {\n            if (_385 != 0)\n            {\n                int param_4 = _448 + 1;\n                int param_5 = _378;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _430.y);\n            }\n            if ((_382 & 2) != 0)\n            {\n                int param_6 = _448 + _386;\n                int param_7 = _378;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _430.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _507 = tangent;\n    vec3 _509 = _507.xyz + dt;\n    tangent.x = _509.x;\n    tangent.y = _509.y;\n    tangent.z = _509.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _95 = fa_mesh_vs_params[11].x > 0.0;\n    bool _102;\n    if (_95)\n    {\n        _102 = p.w > 0.0;\n    }\n    else\n    {\n        _102 = _95;\n    }\n    if (_102)\n    {\n        vec2 _116 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _117 = p;\n        float _120 = p.w;\n        float _131 = p.w;\n        vec2 _132 = (floor(((_117.xy / vec2(_120)) * _116) + vec2(0.5)) / _116) * _131;\n        p.x = _132.x;\n        p.y = _132.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _144;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _144 = uv * p.w;\n    }\n    else\n    {\n        _144 = uv;\n    }\n    return _144;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _541 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _697 = _541.uv;\n    VertexData param_6 = _541;\n    vertex(param_6);\n    _697 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _574 = fa_retro_snap(param_7);\n    vec2 param_8 = _697;\n    vec4 param_9 = _574;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _574;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_87",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 59,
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
            "inst_name": "_2338",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _154 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_154 >> 16) & 255), float((_154 >> 8) & 255), float(_154 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _361 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _361;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _361 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _361 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _228 = cross(model[1].xyz, model[2].xyz);\n    float _232 = (dot(model[0].xyz, _228) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_228 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _232, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _232), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _82 = fa_mesh_vs_params[11].x > 0.0;\n    bool _89;\n    if (_82)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _82;\n    }\n    if (_89)\n    {\n        vec2 _103 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        vec2 _119 = (floor(((_104.xy / vec2(_107)) * _103) + vec2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _131;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _455 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _608 = _455.uv;\n    VertexData param_6 = _455;\n    vertex(param_6);\n    _608 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _488 = fa_retro_snap(param_7);\n    vec2 param_8 = _608;\n    vec4 param_9 = _488;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _488;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _569 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _569;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_74",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 59,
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
            "inst_name": "_2338",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _479 = int(fa_skin[0].y);\n    if (_479 < 0)\n    {\n        return;\n    }\n    int param = _479;\n    vec4 _488 = fa_pal_texel(param);\n    int _494 = min(int(_488.x), 64);\n    int _498 = int(_488.y);\n    int _503 = max(int(_488.z), 1);\n    int _507 = int(_488.w);\n    int _510 = _507 & 1;\n    int _511 = 1 + _510;\n    int _515 = _511 + ((_507 >> 1) & 1);\n    if (gl_VertexID >= _498)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _555;\n    for (int i = 0; i < _494; i++)\n    {\n        int param_1 = (_479 + 1) + (i >> 1);\n        vec4 _550 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _555 = _550.xy;\n        }\n        else\n        {\n            _555 = _550.zw;\n        }\n        int _573 = ((int(_555.x) * _498) + gl_VertexID) * _515;\n        int param_2 = _573;\n        int param_3 = _503;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _555.y);\n        if (shading)\n        {\n            if (_510 != 0)\n            {\n                int param_4 = _573 + 1;\n                int param_5 = _503;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _555.y);\n            }\n            if ((_507 & 2) != 0)\n            {\n                int param_6 = _573 + _511;\n                int param_7 = _503;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _555.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _632 = tangent;\n    vec3 _634 = _632.xyz + dt;\n    tangent.x = _634.x;\n    tangent.y = _634.y;\n    tangent.z = _634.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _380 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _380;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _380 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _380 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _101 = fa_mesh_vs_params[11].x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        vec2 _122 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        vec2 _138 = (floor(((_123.xy / vec2(_126)) * _122) + vec2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _150;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _666 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _834 = _666.uv;\n    VertexData param_6 = _666;\n    vertex(param_6);\n    _834 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _699 = fa_retro_snap(param_7);\n    vec2 param_8 = _834;\n    vec4 param_9 = _699;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _699;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _800 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _800;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_93",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 59,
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
            "inst_name": "_2338",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _375;\n    if (has_prev)\n    {\n        _375 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _375 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _390 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _639 = _390.uv;\n    VertexData param_6 = _390;\n    vertex(param_6);\n    _639 = param_6.uv;\n    mat4 _398 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _405 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _405;\n    vec4 _426 = fa_retro_snap(param_7);\n    vec2 param_8 = _639;\n    vec4 param_9 = _426;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_398 * _405).z;\n    fa_pre_r0 = vec3(_398[0].x, _398[1].x, _398[2].x);\n    fa_pre_r1 = vec3(_398[0].y, _398[1].y, _398[2].y);\n    fa_pre_r2 = vec3(_398[0].z, _398[1].z, _398[2].z);\n    gl_Position = _426;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_375)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _405).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[59];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D height_height_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _222;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _222 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _200 = fa_linear_to_srgb(param);\n        c = _200;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _208 = fa_srgb_to_linear(param_1);\n            c = _208;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _268 = fa_tex_fix(param_2, param_3);\n    vec4 _952 = base_t;\n    _952.x = _268.x;\n    _952.y = _268.y;\n    _952.z = _268.z;\n    base_t = _952;\n    vec4 _284 = (_952 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _895 = i.world_normal;\n    vec2 _918 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _322 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_322 * 2.0) - vec3(1.0);\n        bool _330 = fa_mesh_fs_params[57].w > 0.5;\n        bool _337;\n        if (_330)\n        {\n            _337 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _337 = _330;\n        }\n        if (_337)\n        {\n            _918 = m.xy;\n        }\n        else\n        {\n            vec3 _346 = m;\n            vec2 _348 = _346.xy * fa_mesh_fs_params[6].x;\n            vec3 _960 = _346;\n            _960.x = _348.x;\n            _960.y = _348.y;\n            m = _960;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _960;\n            _895 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _379 = fa_tex_fix(param_12, param_13);\n    vec4 _963 = mrt;\n    _963.x = _379.x;\n    _963.y = _379.y;\n    _963.z = _379.z;\n    mrt = _963;\n    vec4 _411 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _411.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _423 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _455 = fa_tex_fix(param_20, param_21);\n    float _900 = fa_mesh_fs_params[20].x;\n    float _901 = fa_mesh_fs_params[20].y;\n    float _904 = fa_mesh_fs_params[20].z;\n    float _903 = fa_mesh_fs_params[21].w;\n    float _906 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _900 *= _423.y;\n            _901 *= _423.z;\n            _903 *= _411.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _904 *= mrt.x;\n            _906 *= mrt.w;\n        }\n    }\n    return Surface(_284.xyz, _284.w, _895, clamp(fa_mesh_fs_params[5].x * _379.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _379.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_423.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _455), _900, _901, fa_mesh_fs_params[21].xyz, _903, _904, fa_mesh_fs_params[20].w, _906, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _918);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _766 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _766 = -_766;\n    }\n    vec2 param = fa_uv;\n    vec2 _615 = fa_retro_uv(param);\n    vec3 _625 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _766, fa_world_tangent, _615, fa_vertex_color, _625, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _766, fa_world_tangent, _615, fa_vertex_color, _625, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _640 = normalize(param_3.normal);\n    vec3 _655 = normalize(vec3(dot(fa_pre_r0, _640), dot(fa_pre_r1, _640), dot(fa_pre_r2, _640)));\n    float _667 = _655.z;\n    vec2 e = _655.xy / vec2((abs(_655.x) + abs(_655.y)) + abs(_667));\n    if (_667 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _710 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _717;\n    if (_710)\n    {\n        _717 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _717 = _710;\n    }\n    if (_717)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_80",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 59,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _380 = int(fa_skin[0].y);\n    if (_380 < 0)\n    {\n        return;\n    }\n    int param = _380;\n    vec4 _389 = fa_pal_texel(param);\n    int _395 = min(int(_389.x), 64);\n    int _399 = int(_389.y);\n    int _404 = max(int(_389.z), 1);\n    int _408 = int(_389.w);\n    int _411 = _408 & 1;\n    int _412 = 1 + _411;\n    int _416 = _412 + ((_408 >> 1) & 1);\n    if (gl_VertexID >= _399)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _456;\n    for (int i = 0; i < _395; i++)\n    {\n        int param_1 = (_380 + 1) + (i >> 1);\n        vec4 _451 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _456 = _451.xy;\n        }\n        else\n        {\n            _456 = _451.zw;\n        }\n        int _474 = ((int(_456.x) * _399) + gl_VertexID) * _416;\n        int param_2 = _474;\n        int param_3 = _404;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _456.y);\n        if (shading)\n        {\n            if (_411 != 0)\n            {\n                int param_4 = _474 + 1;\n                int param_5 = _404;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _456.y);\n            }\n            if ((_408 & 2) != 0)\n            {\n                int param_6 = _474 + _412;\n                int param_7 = _404;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _456.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _533 = tangent;\n    vec3 _535 = _533.xyz + dt;\n    tangent.x = _535.x;\n    tangent.y = _535.y;\n    tangent.z = _535.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _562 = fa_pal_texel(param);\n    int _567 = min(int(_562.x), 64);\n    int _571 = int(_562.y);\n    int _576 = max(int(_562.z), 1);\n    int _580 = int(_562.w);\n    int _588 = (1 + (_580 & 1)) + ((_580 >> 1) & 1);\n    if (gl_VertexID >= _571)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _619;\n    for (int i = 0; i < _567; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _614 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _619 = _614.xy;\n        }\n        else\n        {\n            _619 = _614.zw;\n        }\n        int param_2 = ((int(_619.x) * _571) + gl_VertexID) * _588;\n        int param_3 = _576;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _619.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _655 = int(fa_skin[0].z);\n    if (_655 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _655;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _765;\n    if (has_prev)\n    {\n        _765 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _765 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _780 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1045 = _780.uv;\n    VertexData param_6 = _780;\n    vertex(param_6);\n    _1045 = param_6.uv;\n    mat4 _788 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _795 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _795;\n    vec4 _816 = fa_retro_snap(param_7);\n    vec2 param_8 = _1045;\n    vec4 param_9 = _816;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_788 * _795).z;\n    fa_pre_r0 = vec3(_788[0].x, _788[1].x, _788[2].x);\n    fa_pre_r1 = vec3(_788[0].y, _788[1].y, _788[2].y);\n    fa_pre_r2 = vec3(_788[0].z, _788[1].z, _788[2].z);\n    gl_Position = _816;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_765)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _795).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 59,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _389 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _389;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _389 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _389 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _107 = fa_mesh_vs_params[11].x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        vec2 _128 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        vec2 _144 = (floor(((_129.xy / vec2(_132)) * _128) + vec2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _156;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _509 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _509;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _509 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _509 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _838 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _838;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _651;\n    if (has_prev)\n    {\n        _651 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _651 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _666 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _940 = _666.uv;\n    VertexData param_6 = _666;\n    vertex(param_6);\n    _940 = param_6.uv;\n    mat4 _674 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _681 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _681;\n    vec4 _702 = fa_retro_snap(param_7);\n    vec2 param_8 = _940;\n    vec4 param_9 = _702;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_674 * _681).z;\n    fa_pre_r0 = vec3(_674[0].x, _674[1].x, _674[2].x);\n    fa_pre_r1 = vec3(_674[0].y, _674[1].y, _674[2].y);\n    fa_pre_r2 = vec3(_674[0].z, _674[1].z, _674[2].z);\n    gl_Position = _702;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_651)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _681).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _898 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _898;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_100",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 59,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\nlayout(binding = 3) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _203 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_203 >> 16) & 255), float((_203 >> 8) & 255), float(_203 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _632 = int(fa_skin[0].y);\n    if (_632 < 0)\n    {\n        return;\n    }\n    int param = _632;\n    vec4 _641 = fa_pal_texel(param);\n    int _647 = min(int(_641.x), 64);\n    int _651 = int(_641.y);\n    int _656 = max(int(_641.z), 1);\n    int _660 = int(_641.w);\n    int _663 = _660 & 1;\n    int _664 = 1 + _663;\n    int _668 = _664 + ((_660 >> 1) & 1);\n    if (gl_VertexID >= _651)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _708;\n    for (int i = 0; i < _647; i++)\n    {\n        int param_1 = (_632 + 1) + (i >> 1);\n        vec4 _703 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _708 = _703.xy;\n        }\n        else\n        {\n            _708 = _703.zw;\n        }\n        int _726 = ((int(_708.x) * _651) + gl_VertexID) * _668;\n        int param_2 = _726;\n        int param_3 = _656;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _708.y);\n        if (shading)\n        {\n            if (_663 != 0)\n            {\n                int param_4 = _726 + 1;\n                int param_5 = _656;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _708.y);\n            }\n            if ((_660 & 2) != 0)\n            {\n                int param_6 = _726 + _664;\n                int param_7 = _656;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _708.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _785 = tangent;\n    vec3 _787 = _785.xyz + dt;\n    tangent.x = _787.x;\n    tangent.y = _787.y;\n    tangent.z = _787.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _413 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _413;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _413 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _413 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _131 = fa_mesh_vs_params[11].x > 0.0;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        vec2 _152 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _153 = p;\n        float _156 = p.w;\n        float _167 = p.w;\n        vec2 _168 = (floor(((_153.xy / vec2(_156)) * _152) + vec2(0.5)) / _152) * _167;\n        p.x = _168.x;\n        p.y = _168.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _180;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _180 = uv * p.w;\n    }\n    else\n    {\n        _180 = uv;\n    }\n    return _180;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _533 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _533;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _533 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _533 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _814 = fa_pal_texel(param);\n    int _819 = min(int(_814.x), 64);\n    int _823 = int(_814.y);\n    int _828 = max(int(_814.z), 1);\n    int _832 = int(_814.w);\n    int _840 = (1 + (_832 & 1)) + ((_832 >> 1) & 1);\n    if (gl_VertexID >= _823)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _871;\n    for (int i = 0; i < _819; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _866 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _871 = _866.xy;\n        }\n        else\n        {\n            _871 = _866.zw;\n        }\n        int param_2 = ((int(_871.x) * _823) + gl_VertexID) * _840;\n        int param_3 = _828;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _871.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _907 = int(fa_skin[0].z);\n    if (_907 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _907;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1198 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1198) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1012;\n    if (has_prev)\n    {\n        _1012 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1012 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1027 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1318 = _1027.uv;\n    VertexData param_6 = _1027;\n    vertex(param_6);\n    _1318 = param_6.uv;\n    mat4 _1035 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1042 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1042;\n    vec4 _1063 = fa_retro_snap(param_7);\n    vec2 param_8 = _1318;\n    vec4 param_9 = _1063;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1035 * _1042).z;\n    fa_pre_r0 = vec3(_1035[0].x, _1035[1].x, _1035[2].x);\n    fa_pre_r1 = vec3(_1035[0].y, _1035[1].y, _1035[2].y);\n    fa_pre_r2 = vec3(_1035[0].z, _1035[1].z, _1035[2].z);\n    gl_Position = _1063;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1012)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1042).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1280 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1280;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_124",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 59,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[13];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_191",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _79 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_79 >> 16) & 255), float((_79 >> 8) & 255), float(_79 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _277 = int(fa_skin[0].y);\n    if (_277 < 0)\n    {\n        return;\n    }\n    int param = _277;\n    vec4 _286 = fa_pal_texel(param);\n    int _292 = min(int(_286.x), 64);\n    int _296 = int(_286.y);\n    int _301 = max(int(_286.z), 1);\n    int _305 = int(_286.w);\n    int _308 = _305 & 1;\n    int _309 = 1 + _308;\n    int _313 = _309 + ((_305 >> 1) & 1);\n    if (gl_VertexID >= _296)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _353;\n    for (int i = 0; i < _292; i++)\n    {\n        int param_1 = (_277 + 1) + (i >> 1);\n        vec4 _348 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _353 = _348.xy;\n        }\n        else\n        {\n            _353 = _348.zw;\n        }\n        int _371 = ((int(_353.x) * _296) + gl_VertexID) * _313;\n        int param_2 = _371;\n        int param_3 = _301;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _353.y);\n        if (shading)\n        {\n            if (_308 != 0)\n            {\n                int param_4 = _371 + 1;\n                int param_5 = _301;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _353.y);\n            }\n            if ((_305 & 2) != 0)\n            {\n                int param_6 = _371 + _309;\n                int param_7 = _301;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _353.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _430 = tangent;\n    vec3 _432 = _430.xyz + dt;\n    tangent.x = _432.x;\n    tangent.y = _432.y;\n    tangent.z = _432.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _158 = cross(model[1].xyz, model[2].xyz);\n    float _162 = (dot(model[0].xyz, _158) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_158 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _162, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _162), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_214",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _284 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _284;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _284 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _284 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _66 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_66 >> 16) & 255), float((_66 >> 8) & 255), float(_66 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _149 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _149, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _149), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _431 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _431;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_201",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _303 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _303;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _303 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _303 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _402 = int(fa_skin[0].y);\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    vec4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexID >= _421)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _478;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        vec4 _473 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _478 = _473.xy;\n        }\n        else\n        {\n            _478 = _473.zw;\n        }\n        int _496 = ((int(_478.x) * _421) + gl_VertexID) * _438;\n        int param_2 = _496;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _478.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _496 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _478.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _496 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _478.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _555 = tangent;\n    vec3 _557 = _555.xyz + dt;\n    tangent.x = _557.x;\n    tangent.y = _557.y;\n    tangent.z = _557.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _164 = cross(model[1].xyz, model[2].xyz);\n    float _168 = (dot(model[0].xyz, _164) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_164 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _168, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _168), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _642 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _642;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_220",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 13,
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
