{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "14911ea5853d7589e5a4aa9c397a8a56377cc5d02d84e86220e3280e5445d13c",
  "slang": "glsl430",
  "params": [
    "alphaCutoff"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _421 = _278.world_pos;\n    fa_world_pos = _421;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_421, 1.0);\n    vec4 _307 = fa_retro_snap(param_6);\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _307;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _307;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5017[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[61];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8163;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8163 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8163 = uv;\n    }\n    return _8163;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1689 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1696;\n    if (!_1689)\n    {\n        _1696 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1696 = _1689;\n    }\n    bool _1704;\n    if (!_1696)\n    {\n        _1704 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1704 = _1696;\n    }\n    bool _1711;\n    if (!_1704)\n    {\n        _1711 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1711 = _1704;\n    }\n    bool _1718;\n    if (!_1711)\n    {\n        _1718 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1718 = _1711;\n    }\n    if (_1718)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1728 = vec4(world_pos, 1.0);\n    float _1734 = dot(fa_mesh_fs_params[16], _1728);\n    if (!(_1734 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1756 = vec2(dot(fa_mesh_fs_params[14], _1728), dot(fa_mesh_fs_params[15], _1728)) / vec2(_1734);\n    int _1760 = int(fa_mesh_fs_params[18].x);\n    int _1764 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1764) + clamp(int(floor(((_1756.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1764 - 1)) * _1760)) + clamp(int(floor(((_1756.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1760 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1840 = fa_cluster_texel(param);\n    return ivec2(int(_1840.x), int(_1840.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6946 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6949 = fwidth(_6946);\n    bool _6952 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6959;\n    if (!_6952)\n    {\n        _6959 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6959 = _6952;\n    }\n    if (_6959)\n    {\n        fa_rt_slope = min(1.5 * _6949, 0.100000001490116119384765625 * _6946);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6975 = fa_cluster_lookup(param);\n    fa_cl_slot = _6975.x;\n    fa_cl_local = _6975.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8147 = fa_linear_to_srgb(param);\n        c = _8147;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8155 = fa_srgb_to_linear(param_1);\n            c = _8155;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _591;\n    if (i.front_facing)\n    {\n        _591 = i.world_normal;\n    }\n    else\n    {\n        _591 = -i.world_normal;\n    }\n    vec3 _615 = normalize(i.world_tangent.xyz - (_591 * dot(_591, i.world_tangent.xyz)));\n    vec3 _642 = normalize(((_615 * m.x) + ((cross(_591, _615) * i.world_tangent.w) * m.y)) + (_591 * m.z));\n    vec3 _645;\n    if (i.front_facing)\n    {\n        _645 = _642;\n    }\n    else\n    {\n        _645 = -_642;\n    }\n    return _645;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8295 = fa_tex_fix(param_2, param_3);\n    vec4 _11508 = base_t;\n    _11508.x = _8295.x;\n    _11508.y = _8295.y;\n    _11508.z = _8295.z;\n    base_t = _11508;\n    vec4 _8309 = (_11508 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11235 = i.world_normal;\n    vec2 _11258 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8344 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8344 * 2.0) - vec3(1.0);\n        bool _8351 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8358;\n        if (_8351)\n        {\n            _8358 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8358 = _8351;\n        }\n        if (_8358)\n        {\n            _11258 = m.xy;\n        }\n        else\n        {\n            vec3 _8367 = m;\n            vec2 _8369 = _8367.xy * fa_mesh_fs_params[6].x;\n            vec3 _11516 = _8367;\n            _11516.x = _8369.x;\n            _11516.y = _8369.y;\n            m = _11516;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11516;\n            _11235 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8399 = fa_tex_fix(param_12, param_13);\n    vec4 _11519 = mrt;\n    _11519.x = _8399.x;\n    _11519.y = _8399.y;\n    _11519.z = _8399.z;\n    mrt = _11519;\n    vec4 _8429 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8429.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8440 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8472 = fa_tex_fix(param_20, param_21);\n    float _11240 = fa_mesh_fs_params[20].x;\n    float _11241 = fa_mesh_fs_params[20].y;\n    float _11244 = fa_mesh_fs_params[20].z;\n    float _11243 = fa_mesh_fs_params[21].w;\n    float _11246 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11240 *= _8440.y;\n            _11241 *= _8440.z;\n            _11243 *= _8429.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11244 *= mrt.x;\n            _11246 *= mrt.w;\n        }\n    }\n    return Surface(_8309.xyz, _8309.w, _11235, clamp(fa_mesh_fs_params[5].x * _8399.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8399.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8440.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8472), _11240, _11241, fa_mesh_fs_params[21].xyz, _11243, _11244, fa_mesh_fs_params[20].w, _11246, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11258);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1920 = rect.zw - rect.xy;\n    vec2 _1924 = _1920 * atlas;\n    vec2 _1928 = ddx * _1924;\n    vec2 _1932 = ddy * _1924;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1920), clamp(0.5 * log2(max(max(dot(_1928, _1928), dot(_1932, _1932)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1965 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1972;\n    if (!_1965)\n    {\n        _1972 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1972 = _1965;\n    }\n    if (_1972)\n    {\n        return;\n    }\n    vec3 _1978 = dFdx(world_pos);\n    vec3 _1981 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1985 = fa_cluster_texel(param);\n    int _1989 = int(_1985.w);\n    if (_1989 < 1)\n    {\n        return;\n    }\n    int _1999 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1999;\n    vec4 _2003 = fa_light_texel(param_1);\n    vec2 _2006 = _2003.yz;\n    int _2010 = int(_2003.w);\n    int param_2 = _1999 + 1;\n    vec4 _2015 = fa_light_texel(param_2);\n    float _2016 = _2015.x;\n    int _2022 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2026 = int(_1985.z);\n    vec3 _2291;\n    for (int k = 0; k < _1989; k++)\n    {\n        int _2039 = _2026 + k;\n        int param_3 = _2010 + (_2039 >> 2);\n        int _2056 = (_1999 + 2) + (int(fa_light_texel(param_3)[_2039 & 3]) * 7);\n        int param_4 = _2056 + 6;\n        vec4 _2061 = fa_light_texel(param_4);\n        if (((int(_2061.w + 0.5) >> _2022) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2056;\n        vec4 _2076 = fa_light_texel(param_5);\n        int param_6 = _2056 + 1;\n        vec4 _2081 = fa_light_texel(param_6);\n        int param_7 = _2056 + 2;\n        vec4 _2086 = fa_light_texel(param_7);\n        vec3 _2089 = _2076.xyz;\n        float _2094 = dot(_2089, world_pos) + _2076.w;\n        vec3 _2096 = _2081.xyz;\n        float _2101 = dot(_2096, world_pos) + _2081.w;\n        vec3 _2103 = _2086.xyz;\n        float _2108 = dot(_2103, world_pos) + _2086.w;\n        bool _2113 = abs(_2094) > 0.5;\n        bool _2121;\n        if (!_2113)\n        {\n            _2121 = abs(_2101) > 0.5;\n        }\n        else\n        {\n            _2121 = _2113;\n        }\n        bool _2129;\n        if (!_2121)\n        {\n            _2129 = abs(_2108) > 0.5;\n        }\n        else\n        {\n            _2129 = _2121;\n        }\n        if (_2129)\n        {\n            continue;\n        }\n        float _2144 = clamp(dot(geo_normal, normalize(_2103)) * _2061.z, 0.0, 1.0);\n        if (_2144 <= 0.0)\n        {\n            continue;\n        }\n        float _2164 = (clamp((0.5 - abs(_2108)) * 10.0, 0.0, 1.0) * _2144) * _2061.x;\n        vec2 _2172 = vec2(_2094 + 0.5, 0.5 - _2101);\n        vec2 _2182 = vec2(dot(_2089, _1978), dot(_2096, _1978));\n        vec2 _2192 = vec2(dot(_2089, _1981), dot(_2096, _1981));\n        int param_8 = _2056 + 5;\n        vec4 _2197 = fa_light_texel(param_8);\n        int param_9 = _2056 + 3;\n        vec4 _2202 = fa_light_texel(param_9);\n        int param_10 = _2056 + 4;\n        vec4 _2207 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2197.xyz;\n        bool _2217 = _2202.z > _2202.x;\n        if (_2217)\n        {\n            vec4 param_11 = _2202;\n            vec2 param_12 = _2172;\n            vec2 param_13 = _2006;\n            vec2 param_14 = _2182;\n            vec2 param_15 = _2192;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2016 > 0.5) && (_2016 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2243 = fa_dc_to_linear(param_16);\n                vec4 _11335 = tx;\n                _11335.x = _2243.x;\n                _11335.y = _2243.y;\n                _11335.z = _2243.z;\n                tx = _11335;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2164 * tex_a) * _2197.w, 0.0, 1.0)));\n        if (_2207.z > _2207.x)\n        {\n            vec4 param_17 = _2207;\n            vec2 param_18 = _2172;\n            vec2 param_19 = _2006;\n            vec2 param_20 = _2182;\n            vec2 param_21 = _2192;\n            vec4 _2287 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2016 > 1.5)\n            {\n                vec3 param_22 = _2287.xyz;\n                vec3 _2297 = fa_dc_to_srgb(param_22);\n                _2291 = _2297;\n            }\n            else\n            {\n                _2291 = _2287.xyz;\n            }\n            vec3 _2306 = (_2291 * 2.0) - vec3(1.0);\n            vec2 _2311 = _2306.xy * _2061.y;\n            vec3 _2333 = (normalize(_2089) * _2311.x) + (normalize(_2096) * _2311.y);\n            vec3 _2336 = normalize(normal);\n            normal = normalize(mix(_2336, normalize((_2336 * max(_2306.z, 0.0500000007450580596923828125)) + (_2333 - (_2336 * dot(_2336, _2333)))), vec3(clamp(_2164 * (_2217 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8750 = ix < org.x;\n    bool _8759;\n    if (!_8750)\n    {\n        _8759 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8759 = _8750;\n    }\n    bool _8767;\n    if (!_8759)\n    {\n        _8767 = iz < org.y;\n    }\n    else\n    {\n        _8767 = _8759;\n    }\n    bool _8776;\n    if (!_8767)\n    {\n        _8776 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8776 = _8767;\n    }\n    if (_8776)\n    {\n        return 0.0;\n    }\n    int _8786 = ((ix & 31) * 32) + (iz & 31);\n    int _8791 = base + (_8786 >> 2);\n    vec4 _8802 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8791 & 1023, _8791 >> 10), 0);\n    int _8805 = _8786 & 3;\n    float _8809;\n    if (_8805 == 0)\n    {\n        _8809 = _8802.x;\n    }\n    else\n    {\n        float _8817;\n        if (_8805 == 1)\n        {\n            _8817 = _8802.y;\n        }\n        else\n        {\n            float _8825;\n            if (_8805 == 2)\n            {\n                _8825 = _8802.z;\n            }\n            else\n            {\n                _8825 = _8802.w;\n            }\n            _8817 = _8825;\n        }\n        _8809 = _8817;\n    }\n    return float(y < (_8809 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[60].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8855 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8860 = _8855.xz - vec2(0.5);\n    vec2 _8863 = floor(_8860);\n    vec2 _8867 = _8860 - _8863;\n    int _8871 = int(_8863.x);\n    int _8875 = int(_8863.y);\n    int _8879 = int(fa_mesh_fs_params[60].x);\n    ivec2 _8887 = ivec2(int(fa_mesh_fs_params[60].y), int(fa_mesh_fs_params[60].z));\n    int param = _8871;\n    int param_1 = _8875;\n    float _8895 = _8855.y;\n    float param_2 = _8895;\n    int param_3 = _8879;\n    ivec2 param_4 = _8887;\n    int _8903 = _8871 + 1;\n    int param_5 = _8903;\n    int param_6 = _8875;\n    float param_7 = _8895;\n    int param_8 = _8879;\n    ivec2 param_9 = _8887;\n    int _8917 = _8875 + 1;\n    int param_10 = _8871;\n    int param_11 = _8917;\n    float param_12 = _8895;\n    int param_13 = _8879;\n    ivec2 param_14 = _8887;\n    int param_15 = _8903;\n    int param_16 = _8917;\n    float param_17 = _8895;\n    int param_18 = _8879;\n    ivec2 param_19 = _8887;\n    float _8947 = _8867.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8947), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8947), _8867.y));\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8588 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8598 = _8588 + vec3(dot(_8588, _8588.yzx + vec3(33.3300018310546875)));\n    return fract((_8598.x + _8598.y) * _8598.z);\n}\n\nfloat fa_vnoise(vec2 p)\n{\n    vec2 _8612 = floor(p);\n    vec2 _8615 = fract(p);\n    vec2 _8623 = (_8615 * _8615) * (vec2(3.0) - (_8615 * 2.0));\n    vec2 param = _8612;\n    vec2 param_1 = _8612 + vec2(1.0, 0.0);\n    float _8632 = _8623.x;\n    vec2 param_2 = _8612 + vec2(0.0, 1.0);\n    vec2 param_3 = _8612 + vec2(1.0);\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8632), mix(fa_hash21(param_2), fa_hash21(param_3), _8632), _8623.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain)\n{\n    vec2 _8652 = xz * 3.0;\n    vec2 _8655 = floor(_8652);\n    vec2 param = _8655 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8673 = fract(_8652) - vec2(0.5);\n    vec2 param_1 = _8655 + vec2(3.0);\n    vec2 param_2 = _8655 + vec2(29.0);\n    vec2 _8691 = _8673 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8655 + vec2(17.0);\n    float _8703 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8706 = length(_8691);\n    float _8711 = _8706 - (_8703 * 0.3499999940395355224609375);\n    return (_8691 / vec2(max(_8706, 9.9999997473787516355514526367188e-05))) * (sin(_8711 * 70.0) * (((1.0 - _8703) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8711)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8673.x), abs(_8673.y)))));\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8963 = clamp(fa_mesh_fs_params[58].x, 0.0, 1.0);\n    float wet = _8963;\n    float _8967 = clamp(fa_mesh_fs_params[58].y, 0.0, 1.0);\n    float snow = _8967;\n    float _8971 = clamp(fa_mesh_fs_params[58].w, 0.0, 1.0);\n    float pud = _8971;\n    if (((_8963 <= 0.0) && (_8967 <= 0.0)) && (_8971 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8987 = 1.0 - fa_shelter(param);\n    float _8989 = wet;\n    float _8990 = _8989 * _8987;\n    wet = _8990;\n    float _8992 = snow;\n    float _8993 = _8992 * _8987;\n    snow = _8993;\n    float _8995 = pud;\n    float _8996 = _8995 * _8987;\n    pud = _8996;\n    if (((_8990 <= 0.0) && (_8993 <= 0.0)) && (_8996 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9011 = s.normal;\n    float _9015 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9011).y);\n    float _9018 = s.metallic;\n    float _9020 = 1.0 - clamp(_9018, 0.0, 1.0);\n    float _9024 = 1.0 - _9015;\n    float _9025 = wet * _9024;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9025) * _9020));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9025);\n    float _9048 = (0.300000011920928955078125 * _9025) * _9020;\n    if (_9048 > s.clearcoat)\n    {\n        s.clearcoat = _9048;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9061;\n    if (pud > 0.0)\n    {\n        _9061 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9061 = 0.0;\n    }\n    if (_9061 > 0.0)\n    {\n        vec2 param_1 = fa_world_pos.xz * 0.4000000059604644775390625;\n        vec2 param_2 = (fa_world_pos.xz * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float _9107 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1) * 0.64999997615814208984375) + (fa_vnoise(param_2) * 0.3499999940395355224609375))) * _9061) * _9024;\n        if (_9107 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9107));\n            float _9122 = clamp(fa_mesh_fs_params[59].x, 0.0, 1.0);\n            if (_9122 > 0.0)\n            {\n                vec2 param_3 = fa_world_pos.xz;\n                float param_4 = _9122;\n                vec2 _9132 = fa_ripples(param_3, param_4);\n                n += (vec3(_9132.x, 0.0, _9132.y) * _9107);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9107));\n            s.metallic *= (1.0 - _9107);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9107);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9107);\n            s.clearcoat = max(s.clearcoat, _9107);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9015 * 0.949999988079071044921875));\n    s.metallic *= _9024;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9015);\n    s.clearcoat *= _9024;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _685 = fa_dither_noise();\n        bool _688;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _688 = _685 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _688 = _685 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_688)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4942 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4950 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4953 = int(_4942);\n    int _4956 = int(_4950);\n    float _4966 = _4950 - float(_4956);\n    int _5021 = (_4953 * 9) + _4956;\n    int _5041 = ((_4953 + 1) * 9) + _4956;\n    return mix(mix(_5017[_5021], _5017[_5021 + 1], _4966), mix(_5017[_5041], _5017[_5041 + 1], _4966), _4942 - float(_4953));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11144 = false;\n    float _11145 = 1.0;\n    float _11146 = 1.0;\n    float _11147 = 1.0;\n    float _11148 = 0.0;\n    float _11149 = 0.0;\n    float _11150 = 0.0;\n    float _11151 = 0.0;\n    float _11153 = 1.0;\n    bool _11154 = false;\n    vec3 _11155 = vec3(0.0);\n    float _11156 = 1.0;\n    float _11157 = 1.0;\n    float _11158 = 1.0;\n    float _11159 = 0.0;\n    float _11160 = 0.0;\n    vec3 _11161 = vec3(1.0, 0.0, 0.0);\n    vec3 _11162 = vec3(0.0, 0.0, 1.0);\n    float _11163 = 1.0;\n    float _11164 = 1.0;\n    bool _11165 = false;\n    float _11166 = 0.0;\n    vec3 _11167 = vec3(1.0, 0.0, 0.0);\n    float _11168 = 0.0;\n    float _11169 = 0.0;\n    vec3 _11170 = vec3(1.0);\n    float _11171 = 0.0;\n    float _5101 = clamp(s.specular, 0.0, 1.0);\n    float _5105 = clamp(s.ior, 1.0, 3.0);\n    bool _5110 = (_5101 != 1.0) || (_5105 != 1.5);\n    bool _5119;\n    if (!_5110)\n    {\n        _5119 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5119 = _5110;\n    }\n    if (_5119)\n    {\n        float _5127 = (_5105 - 1.0) / (_5105 + 1.0);\n        f0 = mix(min(vec3(_5127 * _5127) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5101, s.albedo, vec3(metallic));\n        _11145 = mix(_5101, 1.0, metallic);\n        _11144 = true;\n    }\n    float _5154 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5154 > 0.0)\n    {\n        float _5162 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11148 = _5154;\n        _11149 = _5162;\n        float _5169 = _5162 * _5162;\n        _11150 = _5169;\n        _11151 = _5169 * _5169;\n        float _5181 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11153 = _5181;\n        _11146 = 1.0 - (_5154 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5181, 0.0, 1.0), 5.0))));\n        _11144 = true;\n    }\n    vec3 _5200 = max(s.sheen_color, vec3(0.0));\n    float _5209 = max(_5200.x, max(_5200.y, _5200.z));\n    if (_5209 > 0.0)\n    {\n        float _5217 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11154 = true;\n        _11155 = _5200;\n        _11156 = _5217;\n        _11157 = _5217 * _5217;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5217;\n        float _5234 = fa_sheen_albedo(param, param_1);\n        _11159 = _5234;\n        _11158 = 1.0 - min(_5209 * _5234, 1.0);\n        _11144 = true;\n    }\n    _11147 = _11146 * _11158;\n    float _5253 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5253 != 0.0)\n    {\n        vec3 _5268 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5268;\n        if (dot(_5268, _5268) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5280 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5280.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5280.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5280.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5284 = t;\n        vec3 _5285 = normalize(_5284);\n        t = _5285;\n        vec3 _5310 = normalize((_5285 * cos(s.anisotropy_rotation)) + ((cross(n, _5285) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11161 = _5310;\n        _11162 = cross(n, _5310);\n        float _5320 = roughness * roughness;\n        float _5326 = mix(_5320, 1.0, _5253 * _5253);\n        bool _5328 = _5253 > 0.0;\n        _11163 = _5328 ? _5326 : _5320;\n        _11164 = _5328 ? _5320 : _5326;\n        _11160 = _5253;\n        _11144 = true;\n    }\n    float _5345 = clamp(s.hair, 0.0, 1.0);\n    if (_5345 > 0.0)\n    {\n        vec3 _5360 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5360;\n        if (dot(_5360, _5360) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5371 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5371.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5371.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5371.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5375 = t_1;\n        vec3 _5376 = normalize(_5375);\n        t_1 = _5376;\n        vec3 _5385 = cross(n, _5376) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11167 = normalize((t_1 * s.hair_flow.x) + (_5385 * s.hair_flow.y));\n        }\n        else\n        {\n            _11167 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5385 * sin(s.anisotropy_rotation)));\n        }\n        _11165 = true;\n        _11166 = _5345;\n        _11168 = clamp(s.hair_shift, -1.0, 1.0);\n        _11169 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11170 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11171 = clamp(s.hair_wrap, 0.0, 1.0) * _5345;\n        _11144 = true;\n    }\n    return FaLayers(_11144, _11145, _11146, _11147, _11148, _11149, _11150, _11151, i.world_normal, _11153, _11154, _11155, _11156, _11157, _11158, _11159, _11160, _11161, _11162, _11163, _11164, _11165, _11166, _11167, _11168, _11169, _11170, _11171);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4097 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4097;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[58].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4753 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4758 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4753 > 0.0005000000237487256526947021484375)\n    {\n        if (_4758)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4753;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4753;\n        }\n    }\n    bool _4809 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4809)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4840 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4840)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4758 || _4809) || _4840)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4117 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4120 = _4117.x;\n    float _4122 = _4117.z;\n    vec2 e = vec2(_4120, _4122);\n    if (_4117.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4122)) * ((_4120 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4120)) * ((_4122 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9221 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9226 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9231 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9236 = fa_light_texel(param_3);\n    bool _9239 = _9236.z < 0.5;\n    bool _9247;\n    if (!_9239)\n    {\n        _9247 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9247 = _9239;\n    }\n    if (_9247)\n    {\n        return vec3(0.0);\n    }\n    float _9254 = max(_9221.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9257 = _9226.xyz;\n    vec3 _9261 = _9221.xyz;\n    vec3 _9265 = (fa_world_pos - _9261) / vec3(_9254);\n    vec3 _9274 = min(_9265 + vec3(0.5), (_9257 - vec3(0.5)) - _9265);\n    float _9283 = min(_9274.x, min(_9274.y, _9274.z));\n    if (!(_9283 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9298 = _9257 - vec3(1.0);\n    vec3 _9299 = clamp(_9265, vec3(0.0), _9298);\n    vec3 _9307 = min(floor(_9299), max(_9257 - vec3(2.0), vec3(0.0)));\n    vec3 _9311 = _9299 - _9307;\n    vec3 _9322 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9254));\n    int _9327 = int(_9231.y + 0.5);\n    float _9332 = 0.3257350027561187744140625 * n.y;\n    float _9336 = 0.3257350027561187744140625 * n.z;\n    float _9340 = 0.3257350027561187744140625 * n.x;\n    float _9347 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9354 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9363 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9370 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9383 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9390 = 8 + int(_9236.w);\n    float _9417;\n    float _9430;\n    float _9444;\n    for (int k = 0; k < _9390; k++)\n    {\n        float _9403 = float(k & 1);\n        float _9407 = float((k >> 1) & 1);\n        float _9411 = float((k >> 2) & 1);\n        if (_9403 > 0.5)\n        {\n            _9417 = _9311.x;\n        }\n        else\n        {\n            _9417 = 1.0 - _9311.x;\n        }\n        if (_9407 > 0.5)\n        {\n            _9430 = _9311.y;\n        }\n        else\n        {\n            _9430 = 1.0 - _9311.y;\n        }\n        if (_9411 > 0.5)\n        {\n            _9444 = _9311.z;\n        }\n        else\n        {\n            _9444 = 1.0 - _9311.z;\n        }\n        float _9454 = (_9417 * _9430) * _9444;\n        if (!(_9454 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9467 = min(_9307 + vec3(_9403, _9407, _9411), _9298);\n        int _9487 = int(((_9231.x + _9467.x) + (_9226.x * (_9467.y + (_9226.y * _9467.z)))) + 0.5);\n        vec2 _9502 = vec2(float(_9487 % _9327) * 10.0, 1024.0 + (float(_9487 / _9327) * 11.0));\n        vec2 param_4 = _9502 + vec2(9.5, 10.5);\n        vec4 _9510 = fa_gi_fetch(param_4);\n        bool _9513 = _9510.y < 0.5;\n        bool _9522;\n        if (!_9513)\n        {\n            _9522 = _9510.x > _9236.y;\n        }\n        else\n        {\n            _9522 = _9513;\n        }\n        if (_9522)\n        {\n            continue;\n        }\n        vec3 _9534 = _9322 - (_9261 + (_9467 * _9254));\n        float _9537 = length(_9534);\n        vec3 _9543 = _9534 / vec3(max(_9537, 9.9999997473787516355514526367188e-05));\n        float _9553 = max(9.9999997473787516355514526367188e-05, (dot(-_9543, n) + 1.0) * 0.5);\n        float w = _9454 * (_9553 * _9553);\n        vec3 param_5 = _9543;\n        vec2 param_6 = (_9502 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9572 = fa_gi_fetch(param_6);\n        float _9579 = _9537 / max(_9231.z, 9.9999997473787516355514526367188e-05);\n        float _9582 = _9572.x;\n        if (_9579 > _9582)\n        {\n            float _9595 = max(_9572.y - (_9582 * _9582), 0.0);\n            float _9600 = _9579 - _9582;\n            float _9609 = _9595 / max(_9595 + (_9600 * _9600), 9.9999999600419720025001879548654e-13);\n            w *= ((_9609 * _9609) * _9609);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9502 + vec2(0.5, 10.5);\n        vec2 param_8 = _9502 + vec2(1.5, 10.5);\n        vec2 param_9 = _9502 + vec2(2.5, 10.5);\n        vec2 param_10 = _9502 + vec2(3.5, 10.5);\n        vec2 param_11 = _9502 + vec2(4.5, 10.5);\n        vec2 param_12 = _9502 + vec2(5.5, 10.5);\n        vec2 param_13 = _9502 + vec2(6.5, 10.5);\n        vec2 param_14 = _9502 + vec2(7.5, 10.5);\n        vec2 param_15 = _9502 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9332)) + (fa_gi_fetch(param_9).xyz * _9336)) + (fa_gi_fetch(param_10).xyz * _9340)) + (fa_gi_fetch(param_11).xyz * _9347)) + (fa_gi_fetch(param_12).xyz * _9354)) + (fa_gi_fetch(param_13).xyz * _9363)) + (fa_gi_fetch(param_14).xyz * _9370)) + (fa_gi_fetch(param_15).xyz * _9383)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9283 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9732;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9732 = _9236.x;\n    }\n    else\n    {\n        _9732 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9231.w * _9732);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9756 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9761 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9766 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9766) && (k < 8); k++)\n    {\n        int param = _9761 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9756;\n        vec3 _9791 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9796 = param_3 * left;\n        acc += (_9791 * _9796);\n        left -= _9796;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9825 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9825;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9867 = vec4(fa_world_pos, 1.0);\n        vec2 _9886 = vec2(dot(fa_mesh_fs_params[26], _9867), dot(fa_mesh_fs_params[27], _9867)) / vec2(max(dot(fa_mesh_fs_params[28], _9867), 9.9999997473787516355514526367188e-05));\n        float _9895;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9895 = (_9886.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9895 = 0.5 - (_9886.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9886.x * 0.5) + 0.5, _9895) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6916;\n    if (fa_lm.z > 0.5)\n    {\n        _6916 = 0.0;\n    }\n    else\n    {\n        _6916 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6927 = _6916 < 1.0;\n    bool _6933;\n    if (_6927)\n    {\n        int param = li;\n        _6933 = fa_light_baked(param);\n    }\n    else\n    {\n        _6933 = _6927;\n    }\n    return _6933 ? _6916 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _938 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _951 = (c - (ru * hx)) - p;\n        vec3 _957 = ru * (2.0 * hx);\n        float _963 = max(dot(_957, _957), 9.9999999392252902907785028219223e-09);\n        float _967 = dot(_951, _957);\n        float t = clamp((-_967) / _963, 0.0, 1.0);\n        if (_938)\n        {\n            float _982 = dot(r, _957);\n            float _988 = _963 - (_982 * _982);\n            if (abs(_988) > (9.9999997473787516355514526367188e-06 * _963))\n            {\n                t = clamp(((dot(r, _951) * _982) - _967) / _988, 0.0, 1.0);\n            }\n        }\n        return (p + _951) + (_957 * t);\n    }\n    vec3 q = p;\n    float _1020 = dot(r, axis);\n    bool _1028;\n    if (_938)\n    {\n        _1028 = abs(_1020) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1028 = _938;\n    }\n    if (_1028)\n    {\n        float _1038 = dot(c - p, axis) / _1020;\n        if (_1038 > 0.0)\n        {\n            q = p + (r * _1038);\n        }\n    }\n    vec3 _1051 = q - c;\n    vec2 xy = vec2(dot(_1051, ru), dot(_1051, uu));\n    if (shape > 0.5)\n    {\n        float _1066 = length(xy);\n        if (_1066 > hx)\n        {\n            xy *= (hx / _1066);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _705 = abs(d);\n    float _707 = _705.x;\n    float _709 = _705.y;\n    bool _710 = _707 >= _709;\n    bool _718;\n    if (_710)\n    {\n        _718 = _707 >= _705.z;\n    }\n    else\n    {\n        _718 = _710;\n    }\n    int _719;\n    if (_718)\n    {\n        _719 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _733;\n        if (_709 >= _705.z)\n        {\n            _733 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _733 = (d.z > 0.0) ? 4 : 5;\n        }\n        _719 = _733;\n    }\n    return _719;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _858 = dot(d, right);\n    float _862 = dot(d, up);\n    float _873;\n    if (((_858 * _858) + (_862 * _862)) > 1.0000000133514319600180897396058e-10)\n    {\n        _873 = atan(_862, _858) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _873 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_873 - floor(_873)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1104 = fa_light_base(param);\n    bool _1108 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1104;\n    vec4 _1112 = fa_light_texel(param_1);\n    int param_2 = _1104 + 1;\n    vec4 _1117 = fa_light_texel(param_2);\n    float _1120 = _1117.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1132 = _1108 && (_1120 > 2.5);\n    fa_light_is_area = _1132;\n    bool _1134 = _1120 < 0.5;\n    vec3 l;\n    if (_1134)\n    {\n        l = normalize(_1112.xyz);\n        if (_1108)\n        {\n            int param_3 = _1104 + 6;\n            vec4 _1148 = fa_light_texel(param_3);\n            if (_1148.z > 0.5)\n            {\n                int param_4 = _1104 + 4;\n                vec4 _1158 = fa_light_texel(param_4);\n                int param_5 = _1104 + 5;\n                vec4 _1163 = fa_light_texel(param_5);\n                vec2 param_6 = _1148.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1158.xyz) * _1158.w, (-dot(world_pos, _1163.xyz)) * _1163.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1193 = _1112.xyz;\n        vec3 _1195 = _1193 - world_pos;\n        vec3 to_light = _1195;\n        float _1198 = length(_1195);\n        float reach = _1198;\n        bool front = true;\n        if (_1132)\n        {\n            int param_8 = _1104 + 7;\n            reach = max(_1198 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1104 + 4;\n            vec4 _1222 = fa_light_texel(param_9);\n            int param_10 = _1104 + 5;\n            vec4 _1227 = fa_light_texel(param_10);\n            int param_11 = _1104 + 6;\n            vec4 _1232 = fa_light_texel(param_11);\n            float _1233 = _1232.w;\n            int param_12 = _1104 + 2;\n            vec3 _1240 = normalize(fa_light_texel(param_12).xyz);\n            bool _1242 = _1233 > 1.5;\n            bool _1250;\n            if (!_1242)\n            {\n                _1250 = dot(_1240, to_light) < 0.0;\n            }\n            else\n            {\n                _1250 = _1242;\n            }\n            front = _1250;\n            vec3 r = vec3(0.0);\n            vec3 _1259 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1263 = dot(n, n) > 0.5;\n            bool _1271;\n            if (_1263)\n            {\n                _1271 = dot(_1259, _1259) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1271 = _1263;\n            }\n            if (_1271)\n            {\n                r = reflect(-normalize(_1259), normalize(n));\n            }\n            vec3 param_13 = _1193;\n            vec3 param_14 = _1240;\n            vec3 param_15 = _1222.xyz;\n            vec3 param_16 = _1227.xyz;\n            float param_17 = _1222.w;\n            float param_18 = _1227.w;\n            float param_19 = _1233;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1307 = length(to_light);\n        dist = _1307;\n        l = to_light / vec3(max(_1307, 9.9999997473787516355514526367188e-05));\n        float _1321 = reach / max(_1112.w, 0.001000000047497451305389404296875);\n        float _1327 = clamp(1.0 - (_1321 * _1321), 0.0, 1.0);\n        float _1329;\n        if (front)\n        {\n            _1329 = _1327 * _1327;\n        }\n        else\n        {\n            _1329 = 0.0;\n        }\n        atten = _1329;\n        bool _1340 = _1120 < 2.5;\n        if ((_1120 > 1.5) && _1340)\n        {\n            int param_22 = _1104 + 2;\n            vec4 _1348 = fa_light_texel(param_22);\n            float _1358 = _1348.w;\n            int param_23 = _1104 + 3;\n            vec4 _1363 = fa_light_texel(param_23);\n            float _1364 = _1363.x;\n            float cos_inner = _1364;\n            if (_1364 > 1.5)\n            {\n                cos_inner = mix(_1358, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1358, cos_inner, dot(-l, normalize(_1348.xyz)));\n        }\n        if (_1108 && (_1120 < 1.5))\n        {\n            int param_24 = _1104 + 6;\n            vec4 _1388 = fa_light_texel(param_24);\n            if (_1388.z > 0.5)\n            {\n                vec3 _1396 = -to_light;\n                int param_25 = _1104 + 4;\n                int param_26 = _1104 + 5;\n                vec3 _1410 = fa_light_texel(param_25).xyz;\n                vec3 _1414 = fa_light_texel(param_26).xyz;\n                vec3 _1423 = vec3(dot(_1396, _1410), dot(_1396, _1414), dot(_1396, cross(_1410, _1414)));\n                vec3 param_27 = _1423;\n                int _1427 = fa_cube_face(param_27);\n                int param_28 = _1427;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1454 = vec2(dot(_1423, cross(param_29, param_30)), dot(_1423, param_30)) / vec2(max(dot(_1423, param_29), 9.9999997473787516355514526367188e-05));\n                int _1458 = _1427 / 3;\n                vec2 param_31 = _1388.xy + (vec2(float(_1427 - (_1458 * 3)), float(_1458)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1454.x), 0.5 - (0.5 * _1454.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1104 + 7;\n            vec4 _1488 = fa_light_texel(param_33);\n            if (_1488.z > 0.5)\n            {\n                int param_34 = _1104 + 2;\n                int param_35 = _1104 + 4;\n                int param_36 = _1104 + 5;\n                vec2 param_37 = _1488.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1108 && _1340)\n            {\n                int param_42 = _1104 + 6;\n                vec4 _1535 = fa_light_texel(param_42);\n                int param_43 = _1104 + 7;\n                vec4 _1540 = fa_light_texel(param_43);\n                bool _1543 = _1535.z > 0.5;\n                bool _1550;\n                if (!_1543)\n                {\n                    _1550 = _1540.z > 0.5;\n                }\n                else\n                {\n                    _1550 = _1543;\n                }\n                if (_1550)\n                {\n                    int param_44 = _1104 + 2;\n                    vec4 _1557 = fa_light_texel(param_44);\n                    vec3 _1561 = normalize(_1557.xyz);\n                    int param_45 = _1104 + 4;\n                    vec4 _1566 = fa_light_texel(param_45);\n                    int param_46 = _1104 + 5;\n                    vec4 _1571 = fa_light_texel(param_46);\n                    if (_1543)\n                    {\n                        vec3 _1579 = -to_light;\n                        float _1586 = _1557.w;\n                        float _1602 = 0.5 / max(dot(_1579, _1561) * (sqrt(max(1.0 - (_1586 * _1586), 0.0)) / max(_1586, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1535.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1579, _1566.xyz) * _1602), 0.5 - (dot(_1579, _1571.xyz) * _1602));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1540.z > 0.5)\n                    {\n                        vec2 param_49 = _1540.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1561;\n                        vec3 param_52 = _1566.xyz;\n                        vec3 param_53 = _1571.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11132 = _1117.xyz * atten;\n    if (_1108)\n    {\n        _11132 *= fa_light_tint;\n    }\n    int _1671;\n    if (_1134)\n    {\n        _1671 = 0;\n    }\n    else\n    {\n        _1671 = ((_1120 > 1.5) && (_1120 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11132, atten, 1.0, dist, _1671);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2397;\n    if (i == 0)\n    {\n        _2397 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2413;\n        if (i == 1)\n        {\n            _2413 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2421;\n            if (i == 2)\n            {\n                _2421 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2421 = fa_shadows[24].w;\n            }\n            _2413 = _2421;\n        }\n        _2397 = _2413;\n    }\n    return _2397;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2454 = fa_shadow_depth(param, param_1);\n    float _2458;\n    if (conv.x < 0.5)\n    {\n        _2458 = _2454;\n    }\n    else\n    {\n        _2458 = (conv.y * conv.z) / (conv.z - (_2454 * (conv.z - conv.y)));\n    }\n    return _2458;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2504 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2510 = vec2(cos(_2504), sin(_2504));\n    vec2 dir = _2510;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2519;\n        if (k < 0.0)\n        {\n            _2519 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2519 = k;\n        }\n        float _2538 = clamp((_2519 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2557 = sqrt((float(i) + 0.5) * 0.0625) * _2538;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2557));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2571 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2571 < (zr - (_2557 * plane)))\n            {\n                sum += _2571;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2599 = sum / cnt;\n        float _2609;\n        if (k < 0.0)\n        {\n            _2609 = (-k) / max(_2599, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2609 = k;\n        }\n        radius = clamp(((max(zr - _2599, 0.0) * unit) * _2609) / texel_m, 1.5, 16.0);\n        dir = _2510;\n    }\n    float lit = 0.0;\n    int _2635 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2635; i_1++)\n    {\n        float _2654 = sqrt((float(i_1) + 0.5) / float(_2635)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2654));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2654 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2635);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2700 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2705 = clamp(dot(n, l), 0.0, 1.0);\n    float _2711 = sqrt(1.0 - (_2705 * _2705));\n    float _2719 = min(_2711 / max(_2705, 0.20000000298023223876953125), 4.0);\n    float _2724;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2724 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2724 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2749 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2724 * _2711)), 1.0);\n    float _2756 = _2749.x;\n    bool _2759 = _2756 < fa_shadows[ci * 1 + 16].x;\n    bool _2768;\n    if (!_2759)\n    {\n        _2768 = _2756 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2768 = _2759;\n    }\n    bool _2777;\n    if (!_2768)\n    {\n        _2777 = _2749.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2777 = _2768;\n    }\n    bool _2786;\n    if (!_2777)\n    {\n        _2786 = _2749.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2786 = _2777;\n    }\n    bool _2793;\n    if (!_2786)\n    {\n        _2793 = _2749.z > 1.0;\n    }\n    else\n    {\n        _2793 = _2786;\n    }\n    if (_2793)\n    {\n        return -1.0;\n    }\n    float _2801;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2801 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2801 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2749.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2749.z - ((_2801 * (1.0 + (0.5 * _2719))) / _2700);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2700;\n    float param_5 = _2700 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2719, 3.0)) * 0.5) / _2700;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3179 = int(fa_shadows[25].x + 0.5);\n    if (_3179 < 1)\n    {\n        return 1.0;\n    }\n    float _3194 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3179 - 1;\n    if (_3194 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3206 = _3179 > 1;\n    bool _3213;\n    if (_3206)\n    {\n        _3213 = _3194 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3213 = _3206;\n    }\n    if (_3213)\n    {\n        ci = 1;\n    }\n    bool _3217 = _3179 > 2;\n    bool _3224;\n    if (_3217)\n    {\n        _3224 = _3194 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3224 = _3217;\n    }\n    if (_3224)\n    {\n        ci = 2;\n    }\n    bool _3228 = _3179 > 3;\n    bool _3235;\n    if (_3228)\n    {\n        _3235 = _3194 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3235 = _3228;\n    }\n    if (_3235)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3246 = min(_3179, 4);\n    float _3287;\n    for (int c = ci; c < _3246; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3266 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3266;\n            break;\n        }\n        if (_3266 < 0.0)\n        {\n            continue;\n        }\n        s = _3266;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3287 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3287 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3306 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3287, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3194 - (fa_shadow_split_at(param_7) - _3306)) / _3306, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3338;\n        if ((ci + 1) < _3179)\n        {\n            _3338 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3338 = 1.0;\n        }\n        s = mix(s, _3338, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3446 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3452;\n    if (_3446)\n    {\n        _3452 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3452 = _3446;\n    }\n    if (_3452)\n    {\n        float _3466 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3474 = vec4(fa_world_pos, 1.0);\n        float _3480 = dot(fa_mesh_fs_params[28], _3474);\n        if (_3480 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3499 = vec2(dot(fa_mesh_fs_params[26], _3474), dot(fa_mesh_fs_params[27], _3474)) / vec2(_3480);\n            float _3504 = (_3499.x * 0.5) + 0.5;\n            float _3508;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3508 = (_3499.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3508 = 0.5 - (_3499.y * 0.5);\n            }\n            bool _3524 = _3504 >= 0.0;\n            bool _3530;\n            if (_3524)\n            {\n                _3530 = _3504 < 1.0;\n            }\n            else\n            {\n                _3530 = _3524;\n            }\n            bool _3536;\n            if (_3530)\n            {\n                _3536 = _3508 >= 0.0;\n            }\n            else\n            {\n                _3536 = _3530;\n            }\n            bool _3542;\n            if (_3536)\n            {\n                _3542 = _3508 < 1.0;\n            }\n            else\n            {\n                _3542 = _3536;\n            }\n            if (_3542)\n            {\n                vec4 _3567 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3504, _3508) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3570 = _3567.w > 0.5;\n                bool _3586;\n                if (_3570)\n                {\n                    _3586 = abs(_3466 - _3567.x) <= (((0.00200000009499490261077880859375 * _3466) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3586 = _3570;\n                }\n                if (_3586)\n                {\n                    rt_hit = true;\n                    rt_vis = _3567.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3593 = !rt_hit;\n    bool _3600;\n    if (!_3593)\n    {\n        _3600 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3600 = _3593;\n    }\n    if (_3600)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3616;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3616 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3616 = rt_vis;\n        }\n        return _3616;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3639 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3642 = _3639.w > 0.5;\n    bool _3652;\n    if (_3642)\n    {\n        _3652 = abs(d - _3639.x) <= tol;\n    }\n    else\n    {\n        _3652 = _3642;\n    }\n    if (_3652)\n    {\n        best = min(best, mod(floor(_3639.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2859 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2866;\n    if (!_2859)\n    {\n        _2866 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2866 = _2859;\n    }\n    if (_2866)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2879 = fa_light_texel(param);\n    float _2880 = _2879.x;\n    if (_2880 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2889 = int(_2880 + 0.5);\n    int param_1 = _2889;\n    vec4 _2893 = fa_light_texel(param_1);\n    int param_2 = _2889 + 1;\n    vec4 _2898 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2901 = _2893.y;\n    if (_2901 > 0.0)\n    {\n        float _2918 = 1.0 - smoothstep(0.75 * _2901, _2901, length(world - fa_shadows[27].xyz));\n        fade = _2918;\n        if (_2918 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2893.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2942 = (_2889 + 2) + (face * 6);\n    int param_4 = _2942;\n    int param_5 = _2942 + 1;\n    int param_6 = _2942 + 3;\n    vec4 _2956 = fa_light_texel(param_6);\n    int param_7 = _2942 + 4;\n    vec4 _2961 = fa_light_texel(param_7);\n    int param_8 = _2942 + 5;\n    vec4 _2966 = fa_light_texel(param_8);\n    float _2978 = _2966.x * max(dot(_2956, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2983 = clamp(dot(n, l), 0.0, 1.0);\n    float _3006 = clamp(dot(n, _2956.xyz), -1.0, 1.0);\n    float _3025 = min(sqrt(1.0 - (_3006 * _3006)) / max(abs(dot(n, world - lpos)) / max(dot(_2956, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3028 = _2898.y;\n    float _3030;\n    if (_3028 > 0.0)\n    {\n        _3030 = _3028;\n    }\n    else\n    {\n        _3030 = 1.5 * _2978;\n    }\n    vec4 _3050 = vec4(world + (n * (_3030 * sqrt(1.0 - (_2983 * _2983)))), 1.0);\n    float _3054 = dot(_2956, _3050);\n    float _3057 = _2966.y;\n    if (_3054 < _3057)\n    {\n        return 1.0;\n    }\n    vec2 _3072 = vec2(dot(fa_light_texel(param_4), _3050), dot(fa_light_texel(param_5), _3050)) / vec2(_3054);\n    float _3074 = _3072.x;\n    bool _3077 = _3074 < _2961.x;\n    bool _3086;\n    if (!_3077)\n    {\n        _3086 = _3074 > _2961.z;\n    }\n    else\n    {\n        _3086 = _3077;\n    }\n    bool _3095;\n    if (!_3086)\n    {\n        _3095 = _3072.y < _2961.y;\n    }\n    else\n    {\n        _3095 = _3086;\n    }\n    bool _3104;\n    if (!_3095)\n    {\n        _3104 = _3072.y > _2961.w;\n    }\n    else\n    {\n        _3104 = _3095;\n    }\n    if (_3104)\n    {\n        return 1.0;\n    }\n    float _3110 = _2898.x;\n    float _3112;\n    if (_3110 > 0.0)\n    {\n        _3112 = _3110;\n    }\n    else\n    {\n        _3112 = 1.5 * _2978;\n    }\n    vec2 param_9 = _3072;\n    vec4 param_10 = _2961;\n    float param_11 = _3054 - (_3112 * (1.0 + (0.5 * _3025)));\n    float param_12 = _2978;\n    float param_13 = 1.0;\n    float param_14 = _2966.z * 0.25;\n    float param_15 = (_2978 * min(_3025, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3057, _2966.z);\n    int param_17 = int(_2893.z + 0.5);\n    float param_18 = _2893.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3672 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3678;\n    if (_3672)\n    {\n        _3678 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3678 = _3672;\n    }\n    bool _3684;\n    if (_3678)\n    {\n        _3684 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3684 = _3678;\n    }\n    if (_3684)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3696 = fa_light_texel(param);\n        float _3697 = _3696.z;\n        if (_3697 > 0.5)\n        {\n            traced = true;\n            float _3710 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3716 = ((0.00200000009499490261077880859375 * _3710) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3722 = vec4(world, 1.0);\n            float _3727 = dot(fa_mesh_fs_params[28], _3722);\n            if (_3727 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3744 = vec2(dot(fa_mesh_fs_params[26], _3722), dot(fa_mesh_fs_params[27], _3722)) / vec2(_3727);\n                float _3749 = (_3744.x * 0.5) + 0.5;\n                float _3753;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3753 = (_3744.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3753 = 0.5 - (_3744.y * 0.5);\n                }\n                bool _3769 = _3749 >= 0.0;\n                bool _3775;\n                if (_3769)\n                {\n                    _3775 = _3749 < 1.0;\n                }\n                else\n                {\n                    _3775 = _3769;\n                }\n                bool _3781;\n                if (_3775)\n                {\n                    _3781 = _3753 >= 0.0;\n                }\n                else\n                {\n                    _3781 = _3775;\n                }\n                bool _3787;\n                if (_3781)\n                {\n                    _3787 = _3753 < 1.0;\n                }\n                else\n                {\n                    _3787 = _3781;\n                }\n                if (_3787)\n                {\n                    ivec2 _3794 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3805 = clamp(ivec2(vec2(_3749, _3753) * fa_mesh_fs_params[24].zw), ivec2(0), _3794 - ivec2(1));\n                    float _3809;\n                    if (_3697 < 1.5)\n                    {\n                        _3809 = 1.0;\n                    }\n                    else\n                    {\n                        _3809 = (_3697 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3824 = texelFetch(fa_screen_tex_fa_shadow_smp, _3805, 0);\n                    bool _3827 = _3824.w > 0.5;\n                    bool _3837;\n                    if (_3827)\n                    {\n                        _3837 = abs(_3710 - _3824.x) <= _3716;\n                    }\n                    else\n                    {\n                        _3837 = _3827;\n                    }\n                    if (_3837)\n                    {\n                        best = mod(floor(_3824.z / _3809), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3805 + ivec2(-1);\n                        ivec2 param_2 = _3794;\n                        float param_3 = _3710;\n                        float param_4 = _3716;\n                        float param_5 = _3809;\n                        float param_6 = best;\n                        float _3863 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3863;\n                        ivec2 param_7 = _3805 + ivec2(0, -1);\n                        ivec2 param_8 = _3794;\n                        float param_9 = _3710;\n                        float param_10 = _3716;\n                        float param_11 = _3809;\n                        float param_12 = _3863;\n                        float _3878 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3878;\n                        ivec2 param_13 = _3805 + ivec2(1, -1);\n                        ivec2 param_14 = _3794;\n                        float param_15 = _3710;\n                        float param_16 = _3716;\n                        float param_17 = _3809;\n                        float param_18 = _3878;\n                        float _3893 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3893;\n                        ivec2 param_19 = _3805 + ivec2(-1, 0);\n                        ivec2 param_20 = _3794;\n                        float param_21 = _3710;\n                        float param_22 = _3716;\n                        float param_23 = _3809;\n                        float param_24 = _3893;\n                        float _3908 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3908;\n                        ivec2 param_25 = _3805 + ivec2(1, 0);\n                        ivec2 param_26 = _3794;\n                        float param_27 = _3710;\n                        float param_28 = _3716;\n                        float param_29 = _3809;\n                        float param_30 = _3908;\n                        float _3923 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3923;\n                        ivec2 param_31 = _3805 + ivec2(-1, 1);\n                        ivec2 param_32 = _3794;\n                        float param_33 = _3710;\n                        float param_34 = _3716;\n                        float param_35 = _3809;\n                        float param_36 = _3923;\n                        float _3938 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3938;\n                        ivec2 param_37 = _3805 + ivec2(0, 1);\n                        ivec2 param_38 = _3794;\n                        float param_39 = _3710;\n                        float param_40 = _3716;\n                        float param_41 = _3809;\n                        float param_42 = _3938;\n                        float _3953 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3953;\n                        ivec2 param_43 = _3805 + ivec2(1);\n                        ivec2 param_44 = _3794;\n                        float param_45 = _3710;\n                        float param_46 = _3716;\n                        float param_47 = _3809;\n                        float param_48 = _3953;\n                        float _3968 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3968;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3971 = !traced;\n    bool _3978;\n    if (!_3971)\n    {\n        _3978 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3978 = _3971;\n    }\n    if (_3978)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6130 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6137;\n    if (!_6130)\n    {\n        _6137 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6137 = _6130;\n    }\n    if (_6137)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6150 = fa_light_texel(param);\n    float _6151 = _6150.y;\n    float len = _6151;\n    if (_6151 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6163 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6172 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6163);\n    if (_6172 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6178 = len;\n    float _6181 = min(_6178, 0.89999997615814208984375 * dist);\n    len = _6181;\n    float _6186 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6163);\n    float _6191 = _6186 + (0.5 * _6181);\n    vec3 _6197 = world + (gn * _6186);\n    float _6199 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6260;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6214 = (float(k) + _6199) * 0.083333335816860198974609375;\n        vec3 _6222 = _6197 + (l * (_6214 * len));\n        vec4 _6228 = vec4(_6222, 1.0);\n        float _6233 = dot(fa_mesh_fs_params[28], _6228);\n        if (_6233 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6251 = vec2(dot(fa_mesh_fs_params[26], _6228), dot(fa_mesh_fs_params[27], _6228)) / vec2(_6233);\n        float _6255 = _6251.x * 0.5;\n        float _6256 = _6255 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6260 = (_6251.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6260 = 0.5 - (_6251.y * 0.5);\n        }\n        bool _6276 = _6256 < 0.0;\n        bool _6283;\n        if (!_6276)\n        {\n            _6283 = _6256 >= 1.0;\n        }\n        else\n        {\n            _6283 = _6276;\n        }\n        bool _6290;\n        if (!_6283)\n        {\n            _6290 = _6260 < 0.0;\n        }\n        else\n        {\n            _6290 = _6283;\n        }\n        bool _6297;\n        if (!_6290)\n        {\n            _6297 = _6260 >= 1.0;\n        }\n        else\n        {\n            _6297 = _6290;\n        }\n        if (_6297)\n        {\n            break;\n        }\n        vec4 _6321 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6256, _6260) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6321.w < 0.5)\n        {\n            continue;\n        }\n        float _6339 = (dot(fa_mesh_fs_params[29].xyz, _6222) + fa_mesh_fs_params[29].w) - _6321.x;\n        if ((_6339 > _6186) && (_6339 < _6191))\n        {\n            occ = max(occ, (1.0 - (_6214 * _6214)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6256, 0.5 - _6255), min(_6260, 1.0 - _6260))));\n        }\n    }\n    return 1.0 - (occ * _6172);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7001 = fa_baked_keep(param);\n    if (_7001 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7027 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11215 = _7027.color;\n    float _11216 = _7027.attenuation;\n    float _11217 = _7027.shadow;\n    bool _7030 = _7027.type == 0;\n    if (_7030 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7027.direction;\n        float _7041 = fa_shadow_factor(param_5, param_6);\n        _11217 = _7041;\n        _11215 *= _7041;\n    }\n    else\n    {\n        bool _7052 = _7027.type != 0;\n        bool _7058;\n        if (_7052)\n        {\n            _7058 = _11216 > 0.0;\n        }\n        else\n        {\n            _7058 = _7052;\n        }\n        if (_7058)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7027.direction;\n            float _7077 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11217 = _7077;\n            _11215 *= _7077;\n        }\n    }\n    bool _7087 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7093;\n    if (_7087)\n    {\n        _7093 = _11216 > 0.0;\n    }\n    else\n    {\n        _7093 = _7087;\n    }\n    if (_7093)\n    {\n        float _7100;\n        if (_7030)\n        {\n            _7100 = 1000000000.0;\n        }\n        else\n        {\n            _7100 = _7027._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7027.direction;\n        float param_18 = _7100;\n        float _7118 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11217 *= _7118;\n        _11215 *= _7118;\n    }\n    float _7131 = _11216;\n    float _7132 = _7131 * _7001;\n    _11216 = _7132;\n    vec3 _7136 = _11215;\n    vec3 _7137 = _7136 * _7001;\n    _11215 = _7137;\n    return LightSample(_7027.direction, _7137, _7132, _11217, _7027._distance, _7027.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7171 = v - (n * dot(v, n));\n    vec3 t = _7171;\n    float _7175 = dot(_7171, _7171);\n    float l2 = _7175;\n    if (_7175 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7185;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7185 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7185 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7185;\n        l2 = dot(_7185, _7185);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7572;\n    if ((j == 0) || (j == 7))\n    {\n        _7572 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7582;\n        if ((j == 3) || (j == 4))\n        {\n            _7582 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7582 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7572 = _7582;\n    }\n    float _7603;\n    if ((j == 1) || (j == 2))\n    {\n        _7603 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7612;\n        if ((j == 5) || (j == 6))\n        {\n            _7612 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7612 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7603 = _7612;\n    }\n    return (pc + (ex * _7572)) + (ey * _7603);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7220 = dot(a, a);\n    float _7224 = dot(b, b);\n    if ((_7220 < 1.0000000195414813782625560981111e-24) || (_7224 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7238 = a * inversesqrt(_7220);\n    vec3 _7243 = b * inversesqrt(_7224);\n    float _7247 = dot(_7238, _7243);\n    float _7250 = abs(_7247);\n    float g = (((((((((((0.0416471660137176513671875 * _7250) - 0.1924748718738555908203125) * _7250) + 0.4179156124591827392578125) * _7250) - 0.616057217121124267578125) * _7250) + 0.777722418308258056640625) * _7250) - 0.999542415142059326171875) * _7250) + 1.570791721343994140625;\n    if (_7247 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7247 * _7247), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7238, _7243) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7307 = a.z > 0.0;\n    bool _7311 = b.z > 0.0;\n    if (_7307 && _7311)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7307 != _7311)\n        {\n            vec3 _7346 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7346.z = 0.0;\n            if (_7307)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7346;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7346;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7346;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7346;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7395 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7421 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7447 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7473 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7395;\n    vec3 param_1 = _7421;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7421;\n    vec3 param_7 = _7447;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7447;\n    vec3 param_13 = _7473;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7473;\n    vec3 param_19 = _7395;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7641 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7659;\n    for (int k = 0; k < (2 * _7641); k++)\n    {\n        bool _7656 = k >= _7641;\n        if (_7656)\n        {\n            _7659 = k - _7641;\n        }\n        else\n        {\n            _7659 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7641 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7705 = 2 * _7659;\n            int param_4 = _7705 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7705 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7705 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7742 = bvec4(_7656);\n        vec4 param_16 = vec4(_7742.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7742.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7742.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7742.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7753 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7656)\n        {\n            vec2 _11485 = sum;\n            _11485.y = _11485.y + _7753;\n            sum = _11485;\n        }\n        else\n        {\n            vec2 _11488 = sum;\n            _11488.x = _11488.x + _7753;\n            sum = _11488;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7777 = fa_light_base(param);\n    int param_1 = _7777;\n    int param_2 = _7777 + 1;\n    int param_3 = _7777 + 2;\n    int param_4 = _7777 + 4;\n    vec4 _7799 = fa_light_texel(param_4);\n    int param_5 = _7777 + 5;\n    vec4 _7804 = fa_light_texel(param_5);\n    int param_6 = _7777 + 6;\n    vec4 _7809 = fa_light_texel(param_6);\n    float _7810 = _7809.w;\n    vec3 _7815 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7817 = _7810 < 1.5;\n    bool _7824;\n    if (_7817)\n    {\n        _7824 = dot(normalize(fa_light_texel(param_3).xyz), _7815) >= 0.0;\n    }\n    else\n    {\n        _7824 = _7817;\n    }\n    if (_7824)\n    {\n        return vec3(0.0);\n    }\n    bool _7833 = (_7810 > 0.5) && _7817;\n    float _7837 = _7833 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7840 = _7799.xyz;\n    float _7842 = _7799.w;\n    vec3 _7848 = _7804.xyz;\n    float _7850 = _7804.w;\n    vec3 up = _7848 * (_7850 * _7837);\n    float _7856;\n    if (_7833)\n    {\n        _7856 = (3.1415927410125732421875 * _7842) * _7842;\n    }\n    else\n    {\n        _7856 = (4.0 * _7842) * _7850;\n    }\n    if (_7810 > 1.5)\n    {\n        vec3 _7882 = cross(_7840, -_7815);\n        vec3 perp = _7882;\n        float _7886 = dot(_7882, _7882);\n        vec3 _7889;\n        if (_7886 > 1.0000000133514319600180897396058e-10)\n        {\n            _7889 = perp * inversesqrt(_7886);\n        }\n        else\n        {\n            _7889 = _7848;\n        }\n        perp = _7889;\n        up = _7889 * _7850;\n    }\n    float _7910 = max(_7856, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7920 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7920;\n    vec3 param_10 = n;\n    vec3 param_11 = _7815;\n    vec3 param_12 = _7920;\n    vec3 param_13 = n;\n    vec3 param_14 = _7840 * (_7842 * _7837);\n    vec3 param_15 = _7920;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7951 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7951;\n    vec2 param_21 = _7951 + vec2(64.0, 0.0);\n    vec4 _7961 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7810;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7973 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7973.x) + (((f0 * _7961.x) + ((vec3(f90) - f0) * _7961.y)) * _7973.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7815, _7815)) + _7910) / _7910) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5741 = 1.0 / alpha;\n    return ((2.0 + _5741) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5741)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5776 = max(dot(L.nc, l), 0.0);\n    float _5782 = max(dot(L.nc, h), 0.0);\n    float _5791 = ((_5782 * _5782) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5791) * _5791)) * (0.5 / max(mix((2.0 * _5776) * L.coat_ndv, _5776 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5776)) * _5776;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8010;\n    if (L.sheen_on)\n    {\n        _8010 = L.sheen_scale;\n    }\n    else\n    {\n        _8010 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8010);\n    vec3 _8023 = normalize(l + v);\n    int param = li;\n    vec3 _8034 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8043 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8023), 0.0);\n        float param_3 = _8043;\n        float param_4 = ndv;\n        result += ((L.sheen * _8034) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8043)) * _8043) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8023;\n        float param_8 = max(dot(v, _8023), 0.0);\n        result += (_8034 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5644 = tdh / at;\n    float _5648 = bdh / ab;\n    float _5660 = ((_5644 * _5644) + (_5648 * _5648)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5660) * _5660);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5844 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5848 = max(_5844 * 0.25, 1.0);\n    float _5870 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5874 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5870) * pow(sqrt(max(1.0 - (_5870 * _5870), 0.0)), _5844)) * (_5844 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5874) * pow(sqrt(max(1.0 - (_5874 * _5874), 0.0)), _5848)) * (_5848 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5921 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5934 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6000 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6000) * _6000);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5934 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5921);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5934;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5934 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5921, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5921));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4906 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4909 = _4906.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4909 * _4909, exp2((-9.27999973297119140625) * ndv)) * _4909) + _4906.y)) + _4906.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4337 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4344 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4351 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4357 = dot(bx.xyz, d);\n    float _4361 = dot(by.xyz, d);\n    float _4365 = dot(bz.xyz, d);\n    float _4371;\n    if (_4357 > 9.9999999747524270787835121154785e-07)\n    {\n        _4371 = (1.0 - _4337) / _4357;\n    }\n    else\n    {\n        float _4385;\n        if (_4357 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4385 = ((-1.0) - _4337) / _4357;\n        }\n        else\n        {\n            _4385 = 1000000015047466219876688855040.0;\n        }\n        _4371 = _4385;\n    }\n    float tx = _4371;\n    float _4402;\n    if (_4361 > 9.9999999747524270787835121154785e-07)\n    {\n        _4402 = (1.0 - _4344) / _4361;\n    }\n    else\n    {\n        float _4415;\n        if (_4361 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4415 = ((-1.0) - _4344) / _4361;\n        }\n        else\n        {\n            _4415 = 1000000015047466219876688855040.0;\n        }\n        _4402 = _4415;\n    }\n    float ty = _4402;\n    float _4431;\n    if (_4365 > 9.9999999747524270787835121154785e-07)\n    {\n        _4431 = (1.0 - _4351) / _4365;\n    }\n    else\n    {\n        float _4444;\n        if (_4365 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4444 = ((-1.0) - _4351) / _4365;\n        }\n        else\n        {\n            _4444 = 1000000015047466219876688855040.0;\n        }\n        _4431 = _4444;\n    }\n    float _4456 = tx;\n    float _4459 = (_4456 > 0.0) ? _4456 : 1000000015047466219876688855040.0;\n    tx = _4459;\n    float _4460 = ty;\n    float _4463 = (_4460 > 0.0) ? _4460 : 1000000015047466219876688855040.0;\n    ty = _4463;\n    float _4473 = min(_4459, min(_4463, (_4431 > 0.0) ? _4431 : 1000000015047466219876688855040.0));\n    if (_4473 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4489 = (fa_world_pos + (d * _4473)) - posw.xyz;\n    vec3 _4494;\n    if (dot(_4489, _4489) > 1.0000000133514319600180897396058e-10)\n    {\n        _4494 = normalize(_4489);\n    }\n    else\n    {\n        _4494 = d;\n    }\n    return _4494;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4169;\n    if (lv == 0)\n    {\n        _4169 = 0.0;\n    }\n    else\n    {\n        _4169 = res + 2.0;\n    }\n    float _4179;\n    if (lv == 0)\n    {\n        _4179 = 0.0;\n    }\n    else\n    {\n        _4179 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4169, _4179)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4225;\n    if (res > 64.5)\n    {\n        _4225 = 5.0;\n    }\n    else\n    {\n        _4225 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4240 = clamp(rough, 0.0, 1.0) * (_4225 - 1.0);\n    int _4247 = int(min(floor(_4240), _4225 - 2.0));\n    float _4252 = _4240 - float(_4247);\n    vec3 param = d;\n    vec2 _4256 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4247;\n    vec2 param_4 = _4256;\n    vec3 _4266 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4252 < 0.00200000009499490261077880859375)\n    {\n        return _4266;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4247 + 1;\n    vec2 param_8 = _4256;\n    return mix(_4266, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4252));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4520 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4524 = _4520 > 0.0005000000237487256526947021484375;\n    bool _4531;\n    if (_4524)\n    {\n        _4531 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4531 = _4524;\n    }\n    if (_4531)\n    {\n        float _4537 = rough * rough;\n        float _4568 = 0.60000002384185791015625 * _4537;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4537)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4568, 0.0500000007450580596923828125 + _4568, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4537 * 0.60000002384185791015625)) * _4520;\n    }\n    vec4 _4632;\n    vec4 _4653;\n    vec4 _4667;\n    vec4 _4681;\n    vec4 _4695;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4520;\n        bool _4622;\n        if (_4524)\n        {\n            _4622 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4622 = _4524;\n        }\n        bool run = _4622;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4632 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4632 = fa_mesh_fs_params[47];\n            }\n            origin = _4632.xy;\n            res = _4632.z;\n            wgt = _4632.w;\n            run = _4632.w > 0.0;\n            if (t == 1)\n            {\n                _4653 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4653 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4667 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4667 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4681 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4681 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4695 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4695 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4653;\n                vec4 param_2 = _4667;\n                vec4 param_3 = _4681;\n                vec4 param_4 = _4695;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5464 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5464, _5464) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5464), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5492;\n            if (L.aniso >= 0.0)\n            {\n                _5492 = L.b;\n            }\n            else\n            {\n                _5492 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5492, v), _5492), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5523 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5523.x) + (vec3(L.f90) * _5523.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5593 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5593.x) + _5593.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6443 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6447 = fa_xm_origin(param_1);\n    vec2 _6453 = (uv * _6443) - vec2(0.5);\n    vec2 _6456 = fract(_6453);\n    vec2 _6459 = floor(_6453);\n    vec2 param_2 = _6443;\n    vec2 param_3 = _6447;\n    vec2 param_4 = _6459;\n    vec2 param_5 = _6443;\n    vec2 param_6 = _6447;\n    vec2 param_7 = _6459 + vec2(1.0, 0.0);\n    vec2 param_8 = _6443;\n    vec2 param_9 = _6447;\n    vec2 param_10 = _6459 + vec2(0.0, 1.0);\n    vec2 param_11 = _6443;\n    vec2 param_12 = _6447;\n    vec2 param_13 = _6459 + vec2(1.0);\n    vec3 _6501 = vec3(_6456.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6501), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6501), vec3(_6456.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6520 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6524 = clamp(lod, 0.0, _6520);\n    int _6528 = int(floor(_6524));\n    int param = _6528;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6538 = float(_6528);\n    float _6539 = _6524 - _6538;\n    bool _6541 = _6539 > 0.001000000047497451305389404296875;\n    bool _6548;\n    if (_6541)\n    {\n        _6548 = _6538 < _6520;\n    }\n    else\n    {\n        _6548 = _6541;\n    }\n    if (_6548)\n    {\n        int param_2 = _6528 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6539));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6574 = fa_env_brdf(param, param_1);\n    vec3 _6598 = ((vec3(1.0) - clamp((f0 * _6574.x) + (vec3(f90) * _6574.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6598;\n    float _6604 = max(s.thickness, 0.0);\n    bool _6609 = _6604 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6609)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6604);\n    }\n    bool _6634 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6640;\n    if (_6634)\n    {\n        _6640 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6640 = _6634;\n    }\n    bool _6647;\n    if (!_6640)\n    {\n        _6647 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6647 = _6640;\n    }\n    if (_6647)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6662 = vec4(fa_world_pos, 1.0);\n    float _6667 = dot(fa_mesh_fs_params[28], _6662);\n    vec2 uv0 = vec2(0.5);\n    if (_6667 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6685 = vec2(dot(fa_mesh_fs_params[26], _6662), dot(fa_mesh_fs_params[27], _6662)) / vec2(_6667);\n        float _6693;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6693 = (_6685.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6693 = 0.5 - (_6685.y * 0.5);\n        }\n        uv0 = vec2((_6685.x * 0.5) + 0.5, _6693);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6714 = fa_xm_size(param_2);\n        vec2 _6722 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6714);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6722), 0).w > 0.5)\n        {\n            int _6742 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6765 = abs(dx) > _6742;\n                    bool _6773;\n                    if (!_6765)\n                    {\n                        _6773 = abs(dy) > _6742;\n                    }\n                    else\n                    {\n                        _6773 = _6765;\n                    }\n                    if (_6773)\n                    {\n                        continue;\n                    }\n                    vec4 _6794 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6722 + vec2(float(dx), float(dy)), vec2(0.0), _6714 - vec2(1.0))), 0);\n                    if (_6794.w > 0.5)\n                    {\n                        acc += _6794.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6598 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6609)\n    {\n        vec4 _6842 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6604), 1.0);\n        float _6847 = dot(fa_mesh_fs_params[28], _6842);\n        uv = vec2(0.5);\n        if (_6847 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6864 = vec2(dot(fa_mesh_fs_params[26], _6842), dot(fa_mesh_fs_params[27], _6842)) / vec2(_6847);\n            float _6872;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6872 = (_6864.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6872 = 0.5 - (_6864.y * 0.5);\n            }\n            uv = vec2((_6864.x * 0.5) + 0.5, _6872);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3366 = int(fa_shadows[25].x + 0.5);\n    float _3376 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3381 = _3366 > 0;\n    bool _3390;\n    if (_3381)\n    {\n        int param = _3366 - 1;\n        _3390 = _3376 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3390 = _3381;\n    }\n    if (_3390)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3396 = _3366 > 1;\n        bool _3403;\n        if (_3396)\n        {\n            _3403 = _3376 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3403 = _3396;\n        }\n        if (_3403)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3409 = _3366 > 2;\n        bool _3416;\n        if (_3409)\n        {\n            _3416 = _3376 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3416 = _3409;\n        }\n        if (_3416)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3422 = _3366 > 3;\n        bool _3429;\n        if (_3422)\n        {\n            _3429 = _3376 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3429 = _3422;\n        }\n        if (_3429)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8179 = ivec2(frag) & ivec2(3);\n    int _8182 = _8179.x;\n    int _8185 = _8179.y;\n    int _8186 = _8185 & 1;\n    int _8199 = _8185 >> 1;\n    return (float((4 * ((2 * ((_8182 & 1) ^ _8186)) + _8186)) + ((2 * ((_8182 >> 1) ^ _8199)) + _8199)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8222 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8222)\n    {\n        vec3 param = c;\n        vec3 _8227 = fa_linear_to_srgb(param);\n        c = _8227;\n    }\n    float _8232 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8237;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8237 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8237 = 0.5;\n    }\n    c = floor((c * _8232) + vec3(_8237)) / vec3(_8232);\n    if (_8222)\n    {\n        vec3 param_2 = c;\n        vec3 _8263 = fa_srgb_to_linear(param_2);\n        c = _8263;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10736 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10736 = -_10736;\n    }\n    vec2 param = fa_uv;\n    vec2 _10000 = fa_retro_uv(param);\n    vec3 _10010 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10736, fa_world_tangent, _10000, fa_vertex_color, _10010, gl_FrontFacing);\n    Surface _10018 = fa_standard_surface(param_2);\n    vec3 _10767 = _10018.albedo;\n    float _10768 = _10018.alpha;\n    vec3 _10769 = _10018.normal;\n    float _10770 = _10018.metallic;\n    float _10771 = _10018.roughness;\n    float _10772 = _10018.occlusion;\n    vec3 _10773 = _10018.emission;\n    float _10774 = _10018.clearcoat;\n    float _10775 = _10018.clearcoat_roughness;\n    vec3 _10776 = _10018.sheen_color;\n    float _10777 = _10018.sheen_roughness;\n    float _10778 = _10018.anisotropy;\n    float _10779 = _10018.anisotropy_rotation;\n    float _10780 = _10018.specular;\n    float _10781 = _10018.ior;\n    vec3 _10782 = _10018.specular_color;\n    float _10783 = _10018.transmission;\n    float _10784 = _10018.thickness;\n    vec3 _10785 = _10018.attenuation_color;\n    float _10786 = _10018.attenuation_distance;\n    float _10787 = _10018.hair;\n    float _10788 = _10018.hair_shift;\n    float _10789 = _10018.hair_secondary_shift;\n    vec3 _10790 = _10018.hair_secondary_color;\n    float _10791 = _10018.hair_wrap;\n    vec2 _10792 = _10018.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10736, fa_world_tangent, _10000, fa_vertex_color, _10010, gl_FrontFacing);\n    Surface param_4 = _10018;\n    surface(param_3, param_4);\n    _10767 = param_4.albedo;\n    _10768 = param_4.alpha;\n    _10769 = param_4.normal;\n    _10770 = param_4.metallic;\n    _10771 = param_4.roughness;\n    _10772 = param_4.occlusion;\n    _10773 = param_4.emission;\n    _10774 = param_4.clearcoat;\n    _10775 = param_4.clearcoat_roughness;\n    _10776 = param_4.sheen_color;\n    _10777 = param_4.sheen_roughness;\n    _10778 = param_4.anisotropy;\n    _10779 = param_4.anisotropy_rotation;\n    _10780 = param_4.specular;\n    _10781 = param_4.ior;\n    _10782 = param_4.specular_color;\n    _10783 = param_4.transmission;\n    _10784 = param_4.thickness;\n    _10785 = param_4.attenuation_color;\n    _10786 = param_4.attenuation_distance;\n    _10787 = param_4.hair;\n    _10788 = param_4.hair_shift;\n    _10789 = param_4.hair_secondary_shift;\n    _10790 = param_4.hair_secondary_color;\n    _10791 = param_4.hair_wrap;\n    _10792 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10736;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10767 = param_7;\n    _10769 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10767, _10768, _10769, _10770, _10771, _10772, _10773, _10774, _10775, _10776, _10777, _10778, _10779, _10780, _10781, _10782, _10783, _10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792);\n        vec3 param_10 = _10736;\n        fa_apply_weather(param_9, param_10);\n        _10767 = param_9.albedo;\n        _10768 = param_9.alpha;\n        _10769 = param_9.normal;\n        _10770 = param_9.metallic;\n        _10771 = param_9.roughness;\n        _10772 = param_9.occlusion;\n        _10773 = param_9.emission;\n        _10774 = param_9.clearcoat;\n        _10775 = param_9.clearcoat_roughness;\n        _10776 = param_9.sheen_color;\n        _10777 = param_9.sheen_roughness;\n        _10778 = param_9.anisotropy;\n        _10779 = param_9.anisotropy_rotation;\n        _10780 = param_9.specular;\n        _10781 = param_9.ior;\n        _10782 = param_9.specular_color;\n        _10783 = param_9.transmission;\n        _10784 = param_9.thickness;\n        _10785 = param_9.attenuation_color;\n        _10786 = param_9.attenuation_distance;\n        _10787 = param_9.hair;\n        _10788 = param_9.hair_shift;\n        _10789 = param_9.hair_secondary_shift;\n        _10790 = param_9.hair_secondary_color;\n        _10791 = param_9.hair_wrap;\n        _10792 = param_9.hair_flow;\n    }\n    float param_11 = _10768;\n    float _10057 = fa_alpha_clip(param_11);\n    _10768 = _10057;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10767;\n    }\n    else\n    {\n        vec3 _10076 = normalize(_10769);\n        float _10083 = clamp(_10770, 0.0, 1.0);\n        float _10087 = clamp(_10771, 0.0500000007450580596923828125, 1.0);\n        float _10091 = _10087 * _10087;\n        float _10095 = _10091 * _10091;\n        float _10100 = max(dot(_10076, _10010), 9.9999997473787516355514526367188e-05);\n        float _10106 = 1.0 - _10083;\n        float _10107 = clamp(_10783, 0.0, 1.0) * _10106;\n        vec3 _10116 = (_10767 * _10106) * (1.0 - _10107);\n        vec3 _10123 = mix(vec3(0.039999999105930328369140625), _10767, vec3(_10083));\n        vec3 f0 = _10123;\n        SurfaceInput param_12 = SurfaceInput(fa_world_pos, _10736, fa_world_tangent, _10000, fa_vertex_color, _10010, gl_FrontFacing);\n        Surface param_13 = Surface(_10767, _10768, _10769, _10770, _10771, _10772, _10773, _10774, _10775, _10776, _10777, _10778, _10779, _10780, _10781, _10782, _10783, _10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792);\n        vec3 param_14 = _10076;\n        vec3 param_15 = _10010;\n        float param_16 = _10083;\n        float param_17 = _10087;\n        vec3 param_18 = _10123;\n        FaLayers _10139 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        vec3 param_19 = _10076;\n        vec3 lit = (fa_indirect_diffuse(param_19) * _10116) * _10772;\n        if (_10139.on)\n        {\n            lit *= _10139.base_scale;\n        }\n        int _10161 = fa_cl_ndir + fa_cl_local;\n        float _10226;\n        for (int ln = 0; ln < _10161; ln++)\n        {\n            int param_20 = ln;\n            int _10174 = fa_cl_light(param_20);\n            int param_21 = _10174;\n            if (fa_baked_keep(param_21) <= 0.0)\n            {\n                continue;\n            }\n            int param_22 = _10174;\n            vec3 param_23 = fa_world_pos;\n            vec3 param_24 = _10736;\n            LightSample _10190 = fa_light_shadowed(param_22, param_23, param_24);\n            float _10198 = max(dot(_10076, _10190.direction), 0.0);\n            float _10204 = _10190.attenuation * _10190.shadow;\n            vec3 _10209 = normalize(_10190.direction + _10010);\n            float _10214 = max(dot(_10076, _10209), 0.0);\n            float _10219 = max(dot(_10010, _10209), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10139.on)\n                {\n                    _10226 = _10139.f90;\n                }\n                else\n                {\n                    _10226 = 1.0;\n                }\n                int param_25 = _10174;\n                vec3 param_26 = fa_world_pos;\n                vec3 param_27 = _10076;\n                vec3 param_28 = _10010;\n                vec3 param_29 = _10116;\n                vec3 param_30 = f0;\n                float param_31 = _10226;\n                float param_32 = _10087;\n                float param_33 = _10100;\n                float param_34 = _10204;\n                vec3 area = fa_area_shade(param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33, param_34);\n                if (_10139.on)\n                {\n                    FaLayers param_35 = _10139;\n                    vec3 param_36 = area;\n                    int param_37 = _10174;\n                    vec3 param_38 = _10076;\n                    vec3 param_39 = _10010;\n                    vec3 param_40 = _10190.direction;\n                    float param_41 = _10100;\n                    float param_42 = _10204;\n                    area = fa_area_layers(param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10139.on)\n                {\n                    FaLayers param_43 = _10139;\n                    vec3 param_44 = _10116;\n                    vec3 param_45 = f0;\n                    vec3 param_46 = _10076;\n                    vec3 param_47 = _10010;\n                    vec3 param_48 = _10190.direction;\n                    vec3 param_49 = _10209;\n                    float param_50 = _10198;\n                    float param_51 = _10100;\n                    float param_52 = _10214;\n                    float param_53 = _10219;\n                    float param_54 = _10091;\n                    float param_55 = _10095;\n                    int param_56 = _10174;\n                    lit += (fa_layers_light(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55) * ((fa_light_rgb(param_56) * fa_light_tint) * _10204));\n                }\n                else\n                {\n                    float _10328 = ((_10214 * _10214) * (_10095 - 1.0)) + 1.0;\n                    int param_57 = _10174;\n                    lit += (((_10116 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10219, 5.0))) * (((_10095 / ((3.1415927410125732421875 * _10328) * _10328)) * (0.5 / max(mix((2.0 * _10198) * _10100, _10198 + _10100, _10091), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10198))) * (fa_light_rgb(param_57) * fa_light_tint)) * (_10198 * _10204));\n                }\n            }\n        }\n        FaLayers param_58 = _10139;\n        vec3 param_59 = _10076;\n        vec3 param_60 = _10010;\n        vec3 param_61 = f0;\n        float param_62 = _10087;\n        float param_63 = _10772;\n        lit += fa_layers_ibl(param_58, param_59, param_60, param_61, param_62, param_63);\n        if (_10107 > 0.0)\n        {\n            float _10407;\n            if (_10139.on)\n            {\n                _10407 = _10139.f90;\n            }\n            else\n            {\n                _10407 = 1.0;\n            }\n            float _10415;\n            if (_10139.on)\n            {\n                _10415 = _10139.base_scale;\n            }\n            else\n            {\n                _10415 = 1.0;\n            }\n            Surface param_64 = Surface(_10767, _10768, _10769, _10770, _10771, _10772, _10773, _10774, _10775, _10776, _10777, _10778, _10779, _10780, _10781, _10782, _10783, _10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792);\n            vec3 param_65 = _10076;\n            vec3 param_66 = _10010;\n            float param_67 = _10087;\n            vec3 param_68 = f0;\n            float param_69 = _10407;\n            float param_70 = _10415;\n            float param_71 = _10107;\n            float param_72 = fa_tr_blend;\n            vec3 _10439 = fa_transmitted(param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71, param_72);\n            fa_tr_blend = param_72;\n            lit += _10439;\n        }\n        result = lit;\n    }\n    vec3 _10446 = result;\n    vec3 _10447 = _10446 + _10773;\n    result = _10447;\n    vec3 param_73 = _10447;\n    vec3 param_74 = fa_world_pos;\n    result = fa_shadow_debug(param_73, param_74);\n    bool _10456 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10463;\n    if (!_10456)\n    {\n        _10463 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10463 = _10456;\n    }\n    if (_10463)\n    {\n        vec3 _10472 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _10478 = dot(_10472, fa_mesh_fs_params[9].xyz);\n        bool _10482 = fa_mesh_fs_params[9].w > 0.5;\n        float _10483;\n        if (_10482)\n        {\n            _10483 = _10478;\n        }\n        else\n        {\n            _10483 = length(_10472);\n        }\n        float _10495 = _10483 - fa_mesh_fs_params[8].x;\n        if (_10495 > 0.0)\n        {\n            float _10504 = fa_mesh_fs_params[7].w * _10495;\n            float tau = _10504 * _10504;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10520;\n                if (_10482)\n                {\n                    _10520 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10478);\n                }\n                else\n                {\n                    _10520 = fa_mesh_fs_params[0].y;\n                }\n                float _10541 = mix(_10520, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10483, 0.0, 1.0));\n                float _10545 = fa_world_pos.y - _10541;\n                float _10550 = _10541 - fa_mesh_fs_params[8].z;\n                float _10555 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10558 = _10550 <= 0.0;\n                bool _10559 = !_10558;\n                bool _10565;\n                if (_10559)\n                {\n                    _10565 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10565 = _10558;\n                }\n                float _10566;\n                if (_10565)\n                {\n                    _10566 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10566 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10550, 80.0));\n                }\n                bool _10593;\n                if (_10559)\n                {\n                    _10593 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10593 = _10558;\n                }\n                float _10594;\n                if (_10593)\n                {\n                    _10594 = fa_mesh_fs_params[8].y * _10550;\n                }\n                else\n                {\n                    _10594 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10550, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10619 = _10555 <= 0.0;\n                bool _10626;\n                if (!_10619)\n                {\n                    _10626 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10626 = _10619;\n                }\n                float _10627;\n                if (_10626)\n                {\n                    _10627 = fa_mesh_fs_params[8].y * _10555;\n                }\n                else\n                {\n                    _10627 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10555, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10654;\n                if (abs(_10545) < 0.001000000047497451305389404296875)\n                {\n                    _10654 = _10566;\n                }\n                else\n                {\n                    _10654 = (_10627 - _10594) / _10545;\n                }\n                tau += (_10495 * max(_10654, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10483 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10707 = 1.0 - fa_tr_blend;\n        result /= vec3(_10707);\n        _10768 *= _10707;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_75 = result;\n        vec3 _10724 = fa_retro_depth(param_75);\n        result = _10724;\n    }\n    fa_frag_color = vec4(result, _10768);\n}\n\n",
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
            "inst_name": "_57",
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
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_675",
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
            "inst_name": "_2407",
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
            "inst_name": "_8101",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _162 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_162 >> 16) & 255), float((_162 >> 8) & 255), float(_162 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _331 = int(fa_skin[0].y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    vec4 _340 = fa_pal_texel(param);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (gl_VertexID >= _350)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _407;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        vec4 _402 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _407 = _402.xy;\n        }\n        else\n        {\n            _407 = _402.zw;\n        }\n        int _425 = ((int(_407.x) * _350) + gl_VertexID) * _367;\n        int param_2 = _425;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _407.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _425 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _407.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _425 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _407.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _484 = tangent;\n    vec3 _486 = _484.xyz + dt;\n    tangent.x = _486.x;\n    tangent.y = _486.y;\n    tangent.z = _486.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _90 = fa_mesh_vs_params[11].x > 0.0;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        vec2 _111 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        vec2 _127 = (floor(((_112.xy / vec2(_115)) * _111) + vec2(0.5)) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _139;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _518 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _676 = _518.world_pos;\n    fa_world_pos = _676;\n    fa_world_normal = _518.world_normal;\n    fa_world_tangent = _518.world_tangent;\n    fa_vertex_color = _518.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_676, 1.0);\n    vec4 _547 = fa_retro_snap(param_6);\n    vec2 param_7 = _518.uv;\n    vec4 param_8 = _547;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _547;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_82",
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
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_675",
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
            "inst_name": "_2407",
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
            "inst_name": "_8101",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _338 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _338;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _338 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _338 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _77 = fa_mesh_vs_params[11].x > 0.0;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        vec2 _98 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        vec2 _114 = (floor(((_99.xy / vec2(_102)) * _98) + vec2(0.5)) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _126;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _432 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _587 = _432.world_pos;\n    fa_world_pos = _587;\n    fa_world_normal = _432.world_normal;\n    fa_world_tangent = _432.world_tangent;\n    fa_vertex_color = _432.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_587, 1.0);\n    vec4 _461 = fa_retro_snap(param_6);\n    vec2 param_7 = _432.uv;\n    vec4 param_8 = _461;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _461;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _542 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _542;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_69",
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
            "inst_name": "_309",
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
            "inst_name": "_675",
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
            "inst_name": "_2407",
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
            "inst_name": "_8101",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _456 = int(fa_skin[0].y);\n    if (_456 < 0)\n    {\n        return;\n    }\n    int param = _456;\n    vec4 _465 = fa_pal_texel(param);\n    int _471 = min(int(_465.x), 64);\n    int _475 = int(_465.y);\n    int _480 = max(int(_465.z), 1);\n    int _484 = int(_465.w);\n    int _487 = _484 & 1;\n    int _488 = 1 + _487;\n    int _492 = _488 + ((_484 >> 1) & 1);\n    if (gl_VertexID >= _475)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _532;\n    for (int i = 0; i < _471; i++)\n    {\n        int param_1 = (_456 + 1) + (i >> 1);\n        vec4 _527 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _532 = _527.xy;\n        }\n        else\n        {\n            _532 = _527.zw;\n        }\n        int _550 = ((int(_532.x) * _475) + gl_VertexID) * _492;\n        int param_2 = _550;\n        int param_3 = _480;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _532.y);\n        if (shading)\n        {\n            if (_487 != 0)\n            {\n                int param_4 = _550 + 1;\n                int param_5 = _480;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _532.y);\n            }\n            if ((_484 & 2) != 0)\n            {\n                int param_6 = _550 + _488;\n                int param_7 = _480;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _532.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _609 = tangent;\n    vec3 _611 = _609.xyz + dt;\n    tangent.x = _611.x;\n    tangent.y = _611.y;\n    tangent.z = _611.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _357 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _357;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _357 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _357 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _96 = fa_mesh_vs_params[11].x > 0.0;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        vec2 _117 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        vec2 _133 = (floor(((_118.xy / vec2(_121)) * _117) + vec2(0.5)) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _145;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _813 = _643.world_pos;\n    fa_world_pos = _813;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_813, 1.0);\n    vec4 _672 = fa_retro_snap(param_6);\n    vec2 param_7 = _643.uv;\n    vec4 param_8 = _672;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _672;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _773 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _773;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_88",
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
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_675",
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
            "inst_name": "_2407",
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
            "inst_name": "_8101",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _607 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_607, 1.0);\n    fa_world_pos = _607;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 _394 = fa_retro_snap(param_6);\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _394;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = _394;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _454 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_607 + (fa_prev_model() * _454).xyz) - (model * _454).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[61];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _266;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _266 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _266 = uv;\n    }\n    return _266;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _249 = fa_linear_to_srgb(param);\n        c = _249;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _258 = fa_srgb_to_linear(param_1);\n            c = _258;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _70;\n    if (i.front_facing)\n    {\n        _70 = i.world_normal;\n    }\n    else\n    {\n        _70 = -i.world_normal;\n    }\n    vec3 _95 = normalize(i.world_tangent.xyz - (_70 * dot(_70, i.world_tangent.xyz)));\n    vec3 _123 = normalize(((_95 * m.x) + ((cross(_70, _95) * i.world_tangent.w) * m.y)) + (_70 * m.z));\n    vec3 _126;\n    if (i.front_facing)\n    {\n        _126 = _123;\n    }\n    else\n    {\n        _126 = -_123;\n    }\n    return _126;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _317 = fa_tex_fix(param_2, param_3);\n    vec4 _1004 = base_t;\n    _1004.x = _317.x;\n    _1004.y = _317.y;\n    _1004.z = _317.z;\n    base_t = _1004;\n    vec4 _333 = (_1004 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _947 = i.world_normal;\n    vec2 _970 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _371 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_371 * 2.0) - vec3(1.0);\n        bool _379 = fa_mesh_fs_params[57].w > 0.5;\n        bool _386;\n        if (_379)\n        {\n            _386 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _386 = _379;\n        }\n        if (_386)\n        {\n            _970 = m.xy;\n        }\n        else\n        {\n            vec3 _395 = m;\n            vec2 _397 = _395.xy * fa_mesh_fs_params[6].x;\n            vec3 _1012 = _395;\n            _1012.x = _397.x;\n            _1012.y = _397.y;\n            m = _1012;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1012;\n            _947 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _428 = fa_tex_fix(param_12, param_13);\n    vec4 _1015 = mrt;\n    _1015.x = _428.x;\n    _1015.y = _428.y;\n    _1015.z = _428.z;\n    mrt = _1015;\n    vec4 _460 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _460.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _472 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _504 = fa_tex_fix(param_20, param_21);\n    float _952 = fa_mesh_fs_params[20].x;\n    float _953 = fa_mesh_fs_params[20].y;\n    float _956 = fa_mesh_fs_params[20].z;\n    float _955 = fa_mesh_fs_params[21].w;\n    float _958 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _952 *= _472.y;\n            _953 *= _472.z;\n            _955 *= _460.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _956 *= mrt.x;\n            _958 *= mrt.w;\n        }\n    }\n    return Surface(_333.xyz, _333.w, _947, clamp(fa_mesh_fs_params[5].x * _428.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _428.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_472.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _504), _952, _953, fa_mesh_fs_params[21].xyz, _955, _956, fa_mesh_fs_params[20].w, _958, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _970);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _168 = fa_dither_noise();\n        bool _171;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _171 = _168 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _171 = _168 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_171)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _818 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _818 = -_818;\n    }\n    vec2 param = fa_uv;\n    vec2 _664 = fa_retro_uv(param);\n    vec3 _674 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _818, fa_world_tangent, _664, fa_vertex_color, _674, gl_FrontFacing);\n    Surface _679 = fa_standard_surface(param_1);\n    vec3 _842 = _679.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _818, fa_world_tangent, _664, fa_vertex_color, _674, gl_FrontFacing);\n    Surface param_3 = _679;\n    surface(param_2, param_3);\n    _842 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _689 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _695 = normalize(_842);\n    vec3 _710 = normalize(vec3(dot(fa_pre_r0, _695), dot(fa_pre_r1, _695), dot(fa_pre_r2, _695)));\n    float _722 = _710.z;\n    vec2 e = _710.xy / vec2((abs(_710.x) + abs(_710.y)) + abs(_722));\n    if (_722 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _765 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _772;\n    if (_765)\n    {\n        _772 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _772 = _765;\n    }\n    if (_772)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_75",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_189",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _357 = int(fa_skin[0].y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    vec4 _366 = fa_pal_texel(param);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (gl_VertexID >= _376)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _433;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        vec4 _428 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _433 = _428.xy;\n        }\n        else\n        {\n            _433 = _428.zw;\n        }\n        int _451 = ((int(_433.x) * _376) + gl_VertexID) * _393;\n        int param_2 = _451;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _433.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _451 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _433.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _451 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _433.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _510 = tangent;\n    vec3 _512 = _510.xyz + dt;\n    tangent.x = _512.x;\n    tangent.y = _512.y;\n    tangent.z = _512.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _539 = fa_pal_texel(param);\n    int _544 = min(int(_539.x), 64);\n    int _548 = int(_539.y);\n    int _553 = max(int(_539.z), 1);\n    int _557 = int(_539.w);\n    int _565 = (1 + (_557 & 1)) + ((_557 >> 1) & 1);\n    if (gl_VertexID >= _548)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _596;\n    for (int i = 0; i < _544; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _591 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _596 = _591.xy;\n        }\n        else\n        {\n            _596 = _591.zw;\n        }\n        int param_2 = ((int(_596.x) * _548) + gl_VertexID) * _565;\n        int param_3 = _553;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _596.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _632 = int(fa_skin[0].z);\n    if (_632 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _632;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _742;\n    if (has_prev)\n    {\n        _742 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _742 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _757 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1018 = _757.world_pos;\n    mat4 _761 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _768 = vec4(_1018, 1.0);\n    fa_world_pos = _1018;\n    fa_world_normal = _757.world_normal;\n    fa_world_tangent = _757.world_tangent;\n    fa_vertex_color = _757.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _768;\n    vec4 _789 = fa_retro_snap(param_6);\n    vec2 param_7 = _757.uv;\n    vec4 param_8 = _789;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_761 * _768).z;\n    fa_pre_r0 = vec3(_761[0].x, _761[1].x, _761[2].x);\n    fa_pre_r1 = vec3(_761[0].y, _761[1].y, _761[2].y);\n    fa_pre_r2 = vec3(_761[0].z, _761[1].z, _761[2].z);\n    gl_Position = _789;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_742)\n    {\n        vec4 _848 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _768).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1018 + (fa_prev_model() * _848).xyz) - (model * _848).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_105",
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
            "inst_name": "_354",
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
            "inst_name": "_738",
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
            "inst_name": "_157",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_189",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _366 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _366;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _366 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _366 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _486 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _486;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _486 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _486 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _805 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _805;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _628;\n    if (has_prev)\n    {\n        _628 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _628 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _913 = _643.world_pos;\n    mat4 _647 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _654 = vec4(_913, 1.0);\n    fa_world_pos = _913;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _654;\n    vec4 _675 = fa_retro_snap(param_6);\n    vec2 param_7 = _643.uv;\n    vec4 param_8 = _675;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_647 * _654).z;\n    fa_pre_r0 = vec3(_647[0].x, _647[1].x, _647[2].x);\n    fa_pre_r1 = vec3(_647[0].y, _647[1].y, _647[2].y);\n    fa_pre_r2 = vec3(_647[0].z, _647[1].z, _647[2].z);\n    gl_Position = _675;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_628)\n    {\n        vec4 _735 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _654).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_913 + (fa_prev_model() * _735).xyz) - (model * _735).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _865 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _865;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_95",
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
            "inst_name": "_338",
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
            "inst_name": "_624",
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
            "inst_name": "_157",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_189",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _609 = int(fa_skin[0].y);\n    if (_609 < 0)\n    {\n        return;\n    }\n    int param = _609;\n    vec4 _618 = fa_pal_texel(param);\n    int _624 = min(int(_618.x), 64);\n    int _628 = int(_618.y);\n    int _633 = max(int(_618.z), 1);\n    int _637 = int(_618.w);\n    int _640 = _637 & 1;\n    int _641 = 1 + _640;\n    int _645 = _641 + ((_637 >> 1) & 1);\n    if (gl_VertexID >= _628)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _685;\n    for (int i = 0; i < _624; i++)\n    {\n        int param_1 = (_609 + 1) + (i >> 1);\n        vec4 _680 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _685 = _680.xy;\n        }\n        else\n        {\n            _685 = _680.zw;\n        }\n        int _703 = ((int(_685.x) * _628) + gl_VertexID) * _645;\n        int param_2 = _703;\n        int param_3 = _633;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _685.y);\n        if (shading)\n        {\n            if (_640 != 0)\n            {\n                int param_4 = _703 + 1;\n                int param_5 = _633;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _685.y);\n            }\n            if ((_637 & 2) != 0)\n            {\n                int param_6 = _703 + _641;\n                int param_7 = _633;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _685.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _762 = tangent;\n    vec3 _764 = _762.xyz + dt;\n    tangent.x = _764.x;\n    tangent.y = _764.y;\n    tangent.z = _764.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _390 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _390;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _390 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _390 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _254 = cross(model[1].xyz, model[2].xyz);\n    float _258 = (dot(model[0].xyz, _254) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_254 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _258, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _258), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _126 = fa_mesh_vs_params[11].x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        vec2 _147 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        vec2 _163 = (floor(((_148.xy / vec2(_151)) * _147) + vec2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _175;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _510 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _510;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _510 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _510 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _791 = fa_pal_texel(param);\n    int _796 = min(int(_791.x), 64);\n    int _800 = int(_791.y);\n    int _805 = max(int(_791.z), 1);\n    int _809 = int(_791.w);\n    int _817 = (1 + (_809 & 1)) + ((_809 >> 1) & 1);\n    if (gl_VertexID >= _800)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _848;\n    for (int i = 0; i < _796; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _843 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _848 = _843.xy;\n        }\n        else\n        {\n            _848 = _843.zw;\n        }\n        int param_2 = ((int(_848.x) * _800) + gl_VertexID) * _817;\n        int param_3 = _805;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _848.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _884 = int(fa_skin[0].z);\n    if (_884 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _884;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1165 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1165) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _989;\n    if (has_prev)\n    {\n        _989 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _989 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1004 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1291 = _1004.world_pos;\n    mat4 _1008 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1015 = vec4(_1291, 1.0);\n    fa_world_pos = _1291;\n    fa_world_normal = _1004.world_normal;\n    fa_world_tangent = _1004.world_tangent;\n    fa_vertex_color = _1004.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1015;\n    vec4 _1036 = fa_retro_snap(param_6);\n    vec2 param_7 = _1004.uv;\n    vec4 param_8 = _1036;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1008 * _1015).z;\n    fa_pre_r0 = vec3(_1008[0].x, _1008[1].x, _1008[2].x);\n    fa_pre_r1 = vec3(_1008[0].y, _1008[1].y, _1008[2].y);\n    fa_pre_r2 = vec3(_1008[0].z, _1008[1].z, _1008[2].z);\n    gl_Position = _1036;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_989)\n    {\n        vec4 _1095 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1015).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1291 + (fa_prev_model() * _1095).xyz) - (model * _1095).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1247 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1247;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_119",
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
            "inst_name": "_362",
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
            "inst_name": "_985",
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
            "inst_name": "_157",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_189",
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
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _307 = _264.world_pos;\n    fa_world_pos = _307;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_307, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[61];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _172 = fa_linear_to_srgb(param);\n        c = _172;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _181 = fa_srgb_to_linear(param_1);\n            c = _181;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _230 = fa_tex_fix(param_2, param_3);\n    vec4 _806 = base_t;\n    _806.x = _230.x;\n    _806.y = _230.y;\n    _806.z = _230.z;\n    base_t = _806;\n    vec4 _246 = (_806 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _755 = i.world_normal;\n    vec2 _778 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _285 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_285 * 2.0) - vec3(1.0);\n        bool _293 = fa_mesh_fs_params[57].w > 0.5;\n        bool _300;\n        if (_293)\n        {\n            _300 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _300 = _293;\n        }\n        if (_300)\n        {\n            _778 = m.xy;\n        }\n        else\n        {\n            vec3 _309 = m;\n            vec2 _311 = _309.xy * fa_mesh_fs_params[6].x;\n            vec3 _814 = _309;\n            _814.x = _311.x;\n            _814.y = _311.y;\n            m = _814;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _814;\n            _755 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _342 = fa_tex_fix(param_12, param_13);\n    vec4 _817 = mrt;\n    _817.x = _342.x;\n    _817.y = _342.y;\n    _817.z = _342.z;\n    mrt = _817;\n    vec4 _374 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _374.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _386 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _418 = fa_tex_fix(param_20, param_21);\n    float _760 = fa_mesh_fs_params[20].x;\n    float _761 = fa_mesh_fs_params[20].y;\n    float _764 = fa_mesh_fs_params[20].z;\n    float _763 = fa_mesh_fs_params[21].w;\n    float _766 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _760 *= _386.y;\n            _761 *= _386.z;\n            _763 *= _374.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _764 *= mrt.x;\n            _766 *= mrt.w;\n        }\n    }\n    return Surface(_246.xyz, _246.w, _755, clamp(fa_mesh_fs_params[5].x * _342.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _342.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_386.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _418), _760, _761, fa_mesh_fs_params[21].xyz, _763, _764, fa_mesh_fs_params[20].w, _766, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _778);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _626 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _626 = -_626;\n    }\n    vec3 _587 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _626, fa_world_tangent, fa_uv, fa_vertex_color, _587, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _626, fa_world_tangent, fa_uv, fa_vertex_color, _587, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_162",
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
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_214",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_603",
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
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _74 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_74 >> 16) & 255), float((_74 >> 8) & 255), float(_74 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _254 = int(fa_skin[0].y);\n    if (_254 < 0)\n    {\n        return;\n    }\n    int param = _254;\n    vec4 _263 = fa_pal_texel(param);\n    int _269 = min(int(_263.x), 64);\n    int _273 = int(_263.y);\n    int _278 = max(int(_263.z), 1);\n    int _282 = int(_263.w);\n    int _285 = _282 & 1;\n    int _286 = 1 + _285;\n    int _290 = _286 + ((_282 >> 1) & 1);\n    if (gl_VertexID >= _273)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _330;\n    for (int i = 0; i < _269; i++)\n    {\n        int param_1 = (_254 + 1) + (i >> 1);\n        vec4 _325 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _330 = _325.xy;\n        }\n        else\n        {\n            _330 = _325.zw;\n        }\n        int _348 = ((int(_330.x) * _273) + gl_VertexID) * _290;\n        int param_2 = _348;\n        int param_3 = _278;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _330.y);\n        if (shading)\n        {\n            if (_285 != 0)\n            {\n                int param_4 = _348 + 1;\n                int param_5 = _278;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _330.y);\n            }\n            if ((_282 & 2) != 0)\n            {\n                int param_6 = _348 + _286;\n                int param_7 = _278;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _330.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _407 = tangent;\n    vec3 _409 = _407.xyz + dt;\n    tangent.x = _409.x;\n    tangent.y = _409.y;\n    tangent.z = _409.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _521 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _564 = _521.world_pos;\n    fa_world_pos = _564;\n    fa_world_normal = _521.world_normal;\n    fa_world_tangent = _521.world_tangent;\n    fa_uv = _521.uv;\n    fa_vertex_color = _521.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_564, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_185",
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
            "inst_name": "_250",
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
            "inst_name": "_214",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_603",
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
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _261 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _261;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _261 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _261 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _61 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_61 >> 16) & 255), float((_61 >> 8) & 255), float(_61 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _111 = cross(model[1].xyz, model[2].xyz);\n    float _116 = (dot(model[0].xyz, _111) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_111 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _116, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _116), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _408 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _408;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _431 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _474 = _431.world_pos;\n    fa_world_pos = _474;\n    fa_world_normal = _431.world_normal;\n    fa_world_tangent = _431.world_tangent;\n    fa_uv = _431.uv;\n    fa_vertex_color = _431.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_474, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_172",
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
            "inst_name": "_231",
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
            "inst_name": "_214",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_603",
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _280 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _280;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _280 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _280 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _80 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_80 >> 16) & 255), float((_80 >> 8) & 255), float(_80 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _379 = int(fa_skin[0].y);\n    if (_379 < 0)\n    {\n        return;\n    }\n    int param = _379;\n    vec4 _388 = fa_pal_texel(param);\n    int _394 = min(int(_388.x), 64);\n    int _398 = int(_388.y);\n    int _403 = max(int(_388.z), 1);\n    int _407 = int(_388.w);\n    int _410 = _407 & 1;\n    int _411 = 1 + _410;\n    int _415 = _411 + ((_407 >> 1) & 1);\n    if (gl_VertexID >= _398)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _455;\n    for (int i = 0; i < _394; i++)\n    {\n        int param_1 = (_379 + 1) + (i >> 1);\n        vec4 _450 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _455 = _450.xy;\n        }\n        else\n        {\n            _455 = _450.zw;\n        }\n        int _473 = ((int(_455.x) * _398) + gl_VertexID) * _415;\n        int param_2 = _473;\n        int param_3 = _403;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _455.y);\n        if (shading)\n        {\n            if (_410 != 0)\n            {\n                int param_4 = _473 + 1;\n                int param_5 = _403;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _455.y);\n            }\n            if ((_407 & 2) != 0)\n            {\n                int param_6 = _473 + _411;\n                int param_7 = _403;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _455.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _532 = tangent;\n    vec3 _534 = _532.xyz + dt;\n    tangent.x = _534.x;\n    tangent.y = _534.y;\n    tangent.z = _534.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _130 = cross(model[1].xyz, model[2].xyz);\n    float _135 = (dot(model[0].xyz, _130) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_130 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _135, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _135), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _619 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _619;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData _658 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vec3 _701 = _658.world_pos;\n    fa_world_pos = _701;\n    fa_world_normal = _658.world_normal;\n    fa_world_tangent = _658.world_tangent;\n    fa_uv = _658.uv;\n    fa_vertex_color = _658.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_701, 1.0);\n}\n\n",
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
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_250",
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
            "inst_name": "_214",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_603",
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
      "fsFrom": "shadow"
    }
  }
}
