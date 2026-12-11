{
  "format": "factoria.shader/1",
  "engine": "0.55.0",
  "template": "1b17f85e66d62f33f6fb898f0b6ade923de7878e63787bba1e71c134113eaf73",
  "slang": "glsl430",
  "params": [
    "boost"
  ],
  "textures": [],
  "instanced": [
    {
      "name": "raise",
      "vec4": 0,
      "offset": 0,
      "components": 1
    },
    {
      "name": "tint",
      "vec4": 1,
      "offset": 0,
      "components": 4
    }
  ],
  "instanceVec4": 2,
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _172 = cross(model[1].xyz, model[2].xyz);\n    float _176 = (dot(model[0].xyz, _172) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_172 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _176, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _176), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _68 = fa_mesh_vs_params[11].x > 0.0;\n    bool _76;\n    if (_68)\n    {\n        _76 = p.w > 0.0;\n    }\n    else\n    {\n        _76 = _68;\n    }\n    if (_76)\n    {\n        vec2 _90 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _91 = p;\n        float _94 = p.w;\n        float _105 = p.w;\n        vec2 _106 = (floor(((_91.xy / vec2(_94)) * _90) + vec2(0.5)) / _90) * _105;\n        p.x = _106.x;\n        p.y = _106.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _118;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _118 = uv * p.w;\n    }\n    else\n    {\n        _118 = uv;\n    }\n    return _118;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _252 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _384 = _252.uv;\n    VertexData param_6 = _252;\n    vertex(param_6);\n    _384 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _285 = fa_retro_snap(param_7);\n    vec2 param_8 = _384;\n    vec4 param_9 = _285;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _285;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4936[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8098;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8098 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8098 = uv;\n    }\n    return _8098;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1614 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1621;\n    if (!_1614)\n    {\n        _1621 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1621 = _1614;\n    }\n    bool _1629;\n    if (!_1621)\n    {\n        _1629 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1629 = _1621;\n    }\n    bool _1636;\n    if (!_1629)\n    {\n        _1636 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1636 = _1629;\n    }\n    bool _1643;\n    if (!_1636)\n    {\n        _1643 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1643 = _1636;\n    }\n    if (_1643)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1653 = vec4(world_pos, 1.0);\n    float _1659 = dot(fa_mesh_fs_params[16], _1653);\n    if (!(_1659 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1681 = vec2(dot(fa_mesh_fs_params[14], _1653), dot(fa_mesh_fs_params[15], _1653)) / vec2(_1659);\n    int _1685 = int(fa_mesh_fs_params[18].x);\n    int _1689 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1689) + clamp(int(floor(((_1681.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1689 - 1)) * _1685)) + clamp(int(floor(((_1681.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1685 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1765 = fa_cluster_texel(param);\n    return ivec2(int(_1765.x), int(_1765.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6865 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6868 = fwidth(_6865);\n    bool _6871 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6878;\n    if (!_6871)\n    {\n        _6878 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6878 = _6871;\n    }\n    if (_6878)\n    {\n        fa_rt_slope = min(1.5 * _6868, 0.100000001490116119384765625 * _6865);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6894 = fa_cluster_lookup(param);\n    fa_cl_slot = _6894.x;\n    fa_cl_local = _6894.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8082 = fa_linear_to_srgb(param);\n        c = _8082;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8090 = fa_srgb_to_linear(param_1);\n            c = _8090;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _559;\n    if (i.front_facing)\n    {\n        _559 = i.world_normal;\n    }\n    else\n    {\n        _559 = -i.world_normal;\n    }\n    vec3 _583 = normalize(i.world_tangent.xyz - (_559 * dot(_559, i.world_tangent.xyz)));\n    vec3 _610 = normalize(((_583 * m.x) + ((cross(_559, _583) * i.world_tangent.w) * m.y)) + (_559 * m.z));\n    vec3 _613;\n    if (i.front_facing)\n    {\n        _613 = _610;\n    }\n    else\n    {\n        _613 = -_610;\n    }\n    return _613;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8230 = fa_tex_fix(param_2, param_3);\n    vec4 _10748 = base_t;\n    _10748.x = _8230.x;\n    _10748.y = _8230.y;\n    _10748.z = _8230.z;\n    base_t = _10748;\n    vec4 _8244 = (_10748 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10475 = i.world_normal;\n    vec2 _10498 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8279 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8279 * 2.0) - vec3(1.0);\n        bool _8286 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8293;\n        if (_8286)\n        {\n            _8293 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8293 = _8286;\n        }\n        if (_8293)\n        {\n            _10498 = m.xy;\n        }\n        else\n        {\n            vec3 _8302 = m;\n            vec2 _8304 = _8302.xy * fa_mesh_fs_params[6].x;\n            vec3 _10756 = _8302;\n            _10756.x = _8304.x;\n            _10756.y = _8304.y;\n            m = _10756;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10756;\n            _10475 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8334 = fa_tex_fix(param_12, param_13);\n    vec4 _10759 = mrt;\n    _10759.x = _8334.x;\n    _10759.y = _8334.y;\n    _10759.z = _8334.z;\n    mrt = _10759;\n    vec4 _8364 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8364.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8375 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8407 = fa_tex_fix(param_20, param_21);\n    float _10480 = fa_mesh_fs_params[20].x;\n    float _10481 = fa_mesh_fs_params[20].y;\n    float _10484 = fa_mesh_fs_params[20].z;\n    float _10483 = fa_mesh_fs_params[21].w;\n    float _10486 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10480 *= _8375.y;\n            _10481 *= _8375.z;\n            _10483 *= _8364.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10484 *= mrt.x;\n            _10486 *= mrt.w;\n        }\n    }\n    return Surface(_8244.xyz, _8244.w, _10475, clamp(fa_mesh_fs_params[5].x * _8334.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8334.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8375.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8407), _10480, _10481, fa_mesh_fs_params[21].xyz, _10483, _10484, fa_mesh_fs_params[20].w, _10486, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10498);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1845 = rect.zw - rect.xy;\n    vec2 _1849 = _1845 * atlas;\n    vec2 _1853 = ddx * _1849;\n    vec2 _1857 = ddy * _1849;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1845), clamp(0.5 * log2(max(max(dot(_1853, _1853), dot(_1857, _1857)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1890 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1897;\n    if (!_1890)\n    {\n        _1897 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1897 = _1890;\n    }\n    if (_1897)\n    {\n        return;\n    }\n    vec3 _1903 = dFdx(world_pos);\n    vec3 _1906 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1910 = fa_cluster_texel(param);\n    int _1914 = int(_1910.w);\n    if (_1914 < 1)\n    {\n        return;\n    }\n    int _1924 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1924;\n    vec4 _1928 = fa_light_texel(param_1);\n    vec2 _1931 = _1928.yz;\n    int _1935 = int(_1928.w);\n    int param_2 = _1924 + 1;\n    vec4 _1940 = fa_light_texel(param_2);\n    float _1941 = _1940.x;\n    int _1947 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1951 = int(_1910.z);\n    vec3 _2216;\n    for (int k = 0; k < _1914; k++)\n    {\n        int _1964 = _1951 + k;\n        int param_3 = _1935 + (_1964 >> 2);\n        int _1981 = (_1924 + 2) + (int(fa_light_texel(param_3)[_1964 & 3]) * 7);\n        int param_4 = _1981 + 6;\n        vec4 _1986 = fa_light_texel(param_4);\n        if (((int(_1986.w + 0.5) >> _1947) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1981;\n        vec4 _2001 = fa_light_texel(param_5);\n        int param_6 = _1981 + 1;\n        vec4 _2006 = fa_light_texel(param_6);\n        int param_7 = _1981 + 2;\n        vec4 _2011 = fa_light_texel(param_7);\n        vec3 _2014 = _2001.xyz;\n        float _2019 = dot(_2014, world_pos) + _2001.w;\n        vec3 _2021 = _2006.xyz;\n        float _2026 = dot(_2021, world_pos) + _2006.w;\n        vec3 _2028 = _2011.xyz;\n        float _2033 = dot(_2028, world_pos) + _2011.w;\n        bool _2038 = abs(_2019) > 0.5;\n        bool _2046;\n        if (!_2038)\n        {\n            _2046 = abs(_2026) > 0.5;\n        }\n        else\n        {\n            _2046 = _2038;\n        }\n        bool _2054;\n        if (!_2046)\n        {\n            _2054 = abs(_2033) > 0.5;\n        }\n        else\n        {\n            _2054 = _2046;\n        }\n        if (_2054)\n        {\n            continue;\n        }\n        float _2069 = clamp(dot(geo_normal, normalize(_2028)) * _1986.z, 0.0, 1.0);\n        if (_2069 <= 0.0)\n        {\n            continue;\n        }\n        float _2089 = (clamp((0.5 - abs(_2033)) * 10.0, 0.0, 1.0) * _2069) * _1986.x;\n        vec2 _2097 = vec2(_2019 + 0.5, 0.5 - _2026);\n        vec2 _2107 = vec2(dot(_2014, _1903), dot(_2021, _1903));\n        vec2 _2117 = vec2(dot(_2014, _1906), dot(_2021, _1906));\n        int param_8 = _1981 + 5;\n        vec4 _2122 = fa_light_texel(param_8);\n        int param_9 = _1981 + 3;\n        vec4 _2127 = fa_light_texel(param_9);\n        int param_10 = _1981 + 4;\n        vec4 _2132 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2122.xyz;\n        bool _2142 = _2127.z > _2127.x;\n        if (_2142)\n        {\n            vec4 param_11 = _2127;\n            vec2 param_12 = _2097;\n            vec2 param_13 = _1931;\n            vec2 param_14 = _2107;\n            vec2 param_15 = _2117;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1941 > 0.5) && (_1941 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2168 = fa_dc_to_linear(param_16);\n                vec4 _10575 = tx;\n                _10575.x = _2168.x;\n                _10575.y = _2168.y;\n                _10575.z = _2168.z;\n                tx = _10575;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2089 * tex_a) * _2122.w, 0.0, 1.0)));\n        if (_2132.z > _2132.x)\n        {\n            vec4 param_17 = _2132;\n            vec2 param_18 = _2097;\n            vec2 param_19 = _1931;\n            vec2 param_20 = _2107;\n            vec2 param_21 = _2117;\n            vec4 _2212 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1941 > 1.5)\n            {\n                vec3 param_22 = _2212.xyz;\n                vec3 _2222 = fa_dc_to_srgb(param_22);\n                _2216 = _2222;\n            }\n            else\n            {\n                _2216 = _2212.xyz;\n            }\n            vec3 _2231 = (_2216 * 2.0) - vec3(1.0);\n            vec2 _2236 = _2231.xy * _1986.y;\n            vec3 _2258 = (normalize(_2014) * _2236.x) + (normalize(_2021) * _2236.y);\n            vec3 _2261 = normalize(normal);\n            normal = normalize(mix(_2261, normalize((_2261 * max(_2231.z, 0.0500000007450580596923828125)) + (_2258 - (_2261 * dot(_2261, _2258)))), vec3(clamp(_2089 * (_2142 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4861 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4869 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4872 = int(_4861);\n    int _4875 = int(_4869);\n    float _4885 = _4869 - float(_4875);\n    int _4940 = (_4872 * 9) + _4875;\n    int _4960 = ((_4872 + 1) * 9) + _4875;\n    return mix(mix(_4936[_4940], _4936[_4940 + 1], _4885), mix(_4936[_4960], _4936[_4960 + 1], _4885), _4861 - float(_4872));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10384 = false;\n    float _10385 = 1.0;\n    float _10386 = 1.0;\n    float _10387 = 1.0;\n    float _10388 = 0.0;\n    float _10389 = 0.0;\n    float _10390 = 0.0;\n    float _10391 = 0.0;\n    float _10393 = 1.0;\n    bool _10394 = false;\n    vec3 _10395 = vec3(0.0);\n    float _10396 = 1.0;\n    float _10397 = 1.0;\n    float _10398 = 1.0;\n    float _10399 = 0.0;\n    float _10400 = 0.0;\n    vec3 _10401 = vec3(1.0, 0.0, 0.0);\n    vec3 _10402 = vec3(0.0, 0.0, 1.0);\n    float _10403 = 1.0;\n    float _10404 = 1.0;\n    bool _10405 = false;\n    float _10406 = 0.0;\n    vec3 _10407 = vec3(1.0, 0.0, 0.0);\n    float _10408 = 0.0;\n    float _10409 = 0.0;\n    vec3 _10410 = vec3(1.0);\n    float _10411 = 0.0;\n    float _5020 = clamp(s.specular, 0.0, 1.0);\n    float _5024 = clamp(s.ior, 1.0, 3.0);\n    bool _5029 = (_5020 != 1.0) || (_5024 != 1.5);\n    bool _5038;\n    if (!_5029)\n    {\n        _5038 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5038 = _5029;\n    }\n    if (_5038)\n    {\n        float _5046 = (_5024 - 1.0) / (_5024 + 1.0);\n        f0 = mix(min(vec3(_5046 * _5046) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5020, s.albedo, vec3(metallic));\n        _10385 = mix(_5020, 1.0, metallic);\n        _10384 = true;\n    }\n    float _5073 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5073 > 0.0)\n    {\n        float _5081 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10388 = _5073;\n        _10389 = _5081;\n        float _5088 = _5081 * _5081;\n        _10390 = _5088;\n        _10391 = _5088 * _5088;\n        float _5100 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10393 = _5100;\n        _10386 = 1.0 - (_5073 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5100, 0.0, 1.0), 5.0))));\n        _10384 = true;\n    }\n    vec3 _5119 = max(s.sheen_color, vec3(0.0));\n    float _5128 = max(_5119.x, max(_5119.y, _5119.z));\n    if (_5128 > 0.0)\n    {\n        float _5136 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10394 = true;\n        _10395 = _5119;\n        _10396 = _5136;\n        _10397 = _5136 * _5136;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5136;\n        float _5153 = fa_sheen_albedo(param, param_1);\n        _10399 = _5153;\n        _10398 = 1.0 - min(_5128 * _5153, 1.0);\n        _10384 = true;\n    }\n    _10387 = _10386 * _10398;\n    float _5172 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5172 != 0.0)\n    {\n        vec3 _5187 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5187;\n        if (dot(_5187, _5187) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5199 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5199.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5199.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5199.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5203 = t;\n        vec3 _5204 = normalize(_5203);\n        t = _5204;\n        vec3 _5229 = normalize((_5204 * cos(s.anisotropy_rotation)) + ((cross(n, _5204) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10401 = _5229;\n        _10402 = cross(n, _5229);\n        float _5239 = roughness * roughness;\n        float _5245 = mix(_5239, 1.0, _5172 * _5172);\n        bool _5247 = _5172 > 0.0;\n        _10403 = _5247 ? _5245 : _5239;\n        _10404 = _5247 ? _5239 : _5245;\n        _10400 = _5172;\n        _10384 = true;\n    }\n    float _5264 = clamp(s.hair, 0.0, 1.0);\n    if (_5264 > 0.0)\n    {\n        vec3 _5279 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5279;\n        if (dot(_5279, _5279) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5290 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5290.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5290.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5290.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5294 = t_1;\n        vec3 _5295 = normalize(_5294);\n        t_1 = _5295;\n        vec3 _5304 = cross(n, _5295) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10407 = normalize((t_1 * s.hair_flow.x) + (_5304 * s.hair_flow.y));\n        }\n        else\n        {\n            _10407 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5304 * sin(s.anisotropy_rotation)));\n        }\n        _10405 = true;\n        _10406 = _5264;\n        _10408 = clamp(s.hair_shift, -1.0, 1.0);\n        _10409 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10410 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10411 = clamp(s.hair_wrap, 0.0, 1.0) * _5264;\n        _10384 = true;\n    }\n    return FaLayers(_10384, _10385, _10386, _10387, _10388, _10389, _10390, _10391, i.world_normal, _10393, _10394, _10395, _10396, _10397, _10398, _10399, _10400, _10401, _10402, _10403, _10404, _10405, _10406, _10407, _10408, _10409, _10410, _10411);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4028 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4028;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4674 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4679 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4674 > 0.0005000000237487256526947021484375)\n    {\n        if (_4679)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4674;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4674;\n        }\n    }\n    bool _4730 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4730)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4761 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4761)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4679 || _4730) || _4761)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4048 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4051 = _4048.x;\n    float _4053 = _4048.z;\n    vec2 e = vec2(_4051, _4053);\n    if (_4048.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4053)) * ((_4051 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4051)) * ((_4053 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8530 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8535 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8540 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8545 = fa_light_texel(param_3);\n    bool _8548 = _8545.z < 0.5;\n    bool _8556;\n    if (!_8548)\n    {\n        _8556 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8556 = _8548;\n    }\n    if (_8556)\n    {\n        return vec3(0.0);\n    }\n    float _8563 = max(_8530.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8566 = _8535.xyz;\n    vec3 _8570 = _8530.xyz;\n    vec3 _8574 = (fa_world_pos - _8570) / vec3(_8563);\n    vec3 _8583 = min(_8574 + vec3(0.5), (_8566 - vec3(0.5)) - _8574);\n    float _8592 = min(_8583.x, min(_8583.y, _8583.z));\n    if (!(_8592 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8607 = _8566 - vec3(1.0);\n    vec3 _8608 = clamp(_8574, vec3(0.0), _8607);\n    vec3 _8616 = min(floor(_8608), max(_8566 - vec3(2.0), vec3(0.0)));\n    vec3 _8620 = _8608 - _8616;\n    vec3 _8631 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8563));\n    int _8636 = int(_8540.y + 0.5);\n    float _8641 = 0.3257350027561187744140625 * n.y;\n    float _8645 = 0.3257350027561187744140625 * n.z;\n    float _8649 = 0.3257350027561187744140625 * n.x;\n    float _8656 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8663 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8672 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8679 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8692 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8699 = 8 + int(_8545.w);\n    float _8726;\n    float _8739;\n    float _8753;\n    for (int k = 0; k < _8699; k++)\n    {\n        float _8712 = float(k & 1);\n        float _8716 = float((k >> 1) & 1);\n        float _8720 = float((k >> 2) & 1);\n        if (_8712 > 0.5)\n        {\n            _8726 = _8620.x;\n        }\n        else\n        {\n            _8726 = 1.0 - _8620.x;\n        }\n        if (_8716 > 0.5)\n        {\n            _8739 = _8620.y;\n        }\n        else\n        {\n            _8739 = 1.0 - _8620.y;\n        }\n        if (_8720 > 0.5)\n        {\n            _8753 = _8620.z;\n        }\n        else\n        {\n            _8753 = 1.0 - _8620.z;\n        }\n        float _8763 = (_8726 * _8739) * _8753;\n        if (!(_8763 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8776 = min(_8616 + vec3(_8712, _8716, _8720), _8607);\n        int _8796 = int(((_8540.x + _8776.x) + (_8535.x * (_8776.y + (_8535.y * _8776.z)))) + 0.5);\n        vec2 _8811 = vec2(float(_8796 % _8636) * 10.0, 1024.0 + (float(_8796 / _8636) * 11.0));\n        vec2 param_4 = _8811 + vec2(9.5, 10.5);\n        vec4 _8819 = fa_gi_fetch(param_4);\n        bool _8822 = _8819.y < 0.5;\n        bool _8831;\n        if (!_8822)\n        {\n            _8831 = _8819.x > _8545.y;\n        }\n        else\n        {\n            _8831 = _8822;\n        }\n        if (_8831)\n        {\n            continue;\n        }\n        vec3 _8843 = _8631 - (_8570 + (_8776 * _8563));\n        float _8846 = length(_8843);\n        vec3 _8852 = _8843 / vec3(max(_8846, 9.9999997473787516355514526367188e-05));\n        float _8862 = max(9.9999997473787516355514526367188e-05, (dot(-_8852, n) + 1.0) * 0.5);\n        float w = _8763 * (_8862 * _8862);\n        vec3 param_5 = _8852;\n        vec2 param_6 = (_8811 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8881 = fa_gi_fetch(param_6);\n        float _8888 = _8846 / max(_8540.z, 9.9999997473787516355514526367188e-05);\n        float _8891 = _8881.x;\n        if (_8888 > _8891)\n        {\n            float _8904 = max(_8881.y - (_8891 * _8891), 0.0);\n            float _8909 = _8888 - _8891;\n            float _8918 = _8904 / max(_8904 + (_8909 * _8909), 9.9999999600419720025001879548654e-13);\n            w *= ((_8918 * _8918) * _8918);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8811 + vec2(0.5, 10.5);\n        vec2 param_8 = _8811 + vec2(1.5, 10.5);\n        vec2 param_9 = _8811 + vec2(2.5, 10.5);\n        vec2 param_10 = _8811 + vec2(3.5, 10.5);\n        vec2 param_11 = _8811 + vec2(4.5, 10.5);\n        vec2 param_12 = _8811 + vec2(5.5, 10.5);\n        vec2 param_13 = _8811 + vec2(6.5, 10.5);\n        vec2 param_14 = _8811 + vec2(7.5, 10.5);\n        vec2 param_15 = _8811 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8641)) + (fa_gi_fetch(param_9).xyz * _8645)) + (fa_gi_fetch(param_10).xyz * _8649)) + (fa_gi_fetch(param_11).xyz * _8656)) + (fa_gi_fetch(param_12).xyz * _8663)) + (fa_gi_fetch(param_13).xyz * _8672)) + (fa_gi_fetch(param_14).xyz * _8679)) + (fa_gi_fetch(param_15).xyz * _8692)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8592 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9043;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9043 = _8545.x;\n    }\n    else\n    {\n        _9043 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8540.w * _9043);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9067 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9072 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9077 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9077) && (k < 8); k++)\n    {\n        int param = _9072 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9067;\n        vec3 _9102 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9107 = param_3 * left;\n        acc += (_9102 * _9107);\n        left -= _9107;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9136 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9136;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9178 = vec4(fa_world_pos, 1.0);\n        vec2 _9197 = vec2(dot(fa_mesh_fs_params[26], _9178), dot(fa_mesh_fs_params[27], _9178)) / vec2(max(dot(fa_mesh_fs_params[28], _9178), 9.9999997473787516355514526367188e-05));\n        float _9206;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9206 = (_9197.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9206 = 0.5 - (_9197.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9197.x * 0.5) + 0.5, _9206) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6835;\n    if (fa_lm.z > 0.5)\n    {\n        _6835 = 0.0;\n    }\n    else\n    {\n        _6835 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6846 = _6835 < 1.0;\n    bool _6852;\n    if (_6846)\n    {\n        int param = li;\n        _6852 = fa_light_baked(param);\n    }\n    else\n    {\n        _6852 = _6846;\n    }\n    return _6852 ? _6835 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _863 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _876 = (c - (ru * hx)) - p;\n        vec3 _882 = ru * (2.0 * hx);\n        float _888 = max(dot(_882, _882), 9.9999999392252902907785028219223e-09);\n        float _892 = dot(_876, _882);\n        float t = clamp((-_892) / _888, 0.0, 1.0);\n        if (_863)\n        {\n            float _907 = dot(r, _882);\n            float _913 = _888 - (_907 * _907);\n            if (abs(_913) > (9.9999997473787516355514526367188e-06 * _888))\n            {\n                t = clamp(((dot(r, _876) * _907) - _892) / _913, 0.0, 1.0);\n            }\n        }\n        return (p + _876) + (_882 * t);\n    }\n    vec3 q = p;\n    float _945 = dot(r, axis);\n    bool _953;\n    if (_863)\n    {\n        _953 = abs(_945) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _953 = _863;\n    }\n    if (_953)\n    {\n        float _963 = dot(c - p, axis) / _945;\n        if (_963 > 0.0)\n        {\n            q = p + (r * _963);\n        }\n    }\n    vec3 _976 = q - c;\n    vec2 xy = vec2(dot(_976, ru), dot(_976, uu));\n    if (shape > 0.5)\n    {\n        float _991 = length(xy);\n        if (_991 > hx)\n        {\n            xy *= (hx / _991);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _625 = abs(d);\n    float _627 = _625.x;\n    float _629 = _625.y;\n    bool _630 = _627 >= _629;\n    bool _638;\n    if (_630)\n    {\n        _638 = _627 >= _625.z;\n    }\n    else\n    {\n        _638 = _630;\n    }\n    int _639;\n    if (_638)\n    {\n        _639 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _653;\n        if (_629 >= _625.z)\n        {\n            _653 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _653 = (d.z > 0.0) ? 4 : 5;\n        }\n        _639 = _653;\n    }\n    return _639;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _783 = dot(d, right);\n    float _787 = dot(d, up);\n    float _798;\n    if (((_783 * _783) + (_787 * _787)) > 1.0000000133514319600180897396058e-10)\n    {\n        _798 = atan(_787, _783) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _798 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_798 - floor(_798)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1029 = fa_light_base(param);\n    bool _1033 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1029;\n    vec4 _1037 = fa_light_texel(param_1);\n    int param_2 = _1029 + 1;\n    vec4 _1042 = fa_light_texel(param_2);\n    float _1045 = _1042.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1057 = _1033 && (_1045 > 2.5);\n    fa_light_is_area = _1057;\n    bool _1059 = _1045 < 0.5;\n    vec3 l;\n    if (_1059)\n    {\n        l = normalize(_1037.xyz);\n        if (_1033)\n        {\n            int param_3 = _1029 + 6;\n            vec4 _1073 = fa_light_texel(param_3);\n            if (_1073.z > 0.5)\n            {\n                int param_4 = _1029 + 4;\n                vec4 _1083 = fa_light_texel(param_4);\n                int param_5 = _1029 + 5;\n                vec4 _1088 = fa_light_texel(param_5);\n                vec2 param_6 = _1073.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1083.xyz) * _1083.w, (-dot(world_pos, _1088.xyz)) * _1088.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1118 = _1037.xyz;\n        vec3 _1120 = _1118 - world_pos;\n        vec3 to_light = _1120;\n        float _1123 = length(_1120);\n        float reach = _1123;\n        bool front = true;\n        if (_1057)\n        {\n            int param_8 = _1029 + 7;\n            reach = max(_1123 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1029 + 4;\n            vec4 _1147 = fa_light_texel(param_9);\n            int param_10 = _1029 + 5;\n            vec4 _1152 = fa_light_texel(param_10);\n            int param_11 = _1029 + 6;\n            vec4 _1157 = fa_light_texel(param_11);\n            float _1158 = _1157.w;\n            int param_12 = _1029 + 2;\n            vec3 _1165 = normalize(fa_light_texel(param_12).xyz);\n            bool _1167 = _1158 > 1.5;\n            bool _1175;\n            if (!_1167)\n            {\n                _1175 = dot(_1165, to_light) < 0.0;\n            }\n            else\n            {\n                _1175 = _1167;\n            }\n            front = _1175;\n            vec3 r = vec3(0.0);\n            vec3 _1184 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1188 = dot(n, n) > 0.5;\n            bool _1196;\n            if (_1188)\n            {\n                _1196 = dot(_1184, _1184) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1196 = _1188;\n            }\n            if (_1196)\n            {\n                r = reflect(-normalize(_1184), normalize(n));\n            }\n            vec3 param_13 = _1118;\n            vec3 param_14 = _1165;\n            vec3 param_15 = _1147.xyz;\n            vec3 param_16 = _1152.xyz;\n            float param_17 = _1147.w;\n            float param_18 = _1152.w;\n            float param_19 = _1158;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1232 = length(to_light);\n        dist = _1232;\n        l = to_light / vec3(max(_1232, 9.9999997473787516355514526367188e-05));\n        float _1246 = reach / max(_1037.w, 0.001000000047497451305389404296875);\n        float _1252 = clamp(1.0 - (_1246 * _1246), 0.0, 1.0);\n        float _1254;\n        if (front)\n        {\n            _1254 = _1252 * _1252;\n        }\n        else\n        {\n            _1254 = 0.0;\n        }\n        atten = _1254;\n        bool _1265 = _1045 < 2.5;\n        if ((_1045 > 1.5) && _1265)\n        {\n            int param_22 = _1029 + 2;\n            vec4 _1273 = fa_light_texel(param_22);\n            float _1283 = _1273.w;\n            int param_23 = _1029 + 3;\n            vec4 _1288 = fa_light_texel(param_23);\n            float _1289 = _1288.x;\n            float cos_inner = _1289;\n            if (_1289 > 1.5)\n            {\n                cos_inner = mix(_1283, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1283, cos_inner, dot(-l, normalize(_1273.xyz)));\n        }\n        if (_1033 && (_1045 < 1.5))\n        {\n            int param_24 = _1029 + 6;\n            vec4 _1313 = fa_light_texel(param_24);\n            if (_1313.z > 0.5)\n            {\n                vec3 _1321 = -to_light;\n                int param_25 = _1029 + 4;\n                int param_26 = _1029 + 5;\n                vec3 _1335 = fa_light_texel(param_25).xyz;\n                vec3 _1339 = fa_light_texel(param_26).xyz;\n                vec3 _1348 = vec3(dot(_1321, _1335), dot(_1321, _1339), dot(_1321, cross(_1335, _1339)));\n                vec3 param_27 = _1348;\n                int _1352 = fa_cube_face(param_27);\n                int param_28 = _1352;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1379 = vec2(dot(_1348, cross(param_29, param_30)), dot(_1348, param_30)) / vec2(max(dot(_1348, param_29), 9.9999997473787516355514526367188e-05));\n                int _1383 = _1352 / 3;\n                vec2 param_31 = _1313.xy + (vec2(float(_1352 - (_1383 * 3)), float(_1383)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1379.x), 0.5 - (0.5 * _1379.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1029 + 7;\n            vec4 _1413 = fa_light_texel(param_33);\n            if (_1413.z > 0.5)\n            {\n                int param_34 = _1029 + 2;\n                int param_35 = _1029 + 4;\n                int param_36 = _1029 + 5;\n                vec2 param_37 = _1413.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1033 && _1265)\n            {\n                int param_42 = _1029 + 6;\n                vec4 _1460 = fa_light_texel(param_42);\n                int param_43 = _1029 + 7;\n                vec4 _1465 = fa_light_texel(param_43);\n                bool _1468 = _1460.z > 0.5;\n                bool _1475;\n                if (!_1468)\n                {\n                    _1475 = _1465.z > 0.5;\n                }\n                else\n                {\n                    _1475 = _1468;\n                }\n                if (_1475)\n                {\n                    int param_44 = _1029 + 2;\n                    vec4 _1482 = fa_light_texel(param_44);\n                    vec3 _1486 = normalize(_1482.xyz);\n                    int param_45 = _1029 + 4;\n                    vec4 _1491 = fa_light_texel(param_45);\n                    int param_46 = _1029 + 5;\n                    vec4 _1496 = fa_light_texel(param_46);\n                    if (_1468)\n                    {\n                        vec3 _1504 = -to_light;\n                        float _1511 = _1482.w;\n                        float _1527 = 0.5 / max(dot(_1504, _1486) * (sqrt(max(1.0 - (_1511 * _1511), 0.0)) / max(_1511, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1460.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1504, _1491.xyz) * _1527), 0.5 - (dot(_1504, _1496.xyz) * _1527));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1465.z > 0.5)\n                    {\n                        vec2 param_49 = _1465.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1486;\n                        vec3 param_52 = _1491.xyz;\n                        vec3 param_53 = _1496.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10372 = _1042.xyz * atten;\n    if (_1033)\n    {\n        _10372 *= fa_light_tint;\n    }\n    int _1596;\n    if (_1059)\n    {\n        _1596 = 0;\n    }\n    else\n    {\n        _1596 = ((_1045 > 1.5) && (_1045 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10372, atten, 1.0, dist, _1596);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2328;\n    if (i == 0)\n    {\n        _2328 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2344;\n        if (i == 1)\n        {\n            _2344 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2352;\n            if (i == 2)\n            {\n                _2352 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2352 = fa_shadows[24].w;\n            }\n            _2344 = _2352;\n        }\n        _2328 = _2344;\n    }\n    return _2328;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2385 = fa_shadow_depth(param, param_1);\n    float _2389;\n    if (conv.x < 0.5)\n    {\n        _2389 = _2385;\n    }\n    else\n    {\n        _2389 = (conv.y * conv.z) / (conv.z - (_2385 * (conv.z - conv.y)));\n    }\n    return _2389;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2435 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2441 = vec2(cos(_2435), sin(_2435));\n    vec2 dir = _2441;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2450;\n        if (k < 0.0)\n        {\n            _2450 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2450 = k;\n        }\n        float _2469 = clamp((_2450 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2488 = sqrt((float(i) + 0.5) * 0.0625) * _2469;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2488));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2502 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2502 < (zr - (_2488 * plane)))\n            {\n                sum += _2502;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2530 = sum / cnt;\n        float _2540;\n        if (k < 0.0)\n        {\n            _2540 = (-k) / max(_2530, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2540 = k;\n        }\n        radius = clamp(((max(zr - _2530, 0.0) * unit) * _2540) / texel_m, 1.5, 16.0);\n        dir = _2441;\n    }\n    float lit = 0.0;\n    int _2566 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2566; i_1++)\n    {\n        float _2585 = sqrt((float(i_1) + 0.5) / float(_2566)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2585));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2585 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2566);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2631 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2636 = clamp(dot(n, l), 0.0, 1.0);\n    float _2642 = sqrt(1.0 - (_2636 * _2636));\n    float _2650 = min(_2642 / max(_2636, 0.20000000298023223876953125), 4.0);\n    float _2655;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2655 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2655 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2680 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2655 * _2642)), 1.0);\n    float _2687 = _2680.x;\n    bool _2690 = _2687 < fa_shadows[ci * 1 + 16].x;\n    bool _2699;\n    if (!_2690)\n    {\n        _2699 = _2687 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2699 = _2690;\n    }\n    bool _2708;\n    if (!_2699)\n    {\n        _2708 = _2680.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2708 = _2699;\n    }\n    bool _2717;\n    if (!_2708)\n    {\n        _2717 = _2680.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2717 = _2708;\n    }\n    bool _2724;\n    if (!_2717)\n    {\n        _2724 = _2680.z > 1.0;\n    }\n    else\n    {\n        _2724 = _2717;\n    }\n    if (_2724)\n    {\n        return -1.0;\n    }\n    float _2732;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2732 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2732 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2680.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2680.z - ((_2732 * (1.0 + (0.5 * _2650))) / _2631);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2631;\n    float param_5 = _2631 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2650, 3.0)) * 0.5) / _2631;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3110 = int(fa_shadows[25].x + 0.5);\n    if (_3110 < 1)\n    {\n        return 1.0;\n    }\n    float _3125 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3110 - 1;\n    if (_3125 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3137 = _3110 > 1;\n    bool _3144;\n    if (_3137)\n    {\n        _3144 = _3125 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3144 = _3137;\n    }\n    if (_3144)\n    {\n        ci = 1;\n    }\n    bool _3148 = _3110 > 2;\n    bool _3155;\n    if (_3148)\n    {\n        _3155 = _3125 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        ci = 2;\n    }\n    bool _3159 = _3110 > 3;\n    bool _3166;\n    if (_3159)\n    {\n        _3166 = _3125 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3166 = _3159;\n    }\n    if (_3166)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3177 = min(_3110, 4);\n    float _3218;\n    for (int c = ci; c < _3177; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3197 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3197;\n            break;\n        }\n        if (_3197 < 0.0)\n        {\n            continue;\n        }\n        s = _3197;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3218 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3218 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3237 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3218, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3125 - (fa_shadow_split_at(param_7) - _3237)) / _3237, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3269;\n        if ((ci + 1) < _3110)\n        {\n            _3269 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3269 = 1.0;\n        }\n        s = mix(s, _3269, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3377 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3383;\n    if (_3377)\n    {\n        _3383 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3383 = _3377;\n    }\n    if (_3383)\n    {\n        float _3397 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3405 = vec4(fa_world_pos, 1.0);\n        float _3411 = dot(fa_mesh_fs_params[28], _3405);\n        if (_3411 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3430 = vec2(dot(fa_mesh_fs_params[26], _3405), dot(fa_mesh_fs_params[27], _3405)) / vec2(_3411);\n            float _3435 = (_3430.x * 0.5) + 0.5;\n            float _3439;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3439 = (_3430.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3439 = 0.5 - (_3430.y * 0.5);\n            }\n            bool _3455 = _3435 >= 0.0;\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3435 < 1.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3439 >= 0.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            bool _3473;\n            if (_3467)\n            {\n                _3473 = _3439 < 1.0;\n            }\n            else\n            {\n                _3473 = _3467;\n            }\n            if (_3473)\n            {\n                vec4 _3498 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3435, _3439) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3501 = _3498.w > 0.5;\n                bool _3517;\n                if (_3501)\n                {\n                    _3517 = abs(_3397 - _3498.x) <= (((0.00200000009499490261077880859375 * _3397) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3517 = _3501;\n                }\n                if (_3517)\n                {\n                    rt_hit = true;\n                    rt_vis = _3498.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3524 = !rt_hit;\n    bool _3531;\n    if (!_3524)\n    {\n        _3531 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3531 = _3524;\n    }\n    if (_3531)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3547;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3547 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3547 = rt_vis;\n        }\n        return _3547;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3570 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3573 = _3570.w > 0.5;\n    bool _3583;\n    if (_3573)\n    {\n        _3583 = abs(d - _3570.x) <= tol;\n    }\n    else\n    {\n        _3583 = _3573;\n    }\n    if (_3583)\n    {\n        best = min(best, mod(floor(_3570.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2790 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2810 = fa_light_texel(param);\n    float _2811 = _2810.x;\n    if (_2811 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2820 = int(_2811 + 0.5);\n    int param_1 = _2820;\n    vec4 _2824 = fa_light_texel(param_1);\n    int param_2 = _2820 + 1;\n    vec4 _2829 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2832 = _2824.y;\n    if (_2832 > 0.0)\n    {\n        float _2849 = 1.0 - smoothstep(0.75 * _2832, _2832, length(world - fa_shadows[27].xyz));\n        fade = _2849;\n        if (_2849 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2824.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2873 = (_2820 + 2) + (face * 6);\n    int param_4 = _2873;\n    int param_5 = _2873 + 1;\n    int param_6 = _2873 + 3;\n    vec4 _2887 = fa_light_texel(param_6);\n    int param_7 = _2873 + 4;\n    vec4 _2892 = fa_light_texel(param_7);\n    int param_8 = _2873 + 5;\n    vec4 _2897 = fa_light_texel(param_8);\n    float _2909 = _2897.x * max(dot(_2887, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2914 = clamp(dot(n, l), 0.0, 1.0);\n    float _2937 = clamp(dot(n, _2887.xyz), -1.0, 1.0);\n    float _2956 = min(sqrt(1.0 - (_2937 * _2937)) / max(abs(dot(n, world - lpos)) / max(dot(_2887, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2959 = _2829.y;\n    float _2961;\n    if (_2959 > 0.0)\n    {\n        _2961 = _2959;\n    }\n    else\n    {\n        _2961 = 1.5 * _2909;\n    }\n    vec4 _2981 = vec4(world + (n * (_2961 * sqrt(1.0 - (_2914 * _2914)))), 1.0);\n    float _2985 = dot(_2887, _2981);\n    float _2988 = _2897.y;\n    if (_2985 < _2988)\n    {\n        return 1.0;\n    }\n    vec2 _3003 = vec2(dot(fa_light_texel(param_4), _2981), dot(fa_light_texel(param_5), _2981)) / vec2(_2985);\n    float _3005 = _3003.x;\n    bool _3008 = _3005 < _2892.x;\n    bool _3017;\n    if (!_3008)\n    {\n        _3017 = _3005 > _2892.z;\n    }\n    else\n    {\n        _3017 = _3008;\n    }\n    bool _3026;\n    if (!_3017)\n    {\n        _3026 = _3003.y < _2892.y;\n    }\n    else\n    {\n        _3026 = _3017;\n    }\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3003.y > _2892.w;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    if (_3035)\n    {\n        return 1.0;\n    }\n    float _3041 = _2829.x;\n    float _3043;\n    if (_3041 > 0.0)\n    {\n        _3043 = _3041;\n    }\n    else\n    {\n        _3043 = 1.5 * _2909;\n    }\n    vec2 param_9 = _3003;\n    vec4 param_10 = _2892;\n    float param_11 = _2985 - (_3043 * (1.0 + (0.5 * _2956)));\n    float param_12 = _2909;\n    float param_13 = 1.0;\n    float param_14 = _2897.z * 0.25;\n    float param_15 = (_2909 * min(_2956, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2988, _2897.z);\n    int param_17 = int(_2824.z + 0.5);\n    float param_18 = _2824.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3603 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    bool _3615;\n    if (_3609)\n    {\n        _3615 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3615 = _3609;\n    }\n    if (_3615)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3627 = fa_light_texel(param);\n        float _3628 = _3627.z;\n        if (_3628 > 0.5)\n        {\n            traced = true;\n            float _3641 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3647 = ((0.00200000009499490261077880859375 * _3641) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3653 = vec4(world, 1.0);\n            float _3658 = dot(fa_mesh_fs_params[28], _3653);\n            if (_3658 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3675 = vec2(dot(fa_mesh_fs_params[26], _3653), dot(fa_mesh_fs_params[27], _3653)) / vec2(_3658);\n                float _3680 = (_3675.x * 0.5) + 0.5;\n                float _3684;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3684 = (_3675.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3684 = 0.5 - (_3675.y * 0.5);\n                }\n                bool _3700 = _3680 >= 0.0;\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3680 < 1.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3684 >= 0.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                bool _3718;\n                if (_3712)\n                {\n                    _3718 = _3684 < 1.0;\n                }\n                else\n                {\n                    _3718 = _3712;\n                }\n                if (_3718)\n                {\n                    ivec2 _3725 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3736 = clamp(ivec2(vec2(_3680, _3684) * fa_mesh_fs_params[24].zw), ivec2(0), _3725 - ivec2(1));\n                    float _3740;\n                    if (_3628 < 1.5)\n                    {\n                        _3740 = 1.0;\n                    }\n                    else\n                    {\n                        _3740 = (_3628 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3755 = texelFetch(fa_screen_tex_fa_shadow_smp, _3736, 0);\n                    bool _3758 = _3755.w > 0.5;\n                    bool _3768;\n                    if (_3758)\n                    {\n                        _3768 = abs(_3641 - _3755.x) <= _3647;\n                    }\n                    else\n                    {\n                        _3768 = _3758;\n                    }\n                    if (_3768)\n                    {\n                        best = mod(floor(_3755.z / _3740), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3736 + ivec2(-1);\n                        ivec2 param_2 = _3725;\n                        float param_3 = _3641;\n                        float param_4 = _3647;\n                        float param_5 = _3740;\n                        float param_6 = best;\n                        float _3794 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3794;\n                        ivec2 param_7 = _3736 + ivec2(0, -1);\n                        ivec2 param_8 = _3725;\n                        float param_9 = _3641;\n                        float param_10 = _3647;\n                        float param_11 = _3740;\n                        float param_12 = _3794;\n                        float _3809 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3809;\n                        ivec2 param_13 = _3736 + ivec2(1, -1);\n                        ivec2 param_14 = _3725;\n                        float param_15 = _3641;\n                        float param_16 = _3647;\n                        float param_17 = _3740;\n                        float param_18 = _3809;\n                        float _3824 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3824;\n                        ivec2 param_19 = _3736 + ivec2(-1, 0);\n                        ivec2 param_20 = _3725;\n                        float param_21 = _3641;\n                        float param_22 = _3647;\n                        float param_23 = _3740;\n                        float param_24 = _3824;\n                        float _3839 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3839;\n                        ivec2 param_25 = _3736 + ivec2(1, 0);\n                        ivec2 param_26 = _3725;\n                        float param_27 = _3641;\n                        float param_28 = _3647;\n                        float param_29 = _3740;\n                        float param_30 = _3839;\n                        float _3854 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3854;\n                        ivec2 param_31 = _3736 + ivec2(-1, 1);\n                        ivec2 param_32 = _3725;\n                        float param_33 = _3641;\n                        float param_34 = _3647;\n                        float param_35 = _3740;\n                        float param_36 = _3854;\n                        float _3869 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3869;\n                        ivec2 param_37 = _3736 + ivec2(0, 1);\n                        ivec2 param_38 = _3725;\n                        float param_39 = _3641;\n                        float param_40 = _3647;\n                        float param_41 = _3740;\n                        float param_42 = _3869;\n                        float _3884 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3884;\n                        ivec2 param_43 = _3736 + ivec2(1);\n                        ivec2 param_44 = _3725;\n                        float param_45 = _3641;\n                        float param_46 = _3647;\n                        float param_47 = _3740;\n                        float param_48 = _3884;\n                        float _3899 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3899;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3902 = !traced;\n    bool _3909;\n    if (!_3902)\n    {\n        _3909 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3909 = _3902;\n    }\n    if (_3909)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6049 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6056;\n    if (!_6049)\n    {\n        _6056 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6056 = _6049;\n    }\n    if (_6056)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6069 = fa_light_texel(param);\n    float _6070 = _6069.y;\n    float len = _6070;\n    if (_6070 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6082 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6091 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6082);\n    if (_6091 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6097 = len;\n    float _6100 = min(_6097, 0.89999997615814208984375 * dist);\n    len = _6100;\n    float _6105 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6082);\n    float _6110 = _6105 + (0.5 * _6100);\n    vec3 _6116 = world + (gn * _6105);\n    float _6118 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6179;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6133 = (float(k) + _6118) * 0.083333335816860198974609375;\n        vec3 _6141 = _6116 + (l * (_6133 * len));\n        vec4 _6147 = vec4(_6141, 1.0);\n        float _6152 = dot(fa_mesh_fs_params[28], _6147);\n        if (_6152 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6170 = vec2(dot(fa_mesh_fs_params[26], _6147), dot(fa_mesh_fs_params[27], _6147)) / vec2(_6152);\n        float _6174 = _6170.x * 0.5;\n        float _6175 = _6174 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6179 = (_6170.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6179 = 0.5 - (_6170.y * 0.5);\n        }\n        bool _6195 = _6175 < 0.0;\n        bool _6202;\n        if (!_6195)\n        {\n            _6202 = _6175 >= 1.0;\n        }\n        else\n        {\n            _6202 = _6195;\n        }\n        bool _6209;\n        if (!_6202)\n        {\n            _6209 = _6179 < 0.0;\n        }\n        else\n        {\n            _6209 = _6202;\n        }\n        bool _6216;\n        if (!_6209)\n        {\n            _6216 = _6179 >= 1.0;\n        }\n        else\n        {\n            _6216 = _6209;\n        }\n        if (_6216)\n        {\n            break;\n        }\n        vec4 _6240 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6175, _6179) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6240.w < 0.5)\n        {\n            continue;\n        }\n        float _6258 = (dot(fa_mesh_fs_params[29].xyz, _6141) + fa_mesh_fs_params[29].w) - _6240.x;\n        if ((_6258 > _6105) && (_6258 < _6110))\n        {\n            occ = max(occ, (1.0 - (_6133 * _6133)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6175, 0.5 - _6174), min(_6179, 1.0 - _6179))));\n        }\n    }\n    return 1.0 - (occ * _6091);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6920 = fa_baked_keep(param);\n    if (_6920 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6946 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10455 = _6946.color;\n    float _10456 = _6946.attenuation;\n    float _10457 = _6946.shadow;\n    bool _6949 = _6946.type == 0;\n    if (_6949 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6946.direction;\n        float _6960 = fa_shadow_factor(param_5, param_6);\n        _10457 = _6960;\n        _10455 *= _6960;\n    }\n    else\n    {\n        bool _6971 = _6946.type != 0;\n        bool _6977;\n        if (_6971)\n        {\n            _6977 = _10456 > 0.0;\n        }\n        else\n        {\n            _6977 = _6971;\n        }\n        if (_6977)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6946.direction;\n            float _6996 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10457 = _6996;\n            _10455 *= _6996;\n        }\n    }\n    bool _7006 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7012;\n    if (_7006)\n    {\n        _7012 = _10456 > 0.0;\n    }\n    else\n    {\n        _7012 = _7006;\n    }\n    if (_7012)\n    {\n        float _7019;\n        if (_6949)\n        {\n            _7019 = 1000000000.0;\n        }\n        else\n        {\n            _7019 = _6946._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6946.direction;\n        float param_18 = _7019;\n        float _7037 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10457 *= _7037;\n        _10455 *= _7037;\n    }\n    float _7050 = _10456;\n    float _7051 = _7050 * _6920;\n    _10456 = _7051;\n    vec3 _7055 = _10455;\n    vec3 _7056 = _7055 * _6920;\n    _10455 = _7056;\n    return LightSample(_6946.direction, _7056, _7051, _10457, _6946._distance, _6946.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7090 = v - (n * dot(v, n));\n    vec3 t = _7090;\n    float _7094 = dot(_7090, _7090);\n    float l2 = _7094;\n    if (_7094 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7104;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7104 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7104 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7104;\n        l2 = dot(_7104, _7104);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7491;\n    if ((j == 0) || (j == 7))\n    {\n        _7491 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7501;\n        if ((j == 3) || (j == 4))\n        {\n            _7501 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7501 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7491 = _7501;\n    }\n    float _7522;\n    if ((j == 1) || (j == 2))\n    {\n        _7522 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7531;\n        if ((j == 5) || (j == 6))\n        {\n            _7531 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7531 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7522 = _7531;\n    }\n    return (pc + (ex * _7491)) + (ey * _7522);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7139 = dot(a, a);\n    float _7143 = dot(b, b);\n    if ((_7139 < 1.0000000195414813782625560981111e-24) || (_7143 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7157 = a * inversesqrt(_7139);\n    vec3 _7162 = b * inversesqrt(_7143);\n    float _7166 = dot(_7157, _7162);\n    float _7169 = abs(_7166);\n    float g = (((((((((((0.0416471660137176513671875 * _7169) - 0.1924748718738555908203125) * _7169) + 0.4179156124591827392578125) * _7169) - 0.616057217121124267578125) * _7169) + 0.777722418308258056640625) * _7169) - 0.999542415142059326171875) * _7169) + 1.570791721343994140625;\n    if (_7166 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7166 * _7166), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7157, _7162) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7226 = a.z > 0.0;\n    bool _7230 = b.z > 0.0;\n    if (_7226 && _7230)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7226 != _7230)\n        {\n            vec3 _7265 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7265.z = 0.0;\n            if (_7226)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7265;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7265;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7265;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7265;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7314 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7340 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7366 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7392 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7314;\n    vec3 param_1 = _7340;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7340;\n    vec3 param_7 = _7366;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7366;\n    vec3 param_13 = _7392;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7392;\n    vec3 param_19 = _7314;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7560 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7578;\n    for (int k = 0; k < (2 * _7560); k++)\n    {\n        bool _7575 = k >= _7560;\n        if (_7575)\n        {\n            _7578 = k - _7560;\n        }\n        else\n        {\n            _7578 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7560 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7624 = 2 * _7578;\n            int param_4 = _7624 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7624 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7624 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7661 = bvec4(_7575);\n        vec4 param_16 = vec4(_7661.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7661.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7661.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7661.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7672 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7575)\n        {\n            vec2 _10725 = sum;\n            _10725.y = _10725.y + _7672;\n            sum = _10725;\n        }\n        else\n        {\n            vec2 _10728 = sum;\n            _10728.x = _10728.x + _7672;\n            sum = _10728;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7696 = fa_light_base(param);\n    int param_1 = _7696;\n    int param_2 = _7696 + 1;\n    int param_3 = _7696 + 2;\n    int param_4 = _7696 + 4;\n    vec4 _7718 = fa_light_texel(param_4);\n    int param_5 = _7696 + 5;\n    vec4 _7723 = fa_light_texel(param_5);\n    int param_6 = _7696 + 6;\n    vec4 _7728 = fa_light_texel(param_6);\n    float _7729 = _7728.w;\n    vec3 _7734 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7736 = _7729 < 1.5;\n    bool _7743;\n    if (_7736)\n    {\n        _7743 = dot(normalize(fa_light_texel(param_3).xyz), _7734) >= 0.0;\n    }\n    else\n    {\n        _7743 = _7736;\n    }\n    if (_7743)\n    {\n        return vec3(0.0);\n    }\n    bool _7752 = (_7729 > 0.5) && _7736;\n    float _7756 = _7752 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7759 = _7718.xyz;\n    float _7761 = _7718.w;\n    vec3 _7767 = _7723.xyz;\n    float _7769 = _7723.w;\n    vec3 up = _7767 * (_7769 * _7756);\n    float _7775;\n    if (_7752)\n    {\n        _7775 = (3.1415927410125732421875 * _7761) * _7761;\n    }\n    else\n    {\n        _7775 = (4.0 * _7761) * _7769;\n    }\n    if (_7729 > 1.5)\n    {\n        vec3 _7801 = cross(_7759, -_7734);\n        vec3 perp = _7801;\n        float _7805 = dot(_7801, _7801);\n        vec3 _7808;\n        if (_7805 > 1.0000000133514319600180897396058e-10)\n        {\n            _7808 = perp * inversesqrt(_7805);\n        }\n        else\n        {\n            _7808 = _7767;\n        }\n        perp = _7808;\n        up = _7808 * _7769;\n    }\n    float _7829 = max(_7775, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7839 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7839;\n    vec3 param_10 = n;\n    vec3 param_11 = _7734;\n    vec3 param_12 = _7839;\n    vec3 param_13 = n;\n    vec3 param_14 = _7759 * (_7761 * _7756);\n    vec3 param_15 = _7839;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7870 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7870;\n    vec2 param_21 = _7870 + vec2(64.0, 0.0);\n    vec4 _7880 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7729;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7892 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7892.x) + (((f0 * _7880.x) + ((vec3(f90) - f0) * _7880.y)) * _7892.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7734, _7734)) + _7829) / _7829) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5660 = 1.0 / alpha;\n    return ((2.0 + _5660) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5660)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5695 = max(dot(L.nc, l), 0.0);\n    float _5701 = max(dot(L.nc, h), 0.0);\n    float _5710 = ((_5701 * _5701) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5710) * _5710)) * (0.5 / max(mix((2.0 * _5695) * L.coat_ndv, _5695 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5695)) * _5695;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7929;\n    if (L.sheen_on)\n    {\n        _7929 = L.sheen_scale;\n    }\n    else\n    {\n        _7929 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7929);\n    vec3 _7942 = normalize(l + v);\n    int param = li;\n    vec3 _7953 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7962 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7942), 0.0);\n        float param_3 = _7962;\n        float param_4 = ndv;\n        result += ((L.sheen * _7953) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7962)) * _7962) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7942;\n        float param_8 = max(dot(v, _7942), 0.0);\n        result += (_7953 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5563 = tdh / at;\n    float _5567 = bdh / ab;\n    float _5579 = ((_5563 * _5563) + (_5567 * _5567)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5579) * _5579);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5763 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5767 = max(_5763 * 0.25, 1.0);\n    float _5789 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5793 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5789) * pow(sqrt(max(1.0 - (_5789 * _5789), 0.0)), _5763)) * (_5763 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5793) * pow(sqrt(max(1.0 - (_5793 * _5793), 0.0)), _5767)) * (_5767 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5840 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5853 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5919 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5919) * _5919);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5853 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5840);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5853;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5853 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5840, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5840));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4825 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4828 = _4825.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4828 * _4828, exp2((-9.27999973297119140625) * ndv)) * _4828) + _4825.y)) + _4825.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4268 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4275 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4282 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4288 = dot(bx.xyz, d);\n    float _4292 = dot(by.xyz, d);\n    float _4296 = dot(bz.xyz, d);\n    float _4302;\n    if (_4288 > 9.9999999747524270787835121154785e-07)\n    {\n        _4302 = (1.0 - _4268) / _4288;\n    }\n    else\n    {\n        float _4316;\n        if (_4288 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4316 = ((-1.0) - _4268) / _4288;\n        }\n        else\n        {\n            _4316 = 1000000015047466219876688855040.0;\n        }\n        _4302 = _4316;\n    }\n    float tx = _4302;\n    float _4333;\n    if (_4292 > 9.9999999747524270787835121154785e-07)\n    {\n        _4333 = (1.0 - _4275) / _4292;\n    }\n    else\n    {\n        float _4346;\n        if (_4292 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4346 = ((-1.0) - _4275) / _4292;\n        }\n        else\n        {\n            _4346 = 1000000015047466219876688855040.0;\n        }\n        _4333 = _4346;\n    }\n    float ty = _4333;\n    float _4362;\n    if (_4296 > 9.9999999747524270787835121154785e-07)\n    {\n        _4362 = (1.0 - _4282) / _4296;\n    }\n    else\n    {\n        float _4375;\n        if (_4296 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4375 = ((-1.0) - _4282) / _4296;\n        }\n        else\n        {\n            _4375 = 1000000015047466219876688855040.0;\n        }\n        _4362 = _4375;\n    }\n    float _4387 = tx;\n    float _4390 = (_4387 > 0.0) ? _4387 : 1000000015047466219876688855040.0;\n    tx = _4390;\n    float _4391 = ty;\n    float _4394 = (_4391 > 0.0) ? _4391 : 1000000015047466219876688855040.0;\n    ty = _4394;\n    float _4404 = min(_4390, min(_4394, (_4362 > 0.0) ? _4362 : 1000000015047466219876688855040.0));\n    if (_4404 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4420 = (fa_world_pos + (d * _4404)) - posw.xyz;\n    vec3 _4425;\n    if (dot(_4420, _4420) > 1.0000000133514319600180897396058e-10)\n    {\n        _4425 = normalize(_4420);\n    }\n    else\n    {\n        _4425 = d;\n    }\n    return _4425;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4100;\n    if (lv == 0)\n    {\n        _4100 = 0.0;\n    }\n    else\n    {\n        _4100 = res + 2.0;\n    }\n    float _4110;\n    if (lv == 0)\n    {\n        _4110 = 0.0;\n    }\n    else\n    {\n        _4110 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4100, _4110)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4156;\n    if (res > 64.5)\n    {\n        _4156 = 5.0;\n    }\n    else\n    {\n        _4156 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4171 = clamp(rough, 0.0, 1.0) * (_4156 - 1.0);\n    int _4178 = int(min(floor(_4171), _4156 - 2.0));\n    float _4183 = _4171 - float(_4178);\n    vec3 param = d;\n    vec2 _4187 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4178;\n    vec2 param_4 = _4187;\n    vec3 _4197 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4183 < 0.00200000009499490261077880859375)\n    {\n        return _4197;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4178 + 1;\n    vec2 param_8 = _4187;\n    return mix(_4197, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4183));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4443 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4447 = _4443 > 0.0005000000237487256526947021484375;\n    bool _4454;\n    if (_4447)\n    {\n        _4454 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4454 = _4447;\n    }\n    if (_4454)\n    {\n        float _4460 = rough * rough;\n        float _4491 = 0.60000002384185791015625 * _4460;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4460)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4491, 0.0500000007450580596923828125 + _4491, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4460 * 0.60000002384185791015625)) * _4443;\n    }\n    vec4 _4555;\n    vec4 _4576;\n    vec4 _4590;\n    vec4 _4604;\n    vec4 _4618;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4443;\n        bool _4545;\n        if (_4447)\n        {\n            _4545 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4545 = _4447;\n        }\n        bool run = _4545;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4555 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4555 = fa_mesh_fs_params[47];\n            }\n            origin = _4555.xy;\n            res = _4555.z;\n            wgt = _4555.w;\n            run = _4555.w > 0.0;\n            if (t == 1)\n            {\n                _4576 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4576 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4590 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4590 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4604 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4604 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4618 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4618 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4576;\n                vec4 param_2 = _4590;\n                vec4 param_3 = _4604;\n                vec4 param_4 = _4618;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5383 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5383, _5383) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5383), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5411;\n            if (L.aniso >= 0.0)\n            {\n                _5411 = L.b;\n            }\n            else\n            {\n                _5411 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5411, v), _5411), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5442 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5442.x) + (vec3(L.f90) * _5442.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5512 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5512.x) + _5512.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6362 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6366 = fa_xm_origin(param_1);\n    vec2 _6372 = (uv * _6362) - vec2(0.5);\n    vec2 _6375 = fract(_6372);\n    vec2 _6378 = floor(_6372);\n    vec2 param_2 = _6362;\n    vec2 param_3 = _6366;\n    vec2 param_4 = _6378;\n    vec2 param_5 = _6362;\n    vec2 param_6 = _6366;\n    vec2 param_7 = _6378 + vec2(1.0, 0.0);\n    vec2 param_8 = _6362;\n    vec2 param_9 = _6366;\n    vec2 param_10 = _6378 + vec2(0.0, 1.0);\n    vec2 param_11 = _6362;\n    vec2 param_12 = _6366;\n    vec2 param_13 = _6378 + vec2(1.0);\n    vec3 _6420 = vec3(_6375.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6420), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6420), vec3(_6375.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6439 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6443 = clamp(lod, 0.0, _6439);\n    int _6447 = int(floor(_6443));\n    int param = _6447;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6457 = float(_6447);\n    float _6458 = _6443 - _6457;\n    bool _6460 = _6458 > 0.001000000047497451305389404296875;\n    bool _6467;\n    if (_6460)\n    {\n        _6467 = _6457 < _6439;\n    }\n    else\n    {\n        _6467 = _6460;\n    }\n    if (_6467)\n    {\n        int param_2 = _6447 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6458));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6493 = fa_env_brdf(param, param_1);\n    vec3 _6517 = ((vec3(1.0) - clamp((f0 * _6493.x) + (vec3(f90) * _6493.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6517;\n    float _6523 = max(s.thickness, 0.0);\n    bool _6528 = _6523 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6528)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6523);\n    }\n    bool _6553 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6559;\n    if (_6553)\n    {\n        _6559 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6559 = _6553;\n    }\n    bool _6566;\n    if (!_6559)\n    {\n        _6566 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6566 = _6559;\n    }\n    if (_6566)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6581 = vec4(fa_world_pos, 1.0);\n    float _6586 = dot(fa_mesh_fs_params[28], _6581);\n    vec2 uv0 = vec2(0.5);\n    if (_6586 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6604 = vec2(dot(fa_mesh_fs_params[26], _6581), dot(fa_mesh_fs_params[27], _6581)) / vec2(_6586);\n        float _6612;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6612 = (_6604.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6612 = 0.5 - (_6604.y * 0.5);\n        }\n        uv0 = vec2((_6604.x * 0.5) + 0.5, _6612);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6633 = fa_xm_size(param_2);\n        vec2 _6641 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6633);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6641), 0).w > 0.5)\n        {\n            int _6661 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6684 = abs(dx) > _6661;\n                    bool _6692;\n                    if (!_6684)\n                    {\n                        _6692 = abs(dy) > _6661;\n                    }\n                    else\n                    {\n                        _6692 = _6684;\n                    }\n                    if (_6692)\n                    {\n                        continue;\n                    }\n                    vec4 _6713 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6641 + vec2(float(dx), float(dy)), vec2(0.0), _6633 - vec2(1.0))), 0);\n                    if (_6713.w > 0.5)\n                    {\n                        acc += _6713.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6517 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6528)\n    {\n        vec4 _6761 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6523), 1.0);\n        float _6766 = dot(fa_mesh_fs_params[28], _6761);\n        uv = vec2(0.5);\n        if (_6766 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6783 = vec2(dot(fa_mesh_fs_params[26], _6761), dot(fa_mesh_fs_params[27], _6761)) / vec2(_6766);\n            float _6791;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6791 = (_6783.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6791 = 0.5 - (_6783.y * 0.5);\n            }\n            uv = vec2((_6783.x * 0.5) + 0.5, _6791);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3297 = int(fa_shadows[25].x + 0.5);\n    float _3307 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _3312 = _3297 > 0;\n    bool _3321;\n    if (_3312)\n    {\n        int param = _3297 - 1;\n        _3321 = _3307 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3321 = _3312;\n    }\n    if (_3321)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3327 = _3297 > 1;\n        bool _3334;\n        if (_3327)\n        {\n            _3334 = _3307 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3334 = _3327;\n        }\n        if (_3334)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3340 = _3297 > 2;\n        bool _3347;\n        if (_3340)\n        {\n            _3347 = _3307 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3347 = _3340;\n        }\n        if (_3347)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3353 = _3297 > 3;\n        bool _3360;\n        if (_3353)\n        {\n            _3360 = _3307 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3360 = _3353;\n        }\n        if (_3360)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8114 = ivec2(frag) & ivec2(3);\n    int _8117 = _8114.x;\n    int _8120 = _8114.y;\n    int _8121 = _8120 & 1;\n    int _8134 = _8120 >> 1;\n    return (float((4 * ((2 * ((_8117 & 1) ^ _8121)) + _8121)) + ((2 * ((_8117 >> 1) ^ _8134)) + _8134)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8157 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8157)\n    {\n        vec3 param = c;\n        vec3 _8162 = fa_linear_to_srgb(param);\n        c = _8162;\n    }\n    float _8167 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8172;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8172 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8172 = 0.5;\n    }\n    c = floor((c * _8167) + vec3(_8172)) / vec3(_8167);\n    if (_8157)\n    {\n        vec3 param_2 = c;\n        vec3 _8198 = fa_srgb_to_linear(param_2);\n        c = _8198;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10029 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10029 = -_10029;\n    }\n    vec2 param = fa_uv;\n    vec2 _9311 = fa_retro_uv(param);\n    vec3 _9321 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n    Surface _9329 = fa_standard_surface(param_2);\n    vec3 _10060 = _9329.albedo;\n    float _10061 = _9329.alpha;\n    vec3 _10062 = _9329.normal;\n    float _10063 = _9329.metallic;\n    float _10064 = _9329.roughness;\n    float _10065 = _9329.occlusion;\n    vec3 _10066 = _9329.emission;\n    float _10067 = _9329.clearcoat;\n    float _10068 = _9329.clearcoat_roughness;\n    vec3 _10069 = _9329.sheen_color;\n    float _10070 = _9329.sheen_roughness;\n    float _10071 = _9329.anisotropy;\n    float _10072 = _9329.anisotropy_rotation;\n    float _10073 = _9329.specular;\n    float _10074 = _9329.ior;\n    vec3 _10075 = _9329.specular_color;\n    float _10076 = _9329.transmission;\n    float _10077 = _9329.thickness;\n    vec3 _10078 = _9329.attenuation_color;\n    float _10079 = _9329.attenuation_distance;\n    float _10080 = _9329.hair;\n    float _10081 = _9329.hair_shift;\n    float _10082 = _9329.hair_secondary_shift;\n    vec3 _10083 = _9329.hair_secondary_color;\n    float _10084 = _9329.hair_wrap;\n    vec2 _10085 = _9329.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n    Surface param_4 = _9329;\n    surface(param_3, param_4);\n    _10060 = param_4.albedo;\n    _10061 = param_4.alpha;\n    _10062 = param_4.normal;\n    _10063 = param_4.metallic;\n    _10064 = param_4.roughness;\n    _10065 = param_4.occlusion;\n    _10066 = param_4.emission;\n    _10067 = param_4.clearcoat;\n    _10068 = param_4.clearcoat_roughness;\n    _10069 = param_4.sheen_color;\n    _10070 = param_4.sheen_roughness;\n    _10071 = param_4.anisotropy;\n    _10072 = param_4.anisotropy_rotation;\n    _10073 = param_4.specular;\n    _10074 = param_4.ior;\n    _10075 = param_4.specular_color;\n    _10076 = param_4.transmission;\n    _10077 = param_4.thickness;\n    _10078 = param_4.attenuation_color;\n    _10079 = param_4.attenuation_distance;\n    _10080 = param_4.hair;\n    _10081 = param_4.hair_shift;\n    _10082 = param_4.hair_secondary_shift;\n    _10083 = param_4.hair_secondary_color;\n    _10084 = param_4.hair_wrap;\n    _10085 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10029;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10060 = param_7;\n    _10062 = param_8;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10060;\n    }\n    else\n    {\n        vec3 _9369 = normalize(_10062);\n        float _9376 = clamp(_10063, 0.0, 1.0);\n        float _9380 = clamp(_10064, 0.0500000007450580596923828125, 1.0);\n        float _9384 = _9380 * _9380;\n        float _9388 = _9384 * _9384;\n        float _9393 = max(dot(_9369, _9321), 9.9999997473787516355514526367188e-05);\n        float _9399 = 1.0 - _9376;\n        float _9400 = clamp(_10076, 0.0, 1.0) * _9399;\n        vec3 _9409 = (_10060 * _9399) * (1.0 - _9400);\n        vec3 _9416 = mix(vec3(0.039999999105930328369140625), _10060, vec3(_9376));\n        vec3 f0 = _9416;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n        Surface param_10 = Surface(_10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073, _10074, _10075, _10076, _10077, _10078, _10079, _10080, _10081, _10082, _10083, _10084, _10085);\n        vec3 param_11 = _9369;\n        vec3 param_12 = _9321;\n        float param_13 = _9376;\n        float param_14 = _9380;\n        vec3 param_15 = _9416;\n        FaLayers _9432 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9369;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9409) * _10065;\n        if (_9432.on)\n        {\n            lit *= _9432.base_scale;\n        }\n        int _9454 = fa_cl_ndir + fa_cl_local;\n        float _9519;\n        for (int ln = 0; ln < _9454; ln++)\n        {\n            int param_17 = ln;\n            int _9467 = fa_cl_light(param_17);\n            int param_18 = _9467;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9467;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10029;\n            LightSample _9483 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9491 = max(dot(_9369, _9483.direction), 0.0);\n            float _9497 = _9483.attenuation * _9483.shadow;\n            vec3 _9502 = normalize(_9483.direction + _9321);\n            float _9507 = max(dot(_9369, _9502), 0.0);\n            float _9512 = max(dot(_9321, _9502), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9432.on)\n                {\n                    _9519 = _9432.f90;\n                }\n                else\n                {\n                    _9519 = 1.0;\n                }\n                int param_22 = _9467;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9369;\n                vec3 param_25 = _9321;\n                vec3 param_26 = _9409;\n                vec3 param_27 = f0;\n                float param_28 = _9519;\n                float param_29 = _9380;\n                float param_30 = _9393;\n                float param_31 = _9497;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9432.on)\n                {\n                    FaLayers param_32 = _9432;\n                    vec3 param_33 = area;\n                    int param_34 = _9467;\n                    vec3 param_35 = _9369;\n                    vec3 param_36 = _9321;\n                    vec3 param_37 = _9483.direction;\n                    float param_38 = _9393;\n                    float param_39 = _9497;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9432.on)\n                {\n                    FaLayers param_40 = _9432;\n                    vec3 param_41 = _9409;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9369;\n                    vec3 param_44 = _9321;\n                    vec3 param_45 = _9483.direction;\n                    vec3 param_46 = _9502;\n                    float param_47 = _9491;\n                    float param_48 = _9393;\n                    float param_49 = _9507;\n                    float param_50 = _9512;\n                    float param_51 = _9384;\n                    float param_52 = _9388;\n                    int param_53 = _9467;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9497));\n                }\n                else\n                {\n                    float _9621 = ((_9507 * _9507) * (_9388 - 1.0)) + 1.0;\n                    int param_54 = _9467;\n                    lit += (((_9409 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9512, 5.0))) * (((_9388 / ((3.1415927410125732421875 * _9621) * _9621)) * (0.5 / max(mix((2.0 * _9491) * _9393, _9491 + _9393, _9384), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9491))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9491 * _9497));\n                }\n            }\n        }\n        FaLayers param_55 = _9432;\n        vec3 param_56 = _9369;\n        vec3 param_57 = _9321;\n        vec3 param_58 = f0;\n        float param_59 = _9380;\n        float param_60 = _10065;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9400 > 0.0)\n        {\n            float _9700;\n            if (_9432.on)\n            {\n                _9700 = _9432.f90;\n            }\n            else\n            {\n                _9700 = 1.0;\n            }\n            float _9708;\n            if (_9432.on)\n            {\n                _9708 = _9432.base_scale;\n            }\n            else\n            {\n                _9708 = 1.0;\n            }\n            Surface param_61 = Surface(_10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073, _10074, _10075, _10076, _10077, _10078, _10079, _10080, _10081, _10082, _10083, _10084, _10085);\n            vec3 param_62 = _9369;\n            vec3 param_63 = _9321;\n            float param_64 = _9380;\n            vec3 param_65 = f0;\n            float param_66 = _9700;\n            float param_67 = _9708;\n            float param_68 = _9400;\n            float param_69 = fa_tr_blend;\n            vec3 _9732 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9732;\n        }\n        result = lit;\n    }\n    vec3 _9739 = result;\n    vec3 _9740 = _9739 + _10066;\n    result = _9740;\n    vec3 param_70 = _9740;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9749 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9756;\n    if (!_9749)\n    {\n        _9756 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9756 = _9749;\n    }\n    if (_9756)\n    {\n        vec3 _9765 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9771 = dot(_9765, fa_mesh_fs_params[9].xyz);\n        bool _9775 = fa_mesh_fs_params[9].w > 0.5;\n        float _9776;\n        if (_9775)\n        {\n            _9776 = _9771;\n        }\n        else\n        {\n            _9776 = length(_9765);\n        }\n        float _9788 = _9776 - fa_mesh_fs_params[8].x;\n        if (_9788 > 0.0)\n        {\n            float _9797 = fa_mesh_fs_params[7].w * _9788;\n            float tau = _9797 * _9797;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9813;\n                if (_9775)\n                {\n                    _9813 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9771);\n                }\n                else\n                {\n                    _9813 = fa_mesh_fs_params[0].y;\n                }\n                float _9834 = mix(_9813, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9776, 0.0, 1.0));\n                float _9838 = fa_world_pos.y - _9834;\n                float _9843 = _9834 - fa_mesh_fs_params[8].z;\n                float _9848 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9851 = _9843 <= 0.0;\n                bool _9852 = !_9851;\n                bool _9858;\n                if (_9852)\n                {\n                    _9858 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9858 = _9851;\n                }\n                float _9859;\n                if (_9858)\n                {\n                    _9859 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9859 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9843, 80.0));\n                }\n                bool _9886;\n                if (_9852)\n                {\n                    _9886 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9886 = _9851;\n                }\n                float _9887;\n                if (_9886)\n                {\n                    _9887 = fa_mesh_fs_params[8].y * _9843;\n                }\n                else\n                {\n                    _9887 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9843, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9912 = _9848 <= 0.0;\n                bool _9919;\n                if (!_9912)\n                {\n                    _9919 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9919 = _9912;\n                }\n                float _9920;\n                if (_9919)\n                {\n                    _9920 = fa_mesh_fs_params[8].y * _9848;\n                }\n                else\n                {\n                    _9920 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9848, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9947;\n                if (abs(_9838) < 0.001000000047497451305389404296875)\n                {\n                    _9947 = _9859;\n                }\n                else\n                {\n                    _9947 = (_9920 - _9887) / _9838;\n                }\n                tau += (_9788 * max(_9947, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9776 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10000 = 1.0 - fa_tr_blend;\n        result /= vec3(_10000);\n        _10061 *= _10000;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _10017 = fa_retro_depth(param_72);\n        result = _10017;\n    }\n    fa_frag_color = vec4(result, _10061);\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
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
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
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
            "inst_name": "_2338",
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
            "inst_name": "_8030",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _306 = int(fa_skin[0].y);\n    if (_306 < 0)\n    {\n        return;\n    }\n    int param = _306;\n    vec4 _315 = fa_pal_texel(param);\n    int _321 = min(int(_315.x), 64);\n    int _325 = int(_315.y);\n    int _330 = max(int(_315.z), 1);\n    int _334 = int(_315.w);\n    int _337 = _334 & 1;\n    int _338 = 1 + _337;\n    int _342 = _338 + ((_334 >> 1) & 1);\n    if (gl_VertexID >= _325)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _382;\n    for (int i = 0; i < _321; i++)\n    {\n        int param_1 = (_306 + 1) + (i >> 1);\n        vec4 _377 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _382 = _377.xy;\n        }\n        else\n        {\n            _382 = _377.zw;\n        }\n        int _400 = ((int(_382.x) * _325) + gl_VertexID) * _342;\n        int param_2 = _400;\n        int param_3 = _330;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _382.y);\n        if (shading)\n        {\n            if (_337 != 0)\n            {\n                int param_4 = _400 + 1;\n                int param_5 = _330;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _382.y);\n            }\n            if ((_334 & 2) != 0)\n            {\n                int param_6 = _400 + _338;\n                int param_7 = _330;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _382.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _459 = tangent;\n    vec3 _461 = _459.xyz + dt;\n    tangent.x = _461.x;\n    tangent.y = _461.y;\n    tangent.z = _461.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _196 = cross(model[1].xyz, model[2].xyz);\n    float _200 = (dot(model[0].xyz, _196) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_196 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _200, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _200), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _92 = fa_mesh_vs_params[11].x > 0.0;\n    bool _100;\n    if (_92)\n    {\n        _100 = p.w > 0.0;\n    }\n    else\n    {\n        _100 = _92;\n    }\n    if (_100)\n    {\n        vec2 _114 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _115 = p;\n        float _118 = p.w;\n        float _129 = p.w;\n        vec2 _130 = (floor(((_115.xy / vec2(_118)) * _114) + vec2(0.5)) / _114) * _129;\n        p.x = _130.x;\n        p.y = _130.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _142;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _142 = uv * p.w;\n    }\n    else\n    {\n        _142 = uv;\n    }\n    return _142;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _493 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _640 = _493.uv;\n    VertexData param_6 = _493;\n    vertex(param_6);\n    _640 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _526 = fa_retro_snap(param_7);\n    vec2 param_8 = _640;\n    vec4 param_9 = _526;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _526;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4936[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8098;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8098 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8098 = uv;\n    }\n    return _8098;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1614 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1621;\n    if (!_1614)\n    {\n        _1621 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1621 = _1614;\n    }\n    bool _1629;\n    if (!_1621)\n    {\n        _1629 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1629 = _1621;\n    }\n    bool _1636;\n    if (!_1629)\n    {\n        _1636 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1636 = _1629;\n    }\n    bool _1643;\n    if (!_1636)\n    {\n        _1643 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1643 = _1636;\n    }\n    if (_1643)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1653 = vec4(world_pos, 1.0);\n    float _1659 = dot(fa_mesh_fs_params[16], _1653);\n    if (!(_1659 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1681 = vec2(dot(fa_mesh_fs_params[14], _1653), dot(fa_mesh_fs_params[15], _1653)) / vec2(_1659);\n    int _1685 = int(fa_mesh_fs_params[18].x);\n    int _1689 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1689) + clamp(int(floor(((_1681.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1689 - 1)) * _1685)) + clamp(int(floor(((_1681.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1685 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1765 = fa_cluster_texel(param);\n    return ivec2(int(_1765.x), int(_1765.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6865 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6868 = fwidth(_6865);\n    bool _6871 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6878;\n    if (!_6871)\n    {\n        _6878 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6878 = _6871;\n    }\n    if (_6878)\n    {\n        fa_rt_slope = min(1.5 * _6868, 0.100000001490116119384765625 * _6865);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6894 = fa_cluster_lookup(param);\n    fa_cl_slot = _6894.x;\n    fa_cl_local = _6894.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8082 = fa_linear_to_srgb(param);\n        c = _8082;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8090 = fa_srgb_to_linear(param_1);\n            c = _8090;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _559;\n    if (i.front_facing)\n    {\n        _559 = i.world_normal;\n    }\n    else\n    {\n        _559 = -i.world_normal;\n    }\n    vec3 _583 = normalize(i.world_tangent.xyz - (_559 * dot(_559, i.world_tangent.xyz)));\n    vec3 _610 = normalize(((_583 * m.x) + ((cross(_559, _583) * i.world_tangent.w) * m.y)) + (_559 * m.z));\n    vec3 _613;\n    if (i.front_facing)\n    {\n        _613 = _610;\n    }\n    else\n    {\n        _613 = -_610;\n    }\n    return _613;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8230 = fa_tex_fix(param_2, param_3);\n    vec4 _10748 = base_t;\n    _10748.x = _8230.x;\n    _10748.y = _8230.y;\n    _10748.z = _8230.z;\n    base_t = _10748;\n    vec4 _8244 = (_10748 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10475 = i.world_normal;\n    vec2 _10498 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8279 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8279 * 2.0) - vec3(1.0);\n        bool _8286 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8293;\n        if (_8286)\n        {\n            _8293 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8293 = _8286;\n        }\n        if (_8293)\n        {\n            _10498 = m.xy;\n        }\n        else\n        {\n            vec3 _8302 = m;\n            vec2 _8304 = _8302.xy * fa_mesh_fs_params[6].x;\n            vec3 _10756 = _8302;\n            _10756.x = _8304.x;\n            _10756.y = _8304.y;\n            m = _10756;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10756;\n            _10475 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8334 = fa_tex_fix(param_12, param_13);\n    vec4 _10759 = mrt;\n    _10759.x = _8334.x;\n    _10759.y = _8334.y;\n    _10759.z = _8334.z;\n    mrt = _10759;\n    vec4 _8364 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8364.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8375 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8407 = fa_tex_fix(param_20, param_21);\n    float _10480 = fa_mesh_fs_params[20].x;\n    float _10481 = fa_mesh_fs_params[20].y;\n    float _10484 = fa_mesh_fs_params[20].z;\n    float _10483 = fa_mesh_fs_params[21].w;\n    float _10486 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10480 *= _8375.y;\n            _10481 *= _8375.z;\n            _10483 *= _8364.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10484 *= mrt.x;\n            _10486 *= mrt.w;\n        }\n    }\n    return Surface(_8244.xyz, _8244.w, _10475, clamp(fa_mesh_fs_params[5].x * _8334.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8334.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8375.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8407), _10480, _10481, fa_mesh_fs_params[21].xyz, _10483, _10484, fa_mesh_fs_params[20].w, _10486, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10498);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1845 = rect.zw - rect.xy;\n    vec2 _1849 = _1845 * atlas;\n    vec2 _1853 = ddx * _1849;\n    vec2 _1857 = ddy * _1849;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1845), clamp(0.5 * log2(max(max(dot(_1853, _1853), dot(_1857, _1857)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1890 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1897;\n    if (!_1890)\n    {\n        _1897 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1897 = _1890;\n    }\n    if (_1897)\n    {\n        return;\n    }\n    vec3 _1903 = dFdx(world_pos);\n    vec3 _1906 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1910 = fa_cluster_texel(param);\n    int _1914 = int(_1910.w);\n    if (_1914 < 1)\n    {\n        return;\n    }\n    int _1924 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1924;\n    vec4 _1928 = fa_light_texel(param_1);\n    vec2 _1931 = _1928.yz;\n    int _1935 = int(_1928.w);\n    int param_2 = _1924 + 1;\n    vec4 _1940 = fa_light_texel(param_2);\n    float _1941 = _1940.x;\n    int _1947 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1951 = int(_1910.z);\n    vec3 _2216;\n    for (int k = 0; k < _1914; k++)\n    {\n        int _1964 = _1951 + k;\n        int param_3 = _1935 + (_1964 >> 2);\n        int _1981 = (_1924 + 2) + (int(fa_light_texel(param_3)[_1964 & 3]) * 7);\n        int param_4 = _1981 + 6;\n        vec4 _1986 = fa_light_texel(param_4);\n        if (((int(_1986.w + 0.5) >> _1947) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1981;\n        vec4 _2001 = fa_light_texel(param_5);\n        int param_6 = _1981 + 1;\n        vec4 _2006 = fa_light_texel(param_6);\n        int param_7 = _1981 + 2;\n        vec4 _2011 = fa_light_texel(param_7);\n        vec3 _2014 = _2001.xyz;\n        float _2019 = dot(_2014, world_pos) + _2001.w;\n        vec3 _2021 = _2006.xyz;\n        float _2026 = dot(_2021, world_pos) + _2006.w;\n        vec3 _2028 = _2011.xyz;\n        float _2033 = dot(_2028, world_pos) + _2011.w;\n        bool _2038 = abs(_2019) > 0.5;\n        bool _2046;\n        if (!_2038)\n        {\n            _2046 = abs(_2026) > 0.5;\n        }\n        else\n        {\n            _2046 = _2038;\n        }\n        bool _2054;\n        if (!_2046)\n        {\n            _2054 = abs(_2033) > 0.5;\n        }\n        else\n        {\n            _2054 = _2046;\n        }\n        if (_2054)\n        {\n            continue;\n        }\n        float _2069 = clamp(dot(geo_normal, normalize(_2028)) * _1986.z, 0.0, 1.0);\n        if (_2069 <= 0.0)\n        {\n            continue;\n        }\n        float _2089 = (clamp((0.5 - abs(_2033)) * 10.0, 0.0, 1.0) * _2069) * _1986.x;\n        vec2 _2097 = vec2(_2019 + 0.5, 0.5 - _2026);\n        vec2 _2107 = vec2(dot(_2014, _1903), dot(_2021, _1903));\n        vec2 _2117 = vec2(dot(_2014, _1906), dot(_2021, _1906));\n        int param_8 = _1981 + 5;\n        vec4 _2122 = fa_light_texel(param_8);\n        int param_9 = _1981 + 3;\n        vec4 _2127 = fa_light_texel(param_9);\n        int param_10 = _1981 + 4;\n        vec4 _2132 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2122.xyz;\n        bool _2142 = _2127.z > _2127.x;\n        if (_2142)\n        {\n            vec4 param_11 = _2127;\n            vec2 param_12 = _2097;\n            vec2 param_13 = _1931;\n            vec2 param_14 = _2107;\n            vec2 param_15 = _2117;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1941 > 0.5) && (_1941 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2168 = fa_dc_to_linear(param_16);\n                vec4 _10575 = tx;\n                _10575.x = _2168.x;\n                _10575.y = _2168.y;\n                _10575.z = _2168.z;\n                tx = _10575;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2089 * tex_a) * _2122.w, 0.0, 1.0)));\n        if (_2132.z > _2132.x)\n        {\n            vec4 param_17 = _2132;\n            vec2 param_18 = _2097;\n            vec2 param_19 = _1931;\n            vec2 param_20 = _2107;\n            vec2 param_21 = _2117;\n            vec4 _2212 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1941 > 1.5)\n            {\n                vec3 param_22 = _2212.xyz;\n                vec3 _2222 = fa_dc_to_srgb(param_22);\n                _2216 = _2222;\n            }\n            else\n            {\n                _2216 = _2212.xyz;\n            }\n            vec3 _2231 = (_2216 * 2.0) - vec3(1.0);\n            vec2 _2236 = _2231.xy * _1986.y;\n            vec3 _2258 = (normalize(_2014) * _2236.x) + (normalize(_2021) * _2236.y);\n            vec3 _2261 = normalize(normal);\n            normal = normalize(mix(_2261, normalize((_2261 * max(_2231.z, 0.0500000007450580596923828125)) + (_2258 - (_2261 * dot(_2261, _2258)))), vec3(clamp(_2089 * (_2142 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4861 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4869 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4872 = int(_4861);\n    int _4875 = int(_4869);\n    float _4885 = _4869 - float(_4875);\n    int _4940 = (_4872 * 9) + _4875;\n    int _4960 = ((_4872 + 1) * 9) + _4875;\n    return mix(mix(_4936[_4940], _4936[_4940 + 1], _4885), mix(_4936[_4960], _4936[_4960 + 1], _4885), _4861 - float(_4872));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10384 = false;\n    float _10385 = 1.0;\n    float _10386 = 1.0;\n    float _10387 = 1.0;\n    float _10388 = 0.0;\n    float _10389 = 0.0;\n    float _10390 = 0.0;\n    float _10391 = 0.0;\n    float _10393 = 1.0;\n    bool _10394 = false;\n    vec3 _10395 = vec3(0.0);\n    float _10396 = 1.0;\n    float _10397 = 1.0;\n    float _10398 = 1.0;\n    float _10399 = 0.0;\n    float _10400 = 0.0;\n    vec3 _10401 = vec3(1.0, 0.0, 0.0);\n    vec3 _10402 = vec3(0.0, 0.0, 1.0);\n    float _10403 = 1.0;\n    float _10404 = 1.0;\n    bool _10405 = false;\n    float _10406 = 0.0;\n    vec3 _10407 = vec3(1.0, 0.0, 0.0);\n    float _10408 = 0.0;\n    float _10409 = 0.0;\n    vec3 _10410 = vec3(1.0);\n    float _10411 = 0.0;\n    float _5020 = clamp(s.specular, 0.0, 1.0);\n    float _5024 = clamp(s.ior, 1.0, 3.0);\n    bool _5029 = (_5020 != 1.0) || (_5024 != 1.5);\n    bool _5038;\n    if (!_5029)\n    {\n        _5038 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5038 = _5029;\n    }\n    if (_5038)\n    {\n        float _5046 = (_5024 - 1.0) / (_5024 + 1.0);\n        f0 = mix(min(vec3(_5046 * _5046) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5020, s.albedo, vec3(metallic));\n        _10385 = mix(_5020, 1.0, metallic);\n        _10384 = true;\n    }\n    float _5073 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5073 > 0.0)\n    {\n        float _5081 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10388 = _5073;\n        _10389 = _5081;\n        float _5088 = _5081 * _5081;\n        _10390 = _5088;\n        _10391 = _5088 * _5088;\n        float _5100 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10393 = _5100;\n        _10386 = 1.0 - (_5073 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5100, 0.0, 1.0), 5.0))));\n        _10384 = true;\n    }\n    vec3 _5119 = max(s.sheen_color, vec3(0.0));\n    float _5128 = max(_5119.x, max(_5119.y, _5119.z));\n    if (_5128 > 0.0)\n    {\n        float _5136 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10394 = true;\n        _10395 = _5119;\n        _10396 = _5136;\n        _10397 = _5136 * _5136;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5136;\n        float _5153 = fa_sheen_albedo(param, param_1);\n        _10399 = _5153;\n        _10398 = 1.0 - min(_5128 * _5153, 1.0);\n        _10384 = true;\n    }\n    _10387 = _10386 * _10398;\n    float _5172 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5172 != 0.0)\n    {\n        vec3 _5187 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5187;\n        if (dot(_5187, _5187) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5199 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5199.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5199.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5199.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5203 = t;\n        vec3 _5204 = normalize(_5203);\n        t = _5204;\n        vec3 _5229 = normalize((_5204 * cos(s.anisotropy_rotation)) + ((cross(n, _5204) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10401 = _5229;\n        _10402 = cross(n, _5229);\n        float _5239 = roughness * roughness;\n        float _5245 = mix(_5239, 1.0, _5172 * _5172);\n        bool _5247 = _5172 > 0.0;\n        _10403 = _5247 ? _5245 : _5239;\n        _10404 = _5247 ? _5239 : _5245;\n        _10400 = _5172;\n        _10384 = true;\n    }\n    float _5264 = clamp(s.hair, 0.0, 1.0);\n    if (_5264 > 0.0)\n    {\n        vec3 _5279 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5279;\n        if (dot(_5279, _5279) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5290 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5290.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5290.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5290.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5294 = t_1;\n        vec3 _5295 = normalize(_5294);\n        t_1 = _5295;\n        vec3 _5304 = cross(n, _5295) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10407 = normalize((t_1 * s.hair_flow.x) + (_5304 * s.hair_flow.y));\n        }\n        else\n        {\n            _10407 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5304 * sin(s.anisotropy_rotation)));\n        }\n        _10405 = true;\n        _10406 = _5264;\n        _10408 = clamp(s.hair_shift, -1.0, 1.0);\n        _10409 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10410 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10411 = clamp(s.hair_wrap, 0.0, 1.0) * _5264;\n        _10384 = true;\n    }\n    return FaLayers(_10384, _10385, _10386, _10387, _10388, _10389, _10390, _10391, i.world_normal, _10393, _10394, _10395, _10396, _10397, _10398, _10399, _10400, _10401, _10402, _10403, _10404, _10405, _10406, _10407, _10408, _10409, _10410, _10411);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4028 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4028;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4674 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4679 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4674 > 0.0005000000237487256526947021484375)\n    {\n        if (_4679)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4674;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4674;\n        }\n    }\n    bool _4730 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4730)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4761 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4761)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4679 || _4730) || _4761)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4048 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4051 = _4048.x;\n    float _4053 = _4048.z;\n    vec2 e = vec2(_4051, _4053);\n    if (_4048.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4053)) * ((_4051 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4051)) * ((_4053 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8530 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8535 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8540 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8545 = fa_light_texel(param_3);\n    bool _8548 = _8545.z < 0.5;\n    bool _8556;\n    if (!_8548)\n    {\n        _8556 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8556 = _8548;\n    }\n    if (_8556)\n    {\n        return vec3(0.0);\n    }\n    float _8563 = max(_8530.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8566 = _8535.xyz;\n    vec3 _8570 = _8530.xyz;\n    vec3 _8574 = (fa_world_pos - _8570) / vec3(_8563);\n    vec3 _8583 = min(_8574 + vec3(0.5), (_8566 - vec3(0.5)) - _8574);\n    float _8592 = min(_8583.x, min(_8583.y, _8583.z));\n    if (!(_8592 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8607 = _8566 - vec3(1.0);\n    vec3 _8608 = clamp(_8574, vec3(0.0), _8607);\n    vec3 _8616 = min(floor(_8608), max(_8566 - vec3(2.0), vec3(0.0)));\n    vec3 _8620 = _8608 - _8616;\n    vec3 _8631 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8563));\n    int _8636 = int(_8540.y + 0.5);\n    float _8641 = 0.3257350027561187744140625 * n.y;\n    float _8645 = 0.3257350027561187744140625 * n.z;\n    float _8649 = 0.3257350027561187744140625 * n.x;\n    float _8656 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8663 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8672 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8679 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8692 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8699 = 8 + int(_8545.w);\n    float _8726;\n    float _8739;\n    float _8753;\n    for (int k = 0; k < _8699; k++)\n    {\n        float _8712 = float(k & 1);\n        float _8716 = float((k >> 1) & 1);\n        float _8720 = float((k >> 2) & 1);\n        if (_8712 > 0.5)\n        {\n            _8726 = _8620.x;\n        }\n        else\n        {\n            _8726 = 1.0 - _8620.x;\n        }\n        if (_8716 > 0.5)\n        {\n            _8739 = _8620.y;\n        }\n        else\n        {\n            _8739 = 1.0 - _8620.y;\n        }\n        if (_8720 > 0.5)\n        {\n            _8753 = _8620.z;\n        }\n        else\n        {\n            _8753 = 1.0 - _8620.z;\n        }\n        float _8763 = (_8726 * _8739) * _8753;\n        if (!(_8763 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8776 = min(_8616 + vec3(_8712, _8716, _8720), _8607);\n        int _8796 = int(((_8540.x + _8776.x) + (_8535.x * (_8776.y + (_8535.y * _8776.z)))) + 0.5);\n        vec2 _8811 = vec2(float(_8796 % _8636) * 10.0, 1024.0 + (float(_8796 / _8636) * 11.0));\n        vec2 param_4 = _8811 + vec2(9.5, 10.5);\n        vec4 _8819 = fa_gi_fetch(param_4);\n        bool _8822 = _8819.y < 0.5;\n        bool _8831;\n        if (!_8822)\n        {\n            _8831 = _8819.x > _8545.y;\n        }\n        else\n        {\n            _8831 = _8822;\n        }\n        if (_8831)\n        {\n            continue;\n        }\n        vec3 _8843 = _8631 - (_8570 + (_8776 * _8563));\n        float _8846 = length(_8843);\n        vec3 _8852 = _8843 / vec3(max(_8846, 9.9999997473787516355514526367188e-05));\n        float _8862 = max(9.9999997473787516355514526367188e-05, (dot(-_8852, n) + 1.0) * 0.5);\n        float w = _8763 * (_8862 * _8862);\n        vec3 param_5 = _8852;\n        vec2 param_6 = (_8811 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8881 = fa_gi_fetch(param_6);\n        float _8888 = _8846 / max(_8540.z, 9.9999997473787516355514526367188e-05);\n        float _8891 = _8881.x;\n        if (_8888 > _8891)\n        {\n            float _8904 = max(_8881.y - (_8891 * _8891), 0.0);\n            float _8909 = _8888 - _8891;\n            float _8918 = _8904 / max(_8904 + (_8909 * _8909), 9.9999999600419720025001879548654e-13);\n            w *= ((_8918 * _8918) * _8918);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8811 + vec2(0.5, 10.5);\n        vec2 param_8 = _8811 + vec2(1.5, 10.5);\n        vec2 param_9 = _8811 + vec2(2.5, 10.5);\n        vec2 param_10 = _8811 + vec2(3.5, 10.5);\n        vec2 param_11 = _8811 + vec2(4.5, 10.5);\n        vec2 param_12 = _8811 + vec2(5.5, 10.5);\n        vec2 param_13 = _8811 + vec2(6.5, 10.5);\n        vec2 param_14 = _8811 + vec2(7.5, 10.5);\n        vec2 param_15 = _8811 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8641)) + (fa_gi_fetch(param_9).xyz * _8645)) + (fa_gi_fetch(param_10).xyz * _8649)) + (fa_gi_fetch(param_11).xyz * _8656)) + (fa_gi_fetch(param_12).xyz * _8663)) + (fa_gi_fetch(param_13).xyz * _8672)) + (fa_gi_fetch(param_14).xyz * _8679)) + (fa_gi_fetch(param_15).xyz * _8692)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8592 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9043;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9043 = _8545.x;\n    }\n    else\n    {\n        _9043 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8540.w * _9043);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9067 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9072 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9077 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9077) && (k < 8); k++)\n    {\n        int param = _9072 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9067;\n        vec3 _9102 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9107 = param_3 * left;\n        acc += (_9102 * _9107);\n        left -= _9107;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9136 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9136;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9178 = vec4(fa_world_pos, 1.0);\n        vec2 _9197 = vec2(dot(fa_mesh_fs_params[26], _9178), dot(fa_mesh_fs_params[27], _9178)) / vec2(max(dot(fa_mesh_fs_params[28], _9178), 9.9999997473787516355514526367188e-05));\n        float _9206;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9206 = (_9197.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9206 = 0.5 - (_9197.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9197.x * 0.5) + 0.5, _9206) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6835;\n    if (fa_lm.z > 0.5)\n    {\n        _6835 = 0.0;\n    }\n    else\n    {\n        _6835 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6846 = _6835 < 1.0;\n    bool _6852;\n    if (_6846)\n    {\n        int param = li;\n        _6852 = fa_light_baked(param);\n    }\n    else\n    {\n        _6852 = _6846;\n    }\n    return _6852 ? _6835 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _863 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _876 = (c - (ru * hx)) - p;\n        vec3 _882 = ru * (2.0 * hx);\n        float _888 = max(dot(_882, _882), 9.9999999392252902907785028219223e-09);\n        float _892 = dot(_876, _882);\n        float t = clamp((-_892) / _888, 0.0, 1.0);\n        if (_863)\n        {\n            float _907 = dot(r, _882);\n            float _913 = _888 - (_907 * _907);\n            if (abs(_913) > (9.9999997473787516355514526367188e-06 * _888))\n            {\n                t = clamp(((dot(r, _876) * _907) - _892) / _913, 0.0, 1.0);\n            }\n        }\n        return (p + _876) + (_882 * t);\n    }\n    vec3 q = p;\n    float _945 = dot(r, axis);\n    bool _953;\n    if (_863)\n    {\n        _953 = abs(_945) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _953 = _863;\n    }\n    if (_953)\n    {\n        float _963 = dot(c - p, axis) / _945;\n        if (_963 > 0.0)\n        {\n            q = p + (r * _963);\n        }\n    }\n    vec3 _976 = q - c;\n    vec2 xy = vec2(dot(_976, ru), dot(_976, uu));\n    if (shape > 0.5)\n    {\n        float _991 = length(xy);\n        if (_991 > hx)\n        {\n            xy *= (hx / _991);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _625 = abs(d);\n    float _627 = _625.x;\n    float _629 = _625.y;\n    bool _630 = _627 >= _629;\n    bool _638;\n    if (_630)\n    {\n        _638 = _627 >= _625.z;\n    }\n    else\n    {\n        _638 = _630;\n    }\n    int _639;\n    if (_638)\n    {\n        _639 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _653;\n        if (_629 >= _625.z)\n        {\n            _653 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _653 = (d.z > 0.0) ? 4 : 5;\n        }\n        _639 = _653;\n    }\n    return _639;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _783 = dot(d, right);\n    float _787 = dot(d, up);\n    float _798;\n    if (((_783 * _783) + (_787 * _787)) > 1.0000000133514319600180897396058e-10)\n    {\n        _798 = atan(_787, _783) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _798 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_798 - floor(_798)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1029 = fa_light_base(param);\n    bool _1033 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1029;\n    vec4 _1037 = fa_light_texel(param_1);\n    int param_2 = _1029 + 1;\n    vec4 _1042 = fa_light_texel(param_2);\n    float _1045 = _1042.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1057 = _1033 && (_1045 > 2.5);\n    fa_light_is_area = _1057;\n    bool _1059 = _1045 < 0.5;\n    vec3 l;\n    if (_1059)\n    {\n        l = normalize(_1037.xyz);\n        if (_1033)\n        {\n            int param_3 = _1029 + 6;\n            vec4 _1073 = fa_light_texel(param_3);\n            if (_1073.z > 0.5)\n            {\n                int param_4 = _1029 + 4;\n                vec4 _1083 = fa_light_texel(param_4);\n                int param_5 = _1029 + 5;\n                vec4 _1088 = fa_light_texel(param_5);\n                vec2 param_6 = _1073.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1083.xyz) * _1083.w, (-dot(world_pos, _1088.xyz)) * _1088.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1118 = _1037.xyz;\n        vec3 _1120 = _1118 - world_pos;\n        vec3 to_light = _1120;\n        float _1123 = length(_1120);\n        float reach = _1123;\n        bool front = true;\n        if (_1057)\n        {\n            int param_8 = _1029 + 7;\n            reach = max(_1123 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1029 + 4;\n            vec4 _1147 = fa_light_texel(param_9);\n            int param_10 = _1029 + 5;\n            vec4 _1152 = fa_light_texel(param_10);\n            int param_11 = _1029 + 6;\n            vec4 _1157 = fa_light_texel(param_11);\n            float _1158 = _1157.w;\n            int param_12 = _1029 + 2;\n            vec3 _1165 = normalize(fa_light_texel(param_12).xyz);\n            bool _1167 = _1158 > 1.5;\n            bool _1175;\n            if (!_1167)\n            {\n                _1175 = dot(_1165, to_light) < 0.0;\n            }\n            else\n            {\n                _1175 = _1167;\n            }\n            front = _1175;\n            vec3 r = vec3(0.0);\n            vec3 _1184 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1188 = dot(n, n) > 0.5;\n            bool _1196;\n            if (_1188)\n            {\n                _1196 = dot(_1184, _1184) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1196 = _1188;\n            }\n            if (_1196)\n            {\n                r = reflect(-normalize(_1184), normalize(n));\n            }\n            vec3 param_13 = _1118;\n            vec3 param_14 = _1165;\n            vec3 param_15 = _1147.xyz;\n            vec3 param_16 = _1152.xyz;\n            float param_17 = _1147.w;\n            float param_18 = _1152.w;\n            float param_19 = _1158;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1232 = length(to_light);\n        dist = _1232;\n        l = to_light / vec3(max(_1232, 9.9999997473787516355514526367188e-05));\n        float _1246 = reach / max(_1037.w, 0.001000000047497451305389404296875);\n        float _1252 = clamp(1.0 - (_1246 * _1246), 0.0, 1.0);\n        float _1254;\n        if (front)\n        {\n            _1254 = _1252 * _1252;\n        }\n        else\n        {\n            _1254 = 0.0;\n        }\n        atten = _1254;\n        bool _1265 = _1045 < 2.5;\n        if ((_1045 > 1.5) && _1265)\n        {\n            int param_22 = _1029 + 2;\n            vec4 _1273 = fa_light_texel(param_22);\n            float _1283 = _1273.w;\n            int param_23 = _1029 + 3;\n            vec4 _1288 = fa_light_texel(param_23);\n            float _1289 = _1288.x;\n            float cos_inner = _1289;\n            if (_1289 > 1.5)\n            {\n                cos_inner = mix(_1283, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1283, cos_inner, dot(-l, normalize(_1273.xyz)));\n        }\n        if (_1033 && (_1045 < 1.5))\n        {\n            int param_24 = _1029 + 6;\n            vec4 _1313 = fa_light_texel(param_24);\n            if (_1313.z > 0.5)\n            {\n                vec3 _1321 = -to_light;\n                int param_25 = _1029 + 4;\n                int param_26 = _1029 + 5;\n                vec3 _1335 = fa_light_texel(param_25).xyz;\n                vec3 _1339 = fa_light_texel(param_26).xyz;\n                vec3 _1348 = vec3(dot(_1321, _1335), dot(_1321, _1339), dot(_1321, cross(_1335, _1339)));\n                vec3 param_27 = _1348;\n                int _1352 = fa_cube_face(param_27);\n                int param_28 = _1352;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1379 = vec2(dot(_1348, cross(param_29, param_30)), dot(_1348, param_30)) / vec2(max(dot(_1348, param_29), 9.9999997473787516355514526367188e-05));\n                int _1383 = _1352 / 3;\n                vec2 param_31 = _1313.xy + (vec2(float(_1352 - (_1383 * 3)), float(_1383)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1379.x), 0.5 - (0.5 * _1379.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1029 + 7;\n            vec4 _1413 = fa_light_texel(param_33);\n            if (_1413.z > 0.5)\n            {\n                int param_34 = _1029 + 2;\n                int param_35 = _1029 + 4;\n                int param_36 = _1029 + 5;\n                vec2 param_37 = _1413.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1033 && _1265)\n            {\n                int param_42 = _1029 + 6;\n                vec4 _1460 = fa_light_texel(param_42);\n                int param_43 = _1029 + 7;\n                vec4 _1465 = fa_light_texel(param_43);\n                bool _1468 = _1460.z > 0.5;\n                bool _1475;\n                if (!_1468)\n                {\n                    _1475 = _1465.z > 0.5;\n                }\n                else\n                {\n                    _1475 = _1468;\n                }\n                if (_1475)\n                {\n                    int param_44 = _1029 + 2;\n                    vec4 _1482 = fa_light_texel(param_44);\n                    vec3 _1486 = normalize(_1482.xyz);\n                    int param_45 = _1029 + 4;\n                    vec4 _1491 = fa_light_texel(param_45);\n                    int param_46 = _1029 + 5;\n                    vec4 _1496 = fa_light_texel(param_46);\n                    if (_1468)\n                    {\n                        vec3 _1504 = -to_light;\n                        float _1511 = _1482.w;\n                        float _1527 = 0.5 / max(dot(_1504, _1486) * (sqrt(max(1.0 - (_1511 * _1511), 0.0)) / max(_1511, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1460.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1504, _1491.xyz) * _1527), 0.5 - (dot(_1504, _1496.xyz) * _1527));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1465.z > 0.5)\n                    {\n                        vec2 param_49 = _1465.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1486;\n                        vec3 param_52 = _1491.xyz;\n                        vec3 param_53 = _1496.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10372 = _1042.xyz * atten;\n    if (_1033)\n    {\n        _10372 *= fa_light_tint;\n    }\n    int _1596;\n    if (_1059)\n    {\n        _1596 = 0;\n    }\n    else\n    {\n        _1596 = ((_1045 > 1.5) && (_1045 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10372, atten, 1.0, dist, _1596);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2328;\n    if (i == 0)\n    {\n        _2328 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2344;\n        if (i == 1)\n        {\n            _2344 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2352;\n            if (i == 2)\n            {\n                _2352 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2352 = fa_shadows[24].w;\n            }\n            _2344 = _2352;\n        }\n        _2328 = _2344;\n    }\n    return _2328;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2385 = fa_shadow_depth(param, param_1);\n    float _2389;\n    if (conv.x < 0.5)\n    {\n        _2389 = _2385;\n    }\n    else\n    {\n        _2389 = (conv.y * conv.z) / (conv.z - (_2385 * (conv.z - conv.y)));\n    }\n    return _2389;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2435 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2441 = vec2(cos(_2435), sin(_2435));\n    vec2 dir = _2441;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2450;\n        if (k < 0.0)\n        {\n            _2450 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2450 = k;\n        }\n        float _2469 = clamp((_2450 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2488 = sqrt((float(i) + 0.5) * 0.0625) * _2469;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2488));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2502 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2502 < (zr - (_2488 * plane)))\n            {\n                sum += _2502;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2530 = sum / cnt;\n        float _2540;\n        if (k < 0.0)\n        {\n            _2540 = (-k) / max(_2530, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2540 = k;\n        }\n        radius = clamp(((max(zr - _2530, 0.0) * unit) * _2540) / texel_m, 1.5, 16.0);\n        dir = _2441;\n    }\n    float lit = 0.0;\n    int _2566 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2566; i_1++)\n    {\n        float _2585 = sqrt((float(i_1) + 0.5) / float(_2566)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2585));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2585 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2566);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2631 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2636 = clamp(dot(n, l), 0.0, 1.0);\n    float _2642 = sqrt(1.0 - (_2636 * _2636));\n    float _2650 = min(_2642 / max(_2636, 0.20000000298023223876953125), 4.0);\n    float _2655;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2655 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2655 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2680 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2655 * _2642)), 1.0);\n    float _2687 = _2680.x;\n    bool _2690 = _2687 < fa_shadows[ci * 1 + 16].x;\n    bool _2699;\n    if (!_2690)\n    {\n        _2699 = _2687 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2699 = _2690;\n    }\n    bool _2708;\n    if (!_2699)\n    {\n        _2708 = _2680.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2708 = _2699;\n    }\n    bool _2717;\n    if (!_2708)\n    {\n        _2717 = _2680.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2717 = _2708;\n    }\n    bool _2724;\n    if (!_2717)\n    {\n        _2724 = _2680.z > 1.0;\n    }\n    else\n    {\n        _2724 = _2717;\n    }\n    if (_2724)\n    {\n        return -1.0;\n    }\n    float _2732;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2732 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2732 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2680.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2680.z - ((_2732 * (1.0 + (0.5 * _2650))) / _2631);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2631;\n    float param_5 = _2631 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2650, 3.0)) * 0.5) / _2631;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3110 = int(fa_shadows[25].x + 0.5);\n    if (_3110 < 1)\n    {\n        return 1.0;\n    }\n    float _3125 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3110 - 1;\n    if (_3125 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3137 = _3110 > 1;\n    bool _3144;\n    if (_3137)\n    {\n        _3144 = _3125 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3144 = _3137;\n    }\n    if (_3144)\n    {\n        ci = 1;\n    }\n    bool _3148 = _3110 > 2;\n    bool _3155;\n    if (_3148)\n    {\n        _3155 = _3125 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        ci = 2;\n    }\n    bool _3159 = _3110 > 3;\n    bool _3166;\n    if (_3159)\n    {\n        _3166 = _3125 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3166 = _3159;\n    }\n    if (_3166)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3177 = min(_3110, 4);\n    float _3218;\n    for (int c = ci; c < _3177; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3197 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3197;\n            break;\n        }\n        if (_3197 < 0.0)\n        {\n            continue;\n        }\n        s = _3197;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3218 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3218 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3237 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3218, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3125 - (fa_shadow_split_at(param_7) - _3237)) / _3237, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3269;\n        if ((ci + 1) < _3110)\n        {\n            _3269 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3269 = 1.0;\n        }\n        s = mix(s, _3269, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3377 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3383;\n    if (_3377)\n    {\n        _3383 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3383 = _3377;\n    }\n    if (_3383)\n    {\n        float _3397 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3405 = vec4(fa_world_pos, 1.0);\n        float _3411 = dot(fa_mesh_fs_params[28], _3405);\n        if (_3411 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3430 = vec2(dot(fa_mesh_fs_params[26], _3405), dot(fa_mesh_fs_params[27], _3405)) / vec2(_3411);\n            float _3435 = (_3430.x * 0.5) + 0.5;\n            float _3439;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3439 = (_3430.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3439 = 0.5 - (_3430.y * 0.5);\n            }\n            bool _3455 = _3435 >= 0.0;\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3435 < 1.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3439 >= 0.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            bool _3473;\n            if (_3467)\n            {\n                _3473 = _3439 < 1.0;\n            }\n            else\n            {\n                _3473 = _3467;\n            }\n            if (_3473)\n            {\n                vec4 _3498 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3435, _3439) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3501 = _3498.w > 0.5;\n                bool _3517;\n                if (_3501)\n                {\n                    _3517 = abs(_3397 - _3498.x) <= (((0.00200000009499490261077880859375 * _3397) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3517 = _3501;\n                }\n                if (_3517)\n                {\n                    rt_hit = true;\n                    rt_vis = _3498.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3524 = !rt_hit;\n    bool _3531;\n    if (!_3524)\n    {\n        _3531 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3531 = _3524;\n    }\n    if (_3531)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3547;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3547 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3547 = rt_vis;\n        }\n        return _3547;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3570 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3573 = _3570.w > 0.5;\n    bool _3583;\n    if (_3573)\n    {\n        _3583 = abs(d - _3570.x) <= tol;\n    }\n    else\n    {\n        _3583 = _3573;\n    }\n    if (_3583)\n    {\n        best = min(best, mod(floor(_3570.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2790 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2810 = fa_light_texel(param);\n    float _2811 = _2810.x;\n    if (_2811 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2820 = int(_2811 + 0.5);\n    int param_1 = _2820;\n    vec4 _2824 = fa_light_texel(param_1);\n    int param_2 = _2820 + 1;\n    vec4 _2829 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2832 = _2824.y;\n    if (_2832 > 0.0)\n    {\n        float _2849 = 1.0 - smoothstep(0.75 * _2832, _2832, length(world - fa_shadows[27].xyz));\n        fade = _2849;\n        if (_2849 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2824.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2873 = (_2820 + 2) + (face * 6);\n    int param_4 = _2873;\n    int param_5 = _2873 + 1;\n    int param_6 = _2873 + 3;\n    vec4 _2887 = fa_light_texel(param_6);\n    int param_7 = _2873 + 4;\n    vec4 _2892 = fa_light_texel(param_7);\n    int param_8 = _2873 + 5;\n    vec4 _2897 = fa_light_texel(param_8);\n    float _2909 = _2897.x * max(dot(_2887, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2914 = clamp(dot(n, l), 0.0, 1.0);\n    float _2937 = clamp(dot(n, _2887.xyz), -1.0, 1.0);\n    float _2956 = min(sqrt(1.0 - (_2937 * _2937)) / max(abs(dot(n, world - lpos)) / max(dot(_2887, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2959 = _2829.y;\n    float _2961;\n    if (_2959 > 0.0)\n    {\n        _2961 = _2959;\n    }\n    else\n    {\n        _2961 = 1.5 * _2909;\n    }\n    vec4 _2981 = vec4(world + (n * (_2961 * sqrt(1.0 - (_2914 * _2914)))), 1.0);\n    float _2985 = dot(_2887, _2981);\n    float _2988 = _2897.y;\n    if (_2985 < _2988)\n    {\n        return 1.0;\n    }\n    vec2 _3003 = vec2(dot(fa_light_texel(param_4), _2981), dot(fa_light_texel(param_5), _2981)) / vec2(_2985);\n    float _3005 = _3003.x;\n    bool _3008 = _3005 < _2892.x;\n    bool _3017;\n    if (!_3008)\n    {\n        _3017 = _3005 > _2892.z;\n    }\n    else\n    {\n        _3017 = _3008;\n    }\n    bool _3026;\n    if (!_3017)\n    {\n        _3026 = _3003.y < _2892.y;\n    }\n    else\n    {\n        _3026 = _3017;\n    }\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3003.y > _2892.w;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    if (_3035)\n    {\n        return 1.0;\n    }\n    float _3041 = _2829.x;\n    float _3043;\n    if (_3041 > 0.0)\n    {\n        _3043 = _3041;\n    }\n    else\n    {\n        _3043 = 1.5 * _2909;\n    }\n    vec2 param_9 = _3003;\n    vec4 param_10 = _2892;\n    float param_11 = _2985 - (_3043 * (1.0 + (0.5 * _2956)));\n    float param_12 = _2909;\n    float param_13 = 1.0;\n    float param_14 = _2897.z * 0.25;\n    float param_15 = (_2909 * min(_2956, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2988, _2897.z);\n    int param_17 = int(_2824.z + 0.5);\n    float param_18 = _2824.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3603 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    bool _3615;\n    if (_3609)\n    {\n        _3615 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3615 = _3609;\n    }\n    if (_3615)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3627 = fa_light_texel(param);\n        float _3628 = _3627.z;\n        if (_3628 > 0.5)\n        {\n            traced = true;\n            float _3641 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3647 = ((0.00200000009499490261077880859375 * _3641) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3653 = vec4(world, 1.0);\n            float _3658 = dot(fa_mesh_fs_params[28], _3653);\n            if (_3658 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3675 = vec2(dot(fa_mesh_fs_params[26], _3653), dot(fa_mesh_fs_params[27], _3653)) / vec2(_3658);\n                float _3680 = (_3675.x * 0.5) + 0.5;\n                float _3684;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3684 = (_3675.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3684 = 0.5 - (_3675.y * 0.5);\n                }\n                bool _3700 = _3680 >= 0.0;\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3680 < 1.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3684 >= 0.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                bool _3718;\n                if (_3712)\n                {\n                    _3718 = _3684 < 1.0;\n                }\n                else\n                {\n                    _3718 = _3712;\n                }\n                if (_3718)\n                {\n                    ivec2 _3725 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3736 = clamp(ivec2(vec2(_3680, _3684) * fa_mesh_fs_params[24].zw), ivec2(0), _3725 - ivec2(1));\n                    float _3740;\n                    if (_3628 < 1.5)\n                    {\n                        _3740 = 1.0;\n                    }\n                    else\n                    {\n                        _3740 = (_3628 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3755 = texelFetch(fa_screen_tex_fa_shadow_smp, _3736, 0);\n                    bool _3758 = _3755.w > 0.5;\n                    bool _3768;\n                    if (_3758)\n                    {\n                        _3768 = abs(_3641 - _3755.x) <= _3647;\n                    }\n                    else\n                    {\n                        _3768 = _3758;\n                    }\n                    if (_3768)\n                    {\n                        best = mod(floor(_3755.z / _3740), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3736 + ivec2(-1);\n                        ivec2 param_2 = _3725;\n                        float param_3 = _3641;\n                        float param_4 = _3647;\n                        float param_5 = _3740;\n                        float param_6 = best;\n                        float _3794 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3794;\n                        ivec2 param_7 = _3736 + ivec2(0, -1);\n                        ivec2 param_8 = _3725;\n                        float param_9 = _3641;\n                        float param_10 = _3647;\n                        float param_11 = _3740;\n                        float param_12 = _3794;\n                        float _3809 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3809;\n                        ivec2 param_13 = _3736 + ivec2(1, -1);\n                        ivec2 param_14 = _3725;\n                        float param_15 = _3641;\n                        float param_16 = _3647;\n                        float param_17 = _3740;\n                        float param_18 = _3809;\n                        float _3824 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3824;\n                        ivec2 param_19 = _3736 + ivec2(-1, 0);\n                        ivec2 param_20 = _3725;\n                        float param_21 = _3641;\n                        float param_22 = _3647;\n                        float param_23 = _3740;\n                        float param_24 = _3824;\n                        float _3839 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3839;\n                        ivec2 param_25 = _3736 + ivec2(1, 0);\n                        ivec2 param_26 = _3725;\n                        float param_27 = _3641;\n                        float param_28 = _3647;\n                        float param_29 = _3740;\n                        float param_30 = _3839;\n                        float _3854 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3854;\n                        ivec2 param_31 = _3736 + ivec2(-1, 1);\n                        ivec2 param_32 = _3725;\n                        float param_33 = _3641;\n                        float param_34 = _3647;\n                        float param_35 = _3740;\n                        float param_36 = _3854;\n                        float _3869 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3869;\n                        ivec2 param_37 = _3736 + ivec2(0, 1);\n                        ivec2 param_38 = _3725;\n                        float param_39 = _3641;\n                        float param_40 = _3647;\n                        float param_41 = _3740;\n                        float param_42 = _3869;\n                        float _3884 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3884;\n                        ivec2 param_43 = _3736 + ivec2(1);\n                        ivec2 param_44 = _3725;\n                        float param_45 = _3641;\n                        float param_46 = _3647;\n                        float param_47 = _3740;\n                        float param_48 = _3884;\n                        float _3899 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3899;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3902 = !traced;\n    bool _3909;\n    if (!_3902)\n    {\n        _3909 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3909 = _3902;\n    }\n    if (_3909)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6049 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6056;\n    if (!_6049)\n    {\n        _6056 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6056 = _6049;\n    }\n    if (_6056)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6069 = fa_light_texel(param);\n    float _6070 = _6069.y;\n    float len = _6070;\n    if (_6070 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6082 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6091 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6082);\n    if (_6091 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6097 = len;\n    float _6100 = min(_6097, 0.89999997615814208984375 * dist);\n    len = _6100;\n    float _6105 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6082);\n    float _6110 = _6105 + (0.5 * _6100);\n    vec3 _6116 = world + (gn * _6105);\n    float _6118 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6179;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6133 = (float(k) + _6118) * 0.083333335816860198974609375;\n        vec3 _6141 = _6116 + (l * (_6133 * len));\n        vec4 _6147 = vec4(_6141, 1.0);\n        float _6152 = dot(fa_mesh_fs_params[28], _6147);\n        if (_6152 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6170 = vec2(dot(fa_mesh_fs_params[26], _6147), dot(fa_mesh_fs_params[27], _6147)) / vec2(_6152);\n        float _6174 = _6170.x * 0.5;\n        float _6175 = _6174 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6179 = (_6170.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6179 = 0.5 - (_6170.y * 0.5);\n        }\n        bool _6195 = _6175 < 0.0;\n        bool _6202;\n        if (!_6195)\n        {\n            _6202 = _6175 >= 1.0;\n        }\n        else\n        {\n            _6202 = _6195;\n        }\n        bool _6209;\n        if (!_6202)\n        {\n            _6209 = _6179 < 0.0;\n        }\n        else\n        {\n            _6209 = _6202;\n        }\n        bool _6216;\n        if (!_6209)\n        {\n            _6216 = _6179 >= 1.0;\n        }\n        else\n        {\n            _6216 = _6209;\n        }\n        if (_6216)\n        {\n            break;\n        }\n        vec4 _6240 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6175, _6179) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6240.w < 0.5)\n        {\n            continue;\n        }\n        float _6258 = (dot(fa_mesh_fs_params[29].xyz, _6141) + fa_mesh_fs_params[29].w) - _6240.x;\n        if ((_6258 > _6105) && (_6258 < _6110))\n        {\n            occ = max(occ, (1.0 - (_6133 * _6133)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6175, 0.5 - _6174), min(_6179, 1.0 - _6179))));\n        }\n    }\n    return 1.0 - (occ * _6091);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6920 = fa_baked_keep(param);\n    if (_6920 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6946 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10455 = _6946.color;\n    float _10456 = _6946.attenuation;\n    float _10457 = _6946.shadow;\n    bool _6949 = _6946.type == 0;\n    if (_6949 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6946.direction;\n        float _6960 = fa_shadow_factor(param_5, param_6);\n        _10457 = _6960;\n        _10455 *= _6960;\n    }\n    else\n    {\n        bool _6971 = _6946.type != 0;\n        bool _6977;\n        if (_6971)\n        {\n            _6977 = _10456 > 0.0;\n        }\n        else\n        {\n            _6977 = _6971;\n        }\n        if (_6977)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6946.direction;\n            float _6996 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10457 = _6996;\n            _10455 *= _6996;\n        }\n    }\n    bool _7006 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7012;\n    if (_7006)\n    {\n        _7012 = _10456 > 0.0;\n    }\n    else\n    {\n        _7012 = _7006;\n    }\n    if (_7012)\n    {\n        float _7019;\n        if (_6949)\n        {\n            _7019 = 1000000000.0;\n        }\n        else\n        {\n            _7019 = _6946._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6946.direction;\n        float param_18 = _7019;\n        float _7037 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10457 *= _7037;\n        _10455 *= _7037;\n    }\n    float _7050 = _10456;\n    float _7051 = _7050 * _6920;\n    _10456 = _7051;\n    vec3 _7055 = _10455;\n    vec3 _7056 = _7055 * _6920;\n    _10455 = _7056;\n    return LightSample(_6946.direction, _7056, _7051, _10457, _6946._distance, _6946.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7090 = v - (n * dot(v, n));\n    vec3 t = _7090;\n    float _7094 = dot(_7090, _7090);\n    float l2 = _7094;\n    if (_7094 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7104;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7104 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7104 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7104;\n        l2 = dot(_7104, _7104);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7491;\n    if ((j == 0) || (j == 7))\n    {\n        _7491 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7501;\n        if ((j == 3) || (j == 4))\n        {\n            _7501 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7501 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7491 = _7501;\n    }\n    float _7522;\n    if ((j == 1) || (j == 2))\n    {\n        _7522 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7531;\n        if ((j == 5) || (j == 6))\n        {\n            _7531 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7531 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7522 = _7531;\n    }\n    return (pc + (ex * _7491)) + (ey * _7522);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7139 = dot(a, a);\n    float _7143 = dot(b, b);\n    if ((_7139 < 1.0000000195414813782625560981111e-24) || (_7143 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7157 = a * inversesqrt(_7139);\n    vec3 _7162 = b * inversesqrt(_7143);\n    float _7166 = dot(_7157, _7162);\n    float _7169 = abs(_7166);\n    float g = (((((((((((0.0416471660137176513671875 * _7169) - 0.1924748718738555908203125) * _7169) + 0.4179156124591827392578125) * _7169) - 0.616057217121124267578125) * _7169) + 0.777722418308258056640625) * _7169) - 0.999542415142059326171875) * _7169) + 1.570791721343994140625;\n    if (_7166 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7166 * _7166), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7157, _7162) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7226 = a.z > 0.0;\n    bool _7230 = b.z > 0.0;\n    if (_7226 && _7230)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7226 != _7230)\n        {\n            vec3 _7265 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7265.z = 0.0;\n            if (_7226)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7265;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7265;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7265;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7265;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7314 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7340 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7366 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7392 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7314;\n    vec3 param_1 = _7340;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7340;\n    vec3 param_7 = _7366;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7366;\n    vec3 param_13 = _7392;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7392;\n    vec3 param_19 = _7314;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7560 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7578;\n    for (int k = 0; k < (2 * _7560); k++)\n    {\n        bool _7575 = k >= _7560;\n        if (_7575)\n        {\n            _7578 = k - _7560;\n        }\n        else\n        {\n            _7578 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7560 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7624 = 2 * _7578;\n            int param_4 = _7624 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7624 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7624 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7661 = bvec4(_7575);\n        vec4 param_16 = vec4(_7661.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7661.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7661.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7661.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7672 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7575)\n        {\n            vec2 _10725 = sum;\n            _10725.y = _10725.y + _7672;\n            sum = _10725;\n        }\n        else\n        {\n            vec2 _10728 = sum;\n            _10728.x = _10728.x + _7672;\n            sum = _10728;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7696 = fa_light_base(param);\n    int param_1 = _7696;\n    int param_2 = _7696 + 1;\n    int param_3 = _7696 + 2;\n    int param_4 = _7696 + 4;\n    vec4 _7718 = fa_light_texel(param_4);\n    int param_5 = _7696 + 5;\n    vec4 _7723 = fa_light_texel(param_5);\n    int param_6 = _7696 + 6;\n    vec4 _7728 = fa_light_texel(param_6);\n    float _7729 = _7728.w;\n    vec3 _7734 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7736 = _7729 < 1.5;\n    bool _7743;\n    if (_7736)\n    {\n        _7743 = dot(normalize(fa_light_texel(param_3).xyz), _7734) >= 0.0;\n    }\n    else\n    {\n        _7743 = _7736;\n    }\n    if (_7743)\n    {\n        return vec3(0.0);\n    }\n    bool _7752 = (_7729 > 0.5) && _7736;\n    float _7756 = _7752 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7759 = _7718.xyz;\n    float _7761 = _7718.w;\n    vec3 _7767 = _7723.xyz;\n    float _7769 = _7723.w;\n    vec3 up = _7767 * (_7769 * _7756);\n    float _7775;\n    if (_7752)\n    {\n        _7775 = (3.1415927410125732421875 * _7761) * _7761;\n    }\n    else\n    {\n        _7775 = (4.0 * _7761) * _7769;\n    }\n    if (_7729 > 1.5)\n    {\n        vec3 _7801 = cross(_7759, -_7734);\n        vec3 perp = _7801;\n        float _7805 = dot(_7801, _7801);\n        vec3 _7808;\n        if (_7805 > 1.0000000133514319600180897396058e-10)\n        {\n            _7808 = perp * inversesqrt(_7805);\n        }\n        else\n        {\n            _7808 = _7767;\n        }\n        perp = _7808;\n        up = _7808 * _7769;\n    }\n    float _7829 = max(_7775, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7839 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7839;\n    vec3 param_10 = n;\n    vec3 param_11 = _7734;\n    vec3 param_12 = _7839;\n    vec3 param_13 = n;\n    vec3 param_14 = _7759 * (_7761 * _7756);\n    vec3 param_15 = _7839;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7870 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7870;\n    vec2 param_21 = _7870 + vec2(64.0, 0.0);\n    vec4 _7880 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7729;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7892 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7892.x) + (((f0 * _7880.x) + ((vec3(f90) - f0) * _7880.y)) * _7892.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7734, _7734)) + _7829) / _7829) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5660 = 1.0 / alpha;\n    return ((2.0 + _5660) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5660)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5695 = max(dot(L.nc, l), 0.0);\n    float _5701 = max(dot(L.nc, h), 0.0);\n    float _5710 = ((_5701 * _5701) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5710) * _5710)) * (0.5 / max(mix((2.0 * _5695) * L.coat_ndv, _5695 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5695)) * _5695;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7929;\n    if (L.sheen_on)\n    {\n        _7929 = L.sheen_scale;\n    }\n    else\n    {\n        _7929 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7929);\n    vec3 _7942 = normalize(l + v);\n    int param = li;\n    vec3 _7953 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7962 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7942), 0.0);\n        float param_3 = _7962;\n        float param_4 = ndv;\n        result += ((L.sheen * _7953) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7962)) * _7962) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7942;\n        float param_8 = max(dot(v, _7942), 0.0);\n        result += (_7953 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5563 = tdh / at;\n    float _5567 = bdh / ab;\n    float _5579 = ((_5563 * _5563) + (_5567 * _5567)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5579) * _5579);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5763 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5767 = max(_5763 * 0.25, 1.0);\n    float _5789 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5793 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5789) * pow(sqrt(max(1.0 - (_5789 * _5789), 0.0)), _5763)) * (_5763 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5793) * pow(sqrt(max(1.0 - (_5793 * _5793), 0.0)), _5767)) * (_5767 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5840 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5853 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5919 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5919) * _5919);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5853 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5840);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5853;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5853 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5840, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5840));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4825 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4828 = _4825.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4828 * _4828, exp2((-9.27999973297119140625) * ndv)) * _4828) + _4825.y)) + _4825.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4268 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4275 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4282 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4288 = dot(bx.xyz, d);\n    float _4292 = dot(by.xyz, d);\n    float _4296 = dot(bz.xyz, d);\n    float _4302;\n    if (_4288 > 9.9999999747524270787835121154785e-07)\n    {\n        _4302 = (1.0 - _4268) / _4288;\n    }\n    else\n    {\n        float _4316;\n        if (_4288 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4316 = ((-1.0) - _4268) / _4288;\n        }\n        else\n        {\n            _4316 = 1000000015047466219876688855040.0;\n        }\n        _4302 = _4316;\n    }\n    float tx = _4302;\n    float _4333;\n    if (_4292 > 9.9999999747524270787835121154785e-07)\n    {\n        _4333 = (1.0 - _4275) / _4292;\n    }\n    else\n    {\n        float _4346;\n        if (_4292 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4346 = ((-1.0) - _4275) / _4292;\n        }\n        else\n        {\n            _4346 = 1000000015047466219876688855040.0;\n        }\n        _4333 = _4346;\n    }\n    float ty = _4333;\n    float _4362;\n    if (_4296 > 9.9999999747524270787835121154785e-07)\n    {\n        _4362 = (1.0 - _4282) / _4296;\n    }\n    else\n    {\n        float _4375;\n        if (_4296 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4375 = ((-1.0) - _4282) / _4296;\n        }\n        else\n        {\n            _4375 = 1000000015047466219876688855040.0;\n        }\n        _4362 = _4375;\n    }\n    float _4387 = tx;\n    float _4390 = (_4387 > 0.0) ? _4387 : 1000000015047466219876688855040.0;\n    tx = _4390;\n    float _4391 = ty;\n    float _4394 = (_4391 > 0.0) ? _4391 : 1000000015047466219876688855040.0;\n    ty = _4394;\n    float _4404 = min(_4390, min(_4394, (_4362 > 0.0) ? _4362 : 1000000015047466219876688855040.0));\n    if (_4404 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4420 = (fa_world_pos + (d * _4404)) - posw.xyz;\n    vec3 _4425;\n    if (dot(_4420, _4420) > 1.0000000133514319600180897396058e-10)\n    {\n        _4425 = normalize(_4420);\n    }\n    else\n    {\n        _4425 = d;\n    }\n    return _4425;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4100;\n    if (lv == 0)\n    {\n        _4100 = 0.0;\n    }\n    else\n    {\n        _4100 = res + 2.0;\n    }\n    float _4110;\n    if (lv == 0)\n    {\n        _4110 = 0.0;\n    }\n    else\n    {\n        _4110 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4100, _4110)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4156;\n    if (res > 64.5)\n    {\n        _4156 = 5.0;\n    }\n    else\n    {\n        _4156 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4171 = clamp(rough, 0.0, 1.0) * (_4156 - 1.0);\n    int _4178 = int(min(floor(_4171), _4156 - 2.0));\n    float _4183 = _4171 - float(_4178);\n    vec3 param = d;\n    vec2 _4187 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4178;\n    vec2 param_4 = _4187;\n    vec3 _4197 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4183 < 0.00200000009499490261077880859375)\n    {\n        return _4197;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4178 + 1;\n    vec2 param_8 = _4187;\n    return mix(_4197, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4183));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4443 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4447 = _4443 > 0.0005000000237487256526947021484375;\n    bool _4454;\n    if (_4447)\n    {\n        _4454 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4454 = _4447;\n    }\n    if (_4454)\n    {\n        float _4460 = rough * rough;\n        float _4491 = 0.60000002384185791015625 * _4460;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4460)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4491, 0.0500000007450580596923828125 + _4491, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4460 * 0.60000002384185791015625)) * _4443;\n    }\n    vec4 _4555;\n    vec4 _4576;\n    vec4 _4590;\n    vec4 _4604;\n    vec4 _4618;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4443;\n        bool _4545;\n        if (_4447)\n        {\n            _4545 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4545 = _4447;\n        }\n        bool run = _4545;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4555 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4555 = fa_mesh_fs_params[47];\n            }\n            origin = _4555.xy;\n            res = _4555.z;\n            wgt = _4555.w;\n            run = _4555.w > 0.0;\n            if (t == 1)\n            {\n                _4576 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4576 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4590 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4590 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4604 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4604 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4618 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4618 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4576;\n                vec4 param_2 = _4590;\n                vec4 param_3 = _4604;\n                vec4 param_4 = _4618;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5383 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5383, _5383) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5383), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5411;\n            if (L.aniso >= 0.0)\n            {\n                _5411 = L.b;\n            }\n            else\n            {\n                _5411 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5411, v), _5411), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5442 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5442.x) + (vec3(L.f90) * _5442.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5512 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5512.x) + _5512.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6362 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6366 = fa_xm_origin(param_1);\n    vec2 _6372 = (uv * _6362) - vec2(0.5);\n    vec2 _6375 = fract(_6372);\n    vec2 _6378 = floor(_6372);\n    vec2 param_2 = _6362;\n    vec2 param_3 = _6366;\n    vec2 param_4 = _6378;\n    vec2 param_5 = _6362;\n    vec2 param_6 = _6366;\n    vec2 param_7 = _6378 + vec2(1.0, 0.0);\n    vec2 param_8 = _6362;\n    vec2 param_9 = _6366;\n    vec2 param_10 = _6378 + vec2(0.0, 1.0);\n    vec2 param_11 = _6362;\n    vec2 param_12 = _6366;\n    vec2 param_13 = _6378 + vec2(1.0);\n    vec3 _6420 = vec3(_6375.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6420), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6420), vec3(_6375.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6439 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6443 = clamp(lod, 0.0, _6439);\n    int _6447 = int(floor(_6443));\n    int param = _6447;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6457 = float(_6447);\n    float _6458 = _6443 - _6457;\n    bool _6460 = _6458 > 0.001000000047497451305389404296875;\n    bool _6467;\n    if (_6460)\n    {\n        _6467 = _6457 < _6439;\n    }\n    else\n    {\n        _6467 = _6460;\n    }\n    if (_6467)\n    {\n        int param_2 = _6447 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6458));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6493 = fa_env_brdf(param, param_1);\n    vec3 _6517 = ((vec3(1.0) - clamp((f0 * _6493.x) + (vec3(f90) * _6493.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6517;\n    float _6523 = max(s.thickness, 0.0);\n    bool _6528 = _6523 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6528)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6523);\n    }\n    bool _6553 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6559;\n    if (_6553)\n    {\n        _6559 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6559 = _6553;\n    }\n    bool _6566;\n    if (!_6559)\n    {\n        _6566 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6566 = _6559;\n    }\n    if (_6566)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6581 = vec4(fa_world_pos, 1.0);\n    float _6586 = dot(fa_mesh_fs_params[28], _6581);\n    vec2 uv0 = vec2(0.5);\n    if (_6586 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6604 = vec2(dot(fa_mesh_fs_params[26], _6581), dot(fa_mesh_fs_params[27], _6581)) / vec2(_6586);\n        float _6612;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6612 = (_6604.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6612 = 0.5 - (_6604.y * 0.5);\n        }\n        uv0 = vec2((_6604.x * 0.5) + 0.5, _6612);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6633 = fa_xm_size(param_2);\n        vec2 _6641 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6633);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6641), 0).w > 0.5)\n        {\n            int _6661 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6684 = abs(dx) > _6661;\n                    bool _6692;\n                    if (!_6684)\n                    {\n                        _6692 = abs(dy) > _6661;\n                    }\n                    else\n                    {\n                        _6692 = _6684;\n                    }\n                    if (_6692)\n                    {\n                        continue;\n                    }\n                    vec4 _6713 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6641 + vec2(float(dx), float(dy)), vec2(0.0), _6633 - vec2(1.0))), 0);\n                    if (_6713.w > 0.5)\n                    {\n                        acc += _6713.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6517 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6528)\n    {\n        vec4 _6761 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6523), 1.0);\n        float _6766 = dot(fa_mesh_fs_params[28], _6761);\n        uv = vec2(0.5);\n        if (_6766 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6783 = vec2(dot(fa_mesh_fs_params[26], _6761), dot(fa_mesh_fs_params[27], _6761)) / vec2(_6766);\n            float _6791;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6791 = (_6783.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6791 = 0.5 - (_6783.y * 0.5);\n            }\n            uv = vec2((_6783.x * 0.5) + 0.5, _6791);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3297 = int(fa_shadows[25].x + 0.5);\n    float _3307 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _3312 = _3297 > 0;\n    bool _3321;\n    if (_3312)\n    {\n        int param = _3297 - 1;\n        _3321 = _3307 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3321 = _3312;\n    }\n    if (_3321)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3327 = _3297 > 1;\n        bool _3334;\n        if (_3327)\n        {\n            _3334 = _3307 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3334 = _3327;\n        }\n        if (_3334)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3340 = _3297 > 2;\n        bool _3347;\n        if (_3340)\n        {\n            _3347 = _3307 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3347 = _3340;\n        }\n        if (_3347)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3353 = _3297 > 3;\n        bool _3360;\n        if (_3353)\n        {\n            _3360 = _3307 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3360 = _3353;\n        }\n        if (_3360)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8114 = ivec2(frag) & ivec2(3);\n    int _8117 = _8114.x;\n    int _8120 = _8114.y;\n    int _8121 = _8120 & 1;\n    int _8134 = _8120 >> 1;\n    return (float((4 * ((2 * ((_8117 & 1) ^ _8121)) + _8121)) + ((2 * ((_8117 >> 1) ^ _8134)) + _8134)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8157 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8157)\n    {\n        vec3 param = c;\n        vec3 _8162 = fa_linear_to_srgb(param);\n        c = _8162;\n    }\n    float _8167 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8172;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8172 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8172 = 0.5;\n    }\n    c = floor((c * _8167) + vec3(_8172)) / vec3(_8167);\n    if (_8157)\n    {\n        vec3 param_2 = c;\n        vec3 _8198 = fa_srgb_to_linear(param_2);\n        c = _8198;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10029 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10029 = -_10029;\n    }\n    vec2 param = fa_uv;\n    vec2 _9311 = fa_retro_uv(param);\n    vec3 _9321 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n    Surface _9329 = fa_standard_surface(param_2);\n    vec3 _10060 = _9329.albedo;\n    float _10061 = _9329.alpha;\n    vec3 _10062 = _9329.normal;\n    float _10063 = _9329.metallic;\n    float _10064 = _9329.roughness;\n    float _10065 = _9329.occlusion;\n    vec3 _10066 = _9329.emission;\n    float _10067 = _9329.clearcoat;\n    float _10068 = _9329.clearcoat_roughness;\n    vec3 _10069 = _9329.sheen_color;\n    float _10070 = _9329.sheen_roughness;\n    float _10071 = _9329.anisotropy;\n    float _10072 = _9329.anisotropy_rotation;\n    float _10073 = _9329.specular;\n    float _10074 = _9329.ior;\n    vec3 _10075 = _9329.specular_color;\n    float _10076 = _9329.transmission;\n    float _10077 = _9329.thickness;\n    vec3 _10078 = _9329.attenuation_color;\n    float _10079 = _9329.attenuation_distance;\n    float _10080 = _9329.hair;\n    float _10081 = _9329.hair_shift;\n    float _10082 = _9329.hair_secondary_shift;\n    vec3 _10083 = _9329.hair_secondary_color;\n    float _10084 = _9329.hair_wrap;\n    vec2 _10085 = _9329.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n    Surface param_4 = _9329;\n    surface(param_3, param_4);\n    _10060 = param_4.albedo;\n    _10061 = param_4.alpha;\n    _10062 = param_4.normal;\n    _10063 = param_4.metallic;\n    _10064 = param_4.roughness;\n    _10065 = param_4.occlusion;\n    _10066 = param_4.emission;\n    _10067 = param_4.clearcoat;\n    _10068 = param_4.clearcoat_roughness;\n    _10069 = param_4.sheen_color;\n    _10070 = param_4.sheen_roughness;\n    _10071 = param_4.anisotropy;\n    _10072 = param_4.anisotropy_rotation;\n    _10073 = param_4.specular;\n    _10074 = param_4.ior;\n    _10075 = param_4.specular_color;\n    _10076 = param_4.transmission;\n    _10077 = param_4.thickness;\n    _10078 = param_4.attenuation_color;\n    _10079 = param_4.attenuation_distance;\n    _10080 = param_4.hair;\n    _10081 = param_4.hair_shift;\n    _10082 = param_4.hair_secondary_shift;\n    _10083 = param_4.hair_secondary_color;\n    _10084 = param_4.hair_wrap;\n    _10085 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10029;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10060 = param_7;\n    _10062 = param_8;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10060;\n    }\n    else\n    {\n        vec3 _9369 = normalize(_10062);\n        float _9376 = clamp(_10063, 0.0, 1.0);\n        float _9380 = clamp(_10064, 0.0500000007450580596923828125, 1.0);\n        float _9384 = _9380 * _9380;\n        float _9388 = _9384 * _9384;\n        float _9393 = max(dot(_9369, _9321), 9.9999997473787516355514526367188e-05);\n        float _9399 = 1.0 - _9376;\n        float _9400 = clamp(_10076, 0.0, 1.0) * _9399;\n        vec3 _9409 = (_10060 * _9399) * (1.0 - _9400);\n        vec3 _9416 = mix(vec3(0.039999999105930328369140625), _10060, vec3(_9376));\n        vec3 f0 = _9416;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n        Surface param_10 = Surface(_10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073, _10074, _10075, _10076, _10077, _10078, _10079, _10080, _10081, _10082, _10083, _10084, _10085);\n        vec3 param_11 = _9369;\n        vec3 param_12 = _9321;\n        float param_13 = _9376;\n        float param_14 = _9380;\n        vec3 param_15 = _9416;\n        FaLayers _9432 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9369;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9409) * _10065;\n        if (_9432.on)\n        {\n            lit *= _9432.base_scale;\n        }\n        int _9454 = fa_cl_ndir + fa_cl_local;\n        float _9519;\n        for (int ln = 0; ln < _9454; ln++)\n        {\n            int param_17 = ln;\n            int _9467 = fa_cl_light(param_17);\n            int param_18 = _9467;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9467;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10029;\n            LightSample _9483 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9491 = max(dot(_9369, _9483.direction), 0.0);\n            float _9497 = _9483.attenuation * _9483.shadow;\n            vec3 _9502 = normalize(_9483.direction + _9321);\n            float _9507 = max(dot(_9369, _9502), 0.0);\n            float _9512 = max(dot(_9321, _9502), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9432.on)\n                {\n                    _9519 = _9432.f90;\n                }\n                else\n                {\n                    _9519 = 1.0;\n                }\n                int param_22 = _9467;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9369;\n                vec3 param_25 = _9321;\n                vec3 param_26 = _9409;\n                vec3 param_27 = f0;\n                float param_28 = _9519;\n                float param_29 = _9380;\n                float param_30 = _9393;\n                float param_31 = _9497;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9432.on)\n                {\n                    FaLayers param_32 = _9432;\n                    vec3 param_33 = area;\n                    int param_34 = _9467;\n                    vec3 param_35 = _9369;\n                    vec3 param_36 = _9321;\n                    vec3 param_37 = _9483.direction;\n                    float param_38 = _9393;\n                    float param_39 = _9497;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9432.on)\n                {\n                    FaLayers param_40 = _9432;\n                    vec3 param_41 = _9409;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9369;\n                    vec3 param_44 = _9321;\n                    vec3 param_45 = _9483.direction;\n                    vec3 param_46 = _9502;\n                    float param_47 = _9491;\n                    float param_48 = _9393;\n                    float param_49 = _9507;\n                    float param_50 = _9512;\n                    float param_51 = _9384;\n                    float param_52 = _9388;\n                    int param_53 = _9467;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9497));\n                }\n                else\n                {\n                    float _9621 = ((_9507 * _9507) * (_9388 - 1.0)) + 1.0;\n                    int param_54 = _9467;\n                    lit += (((_9409 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9512, 5.0))) * (((_9388 / ((3.1415927410125732421875 * _9621) * _9621)) * (0.5 / max(mix((2.0 * _9491) * _9393, _9491 + _9393, _9384), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9491))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9491 * _9497));\n                }\n            }\n        }\n        FaLayers param_55 = _9432;\n        vec3 param_56 = _9369;\n        vec3 param_57 = _9321;\n        vec3 param_58 = f0;\n        float param_59 = _9380;\n        float param_60 = _10065;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9400 > 0.0)\n        {\n            float _9700;\n            if (_9432.on)\n            {\n                _9700 = _9432.f90;\n            }\n            else\n            {\n                _9700 = 1.0;\n            }\n            float _9708;\n            if (_9432.on)\n            {\n                _9708 = _9432.base_scale;\n            }\n            else\n            {\n                _9708 = 1.0;\n            }\n            Surface param_61 = Surface(_10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073, _10074, _10075, _10076, _10077, _10078, _10079, _10080, _10081, _10082, _10083, _10084, _10085);\n            vec3 param_62 = _9369;\n            vec3 param_63 = _9321;\n            float param_64 = _9380;\n            vec3 param_65 = f0;\n            float param_66 = _9700;\n            float param_67 = _9708;\n            float param_68 = _9400;\n            float param_69 = fa_tr_blend;\n            vec3 _9732 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9732;\n        }\n        result = lit;\n    }\n    vec3 _9739 = result;\n    vec3 _9740 = _9739 + _10066;\n    result = _9740;\n    vec3 param_70 = _9740;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9749 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9756;\n    if (!_9749)\n    {\n        _9756 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9756 = _9749;\n    }\n    if (_9756)\n    {\n        vec3 _9765 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9771 = dot(_9765, fa_mesh_fs_params[9].xyz);\n        bool _9775 = fa_mesh_fs_params[9].w > 0.5;\n        float _9776;\n        if (_9775)\n        {\n            _9776 = _9771;\n        }\n        else\n        {\n            _9776 = length(_9765);\n        }\n        float _9788 = _9776 - fa_mesh_fs_params[8].x;\n        if (_9788 > 0.0)\n        {\n            float _9797 = fa_mesh_fs_params[7].w * _9788;\n            float tau = _9797 * _9797;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9813;\n                if (_9775)\n                {\n                    _9813 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9771);\n                }\n                else\n                {\n                    _9813 = fa_mesh_fs_params[0].y;\n                }\n                float _9834 = mix(_9813, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9776, 0.0, 1.0));\n                float _9838 = fa_world_pos.y - _9834;\n                float _9843 = _9834 - fa_mesh_fs_params[8].z;\n                float _9848 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9851 = _9843 <= 0.0;\n                bool _9852 = !_9851;\n                bool _9858;\n                if (_9852)\n                {\n                    _9858 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9858 = _9851;\n                }\n                float _9859;\n                if (_9858)\n                {\n                    _9859 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9859 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9843, 80.0));\n                }\n                bool _9886;\n                if (_9852)\n                {\n                    _9886 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9886 = _9851;\n                }\n                float _9887;\n                if (_9886)\n                {\n                    _9887 = fa_mesh_fs_params[8].y * _9843;\n                }\n                else\n                {\n                    _9887 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9843, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9912 = _9848 <= 0.0;\n                bool _9919;\n                if (!_9912)\n                {\n                    _9919 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9919 = _9912;\n                }\n                float _9920;\n                if (_9919)\n                {\n                    _9920 = fa_mesh_fs_params[8].y * _9848;\n                }\n                else\n                {\n                    _9920 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9848, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9947;\n                if (abs(_9838) < 0.001000000047497451305389404296875)\n                {\n                    _9947 = _9859;\n                }\n                else\n                {\n                    _9947 = (_9920 - _9887) / _9838;\n                }\n                tau += (_9788 * max(_9947, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9776 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10000 = 1.0 - fa_tr_blend;\n        result /= vec3(_10000);\n        _10061 *= _10000;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _10017 = fa_retro_depth(param_72);\n        result = _10017;\n    }\n    fa_frag_color = vec4(result, _10061);\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_84",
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
            "inst_name": "_303",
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
            "inst_name": "_676",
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
            "inst_name": "_2338",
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
            "inst_name": "_8030",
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
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _277 = int(fa_skin[0].x);\n    if (_277 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _312 = _277 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _312;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _312 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _312 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _182 = cross(model[1].xyz, model[2].xyz);\n    float _186 = (dot(model[0].xyz, _182) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_182 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _186, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _186), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _78 = fa_mesh_vs_params[11].x > 0.0;\n    bool _86;\n    if (_78)\n    {\n        _86 = p.w > 0.0;\n    }\n    else\n    {\n        _86 = _78;\n    }\n    if (_86)\n    {\n        vec2 _100 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _101 = p;\n        float _104 = p.w;\n        float _115 = p.w;\n        vec2 _116 = (floor(((_101.xy / vec2(_104)) * _100) + vec2(0.5)) / _100) * _115;\n        p.x = _116.x;\n        p.y = _116.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _128;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _128 = uv * p.w;\n    }\n    else\n    {\n        _128 = uv;\n    }\n    return _128;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _406 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _545 = _406.uv;\n    VertexData param_6 = _406;\n    vertex(param_6);\n    _545 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _439 = fa_retro_snap(param_7);\n    vec2 param_8 = _545;\n    vec4 param_9 = _439;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _439;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4936[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8098;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8098 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8098 = uv;\n    }\n    return _8098;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1614 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1621;\n    if (!_1614)\n    {\n        _1621 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1621 = _1614;\n    }\n    bool _1629;\n    if (!_1621)\n    {\n        _1629 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1629 = _1621;\n    }\n    bool _1636;\n    if (!_1629)\n    {\n        _1636 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1636 = _1629;\n    }\n    bool _1643;\n    if (!_1636)\n    {\n        _1643 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1643 = _1636;\n    }\n    if (_1643)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1653 = vec4(world_pos, 1.0);\n    float _1659 = dot(fa_mesh_fs_params[16], _1653);\n    if (!(_1659 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1681 = vec2(dot(fa_mesh_fs_params[14], _1653), dot(fa_mesh_fs_params[15], _1653)) / vec2(_1659);\n    int _1685 = int(fa_mesh_fs_params[18].x);\n    int _1689 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1689) + clamp(int(floor(((_1681.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1689 - 1)) * _1685)) + clamp(int(floor(((_1681.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1685 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1765 = fa_cluster_texel(param);\n    return ivec2(int(_1765.x), int(_1765.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6865 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6868 = fwidth(_6865);\n    bool _6871 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6878;\n    if (!_6871)\n    {\n        _6878 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6878 = _6871;\n    }\n    if (_6878)\n    {\n        fa_rt_slope = min(1.5 * _6868, 0.100000001490116119384765625 * _6865);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6894 = fa_cluster_lookup(param);\n    fa_cl_slot = _6894.x;\n    fa_cl_local = _6894.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8082 = fa_linear_to_srgb(param);\n        c = _8082;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8090 = fa_srgb_to_linear(param_1);\n            c = _8090;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _559;\n    if (i.front_facing)\n    {\n        _559 = i.world_normal;\n    }\n    else\n    {\n        _559 = -i.world_normal;\n    }\n    vec3 _583 = normalize(i.world_tangent.xyz - (_559 * dot(_559, i.world_tangent.xyz)));\n    vec3 _610 = normalize(((_583 * m.x) + ((cross(_559, _583) * i.world_tangent.w) * m.y)) + (_559 * m.z));\n    vec3 _613;\n    if (i.front_facing)\n    {\n        _613 = _610;\n    }\n    else\n    {\n        _613 = -_610;\n    }\n    return _613;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8230 = fa_tex_fix(param_2, param_3);\n    vec4 _10748 = base_t;\n    _10748.x = _8230.x;\n    _10748.y = _8230.y;\n    _10748.z = _8230.z;\n    base_t = _10748;\n    vec4 _8244 = (_10748 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10475 = i.world_normal;\n    vec2 _10498 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8279 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8279 * 2.0) - vec3(1.0);\n        bool _8286 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8293;\n        if (_8286)\n        {\n            _8293 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8293 = _8286;\n        }\n        if (_8293)\n        {\n            _10498 = m.xy;\n        }\n        else\n        {\n            vec3 _8302 = m;\n            vec2 _8304 = _8302.xy * fa_mesh_fs_params[6].x;\n            vec3 _10756 = _8302;\n            _10756.x = _8304.x;\n            _10756.y = _8304.y;\n            m = _10756;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10756;\n            _10475 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8334 = fa_tex_fix(param_12, param_13);\n    vec4 _10759 = mrt;\n    _10759.x = _8334.x;\n    _10759.y = _8334.y;\n    _10759.z = _8334.z;\n    mrt = _10759;\n    vec4 _8364 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8364.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8375 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8407 = fa_tex_fix(param_20, param_21);\n    float _10480 = fa_mesh_fs_params[20].x;\n    float _10481 = fa_mesh_fs_params[20].y;\n    float _10484 = fa_mesh_fs_params[20].z;\n    float _10483 = fa_mesh_fs_params[21].w;\n    float _10486 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10480 *= _8375.y;\n            _10481 *= _8375.z;\n            _10483 *= _8364.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10484 *= mrt.x;\n            _10486 *= mrt.w;\n        }\n    }\n    return Surface(_8244.xyz, _8244.w, _10475, clamp(fa_mesh_fs_params[5].x * _8334.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8334.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8375.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8407), _10480, _10481, fa_mesh_fs_params[21].xyz, _10483, _10484, fa_mesh_fs_params[20].w, _10486, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10498);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1845 = rect.zw - rect.xy;\n    vec2 _1849 = _1845 * atlas;\n    vec2 _1853 = ddx * _1849;\n    vec2 _1857 = ddy * _1849;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1845), clamp(0.5 * log2(max(max(dot(_1853, _1853), dot(_1857, _1857)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1890 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1897;\n    if (!_1890)\n    {\n        _1897 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1897 = _1890;\n    }\n    if (_1897)\n    {\n        return;\n    }\n    vec3 _1903 = dFdx(world_pos);\n    vec3 _1906 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1910 = fa_cluster_texel(param);\n    int _1914 = int(_1910.w);\n    if (_1914 < 1)\n    {\n        return;\n    }\n    int _1924 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1924;\n    vec4 _1928 = fa_light_texel(param_1);\n    vec2 _1931 = _1928.yz;\n    int _1935 = int(_1928.w);\n    int param_2 = _1924 + 1;\n    vec4 _1940 = fa_light_texel(param_2);\n    float _1941 = _1940.x;\n    int _1947 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1951 = int(_1910.z);\n    vec3 _2216;\n    for (int k = 0; k < _1914; k++)\n    {\n        int _1964 = _1951 + k;\n        int param_3 = _1935 + (_1964 >> 2);\n        int _1981 = (_1924 + 2) + (int(fa_light_texel(param_3)[_1964 & 3]) * 7);\n        int param_4 = _1981 + 6;\n        vec4 _1986 = fa_light_texel(param_4);\n        if (((int(_1986.w + 0.5) >> _1947) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1981;\n        vec4 _2001 = fa_light_texel(param_5);\n        int param_6 = _1981 + 1;\n        vec4 _2006 = fa_light_texel(param_6);\n        int param_7 = _1981 + 2;\n        vec4 _2011 = fa_light_texel(param_7);\n        vec3 _2014 = _2001.xyz;\n        float _2019 = dot(_2014, world_pos) + _2001.w;\n        vec3 _2021 = _2006.xyz;\n        float _2026 = dot(_2021, world_pos) + _2006.w;\n        vec3 _2028 = _2011.xyz;\n        float _2033 = dot(_2028, world_pos) + _2011.w;\n        bool _2038 = abs(_2019) > 0.5;\n        bool _2046;\n        if (!_2038)\n        {\n            _2046 = abs(_2026) > 0.5;\n        }\n        else\n        {\n            _2046 = _2038;\n        }\n        bool _2054;\n        if (!_2046)\n        {\n            _2054 = abs(_2033) > 0.5;\n        }\n        else\n        {\n            _2054 = _2046;\n        }\n        if (_2054)\n        {\n            continue;\n        }\n        float _2069 = clamp(dot(geo_normal, normalize(_2028)) * _1986.z, 0.0, 1.0);\n        if (_2069 <= 0.0)\n        {\n            continue;\n        }\n        float _2089 = (clamp((0.5 - abs(_2033)) * 10.0, 0.0, 1.0) * _2069) * _1986.x;\n        vec2 _2097 = vec2(_2019 + 0.5, 0.5 - _2026);\n        vec2 _2107 = vec2(dot(_2014, _1903), dot(_2021, _1903));\n        vec2 _2117 = vec2(dot(_2014, _1906), dot(_2021, _1906));\n        int param_8 = _1981 + 5;\n        vec4 _2122 = fa_light_texel(param_8);\n        int param_9 = _1981 + 3;\n        vec4 _2127 = fa_light_texel(param_9);\n        int param_10 = _1981 + 4;\n        vec4 _2132 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2122.xyz;\n        bool _2142 = _2127.z > _2127.x;\n        if (_2142)\n        {\n            vec4 param_11 = _2127;\n            vec2 param_12 = _2097;\n            vec2 param_13 = _1931;\n            vec2 param_14 = _2107;\n            vec2 param_15 = _2117;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1941 > 0.5) && (_1941 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2168 = fa_dc_to_linear(param_16);\n                vec4 _10575 = tx;\n                _10575.x = _2168.x;\n                _10575.y = _2168.y;\n                _10575.z = _2168.z;\n                tx = _10575;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2089 * tex_a) * _2122.w, 0.0, 1.0)));\n        if (_2132.z > _2132.x)\n        {\n            vec4 param_17 = _2132;\n            vec2 param_18 = _2097;\n            vec2 param_19 = _1931;\n            vec2 param_20 = _2107;\n            vec2 param_21 = _2117;\n            vec4 _2212 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1941 > 1.5)\n            {\n                vec3 param_22 = _2212.xyz;\n                vec3 _2222 = fa_dc_to_srgb(param_22);\n                _2216 = _2222;\n            }\n            else\n            {\n                _2216 = _2212.xyz;\n            }\n            vec3 _2231 = (_2216 * 2.0) - vec3(1.0);\n            vec2 _2236 = _2231.xy * _1986.y;\n            vec3 _2258 = (normalize(_2014) * _2236.x) + (normalize(_2021) * _2236.y);\n            vec3 _2261 = normalize(normal);\n            normal = normalize(mix(_2261, normalize((_2261 * max(_2231.z, 0.0500000007450580596923828125)) + (_2258 - (_2261 * dot(_2261, _2258)))), vec3(clamp(_2089 * (_2142 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4861 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4869 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4872 = int(_4861);\n    int _4875 = int(_4869);\n    float _4885 = _4869 - float(_4875);\n    int _4940 = (_4872 * 9) + _4875;\n    int _4960 = ((_4872 + 1) * 9) + _4875;\n    return mix(mix(_4936[_4940], _4936[_4940 + 1], _4885), mix(_4936[_4960], _4936[_4960 + 1], _4885), _4861 - float(_4872));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10384 = false;\n    float _10385 = 1.0;\n    float _10386 = 1.0;\n    float _10387 = 1.0;\n    float _10388 = 0.0;\n    float _10389 = 0.0;\n    float _10390 = 0.0;\n    float _10391 = 0.0;\n    float _10393 = 1.0;\n    bool _10394 = false;\n    vec3 _10395 = vec3(0.0);\n    float _10396 = 1.0;\n    float _10397 = 1.0;\n    float _10398 = 1.0;\n    float _10399 = 0.0;\n    float _10400 = 0.0;\n    vec3 _10401 = vec3(1.0, 0.0, 0.0);\n    vec3 _10402 = vec3(0.0, 0.0, 1.0);\n    float _10403 = 1.0;\n    float _10404 = 1.0;\n    bool _10405 = false;\n    float _10406 = 0.0;\n    vec3 _10407 = vec3(1.0, 0.0, 0.0);\n    float _10408 = 0.0;\n    float _10409 = 0.0;\n    vec3 _10410 = vec3(1.0);\n    float _10411 = 0.0;\n    float _5020 = clamp(s.specular, 0.0, 1.0);\n    float _5024 = clamp(s.ior, 1.0, 3.0);\n    bool _5029 = (_5020 != 1.0) || (_5024 != 1.5);\n    bool _5038;\n    if (!_5029)\n    {\n        _5038 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5038 = _5029;\n    }\n    if (_5038)\n    {\n        float _5046 = (_5024 - 1.0) / (_5024 + 1.0);\n        f0 = mix(min(vec3(_5046 * _5046) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5020, s.albedo, vec3(metallic));\n        _10385 = mix(_5020, 1.0, metallic);\n        _10384 = true;\n    }\n    float _5073 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5073 > 0.0)\n    {\n        float _5081 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10388 = _5073;\n        _10389 = _5081;\n        float _5088 = _5081 * _5081;\n        _10390 = _5088;\n        _10391 = _5088 * _5088;\n        float _5100 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10393 = _5100;\n        _10386 = 1.0 - (_5073 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5100, 0.0, 1.0), 5.0))));\n        _10384 = true;\n    }\n    vec3 _5119 = max(s.sheen_color, vec3(0.0));\n    float _5128 = max(_5119.x, max(_5119.y, _5119.z));\n    if (_5128 > 0.0)\n    {\n        float _5136 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10394 = true;\n        _10395 = _5119;\n        _10396 = _5136;\n        _10397 = _5136 * _5136;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5136;\n        float _5153 = fa_sheen_albedo(param, param_1);\n        _10399 = _5153;\n        _10398 = 1.0 - min(_5128 * _5153, 1.0);\n        _10384 = true;\n    }\n    _10387 = _10386 * _10398;\n    float _5172 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5172 != 0.0)\n    {\n        vec3 _5187 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5187;\n        if (dot(_5187, _5187) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5199 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5199.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5199.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5199.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5203 = t;\n        vec3 _5204 = normalize(_5203);\n        t = _5204;\n        vec3 _5229 = normalize((_5204 * cos(s.anisotropy_rotation)) + ((cross(n, _5204) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10401 = _5229;\n        _10402 = cross(n, _5229);\n        float _5239 = roughness * roughness;\n        float _5245 = mix(_5239, 1.0, _5172 * _5172);\n        bool _5247 = _5172 > 0.0;\n        _10403 = _5247 ? _5245 : _5239;\n        _10404 = _5247 ? _5239 : _5245;\n        _10400 = _5172;\n        _10384 = true;\n    }\n    float _5264 = clamp(s.hair, 0.0, 1.0);\n    if (_5264 > 0.0)\n    {\n        vec3 _5279 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5279;\n        if (dot(_5279, _5279) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5290 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5290.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5290.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5290.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5294 = t_1;\n        vec3 _5295 = normalize(_5294);\n        t_1 = _5295;\n        vec3 _5304 = cross(n, _5295) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10407 = normalize((t_1 * s.hair_flow.x) + (_5304 * s.hair_flow.y));\n        }\n        else\n        {\n            _10407 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5304 * sin(s.anisotropy_rotation)));\n        }\n        _10405 = true;\n        _10406 = _5264;\n        _10408 = clamp(s.hair_shift, -1.0, 1.0);\n        _10409 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10410 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10411 = clamp(s.hair_wrap, 0.0, 1.0) * _5264;\n        _10384 = true;\n    }\n    return FaLayers(_10384, _10385, _10386, _10387, _10388, _10389, _10390, _10391, i.world_normal, _10393, _10394, _10395, _10396, _10397, _10398, _10399, _10400, _10401, _10402, _10403, _10404, _10405, _10406, _10407, _10408, _10409, _10410, _10411);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4028 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4028;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4674 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4679 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4674 > 0.0005000000237487256526947021484375)\n    {\n        if (_4679)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4674;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4674;\n        }\n    }\n    bool _4730 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4730)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4761 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4761)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4679 || _4730) || _4761)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4048 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4051 = _4048.x;\n    float _4053 = _4048.z;\n    vec2 e = vec2(_4051, _4053);\n    if (_4048.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4053)) * ((_4051 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4051)) * ((_4053 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8530 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8535 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8540 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8545 = fa_light_texel(param_3);\n    bool _8548 = _8545.z < 0.5;\n    bool _8556;\n    if (!_8548)\n    {\n        _8556 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8556 = _8548;\n    }\n    if (_8556)\n    {\n        return vec3(0.0);\n    }\n    float _8563 = max(_8530.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8566 = _8535.xyz;\n    vec3 _8570 = _8530.xyz;\n    vec3 _8574 = (fa_world_pos - _8570) / vec3(_8563);\n    vec3 _8583 = min(_8574 + vec3(0.5), (_8566 - vec3(0.5)) - _8574);\n    float _8592 = min(_8583.x, min(_8583.y, _8583.z));\n    if (!(_8592 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8607 = _8566 - vec3(1.0);\n    vec3 _8608 = clamp(_8574, vec3(0.0), _8607);\n    vec3 _8616 = min(floor(_8608), max(_8566 - vec3(2.0), vec3(0.0)));\n    vec3 _8620 = _8608 - _8616;\n    vec3 _8631 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8563));\n    int _8636 = int(_8540.y + 0.5);\n    float _8641 = 0.3257350027561187744140625 * n.y;\n    float _8645 = 0.3257350027561187744140625 * n.z;\n    float _8649 = 0.3257350027561187744140625 * n.x;\n    float _8656 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8663 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8672 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8679 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8692 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8699 = 8 + int(_8545.w);\n    float _8726;\n    float _8739;\n    float _8753;\n    for (int k = 0; k < _8699; k++)\n    {\n        float _8712 = float(k & 1);\n        float _8716 = float((k >> 1) & 1);\n        float _8720 = float((k >> 2) & 1);\n        if (_8712 > 0.5)\n        {\n            _8726 = _8620.x;\n        }\n        else\n        {\n            _8726 = 1.0 - _8620.x;\n        }\n        if (_8716 > 0.5)\n        {\n            _8739 = _8620.y;\n        }\n        else\n        {\n            _8739 = 1.0 - _8620.y;\n        }\n        if (_8720 > 0.5)\n        {\n            _8753 = _8620.z;\n        }\n        else\n        {\n            _8753 = 1.0 - _8620.z;\n        }\n        float _8763 = (_8726 * _8739) * _8753;\n        if (!(_8763 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8776 = min(_8616 + vec3(_8712, _8716, _8720), _8607);\n        int _8796 = int(((_8540.x + _8776.x) + (_8535.x * (_8776.y + (_8535.y * _8776.z)))) + 0.5);\n        vec2 _8811 = vec2(float(_8796 % _8636) * 10.0, 1024.0 + (float(_8796 / _8636) * 11.0));\n        vec2 param_4 = _8811 + vec2(9.5, 10.5);\n        vec4 _8819 = fa_gi_fetch(param_4);\n        bool _8822 = _8819.y < 0.5;\n        bool _8831;\n        if (!_8822)\n        {\n            _8831 = _8819.x > _8545.y;\n        }\n        else\n        {\n            _8831 = _8822;\n        }\n        if (_8831)\n        {\n            continue;\n        }\n        vec3 _8843 = _8631 - (_8570 + (_8776 * _8563));\n        float _8846 = length(_8843);\n        vec3 _8852 = _8843 / vec3(max(_8846, 9.9999997473787516355514526367188e-05));\n        float _8862 = max(9.9999997473787516355514526367188e-05, (dot(-_8852, n) + 1.0) * 0.5);\n        float w = _8763 * (_8862 * _8862);\n        vec3 param_5 = _8852;\n        vec2 param_6 = (_8811 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8881 = fa_gi_fetch(param_6);\n        float _8888 = _8846 / max(_8540.z, 9.9999997473787516355514526367188e-05);\n        float _8891 = _8881.x;\n        if (_8888 > _8891)\n        {\n            float _8904 = max(_8881.y - (_8891 * _8891), 0.0);\n            float _8909 = _8888 - _8891;\n            float _8918 = _8904 / max(_8904 + (_8909 * _8909), 9.9999999600419720025001879548654e-13);\n            w *= ((_8918 * _8918) * _8918);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8811 + vec2(0.5, 10.5);\n        vec2 param_8 = _8811 + vec2(1.5, 10.5);\n        vec2 param_9 = _8811 + vec2(2.5, 10.5);\n        vec2 param_10 = _8811 + vec2(3.5, 10.5);\n        vec2 param_11 = _8811 + vec2(4.5, 10.5);\n        vec2 param_12 = _8811 + vec2(5.5, 10.5);\n        vec2 param_13 = _8811 + vec2(6.5, 10.5);\n        vec2 param_14 = _8811 + vec2(7.5, 10.5);\n        vec2 param_15 = _8811 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8641)) + (fa_gi_fetch(param_9).xyz * _8645)) + (fa_gi_fetch(param_10).xyz * _8649)) + (fa_gi_fetch(param_11).xyz * _8656)) + (fa_gi_fetch(param_12).xyz * _8663)) + (fa_gi_fetch(param_13).xyz * _8672)) + (fa_gi_fetch(param_14).xyz * _8679)) + (fa_gi_fetch(param_15).xyz * _8692)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8592 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9043;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9043 = _8545.x;\n    }\n    else\n    {\n        _9043 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8540.w * _9043);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9067 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9072 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9077 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9077) && (k < 8); k++)\n    {\n        int param = _9072 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9067;\n        vec3 _9102 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9107 = param_3 * left;\n        acc += (_9102 * _9107);\n        left -= _9107;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9136 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9136;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9178 = vec4(fa_world_pos, 1.0);\n        vec2 _9197 = vec2(dot(fa_mesh_fs_params[26], _9178), dot(fa_mesh_fs_params[27], _9178)) / vec2(max(dot(fa_mesh_fs_params[28], _9178), 9.9999997473787516355514526367188e-05));\n        float _9206;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9206 = (_9197.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9206 = 0.5 - (_9197.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9197.x * 0.5) + 0.5, _9206) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6835;\n    if (fa_lm.z > 0.5)\n    {\n        _6835 = 0.0;\n    }\n    else\n    {\n        _6835 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6846 = _6835 < 1.0;\n    bool _6852;\n    if (_6846)\n    {\n        int param = li;\n        _6852 = fa_light_baked(param);\n    }\n    else\n    {\n        _6852 = _6846;\n    }\n    return _6852 ? _6835 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _863 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _876 = (c - (ru * hx)) - p;\n        vec3 _882 = ru * (2.0 * hx);\n        float _888 = max(dot(_882, _882), 9.9999999392252902907785028219223e-09);\n        float _892 = dot(_876, _882);\n        float t = clamp((-_892) / _888, 0.0, 1.0);\n        if (_863)\n        {\n            float _907 = dot(r, _882);\n            float _913 = _888 - (_907 * _907);\n            if (abs(_913) > (9.9999997473787516355514526367188e-06 * _888))\n            {\n                t = clamp(((dot(r, _876) * _907) - _892) / _913, 0.0, 1.0);\n            }\n        }\n        return (p + _876) + (_882 * t);\n    }\n    vec3 q = p;\n    float _945 = dot(r, axis);\n    bool _953;\n    if (_863)\n    {\n        _953 = abs(_945) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _953 = _863;\n    }\n    if (_953)\n    {\n        float _963 = dot(c - p, axis) / _945;\n        if (_963 > 0.0)\n        {\n            q = p + (r * _963);\n        }\n    }\n    vec3 _976 = q - c;\n    vec2 xy = vec2(dot(_976, ru), dot(_976, uu));\n    if (shape > 0.5)\n    {\n        float _991 = length(xy);\n        if (_991 > hx)\n        {\n            xy *= (hx / _991);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _625 = abs(d);\n    float _627 = _625.x;\n    float _629 = _625.y;\n    bool _630 = _627 >= _629;\n    bool _638;\n    if (_630)\n    {\n        _638 = _627 >= _625.z;\n    }\n    else\n    {\n        _638 = _630;\n    }\n    int _639;\n    if (_638)\n    {\n        _639 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _653;\n        if (_629 >= _625.z)\n        {\n            _653 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _653 = (d.z > 0.0) ? 4 : 5;\n        }\n        _639 = _653;\n    }\n    return _639;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _783 = dot(d, right);\n    float _787 = dot(d, up);\n    float _798;\n    if (((_783 * _783) + (_787 * _787)) > 1.0000000133514319600180897396058e-10)\n    {\n        _798 = atan(_787, _783) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _798 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_798 - floor(_798)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1029 = fa_light_base(param);\n    bool _1033 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1029;\n    vec4 _1037 = fa_light_texel(param_1);\n    int param_2 = _1029 + 1;\n    vec4 _1042 = fa_light_texel(param_2);\n    float _1045 = _1042.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1057 = _1033 && (_1045 > 2.5);\n    fa_light_is_area = _1057;\n    bool _1059 = _1045 < 0.5;\n    vec3 l;\n    if (_1059)\n    {\n        l = normalize(_1037.xyz);\n        if (_1033)\n        {\n            int param_3 = _1029 + 6;\n            vec4 _1073 = fa_light_texel(param_3);\n            if (_1073.z > 0.5)\n            {\n                int param_4 = _1029 + 4;\n                vec4 _1083 = fa_light_texel(param_4);\n                int param_5 = _1029 + 5;\n                vec4 _1088 = fa_light_texel(param_5);\n                vec2 param_6 = _1073.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1083.xyz) * _1083.w, (-dot(world_pos, _1088.xyz)) * _1088.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1118 = _1037.xyz;\n        vec3 _1120 = _1118 - world_pos;\n        vec3 to_light = _1120;\n        float _1123 = length(_1120);\n        float reach = _1123;\n        bool front = true;\n        if (_1057)\n        {\n            int param_8 = _1029 + 7;\n            reach = max(_1123 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1029 + 4;\n            vec4 _1147 = fa_light_texel(param_9);\n            int param_10 = _1029 + 5;\n            vec4 _1152 = fa_light_texel(param_10);\n            int param_11 = _1029 + 6;\n            vec4 _1157 = fa_light_texel(param_11);\n            float _1158 = _1157.w;\n            int param_12 = _1029 + 2;\n            vec3 _1165 = normalize(fa_light_texel(param_12).xyz);\n            bool _1167 = _1158 > 1.5;\n            bool _1175;\n            if (!_1167)\n            {\n                _1175 = dot(_1165, to_light) < 0.0;\n            }\n            else\n            {\n                _1175 = _1167;\n            }\n            front = _1175;\n            vec3 r = vec3(0.0);\n            vec3 _1184 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1188 = dot(n, n) > 0.5;\n            bool _1196;\n            if (_1188)\n            {\n                _1196 = dot(_1184, _1184) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1196 = _1188;\n            }\n            if (_1196)\n            {\n                r = reflect(-normalize(_1184), normalize(n));\n            }\n            vec3 param_13 = _1118;\n            vec3 param_14 = _1165;\n            vec3 param_15 = _1147.xyz;\n            vec3 param_16 = _1152.xyz;\n            float param_17 = _1147.w;\n            float param_18 = _1152.w;\n            float param_19 = _1158;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1232 = length(to_light);\n        dist = _1232;\n        l = to_light / vec3(max(_1232, 9.9999997473787516355514526367188e-05));\n        float _1246 = reach / max(_1037.w, 0.001000000047497451305389404296875);\n        float _1252 = clamp(1.0 - (_1246 * _1246), 0.0, 1.0);\n        float _1254;\n        if (front)\n        {\n            _1254 = _1252 * _1252;\n        }\n        else\n        {\n            _1254 = 0.0;\n        }\n        atten = _1254;\n        bool _1265 = _1045 < 2.5;\n        if ((_1045 > 1.5) && _1265)\n        {\n            int param_22 = _1029 + 2;\n            vec4 _1273 = fa_light_texel(param_22);\n            float _1283 = _1273.w;\n            int param_23 = _1029 + 3;\n            vec4 _1288 = fa_light_texel(param_23);\n            float _1289 = _1288.x;\n            float cos_inner = _1289;\n            if (_1289 > 1.5)\n            {\n                cos_inner = mix(_1283, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1283, cos_inner, dot(-l, normalize(_1273.xyz)));\n        }\n        if (_1033 && (_1045 < 1.5))\n        {\n            int param_24 = _1029 + 6;\n            vec4 _1313 = fa_light_texel(param_24);\n            if (_1313.z > 0.5)\n            {\n                vec3 _1321 = -to_light;\n                int param_25 = _1029 + 4;\n                int param_26 = _1029 + 5;\n                vec3 _1335 = fa_light_texel(param_25).xyz;\n                vec3 _1339 = fa_light_texel(param_26).xyz;\n                vec3 _1348 = vec3(dot(_1321, _1335), dot(_1321, _1339), dot(_1321, cross(_1335, _1339)));\n                vec3 param_27 = _1348;\n                int _1352 = fa_cube_face(param_27);\n                int param_28 = _1352;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1379 = vec2(dot(_1348, cross(param_29, param_30)), dot(_1348, param_30)) / vec2(max(dot(_1348, param_29), 9.9999997473787516355514526367188e-05));\n                int _1383 = _1352 / 3;\n                vec2 param_31 = _1313.xy + (vec2(float(_1352 - (_1383 * 3)), float(_1383)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1379.x), 0.5 - (0.5 * _1379.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1029 + 7;\n            vec4 _1413 = fa_light_texel(param_33);\n            if (_1413.z > 0.5)\n            {\n                int param_34 = _1029 + 2;\n                int param_35 = _1029 + 4;\n                int param_36 = _1029 + 5;\n                vec2 param_37 = _1413.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1033 && _1265)\n            {\n                int param_42 = _1029 + 6;\n                vec4 _1460 = fa_light_texel(param_42);\n                int param_43 = _1029 + 7;\n                vec4 _1465 = fa_light_texel(param_43);\n                bool _1468 = _1460.z > 0.5;\n                bool _1475;\n                if (!_1468)\n                {\n                    _1475 = _1465.z > 0.5;\n                }\n                else\n                {\n                    _1475 = _1468;\n                }\n                if (_1475)\n                {\n                    int param_44 = _1029 + 2;\n                    vec4 _1482 = fa_light_texel(param_44);\n                    vec3 _1486 = normalize(_1482.xyz);\n                    int param_45 = _1029 + 4;\n                    vec4 _1491 = fa_light_texel(param_45);\n                    int param_46 = _1029 + 5;\n                    vec4 _1496 = fa_light_texel(param_46);\n                    if (_1468)\n                    {\n                        vec3 _1504 = -to_light;\n                        float _1511 = _1482.w;\n                        float _1527 = 0.5 / max(dot(_1504, _1486) * (sqrt(max(1.0 - (_1511 * _1511), 0.0)) / max(_1511, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1460.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1504, _1491.xyz) * _1527), 0.5 - (dot(_1504, _1496.xyz) * _1527));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1465.z > 0.5)\n                    {\n                        vec2 param_49 = _1465.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1486;\n                        vec3 param_52 = _1491.xyz;\n                        vec3 param_53 = _1496.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10372 = _1042.xyz * atten;\n    if (_1033)\n    {\n        _10372 *= fa_light_tint;\n    }\n    int _1596;\n    if (_1059)\n    {\n        _1596 = 0;\n    }\n    else\n    {\n        _1596 = ((_1045 > 1.5) && (_1045 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10372, atten, 1.0, dist, _1596);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2328;\n    if (i == 0)\n    {\n        _2328 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2344;\n        if (i == 1)\n        {\n            _2344 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2352;\n            if (i == 2)\n            {\n                _2352 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2352 = fa_shadows[24].w;\n            }\n            _2344 = _2352;\n        }\n        _2328 = _2344;\n    }\n    return _2328;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2385 = fa_shadow_depth(param, param_1);\n    float _2389;\n    if (conv.x < 0.5)\n    {\n        _2389 = _2385;\n    }\n    else\n    {\n        _2389 = (conv.y * conv.z) / (conv.z - (_2385 * (conv.z - conv.y)));\n    }\n    return _2389;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2435 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2441 = vec2(cos(_2435), sin(_2435));\n    vec2 dir = _2441;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2450;\n        if (k < 0.0)\n        {\n            _2450 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2450 = k;\n        }\n        float _2469 = clamp((_2450 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2488 = sqrt((float(i) + 0.5) * 0.0625) * _2469;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2488));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2502 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2502 < (zr - (_2488 * plane)))\n            {\n                sum += _2502;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2530 = sum / cnt;\n        float _2540;\n        if (k < 0.0)\n        {\n            _2540 = (-k) / max(_2530, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2540 = k;\n        }\n        radius = clamp(((max(zr - _2530, 0.0) * unit) * _2540) / texel_m, 1.5, 16.0);\n        dir = _2441;\n    }\n    float lit = 0.0;\n    int _2566 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2566; i_1++)\n    {\n        float _2585 = sqrt((float(i_1) + 0.5) / float(_2566)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2585));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2585 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2566);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2631 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2636 = clamp(dot(n, l), 0.0, 1.0);\n    float _2642 = sqrt(1.0 - (_2636 * _2636));\n    float _2650 = min(_2642 / max(_2636, 0.20000000298023223876953125), 4.0);\n    float _2655;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2655 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2655 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2680 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2655 * _2642)), 1.0);\n    float _2687 = _2680.x;\n    bool _2690 = _2687 < fa_shadows[ci * 1 + 16].x;\n    bool _2699;\n    if (!_2690)\n    {\n        _2699 = _2687 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2699 = _2690;\n    }\n    bool _2708;\n    if (!_2699)\n    {\n        _2708 = _2680.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2708 = _2699;\n    }\n    bool _2717;\n    if (!_2708)\n    {\n        _2717 = _2680.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2717 = _2708;\n    }\n    bool _2724;\n    if (!_2717)\n    {\n        _2724 = _2680.z > 1.0;\n    }\n    else\n    {\n        _2724 = _2717;\n    }\n    if (_2724)\n    {\n        return -1.0;\n    }\n    float _2732;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2732 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2732 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2680.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2680.z - ((_2732 * (1.0 + (0.5 * _2650))) / _2631);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2631;\n    float param_5 = _2631 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2650, 3.0)) * 0.5) / _2631;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3110 = int(fa_shadows[25].x + 0.5);\n    if (_3110 < 1)\n    {\n        return 1.0;\n    }\n    float _3125 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3110 - 1;\n    if (_3125 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3137 = _3110 > 1;\n    bool _3144;\n    if (_3137)\n    {\n        _3144 = _3125 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3144 = _3137;\n    }\n    if (_3144)\n    {\n        ci = 1;\n    }\n    bool _3148 = _3110 > 2;\n    bool _3155;\n    if (_3148)\n    {\n        _3155 = _3125 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        ci = 2;\n    }\n    bool _3159 = _3110 > 3;\n    bool _3166;\n    if (_3159)\n    {\n        _3166 = _3125 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3166 = _3159;\n    }\n    if (_3166)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3177 = min(_3110, 4);\n    float _3218;\n    for (int c = ci; c < _3177; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3197 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3197;\n            break;\n        }\n        if (_3197 < 0.0)\n        {\n            continue;\n        }\n        s = _3197;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3218 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3218 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3237 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3218, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3125 - (fa_shadow_split_at(param_7) - _3237)) / _3237, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3269;\n        if ((ci + 1) < _3110)\n        {\n            _3269 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3269 = 1.0;\n        }\n        s = mix(s, _3269, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3377 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3383;\n    if (_3377)\n    {\n        _3383 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3383 = _3377;\n    }\n    if (_3383)\n    {\n        float _3397 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3405 = vec4(fa_world_pos, 1.0);\n        float _3411 = dot(fa_mesh_fs_params[28], _3405);\n        if (_3411 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3430 = vec2(dot(fa_mesh_fs_params[26], _3405), dot(fa_mesh_fs_params[27], _3405)) / vec2(_3411);\n            float _3435 = (_3430.x * 0.5) + 0.5;\n            float _3439;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3439 = (_3430.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3439 = 0.5 - (_3430.y * 0.5);\n            }\n            bool _3455 = _3435 >= 0.0;\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3435 < 1.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3439 >= 0.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            bool _3473;\n            if (_3467)\n            {\n                _3473 = _3439 < 1.0;\n            }\n            else\n            {\n                _3473 = _3467;\n            }\n            if (_3473)\n            {\n                vec4 _3498 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3435, _3439) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3501 = _3498.w > 0.5;\n                bool _3517;\n                if (_3501)\n                {\n                    _3517 = abs(_3397 - _3498.x) <= (((0.00200000009499490261077880859375 * _3397) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3517 = _3501;\n                }\n                if (_3517)\n                {\n                    rt_hit = true;\n                    rt_vis = _3498.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3524 = !rt_hit;\n    bool _3531;\n    if (!_3524)\n    {\n        _3531 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3531 = _3524;\n    }\n    if (_3531)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3547;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3547 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3547 = rt_vis;\n        }\n        return _3547;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3570 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3573 = _3570.w > 0.5;\n    bool _3583;\n    if (_3573)\n    {\n        _3583 = abs(d - _3570.x) <= tol;\n    }\n    else\n    {\n        _3583 = _3573;\n    }\n    if (_3583)\n    {\n        best = min(best, mod(floor(_3570.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2790 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2810 = fa_light_texel(param);\n    float _2811 = _2810.x;\n    if (_2811 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2820 = int(_2811 + 0.5);\n    int param_1 = _2820;\n    vec4 _2824 = fa_light_texel(param_1);\n    int param_2 = _2820 + 1;\n    vec4 _2829 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2832 = _2824.y;\n    if (_2832 > 0.0)\n    {\n        float _2849 = 1.0 - smoothstep(0.75 * _2832, _2832, length(world - fa_shadows[27].xyz));\n        fade = _2849;\n        if (_2849 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2824.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2873 = (_2820 + 2) + (face * 6);\n    int param_4 = _2873;\n    int param_5 = _2873 + 1;\n    int param_6 = _2873 + 3;\n    vec4 _2887 = fa_light_texel(param_6);\n    int param_7 = _2873 + 4;\n    vec4 _2892 = fa_light_texel(param_7);\n    int param_8 = _2873 + 5;\n    vec4 _2897 = fa_light_texel(param_8);\n    float _2909 = _2897.x * max(dot(_2887, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2914 = clamp(dot(n, l), 0.0, 1.0);\n    float _2937 = clamp(dot(n, _2887.xyz), -1.0, 1.0);\n    float _2956 = min(sqrt(1.0 - (_2937 * _2937)) / max(abs(dot(n, world - lpos)) / max(dot(_2887, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2959 = _2829.y;\n    float _2961;\n    if (_2959 > 0.0)\n    {\n        _2961 = _2959;\n    }\n    else\n    {\n        _2961 = 1.5 * _2909;\n    }\n    vec4 _2981 = vec4(world + (n * (_2961 * sqrt(1.0 - (_2914 * _2914)))), 1.0);\n    float _2985 = dot(_2887, _2981);\n    float _2988 = _2897.y;\n    if (_2985 < _2988)\n    {\n        return 1.0;\n    }\n    vec2 _3003 = vec2(dot(fa_light_texel(param_4), _2981), dot(fa_light_texel(param_5), _2981)) / vec2(_2985);\n    float _3005 = _3003.x;\n    bool _3008 = _3005 < _2892.x;\n    bool _3017;\n    if (!_3008)\n    {\n        _3017 = _3005 > _2892.z;\n    }\n    else\n    {\n        _3017 = _3008;\n    }\n    bool _3026;\n    if (!_3017)\n    {\n        _3026 = _3003.y < _2892.y;\n    }\n    else\n    {\n        _3026 = _3017;\n    }\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3003.y > _2892.w;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    if (_3035)\n    {\n        return 1.0;\n    }\n    float _3041 = _2829.x;\n    float _3043;\n    if (_3041 > 0.0)\n    {\n        _3043 = _3041;\n    }\n    else\n    {\n        _3043 = 1.5 * _2909;\n    }\n    vec2 param_9 = _3003;\n    vec4 param_10 = _2892;\n    float param_11 = _2985 - (_3043 * (1.0 + (0.5 * _2956)));\n    float param_12 = _2909;\n    float param_13 = 1.0;\n    float param_14 = _2897.z * 0.25;\n    float param_15 = (_2909 * min(_2956, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2988, _2897.z);\n    int param_17 = int(_2824.z + 0.5);\n    float param_18 = _2824.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3603 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    bool _3615;\n    if (_3609)\n    {\n        _3615 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3615 = _3609;\n    }\n    if (_3615)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3627 = fa_light_texel(param);\n        float _3628 = _3627.z;\n        if (_3628 > 0.5)\n        {\n            traced = true;\n            float _3641 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3647 = ((0.00200000009499490261077880859375 * _3641) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3653 = vec4(world, 1.0);\n            float _3658 = dot(fa_mesh_fs_params[28], _3653);\n            if (_3658 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3675 = vec2(dot(fa_mesh_fs_params[26], _3653), dot(fa_mesh_fs_params[27], _3653)) / vec2(_3658);\n                float _3680 = (_3675.x * 0.5) + 0.5;\n                float _3684;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3684 = (_3675.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3684 = 0.5 - (_3675.y * 0.5);\n                }\n                bool _3700 = _3680 >= 0.0;\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3680 < 1.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3684 >= 0.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                bool _3718;\n                if (_3712)\n                {\n                    _3718 = _3684 < 1.0;\n                }\n                else\n                {\n                    _3718 = _3712;\n                }\n                if (_3718)\n                {\n                    ivec2 _3725 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3736 = clamp(ivec2(vec2(_3680, _3684) * fa_mesh_fs_params[24].zw), ivec2(0), _3725 - ivec2(1));\n                    float _3740;\n                    if (_3628 < 1.5)\n                    {\n                        _3740 = 1.0;\n                    }\n                    else\n                    {\n                        _3740 = (_3628 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3755 = texelFetch(fa_screen_tex_fa_shadow_smp, _3736, 0);\n                    bool _3758 = _3755.w > 0.5;\n                    bool _3768;\n                    if (_3758)\n                    {\n                        _3768 = abs(_3641 - _3755.x) <= _3647;\n                    }\n                    else\n                    {\n                        _3768 = _3758;\n                    }\n                    if (_3768)\n                    {\n                        best = mod(floor(_3755.z / _3740), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3736 + ivec2(-1);\n                        ivec2 param_2 = _3725;\n                        float param_3 = _3641;\n                        float param_4 = _3647;\n                        float param_5 = _3740;\n                        float param_6 = best;\n                        float _3794 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3794;\n                        ivec2 param_7 = _3736 + ivec2(0, -1);\n                        ivec2 param_8 = _3725;\n                        float param_9 = _3641;\n                        float param_10 = _3647;\n                        float param_11 = _3740;\n                        float param_12 = _3794;\n                        float _3809 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3809;\n                        ivec2 param_13 = _3736 + ivec2(1, -1);\n                        ivec2 param_14 = _3725;\n                        float param_15 = _3641;\n                        float param_16 = _3647;\n                        float param_17 = _3740;\n                        float param_18 = _3809;\n                        float _3824 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3824;\n                        ivec2 param_19 = _3736 + ivec2(-1, 0);\n                        ivec2 param_20 = _3725;\n                        float param_21 = _3641;\n                        float param_22 = _3647;\n                        float param_23 = _3740;\n                        float param_24 = _3824;\n                        float _3839 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3839;\n                        ivec2 param_25 = _3736 + ivec2(1, 0);\n                        ivec2 param_26 = _3725;\n                        float param_27 = _3641;\n                        float param_28 = _3647;\n                        float param_29 = _3740;\n                        float param_30 = _3839;\n                        float _3854 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3854;\n                        ivec2 param_31 = _3736 + ivec2(-1, 1);\n                        ivec2 param_32 = _3725;\n                        float param_33 = _3641;\n                        float param_34 = _3647;\n                        float param_35 = _3740;\n                        float param_36 = _3854;\n                        float _3869 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3869;\n                        ivec2 param_37 = _3736 + ivec2(0, 1);\n                        ivec2 param_38 = _3725;\n                        float param_39 = _3641;\n                        float param_40 = _3647;\n                        float param_41 = _3740;\n                        float param_42 = _3869;\n                        float _3884 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3884;\n                        ivec2 param_43 = _3736 + ivec2(1);\n                        ivec2 param_44 = _3725;\n                        float param_45 = _3641;\n                        float param_46 = _3647;\n                        float param_47 = _3740;\n                        float param_48 = _3884;\n                        float _3899 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3899;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3902 = !traced;\n    bool _3909;\n    if (!_3902)\n    {\n        _3909 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3909 = _3902;\n    }\n    if (_3909)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6049 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6056;\n    if (!_6049)\n    {\n        _6056 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6056 = _6049;\n    }\n    if (_6056)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6069 = fa_light_texel(param);\n    float _6070 = _6069.y;\n    float len = _6070;\n    if (_6070 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6082 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6091 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6082);\n    if (_6091 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6097 = len;\n    float _6100 = min(_6097, 0.89999997615814208984375 * dist);\n    len = _6100;\n    float _6105 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6082);\n    float _6110 = _6105 + (0.5 * _6100);\n    vec3 _6116 = world + (gn * _6105);\n    float _6118 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6179;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6133 = (float(k) + _6118) * 0.083333335816860198974609375;\n        vec3 _6141 = _6116 + (l * (_6133 * len));\n        vec4 _6147 = vec4(_6141, 1.0);\n        float _6152 = dot(fa_mesh_fs_params[28], _6147);\n        if (_6152 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6170 = vec2(dot(fa_mesh_fs_params[26], _6147), dot(fa_mesh_fs_params[27], _6147)) / vec2(_6152);\n        float _6174 = _6170.x * 0.5;\n        float _6175 = _6174 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6179 = (_6170.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6179 = 0.5 - (_6170.y * 0.5);\n        }\n        bool _6195 = _6175 < 0.0;\n        bool _6202;\n        if (!_6195)\n        {\n            _6202 = _6175 >= 1.0;\n        }\n        else\n        {\n            _6202 = _6195;\n        }\n        bool _6209;\n        if (!_6202)\n        {\n            _6209 = _6179 < 0.0;\n        }\n        else\n        {\n            _6209 = _6202;\n        }\n        bool _6216;\n        if (!_6209)\n        {\n            _6216 = _6179 >= 1.0;\n        }\n        else\n        {\n            _6216 = _6209;\n        }\n        if (_6216)\n        {\n            break;\n        }\n        vec4 _6240 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6175, _6179) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6240.w < 0.5)\n        {\n            continue;\n        }\n        float _6258 = (dot(fa_mesh_fs_params[29].xyz, _6141) + fa_mesh_fs_params[29].w) - _6240.x;\n        if ((_6258 > _6105) && (_6258 < _6110))\n        {\n            occ = max(occ, (1.0 - (_6133 * _6133)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6175, 0.5 - _6174), min(_6179, 1.0 - _6179))));\n        }\n    }\n    return 1.0 - (occ * _6091);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6920 = fa_baked_keep(param);\n    if (_6920 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6946 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10455 = _6946.color;\n    float _10456 = _6946.attenuation;\n    float _10457 = _6946.shadow;\n    bool _6949 = _6946.type == 0;\n    if (_6949 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6946.direction;\n        float _6960 = fa_shadow_factor(param_5, param_6);\n        _10457 = _6960;\n        _10455 *= _6960;\n    }\n    else\n    {\n        bool _6971 = _6946.type != 0;\n        bool _6977;\n        if (_6971)\n        {\n            _6977 = _10456 > 0.0;\n        }\n        else\n        {\n            _6977 = _6971;\n        }\n        if (_6977)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6946.direction;\n            float _6996 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10457 = _6996;\n            _10455 *= _6996;\n        }\n    }\n    bool _7006 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7012;\n    if (_7006)\n    {\n        _7012 = _10456 > 0.0;\n    }\n    else\n    {\n        _7012 = _7006;\n    }\n    if (_7012)\n    {\n        float _7019;\n        if (_6949)\n        {\n            _7019 = 1000000000.0;\n        }\n        else\n        {\n            _7019 = _6946._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6946.direction;\n        float param_18 = _7019;\n        float _7037 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10457 *= _7037;\n        _10455 *= _7037;\n    }\n    float _7050 = _10456;\n    float _7051 = _7050 * _6920;\n    _10456 = _7051;\n    vec3 _7055 = _10455;\n    vec3 _7056 = _7055 * _6920;\n    _10455 = _7056;\n    return LightSample(_6946.direction, _7056, _7051, _10457, _6946._distance, _6946.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7090 = v - (n * dot(v, n));\n    vec3 t = _7090;\n    float _7094 = dot(_7090, _7090);\n    float l2 = _7094;\n    if (_7094 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7104;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7104 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7104 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7104;\n        l2 = dot(_7104, _7104);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7491;\n    if ((j == 0) || (j == 7))\n    {\n        _7491 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7501;\n        if ((j == 3) || (j == 4))\n        {\n            _7501 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7501 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7491 = _7501;\n    }\n    float _7522;\n    if ((j == 1) || (j == 2))\n    {\n        _7522 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7531;\n        if ((j == 5) || (j == 6))\n        {\n            _7531 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7531 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7522 = _7531;\n    }\n    return (pc + (ex * _7491)) + (ey * _7522);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7139 = dot(a, a);\n    float _7143 = dot(b, b);\n    if ((_7139 < 1.0000000195414813782625560981111e-24) || (_7143 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7157 = a * inversesqrt(_7139);\n    vec3 _7162 = b * inversesqrt(_7143);\n    float _7166 = dot(_7157, _7162);\n    float _7169 = abs(_7166);\n    float g = (((((((((((0.0416471660137176513671875 * _7169) - 0.1924748718738555908203125) * _7169) + 0.4179156124591827392578125) * _7169) - 0.616057217121124267578125) * _7169) + 0.777722418308258056640625) * _7169) - 0.999542415142059326171875) * _7169) + 1.570791721343994140625;\n    if (_7166 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7166 * _7166), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7157, _7162) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7226 = a.z > 0.0;\n    bool _7230 = b.z > 0.0;\n    if (_7226 && _7230)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7226 != _7230)\n        {\n            vec3 _7265 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7265.z = 0.0;\n            if (_7226)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7265;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7265;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7265;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7265;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7314 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7340 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7366 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7392 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7314;\n    vec3 param_1 = _7340;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7340;\n    vec3 param_7 = _7366;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7366;\n    vec3 param_13 = _7392;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7392;\n    vec3 param_19 = _7314;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7560 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7578;\n    for (int k = 0; k < (2 * _7560); k++)\n    {\n        bool _7575 = k >= _7560;\n        if (_7575)\n        {\n            _7578 = k - _7560;\n        }\n        else\n        {\n            _7578 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7560 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7624 = 2 * _7578;\n            int param_4 = _7624 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7624 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7624 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7661 = bvec4(_7575);\n        vec4 param_16 = vec4(_7661.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7661.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7661.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7661.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7672 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7575)\n        {\n            vec2 _10725 = sum;\n            _10725.y = _10725.y + _7672;\n            sum = _10725;\n        }\n        else\n        {\n            vec2 _10728 = sum;\n            _10728.x = _10728.x + _7672;\n            sum = _10728;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7696 = fa_light_base(param);\n    int param_1 = _7696;\n    int param_2 = _7696 + 1;\n    int param_3 = _7696 + 2;\n    int param_4 = _7696 + 4;\n    vec4 _7718 = fa_light_texel(param_4);\n    int param_5 = _7696 + 5;\n    vec4 _7723 = fa_light_texel(param_5);\n    int param_6 = _7696 + 6;\n    vec4 _7728 = fa_light_texel(param_6);\n    float _7729 = _7728.w;\n    vec3 _7734 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7736 = _7729 < 1.5;\n    bool _7743;\n    if (_7736)\n    {\n        _7743 = dot(normalize(fa_light_texel(param_3).xyz), _7734) >= 0.0;\n    }\n    else\n    {\n        _7743 = _7736;\n    }\n    if (_7743)\n    {\n        return vec3(0.0);\n    }\n    bool _7752 = (_7729 > 0.5) && _7736;\n    float _7756 = _7752 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7759 = _7718.xyz;\n    float _7761 = _7718.w;\n    vec3 _7767 = _7723.xyz;\n    float _7769 = _7723.w;\n    vec3 up = _7767 * (_7769 * _7756);\n    float _7775;\n    if (_7752)\n    {\n        _7775 = (3.1415927410125732421875 * _7761) * _7761;\n    }\n    else\n    {\n        _7775 = (4.0 * _7761) * _7769;\n    }\n    if (_7729 > 1.5)\n    {\n        vec3 _7801 = cross(_7759, -_7734);\n        vec3 perp = _7801;\n        float _7805 = dot(_7801, _7801);\n        vec3 _7808;\n        if (_7805 > 1.0000000133514319600180897396058e-10)\n        {\n            _7808 = perp * inversesqrt(_7805);\n        }\n        else\n        {\n            _7808 = _7767;\n        }\n        perp = _7808;\n        up = _7808 * _7769;\n    }\n    float _7829 = max(_7775, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7839 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7839;\n    vec3 param_10 = n;\n    vec3 param_11 = _7734;\n    vec3 param_12 = _7839;\n    vec3 param_13 = n;\n    vec3 param_14 = _7759 * (_7761 * _7756);\n    vec3 param_15 = _7839;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7870 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7870;\n    vec2 param_21 = _7870 + vec2(64.0, 0.0);\n    vec4 _7880 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7729;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7892 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7892.x) + (((f0 * _7880.x) + ((vec3(f90) - f0) * _7880.y)) * _7892.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7734, _7734)) + _7829) / _7829) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5660 = 1.0 / alpha;\n    return ((2.0 + _5660) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5660)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5695 = max(dot(L.nc, l), 0.0);\n    float _5701 = max(dot(L.nc, h), 0.0);\n    float _5710 = ((_5701 * _5701) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5710) * _5710)) * (0.5 / max(mix((2.0 * _5695) * L.coat_ndv, _5695 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5695)) * _5695;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7929;\n    if (L.sheen_on)\n    {\n        _7929 = L.sheen_scale;\n    }\n    else\n    {\n        _7929 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7929);\n    vec3 _7942 = normalize(l + v);\n    int param = li;\n    vec3 _7953 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7962 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7942), 0.0);\n        float param_3 = _7962;\n        float param_4 = ndv;\n        result += ((L.sheen * _7953) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7962)) * _7962) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7942;\n        float param_8 = max(dot(v, _7942), 0.0);\n        result += (_7953 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5563 = tdh / at;\n    float _5567 = bdh / ab;\n    float _5579 = ((_5563 * _5563) + (_5567 * _5567)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5579) * _5579);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5763 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5767 = max(_5763 * 0.25, 1.0);\n    float _5789 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5793 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5789) * pow(sqrt(max(1.0 - (_5789 * _5789), 0.0)), _5763)) * (_5763 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5793) * pow(sqrt(max(1.0 - (_5793 * _5793), 0.0)), _5767)) * (_5767 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5840 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5853 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5919 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5919) * _5919);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5853 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5840);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5853;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5853 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5840, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5840));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4825 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4828 = _4825.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4828 * _4828, exp2((-9.27999973297119140625) * ndv)) * _4828) + _4825.y)) + _4825.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4268 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4275 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4282 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4288 = dot(bx.xyz, d);\n    float _4292 = dot(by.xyz, d);\n    float _4296 = dot(bz.xyz, d);\n    float _4302;\n    if (_4288 > 9.9999999747524270787835121154785e-07)\n    {\n        _4302 = (1.0 - _4268) / _4288;\n    }\n    else\n    {\n        float _4316;\n        if (_4288 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4316 = ((-1.0) - _4268) / _4288;\n        }\n        else\n        {\n            _4316 = 1000000015047466219876688855040.0;\n        }\n        _4302 = _4316;\n    }\n    float tx = _4302;\n    float _4333;\n    if (_4292 > 9.9999999747524270787835121154785e-07)\n    {\n        _4333 = (1.0 - _4275) / _4292;\n    }\n    else\n    {\n        float _4346;\n        if (_4292 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4346 = ((-1.0) - _4275) / _4292;\n        }\n        else\n        {\n            _4346 = 1000000015047466219876688855040.0;\n        }\n        _4333 = _4346;\n    }\n    float ty = _4333;\n    float _4362;\n    if (_4296 > 9.9999999747524270787835121154785e-07)\n    {\n        _4362 = (1.0 - _4282) / _4296;\n    }\n    else\n    {\n        float _4375;\n        if (_4296 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4375 = ((-1.0) - _4282) / _4296;\n        }\n        else\n        {\n            _4375 = 1000000015047466219876688855040.0;\n        }\n        _4362 = _4375;\n    }\n    float _4387 = tx;\n    float _4390 = (_4387 > 0.0) ? _4387 : 1000000015047466219876688855040.0;\n    tx = _4390;\n    float _4391 = ty;\n    float _4394 = (_4391 > 0.0) ? _4391 : 1000000015047466219876688855040.0;\n    ty = _4394;\n    float _4404 = min(_4390, min(_4394, (_4362 > 0.0) ? _4362 : 1000000015047466219876688855040.0));\n    if (_4404 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4420 = (fa_world_pos + (d * _4404)) - posw.xyz;\n    vec3 _4425;\n    if (dot(_4420, _4420) > 1.0000000133514319600180897396058e-10)\n    {\n        _4425 = normalize(_4420);\n    }\n    else\n    {\n        _4425 = d;\n    }\n    return _4425;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4100;\n    if (lv == 0)\n    {\n        _4100 = 0.0;\n    }\n    else\n    {\n        _4100 = res + 2.0;\n    }\n    float _4110;\n    if (lv == 0)\n    {\n        _4110 = 0.0;\n    }\n    else\n    {\n        _4110 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4100, _4110)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4156;\n    if (res > 64.5)\n    {\n        _4156 = 5.0;\n    }\n    else\n    {\n        _4156 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4171 = clamp(rough, 0.0, 1.0) * (_4156 - 1.0);\n    int _4178 = int(min(floor(_4171), _4156 - 2.0));\n    float _4183 = _4171 - float(_4178);\n    vec3 param = d;\n    vec2 _4187 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4178;\n    vec2 param_4 = _4187;\n    vec3 _4197 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4183 < 0.00200000009499490261077880859375)\n    {\n        return _4197;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4178 + 1;\n    vec2 param_8 = _4187;\n    return mix(_4197, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4183));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4443 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4447 = _4443 > 0.0005000000237487256526947021484375;\n    bool _4454;\n    if (_4447)\n    {\n        _4454 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4454 = _4447;\n    }\n    if (_4454)\n    {\n        float _4460 = rough * rough;\n        float _4491 = 0.60000002384185791015625 * _4460;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4460)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4491, 0.0500000007450580596923828125 + _4491, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4460 * 0.60000002384185791015625)) * _4443;\n    }\n    vec4 _4555;\n    vec4 _4576;\n    vec4 _4590;\n    vec4 _4604;\n    vec4 _4618;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4443;\n        bool _4545;\n        if (_4447)\n        {\n            _4545 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4545 = _4447;\n        }\n        bool run = _4545;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4555 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4555 = fa_mesh_fs_params[47];\n            }\n            origin = _4555.xy;\n            res = _4555.z;\n            wgt = _4555.w;\n            run = _4555.w > 0.0;\n            if (t == 1)\n            {\n                _4576 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4576 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4590 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4590 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4604 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4604 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4618 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4618 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4576;\n                vec4 param_2 = _4590;\n                vec4 param_3 = _4604;\n                vec4 param_4 = _4618;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5383 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5383, _5383) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5383), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5411;\n            if (L.aniso >= 0.0)\n            {\n                _5411 = L.b;\n            }\n            else\n            {\n                _5411 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5411, v), _5411), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5442 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5442.x) + (vec3(L.f90) * _5442.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5512 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5512.x) + _5512.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6362 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6366 = fa_xm_origin(param_1);\n    vec2 _6372 = (uv * _6362) - vec2(0.5);\n    vec2 _6375 = fract(_6372);\n    vec2 _6378 = floor(_6372);\n    vec2 param_2 = _6362;\n    vec2 param_3 = _6366;\n    vec2 param_4 = _6378;\n    vec2 param_5 = _6362;\n    vec2 param_6 = _6366;\n    vec2 param_7 = _6378 + vec2(1.0, 0.0);\n    vec2 param_8 = _6362;\n    vec2 param_9 = _6366;\n    vec2 param_10 = _6378 + vec2(0.0, 1.0);\n    vec2 param_11 = _6362;\n    vec2 param_12 = _6366;\n    vec2 param_13 = _6378 + vec2(1.0);\n    vec3 _6420 = vec3(_6375.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6420), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6420), vec3(_6375.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6439 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6443 = clamp(lod, 0.0, _6439);\n    int _6447 = int(floor(_6443));\n    int param = _6447;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6457 = float(_6447);\n    float _6458 = _6443 - _6457;\n    bool _6460 = _6458 > 0.001000000047497451305389404296875;\n    bool _6467;\n    if (_6460)\n    {\n        _6467 = _6457 < _6439;\n    }\n    else\n    {\n        _6467 = _6460;\n    }\n    if (_6467)\n    {\n        int param_2 = _6447 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6458));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6493 = fa_env_brdf(param, param_1);\n    vec3 _6517 = ((vec3(1.0) - clamp((f0 * _6493.x) + (vec3(f90) * _6493.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6517;\n    float _6523 = max(s.thickness, 0.0);\n    bool _6528 = _6523 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6528)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6523);\n    }\n    bool _6553 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6559;\n    if (_6553)\n    {\n        _6559 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6559 = _6553;\n    }\n    bool _6566;\n    if (!_6559)\n    {\n        _6566 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6566 = _6559;\n    }\n    if (_6566)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6581 = vec4(fa_world_pos, 1.0);\n    float _6586 = dot(fa_mesh_fs_params[28], _6581);\n    vec2 uv0 = vec2(0.5);\n    if (_6586 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6604 = vec2(dot(fa_mesh_fs_params[26], _6581), dot(fa_mesh_fs_params[27], _6581)) / vec2(_6586);\n        float _6612;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6612 = (_6604.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6612 = 0.5 - (_6604.y * 0.5);\n        }\n        uv0 = vec2((_6604.x * 0.5) + 0.5, _6612);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6633 = fa_xm_size(param_2);\n        vec2 _6641 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6633);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6641), 0).w > 0.5)\n        {\n            int _6661 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6684 = abs(dx) > _6661;\n                    bool _6692;\n                    if (!_6684)\n                    {\n                        _6692 = abs(dy) > _6661;\n                    }\n                    else\n                    {\n                        _6692 = _6684;\n                    }\n                    if (_6692)\n                    {\n                        continue;\n                    }\n                    vec4 _6713 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6641 + vec2(float(dx), float(dy)), vec2(0.0), _6633 - vec2(1.0))), 0);\n                    if (_6713.w > 0.5)\n                    {\n                        acc += _6713.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6517 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6528)\n    {\n        vec4 _6761 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6523), 1.0);\n        float _6766 = dot(fa_mesh_fs_params[28], _6761);\n        uv = vec2(0.5);\n        if (_6766 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6783 = vec2(dot(fa_mesh_fs_params[26], _6761), dot(fa_mesh_fs_params[27], _6761)) / vec2(_6766);\n            float _6791;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6791 = (_6783.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6791 = 0.5 - (_6783.y * 0.5);\n            }\n            uv = vec2((_6783.x * 0.5) + 0.5, _6791);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3297 = int(fa_shadows[25].x + 0.5);\n    float _3307 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _3312 = _3297 > 0;\n    bool _3321;\n    if (_3312)\n    {\n        int param = _3297 - 1;\n        _3321 = _3307 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3321 = _3312;\n    }\n    if (_3321)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3327 = _3297 > 1;\n        bool _3334;\n        if (_3327)\n        {\n            _3334 = _3307 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3334 = _3327;\n        }\n        if (_3334)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3340 = _3297 > 2;\n        bool _3347;\n        if (_3340)\n        {\n            _3347 = _3307 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3347 = _3340;\n        }\n        if (_3347)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3353 = _3297 > 3;\n        bool _3360;\n        if (_3353)\n        {\n            _3360 = _3307 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3360 = _3353;\n        }\n        if (_3360)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8114 = ivec2(frag) & ivec2(3);\n    int _8117 = _8114.x;\n    int _8120 = _8114.y;\n    int _8121 = _8120 & 1;\n    int _8134 = _8120 >> 1;\n    return (float((4 * ((2 * ((_8117 & 1) ^ _8121)) + _8121)) + ((2 * ((_8117 >> 1) ^ _8134)) + _8134)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8157 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8157)\n    {\n        vec3 param = c;\n        vec3 _8162 = fa_linear_to_srgb(param);\n        c = _8162;\n    }\n    float _8167 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8172;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8172 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8172 = 0.5;\n    }\n    c = floor((c * _8167) + vec3(_8172)) / vec3(_8167);\n    if (_8157)\n    {\n        vec3 param_2 = c;\n        vec3 _8198 = fa_srgb_to_linear(param_2);\n        c = _8198;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10029 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10029 = -_10029;\n    }\n    vec2 param = fa_uv;\n    vec2 _9311 = fa_retro_uv(param);\n    vec3 _9321 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n    Surface _9329 = fa_standard_surface(param_2);\n    vec3 _10060 = _9329.albedo;\n    float _10061 = _9329.alpha;\n    vec3 _10062 = _9329.normal;\n    float _10063 = _9329.metallic;\n    float _10064 = _9329.roughness;\n    float _10065 = _9329.occlusion;\n    vec3 _10066 = _9329.emission;\n    float _10067 = _9329.clearcoat;\n    float _10068 = _9329.clearcoat_roughness;\n    vec3 _10069 = _9329.sheen_color;\n    float _10070 = _9329.sheen_roughness;\n    float _10071 = _9329.anisotropy;\n    float _10072 = _9329.anisotropy_rotation;\n    float _10073 = _9329.specular;\n    float _10074 = _9329.ior;\n    vec3 _10075 = _9329.specular_color;\n    float _10076 = _9329.transmission;\n    float _10077 = _9329.thickness;\n    vec3 _10078 = _9329.attenuation_color;\n    float _10079 = _9329.attenuation_distance;\n    float _10080 = _9329.hair;\n    float _10081 = _9329.hair_shift;\n    float _10082 = _9329.hair_secondary_shift;\n    vec3 _10083 = _9329.hair_secondary_color;\n    float _10084 = _9329.hair_wrap;\n    vec2 _10085 = _9329.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n    Surface param_4 = _9329;\n    surface(param_3, param_4);\n    _10060 = param_4.albedo;\n    _10061 = param_4.alpha;\n    _10062 = param_4.normal;\n    _10063 = param_4.metallic;\n    _10064 = param_4.roughness;\n    _10065 = param_4.occlusion;\n    _10066 = param_4.emission;\n    _10067 = param_4.clearcoat;\n    _10068 = param_4.clearcoat_roughness;\n    _10069 = param_4.sheen_color;\n    _10070 = param_4.sheen_roughness;\n    _10071 = param_4.anisotropy;\n    _10072 = param_4.anisotropy_rotation;\n    _10073 = param_4.specular;\n    _10074 = param_4.ior;\n    _10075 = param_4.specular_color;\n    _10076 = param_4.transmission;\n    _10077 = param_4.thickness;\n    _10078 = param_4.attenuation_color;\n    _10079 = param_4.attenuation_distance;\n    _10080 = param_4.hair;\n    _10081 = param_4.hair_shift;\n    _10082 = param_4.hair_secondary_shift;\n    _10083 = param_4.hair_secondary_color;\n    _10084 = param_4.hair_wrap;\n    _10085 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10029;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10060 = param_7;\n    _10062 = param_8;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10060;\n    }\n    else\n    {\n        vec3 _9369 = normalize(_10062);\n        float _9376 = clamp(_10063, 0.0, 1.0);\n        float _9380 = clamp(_10064, 0.0500000007450580596923828125, 1.0);\n        float _9384 = _9380 * _9380;\n        float _9388 = _9384 * _9384;\n        float _9393 = max(dot(_9369, _9321), 9.9999997473787516355514526367188e-05);\n        float _9399 = 1.0 - _9376;\n        float _9400 = clamp(_10076, 0.0, 1.0) * _9399;\n        vec3 _9409 = (_10060 * _9399) * (1.0 - _9400);\n        vec3 _9416 = mix(vec3(0.039999999105930328369140625), _10060, vec3(_9376));\n        vec3 f0 = _9416;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n        Surface param_10 = Surface(_10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073, _10074, _10075, _10076, _10077, _10078, _10079, _10080, _10081, _10082, _10083, _10084, _10085);\n        vec3 param_11 = _9369;\n        vec3 param_12 = _9321;\n        float param_13 = _9376;\n        float param_14 = _9380;\n        vec3 param_15 = _9416;\n        FaLayers _9432 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9369;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9409) * _10065;\n        if (_9432.on)\n        {\n            lit *= _9432.base_scale;\n        }\n        int _9454 = fa_cl_ndir + fa_cl_local;\n        float _9519;\n        for (int ln = 0; ln < _9454; ln++)\n        {\n            int param_17 = ln;\n            int _9467 = fa_cl_light(param_17);\n            int param_18 = _9467;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9467;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10029;\n            LightSample _9483 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9491 = max(dot(_9369, _9483.direction), 0.0);\n            float _9497 = _9483.attenuation * _9483.shadow;\n            vec3 _9502 = normalize(_9483.direction + _9321);\n            float _9507 = max(dot(_9369, _9502), 0.0);\n            float _9512 = max(dot(_9321, _9502), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9432.on)\n                {\n                    _9519 = _9432.f90;\n                }\n                else\n                {\n                    _9519 = 1.0;\n                }\n                int param_22 = _9467;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9369;\n                vec3 param_25 = _9321;\n                vec3 param_26 = _9409;\n                vec3 param_27 = f0;\n                float param_28 = _9519;\n                float param_29 = _9380;\n                float param_30 = _9393;\n                float param_31 = _9497;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9432.on)\n                {\n                    FaLayers param_32 = _9432;\n                    vec3 param_33 = area;\n                    int param_34 = _9467;\n                    vec3 param_35 = _9369;\n                    vec3 param_36 = _9321;\n                    vec3 param_37 = _9483.direction;\n                    float param_38 = _9393;\n                    float param_39 = _9497;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9432.on)\n                {\n                    FaLayers param_40 = _9432;\n                    vec3 param_41 = _9409;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9369;\n                    vec3 param_44 = _9321;\n                    vec3 param_45 = _9483.direction;\n                    vec3 param_46 = _9502;\n                    float param_47 = _9491;\n                    float param_48 = _9393;\n                    float param_49 = _9507;\n                    float param_50 = _9512;\n                    float param_51 = _9384;\n                    float param_52 = _9388;\n                    int param_53 = _9467;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9497));\n                }\n                else\n                {\n                    float _9621 = ((_9507 * _9507) * (_9388 - 1.0)) + 1.0;\n                    int param_54 = _9467;\n                    lit += (((_9409 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9512, 5.0))) * (((_9388 / ((3.1415927410125732421875 * _9621) * _9621)) * (0.5 / max(mix((2.0 * _9491) * _9393, _9491 + _9393, _9384), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9491))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9491 * _9497));\n                }\n            }\n        }\n        FaLayers param_55 = _9432;\n        vec3 param_56 = _9369;\n        vec3 param_57 = _9321;\n        vec3 param_58 = f0;\n        float param_59 = _9380;\n        float param_60 = _10065;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9400 > 0.0)\n        {\n            float _9700;\n            if (_9432.on)\n            {\n                _9700 = _9432.f90;\n            }\n            else\n            {\n                _9700 = 1.0;\n            }\n            float _9708;\n            if (_9432.on)\n            {\n                _9708 = _9432.base_scale;\n            }\n            else\n            {\n                _9708 = 1.0;\n            }\n            Surface param_61 = Surface(_10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073, _10074, _10075, _10076, _10077, _10078, _10079, _10080, _10081, _10082, _10083, _10084, _10085);\n            vec3 param_62 = _9369;\n            vec3 param_63 = _9321;\n            float param_64 = _9380;\n            vec3 param_65 = f0;\n            float param_66 = _9700;\n            float param_67 = _9708;\n            float param_68 = _9400;\n            float param_69 = fa_tr_blend;\n            vec3 _9732 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9732;\n        }\n        result = lit;\n    }\n    vec3 _9739 = result;\n    vec3 _9740 = _9739 + _10066;\n    result = _9740;\n    vec3 param_70 = _9740;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9749 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9756;\n    if (!_9749)\n    {\n        _9756 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9756 = _9749;\n    }\n    if (_9756)\n    {\n        vec3 _9765 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9771 = dot(_9765, fa_mesh_fs_params[9].xyz);\n        bool _9775 = fa_mesh_fs_params[9].w > 0.5;\n        float _9776;\n        if (_9775)\n        {\n            _9776 = _9771;\n        }\n        else\n        {\n            _9776 = length(_9765);\n        }\n        float _9788 = _9776 - fa_mesh_fs_params[8].x;\n        if (_9788 > 0.0)\n        {\n            float _9797 = fa_mesh_fs_params[7].w * _9788;\n            float tau = _9797 * _9797;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9813;\n                if (_9775)\n                {\n                    _9813 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9771);\n                }\n                else\n                {\n                    _9813 = fa_mesh_fs_params[0].y;\n                }\n                float _9834 = mix(_9813, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9776, 0.0, 1.0));\n                float _9838 = fa_world_pos.y - _9834;\n                float _9843 = _9834 - fa_mesh_fs_params[8].z;\n                float _9848 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9851 = _9843 <= 0.0;\n                bool _9852 = !_9851;\n                bool _9858;\n                if (_9852)\n                {\n                    _9858 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9858 = _9851;\n                }\n                float _9859;\n                if (_9858)\n                {\n                    _9859 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9859 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9843, 80.0));\n                }\n                bool _9886;\n                if (_9852)\n                {\n                    _9886 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9886 = _9851;\n                }\n                float _9887;\n                if (_9886)\n                {\n                    _9887 = fa_mesh_fs_params[8].y * _9843;\n                }\n                else\n                {\n                    _9887 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9843, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9912 = _9848 <= 0.0;\n                bool _9919;\n                if (!_9912)\n                {\n                    _9919 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9919 = _9912;\n                }\n                float _9920;\n                if (_9919)\n                {\n                    _9920 = fa_mesh_fs_params[8].y * _9848;\n                }\n                else\n                {\n                    _9920 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9848, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9947;\n                if (abs(_9838) < 0.001000000047497451305389404296875)\n                {\n                    _9947 = _9859;\n                }\n                else\n                {\n                    _9947 = (_9920 - _9887) / _9838;\n                }\n                tau += (_9788 * max(_9947, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9776 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10000 = 1.0 - fa_tr_blend;\n        result /= vec3(_10000);\n        _10061 *= _10000;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _10017 = fa_retro_depth(param_72);\n        result = _10017;\n    }\n    fa_frag_color = vec4(result, _10061);\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_70",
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
            "inst_name": "_274",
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
            "inst_name": "_676",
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
            "inst_name": "_2338",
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
            "inst_name": "_8030",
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
      }
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _430 = int(fa_skin[0].y);\n    if (_430 < 0)\n    {\n        return;\n    }\n    int param = _430;\n    vec4 _439 = fa_pal_texel(param);\n    int _445 = min(int(_439.x), 64);\n    int _449 = int(_439.y);\n    int _454 = max(int(_439.z), 1);\n    int _458 = int(_439.w);\n    int _461 = _458 & 1;\n    int _462 = 1 + _461;\n    int _466 = _462 + ((_458 >> 1) & 1);\n    if (gl_VertexID >= _449)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _506;\n    for (int i = 0; i < _445; i++)\n    {\n        int param_1 = (_430 + 1) + (i >> 1);\n        vec4 _501 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _506 = _501.xy;\n        }\n        else\n        {\n            _506 = _501.zw;\n        }\n        int _524 = ((int(_506.x) * _449) + gl_VertexID) * _466;\n        int param_2 = _524;\n        int param_3 = _454;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _506.y);\n        if (shading)\n        {\n            if (_461 != 0)\n            {\n                int param_4 = _524 + 1;\n                int param_5 = _454;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _506.y);\n            }\n            if ((_458 & 2) != 0)\n            {\n                int param_6 = _524 + _462;\n                int param_7 = _454;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _506.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _583 = tangent;\n    vec3 _585 = _583.xyz + dt;\n    tangent.x = _585.x;\n    tangent.y = _585.y;\n    tangent.z = _585.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _296 = int(fa_skin[0].x);\n    if (_296 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _331 = _296 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _331;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _331 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _331 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _201 = cross(model[1].xyz, model[2].xyz);\n    float _205 = (dot(model[0].xyz, _201) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_201 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _205, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _205), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _105;\n    if (_97)\n    {\n        _105 = p.w > 0.0;\n    }\n    else\n    {\n        _105 = _97;\n    }\n    if (_105)\n    {\n        vec2 _119 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _120 = p;\n        float _123 = p.w;\n        float _134 = p.w;\n        vec2 _135 = (floor(((_120.xy / vec2(_123)) * _119) + vec2(0.5)) / _119) * _134;\n        p.x = _135.x;\n        p.y = _135.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _147;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _147 = uv * p.w;\n    }\n    else\n    {\n        _147 = uv;\n    }\n    return _147;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _617 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _771 = _617.uv;\n    VertexData param_6 = _617;\n    vertex(param_6);\n    _771 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _650 = fa_retro_snap(param_7);\n    vec2 param_8 = _771;\n    vec4 param_9 = _650;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _650;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    fa_shade_vertex(param_5, param_6, param_7, param_8, param_9, param_10);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4936[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8098;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8098 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8098 = uv;\n    }\n    return _8098;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1614 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1621;\n    if (!_1614)\n    {\n        _1621 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1621 = _1614;\n    }\n    bool _1629;\n    if (!_1621)\n    {\n        _1629 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1629 = _1621;\n    }\n    bool _1636;\n    if (!_1629)\n    {\n        _1636 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1636 = _1629;\n    }\n    bool _1643;\n    if (!_1636)\n    {\n        _1643 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1643 = _1636;\n    }\n    if (_1643)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1653 = vec4(world_pos, 1.0);\n    float _1659 = dot(fa_mesh_fs_params[16], _1653);\n    if (!(_1659 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1681 = vec2(dot(fa_mesh_fs_params[14], _1653), dot(fa_mesh_fs_params[15], _1653)) / vec2(_1659);\n    int _1685 = int(fa_mesh_fs_params[18].x);\n    int _1689 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1689) + clamp(int(floor(((_1681.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1689 - 1)) * _1685)) + clamp(int(floor(((_1681.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1685 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1765 = fa_cluster_texel(param);\n    return ivec2(int(_1765.x), int(_1765.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6865 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6868 = fwidth(_6865);\n    bool _6871 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6878;\n    if (!_6871)\n    {\n        _6878 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6878 = _6871;\n    }\n    if (_6878)\n    {\n        fa_rt_slope = min(1.5 * _6868, 0.100000001490116119384765625 * _6865);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6894 = fa_cluster_lookup(param);\n    fa_cl_slot = _6894.x;\n    fa_cl_local = _6894.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8082 = fa_linear_to_srgb(param);\n        c = _8082;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8090 = fa_srgb_to_linear(param_1);\n            c = _8090;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _559;\n    if (i.front_facing)\n    {\n        _559 = i.world_normal;\n    }\n    else\n    {\n        _559 = -i.world_normal;\n    }\n    vec3 _583 = normalize(i.world_tangent.xyz - (_559 * dot(_559, i.world_tangent.xyz)));\n    vec3 _610 = normalize(((_583 * m.x) + ((cross(_559, _583) * i.world_tangent.w) * m.y)) + (_559 * m.z));\n    vec3 _613;\n    if (i.front_facing)\n    {\n        _613 = _610;\n    }\n    else\n    {\n        _613 = -_610;\n    }\n    return _613;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8230 = fa_tex_fix(param_2, param_3);\n    vec4 _10748 = base_t;\n    _10748.x = _8230.x;\n    _10748.y = _8230.y;\n    _10748.z = _8230.z;\n    base_t = _10748;\n    vec4 _8244 = (_10748 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10475 = i.world_normal;\n    vec2 _10498 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8279 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8279 * 2.0) - vec3(1.0);\n        bool _8286 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8293;\n        if (_8286)\n        {\n            _8293 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8293 = _8286;\n        }\n        if (_8293)\n        {\n            _10498 = m.xy;\n        }\n        else\n        {\n            vec3 _8302 = m;\n            vec2 _8304 = _8302.xy * fa_mesh_fs_params[6].x;\n            vec3 _10756 = _8302;\n            _10756.x = _8304.x;\n            _10756.y = _8304.y;\n            m = _10756;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10756;\n            _10475 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8334 = fa_tex_fix(param_12, param_13);\n    vec4 _10759 = mrt;\n    _10759.x = _8334.x;\n    _10759.y = _8334.y;\n    _10759.z = _8334.z;\n    mrt = _10759;\n    vec4 _8364 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8364.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8375 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8407 = fa_tex_fix(param_20, param_21);\n    float _10480 = fa_mesh_fs_params[20].x;\n    float _10481 = fa_mesh_fs_params[20].y;\n    float _10484 = fa_mesh_fs_params[20].z;\n    float _10483 = fa_mesh_fs_params[21].w;\n    float _10486 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10480 *= _8375.y;\n            _10481 *= _8375.z;\n            _10483 *= _8364.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10484 *= mrt.x;\n            _10486 *= mrt.w;\n        }\n    }\n    return Surface(_8244.xyz, _8244.w, _10475, clamp(fa_mesh_fs_params[5].x * _8334.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8334.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8375.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8407), _10480, _10481, fa_mesh_fs_params[21].xyz, _10483, _10484, fa_mesh_fs_params[20].w, _10486, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10498);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1845 = rect.zw - rect.xy;\n    vec2 _1849 = _1845 * atlas;\n    vec2 _1853 = ddx * _1849;\n    vec2 _1857 = ddy * _1849;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1845), clamp(0.5 * log2(max(max(dot(_1853, _1853), dot(_1857, _1857)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1890 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1897;\n    if (!_1890)\n    {\n        _1897 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1897 = _1890;\n    }\n    if (_1897)\n    {\n        return;\n    }\n    vec3 _1903 = dFdx(world_pos);\n    vec3 _1906 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1910 = fa_cluster_texel(param);\n    int _1914 = int(_1910.w);\n    if (_1914 < 1)\n    {\n        return;\n    }\n    int _1924 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1924;\n    vec4 _1928 = fa_light_texel(param_1);\n    vec2 _1931 = _1928.yz;\n    int _1935 = int(_1928.w);\n    int param_2 = _1924 + 1;\n    vec4 _1940 = fa_light_texel(param_2);\n    float _1941 = _1940.x;\n    int _1947 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1951 = int(_1910.z);\n    vec3 _2216;\n    for (int k = 0; k < _1914; k++)\n    {\n        int _1964 = _1951 + k;\n        int param_3 = _1935 + (_1964 >> 2);\n        int _1981 = (_1924 + 2) + (int(fa_light_texel(param_3)[_1964 & 3]) * 7);\n        int param_4 = _1981 + 6;\n        vec4 _1986 = fa_light_texel(param_4);\n        if (((int(_1986.w + 0.5) >> _1947) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1981;\n        vec4 _2001 = fa_light_texel(param_5);\n        int param_6 = _1981 + 1;\n        vec4 _2006 = fa_light_texel(param_6);\n        int param_7 = _1981 + 2;\n        vec4 _2011 = fa_light_texel(param_7);\n        vec3 _2014 = _2001.xyz;\n        float _2019 = dot(_2014, world_pos) + _2001.w;\n        vec3 _2021 = _2006.xyz;\n        float _2026 = dot(_2021, world_pos) + _2006.w;\n        vec3 _2028 = _2011.xyz;\n        float _2033 = dot(_2028, world_pos) + _2011.w;\n        bool _2038 = abs(_2019) > 0.5;\n        bool _2046;\n        if (!_2038)\n        {\n            _2046 = abs(_2026) > 0.5;\n        }\n        else\n        {\n            _2046 = _2038;\n        }\n        bool _2054;\n        if (!_2046)\n        {\n            _2054 = abs(_2033) > 0.5;\n        }\n        else\n        {\n            _2054 = _2046;\n        }\n        if (_2054)\n        {\n            continue;\n        }\n        float _2069 = clamp(dot(geo_normal, normalize(_2028)) * _1986.z, 0.0, 1.0);\n        if (_2069 <= 0.0)\n        {\n            continue;\n        }\n        float _2089 = (clamp((0.5 - abs(_2033)) * 10.0, 0.0, 1.0) * _2069) * _1986.x;\n        vec2 _2097 = vec2(_2019 + 0.5, 0.5 - _2026);\n        vec2 _2107 = vec2(dot(_2014, _1903), dot(_2021, _1903));\n        vec2 _2117 = vec2(dot(_2014, _1906), dot(_2021, _1906));\n        int param_8 = _1981 + 5;\n        vec4 _2122 = fa_light_texel(param_8);\n        int param_9 = _1981 + 3;\n        vec4 _2127 = fa_light_texel(param_9);\n        int param_10 = _1981 + 4;\n        vec4 _2132 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2122.xyz;\n        bool _2142 = _2127.z > _2127.x;\n        if (_2142)\n        {\n            vec4 param_11 = _2127;\n            vec2 param_12 = _2097;\n            vec2 param_13 = _1931;\n            vec2 param_14 = _2107;\n            vec2 param_15 = _2117;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1941 > 0.5) && (_1941 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2168 = fa_dc_to_linear(param_16);\n                vec4 _10575 = tx;\n                _10575.x = _2168.x;\n                _10575.y = _2168.y;\n                _10575.z = _2168.z;\n                tx = _10575;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2089 * tex_a) * _2122.w, 0.0, 1.0)));\n        if (_2132.z > _2132.x)\n        {\n            vec4 param_17 = _2132;\n            vec2 param_18 = _2097;\n            vec2 param_19 = _1931;\n            vec2 param_20 = _2107;\n            vec2 param_21 = _2117;\n            vec4 _2212 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1941 > 1.5)\n            {\n                vec3 param_22 = _2212.xyz;\n                vec3 _2222 = fa_dc_to_srgb(param_22);\n                _2216 = _2222;\n            }\n            else\n            {\n                _2216 = _2212.xyz;\n            }\n            vec3 _2231 = (_2216 * 2.0) - vec3(1.0);\n            vec2 _2236 = _2231.xy * _1986.y;\n            vec3 _2258 = (normalize(_2014) * _2236.x) + (normalize(_2021) * _2236.y);\n            vec3 _2261 = normalize(normal);\n            normal = normalize(mix(_2261, normalize((_2261 * max(_2231.z, 0.0500000007450580596923828125)) + (_2258 - (_2261 * dot(_2261, _2258)))), vec3(clamp(_2089 * (_2142 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4861 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4869 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4872 = int(_4861);\n    int _4875 = int(_4869);\n    float _4885 = _4869 - float(_4875);\n    int _4940 = (_4872 * 9) + _4875;\n    int _4960 = ((_4872 + 1) * 9) + _4875;\n    return mix(mix(_4936[_4940], _4936[_4940 + 1], _4885), mix(_4936[_4960], _4936[_4960 + 1], _4885), _4861 - float(_4872));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10384 = false;\n    float _10385 = 1.0;\n    float _10386 = 1.0;\n    float _10387 = 1.0;\n    float _10388 = 0.0;\n    float _10389 = 0.0;\n    float _10390 = 0.0;\n    float _10391 = 0.0;\n    float _10393 = 1.0;\n    bool _10394 = false;\n    vec3 _10395 = vec3(0.0);\n    float _10396 = 1.0;\n    float _10397 = 1.0;\n    float _10398 = 1.0;\n    float _10399 = 0.0;\n    float _10400 = 0.0;\n    vec3 _10401 = vec3(1.0, 0.0, 0.0);\n    vec3 _10402 = vec3(0.0, 0.0, 1.0);\n    float _10403 = 1.0;\n    float _10404 = 1.0;\n    bool _10405 = false;\n    float _10406 = 0.0;\n    vec3 _10407 = vec3(1.0, 0.0, 0.0);\n    float _10408 = 0.0;\n    float _10409 = 0.0;\n    vec3 _10410 = vec3(1.0);\n    float _10411 = 0.0;\n    float _5020 = clamp(s.specular, 0.0, 1.0);\n    float _5024 = clamp(s.ior, 1.0, 3.0);\n    bool _5029 = (_5020 != 1.0) || (_5024 != 1.5);\n    bool _5038;\n    if (!_5029)\n    {\n        _5038 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5038 = _5029;\n    }\n    if (_5038)\n    {\n        float _5046 = (_5024 - 1.0) / (_5024 + 1.0);\n        f0 = mix(min(vec3(_5046 * _5046) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5020, s.albedo, vec3(metallic));\n        _10385 = mix(_5020, 1.0, metallic);\n        _10384 = true;\n    }\n    float _5073 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5073 > 0.0)\n    {\n        float _5081 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10388 = _5073;\n        _10389 = _5081;\n        float _5088 = _5081 * _5081;\n        _10390 = _5088;\n        _10391 = _5088 * _5088;\n        float _5100 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10393 = _5100;\n        _10386 = 1.0 - (_5073 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5100, 0.0, 1.0), 5.0))));\n        _10384 = true;\n    }\n    vec3 _5119 = max(s.sheen_color, vec3(0.0));\n    float _5128 = max(_5119.x, max(_5119.y, _5119.z));\n    if (_5128 > 0.0)\n    {\n        float _5136 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10394 = true;\n        _10395 = _5119;\n        _10396 = _5136;\n        _10397 = _5136 * _5136;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5136;\n        float _5153 = fa_sheen_albedo(param, param_1);\n        _10399 = _5153;\n        _10398 = 1.0 - min(_5128 * _5153, 1.0);\n        _10384 = true;\n    }\n    _10387 = _10386 * _10398;\n    float _5172 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5172 != 0.0)\n    {\n        vec3 _5187 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5187;\n        if (dot(_5187, _5187) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5199 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5199.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5199.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5199.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5203 = t;\n        vec3 _5204 = normalize(_5203);\n        t = _5204;\n        vec3 _5229 = normalize((_5204 * cos(s.anisotropy_rotation)) + ((cross(n, _5204) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10401 = _5229;\n        _10402 = cross(n, _5229);\n        float _5239 = roughness * roughness;\n        float _5245 = mix(_5239, 1.0, _5172 * _5172);\n        bool _5247 = _5172 > 0.0;\n        _10403 = _5247 ? _5245 : _5239;\n        _10404 = _5247 ? _5239 : _5245;\n        _10400 = _5172;\n        _10384 = true;\n    }\n    float _5264 = clamp(s.hair, 0.0, 1.0);\n    if (_5264 > 0.0)\n    {\n        vec3 _5279 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5279;\n        if (dot(_5279, _5279) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5290 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5290.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5290.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5290.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5294 = t_1;\n        vec3 _5295 = normalize(_5294);\n        t_1 = _5295;\n        vec3 _5304 = cross(n, _5295) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10407 = normalize((t_1 * s.hair_flow.x) + (_5304 * s.hair_flow.y));\n        }\n        else\n        {\n            _10407 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5304 * sin(s.anisotropy_rotation)));\n        }\n        _10405 = true;\n        _10406 = _5264;\n        _10408 = clamp(s.hair_shift, -1.0, 1.0);\n        _10409 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10410 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10411 = clamp(s.hair_wrap, 0.0, 1.0) * _5264;\n        _10384 = true;\n    }\n    return FaLayers(_10384, _10385, _10386, _10387, _10388, _10389, _10390, _10391, i.world_normal, _10393, _10394, _10395, _10396, _10397, _10398, _10399, _10400, _10401, _10402, _10403, _10404, _10405, _10406, _10407, _10408, _10409, _10410, _10411);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4028 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4028;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4674 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4679 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4674 > 0.0005000000237487256526947021484375)\n    {\n        if (_4679)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4674;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4674;\n        }\n    }\n    bool _4730 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4730)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4761 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4761)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4679 || _4730) || _4761)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4048 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4051 = _4048.x;\n    float _4053 = _4048.z;\n    vec2 e = vec2(_4051, _4053);\n    if (_4048.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4053)) * ((_4051 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4051)) * ((_4053 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8530 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8535 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8540 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8545 = fa_light_texel(param_3);\n    bool _8548 = _8545.z < 0.5;\n    bool _8556;\n    if (!_8548)\n    {\n        _8556 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8556 = _8548;\n    }\n    if (_8556)\n    {\n        return vec3(0.0);\n    }\n    float _8563 = max(_8530.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8566 = _8535.xyz;\n    vec3 _8570 = _8530.xyz;\n    vec3 _8574 = (fa_world_pos - _8570) / vec3(_8563);\n    vec3 _8583 = min(_8574 + vec3(0.5), (_8566 - vec3(0.5)) - _8574);\n    float _8592 = min(_8583.x, min(_8583.y, _8583.z));\n    if (!(_8592 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8607 = _8566 - vec3(1.0);\n    vec3 _8608 = clamp(_8574, vec3(0.0), _8607);\n    vec3 _8616 = min(floor(_8608), max(_8566 - vec3(2.0), vec3(0.0)));\n    vec3 _8620 = _8608 - _8616;\n    vec3 _8631 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8563));\n    int _8636 = int(_8540.y + 0.5);\n    float _8641 = 0.3257350027561187744140625 * n.y;\n    float _8645 = 0.3257350027561187744140625 * n.z;\n    float _8649 = 0.3257350027561187744140625 * n.x;\n    float _8656 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8663 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8672 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8679 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8692 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8699 = 8 + int(_8545.w);\n    float _8726;\n    float _8739;\n    float _8753;\n    for (int k = 0; k < _8699; k++)\n    {\n        float _8712 = float(k & 1);\n        float _8716 = float((k >> 1) & 1);\n        float _8720 = float((k >> 2) & 1);\n        if (_8712 > 0.5)\n        {\n            _8726 = _8620.x;\n        }\n        else\n        {\n            _8726 = 1.0 - _8620.x;\n        }\n        if (_8716 > 0.5)\n        {\n            _8739 = _8620.y;\n        }\n        else\n        {\n            _8739 = 1.0 - _8620.y;\n        }\n        if (_8720 > 0.5)\n        {\n            _8753 = _8620.z;\n        }\n        else\n        {\n            _8753 = 1.0 - _8620.z;\n        }\n        float _8763 = (_8726 * _8739) * _8753;\n        if (!(_8763 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8776 = min(_8616 + vec3(_8712, _8716, _8720), _8607);\n        int _8796 = int(((_8540.x + _8776.x) + (_8535.x * (_8776.y + (_8535.y * _8776.z)))) + 0.5);\n        vec2 _8811 = vec2(float(_8796 % _8636) * 10.0, 1024.0 + (float(_8796 / _8636) * 11.0));\n        vec2 param_4 = _8811 + vec2(9.5, 10.5);\n        vec4 _8819 = fa_gi_fetch(param_4);\n        bool _8822 = _8819.y < 0.5;\n        bool _8831;\n        if (!_8822)\n        {\n            _8831 = _8819.x > _8545.y;\n        }\n        else\n        {\n            _8831 = _8822;\n        }\n        if (_8831)\n        {\n            continue;\n        }\n        vec3 _8843 = _8631 - (_8570 + (_8776 * _8563));\n        float _8846 = length(_8843);\n        vec3 _8852 = _8843 / vec3(max(_8846, 9.9999997473787516355514526367188e-05));\n        float _8862 = max(9.9999997473787516355514526367188e-05, (dot(-_8852, n) + 1.0) * 0.5);\n        float w = _8763 * (_8862 * _8862);\n        vec3 param_5 = _8852;\n        vec2 param_6 = (_8811 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8881 = fa_gi_fetch(param_6);\n        float _8888 = _8846 / max(_8540.z, 9.9999997473787516355514526367188e-05);\n        float _8891 = _8881.x;\n        if (_8888 > _8891)\n        {\n            float _8904 = max(_8881.y - (_8891 * _8891), 0.0);\n            float _8909 = _8888 - _8891;\n            float _8918 = _8904 / max(_8904 + (_8909 * _8909), 9.9999999600419720025001879548654e-13);\n            w *= ((_8918 * _8918) * _8918);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8811 + vec2(0.5, 10.5);\n        vec2 param_8 = _8811 + vec2(1.5, 10.5);\n        vec2 param_9 = _8811 + vec2(2.5, 10.5);\n        vec2 param_10 = _8811 + vec2(3.5, 10.5);\n        vec2 param_11 = _8811 + vec2(4.5, 10.5);\n        vec2 param_12 = _8811 + vec2(5.5, 10.5);\n        vec2 param_13 = _8811 + vec2(6.5, 10.5);\n        vec2 param_14 = _8811 + vec2(7.5, 10.5);\n        vec2 param_15 = _8811 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8641)) + (fa_gi_fetch(param_9).xyz * _8645)) + (fa_gi_fetch(param_10).xyz * _8649)) + (fa_gi_fetch(param_11).xyz * _8656)) + (fa_gi_fetch(param_12).xyz * _8663)) + (fa_gi_fetch(param_13).xyz * _8672)) + (fa_gi_fetch(param_14).xyz * _8679)) + (fa_gi_fetch(param_15).xyz * _8692)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8592 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9043;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9043 = _8545.x;\n    }\n    else\n    {\n        _9043 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8540.w * _9043);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9067 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9072 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9077 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9077) && (k < 8); k++)\n    {\n        int param = _9072 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9067;\n        vec3 _9102 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9107 = param_3 * left;\n        acc += (_9102 * _9107);\n        left -= _9107;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9136 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9136;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9178 = vec4(fa_world_pos, 1.0);\n        vec2 _9197 = vec2(dot(fa_mesh_fs_params[26], _9178), dot(fa_mesh_fs_params[27], _9178)) / vec2(max(dot(fa_mesh_fs_params[28], _9178), 9.9999997473787516355514526367188e-05));\n        float _9206;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9206 = (_9197.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9206 = 0.5 - (_9197.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9197.x * 0.5) + 0.5, _9206) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6835;\n    if (fa_lm.z > 0.5)\n    {\n        _6835 = 0.0;\n    }\n    else\n    {\n        _6835 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6846 = _6835 < 1.0;\n    bool _6852;\n    if (_6846)\n    {\n        int param = li;\n        _6852 = fa_light_baked(param);\n    }\n    else\n    {\n        _6852 = _6846;\n    }\n    return _6852 ? _6835 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _863 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _876 = (c - (ru * hx)) - p;\n        vec3 _882 = ru * (2.0 * hx);\n        float _888 = max(dot(_882, _882), 9.9999999392252902907785028219223e-09);\n        float _892 = dot(_876, _882);\n        float t = clamp((-_892) / _888, 0.0, 1.0);\n        if (_863)\n        {\n            float _907 = dot(r, _882);\n            float _913 = _888 - (_907 * _907);\n            if (abs(_913) > (9.9999997473787516355514526367188e-06 * _888))\n            {\n                t = clamp(((dot(r, _876) * _907) - _892) / _913, 0.0, 1.0);\n            }\n        }\n        return (p + _876) + (_882 * t);\n    }\n    vec3 q = p;\n    float _945 = dot(r, axis);\n    bool _953;\n    if (_863)\n    {\n        _953 = abs(_945) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _953 = _863;\n    }\n    if (_953)\n    {\n        float _963 = dot(c - p, axis) / _945;\n        if (_963 > 0.0)\n        {\n            q = p + (r * _963);\n        }\n    }\n    vec3 _976 = q - c;\n    vec2 xy = vec2(dot(_976, ru), dot(_976, uu));\n    if (shape > 0.5)\n    {\n        float _991 = length(xy);\n        if (_991 > hx)\n        {\n            xy *= (hx / _991);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _625 = abs(d);\n    float _627 = _625.x;\n    float _629 = _625.y;\n    bool _630 = _627 >= _629;\n    bool _638;\n    if (_630)\n    {\n        _638 = _627 >= _625.z;\n    }\n    else\n    {\n        _638 = _630;\n    }\n    int _639;\n    if (_638)\n    {\n        _639 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _653;\n        if (_629 >= _625.z)\n        {\n            _653 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _653 = (d.z > 0.0) ? 4 : 5;\n        }\n        _639 = _653;\n    }\n    return _639;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _783 = dot(d, right);\n    float _787 = dot(d, up);\n    float _798;\n    if (((_783 * _783) + (_787 * _787)) > 1.0000000133514319600180897396058e-10)\n    {\n        _798 = atan(_787, _783) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _798 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_798 - floor(_798)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1029 = fa_light_base(param);\n    bool _1033 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1029;\n    vec4 _1037 = fa_light_texel(param_1);\n    int param_2 = _1029 + 1;\n    vec4 _1042 = fa_light_texel(param_2);\n    float _1045 = _1042.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1057 = _1033 && (_1045 > 2.5);\n    fa_light_is_area = _1057;\n    bool _1059 = _1045 < 0.5;\n    vec3 l;\n    if (_1059)\n    {\n        l = normalize(_1037.xyz);\n        if (_1033)\n        {\n            int param_3 = _1029 + 6;\n            vec4 _1073 = fa_light_texel(param_3);\n            if (_1073.z > 0.5)\n            {\n                int param_4 = _1029 + 4;\n                vec4 _1083 = fa_light_texel(param_4);\n                int param_5 = _1029 + 5;\n                vec4 _1088 = fa_light_texel(param_5);\n                vec2 param_6 = _1073.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1083.xyz) * _1083.w, (-dot(world_pos, _1088.xyz)) * _1088.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1118 = _1037.xyz;\n        vec3 _1120 = _1118 - world_pos;\n        vec3 to_light = _1120;\n        float _1123 = length(_1120);\n        float reach = _1123;\n        bool front = true;\n        if (_1057)\n        {\n            int param_8 = _1029 + 7;\n            reach = max(_1123 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1029 + 4;\n            vec4 _1147 = fa_light_texel(param_9);\n            int param_10 = _1029 + 5;\n            vec4 _1152 = fa_light_texel(param_10);\n            int param_11 = _1029 + 6;\n            vec4 _1157 = fa_light_texel(param_11);\n            float _1158 = _1157.w;\n            int param_12 = _1029 + 2;\n            vec3 _1165 = normalize(fa_light_texel(param_12).xyz);\n            bool _1167 = _1158 > 1.5;\n            bool _1175;\n            if (!_1167)\n            {\n                _1175 = dot(_1165, to_light) < 0.0;\n            }\n            else\n            {\n                _1175 = _1167;\n            }\n            front = _1175;\n            vec3 r = vec3(0.0);\n            vec3 _1184 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1188 = dot(n, n) > 0.5;\n            bool _1196;\n            if (_1188)\n            {\n                _1196 = dot(_1184, _1184) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1196 = _1188;\n            }\n            if (_1196)\n            {\n                r = reflect(-normalize(_1184), normalize(n));\n            }\n            vec3 param_13 = _1118;\n            vec3 param_14 = _1165;\n            vec3 param_15 = _1147.xyz;\n            vec3 param_16 = _1152.xyz;\n            float param_17 = _1147.w;\n            float param_18 = _1152.w;\n            float param_19 = _1158;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1232 = length(to_light);\n        dist = _1232;\n        l = to_light / vec3(max(_1232, 9.9999997473787516355514526367188e-05));\n        float _1246 = reach / max(_1037.w, 0.001000000047497451305389404296875);\n        float _1252 = clamp(1.0 - (_1246 * _1246), 0.0, 1.0);\n        float _1254;\n        if (front)\n        {\n            _1254 = _1252 * _1252;\n        }\n        else\n        {\n            _1254 = 0.0;\n        }\n        atten = _1254;\n        bool _1265 = _1045 < 2.5;\n        if ((_1045 > 1.5) && _1265)\n        {\n            int param_22 = _1029 + 2;\n            vec4 _1273 = fa_light_texel(param_22);\n            float _1283 = _1273.w;\n            int param_23 = _1029 + 3;\n            vec4 _1288 = fa_light_texel(param_23);\n            float _1289 = _1288.x;\n            float cos_inner = _1289;\n            if (_1289 > 1.5)\n            {\n                cos_inner = mix(_1283, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1283, cos_inner, dot(-l, normalize(_1273.xyz)));\n        }\n        if (_1033 && (_1045 < 1.5))\n        {\n            int param_24 = _1029 + 6;\n            vec4 _1313 = fa_light_texel(param_24);\n            if (_1313.z > 0.5)\n            {\n                vec3 _1321 = -to_light;\n                int param_25 = _1029 + 4;\n                int param_26 = _1029 + 5;\n                vec3 _1335 = fa_light_texel(param_25).xyz;\n                vec3 _1339 = fa_light_texel(param_26).xyz;\n                vec3 _1348 = vec3(dot(_1321, _1335), dot(_1321, _1339), dot(_1321, cross(_1335, _1339)));\n                vec3 param_27 = _1348;\n                int _1352 = fa_cube_face(param_27);\n                int param_28 = _1352;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1379 = vec2(dot(_1348, cross(param_29, param_30)), dot(_1348, param_30)) / vec2(max(dot(_1348, param_29), 9.9999997473787516355514526367188e-05));\n                int _1383 = _1352 / 3;\n                vec2 param_31 = _1313.xy + (vec2(float(_1352 - (_1383 * 3)), float(_1383)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1379.x), 0.5 - (0.5 * _1379.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1029 + 7;\n            vec4 _1413 = fa_light_texel(param_33);\n            if (_1413.z > 0.5)\n            {\n                int param_34 = _1029 + 2;\n                int param_35 = _1029 + 4;\n                int param_36 = _1029 + 5;\n                vec2 param_37 = _1413.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1033 && _1265)\n            {\n                int param_42 = _1029 + 6;\n                vec4 _1460 = fa_light_texel(param_42);\n                int param_43 = _1029 + 7;\n                vec4 _1465 = fa_light_texel(param_43);\n                bool _1468 = _1460.z > 0.5;\n                bool _1475;\n                if (!_1468)\n                {\n                    _1475 = _1465.z > 0.5;\n                }\n                else\n                {\n                    _1475 = _1468;\n                }\n                if (_1475)\n                {\n                    int param_44 = _1029 + 2;\n                    vec4 _1482 = fa_light_texel(param_44);\n                    vec3 _1486 = normalize(_1482.xyz);\n                    int param_45 = _1029 + 4;\n                    vec4 _1491 = fa_light_texel(param_45);\n                    int param_46 = _1029 + 5;\n                    vec4 _1496 = fa_light_texel(param_46);\n                    if (_1468)\n                    {\n                        vec3 _1504 = -to_light;\n                        float _1511 = _1482.w;\n                        float _1527 = 0.5 / max(dot(_1504, _1486) * (sqrt(max(1.0 - (_1511 * _1511), 0.0)) / max(_1511, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1460.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1504, _1491.xyz) * _1527), 0.5 - (dot(_1504, _1496.xyz) * _1527));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1465.z > 0.5)\n                    {\n                        vec2 param_49 = _1465.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1486;\n                        vec3 param_52 = _1491.xyz;\n                        vec3 param_53 = _1496.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10372 = _1042.xyz * atten;\n    if (_1033)\n    {\n        _10372 *= fa_light_tint;\n    }\n    int _1596;\n    if (_1059)\n    {\n        _1596 = 0;\n    }\n    else\n    {\n        _1596 = ((_1045 > 1.5) && (_1045 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10372, atten, 1.0, dist, _1596);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2328;\n    if (i == 0)\n    {\n        _2328 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2344;\n        if (i == 1)\n        {\n            _2344 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2352;\n            if (i == 2)\n            {\n                _2352 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2352 = fa_shadows[24].w;\n            }\n            _2344 = _2352;\n        }\n        _2328 = _2344;\n    }\n    return _2328;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2385 = fa_shadow_depth(param, param_1);\n    float _2389;\n    if (conv.x < 0.5)\n    {\n        _2389 = _2385;\n    }\n    else\n    {\n        _2389 = (conv.y * conv.z) / (conv.z - (_2385 * (conv.z - conv.y)));\n    }\n    return _2389;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2435 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2441 = vec2(cos(_2435), sin(_2435));\n    vec2 dir = _2441;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2450;\n        if (k < 0.0)\n        {\n            _2450 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2450 = k;\n        }\n        float _2469 = clamp((_2450 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2488 = sqrt((float(i) + 0.5) * 0.0625) * _2469;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2488));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2502 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2502 < (zr - (_2488 * plane)))\n            {\n                sum += _2502;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2530 = sum / cnt;\n        float _2540;\n        if (k < 0.0)\n        {\n            _2540 = (-k) / max(_2530, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2540 = k;\n        }\n        radius = clamp(((max(zr - _2530, 0.0) * unit) * _2540) / texel_m, 1.5, 16.0);\n        dir = _2441;\n    }\n    float lit = 0.0;\n    int _2566 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2566; i_1++)\n    {\n        float _2585 = sqrt((float(i_1) + 0.5) / float(_2566)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2585));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2585 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2566);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2631 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2636 = clamp(dot(n, l), 0.0, 1.0);\n    float _2642 = sqrt(1.0 - (_2636 * _2636));\n    float _2650 = min(_2642 / max(_2636, 0.20000000298023223876953125), 4.0);\n    float _2655;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2655 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2655 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2680 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2655 * _2642)), 1.0);\n    float _2687 = _2680.x;\n    bool _2690 = _2687 < fa_shadows[ci * 1 + 16].x;\n    bool _2699;\n    if (!_2690)\n    {\n        _2699 = _2687 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2699 = _2690;\n    }\n    bool _2708;\n    if (!_2699)\n    {\n        _2708 = _2680.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2708 = _2699;\n    }\n    bool _2717;\n    if (!_2708)\n    {\n        _2717 = _2680.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2717 = _2708;\n    }\n    bool _2724;\n    if (!_2717)\n    {\n        _2724 = _2680.z > 1.0;\n    }\n    else\n    {\n        _2724 = _2717;\n    }\n    if (_2724)\n    {\n        return -1.0;\n    }\n    float _2732;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2732 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2732 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2680.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2680.z - ((_2732 * (1.0 + (0.5 * _2650))) / _2631);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2631;\n    float param_5 = _2631 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2650, 3.0)) * 0.5) / _2631;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3110 = int(fa_shadows[25].x + 0.5);\n    if (_3110 < 1)\n    {\n        return 1.0;\n    }\n    float _3125 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3110 - 1;\n    if (_3125 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3137 = _3110 > 1;\n    bool _3144;\n    if (_3137)\n    {\n        _3144 = _3125 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3144 = _3137;\n    }\n    if (_3144)\n    {\n        ci = 1;\n    }\n    bool _3148 = _3110 > 2;\n    bool _3155;\n    if (_3148)\n    {\n        _3155 = _3125 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        ci = 2;\n    }\n    bool _3159 = _3110 > 3;\n    bool _3166;\n    if (_3159)\n    {\n        _3166 = _3125 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3166 = _3159;\n    }\n    if (_3166)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3177 = min(_3110, 4);\n    float _3218;\n    for (int c = ci; c < _3177; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3197 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3197;\n            break;\n        }\n        if (_3197 < 0.0)\n        {\n            continue;\n        }\n        s = _3197;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3218 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3218 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3237 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3218, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3125 - (fa_shadow_split_at(param_7) - _3237)) / _3237, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3269;\n        if ((ci + 1) < _3110)\n        {\n            _3269 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3269 = 1.0;\n        }\n        s = mix(s, _3269, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3377 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3383;\n    if (_3377)\n    {\n        _3383 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3383 = _3377;\n    }\n    if (_3383)\n    {\n        float _3397 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3405 = vec4(fa_world_pos, 1.0);\n        float _3411 = dot(fa_mesh_fs_params[28], _3405);\n        if (_3411 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3430 = vec2(dot(fa_mesh_fs_params[26], _3405), dot(fa_mesh_fs_params[27], _3405)) / vec2(_3411);\n            float _3435 = (_3430.x * 0.5) + 0.5;\n            float _3439;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3439 = (_3430.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3439 = 0.5 - (_3430.y * 0.5);\n            }\n            bool _3455 = _3435 >= 0.0;\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3435 < 1.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3439 >= 0.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            bool _3473;\n            if (_3467)\n            {\n                _3473 = _3439 < 1.0;\n            }\n            else\n            {\n                _3473 = _3467;\n            }\n            if (_3473)\n            {\n                vec4 _3498 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3435, _3439) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3501 = _3498.w > 0.5;\n                bool _3517;\n                if (_3501)\n                {\n                    _3517 = abs(_3397 - _3498.x) <= (((0.00200000009499490261077880859375 * _3397) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3517 = _3501;\n                }\n                if (_3517)\n                {\n                    rt_hit = true;\n                    rt_vis = _3498.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3524 = !rt_hit;\n    bool _3531;\n    if (!_3524)\n    {\n        _3531 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3531 = _3524;\n    }\n    if (_3531)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3547;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3547 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3547 = rt_vis;\n        }\n        return _3547;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3570 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3573 = _3570.w > 0.5;\n    bool _3583;\n    if (_3573)\n    {\n        _3583 = abs(d - _3570.x) <= tol;\n    }\n    else\n    {\n        _3583 = _3573;\n    }\n    if (_3583)\n    {\n        best = min(best, mod(floor(_3570.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2790 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2810 = fa_light_texel(param);\n    float _2811 = _2810.x;\n    if (_2811 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2820 = int(_2811 + 0.5);\n    int param_1 = _2820;\n    vec4 _2824 = fa_light_texel(param_1);\n    int param_2 = _2820 + 1;\n    vec4 _2829 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2832 = _2824.y;\n    if (_2832 > 0.0)\n    {\n        float _2849 = 1.0 - smoothstep(0.75 * _2832, _2832, length(world - fa_shadows[27].xyz));\n        fade = _2849;\n        if (_2849 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2824.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2873 = (_2820 + 2) + (face * 6);\n    int param_4 = _2873;\n    int param_5 = _2873 + 1;\n    int param_6 = _2873 + 3;\n    vec4 _2887 = fa_light_texel(param_6);\n    int param_7 = _2873 + 4;\n    vec4 _2892 = fa_light_texel(param_7);\n    int param_8 = _2873 + 5;\n    vec4 _2897 = fa_light_texel(param_8);\n    float _2909 = _2897.x * max(dot(_2887, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2914 = clamp(dot(n, l), 0.0, 1.0);\n    float _2937 = clamp(dot(n, _2887.xyz), -1.0, 1.0);\n    float _2956 = min(sqrt(1.0 - (_2937 * _2937)) / max(abs(dot(n, world - lpos)) / max(dot(_2887, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2959 = _2829.y;\n    float _2961;\n    if (_2959 > 0.0)\n    {\n        _2961 = _2959;\n    }\n    else\n    {\n        _2961 = 1.5 * _2909;\n    }\n    vec4 _2981 = vec4(world + (n * (_2961 * sqrt(1.0 - (_2914 * _2914)))), 1.0);\n    float _2985 = dot(_2887, _2981);\n    float _2988 = _2897.y;\n    if (_2985 < _2988)\n    {\n        return 1.0;\n    }\n    vec2 _3003 = vec2(dot(fa_light_texel(param_4), _2981), dot(fa_light_texel(param_5), _2981)) / vec2(_2985);\n    float _3005 = _3003.x;\n    bool _3008 = _3005 < _2892.x;\n    bool _3017;\n    if (!_3008)\n    {\n        _3017 = _3005 > _2892.z;\n    }\n    else\n    {\n        _3017 = _3008;\n    }\n    bool _3026;\n    if (!_3017)\n    {\n        _3026 = _3003.y < _2892.y;\n    }\n    else\n    {\n        _3026 = _3017;\n    }\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3003.y > _2892.w;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    if (_3035)\n    {\n        return 1.0;\n    }\n    float _3041 = _2829.x;\n    float _3043;\n    if (_3041 > 0.0)\n    {\n        _3043 = _3041;\n    }\n    else\n    {\n        _3043 = 1.5 * _2909;\n    }\n    vec2 param_9 = _3003;\n    vec4 param_10 = _2892;\n    float param_11 = _2985 - (_3043 * (1.0 + (0.5 * _2956)));\n    float param_12 = _2909;\n    float param_13 = 1.0;\n    float param_14 = _2897.z * 0.25;\n    float param_15 = (_2909 * min(_2956, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2988, _2897.z);\n    int param_17 = int(_2824.z + 0.5);\n    float param_18 = _2824.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3603 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    bool _3615;\n    if (_3609)\n    {\n        _3615 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3615 = _3609;\n    }\n    if (_3615)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3627 = fa_light_texel(param);\n        float _3628 = _3627.z;\n        if (_3628 > 0.5)\n        {\n            traced = true;\n            float _3641 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3647 = ((0.00200000009499490261077880859375 * _3641) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3653 = vec4(world, 1.0);\n            float _3658 = dot(fa_mesh_fs_params[28], _3653);\n            if (_3658 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3675 = vec2(dot(fa_mesh_fs_params[26], _3653), dot(fa_mesh_fs_params[27], _3653)) / vec2(_3658);\n                float _3680 = (_3675.x * 0.5) + 0.5;\n                float _3684;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3684 = (_3675.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3684 = 0.5 - (_3675.y * 0.5);\n                }\n                bool _3700 = _3680 >= 0.0;\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3680 < 1.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3684 >= 0.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                bool _3718;\n                if (_3712)\n                {\n                    _3718 = _3684 < 1.0;\n                }\n                else\n                {\n                    _3718 = _3712;\n                }\n                if (_3718)\n                {\n                    ivec2 _3725 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3736 = clamp(ivec2(vec2(_3680, _3684) * fa_mesh_fs_params[24].zw), ivec2(0), _3725 - ivec2(1));\n                    float _3740;\n                    if (_3628 < 1.5)\n                    {\n                        _3740 = 1.0;\n                    }\n                    else\n                    {\n                        _3740 = (_3628 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3755 = texelFetch(fa_screen_tex_fa_shadow_smp, _3736, 0);\n                    bool _3758 = _3755.w > 0.5;\n                    bool _3768;\n                    if (_3758)\n                    {\n                        _3768 = abs(_3641 - _3755.x) <= _3647;\n                    }\n                    else\n                    {\n                        _3768 = _3758;\n                    }\n                    if (_3768)\n                    {\n                        best = mod(floor(_3755.z / _3740), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3736 + ivec2(-1);\n                        ivec2 param_2 = _3725;\n                        float param_3 = _3641;\n                        float param_4 = _3647;\n                        float param_5 = _3740;\n                        float param_6 = best;\n                        float _3794 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3794;\n                        ivec2 param_7 = _3736 + ivec2(0, -1);\n                        ivec2 param_8 = _3725;\n                        float param_9 = _3641;\n                        float param_10 = _3647;\n                        float param_11 = _3740;\n                        float param_12 = _3794;\n                        float _3809 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3809;\n                        ivec2 param_13 = _3736 + ivec2(1, -1);\n                        ivec2 param_14 = _3725;\n                        float param_15 = _3641;\n                        float param_16 = _3647;\n                        float param_17 = _3740;\n                        float param_18 = _3809;\n                        float _3824 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3824;\n                        ivec2 param_19 = _3736 + ivec2(-1, 0);\n                        ivec2 param_20 = _3725;\n                        float param_21 = _3641;\n                        float param_22 = _3647;\n                        float param_23 = _3740;\n                        float param_24 = _3824;\n                        float _3839 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3839;\n                        ivec2 param_25 = _3736 + ivec2(1, 0);\n                        ivec2 param_26 = _3725;\n                        float param_27 = _3641;\n                        float param_28 = _3647;\n                        float param_29 = _3740;\n                        float param_30 = _3839;\n                        float _3854 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3854;\n                        ivec2 param_31 = _3736 + ivec2(-1, 1);\n                        ivec2 param_32 = _3725;\n                        float param_33 = _3641;\n                        float param_34 = _3647;\n                        float param_35 = _3740;\n                        float param_36 = _3854;\n                        float _3869 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3869;\n                        ivec2 param_37 = _3736 + ivec2(0, 1);\n                        ivec2 param_38 = _3725;\n                        float param_39 = _3641;\n                        float param_40 = _3647;\n                        float param_41 = _3740;\n                        float param_42 = _3869;\n                        float _3884 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3884;\n                        ivec2 param_43 = _3736 + ivec2(1);\n                        ivec2 param_44 = _3725;\n                        float param_45 = _3641;\n                        float param_46 = _3647;\n                        float param_47 = _3740;\n                        float param_48 = _3884;\n                        float _3899 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3899;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3902 = !traced;\n    bool _3909;\n    if (!_3902)\n    {\n        _3909 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3909 = _3902;\n    }\n    if (_3909)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6049 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6056;\n    if (!_6049)\n    {\n        _6056 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6056 = _6049;\n    }\n    if (_6056)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6069 = fa_light_texel(param);\n    float _6070 = _6069.y;\n    float len = _6070;\n    if (_6070 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6082 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6091 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6082);\n    if (_6091 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6097 = len;\n    float _6100 = min(_6097, 0.89999997615814208984375 * dist);\n    len = _6100;\n    float _6105 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6082);\n    float _6110 = _6105 + (0.5 * _6100);\n    vec3 _6116 = world + (gn * _6105);\n    float _6118 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6179;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6133 = (float(k) + _6118) * 0.083333335816860198974609375;\n        vec3 _6141 = _6116 + (l * (_6133 * len));\n        vec4 _6147 = vec4(_6141, 1.0);\n        float _6152 = dot(fa_mesh_fs_params[28], _6147);\n        if (_6152 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6170 = vec2(dot(fa_mesh_fs_params[26], _6147), dot(fa_mesh_fs_params[27], _6147)) / vec2(_6152);\n        float _6174 = _6170.x * 0.5;\n        float _6175 = _6174 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6179 = (_6170.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6179 = 0.5 - (_6170.y * 0.5);\n        }\n        bool _6195 = _6175 < 0.0;\n        bool _6202;\n        if (!_6195)\n        {\n            _6202 = _6175 >= 1.0;\n        }\n        else\n        {\n            _6202 = _6195;\n        }\n        bool _6209;\n        if (!_6202)\n        {\n            _6209 = _6179 < 0.0;\n        }\n        else\n        {\n            _6209 = _6202;\n        }\n        bool _6216;\n        if (!_6209)\n        {\n            _6216 = _6179 >= 1.0;\n        }\n        else\n        {\n            _6216 = _6209;\n        }\n        if (_6216)\n        {\n            break;\n        }\n        vec4 _6240 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6175, _6179) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6240.w < 0.5)\n        {\n            continue;\n        }\n        float _6258 = (dot(fa_mesh_fs_params[29].xyz, _6141) + fa_mesh_fs_params[29].w) - _6240.x;\n        if ((_6258 > _6105) && (_6258 < _6110))\n        {\n            occ = max(occ, (1.0 - (_6133 * _6133)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6175, 0.5 - _6174), min(_6179, 1.0 - _6179))));\n        }\n    }\n    return 1.0 - (occ * _6091);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6920 = fa_baked_keep(param);\n    if (_6920 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6946 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10455 = _6946.color;\n    float _10456 = _6946.attenuation;\n    float _10457 = _6946.shadow;\n    bool _6949 = _6946.type == 0;\n    if (_6949 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6946.direction;\n        float _6960 = fa_shadow_factor(param_5, param_6);\n        _10457 = _6960;\n        _10455 *= _6960;\n    }\n    else\n    {\n        bool _6971 = _6946.type != 0;\n        bool _6977;\n        if (_6971)\n        {\n            _6977 = _10456 > 0.0;\n        }\n        else\n        {\n            _6977 = _6971;\n        }\n        if (_6977)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6946.direction;\n            float _6996 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10457 = _6996;\n            _10455 *= _6996;\n        }\n    }\n    bool _7006 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7012;\n    if (_7006)\n    {\n        _7012 = _10456 > 0.0;\n    }\n    else\n    {\n        _7012 = _7006;\n    }\n    if (_7012)\n    {\n        float _7019;\n        if (_6949)\n        {\n            _7019 = 1000000000.0;\n        }\n        else\n        {\n            _7019 = _6946._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6946.direction;\n        float param_18 = _7019;\n        float _7037 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10457 *= _7037;\n        _10455 *= _7037;\n    }\n    float _7050 = _10456;\n    float _7051 = _7050 * _6920;\n    _10456 = _7051;\n    vec3 _7055 = _10455;\n    vec3 _7056 = _7055 * _6920;\n    _10455 = _7056;\n    return LightSample(_6946.direction, _7056, _7051, _10457, _6946._distance, _6946.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7090 = v - (n * dot(v, n));\n    vec3 t = _7090;\n    float _7094 = dot(_7090, _7090);\n    float l2 = _7094;\n    if (_7094 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7104;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7104 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7104 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7104;\n        l2 = dot(_7104, _7104);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7491;\n    if ((j == 0) || (j == 7))\n    {\n        _7491 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7501;\n        if ((j == 3) || (j == 4))\n        {\n            _7501 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7501 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7491 = _7501;\n    }\n    float _7522;\n    if ((j == 1) || (j == 2))\n    {\n        _7522 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7531;\n        if ((j == 5) || (j == 6))\n        {\n            _7531 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7531 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7522 = _7531;\n    }\n    return (pc + (ex * _7491)) + (ey * _7522);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7139 = dot(a, a);\n    float _7143 = dot(b, b);\n    if ((_7139 < 1.0000000195414813782625560981111e-24) || (_7143 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7157 = a * inversesqrt(_7139);\n    vec3 _7162 = b * inversesqrt(_7143);\n    float _7166 = dot(_7157, _7162);\n    float _7169 = abs(_7166);\n    float g = (((((((((((0.0416471660137176513671875 * _7169) - 0.1924748718738555908203125) * _7169) + 0.4179156124591827392578125) * _7169) - 0.616057217121124267578125) * _7169) + 0.777722418308258056640625) * _7169) - 0.999542415142059326171875) * _7169) + 1.570791721343994140625;\n    if (_7166 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7166 * _7166), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7157, _7162) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7226 = a.z > 0.0;\n    bool _7230 = b.z > 0.0;\n    if (_7226 && _7230)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7226 != _7230)\n        {\n            vec3 _7265 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7265.z = 0.0;\n            if (_7226)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7265;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7265;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7265;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7265;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7314 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7340 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7366 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7392 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7314;\n    vec3 param_1 = _7340;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7340;\n    vec3 param_7 = _7366;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7366;\n    vec3 param_13 = _7392;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7392;\n    vec3 param_19 = _7314;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7560 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7578;\n    for (int k = 0; k < (2 * _7560); k++)\n    {\n        bool _7575 = k >= _7560;\n        if (_7575)\n        {\n            _7578 = k - _7560;\n        }\n        else\n        {\n            _7578 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7560 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7624 = 2 * _7578;\n            int param_4 = _7624 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7624 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7624 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7661 = bvec4(_7575);\n        vec4 param_16 = vec4(_7661.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7661.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7661.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7661.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7672 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7575)\n        {\n            vec2 _10725 = sum;\n            _10725.y = _10725.y + _7672;\n            sum = _10725;\n        }\n        else\n        {\n            vec2 _10728 = sum;\n            _10728.x = _10728.x + _7672;\n            sum = _10728;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7696 = fa_light_base(param);\n    int param_1 = _7696;\n    int param_2 = _7696 + 1;\n    int param_3 = _7696 + 2;\n    int param_4 = _7696 + 4;\n    vec4 _7718 = fa_light_texel(param_4);\n    int param_5 = _7696 + 5;\n    vec4 _7723 = fa_light_texel(param_5);\n    int param_6 = _7696 + 6;\n    vec4 _7728 = fa_light_texel(param_6);\n    float _7729 = _7728.w;\n    vec3 _7734 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7736 = _7729 < 1.5;\n    bool _7743;\n    if (_7736)\n    {\n        _7743 = dot(normalize(fa_light_texel(param_3).xyz), _7734) >= 0.0;\n    }\n    else\n    {\n        _7743 = _7736;\n    }\n    if (_7743)\n    {\n        return vec3(0.0);\n    }\n    bool _7752 = (_7729 > 0.5) && _7736;\n    float _7756 = _7752 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7759 = _7718.xyz;\n    float _7761 = _7718.w;\n    vec3 _7767 = _7723.xyz;\n    float _7769 = _7723.w;\n    vec3 up = _7767 * (_7769 * _7756);\n    float _7775;\n    if (_7752)\n    {\n        _7775 = (3.1415927410125732421875 * _7761) * _7761;\n    }\n    else\n    {\n        _7775 = (4.0 * _7761) * _7769;\n    }\n    if (_7729 > 1.5)\n    {\n        vec3 _7801 = cross(_7759, -_7734);\n        vec3 perp = _7801;\n        float _7805 = dot(_7801, _7801);\n        vec3 _7808;\n        if (_7805 > 1.0000000133514319600180897396058e-10)\n        {\n            _7808 = perp * inversesqrt(_7805);\n        }\n        else\n        {\n            _7808 = _7767;\n        }\n        perp = _7808;\n        up = _7808 * _7769;\n    }\n    float _7829 = max(_7775, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7839 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7839;\n    vec3 param_10 = n;\n    vec3 param_11 = _7734;\n    vec3 param_12 = _7839;\n    vec3 param_13 = n;\n    vec3 param_14 = _7759 * (_7761 * _7756);\n    vec3 param_15 = _7839;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7870 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7870;\n    vec2 param_21 = _7870 + vec2(64.0, 0.0);\n    vec4 _7880 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7729;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7892 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7892.x) + (((f0 * _7880.x) + ((vec3(f90) - f0) * _7880.y)) * _7892.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7734, _7734)) + _7829) / _7829) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5660 = 1.0 / alpha;\n    return ((2.0 + _5660) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5660)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5695 = max(dot(L.nc, l), 0.0);\n    float _5701 = max(dot(L.nc, h), 0.0);\n    float _5710 = ((_5701 * _5701) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5710) * _5710)) * (0.5 / max(mix((2.0 * _5695) * L.coat_ndv, _5695 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5695)) * _5695;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7929;\n    if (L.sheen_on)\n    {\n        _7929 = L.sheen_scale;\n    }\n    else\n    {\n        _7929 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7929);\n    vec3 _7942 = normalize(l + v);\n    int param = li;\n    vec3 _7953 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7962 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7942), 0.0);\n        float param_3 = _7962;\n        float param_4 = ndv;\n        result += ((L.sheen * _7953) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7962)) * _7962) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7942;\n        float param_8 = max(dot(v, _7942), 0.0);\n        result += (_7953 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5563 = tdh / at;\n    float _5567 = bdh / ab;\n    float _5579 = ((_5563 * _5563) + (_5567 * _5567)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5579) * _5579);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5763 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5767 = max(_5763 * 0.25, 1.0);\n    float _5789 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5793 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5789) * pow(sqrt(max(1.0 - (_5789 * _5789), 0.0)), _5763)) * (_5763 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5793) * pow(sqrt(max(1.0 - (_5793 * _5793), 0.0)), _5767)) * (_5767 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5840 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5853 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5919 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5919) * _5919);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5853 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5840);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5853;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5853 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5840, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5840));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4825 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4828 = _4825.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4828 * _4828, exp2((-9.27999973297119140625) * ndv)) * _4828) + _4825.y)) + _4825.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4268 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4275 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4282 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4288 = dot(bx.xyz, d);\n    float _4292 = dot(by.xyz, d);\n    float _4296 = dot(bz.xyz, d);\n    float _4302;\n    if (_4288 > 9.9999999747524270787835121154785e-07)\n    {\n        _4302 = (1.0 - _4268) / _4288;\n    }\n    else\n    {\n        float _4316;\n        if (_4288 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4316 = ((-1.0) - _4268) / _4288;\n        }\n        else\n        {\n            _4316 = 1000000015047466219876688855040.0;\n        }\n        _4302 = _4316;\n    }\n    float tx = _4302;\n    float _4333;\n    if (_4292 > 9.9999999747524270787835121154785e-07)\n    {\n        _4333 = (1.0 - _4275) / _4292;\n    }\n    else\n    {\n        float _4346;\n        if (_4292 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4346 = ((-1.0) - _4275) / _4292;\n        }\n        else\n        {\n            _4346 = 1000000015047466219876688855040.0;\n        }\n        _4333 = _4346;\n    }\n    float ty = _4333;\n    float _4362;\n    if (_4296 > 9.9999999747524270787835121154785e-07)\n    {\n        _4362 = (1.0 - _4282) / _4296;\n    }\n    else\n    {\n        float _4375;\n        if (_4296 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4375 = ((-1.0) - _4282) / _4296;\n        }\n        else\n        {\n            _4375 = 1000000015047466219876688855040.0;\n        }\n        _4362 = _4375;\n    }\n    float _4387 = tx;\n    float _4390 = (_4387 > 0.0) ? _4387 : 1000000015047466219876688855040.0;\n    tx = _4390;\n    float _4391 = ty;\n    float _4394 = (_4391 > 0.0) ? _4391 : 1000000015047466219876688855040.0;\n    ty = _4394;\n    float _4404 = min(_4390, min(_4394, (_4362 > 0.0) ? _4362 : 1000000015047466219876688855040.0));\n    if (_4404 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4420 = (fa_world_pos + (d * _4404)) - posw.xyz;\n    vec3 _4425;\n    if (dot(_4420, _4420) > 1.0000000133514319600180897396058e-10)\n    {\n        _4425 = normalize(_4420);\n    }\n    else\n    {\n        _4425 = d;\n    }\n    return _4425;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4100;\n    if (lv == 0)\n    {\n        _4100 = 0.0;\n    }\n    else\n    {\n        _4100 = res + 2.0;\n    }\n    float _4110;\n    if (lv == 0)\n    {\n        _4110 = 0.0;\n    }\n    else\n    {\n        _4110 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4100, _4110)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4156;\n    if (res > 64.5)\n    {\n        _4156 = 5.0;\n    }\n    else\n    {\n        _4156 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4171 = clamp(rough, 0.0, 1.0) * (_4156 - 1.0);\n    int _4178 = int(min(floor(_4171), _4156 - 2.0));\n    float _4183 = _4171 - float(_4178);\n    vec3 param = d;\n    vec2 _4187 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4178;\n    vec2 param_4 = _4187;\n    vec3 _4197 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4183 < 0.00200000009499490261077880859375)\n    {\n        return _4197;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4178 + 1;\n    vec2 param_8 = _4187;\n    return mix(_4197, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4183));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4443 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4447 = _4443 > 0.0005000000237487256526947021484375;\n    bool _4454;\n    if (_4447)\n    {\n        _4454 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4454 = _4447;\n    }\n    if (_4454)\n    {\n        float _4460 = rough * rough;\n        float _4491 = 0.60000002384185791015625 * _4460;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4460)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4491, 0.0500000007450580596923828125 + _4491, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4460 * 0.60000002384185791015625)) * _4443;\n    }\n    vec4 _4555;\n    vec4 _4576;\n    vec4 _4590;\n    vec4 _4604;\n    vec4 _4618;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4443;\n        bool _4545;\n        if (_4447)\n        {\n            _4545 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4545 = _4447;\n        }\n        bool run = _4545;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4555 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4555 = fa_mesh_fs_params[47];\n            }\n            origin = _4555.xy;\n            res = _4555.z;\n            wgt = _4555.w;\n            run = _4555.w > 0.0;\n            if (t == 1)\n            {\n                _4576 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4576 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4590 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4590 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4604 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4604 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4618 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4618 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4576;\n                vec4 param_2 = _4590;\n                vec4 param_3 = _4604;\n                vec4 param_4 = _4618;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5383 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5383, _5383) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5383), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5411;\n            if (L.aniso >= 0.0)\n            {\n                _5411 = L.b;\n            }\n            else\n            {\n                _5411 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5411, v), _5411), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5442 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5442.x) + (vec3(L.f90) * _5442.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5512 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5512.x) + _5512.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6362 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6366 = fa_xm_origin(param_1);\n    vec2 _6372 = (uv * _6362) - vec2(0.5);\n    vec2 _6375 = fract(_6372);\n    vec2 _6378 = floor(_6372);\n    vec2 param_2 = _6362;\n    vec2 param_3 = _6366;\n    vec2 param_4 = _6378;\n    vec2 param_5 = _6362;\n    vec2 param_6 = _6366;\n    vec2 param_7 = _6378 + vec2(1.0, 0.0);\n    vec2 param_8 = _6362;\n    vec2 param_9 = _6366;\n    vec2 param_10 = _6378 + vec2(0.0, 1.0);\n    vec2 param_11 = _6362;\n    vec2 param_12 = _6366;\n    vec2 param_13 = _6378 + vec2(1.0);\n    vec3 _6420 = vec3(_6375.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6420), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6420), vec3(_6375.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6439 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6443 = clamp(lod, 0.0, _6439);\n    int _6447 = int(floor(_6443));\n    int param = _6447;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6457 = float(_6447);\n    float _6458 = _6443 - _6457;\n    bool _6460 = _6458 > 0.001000000047497451305389404296875;\n    bool _6467;\n    if (_6460)\n    {\n        _6467 = _6457 < _6439;\n    }\n    else\n    {\n        _6467 = _6460;\n    }\n    if (_6467)\n    {\n        int param_2 = _6447 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6458));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6493 = fa_env_brdf(param, param_1);\n    vec3 _6517 = ((vec3(1.0) - clamp((f0 * _6493.x) + (vec3(f90) * _6493.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6517;\n    float _6523 = max(s.thickness, 0.0);\n    bool _6528 = _6523 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6528)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6523);\n    }\n    bool _6553 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6559;\n    if (_6553)\n    {\n        _6559 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6559 = _6553;\n    }\n    bool _6566;\n    if (!_6559)\n    {\n        _6566 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6566 = _6559;\n    }\n    if (_6566)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6581 = vec4(fa_world_pos, 1.0);\n    float _6586 = dot(fa_mesh_fs_params[28], _6581);\n    vec2 uv0 = vec2(0.5);\n    if (_6586 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6604 = vec2(dot(fa_mesh_fs_params[26], _6581), dot(fa_mesh_fs_params[27], _6581)) / vec2(_6586);\n        float _6612;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6612 = (_6604.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6612 = 0.5 - (_6604.y * 0.5);\n        }\n        uv0 = vec2((_6604.x * 0.5) + 0.5, _6612);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6633 = fa_xm_size(param_2);\n        vec2 _6641 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6633);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6641), 0).w > 0.5)\n        {\n            int _6661 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6684 = abs(dx) > _6661;\n                    bool _6692;\n                    if (!_6684)\n                    {\n                        _6692 = abs(dy) > _6661;\n                    }\n                    else\n                    {\n                        _6692 = _6684;\n                    }\n                    if (_6692)\n                    {\n                        continue;\n                    }\n                    vec4 _6713 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6641 + vec2(float(dx), float(dy)), vec2(0.0), _6633 - vec2(1.0))), 0);\n                    if (_6713.w > 0.5)\n                    {\n                        acc += _6713.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6517 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6528)\n    {\n        vec4 _6761 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6523), 1.0);\n        float _6766 = dot(fa_mesh_fs_params[28], _6761);\n        uv = vec2(0.5);\n        if (_6766 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6783 = vec2(dot(fa_mesh_fs_params[26], _6761), dot(fa_mesh_fs_params[27], _6761)) / vec2(_6766);\n            float _6791;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6791 = (_6783.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6791 = 0.5 - (_6783.y * 0.5);\n            }\n            uv = vec2((_6783.x * 0.5) + 0.5, _6791);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3297 = int(fa_shadows[25].x + 0.5);\n    float _3307 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _3312 = _3297 > 0;\n    bool _3321;\n    if (_3312)\n    {\n        int param = _3297 - 1;\n        _3321 = _3307 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3321 = _3312;\n    }\n    if (_3321)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3327 = _3297 > 1;\n        bool _3334;\n        if (_3327)\n        {\n            _3334 = _3307 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3334 = _3327;\n        }\n        if (_3334)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3340 = _3297 > 2;\n        bool _3347;\n        if (_3340)\n        {\n            _3347 = _3307 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3347 = _3340;\n        }\n        if (_3347)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3353 = _3297 > 3;\n        bool _3360;\n        if (_3353)\n        {\n            _3360 = _3307 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3360 = _3353;\n        }\n        if (_3360)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8114 = ivec2(frag) & ivec2(3);\n    int _8117 = _8114.x;\n    int _8120 = _8114.y;\n    int _8121 = _8120 & 1;\n    int _8134 = _8120 >> 1;\n    return (float((4 * ((2 * ((_8117 & 1) ^ _8121)) + _8121)) + ((2 * ((_8117 >> 1) ^ _8134)) + _8134)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8157 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8157)\n    {\n        vec3 param = c;\n        vec3 _8162 = fa_linear_to_srgb(param);\n        c = _8162;\n    }\n    float _8167 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8172;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8172 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8172 = 0.5;\n    }\n    c = floor((c * _8167) + vec3(_8172)) / vec3(_8167);\n    if (_8157)\n    {\n        vec3 param_2 = c;\n        vec3 _8198 = fa_srgb_to_linear(param_2);\n        c = _8198;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10029 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10029 = -_10029;\n    }\n    vec2 param = fa_uv;\n    vec2 _9311 = fa_retro_uv(param);\n    vec3 _9321 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n    Surface _9329 = fa_standard_surface(param_2);\n    vec3 _10060 = _9329.albedo;\n    float _10061 = _9329.alpha;\n    vec3 _10062 = _9329.normal;\n    float _10063 = _9329.metallic;\n    float _10064 = _9329.roughness;\n    float _10065 = _9329.occlusion;\n    vec3 _10066 = _9329.emission;\n    float _10067 = _9329.clearcoat;\n    float _10068 = _9329.clearcoat_roughness;\n    vec3 _10069 = _9329.sheen_color;\n    float _10070 = _9329.sheen_roughness;\n    float _10071 = _9329.anisotropy;\n    float _10072 = _9329.anisotropy_rotation;\n    float _10073 = _9329.specular;\n    float _10074 = _9329.ior;\n    vec3 _10075 = _9329.specular_color;\n    float _10076 = _9329.transmission;\n    float _10077 = _9329.thickness;\n    vec3 _10078 = _9329.attenuation_color;\n    float _10079 = _9329.attenuation_distance;\n    float _10080 = _9329.hair;\n    float _10081 = _9329.hair_shift;\n    float _10082 = _9329.hair_secondary_shift;\n    vec3 _10083 = _9329.hair_secondary_color;\n    float _10084 = _9329.hair_wrap;\n    vec2 _10085 = _9329.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n    Surface param_4 = _9329;\n    surface(param_3, param_4);\n    _10060 = param_4.albedo;\n    _10061 = param_4.alpha;\n    _10062 = param_4.normal;\n    _10063 = param_4.metallic;\n    _10064 = param_4.roughness;\n    _10065 = param_4.occlusion;\n    _10066 = param_4.emission;\n    _10067 = param_4.clearcoat;\n    _10068 = param_4.clearcoat_roughness;\n    _10069 = param_4.sheen_color;\n    _10070 = param_4.sheen_roughness;\n    _10071 = param_4.anisotropy;\n    _10072 = param_4.anisotropy_rotation;\n    _10073 = param_4.specular;\n    _10074 = param_4.ior;\n    _10075 = param_4.specular_color;\n    _10076 = param_4.transmission;\n    _10077 = param_4.thickness;\n    _10078 = param_4.attenuation_color;\n    _10079 = param_4.attenuation_distance;\n    _10080 = param_4.hair;\n    _10081 = param_4.hair_shift;\n    _10082 = param_4.hair_secondary_shift;\n    _10083 = param_4.hair_secondary_color;\n    _10084 = param_4.hair_wrap;\n    _10085 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10029;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10060 = param_7;\n    _10062 = param_8;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10060;\n    }\n    else\n    {\n        vec3 _9369 = normalize(_10062);\n        float _9376 = clamp(_10063, 0.0, 1.0);\n        float _9380 = clamp(_10064, 0.0500000007450580596923828125, 1.0);\n        float _9384 = _9380 * _9380;\n        float _9388 = _9384 * _9384;\n        float _9393 = max(dot(_9369, _9321), 9.9999997473787516355514526367188e-05);\n        float _9399 = 1.0 - _9376;\n        float _9400 = clamp(_10076, 0.0, 1.0) * _9399;\n        vec3 _9409 = (_10060 * _9399) * (1.0 - _9400);\n        vec3 _9416 = mix(vec3(0.039999999105930328369140625), _10060, vec3(_9376));\n        vec3 f0 = _9416;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _10029, fa_world_tangent, _9311, fa_vertex_color, _9321, gl_FrontFacing);\n        Surface param_10 = Surface(_10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073, _10074, _10075, _10076, _10077, _10078, _10079, _10080, _10081, _10082, _10083, _10084, _10085);\n        vec3 param_11 = _9369;\n        vec3 param_12 = _9321;\n        float param_13 = _9376;\n        float param_14 = _9380;\n        vec3 param_15 = _9416;\n        FaLayers _9432 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9369;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9409) * _10065;\n        if (_9432.on)\n        {\n            lit *= _9432.base_scale;\n        }\n        int _9454 = fa_cl_ndir + fa_cl_local;\n        float _9519;\n        for (int ln = 0; ln < _9454; ln++)\n        {\n            int param_17 = ln;\n            int _9467 = fa_cl_light(param_17);\n            int param_18 = _9467;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9467;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10029;\n            LightSample _9483 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9491 = max(dot(_9369, _9483.direction), 0.0);\n            float _9497 = _9483.attenuation * _9483.shadow;\n            vec3 _9502 = normalize(_9483.direction + _9321);\n            float _9507 = max(dot(_9369, _9502), 0.0);\n            float _9512 = max(dot(_9321, _9502), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9432.on)\n                {\n                    _9519 = _9432.f90;\n                }\n                else\n                {\n                    _9519 = 1.0;\n                }\n                int param_22 = _9467;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9369;\n                vec3 param_25 = _9321;\n                vec3 param_26 = _9409;\n                vec3 param_27 = f0;\n                float param_28 = _9519;\n                float param_29 = _9380;\n                float param_30 = _9393;\n                float param_31 = _9497;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9432.on)\n                {\n                    FaLayers param_32 = _9432;\n                    vec3 param_33 = area;\n                    int param_34 = _9467;\n                    vec3 param_35 = _9369;\n                    vec3 param_36 = _9321;\n                    vec3 param_37 = _9483.direction;\n                    float param_38 = _9393;\n                    float param_39 = _9497;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9432.on)\n                {\n                    FaLayers param_40 = _9432;\n                    vec3 param_41 = _9409;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9369;\n                    vec3 param_44 = _9321;\n                    vec3 param_45 = _9483.direction;\n                    vec3 param_46 = _9502;\n                    float param_47 = _9491;\n                    float param_48 = _9393;\n                    float param_49 = _9507;\n                    float param_50 = _9512;\n                    float param_51 = _9384;\n                    float param_52 = _9388;\n                    int param_53 = _9467;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9497));\n                }\n                else\n                {\n                    float _9621 = ((_9507 * _9507) * (_9388 - 1.0)) + 1.0;\n                    int param_54 = _9467;\n                    lit += (((_9409 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9512, 5.0))) * (((_9388 / ((3.1415927410125732421875 * _9621) * _9621)) * (0.5 / max(mix((2.0 * _9491) * _9393, _9491 + _9393, _9384), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9491))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9491 * _9497));\n                }\n            }\n        }\n        FaLayers param_55 = _9432;\n        vec3 param_56 = _9369;\n        vec3 param_57 = _9321;\n        vec3 param_58 = f0;\n        float param_59 = _9380;\n        float param_60 = _10065;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9400 > 0.0)\n        {\n            float _9700;\n            if (_9432.on)\n            {\n                _9700 = _9432.f90;\n            }\n            else\n            {\n                _9700 = 1.0;\n            }\n            float _9708;\n            if (_9432.on)\n            {\n                _9708 = _9432.base_scale;\n            }\n            else\n            {\n                _9708 = 1.0;\n            }\n            Surface param_61 = Surface(_10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073, _10074, _10075, _10076, _10077, _10078, _10079, _10080, _10081, _10082, _10083, _10084, _10085);\n            vec3 param_62 = _9369;\n            vec3 param_63 = _9321;\n            float param_64 = _9380;\n            vec3 param_65 = f0;\n            float param_66 = _9700;\n            float param_67 = _9708;\n            float param_68 = _9400;\n            float param_69 = fa_tr_blend;\n            vec3 _9732 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9732;\n        }\n        result = lit;\n    }\n    vec3 _9739 = result;\n    vec3 _9740 = _9739 + _10066;\n    result = _9740;\n    vec3 param_70 = _9740;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9749 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9756;\n    if (!_9749)\n    {\n        _9756 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9756 = _9749;\n    }\n    if (_9756)\n    {\n        vec3 _9765 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9771 = dot(_9765, fa_mesh_fs_params[9].xyz);\n        bool _9775 = fa_mesh_fs_params[9].w > 0.5;\n        float _9776;\n        if (_9775)\n        {\n            _9776 = _9771;\n        }\n        else\n        {\n            _9776 = length(_9765);\n        }\n        float _9788 = _9776 - fa_mesh_fs_params[8].x;\n        if (_9788 > 0.0)\n        {\n            float _9797 = fa_mesh_fs_params[7].w * _9788;\n            float tau = _9797 * _9797;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9813;\n                if (_9775)\n                {\n                    _9813 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9771);\n                }\n                else\n                {\n                    _9813 = fa_mesh_fs_params[0].y;\n                }\n                float _9834 = mix(_9813, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9776, 0.0, 1.0));\n                float _9838 = fa_world_pos.y - _9834;\n                float _9843 = _9834 - fa_mesh_fs_params[8].z;\n                float _9848 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9851 = _9843 <= 0.0;\n                bool _9852 = !_9851;\n                bool _9858;\n                if (_9852)\n                {\n                    _9858 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9858 = _9851;\n                }\n                float _9859;\n                if (_9858)\n                {\n                    _9859 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9859 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9843, 80.0));\n                }\n                bool _9886;\n                if (_9852)\n                {\n                    _9886 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9886 = _9851;\n                }\n                float _9887;\n                if (_9886)\n                {\n                    _9887 = fa_mesh_fs_params[8].y * _9843;\n                }\n                else\n                {\n                    _9887 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9843, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9912 = _9848 <= 0.0;\n                bool _9919;\n                if (!_9912)\n                {\n                    _9919 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9919 = _9912;\n                }\n                float _9920;\n                if (_9919)\n                {\n                    _9920 = fa_mesh_fs_params[8].y * _9848;\n                }\n                else\n                {\n                    _9920 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9848, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9947;\n                if (abs(_9838) < 0.001000000047497451305389404296875)\n                {\n                    _9947 = _9859;\n                }\n                else\n                {\n                    _9947 = (_9920 - _9887) / _9838;\n                }\n                tau += (_9788 * max(_9947, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9776 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10000 = 1.0 - fa_tr_blend;\n        result /= vec3(_10000);\n        _10061 *= _10000;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _10017 = fa_retro_depth(param_72);\n        result = _10017;\n    }\n    fa_frag_color = vec4(result, _10061);\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_89",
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
            "inst_name": "_293",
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
            "inst_name": "_676",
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
            "inst_name": "_2338",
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
            "inst_name": "_8030",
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
      }
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _194 = cross(model[1].xyz, model[2].xyz);\n    float _198 = (dot(model[0].xyz, _194) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_194 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _198, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _198), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _85 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_85)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _85;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _320;\n    if (has_prev)\n    {\n        _320 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _320 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _335 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _573 = _335.uv;\n    VertexData param_6 = _335;\n    vertex(param_6);\n    _573 = param_6.uv;\n    mat4 _343 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _350 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _350;\n    vec4 _371 = fa_retro_snap(param_7);\n    vec2 param_8 = _573;\n    vec4 param_9 = _371;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_343 * _350).z;\n    fa_pre_r0 = vec3(_343[0].x, _343[1].x, _343[2].x);\n    fa_pre_r1 = vec3(_343[0].y, _343[1].y, _343[2].y);\n    fa_pre_r2 = vec3(_343[0].z, _343[1].z, _343[2].z);\n    gl_Position = _371;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_320)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _350).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _239;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _239 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _239 = uv;\n    }\n    return _239;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _217 = fa_linear_to_srgb(param);\n        c = _217;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _226 = fa_srgb_to_linear(param_1);\n            c = _226;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_68, _92) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _291 = fa_tex_fix(param_2, param_3);\n    vec4 _972 = base_t;\n    _972.x = _291.x;\n    _972.y = _291.y;\n    _972.z = _291.z;\n    base_t = _972;\n    vec4 _307 = (_972 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _915 = i.world_normal;\n    vec2 _938 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _345 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_345 * 2.0) - vec3(1.0);\n        bool _353 = fa_mesh_fs_params[57].w > 0.5;\n        bool _360;\n        if (_353)\n        {\n            _360 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _360 = _353;\n        }\n        if (_360)\n        {\n            _938 = m.xy;\n        }\n        else\n        {\n            vec3 _369 = m;\n            vec2 _371 = _369.xy * fa_mesh_fs_params[6].x;\n            vec3 _980 = _369;\n            _980.x = _371.x;\n            _980.y = _371.y;\n            m = _980;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _980;\n            _915 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _402 = fa_tex_fix(param_12, param_13);\n    vec4 _983 = mrt;\n    _983.x = _402.x;\n    _983.y = _402.y;\n    _983.z = _402.z;\n    mrt = _983;\n    vec4 _434 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _434.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _446 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _478 = fa_tex_fix(param_20, param_21);\n    float _920 = fa_mesh_fs_params[20].x;\n    float _921 = fa_mesh_fs_params[20].y;\n    float _924 = fa_mesh_fs_params[20].z;\n    float _923 = fa_mesh_fs_params[21].w;\n    float _926 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _920 *= _446.y;\n            _921 *= _446.z;\n            _923 *= _434.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _924 *= mrt.x;\n            _926 *= mrt.w;\n        }\n    }\n    return Surface(_307.xyz, _307.w, _915, clamp(fa_mesh_fs_params[5].x * _402.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _402.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_446.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _478), _920, _921, fa_mesh_fs_params[21].xyz, _923, _924, fa_mesh_fs_params[20].w, _926, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _938);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _786 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _786 = -_786;\n    }\n    vec2 param = fa_uv;\n    vec2 _638 = fa_retro_uv(param);\n    vec3 _648 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _663 = normalize(param_3.normal);\n    vec3 _678 = normalize(vec3(dot(fa_pre_r0, _663), dot(fa_pre_r1, _663), dot(fa_pre_r2, _663)));\n    float _690 = _678.z;\n    vec2 e = _678.xy / vec2((abs(_678.x) + abs(_678.y)) + abs(_690));\n    if (_690 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _733 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _740;\n    if (_733)\n    {\n        _740 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _740 = _733;\n    }\n    if (_740)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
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
            "inst_name": "_77",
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
            "inst_name": "_316",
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
            "inst_name": "_147",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _331 = int(fa_skin[0].y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    vec4 _340 = fa_pal_texel(param);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (gl_VertexID >= _350)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _407;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        vec4 _402 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _407 = _402.xy;\n        }\n        else\n        {\n            _407 = _402.zw;\n        }\n        int _425 = ((int(_407.x) * _350) + gl_VertexID) * _367;\n        int param_2 = _425;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _407.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _425 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _407.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _425 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _407.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _484 = tangent;\n    vec3 _486 = _484.xyz + dt;\n    tangent.x = _486.x;\n    tangent.y = _486.y;\n    tangent.z = _486.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _223 = cross(model[1].xyz, model[2].xyz);\n    float _227 = (dot(model[0].xyz, _223) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_223 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _227, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _227), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _114 = fa_mesh_vs_params[11].x > 0.0;\n    bool _122;\n    if (_114)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _114;\n    }\n    if (_122)\n    {\n        vec2 _136 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _137 = p;\n        float _140 = p.w;\n        float _151 = p.w;\n        vec2 _152 = (floor(((_137.xy / vec2(_140)) * _136) + vec2(0.5)) / _136) * _151;\n        p.x = _152.x;\n        p.y = _152.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _164;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _164 = uv * p.w;\n    }\n    else\n    {\n        _164 = uv;\n    }\n    return _164;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _513 = fa_pal_texel(param);\n    int _518 = min(int(_513.x), 64);\n    int _522 = int(_513.y);\n    int _527 = max(int(_513.z), 1);\n    int _531 = int(_513.w);\n    int _539 = (1 + (_531 & 1)) + ((_531 >> 1) & 1);\n    if (gl_VertexID >= _522)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _570;\n    for (int i = 0; i < _518; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _565 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _570 = _565.xy;\n        }\n        else\n        {\n            _570 = _565.zw;\n        }\n        int param_2 = ((int(_570.x) * _522) + gl_VertexID) * _539;\n        int param_3 = _527;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _570.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _606 = int(fa_skin[0].z);\n    if (_606 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _606;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _716;\n    if (has_prev)\n    {\n        _716 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _716 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _731 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _985 = _731.uv;\n    VertexData param_6 = _731;\n    vertex(param_6);\n    _985 = param_6.uv;\n    mat4 _739 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _746 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _746;\n    vec4 _767 = fa_retro_snap(param_7);\n    vec2 param_8 = _985;\n    vec4 param_9 = _767;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_739 * _746).z;\n    fa_pre_r0 = vec3(_739[0].x, _739[1].x, _739[2].x);\n    fa_pre_r1 = vec3(_739[0].y, _739[1].y, _739[2].y);\n    fa_pre_r2 = vec3(_739[0].z, _739[1].z, _739[2].z);\n    gl_Position = _767;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_716)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _746).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _239;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _239 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _239 = uv;\n    }\n    return _239;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _217 = fa_linear_to_srgb(param);\n        c = _217;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _226 = fa_srgb_to_linear(param_1);\n            c = _226;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_68, _92) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _291 = fa_tex_fix(param_2, param_3);\n    vec4 _972 = base_t;\n    _972.x = _291.x;\n    _972.y = _291.y;\n    _972.z = _291.z;\n    base_t = _972;\n    vec4 _307 = (_972 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _915 = i.world_normal;\n    vec2 _938 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _345 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_345 * 2.0) - vec3(1.0);\n        bool _353 = fa_mesh_fs_params[57].w > 0.5;\n        bool _360;\n        if (_353)\n        {\n            _360 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _360 = _353;\n        }\n        if (_360)\n        {\n            _938 = m.xy;\n        }\n        else\n        {\n            vec3 _369 = m;\n            vec2 _371 = _369.xy * fa_mesh_fs_params[6].x;\n            vec3 _980 = _369;\n            _980.x = _371.x;\n            _980.y = _371.y;\n            m = _980;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _980;\n            _915 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _402 = fa_tex_fix(param_12, param_13);\n    vec4 _983 = mrt;\n    _983.x = _402.x;\n    _983.y = _402.y;\n    _983.z = _402.z;\n    mrt = _983;\n    vec4 _434 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _434.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _446 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _478 = fa_tex_fix(param_20, param_21);\n    float _920 = fa_mesh_fs_params[20].x;\n    float _921 = fa_mesh_fs_params[20].y;\n    float _924 = fa_mesh_fs_params[20].z;\n    float _923 = fa_mesh_fs_params[21].w;\n    float _926 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _920 *= _446.y;\n            _921 *= _446.z;\n            _923 *= _434.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _924 *= mrt.x;\n            _926 *= mrt.w;\n        }\n    }\n    return Surface(_307.xyz, _307.w, _915, clamp(fa_mesh_fs_params[5].x * _402.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _402.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_446.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _478), _920, _921, fa_mesh_fs_params[21].xyz, _923, _924, fa_mesh_fs_params[20].w, _926, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _938);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _786 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _786 = -_786;\n    }\n    vec2 param = fa_uv;\n    vec2 _638 = fa_retro_uv(param);\n    vec3 _648 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _663 = normalize(param_3.normal);\n    vec3 _678 = normalize(vec3(dot(fa_pre_r0, _663), dot(fa_pre_r1, _663), dot(fa_pre_r2, _663)));\n    float _690 = _678.z;\n    vec2 e = _678.xy / vec2((abs(_678.x) + abs(_678.y)) + abs(_690));\n    if (_690 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _733 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _740;\n    if (_733)\n    {\n        _740 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _740 = _733;\n    }\n    if (_740)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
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
            "inst_name": "_107",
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
            "inst_name": "_328",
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
            "inst_name": "_712",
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
            "inst_name": "_147",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _306 = int(fa_skin[0].x);\n    if (_306 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _340 = _306 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _340;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _340 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _340 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _213 = cross(model[1].xyz, model[2].xyz);\n    float _217 = (dot(model[0].xyz, _213) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_213 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _217, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _217), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _104 = fa_mesh_vs_params[11].x > 0.0;\n    bool _112;\n    if (_104)\n    {\n        _112 = p.w > 0.0;\n    }\n    else\n    {\n        _112 = _104;\n    }\n    if (_112)\n    {\n        vec2 _126 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _127 = p;\n        float _130 = p.w;\n        float _141 = p.w;\n        vec2 _142 = (floor(((_127.xy / vec2(_130)) * _126) + vec2(0.5)) / _126) * _141;\n        p.x = _142.x;\n        p.y = _142.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _154;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _154 = uv * p.w;\n    }\n    else\n    {\n        _154 = uv;\n    }\n    return _154;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _455 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _455;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _455 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _455 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _597;\n    if (has_prev)\n    {\n        _597 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _597 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _612 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _871 = _612.uv;\n    VertexData param_6 = _612;\n    vertex(param_6);\n    _871 = param_6.uv;\n    mat4 _620 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _627 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _627;\n    vec4 _648 = fa_retro_snap(param_7);\n    vec2 param_8 = _871;\n    vec4 param_9 = _648;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_620 * _627).z;\n    fa_pre_r0 = vec3(_620[0].x, _620[1].x, _620[2].x);\n    fa_pre_r1 = vec3(_620[0].y, _620[1].y, _620[2].y);\n    fa_pre_r2 = vec3(_620[0].z, _620[1].z, _620[2].z);\n    gl_Position = _648;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_597)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _627).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _239;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _239 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _239 = uv;\n    }\n    return _239;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _217 = fa_linear_to_srgb(param);\n        c = _217;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _226 = fa_srgb_to_linear(param_1);\n            c = _226;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_68, _92) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _291 = fa_tex_fix(param_2, param_3);\n    vec4 _972 = base_t;\n    _972.x = _291.x;\n    _972.y = _291.y;\n    _972.z = _291.z;\n    base_t = _972;\n    vec4 _307 = (_972 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _915 = i.world_normal;\n    vec2 _938 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _345 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_345 * 2.0) - vec3(1.0);\n        bool _353 = fa_mesh_fs_params[57].w > 0.5;\n        bool _360;\n        if (_353)\n        {\n            _360 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _360 = _353;\n        }\n        if (_360)\n        {\n            _938 = m.xy;\n        }\n        else\n        {\n            vec3 _369 = m;\n            vec2 _371 = _369.xy * fa_mesh_fs_params[6].x;\n            vec3 _980 = _369;\n            _980.x = _371.x;\n            _980.y = _371.y;\n            m = _980;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _980;\n            _915 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _402 = fa_tex_fix(param_12, param_13);\n    vec4 _983 = mrt;\n    _983.x = _402.x;\n    _983.y = _402.y;\n    _983.z = _402.z;\n    mrt = _983;\n    vec4 _434 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _434.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _446 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _478 = fa_tex_fix(param_20, param_21);\n    float _920 = fa_mesh_fs_params[20].x;\n    float _921 = fa_mesh_fs_params[20].y;\n    float _924 = fa_mesh_fs_params[20].z;\n    float _923 = fa_mesh_fs_params[21].w;\n    float _926 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _920 *= _446.y;\n            _921 *= _446.z;\n            _923 *= _434.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _924 *= mrt.x;\n            _926 *= mrt.w;\n        }\n    }\n    return Surface(_307.xyz, _307.w, _915, clamp(fa_mesh_fs_params[5].x * _402.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _402.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_446.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _478), _920, _921, fa_mesh_fs_params[21].xyz, _923, _924, fa_mesh_fs_params[20].w, _926, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _938);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _786 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _786 = -_786;\n    }\n    vec2 param = fa_uv;\n    vec2 _638 = fa_retro_uv(param);\n    vec3 _648 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _663 = normalize(param_3.normal);\n    vec3 _678 = normalize(vec3(dot(fa_pre_r0, _663), dot(fa_pre_r1, _663), dot(fa_pre_r2, _663)));\n    float _690 = _678.z;\n    vec2 e = _678.xy / vec2((abs(_678.x) + abs(_678.y)) + abs(_690));\n    if (_690 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _733 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _740;\n    if (_733)\n    {\n        _740 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _740 = _733;\n    }\n    if (_740)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 15,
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
            "inst_name": "_97",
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
            "inst_name": "_303",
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
            "inst_name": "_593",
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
            "inst_name": "_147",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _578 = int(fa_skin[0].y);\n    if (_578 < 0)\n    {\n        return;\n    }\n    int param = _578;\n    vec4 _587 = fa_pal_texel(param);\n    int _593 = min(int(_587.x), 64);\n    int _597 = int(_587.y);\n    int _602 = max(int(_587.z), 1);\n    int _606 = int(_587.w);\n    int _609 = _606 & 1;\n    int _610 = 1 + _609;\n    int _614 = _610 + ((_606 >> 1) & 1);\n    if (gl_VertexID >= _597)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _654;\n    for (int i = 0; i < _593; i++)\n    {\n        int param_1 = (_578 + 1) + (i >> 1);\n        vec4 _649 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _654 = _649.xy;\n        }\n        else\n        {\n            _654 = _649.zw;\n        }\n        int _672 = ((int(_654.x) * _597) + gl_VertexID) * _614;\n        int param_2 = _672;\n        int param_3 = _602;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _654.y);\n        if (shading)\n        {\n            if (_609 != 0)\n            {\n                int param_4 = _672 + 1;\n                int param_5 = _602;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _654.y);\n            }\n            if ((_606 & 2) != 0)\n            {\n                int param_6 = _672 + _610;\n                int param_7 = _602;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _654.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _731 = tangent;\n    vec3 _733 = _731.xyz + dt;\n    tangent.x = _733.x;\n    tangent.y = _733.y;\n    tangent.z = _733.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _330 = int(fa_skin[0].x);\n    if (_330 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _364 = _330 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _364;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _364 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _364 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _237 = cross(model[1].xyz, model[2].xyz);\n    float _241 = (dot(model[0].xyz, _237) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_237 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _241, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _241), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _128 = fa_mesh_vs_params[11].x > 0.0;\n    bool _136;\n    if (_128)\n    {\n        _136 = p.w > 0.0;\n    }\n    else\n    {\n        _136 = _128;\n    }\n    if (_136)\n    {\n        vec2 _150 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        vec2 _166 = (floor(((_151.xy / vec2(_154)) * _150) + vec2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _178;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _479 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _479;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _479 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _479 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _760 = fa_pal_texel(param);\n    int _765 = min(int(_760.x), 64);\n    int _769 = int(_760.y);\n    int _774 = max(int(_760.z), 1);\n    int _778 = int(_760.w);\n    int _786 = (1 + (_778 & 1)) + ((_778 >> 1) & 1);\n    if (gl_VertexID >= _769)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _817;\n    for (int i = 0; i < _765; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _812 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _817 = _812.xy;\n        }\n        else\n        {\n            _817 = _812.zw;\n        }\n        int param_2 = ((int(_817.x) * _769) + gl_VertexID) * _786;\n        int param_3 = _774;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _817.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _853 = int(fa_skin[0].z);\n    if (_853 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _853;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5)) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _958;\n    if (has_prev)\n    {\n        _958 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _958 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _973 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1249 = _973.uv;\n    VertexData param_6 = _973;\n    vertex(param_6);\n    _1249 = param_6.uv;\n    mat4 _981 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _988 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _988;\n    vec4 _1009 = fa_retro_snap(param_7);\n    vec2 param_8 = _1249;\n    vec4 param_9 = _1009;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_981 * _988).z;\n    fa_pre_r0 = vec3(_981[0].x, _981[1].x, _981[2].x);\n    fa_pre_r1 = vec3(_981[0].y, _981[1].y, _981[2].y);\n    fa_pre_r2 = vec3(_981[0].z, _981[1].z, _981[2].z);\n    gl_Position = _1009;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_958)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _988).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    bool param_11 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_5, param_6, param_7, param_8, param_9, param_10, param_11);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _239;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _239 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _239 = uv;\n    }\n    return _239;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _217 = fa_linear_to_srgb(param);\n        c = _217;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _226 = fa_srgb_to_linear(param_1);\n            c = _226;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_68, _92) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _291 = fa_tex_fix(param_2, param_3);\n    vec4 _972 = base_t;\n    _972.x = _291.x;\n    _972.y = _291.y;\n    _972.z = _291.z;\n    base_t = _972;\n    vec4 _307 = (_972 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _915 = i.world_normal;\n    vec2 _938 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _345 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_345 * 2.0) - vec3(1.0);\n        bool _353 = fa_mesh_fs_params[57].w > 0.5;\n        bool _360;\n        if (_353)\n        {\n            _360 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _360 = _353;\n        }\n        if (_360)\n        {\n            _938 = m.xy;\n        }\n        else\n        {\n            vec3 _369 = m;\n            vec2 _371 = _369.xy * fa_mesh_fs_params[6].x;\n            vec3 _980 = _369;\n            _980.x = _371.x;\n            _980.y = _371.y;\n            m = _980;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _980;\n            _915 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _402 = fa_tex_fix(param_12, param_13);\n    vec4 _983 = mrt;\n    _983.x = _402.x;\n    _983.y = _402.y;\n    _983.z = _402.z;\n    mrt = _983;\n    vec4 _434 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _434.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _446 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _478 = fa_tex_fix(param_20, param_21);\n    float _920 = fa_mesh_fs_params[20].x;\n    float _921 = fa_mesh_fs_params[20].y;\n    float _924 = fa_mesh_fs_params[20].z;\n    float _923 = fa_mesh_fs_params[21].w;\n    float _926 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _920 *= _446.y;\n            _921 *= _446.z;\n            _923 *= _434.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _924 *= mrt.x;\n            _926 *= mrt.w;\n        }\n    }\n    return Surface(_307.xyz, _307.w, _915, clamp(fa_mesh_fs_params[5].x * _402.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _402.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_446.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _478), _920, _921, fa_mesh_fs_params[21].xyz, _923, _924, fa_mesh_fs_params[20].w, _926, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _938);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _786 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _786 = -_786;\n    }\n    vec2 param = fa_uv;\n    vec2 _638 = fa_retro_uv(param);\n    vec3 _648 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _663 = normalize(param_3.normal);\n    vec3 _678 = normalize(vec3(dot(fa_pre_r0, _663), dot(fa_pre_r1, _663), dot(fa_pre_r2, _663)));\n    float _690 = _678.z;\n    vec2 e = _678.xy / vec2((abs(_678.x) + abs(_678.y)) + abs(_690));\n    if (_690 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _733 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _740;\n    if (_733)\n    {\n        _740 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _740 = _733;\n    }\n    if (_740)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 15,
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
            "inst_name": "_121",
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
            "inst_name": "_327",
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
            "inst_name": "_954",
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
            "inst_name": "_147",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _85 = cross(model[1].xyz, model[2].xyz);\n    float _91 = (dot(model[0].xyz, _85) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_85 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _91, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _91), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_144",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _228 = int(fa_skin[0].y);\n    if (_228 < 0)\n    {\n        return;\n    }\n    int param = _228;\n    vec4 _237 = fa_pal_texel(param);\n    int _243 = min(int(_237.x), 64);\n    int _247 = int(_237.y);\n    int _252 = max(int(_237.z), 1);\n    int _256 = int(_237.w);\n    int _259 = _256 & 1;\n    int _260 = 1 + _259;\n    int _264 = _260 + ((_256 >> 1) & 1);\n    if (gl_VertexID >= _247)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _304;\n    for (int i = 0; i < _243; i++)\n    {\n        int param_1 = (_228 + 1) + (i >> 1);\n        vec4 _299 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _304 = _299.xy;\n        }\n        else\n        {\n            _304 = _299.zw;\n        }\n        int _322 = ((int(_304.x) * _247) + gl_VertexID) * _264;\n        int param_2 = _322;\n        int param_3 = _252;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _304.y);\n        if (shading)\n        {\n            if (_259 != 0)\n            {\n                int param_4 = _322 + 1;\n                int param_5 = _252;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _304.y);\n            }\n            if ((_256 & 2) != 0)\n            {\n                int param_6 = _322 + _260;\n                int param_7 = _252;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _304.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _381 = tangent;\n    vec3 _383 = _381.xyz + dt;\n    tangent.x = _383.x;\n    tangent.y = _383.y;\n    tangent.z = _383.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _110 = cross(model[1].xyz, model[2].xyz);\n    float _115 = (dot(model[0].xyz, _110) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_110 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _115, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _115), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_168",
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
            "inst_name": "_224",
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
          }
        ]
      }
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nfloat raise;\nvec4 tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _199 = int(fa_skin[0].x);\n    if (_199 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _235 = _199 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _235;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _235 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _235 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _95 = cross(model[1].xyz, model[2].xyz);\n    float _101 = (dot(model[0].xyz, _95) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_95 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _101, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _101), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    fa_inst_begin();\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    VertexData param_8 = fa_vertex_data(param_2, param_3, param_4, param_5, param_6, param_7);\n    vertex(param_8);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_8.world_pos, 1.0);\n}\n\n",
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
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_154",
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
            "inst_name": "_195",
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
          }
        ]
      }
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nfloat raise;\nvec4 tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _218 = int(fa_skin[0].x);\n    if (_218 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _254 = _218 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _254;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _254 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _254 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _353 = int(fa_skin[0].y);\n    if (_353 < 0)\n    {\n        return;\n    }\n    int param = _353;\n    vec4 _362 = fa_pal_texel(param);\n    int _368 = min(int(_362.x), 64);\n    int _372 = int(_362.y);\n    int _377 = max(int(_362.z), 1);\n    int _381 = int(_362.w);\n    int _384 = _381 & 1;\n    int _385 = 1 + _384;\n    int _389 = _385 + ((_381 >> 1) & 1);\n    if (gl_VertexID >= _372)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _429;\n    for (int i = 0; i < _368; i++)\n    {\n        int param_1 = (_353 + 1) + (i >> 1);\n        vec4 _424 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _429 = _424.xy;\n        }\n        else\n        {\n            _429 = _424.zw;\n        }\n        int _447 = ((int(_429.x) * _372) + gl_VertexID) * _389;\n        int param_2 = _447;\n        int param_3 = _377;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _429.y);\n        if (shading)\n        {\n            if (_384 != 0)\n            {\n                int param_4 = _447 + 1;\n                int param_5 = _377;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _429.y);\n            }\n            if ((_381 & 2) != 0)\n            {\n                int param_6 = _447 + _385;\n                int param_7 = _377;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _429.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _506 = tangent;\n    vec3 _508 = _506.xyz + dt;\n    tangent.x = _508.x;\n    tangent.y = _508.y;\n    tangent.z = _508.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_2 = p;\n    vec3 param_3 = fa_normal;\n    vec4 param_4 = fa_tangent;\n    fa_morph(param_2, param_3, param_4);\n    p = param_2;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_6 = param_2;\n    vec3 param_7 = param_3;\n    vec4 param_8 = param_4;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    VertexData param_11 = fa_vertex_data(param_5, param_6, param_7, param_8, param_9, param_10);\n    vertex(param_11);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_11.world_pos, 1.0);\n}\n\n",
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
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_173",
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
            "inst_name": "_214",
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
          }
        ]
      }
    }
  }
}
