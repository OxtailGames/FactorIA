{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "5b788fd37570a1af052bd06552059ff7f47ee1b3e6572d308c358f0e08a9c0a4",
  "slang": "glsl430",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _427 = _278.world_pos;\n    fa_world_pos = _427;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_427, 1.0);\n    vec4 _307 = fa_retro_snap(param_6);\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _307;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _307;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4993[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[59];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8150;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8150 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8150 = uv;\n    }\n    return _8150;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1665 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1672;\n    if (!_1665)\n    {\n        _1672 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1672 = _1665;\n    }\n    bool _1680;\n    if (!_1672)\n    {\n        _1680 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1680 = _1672;\n    }\n    bool _1687;\n    if (!_1680)\n    {\n        _1687 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1687 = _1680;\n    }\n    bool _1694;\n    if (!_1687)\n    {\n        _1694 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1694 = _1687;\n    }\n    if (_1694)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1704 = vec4(world_pos, 1.0);\n    float _1710 = dot(fa_mesh_fs_params[16], _1704);\n    if (!(_1710 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1732 = vec2(dot(fa_mesh_fs_params[14], _1704), dot(fa_mesh_fs_params[15], _1704)) / vec2(_1710);\n    int _1736 = int(fa_mesh_fs_params[18].x);\n    int _1740 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1740) + clamp(int(floor(((_1732.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1740 - 1)) * _1736)) + clamp(int(floor(((_1732.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1736 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1816 = fa_cluster_texel(param);\n    return ivec2(int(_1816.x), int(_1816.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6922 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6925 = fwidth(_6922);\n    bool _6928 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6935;\n    if (!_6928)\n    {\n        _6935 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6935 = _6928;\n    }\n    if (_6935)\n    {\n        fa_rt_slope = min(1.5 * _6925, 0.100000001490116119384765625 * _6922);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6951 = fa_cluster_lookup(param);\n    fa_cl_slot = _6951.x;\n    fa_cl_local = _6951.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8134 = fa_linear_to_srgb(param);\n        c = _8134;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8142 = fa_srgb_to_linear(param_1);\n            c = _8142;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _567;\n    if (i.front_facing)\n    {\n        _567 = i.world_normal;\n    }\n    else\n    {\n        _567 = -i.world_normal;\n    }\n    vec3 _591 = normalize(i.world_tangent.xyz - (_567 * dot(_567, i.world_tangent.xyz)));\n    vec3 _618 = normalize(((_591 * m.x) + ((cross(_567, _591) * i.world_tangent.w) * m.y)) + (_567 * m.z));\n    vec3 _621;\n    if (i.front_facing)\n    {\n        _621 = _618;\n    }\n    else\n    {\n        _621 = -_618;\n    }\n    return _621;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8282 = fa_tex_fix(param_2, param_3);\n    vec4 _10966 = base_t;\n    _10966.x = _8282.x;\n    _10966.y = _8282.y;\n    _10966.z = _8282.z;\n    base_t = _10966;\n    vec4 _8296 = (_10966 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10693 = i.world_normal;\n    vec2 _10716 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8331 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8331 * 2.0) - vec3(1.0);\n        bool _8338 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8345;\n        if (_8338)\n        {\n            _8345 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8345 = _8338;\n        }\n        if (_8345)\n        {\n            _10716 = m.xy;\n        }\n        else\n        {\n            vec3 _8354 = m;\n            vec2 _8356 = _8354.xy * fa_mesh_fs_params[6].x;\n            vec3 _10974 = _8354;\n            _10974.x = _8356.x;\n            _10974.y = _8356.y;\n            m = _10974;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10974;\n            _10693 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8386 = fa_tex_fix(param_12, param_13);\n    vec4 _10977 = mrt;\n    _10977.x = _8386.x;\n    _10977.y = _8386.y;\n    _10977.z = _8386.z;\n    mrt = _10977;\n    vec4 _8416 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8416.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8427 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8459 = fa_tex_fix(param_20, param_21);\n    float _10698 = fa_mesh_fs_params[20].x;\n    float _10699 = fa_mesh_fs_params[20].y;\n    float _10702 = fa_mesh_fs_params[20].z;\n    float _10701 = fa_mesh_fs_params[21].w;\n    float _10704 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10698 *= _8427.y;\n            _10699 *= _8427.z;\n            _10701 *= _8416.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10702 *= mrt.x;\n            _10704 *= mrt.w;\n        }\n    }\n    return Surface(_8296.xyz, _8296.w, _10693, clamp(fa_mesh_fs_params[5].x * _8386.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8386.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8427.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8459), _10698, _10699, fa_mesh_fs_params[21].xyz, _10701, _10702, fa_mesh_fs_params[20].w, _10704, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10716);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1896 = rect.zw - rect.xy;\n    vec2 _1900 = _1896 * atlas;\n    vec2 _1904 = ddx * _1900;\n    vec2 _1908 = ddy * _1900;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1896), clamp(0.5 * log2(max(max(dot(_1904, _1904), dot(_1908, _1908)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1941 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1948;\n    if (!_1941)\n    {\n        _1948 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1948 = _1941;\n    }\n    if (_1948)\n    {\n        return;\n    }\n    vec3 _1954 = dFdx(world_pos);\n    vec3 _1957 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1961 = fa_cluster_texel(param);\n    int _1965 = int(_1961.w);\n    if (_1965 < 1)\n    {\n        return;\n    }\n    int _1975 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1975;\n    vec4 _1979 = fa_light_texel(param_1);\n    vec2 _1982 = _1979.yz;\n    int _1986 = int(_1979.w);\n    int param_2 = _1975 + 1;\n    vec4 _1991 = fa_light_texel(param_2);\n    float _1992 = _1991.x;\n    int _1998 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2002 = int(_1961.z);\n    vec3 _2267;\n    for (int k = 0; k < _1965; k++)\n    {\n        int _2015 = _2002 + k;\n        int param_3 = _1986 + (_2015 >> 2);\n        int _2032 = (_1975 + 2) + (int(fa_light_texel(param_3)[_2015 & 3]) * 7);\n        int param_4 = _2032 + 6;\n        vec4 _2037 = fa_light_texel(param_4);\n        if (((int(_2037.w + 0.5) >> _1998) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2032;\n        vec4 _2052 = fa_light_texel(param_5);\n        int param_6 = _2032 + 1;\n        vec4 _2057 = fa_light_texel(param_6);\n        int param_7 = _2032 + 2;\n        vec4 _2062 = fa_light_texel(param_7);\n        vec3 _2065 = _2052.xyz;\n        float _2070 = dot(_2065, world_pos) + _2052.w;\n        vec3 _2072 = _2057.xyz;\n        float _2077 = dot(_2072, world_pos) + _2057.w;\n        vec3 _2079 = _2062.xyz;\n        float _2084 = dot(_2079, world_pos) + _2062.w;\n        bool _2089 = abs(_2070) > 0.5;\n        bool _2097;\n        if (!_2089)\n        {\n            _2097 = abs(_2077) > 0.5;\n        }\n        else\n        {\n            _2097 = _2089;\n        }\n        bool _2105;\n        if (!_2097)\n        {\n            _2105 = abs(_2084) > 0.5;\n        }\n        else\n        {\n            _2105 = _2097;\n        }\n        if (_2105)\n        {\n            continue;\n        }\n        float _2120 = clamp(dot(geo_normal, normalize(_2079)) * _2037.z, 0.0, 1.0);\n        if (_2120 <= 0.0)\n        {\n            continue;\n        }\n        float _2140 = (clamp((0.5 - abs(_2084)) * 10.0, 0.0, 1.0) * _2120) * _2037.x;\n        vec2 _2148 = vec2(_2070 + 0.5, 0.5 - _2077);\n        vec2 _2158 = vec2(dot(_2065, _1954), dot(_2072, _1954));\n        vec2 _2168 = vec2(dot(_2065, _1957), dot(_2072, _1957));\n        int param_8 = _2032 + 5;\n        vec4 _2173 = fa_light_texel(param_8);\n        int param_9 = _2032 + 3;\n        vec4 _2178 = fa_light_texel(param_9);\n        int param_10 = _2032 + 4;\n        vec4 _2183 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2173.xyz;\n        bool _2193 = _2178.z > _2178.x;\n        if (_2193)\n        {\n            vec4 param_11 = _2178;\n            vec2 param_12 = _2148;\n            vec2 param_13 = _1982;\n            vec2 param_14 = _2158;\n            vec2 param_15 = _2168;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1992 > 0.5) && (_1992 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2219 = fa_dc_to_linear(param_16);\n                vec4 _10793 = tx;\n                _10793.x = _2219.x;\n                _10793.y = _2219.y;\n                _10793.z = _2219.z;\n                tx = _10793;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2140 * tex_a) * _2173.w, 0.0, 1.0)));\n        if (_2183.z > _2183.x)\n        {\n            vec4 param_17 = _2183;\n            vec2 param_18 = _2148;\n            vec2 param_19 = _1982;\n            vec2 param_20 = _2158;\n            vec2 param_21 = _2168;\n            vec4 _2263 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1992 > 1.5)\n            {\n                vec3 param_22 = _2263.xyz;\n                vec3 _2273 = fa_dc_to_srgb(param_22);\n                _2267 = _2273;\n            }\n            else\n            {\n                _2267 = _2263.xyz;\n            }\n            vec3 _2282 = (_2267 * 2.0) - vec3(1.0);\n            vec2 _2287 = _2282.xy * _2037.y;\n            vec3 _2309 = (normalize(_2065) * _2287.x) + (normalize(_2072) * _2287.y);\n            vec3 _2312 = normalize(normal);\n            normal = normalize(mix(_2312, normalize((_2312 * max(_2282.z, 0.0500000007450580596923828125)) + (_2309 - (_2312 * dot(_2312, _2309)))), vec3(clamp(_2140 * (_2193 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvoid fa_apply_weather(inout Surface s)\n{\n    float _8573 = clamp(fa_mesh_fs_params[58].x, 0.0, 1.0);\n    float _8577 = clamp(fa_mesh_fs_params[58].y, 0.0, 1.0);\n    if ((_8573 <= 0.0) && (_8577 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8589 = s.normal;\n    float _8593 = _8577 * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8589).y);\n    float _8596 = s.metallic;\n    float _8598 = 1.0 - clamp(_8596, 0.0, 1.0);\n    float _8602 = 1.0 - _8593;\n    float _8603 = _8573 * _8602;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8603) * _8598));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8603);\n    float _8626 = (0.300000011920928955078125 * _8603) * _8598;\n    if (_8626 > s.clearcoat)\n    {\n        s.clearcoat = _8626;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8593 * 0.949999988079071044921875));\n    s.metallic *= _8602;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8593);\n    s.clearcoat *= _8602;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _661 = fa_dither_noise();\n        bool _664;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _664 = _661 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _664 = _661 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_664)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4918 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4926 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4929 = int(_4918);\n    int _4932 = int(_4926);\n    float _4942 = _4926 - float(_4932);\n    int _4997 = (_4929 * 9) + _4932;\n    int _5017 = ((_4929 + 1) * 9) + _4932;\n    return mix(mix(_4993[_4997], _4993[_4997 + 1], _4942), mix(_4993[_5017], _4993[_5017 + 1], _4942), _4918 - float(_4929));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10602 = false;\n    float _10603 = 1.0;\n    float _10604 = 1.0;\n    float _10605 = 1.0;\n    float _10606 = 0.0;\n    float _10607 = 0.0;\n    float _10608 = 0.0;\n    float _10609 = 0.0;\n    float _10611 = 1.0;\n    bool _10612 = false;\n    vec3 _10613 = vec3(0.0);\n    float _10614 = 1.0;\n    float _10615 = 1.0;\n    float _10616 = 1.0;\n    float _10617 = 0.0;\n    float _10618 = 0.0;\n    vec3 _10619 = vec3(1.0, 0.0, 0.0);\n    vec3 _10620 = vec3(0.0, 0.0, 1.0);\n    float _10621 = 1.0;\n    float _10622 = 1.0;\n    bool _10623 = false;\n    float _10624 = 0.0;\n    vec3 _10625 = vec3(1.0, 0.0, 0.0);\n    float _10626 = 0.0;\n    float _10627 = 0.0;\n    vec3 _10628 = vec3(1.0);\n    float _10629 = 0.0;\n    float _5077 = clamp(s.specular, 0.0, 1.0);\n    float _5081 = clamp(s.ior, 1.0, 3.0);\n    bool _5086 = (_5077 != 1.0) || (_5081 != 1.5);\n    bool _5095;\n    if (!_5086)\n    {\n        _5095 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5095 = _5086;\n    }\n    if (_5095)\n    {\n        float _5103 = (_5081 - 1.0) / (_5081 + 1.0);\n        f0 = mix(min(vec3(_5103 * _5103) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5077, s.albedo, vec3(metallic));\n        _10603 = mix(_5077, 1.0, metallic);\n        _10602 = true;\n    }\n    float _5130 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5130 > 0.0)\n    {\n        float _5138 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10606 = _5130;\n        _10607 = _5138;\n        float _5145 = _5138 * _5138;\n        _10608 = _5145;\n        _10609 = _5145 * _5145;\n        float _5157 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10611 = _5157;\n        _10604 = 1.0 - (_5130 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5157, 0.0, 1.0), 5.0))));\n        _10602 = true;\n    }\n    vec3 _5176 = max(s.sheen_color, vec3(0.0));\n    float _5185 = max(_5176.x, max(_5176.y, _5176.z));\n    if (_5185 > 0.0)\n    {\n        float _5193 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10612 = true;\n        _10613 = _5176;\n        _10614 = _5193;\n        _10615 = _5193 * _5193;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5193;\n        float _5210 = fa_sheen_albedo(param, param_1);\n        _10617 = _5210;\n        _10616 = 1.0 - min(_5185 * _5210, 1.0);\n        _10602 = true;\n    }\n    _10605 = _10604 * _10616;\n    float _5229 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5229 != 0.0)\n    {\n        vec3 _5244 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5244;\n        if (dot(_5244, _5244) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5256 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5256.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5256.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5256.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5260 = t;\n        vec3 _5261 = normalize(_5260);\n        t = _5261;\n        vec3 _5286 = normalize((_5261 * cos(s.anisotropy_rotation)) + ((cross(n, _5261) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10619 = _5286;\n        _10620 = cross(n, _5286);\n        float _5296 = roughness * roughness;\n        float _5302 = mix(_5296, 1.0, _5229 * _5229);\n        bool _5304 = _5229 > 0.0;\n        _10621 = _5304 ? _5302 : _5296;\n        _10622 = _5304 ? _5296 : _5302;\n        _10618 = _5229;\n        _10602 = true;\n    }\n    float _5321 = clamp(s.hair, 0.0, 1.0);\n    if (_5321 > 0.0)\n    {\n        vec3 _5336 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5336;\n        if (dot(_5336, _5336) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5347 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5347.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5347.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5347.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5351 = t_1;\n        vec3 _5352 = normalize(_5351);\n        t_1 = _5352;\n        vec3 _5361 = cross(n, _5352) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10625 = normalize((t_1 * s.hair_flow.x) + (_5361 * s.hair_flow.y));\n        }\n        else\n        {\n            _10625 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5361 * sin(s.anisotropy_rotation)));\n        }\n        _10623 = true;\n        _10624 = _5321;\n        _10626 = clamp(s.hair_shift, -1.0, 1.0);\n        _10627 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10628 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10629 = clamp(s.hair_wrap, 0.0, 1.0) * _5321;\n        _10602 = true;\n    }\n    return FaLayers(_10602, _10603, _10604, _10605, _10606, _10607, _10608, _10609, i.world_normal, _10611, _10612, _10613, _10614, _10615, _10616, _10617, _10618, _10619, _10620, _10621, _10622, _10623, _10624, _10625, _10626, _10627, _10628, _10629);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4073 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4073;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[58].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4729 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4734 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4729 > 0.0005000000237487256526947021484375)\n    {\n        if (_4734)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4729;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4729;\n        }\n    }\n    bool _4785 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4785)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4816 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4816)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4734 || _4785) || _4816)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4093 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4096 = _4093.x;\n    float _4098 = _4093.z;\n    vec2 e = vec2(_4096, _4098);\n    if (_4093.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4098)) * ((_4096 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4096)) * ((_4098 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8681 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8686 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8691 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8696 = fa_light_texel(param_3);\n    bool _8699 = _8696.z < 0.5;\n    bool _8707;\n    if (!_8699)\n    {\n        _8707 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8707 = _8699;\n    }\n    if (_8707)\n    {\n        return vec3(0.0);\n    }\n    float _8714 = max(_8681.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8717 = _8686.xyz;\n    vec3 _8721 = _8681.xyz;\n    vec3 _8725 = (fa_world_pos - _8721) / vec3(_8714);\n    vec3 _8734 = min(_8725 + vec3(0.5), (_8717 - vec3(0.5)) - _8725);\n    float _8743 = min(_8734.x, min(_8734.y, _8734.z));\n    if (!(_8743 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8758 = _8717 - vec3(1.0);\n    vec3 _8759 = clamp(_8725, vec3(0.0), _8758);\n    vec3 _8767 = min(floor(_8759), max(_8717 - vec3(2.0), vec3(0.0)));\n    vec3 _8771 = _8759 - _8767;\n    vec3 _8782 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8714));\n    int _8787 = int(_8691.y + 0.5);\n    float _8792 = 0.3257350027561187744140625 * n.y;\n    float _8796 = 0.3257350027561187744140625 * n.z;\n    float _8800 = 0.3257350027561187744140625 * n.x;\n    float _8807 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8814 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8823 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8830 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8843 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8850 = 8 + int(_8696.w);\n    float _8877;\n    float _8890;\n    float _8904;\n    for (int k = 0; k < _8850; k++)\n    {\n        float _8863 = float(k & 1);\n        float _8867 = float((k >> 1) & 1);\n        float _8871 = float((k >> 2) & 1);\n        if (_8863 > 0.5)\n        {\n            _8877 = _8771.x;\n        }\n        else\n        {\n            _8877 = 1.0 - _8771.x;\n        }\n        if (_8867 > 0.5)\n        {\n            _8890 = _8771.y;\n        }\n        else\n        {\n            _8890 = 1.0 - _8771.y;\n        }\n        if (_8871 > 0.5)\n        {\n            _8904 = _8771.z;\n        }\n        else\n        {\n            _8904 = 1.0 - _8771.z;\n        }\n        float _8914 = (_8877 * _8890) * _8904;\n        if (!(_8914 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8927 = min(_8767 + vec3(_8863, _8867, _8871), _8758);\n        int _8947 = int(((_8691.x + _8927.x) + (_8686.x * (_8927.y + (_8686.y * _8927.z)))) + 0.5);\n        vec2 _8962 = vec2(float(_8947 % _8787) * 10.0, 1024.0 + (float(_8947 / _8787) * 11.0));\n        vec2 param_4 = _8962 + vec2(9.5, 10.5);\n        vec4 _8970 = fa_gi_fetch(param_4);\n        bool _8973 = _8970.y < 0.5;\n        bool _8982;\n        if (!_8973)\n        {\n            _8982 = _8970.x > _8696.y;\n        }\n        else\n        {\n            _8982 = _8973;\n        }\n        if (_8982)\n        {\n            continue;\n        }\n        vec3 _8994 = _8782 - (_8721 + (_8927 * _8714));\n        float _8997 = length(_8994);\n        vec3 _9003 = _8994 / vec3(max(_8997, 9.9999997473787516355514526367188e-05));\n        float _9013 = max(9.9999997473787516355514526367188e-05, (dot(-_9003, n) + 1.0) * 0.5);\n        float w = _8914 * (_9013 * _9013);\n        vec3 param_5 = _9003;\n        vec2 param_6 = (_8962 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9032 = fa_gi_fetch(param_6);\n        float _9039 = _8997 / max(_8691.z, 9.9999997473787516355514526367188e-05);\n        float _9042 = _9032.x;\n        if (_9039 > _9042)\n        {\n            float _9055 = max(_9032.y - (_9042 * _9042), 0.0);\n            float _9060 = _9039 - _9042;\n            float _9069 = _9055 / max(_9055 + (_9060 * _9060), 9.9999999600419720025001879548654e-13);\n            w *= ((_9069 * _9069) * _9069);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8962 + vec2(0.5, 10.5);\n        vec2 param_8 = _8962 + vec2(1.5, 10.5);\n        vec2 param_9 = _8962 + vec2(2.5, 10.5);\n        vec2 param_10 = _8962 + vec2(3.5, 10.5);\n        vec2 param_11 = _8962 + vec2(4.5, 10.5);\n        vec2 param_12 = _8962 + vec2(5.5, 10.5);\n        vec2 param_13 = _8962 + vec2(6.5, 10.5);\n        vec2 param_14 = _8962 + vec2(7.5, 10.5);\n        vec2 param_15 = _8962 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8792)) + (fa_gi_fetch(param_9).xyz * _8796)) + (fa_gi_fetch(param_10).xyz * _8800)) + (fa_gi_fetch(param_11).xyz * _8807)) + (fa_gi_fetch(param_12).xyz * _8814)) + (fa_gi_fetch(param_13).xyz * _8823)) + (fa_gi_fetch(param_14).xyz * _8830)) + (fa_gi_fetch(param_15).xyz * _8843)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8743 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9193;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9193 = _8696.x;\n    }\n    else\n    {\n        _9193 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8691.w * _9193);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9217 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9222 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9227 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9227) && (k < 8); k++)\n    {\n        int param = _9222 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9217;\n        vec3 _9252 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9257 = param_3 * left;\n        acc += (_9252 * _9257);\n        left -= _9257;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9286 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9286;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9328 = vec4(fa_world_pos, 1.0);\n        vec2 _9347 = vec2(dot(fa_mesh_fs_params[26], _9328), dot(fa_mesh_fs_params[27], _9328)) / vec2(max(dot(fa_mesh_fs_params[28], _9328), 9.9999997473787516355514526367188e-05));\n        float _9356;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9356 = (_9347.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9356 = 0.5 - (_9347.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9347.x * 0.5) + 0.5, _9356) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6892;\n    if (fa_lm.z > 0.5)\n    {\n        _6892 = 0.0;\n    }\n    else\n    {\n        _6892 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6903 = _6892 < 1.0;\n    bool _6909;\n    if (_6903)\n    {\n        int param = li;\n        _6909 = fa_light_baked(param);\n    }\n    else\n    {\n        _6909 = _6903;\n    }\n    return _6909 ? _6892 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _914 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _927 = (c - (ru * hx)) - p;\n        vec3 _933 = ru * (2.0 * hx);\n        float _939 = max(dot(_933, _933), 9.9999999392252902907785028219223e-09);\n        float _943 = dot(_927, _933);\n        float t = clamp((-_943) / _939, 0.0, 1.0);\n        if (_914)\n        {\n            float _958 = dot(r, _933);\n            float _964 = _939 - (_958 * _958);\n            if (abs(_964) > (9.9999997473787516355514526367188e-06 * _939))\n            {\n                t = clamp(((dot(r, _927) * _958) - _943) / _964, 0.0, 1.0);\n            }\n        }\n        return (p + _927) + (_933 * t);\n    }\n    vec3 q = p;\n    float _996 = dot(r, axis);\n    bool _1004;\n    if (_914)\n    {\n        _1004 = abs(_996) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1004 = _914;\n    }\n    if (_1004)\n    {\n        float _1014 = dot(c - p, axis) / _996;\n        if (_1014 > 0.0)\n        {\n            q = p + (r * _1014);\n        }\n    }\n    vec3 _1027 = q - c;\n    vec2 xy = vec2(dot(_1027, ru), dot(_1027, uu));\n    if (shape > 0.5)\n    {\n        float _1042 = length(xy);\n        if (_1042 > hx)\n        {\n            xy *= (hx / _1042);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _681 = abs(d);\n    float _683 = _681.x;\n    float _685 = _681.y;\n    bool _686 = _683 >= _685;\n    bool _694;\n    if (_686)\n    {\n        _694 = _683 >= _681.z;\n    }\n    else\n    {\n        _694 = _686;\n    }\n    int _695;\n    if (_694)\n    {\n        _695 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _709;\n        if (_685 >= _681.z)\n        {\n            _709 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _709 = (d.z > 0.0) ? 4 : 5;\n        }\n        _695 = _709;\n    }\n    return _695;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _834 = dot(d, right);\n    float _838 = dot(d, up);\n    float _849;\n    if (((_834 * _834) + (_838 * _838)) > 1.0000000133514319600180897396058e-10)\n    {\n        _849 = atan(_838, _834) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _849 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_849 - floor(_849)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1080 = fa_light_base(param);\n    bool _1084 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1080;\n    vec4 _1088 = fa_light_texel(param_1);\n    int param_2 = _1080 + 1;\n    vec4 _1093 = fa_light_texel(param_2);\n    float _1096 = _1093.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1108 = _1084 && (_1096 > 2.5);\n    fa_light_is_area = _1108;\n    bool _1110 = _1096 < 0.5;\n    vec3 l;\n    if (_1110)\n    {\n        l = normalize(_1088.xyz);\n        if (_1084)\n        {\n            int param_3 = _1080 + 6;\n            vec4 _1124 = fa_light_texel(param_3);\n            if (_1124.z > 0.5)\n            {\n                int param_4 = _1080 + 4;\n                vec4 _1134 = fa_light_texel(param_4);\n                int param_5 = _1080 + 5;\n                vec4 _1139 = fa_light_texel(param_5);\n                vec2 param_6 = _1124.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1134.xyz) * _1134.w, (-dot(world_pos, _1139.xyz)) * _1139.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1169 = _1088.xyz;\n        vec3 _1171 = _1169 - world_pos;\n        vec3 to_light = _1171;\n        float _1174 = length(_1171);\n        float reach = _1174;\n        bool front = true;\n        if (_1108)\n        {\n            int param_8 = _1080 + 7;\n            reach = max(_1174 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1080 + 4;\n            vec4 _1198 = fa_light_texel(param_9);\n            int param_10 = _1080 + 5;\n            vec4 _1203 = fa_light_texel(param_10);\n            int param_11 = _1080 + 6;\n            vec4 _1208 = fa_light_texel(param_11);\n            float _1209 = _1208.w;\n            int param_12 = _1080 + 2;\n            vec3 _1216 = normalize(fa_light_texel(param_12).xyz);\n            bool _1218 = _1209 > 1.5;\n            bool _1226;\n            if (!_1218)\n            {\n                _1226 = dot(_1216, to_light) < 0.0;\n            }\n            else\n            {\n                _1226 = _1218;\n            }\n            front = _1226;\n            vec3 r = vec3(0.0);\n            vec3 _1235 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1239 = dot(n, n) > 0.5;\n            bool _1247;\n            if (_1239)\n            {\n                _1247 = dot(_1235, _1235) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1247 = _1239;\n            }\n            if (_1247)\n            {\n                r = reflect(-normalize(_1235), normalize(n));\n            }\n            vec3 param_13 = _1169;\n            vec3 param_14 = _1216;\n            vec3 param_15 = _1198.xyz;\n            vec3 param_16 = _1203.xyz;\n            float param_17 = _1198.w;\n            float param_18 = _1203.w;\n            float param_19 = _1209;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1283 = length(to_light);\n        dist = _1283;\n        l = to_light / vec3(max(_1283, 9.9999997473787516355514526367188e-05));\n        float _1297 = reach / max(_1088.w, 0.001000000047497451305389404296875);\n        float _1303 = clamp(1.0 - (_1297 * _1297), 0.0, 1.0);\n        float _1305;\n        if (front)\n        {\n            _1305 = _1303 * _1303;\n        }\n        else\n        {\n            _1305 = 0.0;\n        }\n        atten = _1305;\n        bool _1316 = _1096 < 2.5;\n        if ((_1096 > 1.5) && _1316)\n        {\n            int param_22 = _1080 + 2;\n            vec4 _1324 = fa_light_texel(param_22);\n            float _1334 = _1324.w;\n            int param_23 = _1080 + 3;\n            vec4 _1339 = fa_light_texel(param_23);\n            float _1340 = _1339.x;\n            float cos_inner = _1340;\n            if (_1340 > 1.5)\n            {\n                cos_inner = mix(_1334, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1334, cos_inner, dot(-l, normalize(_1324.xyz)));\n        }\n        if (_1084 && (_1096 < 1.5))\n        {\n            int param_24 = _1080 + 6;\n            vec4 _1364 = fa_light_texel(param_24);\n            if (_1364.z > 0.5)\n            {\n                vec3 _1372 = -to_light;\n                int param_25 = _1080 + 4;\n                int param_26 = _1080 + 5;\n                vec3 _1386 = fa_light_texel(param_25).xyz;\n                vec3 _1390 = fa_light_texel(param_26).xyz;\n                vec3 _1399 = vec3(dot(_1372, _1386), dot(_1372, _1390), dot(_1372, cross(_1386, _1390)));\n                vec3 param_27 = _1399;\n                int _1403 = fa_cube_face(param_27);\n                int param_28 = _1403;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1430 = vec2(dot(_1399, cross(param_29, param_30)), dot(_1399, param_30)) / vec2(max(dot(_1399, param_29), 9.9999997473787516355514526367188e-05));\n                int _1434 = _1403 / 3;\n                vec2 param_31 = _1364.xy + (vec2(float(_1403 - (_1434 * 3)), float(_1434)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1430.x), 0.5 - (0.5 * _1430.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1080 + 7;\n            vec4 _1464 = fa_light_texel(param_33);\n            if (_1464.z > 0.5)\n            {\n                int param_34 = _1080 + 2;\n                int param_35 = _1080 + 4;\n                int param_36 = _1080 + 5;\n                vec2 param_37 = _1464.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1084 && _1316)\n            {\n                int param_42 = _1080 + 6;\n                vec4 _1511 = fa_light_texel(param_42);\n                int param_43 = _1080 + 7;\n                vec4 _1516 = fa_light_texel(param_43);\n                bool _1519 = _1511.z > 0.5;\n                bool _1526;\n                if (!_1519)\n                {\n                    _1526 = _1516.z > 0.5;\n                }\n                else\n                {\n                    _1526 = _1519;\n                }\n                if (_1526)\n                {\n                    int param_44 = _1080 + 2;\n                    vec4 _1533 = fa_light_texel(param_44);\n                    vec3 _1537 = normalize(_1533.xyz);\n                    int param_45 = _1080 + 4;\n                    vec4 _1542 = fa_light_texel(param_45);\n                    int param_46 = _1080 + 5;\n                    vec4 _1547 = fa_light_texel(param_46);\n                    if (_1519)\n                    {\n                        vec3 _1555 = -to_light;\n                        float _1562 = _1533.w;\n                        float _1578 = 0.5 / max(dot(_1555, _1537) * (sqrt(max(1.0 - (_1562 * _1562), 0.0)) / max(_1562, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1511.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1555, _1542.xyz) * _1578), 0.5 - (dot(_1555, _1547.xyz) * _1578));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1516.z > 0.5)\n                    {\n                        vec2 param_49 = _1516.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1537;\n                        vec3 param_52 = _1542.xyz;\n                        vec3 param_53 = _1547.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10590 = _1093.xyz * atten;\n    if (_1084)\n    {\n        _10590 *= fa_light_tint;\n    }\n    int _1647;\n    if (_1110)\n    {\n        _1647 = 0;\n    }\n    else\n    {\n        _1647 = ((_1096 > 1.5) && (_1096 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10590, atten, 1.0, dist, _1647);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2373;\n    if (i == 0)\n    {\n        _2373 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2389;\n        if (i == 1)\n        {\n            _2389 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2397;\n            if (i == 2)\n            {\n                _2397 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2397 = fa_shadows[24].w;\n            }\n            _2389 = _2397;\n        }\n        _2373 = _2389;\n    }\n    return _2373;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2430 = fa_shadow_depth(param, param_1);\n    float _2434;\n    if (conv.x < 0.5)\n    {\n        _2434 = _2430;\n    }\n    else\n    {\n        _2434 = (conv.y * conv.z) / (conv.z - (_2430 * (conv.z - conv.y)));\n    }\n    return _2434;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2480 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2486 = vec2(cos(_2480), sin(_2480));\n    vec2 dir = _2486;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2495;\n        if (k < 0.0)\n        {\n            _2495 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2495 = k;\n        }\n        float _2514 = clamp((_2495 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2533 = sqrt((float(i) + 0.5) * 0.0625) * _2514;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2533));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2547 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2547 < (zr - (_2533 * plane)))\n            {\n                sum += _2547;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2575 = sum / cnt;\n        float _2585;\n        if (k < 0.0)\n        {\n            _2585 = (-k) / max(_2575, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2585 = k;\n        }\n        radius = clamp(((max(zr - _2575, 0.0) * unit) * _2585) / texel_m, 1.5, 16.0);\n        dir = _2486;\n    }\n    float lit = 0.0;\n    int _2611 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2611; i_1++)\n    {\n        float _2630 = sqrt((float(i_1) + 0.5) / float(_2611)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2630));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2630 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2611);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2676 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2681 = clamp(dot(n, l), 0.0, 1.0);\n    float _2687 = sqrt(1.0 - (_2681 * _2681));\n    float _2695 = min(_2687 / max(_2681, 0.20000000298023223876953125), 4.0);\n    float _2700;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2700 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2700 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2725 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2700 * _2687)), 1.0);\n    float _2732 = _2725.x;\n    bool _2735 = _2732 < fa_shadows[ci * 1 + 16].x;\n    bool _2744;\n    if (!_2735)\n    {\n        _2744 = _2732 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2744 = _2735;\n    }\n    bool _2753;\n    if (!_2744)\n    {\n        _2753 = _2725.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2753 = _2744;\n    }\n    bool _2762;\n    if (!_2753)\n    {\n        _2762 = _2725.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2762 = _2753;\n    }\n    bool _2769;\n    if (!_2762)\n    {\n        _2769 = _2725.z > 1.0;\n    }\n    else\n    {\n        _2769 = _2762;\n    }\n    if (_2769)\n    {\n        return -1.0;\n    }\n    float _2777;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2777 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2777 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2725.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2725.z - ((_2777 * (1.0 + (0.5 * _2695))) / _2676);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2676;\n    float param_5 = _2676 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2695, 3.0)) * 0.5) / _2676;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3155 = int(fa_shadows[25].x + 0.5);\n    if (_3155 < 1)\n    {\n        return 1.0;\n    }\n    float _3170 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3155 - 1;\n    if (_3170 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3182 = _3155 > 1;\n    bool _3189;\n    if (_3182)\n    {\n        _3189 = _3170 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3189 = _3182;\n    }\n    if (_3189)\n    {\n        ci = 1;\n    }\n    bool _3193 = _3155 > 2;\n    bool _3200;\n    if (_3193)\n    {\n        _3200 = _3170 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3200 = _3193;\n    }\n    if (_3200)\n    {\n        ci = 2;\n    }\n    bool _3204 = _3155 > 3;\n    bool _3211;\n    if (_3204)\n    {\n        _3211 = _3170 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3211 = _3204;\n    }\n    if (_3211)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3222 = min(_3155, 4);\n    float _3263;\n    for (int c = ci; c < _3222; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3242 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3242;\n            break;\n        }\n        if (_3242 < 0.0)\n        {\n            continue;\n        }\n        s = _3242;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3263 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3263 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3282 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3263, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3170 - (fa_shadow_split_at(param_7) - _3282)) / _3282, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3314;\n        if ((ci + 1) < _3155)\n        {\n            _3314 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3314 = 1.0;\n        }\n        s = mix(s, _3314, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3422 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3428;\n    if (_3422)\n    {\n        _3428 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3428 = _3422;\n    }\n    if (_3428)\n    {\n        float _3442 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3450 = vec4(fa_world_pos, 1.0);\n        float _3456 = dot(fa_mesh_fs_params[28], _3450);\n        if (_3456 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3475 = vec2(dot(fa_mesh_fs_params[26], _3450), dot(fa_mesh_fs_params[27], _3450)) / vec2(_3456);\n            float _3480 = (_3475.x * 0.5) + 0.5;\n            float _3484;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3484 = (_3475.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3484 = 0.5 - (_3475.y * 0.5);\n            }\n            bool _3500 = _3480 >= 0.0;\n            bool _3506;\n            if (_3500)\n            {\n                _3506 = _3480 < 1.0;\n            }\n            else\n            {\n                _3506 = _3500;\n            }\n            bool _3512;\n            if (_3506)\n            {\n                _3512 = _3484 >= 0.0;\n            }\n            else\n            {\n                _3512 = _3506;\n            }\n            bool _3518;\n            if (_3512)\n            {\n                _3518 = _3484 < 1.0;\n            }\n            else\n            {\n                _3518 = _3512;\n            }\n            if (_3518)\n            {\n                vec4 _3543 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3480, _3484) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3546 = _3543.w > 0.5;\n                bool _3562;\n                if (_3546)\n                {\n                    _3562 = abs(_3442 - _3543.x) <= (((0.00200000009499490261077880859375 * _3442) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3562 = _3546;\n                }\n                if (_3562)\n                {\n                    rt_hit = true;\n                    rt_vis = _3543.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3569 = !rt_hit;\n    bool _3576;\n    if (!_3569)\n    {\n        _3576 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3576 = _3569;\n    }\n    if (_3576)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3592;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3592 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3592 = rt_vis;\n        }\n        return _3592;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3615 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3618 = _3615.w > 0.5;\n    bool _3628;\n    if (_3618)\n    {\n        _3628 = abs(d - _3615.x) <= tol;\n    }\n    else\n    {\n        _3628 = _3618;\n    }\n    if (_3628)\n    {\n        best = min(best, mod(floor(_3615.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2835 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2842;\n    if (!_2835)\n    {\n        _2842 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2842 = _2835;\n    }\n    if (_2842)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2855 = fa_light_texel(param);\n    float _2856 = _2855.x;\n    if (_2856 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2865 = int(_2856 + 0.5);\n    int param_1 = _2865;\n    vec4 _2869 = fa_light_texel(param_1);\n    int param_2 = _2865 + 1;\n    vec4 _2874 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2877 = _2869.y;\n    if (_2877 > 0.0)\n    {\n        float _2894 = 1.0 - smoothstep(0.75 * _2877, _2877, length(world - fa_shadows[27].xyz));\n        fade = _2894;\n        if (_2894 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2869.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2918 = (_2865 + 2) + (face * 6);\n    int param_4 = _2918;\n    int param_5 = _2918 + 1;\n    int param_6 = _2918 + 3;\n    vec4 _2932 = fa_light_texel(param_6);\n    int param_7 = _2918 + 4;\n    vec4 _2937 = fa_light_texel(param_7);\n    int param_8 = _2918 + 5;\n    vec4 _2942 = fa_light_texel(param_8);\n    float _2954 = _2942.x * max(dot(_2932, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2959 = clamp(dot(n, l), 0.0, 1.0);\n    float _2982 = clamp(dot(n, _2932.xyz), -1.0, 1.0);\n    float _3001 = min(sqrt(1.0 - (_2982 * _2982)) / max(abs(dot(n, world - lpos)) / max(dot(_2932, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3004 = _2874.y;\n    float _3006;\n    if (_3004 > 0.0)\n    {\n        _3006 = _3004;\n    }\n    else\n    {\n        _3006 = 1.5 * _2954;\n    }\n    vec4 _3026 = vec4(world + (n * (_3006 * sqrt(1.0 - (_2959 * _2959)))), 1.0);\n    float _3030 = dot(_2932, _3026);\n    float _3033 = _2942.y;\n    if (_3030 < _3033)\n    {\n        return 1.0;\n    }\n    vec2 _3048 = vec2(dot(fa_light_texel(param_4), _3026), dot(fa_light_texel(param_5), _3026)) / vec2(_3030);\n    float _3050 = _3048.x;\n    bool _3053 = _3050 < _2937.x;\n    bool _3062;\n    if (!_3053)\n    {\n        _3062 = _3050 > _2937.z;\n    }\n    else\n    {\n        _3062 = _3053;\n    }\n    bool _3071;\n    if (!_3062)\n    {\n        _3071 = _3048.y < _2937.y;\n    }\n    else\n    {\n        _3071 = _3062;\n    }\n    bool _3080;\n    if (!_3071)\n    {\n        _3080 = _3048.y > _2937.w;\n    }\n    else\n    {\n        _3080 = _3071;\n    }\n    if (_3080)\n    {\n        return 1.0;\n    }\n    float _3086 = _2874.x;\n    float _3088;\n    if (_3086 > 0.0)\n    {\n        _3088 = _3086;\n    }\n    else\n    {\n        _3088 = 1.5 * _2954;\n    }\n    vec2 param_9 = _3048;\n    vec4 param_10 = _2937;\n    float param_11 = _3030 - (_3088 * (1.0 + (0.5 * _3001)));\n    float param_12 = _2954;\n    float param_13 = 1.0;\n    float param_14 = _2942.z * 0.25;\n    float param_15 = (_2954 * min(_3001, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3033, _2942.z);\n    int param_17 = int(_2869.z + 0.5);\n    float param_18 = _2869.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3648 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3654;\n    if (_3648)\n    {\n        _3654 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3654 = _3648;\n    }\n    bool _3660;\n    if (_3654)\n    {\n        _3660 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3660 = _3654;\n    }\n    if (_3660)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3672 = fa_light_texel(param);\n        float _3673 = _3672.z;\n        if (_3673 > 0.5)\n        {\n            traced = true;\n            float _3686 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3692 = ((0.00200000009499490261077880859375 * _3686) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3698 = vec4(world, 1.0);\n            float _3703 = dot(fa_mesh_fs_params[28], _3698);\n            if (_3703 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3720 = vec2(dot(fa_mesh_fs_params[26], _3698), dot(fa_mesh_fs_params[27], _3698)) / vec2(_3703);\n                float _3725 = (_3720.x * 0.5) + 0.5;\n                float _3729;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3729 = (_3720.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3729 = 0.5 - (_3720.y * 0.5);\n                }\n                bool _3745 = _3725 >= 0.0;\n                bool _3751;\n                if (_3745)\n                {\n                    _3751 = _3725 < 1.0;\n                }\n                else\n                {\n                    _3751 = _3745;\n                }\n                bool _3757;\n                if (_3751)\n                {\n                    _3757 = _3729 >= 0.0;\n                }\n                else\n                {\n                    _3757 = _3751;\n                }\n                bool _3763;\n                if (_3757)\n                {\n                    _3763 = _3729 < 1.0;\n                }\n                else\n                {\n                    _3763 = _3757;\n                }\n                if (_3763)\n                {\n                    ivec2 _3770 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3781 = clamp(ivec2(vec2(_3725, _3729) * fa_mesh_fs_params[24].zw), ivec2(0), _3770 - ivec2(1));\n                    float _3785;\n                    if (_3673 < 1.5)\n                    {\n                        _3785 = 1.0;\n                    }\n                    else\n                    {\n                        _3785 = (_3673 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3800 = texelFetch(fa_screen_tex_fa_shadow_smp, _3781, 0);\n                    bool _3803 = _3800.w > 0.5;\n                    bool _3813;\n                    if (_3803)\n                    {\n                        _3813 = abs(_3686 - _3800.x) <= _3692;\n                    }\n                    else\n                    {\n                        _3813 = _3803;\n                    }\n                    if (_3813)\n                    {\n                        best = mod(floor(_3800.z / _3785), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3781 + ivec2(-1);\n                        ivec2 param_2 = _3770;\n                        float param_3 = _3686;\n                        float param_4 = _3692;\n                        float param_5 = _3785;\n                        float param_6 = best;\n                        float _3839 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3839;\n                        ivec2 param_7 = _3781 + ivec2(0, -1);\n                        ivec2 param_8 = _3770;\n                        float param_9 = _3686;\n                        float param_10 = _3692;\n                        float param_11 = _3785;\n                        float param_12 = _3839;\n                        float _3854 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3854;\n                        ivec2 param_13 = _3781 + ivec2(1, -1);\n                        ivec2 param_14 = _3770;\n                        float param_15 = _3686;\n                        float param_16 = _3692;\n                        float param_17 = _3785;\n                        float param_18 = _3854;\n                        float _3869 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3869;\n                        ivec2 param_19 = _3781 + ivec2(-1, 0);\n                        ivec2 param_20 = _3770;\n                        float param_21 = _3686;\n                        float param_22 = _3692;\n                        float param_23 = _3785;\n                        float param_24 = _3869;\n                        float _3884 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3884;\n                        ivec2 param_25 = _3781 + ivec2(1, 0);\n                        ivec2 param_26 = _3770;\n                        float param_27 = _3686;\n                        float param_28 = _3692;\n                        float param_29 = _3785;\n                        float param_30 = _3884;\n                        float _3899 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3899;\n                        ivec2 param_31 = _3781 + ivec2(-1, 1);\n                        ivec2 param_32 = _3770;\n                        float param_33 = _3686;\n                        float param_34 = _3692;\n                        float param_35 = _3785;\n                        float param_36 = _3899;\n                        float _3914 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3914;\n                        ivec2 param_37 = _3781 + ivec2(0, 1);\n                        ivec2 param_38 = _3770;\n                        float param_39 = _3686;\n                        float param_40 = _3692;\n                        float param_41 = _3785;\n                        float param_42 = _3914;\n                        float _3929 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3929;\n                        ivec2 param_43 = _3781 + ivec2(1);\n                        ivec2 param_44 = _3770;\n                        float param_45 = _3686;\n                        float param_46 = _3692;\n                        float param_47 = _3785;\n                        float param_48 = _3929;\n                        float _3944 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3944;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3947 = !traced;\n    bool _3954;\n    if (!_3947)\n    {\n        _3954 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3954 = _3947;\n    }\n    if (_3954)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6106 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6113;\n    if (!_6106)\n    {\n        _6113 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6113 = _6106;\n    }\n    if (_6113)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6126 = fa_light_texel(param);\n    float _6127 = _6126.y;\n    float len = _6127;\n    if (_6127 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6139 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6148 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6139);\n    if (_6148 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6154 = len;\n    float _6157 = min(_6154, 0.89999997615814208984375 * dist);\n    len = _6157;\n    float _6162 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6139);\n    float _6167 = _6162 + (0.5 * _6157);\n    vec3 _6173 = world + (gn * _6162);\n    float _6175 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6236;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6190 = (float(k) + _6175) * 0.083333335816860198974609375;\n        vec3 _6198 = _6173 + (l * (_6190 * len));\n        vec4 _6204 = vec4(_6198, 1.0);\n        float _6209 = dot(fa_mesh_fs_params[28], _6204);\n        if (_6209 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6227 = vec2(dot(fa_mesh_fs_params[26], _6204), dot(fa_mesh_fs_params[27], _6204)) / vec2(_6209);\n        float _6231 = _6227.x * 0.5;\n        float _6232 = _6231 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6236 = (_6227.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6236 = 0.5 - (_6227.y * 0.5);\n        }\n        bool _6252 = _6232 < 0.0;\n        bool _6259;\n        if (!_6252)\n        {\n            _6259 = _6232 >= 1.0;\n        }\n        else\n        {\n            _6259 = _6252;\n        }\n        bool _6266;\n        if (!_6259)\n        {\n            _6266 = _6236 < 0.0;\n        }\n        else\n        {\n            _6266 = _6259;\n        }\n        bool _6273;\n        if (!_6266)\n        {\n            _6273 = _6236 >= 1.0;\n        }\n        else\n        {\n            _6273 = _6266;\n        }\n        if (_6273)\n        {\n            break;\n        }\n        vec4 _6297 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6232, _6236) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6297.w < 0.5)\n        {\n            continue;\n        }\n        float _6315 = (dot(fa_mesh_fs_params[29].xyz, _6198) + fa_mesh_fs_params[29].w) - _6297.x;\n        if ((_6315 > _6162) && (_6315 < _6167))\n        {\n            occ = max(occ, (1.0 - (_6190 * _6190)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6232, 0.5 - _6231), min(_6236, 1.0 - _6236))));\n        }\n    }\n    return 1.0 - (occ * _6148);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6977 = fa_baked_keep(param);\n    if (_6977 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7003 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10673 = _7003.color;\n    float _10674 = _7003.attenuation;\n    float _10675 = _7003.shadow;\n    bool _7006 = _7003.type == 0;\n    if (_7006 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7003.direction;\n        float _7017 = fa_shadow_factor(param_5, param_6);\n        _10675 = _7017;\n        _10673 *= _7017;\n    }\n    else\n    {\n        bool _7028 = _7003.type != 0;\n        bool _7034;\n        if (_7028)\n        {\n            _7034 = _10674 > 0.0;\n        }\n        else\n        {\n            _7034 = _7028;\n        }\n        if (_7034)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7003.direction;\n            float _7053 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10675 = _7053;\n            _10673 *= _7053;\n        }\n    }\n    bool _7063 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7069;\n    if (_7063)\n    {\n        _7069 = _10674 > 0.0;\n    }\n    else\n    {\n        _7069 = _7063;\n    }\n    if (_7069)\n    {\n        float _7076;\n        if (_7006)\n        {\n            _7076 = 1000000000.0;\n        }\n        else\n        {\n            _7076 = _7003._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7003.direction;\n        float param_18 = _7076;\n        float _7094 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10675 *= _7094;\n        _10673 *= _7094;\n    }\n    float _7107 = _10674;\n    float _7108 = _7107 * _6977;\n    _10674 = _7108;\n    vec3 _7112 = _10673;\n    vec3 _7113 = _7112 * _6977;\n    _10673 = _7113;\n    return LightSample(_7003.direction, _7113, _7108, _10675, _7003._distance, _7003.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7147 = v - (n * dot(v, n));\n    vec3 t = _7147;\n    float _7151 = dot(_7147, _7147);\n    float l2 = _7151;\n    if (_7151 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7161;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7161 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7161 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7161;\n        l2 = dot(_7161, _7161);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7548;\n    if ((j == 0) || (j == 7))\n    {\n        _7548 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7558;\n        if ((j == 3) || (j == 4))\n        {\n            _7558 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7558 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7548 = _7558;\n    }\n    float _7579;\n    if ((j == 1) || (j == 2))\n    {\n        _7579 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7588;\n        if ((j == 5) || (j == 6))\n        {\n            _7588 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7588 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7579 = _7588;\n    }\n    return (pc + (ex * _7548)) + (ey * _7579);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7196 = dot(a, a);\n    float _7200 = dot(b, b);\n    if ((_7196 < 1.0000000195414813782625560981111e-24) || (_7200 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7214 = a * inversesqrt(_7196);\n    vec3 _7219 = b * inversesqrt(_7200);\n    float _7223 = dot(_7214, _7219);\n    float _7226 = abs(_7223);\n    float g = (((((((((((0.0416471660137176513671875 * _7226) - 0.1924748718738555908203125) * _7226) + 0.4179156124591827392578125) * _7226) - 0.616057217121124267578125) * _7226) + 0.777722418308258056640625) * _7226) - 0.999542415142059326171875) * _7226) + 1.570791721343994140625;\n    if (_7223 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7223 * _7223), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7214, _7219) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7283 = a.z > 0.0;\n    bool _7287 = b.z > 0.0;\n    if (_7283 && _7287)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7283 != _7287)\n        {\n            vec3 _7322 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7322.z = 0.0;\n            if (_7283)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7322;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7322;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7322;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7322;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7371 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7397 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7423 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7449 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7371;\n    vec3 param_1 = _7397;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7397;\n    vec3 param_7 = _7423;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7423;\n    vec3 param_13 = _7449;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7449;\n    vec3 param_19 = _7371;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7617 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7635;\n    for (int k = 0; k < (2 * _7617); k++)\n    {\n        bool _7632 = k >= _7617;\n        if (_7632)\n        {\n            _7635 = k - _7617;\n        }\n        else\n        {\n            _7635 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7617 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7681 = 2 * _7635;\n            int param_4 = _7681 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7681 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7681 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7718 = bvec4(_7632);\n        vec4 param_16 = vec4(_7718.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7718.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7718.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7718.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7729 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7632)\n        {\n            vec2 _10943 = sum;\n            _10943.y = _10943.y + _7729;\n            sum = _10943;\n        }\n        else\n        {\n            vec2 _10946 = sum;\n            _10946.x = _10946.x + _7729;\n            sum = _10946;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7753 = fa_light_base(param);\n    int param_1 = _7753;\n    int param_2 = _7753 + 1;\n    int param_3 = _7753 + 2;\n    int param_4 = _7753 + 4;\n    vec4 _7775 = fa_light_texel(param_4);\n    int param_5 = _7753 + 5;\n    vec4 _7780 = fa_light_texel(param_5);\n    int param_6 = _7753 + 6;\n    vec4 _7785 = fa_light_texel(param_6);\n    float _7786 = _7785.w;\n    vec3 _7791 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7793 = _7786 < 1.5;\n    bool _7800;\n    if (_7793)\n    {\n        _7800 = dot(normalize(fa_light_texel(param_3).xyz), _7791) >= 0.0;\n    }\n    else\n    {\n        _7800 = _7793;\n    }\n    if (_7800)\n    {\n        return vec3(0.0);\n    }\n    bool _7809 = (_7786 > 0.5) && _7793;\n    float _7813 = _7809 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7816 = _7775.xyz;\n    float _7818 = _7775.w;\n    vec3 _7824 = _7780.xyz;\n    float _7826 = _7780.w;\n    vec3 up = _7824 * (_7826 * _7813);\n    float _7832;\n    if (_7809)\n    {\n        _7832 = (3.1415927410125732421875 * _7818) * _7818;\n    }\n    else\n    {\n        _7832 = (4.0 * _7818) * _7826;\n    }\n    if (_7786 > 1.5)\n    {\n        vec3 _7858 = cross(_7816, -_7791);\n        vec3 perp = _7858;\n        float _7862 = dot(_7858, _7858);\n        vec3 _7865;\n        if (_7862 > 1.0000000133514319600180897396058e-10)\n        {\n            _7865 = perp * inversesqrt(_7862);\n        }\n        else\n        {\n            _7865 = _7824;\n        }\n        perp = _7865;\n        up = _7865 * _7826;\n    }\n    float _7886 = max(_7832, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7896 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7896;\n    vec3 param_10 = n;\n    vec3 param_11 = _7791;\n    vec3 param_12 = _7896;\n    vec3 param_13 = n;\n    vec3 param_14 = _7816 * (_7818 * _7813);\n    vec3 param_15 = _7896;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7927 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7927;\n    vec2 param_21 = _7927 + vec2(64.0, 0.0);\n    vec4 _7937 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7786;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7949 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7949.x) + (((f0 * _7937.x) + ((vec3(f90) - f0) * _7937.y)) * _7949.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7791, _7791)) + _7886) / _7886) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5717 = 1.0 / alpha;\n    return ((2.0 + _5717) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5717)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5752 = max(dot(L.nc, l), 0.0);\n    float _5758 = max(dot(L.nc, h), 0.0);\n    float _5767 = ((_5758 * _5758) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5767) * _5767)) * (0.5 / max(mix((2.0 * _5752) * L.coat_ndv, _5752 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5752)) * _5752;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7986;\n    if (L.sheen_on)\n    {\n        _7986 = L.sheen_scale;\n    }\n    else\n    {\n        _7986 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7986);\n    vec3 _7999 = normalize(l + v);\n    int param = li;\n    vec3 _8010 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8019 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7999), 0.0);\n        float param_3 = _8019;\n        float param_4 = ndv;\n        result += ((L.sheen * _8010) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8019)) * _8019) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7999;\n        float param_8 = max(dot(v, _7999), 0.0);\n        result += (_8010 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5620 = tdh / at;\n    float _5624 = bdh / ab;\n    float _5636 = ((_5620 * _5620) + (_5624 * _5624)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5636) * _5636);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5820 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5824 = max(_5820 * 0.25, 1.0);\n    float _5846 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5850 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5846) * pow(sqrt(max(1.0 - (_5846 * _5846), 0.0)), _5820)) * (_5820 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5850) * pow(sqrt(max(1.0 - (_5850 * _5850), 0.0)), _5824)) * (_5824 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5897 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5910 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5976 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5976) * _5976);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5910 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5897);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5910;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5910 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5897, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5897));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4882 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4885 = _4882.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4885 * _4885, exp2((-9.27999973297119140625) * ndv)) * _4885) + _4882.y)) + _4882.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4313 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4320 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4327 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4333 = dot(bx.xyz, d);\n    float _4337 = dot(by.xyz, d);\n    float _4341 = dot(bz.xyz, d);\n    float _4347;\n    if (_4333 > 9.9999999747524270787835121154785e-07)\n    {\n        _4347 = (1.0 - _4313) / _4333;\n    }\n    else\n    {\n        float _4361;\n        if (_4333 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4361 = ((-1.0) - _4313) / _4333;\n        }\n        else\n        {\n            _4361 = 1000000015047466219876688855040.0;\n        }\n        _4347 = _4361;\n    }\n    float tx = _4347;\n    float _4378;\n    if (_4337 > 9.9999999747524270787835121154785e-07)\n    {\n        _4378 = (1.0 - _4320) / _4337;\n    }\n    else\n    {\n        float _4391;\n        if (_4337 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4391 = ((-1.0) - _4320) / _4337;\n        }\n        else\n        {\n            _4391 = 1000000015047466219876688855040.0;\n        }\n        _4378 = _4391;\n    }\n    float ty = _4378;\n    float _4407;\n    if (_4341 > 9.9999999747524270787835121154785e-07)\n    {\n        _4407 = (1.0 - _4327) / _4341;\n    }\n    else\n    {\n        float _4420;\n        if (_4341 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4420 = ((-1.0) - _4327) / _4341;\n        }\n        else\n        {\n            _4420 = 1000000015047466219876688855040.0;\n        }\n        _4407 = _4420;\n    }\n    float _4432 = tx;\n    float _4435 = (_4432 > 0.0) ? _4432 : 1000000015047466219876688855040.0;\n    tx = _4435;\n    float _4436 = ty;\n    float _4439 = (_4436 > 0.0) ? _4436 : 1000000015047466219876688855040.0;\n    ty = _4439;\n    float _4449 = min(_4435, min(_4439, (_4407 > 0.0) ? _4407 : 1000000015047466219876688855040.0));\n    if (_4449 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4465 = (fa_world_pos + (d * _4449)) - posw.xyz;\n    vec3 _4470;\n    if (dot(_4465, _4465) > 1.0000000133514319600180897396058e-10)\n    {\n        _4470 = normalize(_4465);\n    }\n    else\n    {\n        _4470 = d;\n    }\n    return _4470;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4145;\n    if (lv == 0)\n    {\n        _4145 = 0.0;\n    }\n    else\n    {\n        _4145 = res + 2.0;\n    }\n    float _4155;\n    if (lv == 0)\n    {\n        _4155 = 0.0;\n    }\n    else\n    {\n        _4155 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4145, _4155)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4201;\n    if (res > 64.5)\n    {\n        _4201 = 5.0;\n    }\n    else\n    {\n        _4201 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4216 = clamp(rough, 0.0, 1.0) * (_4201 - 1.0);\n    int _4223 = int(min(floor(_4216), _4201 - 2.0));\n    float _4228 = _4216 - float(_4223);\n    vec3 param = d;\n    vec2 _4232 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4223;\n    vec2 param_4 = _4232;\n    vec3 _4242 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4228 < 0.00200000009499490261077880859375)\n    {\n        return _4242;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4223 + 1;\n    vec2 param_8 = _4232;\n    return mix(_4242, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4228));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4496 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4500 = _4496 > 0.0005000000237487256526947021484375;\n    bool _4507;\n    if (_4500)\n    {\n        _4507 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4507 = _4500;\n    }\n    if (_4507)\n    {\n        float _4513 = rough * rough;\n        float _4544 = 0.60000002384185791015625 * _4513;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4513)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4544, 0.0500000007450580596923828125 + _4544, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4513 * 0.60000002384185791015625)) * _4496;\n    }\n    vec4 _4608;\n    vec4 _4629;\n    vec4 _4643;\n    vec4 _4657;\n    vec4 _4671;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4496;\n        bool _4598;\n        if (_4500)\n        {\n            _4598 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4598 = _4500;\n        }\n        bool run = _4598;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4608 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4608 = fa_mesh_fs_params[47];\n            }\n            origin = _4608.xy;\n            res = _4608.z;\n            wgt = _4608.w;\n            run = _4608.w > 0.0;\n            if (t == 1)\n            {\n                _4629 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4629 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4643 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4643 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4657 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4657 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4671 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4671 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4629;\n                vec4 param_2 = _4643;\n                vec4 param_3 = _4657;\n                vec4 param_4 = _4671;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5440 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5440, _5440) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5440), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5468;\n            if (L.aniso >= 0.0)\n            {\n                _5468 = L.b;\n            }\n            else\n            {\n                _5468 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5468, v), _5468), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5499 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5499.x) + (vec3(L.f90) * _5499.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5569 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5569.x) + _5569.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6419 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6423 = fa_xm_origin(param_1);\n    vec2 _6429 = (uv * _6419) - vec2(0.5);\n    vec2 _6432 = fract(_6429);\n    vec2 _6435 = floor(_6429);\n    vec2 param_2 = _6419;\n    vec2 param_3 = _6423;\n    vec2 param_4 = _6435;\n    vec2 param_5 = _6419;\n    vec2 param_6 = _6423;\n    vec2 param_7 = _6435 + vec2(1.0, 0.0);\n    vec2 param_8 = _6419;\n    vec2 param_9 = _6423;\n    vec2 param_10 = _6435 + vec2(0.0, 1.0);\n    vec2 param_11 = _6419;\n    vec2 param_12 = _6423;\n    vec2 param_13 = _6435 + vec2(1.0);\n    vec3 _6477 = vec3(_6432.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6477), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6477), vec3(_6432.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6496 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6500 = clamp(lod, 0.0, _6496);\n    int _6504 = int(floor(_6500));\n    int param = _6504;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6514 = float(_6504);\n    float _6515 = _6500 - _6514;\n    bool _6517 = _6515 > 0.001000000047497451305389404296875;\n    bool _6524;\n    if (_6517)\n    {\n        _6524 = _6514 < _6496;\n    }\n    else\n    {\n        _6524 = _6517;\n    }\n    if (_6524)\n    {\n        int param_2 = _6504 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6515));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6550 = fa_env_brdf(param, param_1);\n    vec3 _6574 = ((vec3(1.0) - clamp((f0 * _6550.x) + (vec3(f90) * _6550.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6574;\n    float _6580 = max(s.thickness, 0.0);\n    bool _6585 = _6580 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6585)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6580);\n    }\n    bool _6610 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6616;\n    if (_6610)\n    {\n        _6616 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6616 = _6610;\n    }\n    bool _6623;\n    if (!_6616)\n    {\n        _6623 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6623 = _6616;\n    }\n    if (_6623)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6638 = vec4(fa_world_pos, 1.0);\n    float _6643 = dot(fa_mesh_fs_params[28], _6638);\n    vec2 uv0 = vec2(0.5);\n    if (_6643 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6661 = vec2(dot(fa_mesh_fs_params[26], _6638), dot(fa_mesh_fs_params[27], _6638)) / vec2(_6643);\n        float _6669;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6669 = (_6661.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6669 = 0.5 - (_6661.y * 0.5);\n        }\n        uv0 = vec2((_6661.x * 0.5) + 0.5, _6669);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6690 = fa_xm_size(param_2);\n        vec2 _6698 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6690);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6698), 0).w > 0.5)\n        {\n            int _6718 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6741 = abs(dx) > _6718;\n                    bool _6749;\n                    if (!_6741)\n                    {\n                        _6749 = abs(dy) > _6718;\n                    }\n                    else\n                    {\n                        _6749 = _6741;\n                    }\n                    if (_6749)\n                    {\n                        continue;\n                    }\n                    vec4 _6770 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6698 + vec2(float(dx), float(dy)), vec2(0.0), _6690 - vec2(1.0))), 0);\n                    if (_6770.w > 0.5)\n                    {\n                        acc += _6770.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6574 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6585)\n    {\n        vec4 _6818 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6580), 1.0);\n        float _6823 = dot(fa_mesh_fs_params[28], _6818);\n        uv = vec2(0.5);\n        if (_6823 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6840 = vec2(dot(fa_mesh_fs_params[26], _6818), dot(fa_mesh_fs_params[27], _6818)) / vec2(_6823);\n            float _6848;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6848 = (_6840.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6848 = 0.5 - (_6840.y * 0.5);\n            }\n            uv = vec2((_6840.x * 0.5) + 0.5, _6848);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3342 = int(fa_shadows[25].x + 0.5);\n    float _3352 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3357 = _3342 > 0;\n    bool _3366;\n    if (_3357)\n    {\n        int param = _3342 - 1;\n        _3366 = _3352 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3366 = _3357;\n    }\n    if (_3366)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3372 = _3342 > 1;\n        bool _3379;\n        if (_3372)\n        {\n            _3379 = _3352 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3379 = _3372;\n        }\n        if (_3379)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3385 = _3342 > 2;\n        bool _3392;\n        if (_3385)\n        {\n            _3392 = _3352 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3392 = _3385;\n        }\n        if (_3392)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3398 = _3342 > 3;\n        bool _3405;\n        if (_3398)\n        {\n            _3405 = _3352 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3405 = _3398;\n        }\n        if (_3405)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8166 = ivec2(frag) & ivec2(3);\n    int _8169 = _8166.x;\n    int _8172 = _8166.y;\n    int _8173 = _8172 & 1;\n    int _8186 = _8172 >> 1;\n    return (float((4 * ((2 * ((_8169 & 1) ^ _8173)) + _8173)) + ((2 * ((_8169 >> 1) ^ _8186)) + _8186)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8209 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8209)\n    {\n        vec3 param = c;\n        vec3 _8214 = fa_linear_to_srgb(param);\n        c = _8214;\n    }\n    float _8219 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8224;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8224 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8224 = 0.5;\n    }\n    c = floor((c * _8219) + vec3(_8224)) / vec3(_8219);\n    if (_8209)\n    {\n        vec3 param_2 = c;\n        vec3 _8250 = fa_srgb_to_linear(param_2);\n        c = _8250;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10194 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10194 = -_10194;\n    }\n    vec2 param = fa_uv;\n    vec2 _9461 = fa_retro_uv(param);\n    vec3 _9471 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10194, fa_world_tangent, _9461, fa_vertex_color, _9471, gl_FrontFacing);\n    Surface _9479 = fa_standard_surface(param_2);\n    vec3 _10225 = _9479.albedo;\n    float _10226 = _9479.alpha;\n    vec3 _10227 = _9479.normal;\n    float _10228 = _9479.metallic;\n    float _10229 = _9479.roughness;\n    float _10230 = _9479.occlusion;\n    vec3 _10231 = _9479.emission;\n    float _10232 = _9479.clearcoat;\n    float _10233 = _9479.clearcoat_roughness;\n    vec3 _10234 = _9479.sheen_color;\n    float _10235 = _9479.sheen_roughness;\n    float _10236 = _9479.anisotropy;\n    float _10237 = _9479.anisotropy_rotation;\n    float _10238 = _9479.specular;\n    float _10239 = _9479.ior;\n    vec3 _10240 = _9479.specular_color;\n    float _10241 = _9479.transmission;\n    float _10242 = _9479.thickness;\n    vec3 _10243 = _9479.attenuation_color;\n    float _10244 = _9479.attenuation_distance;\n    float _10245 = _9479.hair;\n    float _10246 = _9479.hair_shift;\n    float _10247 = _9479.hair_secondary_shift;\n    vec3 _10248 = _9479.hair_secondary_color;\n    float _10249 = _9479.hair_wrap;\n    vec2 _10250 = _9479.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10194, fa_world_tangent, _9461, fa_vertex_color, _9471, gl_FrontFacing);\n    Surface param_4 = _9479;\n    surface(param_3, param_4);\n    _10225 = param_4.albedo;\n    _10226 = param_4.alpha;\n    _10227 = param_4.normal;\n    _10228 = param_4.metallic;\n    _10229 = param_4.roughness;\n    _10230 = param_4.occlusion;\n    _10231 = param_4.emission;\n    _10232 = param_4.clearcoat;\n    _10233 = param_4.clearcoat_roughness;\n    _10234 = param_4.sheen_color;\n    _10235 = param_4.sheen_roughness;\n    _10236 = param_4.anisotropy;\n    _10237 = param_4.anisotropy_rotation;\n    _10238 = param_4.specular;\n    _10239 = param_4.ior;\n    _10240 = param_4.specular_color;\n    _10241 = param_4.transmission;\n    _10242 = param_4.thickness;\n    _10243 = param_4.attenuation_color;\n    _10244 = param_4.attenuation_distance;\n    _10245 = param_4.hair;\n    _10246 = param_4.hair_shift;\n    _10247 = param_4.hair_secondary_shift;\n    _10248 = param_4.hair_secondary_color;\n    _10249 = param_4.hair_wrap;\n    _10250 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10194;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10225 = param_7;\n    _10227 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232, _10233, _10234, _10235, _10236, _10237, _10238, _10239, _10240, _10241, _10242, _10243, _10244, _10245, _10246, _10247, _10248, _10249, _10250);\n        fa_apply_weather(param_9);\n        _10225 = param_9.albedo;\n        _10226 = param_9.alpha;\n        _10227 = param_9.normal;\n        _10228 = param_9.metallic;\n        _10229 = param_9.roughness;\n        _10230 = param_9.occlusion;\n        _10231 = param_9.emission;\n        _10232 = param_9.clearcoat;\n        _10233 = param_9.clearcoat_roughness;\n        _10234 = param_9.sheen_color;\n        _10235 = param_9.sheen_roughness;\n        _10236 = param_9.anisotropy;\n        _10237 = param_9.anisotropy_rotation;\n        _10238 = param_9.specular;\n        _10239 = param_9.ior;\n        _10240 = param_9.specular_color;\n        _10241 = param_9.transmission;\n        _10242 = param_9.thickness;\n        _10243 = param_9.attenuation_color;\n        _10244 = param_9.attenuation_distance;\n        _10245 = param_9.hair;\n        _10246 = param_9.hair_shift;\n        _10247 = param_9.hair_secondary_shift;\n        _10248 = param_9.hair_secondary_color;\n        _10249 = param_9.hair_wrap;\n        _10250 = param_9.hair_flow;\n    }\n    float param_10 = _10226;\n    float _9515 = fa_alpha_clip(param_10);\n    _10226 = _9515;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10225;\n    }\n    else\n    {\n        vec3 _9534 = normalize(_10227);\n        float _9541 = clamp(_10228, 0.0, 1.0);\n        float _9545 = clamp(_10229, 0.0500000007450580596923828125, 1.0);\n        float _9549 = _9545 * _9545;\n        float _9553 = _9549 * _9549;\n        float _9558 = max(dot(_9534, _9471), 9.9999997473787516355514526367188e-05);\n        float _9564 = 1.0 - _9541;\n        float _9565 = clamp(_10241, 0.0, 1.0) * _9564;\n        vec3 _9574 = (_10225 * _9564) * (1.0 - _9565);\n        vec3 _9581 = mix(vec3(0.039999999105930328369140625), _10225, vec3(_9541));\n        vec3 f0 = _9581;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _10194, fa_world_tangent, _9461, fa_vertex_color, _9471, gl_FrontFacing);\n        Surface param_12 = Surface(_10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232, _10233, _10234, _10235, _10236, _10237, _10238, _10239, _10240, _10241, _10242, _10243, _10244, _10245, _10246, _10247, _10248, _10249, _10250);\n        vec3 param_13 = _9534;\n        vec3 param_14 = _9471;\n        float param_15 = _9541;\n        float param_16 = _9545;\n        vec3 param_17 = _9581;\n        FaLayers _9597 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _9534;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _9574) * _10230;\n        if (_9597.on)\n        {\n            lit *= _9597.base_scale;\n        }\n        int _9619 = fa_cl_ndir + fa_cl_local;\n        float _9684;\n        for (int ln = 0; ln < _9619; ln++)\n        {\n            int param_19 = ln;\n            int _9632 = fa_cl_light(param_19);\n            int param_20 = _9632;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _9632;\n            vec3 param_22 = fa_world_pos;\n            vec3 param_23 = _10194;\n            LightSample _9648 = fa_light_shadowed(param_21, param_22, param_23);\n            float _9656 = max(dot(_9534, _9648.direction), 0.0);\n            float _9662 = _9648.attenuation * _9648.shadow;\n            vec3 _9667 = normalize(_9648.direction + _9471);\n            float _9672 = max(dot(_9534, _9667), 0.0);\n            float _9677 = max(dot(_9471, _9667), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9597.on)\n                {\n                    _9684 = _9597.f90;\n                }\n                else\n                {\n                    _9684 = 1.0;\n                }\n                int param_24 = _9632;\n                vec3 param_25 = fa_world_pos;\n                vec3 param_26 = _9534;\n                vec3 param_27 = _9471;\n                vec3 param_28 = _9574;\n                vec3 param_29 = f0;\n                float param_30 = _9684;\n                float param_31 = _9545;\n                float param_32 = _9558;\n                float param_33 = _9662;\n                vec3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_9597.on)\n                {\n                    FaLayers param_34 = _9597;\n                    vec3 param_35 = area;\n                    int param_36 = _9632;\n                    vec3 param_37 = _9534;\n                    vec3 param_38 = _9471;\n                    vec3 param_39 = _9648.direction;\n                    float param_40 = _9558;\n                    float param_41 = _9662;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9597.on)\n                {\n                    FaLayers param_42 = _9597;\n                    vec3 param_43 = _9574;\n                    vec3 param_44 = f0;\n                    vec3 param_45 = _9534;\n                    vec3 param_46 = _9471;\n                    vec3 param_47 = _9648.direction;\n                    vec3 param_48 = _9667;\n                    float param_49 = _9656;\n                    float param_50 = _9558;\n                    float param_51 = _9672;\n                    float param_52 = _9677;\n                    float param_53 = _9549;\n                    float param_54 = _9553;\n                    int param_55 = _9632;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _9662));\n                }\n                else\n                {\n                    float _9786 = ((_9672 * _9672) * (_9553 - 1.0)) + 1.0;\n                    int param_56 = _9632;\n                    lit += (((_9574 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9677, 5.0))) * (((_9553 / ((3.1415927410125732421875 * _9786) * _9786)) * (0.5 / max(mix((2.0 * _9656) * _9558, _9656 + _9558, _9549), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9656))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_9656 * _9662));\n                }\n            }\n        }\n        FaLayers param_57 = _9597;\n        vec3 param_58 = _9534;\n        vec3 param_59 = _9471;\n        vec3 param_60 = f0;\n        float param_61 = _9545;\n        float param_62 = _10230;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_9565 > 0.0)\n        {\n            float _9865;\n            if (_9597.on)\n            {\n                _9865 = _9597.f90;\n            }\n            else\n            {\n                _9865 = 1.0;\n            }\n            float _9873;\n            if (_9597.on)\n            {\n                _9873 = _9597.base_scale;\n            }\n            else\n            {\n                _9873 = 1.0;\n            }\n            Surface param_63 = Surface(_10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232, _10233, _10234, _10235, _10236, _10237, _10238, _10239, _10240, _10241, _10242, _10243, _10244, _10245, _10246, _10247, _10248, _10249, _10250);\n            vec3 param_64 = _9534;\n            vec3 param_65 = _9471;\n            float param_66 = _9545;\n            vec3 param_67 = f0;\n            float param_68 = _9865;\n            float param_69 = _9873;\n            float param_70 = _9565;\n            float param_71 = fa_tr_blend;\n            vec3 _9897 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _9897;\n        }\n        result = lit;\n    }\n    vec3 _9904 = result;\n    vec3 _9905 = _9904 + _10231;\n    result = _9905;\n    vec3 param_72 = _9905;\n    vec3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _9914 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9921;\n    if (!_9914)\n    {\n        _9921 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9921 = _9914;\n    }\n    if (_9921)\n    {\n        vec3 _9930 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9936 = dot(_9930, fa_mesh_fs_params[9].xyz);\n        bool _9940 = fa_mesh_fs_params[9].w > 0.5;\n        float _9941;\n        if (_9940)\n        {\n            _9941 = _9936;\n        }\n        else\n        {\n            _9941 = length(_9930);\n        }\n        float _9953 = _9941 - fa_mesh_fs_params[8].x;\n        if (_9953 > 0.0)\n        {\n            float _9962 = fa_mesh_fs_params[7].w * _9953;\n            float tau = _9962 * _9962;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9978;\n                if (_9940)\n                {\n                    _9978 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9936);\n                }\n                else\n                {\n                    _9978 = fa_mesh_fs_params[0].y;\n                }\n                float _9999 = mix(_9978, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9941, 0.0, 1.0));\n                float _10003 = fa_world_pos.y - _9999;\n                float _10008 = _9999 - fa_mesh_fs_params[8].z;\n                float _10013 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10016 = _10008 <= 0.0;\n                bool _10017 = !_10016;\n                bool _10023;\n                if (_10017)\n                {\n                    _10023 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10023 = _10016;\n                }\n                float _10024;\n                if (_10023)\n                {\n                    _10024 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10024 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10008, 80.0));\n                }\n                bool _10051;\n                if (_10017)\n                {\n                    _10051 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10051 = _10016;\n                }\n                float _10052;\n                if (_10051)\n                {\n                    _10052 = fa_mesh_fs_params[8].y * _10008;\n                }\n                else\n                {\n                    _10052 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10008, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10077 = _10013 <= 0.0;\n                bool _10084;\n                if (!_10077)\n                {\n                    _10084 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10084 = _10077;\n                }\n                float _10085;\n                if (_10084)\n                {\n                    _10085 = fa_mesh_fs_params[8].y * _10013;\n                }\n                else\n                {\n                    _10085 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10013, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10112;\n                if (abs(_10003) < 0.001000000047497451305389404296875)\n                {\n                    _10112 = _10024;\n                }\n                else\n                {\n                    _10112 = (_10085 - _10052) / _10003;\n                }\n                tau += (_9953 * max(_10112, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9941 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10165 = 1.0 - fa_tr_blend;\n        result /= vec3(_10165);\n        _10226 *= _10165;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_74 = result;\n        vec3 _10182 = fa_retro_depth(param_74);\n        result = _10182;\n    }\n    fa_frag_color = vec4(result, _10226);\n}\n\n",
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
            "inst_name": "_57",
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
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_651",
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
            "inst_name": "_2383",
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
            "inst_name": "_8088",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _162 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_162 >> 16) & 255), float((_162 >> 8) & 255), float(_162 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _331 = int(fa_skin[0].y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    vec4 _340 = fa_pal_texel(param);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (gl_VertexID >= _350)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _407;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        vec4 _402 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _407 = _402.xy;\n        }\n        else\n        {\n            _407 = _402.zw;\n        }\n        int _425 = ((int(_407.x) * _350) + gl_VertexID) * _367;\n        int param_2 = _425;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _407.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _425 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _407.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _425 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _407.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _484 = tangent;\n    vec3 _486 = _484.xyz + dt;\n    tangent.x = _486.x;\n    tangent.y = _486.y;\n    tangent.z = _486.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _90 = fa_mesh_vs_params[11].x > 0.0;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        vec2 _111 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        vec2 _127 = (floor(((_112.xy / vec2(_115)) * _111) + vec2(0.5)) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _139;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _518 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _678 = _518.world_pos;\n    fa_world_pos = _678;\n    fa_world_normal = _518.world_normal;\n    fa_world_tangent = _518.world_tangent;\n    fa_vertex_color = _518.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_678, 1.0);\n    vec4 _547 = fa_retro_snap(param_6);\n    vec2 param_7 = _518.uv;\n    vec4 param_8 = _547;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _547;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_82",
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_651",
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
            "inst_name": "_2383",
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
            "inst_name": "_8088",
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _338 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _338;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _338 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _338 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _77 = fa_mesh_vs_params[11].x > 0.0;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        vec2 _98 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        vec2 _114 = (floor(((_99.xy / vec2(_102)) * _98) + vec2(0.5)) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _126;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _432 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _589 = _432.world_pos;\n    fa_world_pos = _589;\n    fa_world_normal = _432.world_normal;\n    fa_world_tangent = _432.world_tangent;\n    fa_vertex_color = _432.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_589, 1.0);\n    vec4 _461 = fa_retro_snap(param_6);\n    vec2 param_7 = _432.uv;\n    vec4 param_8 = _461;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _461;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _542 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _542;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_69",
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_651",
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
            "inst_name": "_2383",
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
            "inst_name": "_8088",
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _456 = int(fa_skin[0].y);\n    if (_456 < 0)\n    {\n        return;\n    }\n    int param = _456;\n    vec4 _465 = fa_pal_texel(param);\n    int _471 = min(int(_465.x), 64);\n    int _475 = int(_465.y);\n    int _480 = max(int(_465.z), 1);\n    int _484 = int(_465.w);\n    int _487 = _484 & 1;\n    int _488 = 1 + _487;\n    int _492 = _488 + ((_484 >> 1) & 1);\n    if (gl_VertexID >= _475)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _532;\n    for (int i = 0; i < _471; i++)\n    {\n        int param_1 = (_456 + 1) + (i >> 1);\n        vec4 _527 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _532 = _527.xy;\n        }\n        else\n        {\n            _532 = _527.zw;\n        }\n        int _550 = ((int(_532.x) * _475) + gl_VertexID) * _492;\n        int param_2 = _550;\n        int param_3 = _480;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _532.y);\n        if (shading)\n        {\n            if (_487 != 0)\n            {\n                int param_4 = _550 + 1;\n                int param_5 = _480;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _532.y);\n            }\n            if ((_484 & 2) != 0)\n            {\n                int param_6 = _550 + _488;\n                int param_7 = _480;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _532.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _609 = tangent;\n    vec3 _611 = _609.xyz + dt;\n    tangent.x = _611.x;\n    tangent.y = _611.y;\n    tangent.z = _611.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _357 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _357;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _357 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _357 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _96 = fa_mesh_vs_params[11].x > 0.0;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        vec2 _117 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        vec2 _133 = (floor(((_118.xy / vec2(_121)) * _117) + vec2(0.5)) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _145;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _815 = _643.world_pos;\n    fa_world_pos = _815;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_815, 1.0);\n    vec4 _672 = fa_retro_snap(param_6);\n    vec2 param_7 = _643.uv;\n    vec4 param_8 = _672;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _672;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _773 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _773;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_88",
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_651",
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
            "inst_name": "_2383",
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
            "inst_name": "_8088",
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
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _613 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_613, 1.0);\n    fa_world_pos = _613;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 _394 = fa_retro_snap(param_6);\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _394;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = _394;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _454 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_613 + (fa_prev_model() * _454).xyz) - (model * _454).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[59];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _284;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _284 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _284 = uv;\n    }\n    return _284;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _267 = fa_linear_to_srgb(param);\n        c = _267;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _276 = fa_srgb_to_linear(param_1);\n            c = _276;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _70;\n    if (i.front_facing)\n    {\n        _70 = i.world_normal;\n    }\n    else\n    {\n        _70 = -i.world_normal;\n    }\n    vec3 _95 = normalize(i.world_tangent.xyz - (_70 * dot(_70, i.world_tangent.xyz)));\n    vec3 _123 = normalize(((_95 * m.x) + ((cross(_70, _95) * i.world_tangent.w) * m.y)) + (_70 * m.z));\n    vec3 _126;\n    if (i.front_facing)\n    {\n        _126 = _123;\n    }\n    else\n    {\n        _126 = -_123;\n    }\n    return _126;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _329 = fa_tex_fix(param_2, param_3);\n    vec4 _1015 = base_t;\n    _1015.x = _329.x;\n    _1015.y = _329.y;\n    _1015.z = _329.z;\n    base_t = _1015;\n    vec4 _345 = (_1015 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _958 = i.world_normal;\n    vec2 _981 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _383 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_383 * 2.0) - vec3(1.0);\n        bool _390 = fa_mesh_fs_params[57].w > 0.5;\n        bool _397;\n        if (_390)\n        {\n            _397 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _397 = _390;\n        }\n        if (_397)\n        {\n            _981 = m.xy;\n        }\n        else\n        {\n            vec3 _406 = m;\n            vec2 _408 = _406.xy * fa_mesh_fs_params[6].x;\n            vec3 _1023 = _406;\n            _1023.x = _408.x;\n            _1023.y = _408.y;\n            m = _1023;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1023;\n            _958 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _439 = fa_tex_fix(param_12, param_13);\n    vec4 _1026 = mrt;\n    _1026.x = _439.x;\n    _1026.y = _439.y;\n    _1026.z = _439.z;\n    mrt = _1026;\n    vec4 _471 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _471.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _483 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _515 = fa_tex_fix(param_20, param_21);\n    float _963 = fa_mesh_fs_params[20].x;\n    float _964 = fa_mesh_fs_params[20].y;\n    float _967 = fa_mesh_fs_params[20].z;\n    float _966 = fa_mesh_fs_params[21].w;\n    float _969 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _963 *= _483.y;\n            _964 *= _483.z;\n            _966 *= _471.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _967 *= mrt.x;\n            _969 *= mrt.w;\n        }\n    }\n    return Surface(_345.xyz, _345.w, _958, clamp(fa_mesh_fs_params[5].x * _439.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _439.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_483.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _515), _963, _964, fa_mesh_fs_params[21].xyz, _966, _967, fa_mesh_fs_params[20].w, _969, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _981);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _168 = fa_dither_noise();\n        bool _171;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _171 = _168 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _171 = _168 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_171)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _829 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _829 = -_829;\n    }\n    vec2 param = fa_uv;\n    vec2 _675 = fa_retro_uv(param);\n    vec3 _685 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing);\n    Surface _690 = fa_standard_surface(param_1);\n    vec3 _853 = _690.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing);\n    Surface param_3 = _690;\n    surface(param_2, param_3);\n    _853 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _700 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _706 = normalize(_853);\n    vec3 _721 = normalize(vec3(dot(fa_pre_r0, _706), dot(fa_pre_r1, _706), dot(fa_pre_r2, _706)));\n    float _733 = _721.z;\n    vec2 e = _721.xy / vec2((abs(_721.x) + abs(_721.y)) + abs(_733));\n    if (_733 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _776 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _783;\n    if (_776)\n    {\n        _783 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _783 = _776;\n    }\n    if (_783)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_75",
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _357 = int(fa_skin[0].y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    vec4 _366 = fa_pal_texel(param);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (gl_VertexID >= _376)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _433;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        vec4 _428 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _433 = _428.xy;\n        }\n        else\n        {\n            _433 = _428.zw;\n        }\n        int _451 = ((int(_433.x) * _376) + gl_VertexID) * _393;\n        int param_2 = _451;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _433.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _451 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _433.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _451 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _433.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _510 = tangent;\n    vec3 _512 = _510.xyz + dt;\n    tangent.x = _512.x;\n    tangent.y = _512.y;\n    tangent.z = _512.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _539 = fa_pal_texel(param);\n    int _544 = min(int(_539.x), 64);\n    int _548 = int(_539.y);\n    int _553 = max(int(_539.z), 1);\n    int _557 = int(_539.w);\n    int _565 = (1 + (_557 & 1)) + ((_557 >> 1) & 1);\n    if (gl_VertexID >= _548)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _596;\n    for (int i = 0; i < _544; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _591 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _596 = _591.xy;\n        }\n        else\n        {\n            _596 = _591.zw;\n        }\n        int param_2 = ((int(_596.x) * _548) + gl_VertexID) * _565;\n        int param_3 = _553;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _596.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _632 = int(fa_skin[0].z);\n    if (_632 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _632;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _742;\n    if (has_prev)\n    {\n        _742 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _742 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _757 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1020 = _757.world_pos;\n    mat4 _761 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _768 = vec4(_1020, 1.0);\n    fa_world_pos = _1020;\n    fa_world_normal = _757.world_normal;\n    fa_world_tangent = _757.world_tangent;\n    fa_vertex_color = _757.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _768;\n    vec4 _789 = fa_retro_snap(param_6);\n    vec2 param_7 = _757.uv;\n    vec4 param_8 = _789;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_761 * _768).z;\n    fa_pre_r0 = vec3(_761[0].x, _761[1].x, _761[2].x);\n    fa_pre_r1 = vec3(_761[0].y, _761[1].y, _761[2].y);\n    fa_pre_r2 = vec3(_761[0].z, _761[1].z, _761[2].z);\n    gl_Position = _789;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_742)\n    {\n        vec4 _848 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _768).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1020 + (fa_prev_model() * _848).xyz) - (model * _848).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_105",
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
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
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _366 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _366;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _366 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _366 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _486 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _486;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _486 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _486 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _805 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _805;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _628;\n    if (has_prev)\n    {\n        _628 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _628 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _915 = _643.world_pos;\n    mat4 _647 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _654 = vec4(_915, 1.0);\n    fa_world_pos = _915;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _654;\n    vec4 _675 = fa_retro_snap(param_6);\n    vec2 param_7 = _643.uv;\n    vec4 param_8 = _675;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_647 * _654).z;\n    fa_pre_r0 = vec3(_647[0].x, _647[1].x, _647[2].x);\n    fa_pre_r1 = vec3(_647[0].y, _647[1].y, _647[2].y);\n    fa_pre_r2 = vec3(_647[0].z, _647[1].z, _647[2].z);\n    gl_Position = _675;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_628)\n    {\n        vec4 _735 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _654).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_915 + (fa_prev_model() * _735).xyz) - (model * _735).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _865 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _865;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_95",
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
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
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _609 = int(fa_skin[0].y);\n    if (_609 < 0)\n    {\n        return;\n    }\n    int param = _609;\n    vec4 _618 = fa_pal_texel(param);\n    int _624 = min(int(_618.x), 64);\n    int _628 = int(_618.y);\n    int _633 = max(int(_618.z), 1);\n    int _637 = int(_618.w);\n    int _640 = _637 & 1;\n    int _641 = 1 + _640;\n    int _645 = _641 + ((_637 >> 1) & 1);\n    if (gl_VertexID >= _628)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _685;\n    for (int i = 0; i < _624; i++)\n    {\n        int param_1 = (_609 + 1) + (i >> 1);\n        vec4 _680 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _685 = _680.xy;\n        }\n        else\n        {\n            _685 = _680.zw;\n        }\n        int _703 = ((int(_685.x) * _628) + gl_VertexID) * _645;\n        int param_2 = _703;\n        int param_3 = _633;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _685.y);\n        if (shading)\n        {\n            if (_640 != 0)\n            {\n                int param_4 = _703 + 1;\n                int param_5 = _633;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _685.y);\n            }\n            if ((_637 & 2) != 0)\n            {\n                int param_6 = _703 + _641;\n                int param_7 = _633;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _685.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _762 = tangent;\n    vec3 _764 = _762.xyz + dt;\n    tangent.x = _764.x;\n    tangent.y = _764.y;\n    tangent.z = _764.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _390 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _390;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _390 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _390 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _254 = cross(model[1].xyz, model[2].xyz);\n    float _258 = (dot(model[0].xyz, _254) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_254 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _258, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _258), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _126 = fa_mesh_vs_params[11].x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        vec2 _147 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        vec2 _163 = (floor(((_148.xy / vec2(_151)) * _147) + vec2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _175;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _510 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _510;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _510 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _510 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _791 = fa_pal_texel(param);\n    int _796 = min(int(_791.x), 64);\n    int _800 = int(_791.y);\n    int _805 = max(int(_791.z), 1);\n    int _809 = int(_791.w);\n    int _817 = (1 + (_809 & 1)) + ((_809 >> 1) & 1);\n    if (gl_VertexID >= _800)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _848;\n    for (int i = 0; i < _796; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _843 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _848 = _843.xy;\n        }\n        else\n        {\n            _848 = _843.zw;\n        }\n        int param_2 = ((int(_848.x) * _800) + gl_VertexID) * _817;\n        int param_3 = _805;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _848.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _884 = int(fa_skin[0].z);\n    if (_884 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _884;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1165 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1165) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _989;\n    if (has_prev)\n    {\n        _989 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _989 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1004 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1293 = _1004.world_pos;\n    mat4 _1008 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1015 = vec4(_1293, 1.0);\n    fa_world_pos = _1293;\n    fa_world_normal = _1004.world_normal;\n    fa_world_tangent = _1004.world_tangent;\n    fa_vertex_color = _1004.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1015;\n    vec4 _1036 = fa_retro_snap(param_6);\n    vec2 param_7 = _1004.uv;\n    vec4 param_8 = _1036;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1008 * _1015).z;\n    fa_pre_r0 = vec3(_1008[0].x, _1008[1].x, _1008[2].x);\n    fa_pre_r1 = vec3(_1008[0].y, _1008[1].y, _1008[2].y);\n    fa_pre_r2 = vec3(_1008[0].z, _1008[1].z, _1008[2].z);\n    gl_Position = _1036;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_989)\n    {\n        vec4 _1095 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1015).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1293 + (fa_prev_model() * _1095).xyz) - (model * _1095).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1247 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1247;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_119",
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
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
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _313 = _264.world_pos;\n    fa_world_pos = _313;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_313, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[59];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _191 = fa_linear_to_srgb(param);\n        c = _191;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _200 = fa_srgb_to_linear(param_1);\n            c = _200;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _242 = fa_tex_fix(param_2, param_3);\n    vec4 _817 = base_t;\n    _817.x = _242.x;\n    _817.y = _242.y;\n    _817.z = _242.z;\n    base_t = _817;\n    vec4 _258 = (_817 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _766 = i.world_normal;\n    vec2 _789 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _297 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_297 * 2.0) - vec3(1.0);\n        bool _304 = fa_mesh_fs_params[57].w > 0.5;\n        bool _311;\n        if (_304)\n        {\n            _311 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _311 = _304;\n        }\n        if (_311)\n        {\n            _789 = m.xy;\n        }\n        else\n        {\n            vec3 _320 = m;\n            vec2 _322 = _320.xy * fa_mesh_fs_params[6].x;\n            vec3 _825 = _320;\n            _825.x = _322.x;\n            _825.y = _322.y;\n            m = _825;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _825;\n            _766 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _353 = fa_tex_fix(param_12, param_13);\n    vec4 _828 = mrt;\n    _828.x = _353.x;\n    _828.y = _353.y;\n    _828.z = _353.z;\n    mrt = _828;\n    vec4 _385 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _385.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _397 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _429 = fa_tex_fix(param_20, param_21);\n    float _771 = fa_mesh_fs_params[20].x;\n    float _772 = fa_mesh_fs_params[20].y;\n    float _775 = fa_mesh_fs_params[20].z;\n    float _774 = fa_mesh_fs_params[21].w;\n    float _777 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _771 *= _397.y;\n            _772 *= _397.z;\n            _774 *= _385.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _775 *= mrt.x;\n            _777 *= mrt.w;\n        }\n    }\n    return Surface(_258.xyz, _258.w, _766, clamp(fa_mesh_fs_params[5].x * _353.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _353.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_397.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _429), _771, _772, fa_mesh_fs_params[21].xyz, _774, _775, fa_mesh_fs_params[20].w, _777, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _789);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _637 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _637 = -_637;\n    }\n    vec3 _598 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _637, fa_world_tangent, fa_uv, fa_vertex_color, _598, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _637, fa_world_tangent, fa_uv, fa_vertex_color, _598, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_162",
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
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _74 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_74 >> 16) & 255), float((_74 >> 8) & 255), float(_74 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _254 = int(fa_skin[0].y);\n    if (_254 < 0)\n    {\n        return;\n    }\n    int param = _254;\n    vec4 _263 = fa_pal_texel(param);\n    int _269 = min(int(_263.x), 64);\n    int _273 = int(_263.y);\n    int _278 = max(int(_263.z), 1);\n    int _282 = int(_263.w);\n    int _285 = _282 & 1;\n    int _286 = 1 + _285;\n    int _290 = _286 + ((_282 >> 1) & 1);\n    if (gl_VertexID >= _273)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _330;\n    for (int i = 0; i < _269; i++)\n    {\n        int param_1 = (_254 + 1) + (i >> 1);\n        vec4 _325 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _330 = _325.xy;\n        }\n        else\n        {\n            _330 = _325.zw;\n        }\n        int _348 = ((int(_330.x) * _273) + gl_VertexID) * _290;\n        int param_2 = _348;\n        int param_3 = _278;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _330.y);\n        if (shading)\n        {\n            if (_285 != 0)\n            {\n                int param_4 = _348 + 1;\n                int param_5 = _278;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _330.y);\n            }\n            if ((_282 & 2) != 0)\n            {\n                int param_6 = _348 + _286;\n                int param_7 = _278;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _330.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _407 = tangent;\n    vec3 _409 = _407.xyz + dt;\n    tangent.x = _409.x;\n    tangent.y = _409.y;\n    tangent.z = _409.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _521 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _566 = _521.world_pos;\n    fa_world_pos = _566;\n    fa_world_normal = _521.world_normal;\n    fa_world_tangent = _521.world_tangent;\n    fa_uv = _521.uv;\n    fa_vertex_color = _521.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_566, 1.0);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_185",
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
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
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _261 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _261;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _261 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _261 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _61 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_61 >> 16) & 255), float((_61 >> 8) & 255), float(_61 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _111 = cross(model[1].xyz, model[2].xyz);\n    float _116 = (dot(model[0].xyz, _111) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_111 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _116, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _116), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _408 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _408;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _431 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _476 = _431.world_pos;\n    fa_world_pos = _476;\n    fa_world_normal = _431.world_normal;\n    fa_world_tangent = _431.world_tangent;\n    fa_uv = _431.uv;\n    fa_vertex_color = _431.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_476, 1.0);\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_172",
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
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
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[13];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _280 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _280;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _280 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _280 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _80 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_80 >> 16) & 255), float((_80 >> 8) & 255), float(_80 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _379 = int(fa_skin[0].y);\n    if (_379 < 0)\n    {\n        return;\n    }\n    int param = _379;\n    vec4 _388 = fa_pal_texel(param);\n    int _394 = min(int(_388.x), 64);\n    int _398 = int(_388.y);\n    int _403 = max(int(_388.z), 1);\n    int _407 = int(_388.w);\n    int _410 = _407 & 1;\n    int _411 = 1 + _410;\n    int _415 = _411 + ((_407 >> 1) & 1);\n    if (gl_VertexID >= _398)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _455;\n    for (int i = 0; i < _394; i++)\n    {\n        int param_1 = (_379 + 1) + (i >> 1);\n        vec4 _450 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _455 = _450.xy;\n        }\n        else\n        {\n            _455 = _450.zw;\n        }\n        int _473 = ((int(_455.x) * _398) + gl_VertexID) * _415;\n        int param_2 = _473;\n        int param_3 = _403;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _455.y);\n        if (shading)\n        {\n            if (_410 != 0)\n            {\n                int param_4 = _473 + 1;\n                int param_5 = _403;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _455.y);\n            }\n            if ((_407 & 2) != 0)\n            {\n                int param_6 = _473 + _411;\n                int param_7 = _403;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _455.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _532 = tangent;\n    vec3 _534 = _532.xyz + dt;\n    tangent.x = _534.x;\n    tangent.y = _534.y;\n    tangent.z = _534.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _130 = cross(model[1].xyz, model[2].xyz);\n    float _135 = (dot(model[0].xyz, _130) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_130 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _135, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _135), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _619 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _619;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData _658 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vec3 _703 = _658.world_pos;\n    fa_world_pos = _703;\n    fa_world_normal = _658.world_normal;\n    fa_world_tangent = _658.world_tangent;\n    fa_uv = _658.uv;\n    fa_vertex_color = _658.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_703, 1.0);\n}\n\n",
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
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
      },
      "fsFrom": "shadow"
    }
  }
}
