{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6377[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7657;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _7657 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7657 = uv;\n    }\n    return _7657;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1662 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1669;\n    if (!_1662)\n    {\n        _1669 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1669 = _1662;\n    }\n    bool _1677;\n    if (!_1669)\n    {\n        _1677 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1677 = _1669;\n    }\n    bool _1684;\n    if (!_1677)\n    {\n        _1684 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1684 = _1677;\n    }\n    bool _1691;\n    if (!_1684)\n    {\n        _1691 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1691 = _1684;\n    }\n    if (_1691)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1701 = vec4(world_pos, 1.0);\n    float _1707 = dot(fa_mesh_fs_params[16], _1701);\n    if (!(_1707 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1729 = vec2(dot(fa_mesh_fs_params[14], _1701), dot(fa_mesh_fs_params[15], _1701)) / vec2(_1707);\n    int _1733 = int(fa_mesh_fs_params[18].x);\n    int _1737 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1737) + clamp(int(floor(((_1729.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1737 - 1)) * _1733)) + clamp(int(floor(((_1729.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1733 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1813 = fa_cluster_texel(param);\n    return ivec2(int(_1813.x), int(_1813.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7360 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7363 = fwidth(_7360);\n    bool _7366 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7373;\n    if (!_7366)\n    {\n        _7373 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7373 = _7366;\n    }\n    if (_7373)\n    {\n        fa_rt_slope = min(1.5 * _7363, 0.100000001490116119384765625 * _7360);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7388 = fa_cluster_lookup(param);\n    fa_cl_slot = _7388.x;\n    fa_cl_local = _7388.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7641 = fa_linear_to_srgb(param);\n        c = _7641;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7649 = fa_srgb_to_linear(param_1);\n            c = _7649;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _521;\n    if (i.front_facing)\n    {\n        _521 = i.world_normal;\n    }\n    else\n    {\n        _521 = -i.world_normal;\n    }\n    vec3 _545 = normalize(i.world_tangent.xyz - (_521 * dot(_521, i.world_tangent.xyz)));\n    vec3 _572 = normalize(((_545 * m.x) + ((cross(_521, _545) * i.world_tangent.w) * m.y)) + (_521 * m.z));\n    vec3 _575;\n    if (i.front_facing)\n    {\n        _575 = _572;\n    }\n    else\n    {\n        _575 = -_572;\n    }\n    return _575;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7803 = fa_tex_fix(param_2, param_3);\n    vec4 _11876 = base_t;\n    _11876.x = _7803.x;\n    _11876.y = _7803.y;\n    _11876.z = _7803.z;\n    base_t = _11876;\n    vec4 _7817 = (_11876 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11584 = i.world_normal;\n    vec2 _11607 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7852 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_7852 * 2.0) - vec3(1.0);\n        bool _7859 = fa_mesh_fs_params[57].w > 0.5;\n        bool _7866;\n        if (_7859)\n        {\n            _7866 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _7866 = _7859;\n        }\n        if (_7866)\n        {\n            _11607 = m.xy;\n        }\n        else\n        {\n            vec3 _7875 = m;\n            vec2 _7877 = _7875.xy * fa_mesh_fs_params[6].x;\n            vec3 _11884 = _7875;\n            _11884.x = _7877.x;\n            _11884.y = _7877.y;\n            m = _11884;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11884;\n            _11584 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _7907 = fa_tex_fix(param_12, param_13);\n    vec4 _11887 = mrt;\n    _11887.x = _7907.x;\n    _11887.y = _7907.y;\n    _11887.z = _7907.z;\n    mrt = _11887;\n    vec4 _7937 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _7937.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _7948 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _7980 = fa_tex_fix(param_20, param_21);\n    float _11589 = fa_mesh_fs_params[20].x;\n    float _11590 = fa_mesh_fs_params[20].y;\n    float _11593 = fa_mesh_fs_params[20].z;\n    float _11592 = fa_mesh_fs_params[21].w;\n    float _11595 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11589 *= _7948.y;\n            _11590 *= _7948.z;\n            _11592 *= _7937.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11593 *= mrt.x;\n            _11595 *= mrt.w;\n        }\n    }\n    return Surface(_7817.xyz, _7817.w, _11584, clamp(fa_mesh_fs_params[5].x * _7907.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7907.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7948.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7980), _11589, _11590, fa_mesh_fs_params[21].xyz, _11592, _11593, fa_mesh_fs_params[20].w, _11595, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11607);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1893 = rect.zw - rect.xy;\n    vec2 _1897 = _1893 * atlas;\n    vec2 _1901 = ddx * _1897;\n    vec2 _1905 = ddy * _1897;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1893), clamp(0.5 * log2(max(max(dot(_1901, _1901), dot(_1905, _1905)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1938 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1945;\n    if (!_1938)\n    {\n        _1945 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1945 = _1938;\n    }\n    if (_1945)\n    {\n        return;\n    }\n    vec3 _1951 = dFdx(world_pos);\n    vec3 _1954 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1958 = fa_cluster_texel(param);\n    int _1962 = int(_1958.w);\n    if (_1962 < 1)\n    {\n        return;\n    }\n    int _1972 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1972;\n    vec4 _1976 = fa_light_texel(param_1);\n    vec2 _1979 = _1976.yz;\n    int _1983 = int(_1976.w);\n    int param_2 = _1972 + 1;\n    vec4 _1988 = fa_light_texel(param_2);\n    float _1989 = _1988.x;\n    int _1995 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1999 = int(_1958.z);\n    vec3 _2264;\n    for (int k = 0; k < _1962; k++)\n    {\n        int _2012 = _1999 + k;\n        int param_3 = _1983 + (_2012 >> 2);\n        int _2029 = (_1972 + 2) + (int(fa_light_texel(param_3)[_2012 & 3]) * 7);\n        int param_4 = _2029 + 6;\n        vec4 _2034 = fa_light_texel(param_4);\n        if (((int(_2034.w + 0.5) >> _1995) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2029;\n        vec4 _2049 = fa_light_texel(param_5);\n        int param_6 = _2029 + 1;\n        vec4 _2054 = fa_light_texel(param_6);\n        int param_7 = _2029 + 2;\n        vec4 _2059 = fa_light_texel(param_7);\n        vec3 _2062 = _2049.xyz;\n        float _2067 = dot(_2062, world_pos) + _2049.w;\n        vec3 _2069 = _2054.xyz;\n        float _2074 = dot(_2069, world_pos) + _2054.w;\n        vec3 _2076 = _2059.xyz;\n        float _2081 = dot(_2076, world_pos) + _2059.w;\n        bool _2086 = abs(_2067) > 0.5;\n        bool _2094;\n        if (!_2086)\n        {\n            _2094 = abs(_2074) > 0.5;\n        }\n        else\n        {\n            _2094 = _2086;\n        }\n        bool _2102;\n        if (!_2094)\n        {\n            _2102 = abs(_2081) > 0.5;\n        }\n        else\n        {\n            _2102 = _2094;\n        }\n        if (_2102)\n        {\n            continue;\n        }\n        float _2117 = clamp(dot(geo_normal, normalize(_2076)) * _2034.z, 0.0, 1.0);\n        if (_2117 <= 0.0)\n        {\n            continue;\n        }\n        float _2137 = (clamp((0.5 - abs(_2081)) * 10.0, 0.0, 1.0) * _2117) * _2034.x;\n        vec2 _2145 = vec2(_2067 + 0.5, 0.5 - _2074);\n        vec2 _2155 = vec2(dot(_2062, _1951), dot(_2069, _1951));\n        vec2 _2165 = vec2(dot(_2062, _1954), dot(_2069, _1954));\n        int param_8 = _2029 + 5;\n        vec4 _2170 = fa_light_texel(param_8);\n        int param_9 = _2029 + 3;\n        vec4 _2175 = fa_light_texel(param_9);\n        int param_10 = _2029 + 4;\n        vec4 _2180 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2170.xyz;\n        bool _2190 = _2175.z > _2175.x;\n        if (_2190)\n        {\n            vec4 param_11 = _2175;\n            vec2 param_12 = _2145;\n            vec2 param_13 = _1979;\n            vec2 param_14 = _2155;\n            vec2 param_15 = _2165;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1989 > 0.5) && (_1989 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2216 = fa_dc_to_linear(param_16);\n                vec4 _11685 = tx;\n                _11685.x = _2216.x;\n                _11685.y = _2216.y;\n                _11685.z = _2216.z;\n                tx = _11685;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2137 * tex_a) * _2170.w, 0.0, 1.0)));\n        if (_2180.z > _2180.x)\n        {\n            vec4 param_17 = _2180;\n            vec2 param_18 = _2145;\n            vec2 param_19 = _1979;\n            vec2 param_20 = _2155;\n            vec2 param_21 = _2165;\n            vec4 _2260 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1989 > 1.5)\n            {\n                vec3 param_22 = _2260.xyz;\n                vec3 _2270 = fa_dc_to_srgb(param_22);\n                _2264 = _2270;\n            }\n            else\n            {\n                _2264 = _2260.xyz;\n            }\n            vec3 _2279 = (_2264 * 2.0) - vec3(1.0);\n            vec2 _2284 = _2279.xy * _2034.y;\n            vec3 _2306 = (normalize(_2062) * _2284.x) + (normalize(_2069) * _2284.y);\n            vec3 _2309 = normalize(normal);\n            normal = normalize(mix(_2309, normalize((_2309 * max(_2279.z, 0.0500000007450580596923828125)) + (_2306 - (_2309 * dot(_2309, _2306)))), vec3(clamp(_2137 * (_2190 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8311 = ix < org.x;\n    bool _8320;\n    if (!_8311)\n    {\n        _8320 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8320 = _8311;\n    }\n    bool _8328;\n    if (!_8320)\n    {\n        _8328 = iz < org.y;\n    }\n    else\n    {\n        _8328 = _8320;\n    }\n    bool _8337;\n    if (!_8328)\n    {\n        _8337 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8337 = _8328;\n    }\n    if (_8337)\n    {\n        return 0.0;\n    }\n    int _8347 = ((ix & 31) * 32) + (iz & 31);\n    int _8352 = base + (_8347 >> 2);\n    vec4 _8363 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8352 & 1023, _8352 >> 10), 0);\n    int _8366 = _8347 & 3;\n    float _8370;\n    if (_8366 == 0)\n    {\n        _8370 = _8363.x;\n    }\n    else\n    {\n        float _8378;\n        if (_8366 == 1)\n        {\n            _8378 = _8363.y;\n        }\n        else\n        {\n            float _8386;\n            if (_8366 == 2)\n            {\n                _8386 = _8363.z;\n            }\n            else\n            {\n                _8386 = _8363.w;\n            }\n            _8378 = _8386;\n        }\n        _8370 = _8378;\n    }\n    return float(y < (_8370 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8416 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8421 = _8416.xz - vec2(0.5);\n    vec2 _8424 = floor(_8421);\n    vec2 _8428 = _8421 - _8424;\n    int _8432 = int(_8424.x);\n    int _8436 = int(_8424.y);\n    int _8440 = int(fa_mesh_fs_params[62].x);\n    ivec2 _8448 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _8432;\n    int param_1 = _8436;\n    float _8456 = _8416.y;\n    float param_2 = _8456;\n    int param_3 = _8440;\n    ivec2 param_4 = _8448;\n    int _8464 = _8432 + 1;\n    int param_5 = _8464;\n    int param_6 = _8436;\n    float param_7 = _8456;\n    int param_8 = _8440;\n    ivec2 param_9 = _8448;\n    int _8478 = _8436 + 1;\n    int param_10 = _8432;\n    int param_11 = _8478;\n    float param_12 = _8456;\n    int param_13 = _8440;\n    ivec2 param_14 = _8448;\n    int param_15 = _8464;\n    int param_16 = _8478;\n    float param_17 = _8456;\n    int param_18 = _8440;\n    ivec2 param_19 = _8448;\n    float _8508 = _8428.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8508), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8508), _8428.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8098 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8108 = _8098 + vec3(dot(_8098, _8098.yzx + vec3(33.3300018310546875)));\n    return fract((_8108.x + _8108.y) * _8108.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8122 = floor(p);\n    vec2 _8125 = fract(p);\n    vec2 _8133 = (_8125 * _8125) * (vec2(3.0) - (_8125 * 2.0));\n    vec2 _8138 = mod(_8122, vec2(period));\n    vec2 _8145 = mod(_8122 + vec2(1.0), vec2(period));\n    vec2 param = _8138;\n    vec2 param_1 = vec2(_8145.x, _8138.y);\n    float _8157 = _8133.x;\n    vec2 param_2 = vec2(_8138.x, _8145.y);\n    vec2 param_3 = _8145;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8157), mix(fa_hash21(param_2), fa_hash21(param_3), _8157), _8133.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8200 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8200 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8208 = xz * 3.0;\n    vec2 _8214 = mod(floor(_8208), vec2(3840.0));\n    vec2 param = _8214 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8232 = fract(_8208) - vec2(0.5);\n    vec2 param_1 = _8214 + vec2(3.0);\n    vec2 param_2 = _8214 + vec2(29.0);\n    vec2 _8250 = _8232 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8214 + vec2(17.0);\n    float _8262 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8265 = length(_8250);\n    float _8270 = _8265 - (_8262 * 0.3499999940395355224609375);\n    return (_8250 / vec2(max(_8265, 9.9999997473787516355514526367188e-05))) * ((sin(_8270 * 70.0) * (((1.0 - _8262) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8270)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8232.x), abs(_8232.y))))) * _8200);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8524 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _8524;\n    float _8528 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _8528;\n    float _8532 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _8532;\n    if (((_8524 <= 0.0) && (_8528 <= 0.0)) && (_8532 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8550 = 1.0 - fa_shelter(param);\n    float _8552 = wet;\n    float _8553 = _8552 * _8550;\n    wet = _8553;\n    float _8555 = snow;\n    float _8556 = _8555 * _8550;\n    snow = _8556;\n    float _8558 = pud;\n    float _8559 = _8558 * _8550;\n    pud = _8559;\n    if (((_8553 <= 0.0) && (_8556 <= 0.0)) && (_8559 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8574 = s.normal;\n    float _8578 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8574).y);\n    float _8581 = s.metallic;\n    float _8583 = 1.0 - clamp(_8581, 0.0, 1.0);\n    float _8587 = 1.0 - _8578;\n    float _8588 = wet * _8587;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8588) * _8583));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8588);\n    float _8611 = (0.300000011920928955078125 * _8588) * _8583;\n    if (_8611 > s.clearcoat)\n    {\n        s.clearcoat = _8611;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8624;\n    if (pud > 0.0)\n    {\n        _8624 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8624 = 0.0;\n    }\n    if (_8624 > 0.0)\n    {\n        vec2 _8642 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8642 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8642 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8676 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8624) * _8587;\n        if (_8676 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8676));\n            float _8691 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_8691 > 0.0)\n            {\n                vec2 param_5 = _8642;\n                float param_6 = _8691;\n                float param_7 = fa_footprint;\n                vec2 _8703 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8703.x, 0.0, _8703.y) * _8676);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8676));\n            s.metallic *= (1.0 - _8676);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8676);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8676);\n            s.clearcoat = max(s.clearcoat, _8676);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8578 * 0.949999988079071044921875));\n    s.metallic *= _8587;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8578);\n    s.clearcoat *= _8587;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9407 = float(3 << rootLevel);\n    float span = _9407;\n    vec3 _9413 = floor(rel / vec3(_9407));\n    bool _9416 = any(lessThan(_9413, vec3(0.0)));\n    bool _9424;\n    if (!_9416)\n    {\n        _9424 = any(greaterThanEqual(_9413, dims));\n    }\n    else\n    {\n        _9424 = _9416;\n    }\n    if (_9424)\n    {\n        return 0;\n    }\n    int _9444 = int((_9413.x + (dims.x * (_9413.y + (dims.y * _9413.z)))) + 0.5);\n    int param = base + (_9444 / 4);\n    int code = int(fa_light_texel(param)[_9444 & 3]);\n    vec3 org = _9413 * span;\n    int _9462 = rootLevel + 2;\n    for (int k = 0; (k < _9462) && (code > 0); k++)\n    {\n        float _9475 = span;\n        float _9476 = _9475 * 0.5;\n        span = _9476;\n        vec3 _9478 = org;\n        vec3 _9483 = step(_9478 + vec3(_9476), rel);\n        org = _9478 + (_9483 * _9476);\n        int _9501 = int(((_9483.x + (2.0 * _9483.y)) + (4.0 * _9483.z)) + 0.5);\n        int param_1 = (base + code) + (_9501 / 4);\n        code = int(fa_light_texel(param_1)[_9501 & 3]);\n    }\n    int _9518;\n    if (code < 0)\n    {\n        _9518 = -code;\n    }\n    else\n    {\n        _9518 = 0;\n    }\n    return _9518;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5482 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5485 = _5482.x;\n    float _5487 = _5482.z;\n    vec2 e = vec2(_5485, _5487);\n    if (_5482.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5487)) * ((_5485 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5485)) * ((_5487 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9533 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9541 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9549 = fa_light_texel(param_2);\n    float _9553 = max(_9533.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9561 = (fa_world_pos - _9533.xyz) / vec3(_9553);\n    int _9568 = region + int(_9549.x + 0.5);\n    int param_3 = _9568;\n    vec3 param_4 = _9561;\n    vec3 param_5 = _9541.xyz;\n    int param_6 = int(_9541.w + 0.5);\n    int _9582 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9582 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9596 = _9561 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9600 = _9568 + _9582;\n    int param_7 = _9600;\n    vec4 _9602 = fa_light_texel(param_7);\n    bool _9606 = _9602.x < 0.0;\n    int _9609;\n    if (_9606)\n    {\n        _9609 = min(int(_9602.y + 0.5), 8);\n    }\n    else\n    {\n        _9609 = 1;\n    }\n    float _9623 = 0.3257350027561187744140625 * n.y;\n    float _9627 = 0.3257350027561187744140625 * n.z;\n    float _9631 = 0.3257350027561187744140625 * n.x;\n    float _9638 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9645 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9654 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9661 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9674 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9684 = 8 + int(_9549.w);\n    int _9696;\n    float _9830;\n    float _9843;\n    float _9857;\n    for (int i = 0; i < _9609; i++)\n    {\n        if (_9606)\n        {\n            int param_8 = (_9600 + 1) + (i / 4);\n            _9696 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9696 = _9582;\n        }\n        int _9718 = _9568 + _9696;\n        int param_9 = _9718;\n        vec4 _9720 = fa_light_texel(param_9);\n        int _9725 = int(_9720.x + 0.5);\n        float _9729 = float(1 << _9725);\n        vec3 spot = _9561;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9606)\n        {\n            vec3 _9738 = spot;\n            vec3 _9740 = _9720.yzw;\n            vec3 _9747 = clamp(_9738, _9740, _9740 + vec3(3.0 * _9729));\n            float _9754 = 1.0 - (length(_9738 - _9747) / _9729);\n            within = _9754;\n            spot = _9747;\n            if (!(_9754 > 0.0))\n            {\n                continue;\n            }\n            float _9764 = 1.0 - within;\n            pull = within / max(_9764 * _9764, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9553 * _9729;\n            info.x = float(_9725);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9787 = _9720.yzw;\n        vec3 _9791 = (spot - _9787) / vec3(_9729);\n        vec3 _9794 = floor(_9791);\n        vec3 _9795 = clamp(_9794, vec3(0.0), vec3(2.0));\n        vec3 _9800 = clamp(_9791 - _9795, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        for (int k = 0; k < _9684; k++)\n        {\n            float _9816 = float(k & 1);\n            float _9820 = float((k >> 1) & 1);\n            float _9824 = float((k >> 2) & 1);\n            if (_9816 > 0.5)\n            {\n                _9830 = _9800.x;\n            }\n            else\n            {\n                _9830 = 1.0 - _9800.x;\n            }\n            if (_9820 > 0.5)\n            {\n                _9843 = _9800.y;\n            }\n            else\n            {\n                _9843 = 1.0 - _9800.y;\n            }\n            if (_9824 > 0.5)\n            {\n                _9857 = _9800.z;\n            }\n            else\n            {\n                _9857 = 1.0 - _9800.z;\n            }\n            float w = (_9830 * _9843) * _9857;\n            vec3 _9871 = _9795 + vec3(_9816, _9820, _9824);\n            int _9884 = int(((_9871.x + (4.0 * _9871.y)) + (16.0 * _9871.z)) + 0.5);\n            int param_10 = (_9718 + 1) + (_9884 / 4);\n            int _9898 = int(fa_light_texel(param_10)[_9884 & 3]);\n            if (_9898 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9898 < 0))\n            {\n                continue;\n            }\n            vec2 _9925 = vec2(float(_9898 % 102) * 10.0, 1024.0 + (float(_9898 / 102) * 11.0));\n            vec2 param_11 = _9925 + vec2(9.5, 10.5);\n            vec3 _9944 = ((_9596 - (_9787 + (_9871 * _9729))) * _9553) - fa_gi_fetch(param_11).xyz;\n            float _9947 = length(_9944);\n            if (_9947 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9956 = _9944 / vec3(_9947);\n                float _9963 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9956, n)) * 0.5);\n                w *= (_9963 * _9963);\n                vec3 param_12 = _9956;\n                vec2 param_13 = (_9925 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                vec4 _9980 = fa_gi_fetch(param_13);\n                float _9987 = min(_9947 / _9549.y, 1.0);\n                float _9990 = _9980.x;\n                if (_9987 > _9990)\n                {\n                    float _10003 = max(_9980.y - (_9990 * _9990), 0.0);\n                    float _10008 = _9987 - _9990;\n                    float _10017 = _10003 / max(_10003 + (_10008 * _10008), 9.9999999600419720025001879548654e-13);\n                    w *= ((_10017 * _10017) * _10017);\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9925 + vec2(0.5, 10.5);\n            vec2 param_15 = _9925 + vec2(1.5, 10.5);\n            vec2 param_16 = _9925 + vec2(2.5, 10.5);\n            vec2 param_17 = _9925 + vec2(3.5, 10.5);\n            vec2 param_18 = _9925 + vec2(4.5, 10.5);\n            vec2 param_19 = _9925 + vec2(5.5, 10.5);\n            vec2 param_20 = _9925 + vec2(6.5, 10.5);\n            vec2 param_21 = _9925 + vec2(7.5, 10.5);\n            vec2 param_22 = _9925 + vec2(8.5, 10.5);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_15).xyz * _9623)) + (fa_gi_fetch(param_16).xyz * _9627)) + (fa_gi_fetch(param_17).xyz * _9631)) + (fa_gi_fetch(param_18).xyz * _9638)) + (fa_gi_fetch(param_19).xyz * _9645)) + (fa_gi_fetch(param_20).xyz * _9654)) + (fa_gi_fetch(param_21).xyz * _9661)) + (fa_gi_fetch(param_22).xyz * _9674)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10125 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10125 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10125 / total));\n        weights += _10125;\n        if ((!_9606) || (_10125 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9794, vec3(1.0)), 2.0);\n        }\n        if (_9606 && (_10125 > strongest))\n        {\n            strongest = _10125;\n            spacing = _9553 * _9729;\n            info.x = float(_9725);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9549.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _10203 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _10208 = int(fa_mesh_fs_params[53].z + 0.5);\n    int used = 0;\n    float param_4;\n    vec3 param_5;\n    float spacings[8];\n    vec4 found[8];\n    for (int i = 0; (i < _10208) && (i < 8); i++)\n    {\n        int param = _10203;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10235 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_10235.w > 0.0))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _10275 = j - 1;\n            found[j] = found[_10275];\n            spacings[j] = spacings[_10275];\n            at = _10275;\n        }\n        found[at] = _10235;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0;\n    vec3 acc = vec3(0.0);\n    for (int k = 0; k < used; k++)\n    {\n        float _10320 = left * found[k].w;\n        bool _10323 = !(left > 0.001000000047497451305389404296875);\n        bool _10330;\n        if (!_10323)\n        {\n            _10330 = !(_10320 > 0.0);\n        }\n        else\n        {\n            _10330 = _10323;\n        }\n        if (_10330)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _10320);\n        left -= _10320;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0 - left;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5462 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5462;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6114 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6119 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6114 > 0.0005000000237487256526947021484375)\n    {\n        if (_6119)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6114;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6114;\n        }\n    }\n    bool _6169 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6169)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6200 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6200)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6119 || _6169) || _6200)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8792 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8797 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8802 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8807 = fa_light_texel(param_3);\n    bool _8810 = _8807.z < 0.5;\n    bool _8818;\n    if (!_8810)\n    {\n        _8818 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8818 = _8810;\n    }\n    if (_8818)\n    {\n        return vec3(0.0);\n    }\n    float _8825 = max(_8792.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8828 = _8797.xyz;\n    vec3 _8832 = _8792.xyz;\n    vec3 _8836 = (fa_world_pos - _8832) / vec3(_8825);\n    vec3 _8845 = min(_8836 + vec3(0.5), (_8828 - vec3(0.5)) - _8836);\n    float _8854 = min(_8845.x, min(_8845.y, _8845.z));\n    if (!(_8854 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8869 = _8828 - vec3(1.0);\n    vec3 _8870 = clamp(_8836, vec3(0.0), _8869);\n    vec3 _8878 = min(floor(_8870), max(_8828 - vec3(2.0), vec3(0.0)));\n    vec3 _8882 = _8870 - _8878;\n    vec3 _8893 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8825));\n    int _8898 = int(_8802.y + 0.5);\n    float _8903 = 0.3257350027561187744140625 * n.y;\n    float _8907 = 0.3257350027561187744140625 * n.z;\n    float _8911 = 0.3257350027561187744140625 * n.x;\n    float _8918 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8925 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8934 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8941 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8954 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8961 = 8 + int(_8807.w);\n    float _8988;\n    float _9001;\n    float _9015;\n    for (int k = 0; k < _8961; k++)\n    {\n        float _8974 = float(k & 1);\n        float _8978 = float((k >> 1) & 1);\n        float _8982 = float((k >> 2) & 1);\n        if (_8974 > 0.5)\n        {\n            _8988 = _8882.x;\n        }\n        else\n        {\n            _8988 = 1.0 - _8882.x;\n        }\n        if (_8978 > 0.5)\n        {\n            _9001 = _8882.y;\n        }\n        else\n        {\n            _9001 = 1.0 - _8882.y;\n        }\n        if (_8982 > 0.5)\n        {\n            _9015 = _8882.z;\n        }\n        else\n        {\n            _9015 = 1.0 - _8882.z;\n        }\n        float _9025 = (_8988 * _9001) * _9015;\n        if (!(_9025 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9038 = min(_8878 + vec3(_8974, _8978, _8982), _8869);\n        int _9058 = int(((_8802.x + _9038.x) + (_8797.x * (_9038.y + (_8797.y * _9038.z)))) + 0.5);\n        vec2 _9072 = vec2(float(_9058 % _8898) * 10.0, 1024.0 + (float(_9058 / _8898) * 11.0));\n        vec2 param_4 = _9072 + vec2(9.5, 10.5);\n        vec4 _9080 = fa_gi_fetch(param_4);\n        bool _9083 = _9080.y < 0.5;\n        bool _9092;\n        if (!_9083)\n        {\n            _9092 = _9080.x > _8807.y;\n        }\n        else\n        {\n            _9092 = _9083;\n        }\n        if (_9092)\n        {\n            continue;\n        }\n        vec3 _9104 = _8893 - (_8832 + (_9038 * _8825));\n        float _9107 = length(_9104);\n        vec3 _9113 = _9104 / vec3(max(_9107, 9.9999997473787516355514526367188e-05));\n        float _9123 = max(9.9999997473787516355514526367188e-05, (dot(-_9113, n) + 1.0) * 0.5);\n        float w = _9025 * (_9123 * _9123);\n        vec3 param_5 = _9113;\n        vec2 param_6 = (_9072 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9142 = fa_gi_fetch(param_6);\n        float _9149 = _9107 / max(_8802.z, 9.9999997473787516355514526367188e-05);\n        float _9152 = _9142.x;\n        if (_9149 > _9152)\n        {\n            float _9165 = max(_9142.y - (_9152 * _9152), 0.0);\n            float _9170 = _9149 - _9152;\n            float _9179 = _9165 / max(_9165 + (_9170 * _9170), 9.9999999600419720025001879548654e-13);\n            w *= ((_9179 * _9179) * _9179);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9072 + vec2(0.5, 10.5);\n        vec2 param_8 = _9072 + vec2(1.5, 10.5);\n        vec2 param_9 = _9072 + vec2(2.5, 10.5);\n        vec2 param_10 = _9072 + vec2(3.5, 10.5);\n        vec2 param_11 = _9072 + vec2(4.5, 10.5);\n        vec2 param_12 = _9072 + vec2(5.5, 10.5);\n        vec2 param_13 = _9072 + vec2(6.5, 10.5);\n        vec2 param_14 = _9072 + vec2(7.5, 10.5);\n        vec2 param_15 = _9072 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8903)) + (fa_gi_fetch(param_9).xyz * _8907)) + (fa_gi_fetch(param_10).xyz * _8911)) + (fa_gi_fetch(param_11).xyz * _8918)) + (fa_gi_fetch(param_12).xyz * _8925)) + (fa_gi_fetch(param_13).xyz * _8934)) + (fa_gi_fetch(param_14).xyz * _8941)) + (fa_gi_fetch(param_15).xyz * _8954)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8854 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9304;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9304 = _8807.x;\n    }\n    else\n    {\n        _9304 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8802.w * _9304);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _9324 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9332;\n    if (_9324)\n    {\n        _9332 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9332 = _9324;\n    }\n    vec4 _9333;\n    if (_9332)\n    {\n        _9333 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9333 = fa_mesh_fs_params[0];\n    }\n    vec3 _9345 = normalize(_9333.xyz - fa_world_pos);\n    int _9350 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9355 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9355) && (k < 8); k++)\n    {\n        int param = _9350 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9345;\n        vec3 _9380 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9385 = param_3 * left;\n        acc += (_9380 * _9385);\n        left -= _9385;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _10420 = 1.0 - fa_pv_cover;\n    float left = _10420;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_10420 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _10435 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10435;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10476 = vec4(fa_world_pos, 1.0);\n        vec2 _10495 = vec2(dot(fa_mesh_fs_params[26], _10476), dot(fa_mesh_fs_params[27], _10476)) / vec2(max(dot(fa_mesh_fs_params[28], _10476), 9.9999997473787516355514526367188e-05));\n        float _10504;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10504 = (_10495.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10504 = 0.5 - (_10495.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10495.x * 0.5) + 0.5, _10504) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6302 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6310 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6313 = int(_6302);\n    int _6316 = int(_6310);\n    float _6326 = _6310 - float(_6316);\n    int _6381 = (_6313 * 9) + _6316;\n    int _6401 = ((_6313 + 1) * 9) + _6316;\n    return mix(mix(_6377[_6381], _6377[_6381 + 1], _6326), mix(_6377[_6401], _6377[_6401 + 1], _6326), _6302 - float(_6313));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11408 = false;\n    float _11409 = 1.0;\n    float _11410 = 1.0;\n    float _11411 = 1.0;\n    float _11412 = 0.0;\n    float _11413 = 0.0;\n    float _11414 = 0.0;\n    float _11415 = 0.0;\n    float _11417 = 1.0;\n    bool _11418 = false;\n    vec3 _11419 = vec3(0.0);\n    float _11420 = 1.0;\n    float _11421 = 1.0;\n    float _11422 = 1.0;\n    float _11423 = 0.0;\n    float _11424 = 0.0;\n    vec3 _11425 = vec3(1.0, 0.0, 0.0);\n    vec3 _11426 = vec3(0.0, 0.0, 1.0);\n    float _11427 = 1.0;\n    float _11428 = 1.0;\n    bool _11429 = false;\n    float _11430 = 0.0;\n    vec3 _11431 = vec3(1.0, 0.0, 0.0);\n    float _11432 = 0.0;\n    float _11433 = 0.0;\n    vec3 _11434 = vec3(1.0);\n    float _11435 = 0.0;\n    float _6460 = clamp(s.specular, 0.0, 1.0);\n    float _6464 = clamp(s.ior, 1.0, 3.0);\n    bool _6469 = (_6460 != 1.0) || (_6464 != 1.5);\n    bool _6477;\n    if (!_6469)\n    {\n        _6477 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6477 = _6469;\n    }\n    if (_6477)\n    {\n        float _6485 = (_6464 - 1.0) / (_6464 + 1.0);\n        f0 = mix(min(vec3(_6485 * _6485) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6460, s.albedo, vec3(metallic));\n        _11409 = mix(_6460, 1.0, metallic);\n        _11408 = true;\n    }\n    float _6512 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6512 > 0.0)\n    {\n        float _6520 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11412 = _6512;\n        _11413 = _6520;\n        float _6527 = _6520 * _6520;\n        _11414 = _6527;\n        _11415 = _6527 * _6527;\n        float _6539 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11417 = _6539;\n        _11410 = 1.0 - (_6512 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6539, 0.0, 1.0), 5.0))));\n        _11408 = true;\n    }\n    vec3 _6558 = max(s.sheen_color, vec3(0.0));\n    float _6567 = max(_6558.x, max(_6558.y, _6558.z));\n    if (_6567 > 0.0)\n    {\n        float _6575 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11418 = true;\n        _11419 = _6558;\n        _11420 = _6575;\n        _11421 = _6575 * _6575;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6575;\n        float _6592 = fa_sheen_albedo(param, param_1);\n        _11423 = _6592;\n        _11422 = 1.0 - min(_6567 * _6592, 1.0);\n        _11408 = true;\n    }\n    _11411 = _11410 * _11422;\n    float _6611 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6611 != 0.0)\n    {\n        vec3 _6626 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6626;\n        if (dot(_6626, _6626) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6638 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6638.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6638.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6638.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6642 = t;\n        vec3 _6643 = normalize(_6642);\n        t = _6643;\n        vec3 _6668 = normalize((_6643 * cos(s.anisotropy_rotation)) + ((cross(n, _6643) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11425 = _6668;\n        _11426 = cross(n, _6668);\n        float _6678 = roughness * roughness;\n        float _6684 = mix(_6678, 1.0, _6611 * _6611);\n        bool _6686 = _6611 > 0.0;\n        _11427 = _6686 ? _6684 : _6678;\n        _11428 = _6686 ? _6678 : _6684;\n        _11424 = _6611;\n        _11408 = true;\n    }\n    float _6703 = clamp(s.hair, 0.0, 1.0);\n    if (_6703 > 0.0)\n    {\n        vec3 _6718 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6718;\n        if (dot(_6718, _6718) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6729 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6729.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6729.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6729.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6733 = t_1;\n        vec3 _6734 = normalize(_6733);\n        t_1 = _6734;\n        vec3 _6743 = cross(n, _6734) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11431 = normalize((t_1 * s.hair_flow.x) + (_6743 * s.hair_flow.y));\n        }\n        else\n        {\n            _11431 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6743 * sin(s.anisotropy_rotation)));\n        }\n        _11429 = true;\n        _11430 = _6703;\n        _11432 = clamp(s.hair_shift, -1.0, 1.0);\n        _11433 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11434 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11435 = clamp(s.hair_wrap, 0.0, 1.0) * _6703;\n        _11408 = true;\n    }\n    return FaLayers(_11408, _11409, _11410, _11411, _11412, _11413, _11414, _11415, i.world_normal, _11417, _11418, _11419, _11420, _11421, _11422, _11423, _11424, _11425, _11426, _11427, _11428, _11429, _11430, _11431, _11432, _11433, _11434, _11435);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6266 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6269 = _6266.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6269 * _6269, exp2((-9.27999973297119140625) * ndv)) * _6269) + _6266.y)) + _6266.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5701 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5708 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5715 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5721 = dot(bx.xyz, d);\n    float _5725 = dot(by.xyz, d);\n    float _5729 = dot(bz.xyz, d);\n    float _5735;\n    if (_5721 > 9.9999999747524270787835121154785e-07)\n    {\n        _5735 = (1.0 - _5701) / _5721;\n    }\n    else\n    {\n        float _5749;\n        if (_5721 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5749 = ((-1.0) - _5701) / _5721;\n        }\n        else\n        {\n            _5749 = 1000000015047466219876688855040.0;\n        }\n        _5735 = _5749;\n    }\n    float tx = _5735;\n    float _5766;\n    if (_5725 > 9.9999999747524270787835121154785e-07)\n    {\n        _5766 = (1.0 - _5708) / _5725;\n    }\n    else\n    {\n        float _5779;\n        if (_5725 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5779 = ((-1.0) - _5708) / _5725;\n        }\n        else\n        {\n            _5779 = 1000000015047466219876688855040.0;\n        }\n        _5766 = _5779;\n    }\n    float ty = _5766;\n    float _5795;\n    if (_5729 > 9.9999999747524270787835121154785e-07)\n    {\n        _5795 = (1.0 - _5715) / _5729;\n    }\n    else\n    {\n        float _5808;\n        if (_5729 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5808 = ((-1.0) - _5715) / _5729;\n        }\n        else\n        {\n            _5808 = 1000000015047466219876688855040.0;\n        }\n        _5795 = _5808;\n    }\n    float _5820 = tx;\n    float _5823 = (_5820 > 0.0) ? _5820 : 1000000015047466219876688855040.0;\n    tx = _5823;\n    float _5824 = ty;\n    float _5827 = (_5824 > 0.0) ? _5824 : 1000000015047466219876688855040.0;\n    ty = _5827;\n    float _5837 = min(_5823, min(_5827, (_5795 > 0.0) ? _5795 : 1000000015047466219876688855040.0));\n    if (_5837 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5853 = (fa_world_pos + (d * _5837)) - posw.xyz;\n    vec3 _5858;\n    if (dot(_5853, _5853) > 1.0000000133514319600180897396058e-10)\n    {\n        _5858 = normalize(_5853);\n    }\n    else\n    {\n        _5858 = d;\n    }\n    return _5858;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5534;\n    if (lv == 0)\n    {\n        _5534 = 0.0;\n    }\n    else\n    {\n        _5534 = res + 2.0;\n    }\n    float _5544;\n    if (lv == 0)\n    {\n        _5544 = 0.0;\n    }\n    else\n    {\n        _5544 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5534, _5544)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5590;\n    if (res > 64.5)\n    {\n        _5590 = 5.0;\n    }\n    else\n    {\n        _5590 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5605 = clamp(rough, 0.0, 1.0) * (_5590 - 1.0);\n    int _5612 = int(min(floor(_5605), _5590 - 2.0));\n    float _5617 = _5605 - float(_5612);\n    vec3 param = d;\n    vec2 _5621 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5612;\n    vec2 param_4 = _5621;\n    vec3 _5631 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5617 < 0.00200000009499490261077880859375)\n    {\n        return _5631;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5612 + 1;\n    vec2 param_8 = _5621;\n    return mix(_5631, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5617));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5884 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5888 = _5884 > 0.0005000000237487256526947021484375;\n    bool _5894;\n    if (_5888)\n    {\n        _5894 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5894 = _5888;\n    }\n    if (_5894)\n    {\n        float _5900 = rough * rough;\n        float _5929 = 0.60000002384185791015625 * _5900;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5900)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5929, 0.0500000007450580596923828125 + _5929, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5900 * 0.60000002384185791015625)) * _5884;\n    }\n    vec4 _5993;\n    vec4 _6014;\n    vec4 _6028;\n    vec4 _6042;\n    vec4 _6056;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5884;\n        bool _5983;\n        if (_5888)\n        {\n            _5983 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5983 = _5888;\n        }\n        bool run = _5983;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5993 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5993 = fa_mesh_fs_params[47];\n            }\n            origin = _5993.xy;\n            res = _5993.z;\n            wgt = _5993.w;\n            run = _5993.w > 0.0;\n            if (t == 1)\n            {\n                _6014 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6014 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6028 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6028 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6042 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6042 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6056 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6056 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6014;\n                vec4 param_2 = _6028;\n                vec4 param_3 = _6042;\n                vec4 param_4 = _6056;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6822 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6822, _6822) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6822), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6850;\n            if (L.aniso >= 0.0)\n            {\n                _6850 = L.b;\n            }\n            else\n            {\n                _6850 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6850, v), _6850), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6881 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6881.x) + (vec3(L.f90) * _6881.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6951 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6951.x) + _6951.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7002 = clamp(s.metallic, 0.0, 1.0);\n    float _7006 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _7017 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _7017;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _7002;\n    float param_5 = _7006;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_7002));\n    FaLayers _7034 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7034;\n    vec3 param_8 = _7017;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _7006;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7328;\n    if (fa_lm.z > 0.5)\n    {\n        _7328 = 0.0;\n    }\n    else\n    {\n        _7328 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7341 = _7328 < 1.0;\n    bool _7347;\n    if (_7341)\n    {\n        int param = li;\n        _7347 = fa_light_baked(param);\n    }\n    else\n    {\n        _7347 = _7341;\n    }\n    return _7347 ? _7328 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _891 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _904 = (c - (ru * hx)) - p;\n        vec3 _910 = ru * (2.0 * hx);\n        float _916 = max(dot(_910, _910), 9.9999999392252902907785028219223e-09);\n        float _920 = dot(_904, _910);\n        float t = clamp((-_920) / _916, 0.0, 1.0);\n        if (_891)\n        {\n            float _935 = dot(r, _910);\n            float _941 = _916 - (_935 * _935);\n            if (abs(_941) > (9.9999997473787516355514526367188e-06 * _916))\n            {\n                t = clamp(((dot(r, _904) * _935) - _920) / _941, 0.0, 1.0);\n            }\n        }\n        return (p + _904) + (_910 * t);\n    }\n    vec3 q = p;\n    float _973 = dot(r, axis);\n    bool _981;\n    if (_891)\n    {\n        _981 = abs(_973) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _981 = _891;\n    }\n    if (_981)\n    {\n        float _991 = dot(c - p, axis) / _973;\n        if (_991 > 0.0)\n        {\n            q = p + (r * _991);\n        }\n    }\n    vec3 _1004 = q - c;\n    vec2 xy = vec2(dot(_1004, ru), dot(_1004, uu));\n    if (shape > 0.5)\n    {\n        float _1019 = length(xy);\n        if (_1019 > hx)\n        {\n            xy *= (hx / _1019);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _811 = dot(d, right);\n    float _815 = dot(d, up);\n    float _826;\n    if (((_811 * _811) + (_815 * _815)) > 1.0000000133514319600180897396058e-10)\n    {\n        _826 = atan(_815, _811) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _826 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_826 - floor(_826)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _587 = abs(d);\n    float _589 = _587.x;\n    float _591 = _587.y;\n    bool _592 = _589 >= _591;\n    bool _600;\n    if (_592)\n    {\n        _600 = _589 >= _587.z;\n    }\n    else\n    {\n        _600 = _592;\n    }\n    int _601;\n    if (_600)\n    {\n        _601 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _615;\n        if (_591 >= _587.z)\n        {\n            _615 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _615 = (d.z > 0.0) ? 4 : 5;\n        }\n        _601 = _615;\n    }\n    return _601;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1057 = fa_light_base(param);\n    bool _1061 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1057;\n    vec4 _1065 = fa_light_texel(param_1);\n    int param_2 = _1057 + 1;\n    vec4 _1070 = fa_light_texel(param_2);\n    float _1073 = _1070.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1084 = _1061 && (_1073 > 2.5);\n    fa_light_is_area = _1084;\n    bool _1086 = _1073 < 0.5;\n    vec3 l;\n    if (_1086)\n    {\n        l = normalize(_1065.xyz);\n        if (_1061)\n        {\n            int param_3 = _1057 + 6;\n            vec4 _1100 = fa_light_texel(param_3);\n            if (_1100.z > 0.5)\n            {\n                int param_4 = _1057 + 4;\n                vec4 _1110 = fa_light_texel(param_4);\n                int param_5 = _1057 + 5;\n                vec4 _1115 = fa_light_texel(param_5);\n                vec2 param_6 = _1100.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1110.xyz) * _1110.w, (-dot(world_pos, _1115.xyz)) * _1115.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1145 = _1065.xyz;\n        vec3 _1147 = _1145 - world_pos;\n        vec3 to_light = _1147;\n        float _1150 = length(_1147);\n        float reach = _1150;\n        bool front = true;\n        if (_1084)\n        {\n            int param_8 = _1057 + 7;\n            reach = max(_1150 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1057 + 4;\n            vec4 _1174 = fa_light_texel(param_9);\n            int param_10 = _1057 + 5;\n            vec4 _1179 = fa_light_texel(param_10);\n            int param_11 = _1057 + 6;\n            vec4 _1184 = fa_light_texel(param_11);\n            float _1185 = _1184.w;\n            int param_12 = _1057 + 2;\n            vec3 _1192 = normalize(fa_light_texel(param_12).xyz);\n            bool _1194 = _1185 > 1.5;\n            bool _1202;\n            if (!_1194)\n            {\n                _1202 = dot(_1192, to_light) < 0.0;\n            }\n            else\n            {\n                _1202 = _1194;\n            }\n            front = _1202;\n            vec3 r = vec3(0.0);\n            bool _1208 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1219;\n            if (_1208)\n            {\n                _1219 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1219 = _1208;\n            }\n            vec4 _1220;\n            if (_1219)\n            {\n                _1220 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1220 = fa_mesh_fs_params[0];\n            }\n            vec3 _1233 = _1220.xyz - world_pos;\n            bool _1237 = dot(n, n) > 0.5;\n            bool _1245;\n            if (_1237)\n            {\n                _1245 = dot(_1233, _1233) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1245 = _1237;\n            }\n            if (_1245)\n            {\n                r = reflect(-normalize(_1233), normalize(n));\n            }\n            vec3 param_13 = _1145;\n            vec3 param_14 = _1192;\n            vec3 param_15 = _1174.xyz;\n            vec3 param_16 = _1179.xyz;\n            float param_17 = _1174.w;\n            float param_18 = _1179.w;\n            float param_19 = _1185;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1281 = length(to_light);\n        dist = _1281;\n        l = to_light / vec3(max(_1281, 9.9999997473787516355514526367188e-05));\n        float _1295 = reach / max(_1065.w, 0.001000000047497451305389404296875);\n        float _1301 = clamp(1.0 - (_1295 * _1295), 0.0, 1.0);\n        float _1303;\n        if (front)\n        {\n            _1303 = _1301 * _1301;\n        }\n        else\n        {\n            _1303 = 0.0;\n        }\n        atten = _1303;\n        bool _1314 = _1073 < 2.5;\n        if ((_1073 > 1.5) && _1314)\n        {\n            int param_22 = _1057 + 2;\n            vec4 _1322 = fa_light_texel(param_22);\n            float _1332 = _1322.w;\n            int param_23 = _1057 + 3;\n            vec4 _1337 = fa_light_texel(param_23);\n            float _1338 = _1337.x;\n            float cos_inner = _1338;\n            if (_1338 > 1.5)\n            {\n                cos_inner = mix(_1332, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1332, cos_inner, dot(-l, normalize(_1322.xyz)));\n        }\n        if (_1061 && (_1073 < 1.5))\n        {\n            int param_24 = _1057 + 6;\n            vec4 _1362 = fa_light_texel(param_24);\n            if (_1362.z > 0.5)\n            {\n                vec3 _1370 = -to_light;\n                int param_25 = _1057 + 4;\n                int param_26 = _1057 + 5;\n                vec3 _1384 = fa_light_texel(param_25).xyz;\n                vec3 _1388 = fa_light_texel(param_26).xyz;\n                vec3 _1397 = vec3(dot(_1370, _1384), dot(_1370, _1388), dot(_1370, cross(_1384, _1388)));\n                vec3 param_27 = _1397;\n                int _1401 = fa_cube_face(param_27);\n                int param_28 = _1401;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1428 = vec2(dot(_1397, cross(param_29, param_30)), dot(_1397, param_30)) / vec2(max(dot(_1397, param_29), 9.9999997473787516355514526367188e-05));\n                int _1432 = _1401 / 3;\n                vec2 param_31 = _1362.xy + (vec2(float(_1401 - (_1432 * 3)), float(_1432)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1428.x), 0.5 - (0.5 * _1428.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1057 + 7;\n            vec4 _1462 = fa_light_texel(param_33);\n            if (_1462.z > 0.5)\n            {\n                int param_34 = _1057 + 2;\n                int param_35 = _1057 + 4;\n                int param_36 = _1057 + 5;\n                vec2 param_37 = _1462.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1061 && _1314)\n            {\n                int param_42 = _1057 + 6;\n                vec4 _1509 = fa_light_texel(param_42);\n                int param_43 = _1057 + 7;\n                vec4 _1514 = fa_light_texel(param_43);\n                bool _1517 = _1509.z > 0.5;\n                bool _1524;\n                if (!_1517)\n                {\n                    _1524 = _1514.z > 0.5;\n                }\n                else\n                {\n                    _1524 = _1517;\n                }\n                if (_1524)\n                {\n                    int param_44 = _1057 + 2;\n                    vec4 _1531 = fa_light_texel(param_44);\n                    vec3 _1535 = normalize(_1531.xyz);\n                    int param_45 = _1057 + 4;\n                    vec4 _1540 = fa_light_texel(param_45);\n                    int param_46 = _1057 + 5;\n                    vec4 _1545 = fa_light_texel(param_46);\n                    if (_1517)\n                    {\n                        vec3 _1553 = -to_light;\n                        float _1560 = _1531.w;\n                        float _1576 = 0.5 / max(dot(_1553, _1535) * (sqrt(max(1.0 - (_1560 * _1560), 0.0)) / max(_1560, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1509.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1553, _1540.xyz) * _1576), 0.5 - (dot(_1553, _1545.xyz) * _1576));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1514.z > 0.5)\n                    {\n                        vec2 param_49 = _1514.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1535;\n                        vec3 param_52 = _1540.xyz;\n                        vec3 param_53 = _1545.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11396 = _1070.xyz * atten;\n    if (_1061)\n    {\n        _11396 *= fa_light_tint;\n    }\n    int _1644;\n    if (_1086)\n    {\n        _1644 = 0;\n    }\n    else\n    {\n        _1644 = ((_1073 > 1.5) && (_1073 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11396, atten, 1.0, dist, _1644);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5005 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5008 = _5005.w > 0.5;\n    bool _5018;\n    if (_5008)\n    {\n        _5018 = abs(d - _5005.x) <= tol;\n    }\n    else\n    {\n        _5018 = _5008;\n    }\n    if (_5018)\n    {\n        best = min(best, mod(floor(_5005.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3235 = int(face.y + 0.5);\n    int _3246 = 32 >> _3235;\n    int _3249 = 32 >> ((want < _3235) ? _3235 : want);\n    int n = _3249;\n    vec2 _3261 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3273 = ivec2(clamp(floor(_3261 * float(_3249)), vec2(0.0), vec2(float(_3249 - 1))));\n    ivec2 page = _3273;\n    int _3291 = (((((_3246 * _3246) - (_3249 * _3249)) * 4) / 3) + (_3273.y * _3249)) + _3273.x;\n    int param = int(face.x + 0.5) + (_3291 >> 2);\n    vec4 _3301 = fa_light_texel(param);\n    int _3304 = _3291 & 3;\n    float _3308;\n    if (_3304 == 0)\n    {\n        _3308 = _3301.x;\n    }\n    else\n    {\n        float _3316;\n        if (_3304 == 1)\n        {\n            _3316 = _3301.y;\n        }\n        else\n        {\n            float _3324;\n            if (_3304 == 2)\n            {\n                _3324 = _3301.z;\n            }\n            else\n            {\n                _3324 = _3301.w;\n            }\n            _3316 = _3324;\n        }\n        _3308 = _3316;\n    }\n    if (_3308 < 0.5)\n    {\n        return -1;\n    }\n    int _3343 = int(_3308 + 0.5);\n    int _3347 = (_3343 >> 14) & 15;\n    int _3349 = 32 >> _3347;\n    n = _3349;\n    float _3352 = float(_3349);\n    page = ivec2(clamp(floor(_3261 * _3352), vec2(0.0), vec2(float(_3349 - 1))));\n    int _3364 = (_3343 & 16383) - 1;\n    int _3369 = int(fa_shadows[44].w + 0.5);\n    float _3380 = ((2.0 * face.z) * q.z) / (_3352 * 128.0);\n    float _3385;\n    if (biases.y > 0.0)\n    {\n        _3385 = biases.y;\n    }\n    else\n    {\n        _3385 = 1.5 * _3380;\n    }\n    vec3 _3399 = q + (dq * _3385);\n    float _3407 = _3399.z;\n    int _3427 = _3364 / _3369;\n    vec2 _3437 = vec2(float(_3364 - (_3427 * _3369)), float(_3427)) * 136.0;\n    uv = ((_3437 + vec2(4.0)) + clamp(((((_3399.xy / vec2((2.0 * face.z) * max(_3407, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3437 + vec2(0.5)) / fa_shadows[46].xy, (_3437 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3467;\n    if (biases.x > 0.0)\n    {\n        _3467 = biases.x;\n    }\n    else\n    {\n        _3467 = 1.5 * _3380;\n    }\n    z = vec4(_3407 - (_3467 * (1.0 + (0.5 * biases.z))), _3380, (_3380 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3343 >> 18);\n    return _3347;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2447 = fa_shadow_depth(param, param_1);\n    float _2451;\n    if (conv.x < 0.5)\n    {\n        _2451 = _2447;\n    }\n    else\n    {\n        _2451 = (conv.y * conv.z) / (conv.z - (_2447 * (conv.z - conv.y)));\n    }\n    return _2451;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2349;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2349 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2349 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2349, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2497 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2503 = vec2(cos(_2497), sin(_2497));\n    vec2 dir = _2503;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2512;\n        if (k < 0.0)\n        {\n            _2512 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2512 = k;\n        }\n        float _2535 = clamp((_2512 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2553 = sqrt((float(i) + 0.5) * 0.0625) * _2535;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2553));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2567 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2567 < (zr - (_2553 * plane)))\n            {\n                sum += _2567;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2595 = sum / cnt;\n        float _2605;\n        if (k < 0.0)\n        {\n            _2605 = (-k) / max(_2595, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2605 = k;\n        }\n        fa_shadow_want = ((max(zr - _2595, 0.0) * unit) * _2605) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2503;\n    }\n    float lit = 0.0;\n    int _2639 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2639; i_1++)\n    {\n        float _2658 = sqrt((float(i_1) + 0.5) / float(_2639)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2658));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2658 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2639);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3501 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3508;\n    if (!_3501)\n    {\n        _3508 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3508 = _3501;\n    }\n    if (_3508)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3521 = fa_light_texel(param);\n    float _3522 = _3521.x;\n    if (_3522 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3531 = int(_3522 + 0.5);\n    int param_1 = _3531;\n    vec4 _3535 = fa_light_texel(param_1);\n    int param_2 = _3531 + 1;\n    vec4 _3540 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3543 = _3535.y;\n    if (_3543 > 0.0)\n    {\n        float _3560 = 1.0 - smoothstep(0.75 * _3543, _3543, length(world - fa_shadows[27].xyz));\n        fade = _3560;\n        if (_3560 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3568 = _3535.x;\n    bool _3569 = _3568 > 2.5;\n    int face = 0;\n    bool _3573 = _3568 > 3.5;\n    bool _3585;\n    if (!_3573)\n    {\n        bool _3578 = !_3569;\n        bool _3584;\n        if (_3578)\n        {\n            _3584 = _3568 > 1.5;\n        }\n        else\n        {\n            _3584 = _3578;\n        }\n        _3585 = _3584;\n    }\n    else\n    {\n        _3585 = _3573;\n    }\n    if (_3585)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3599 = clamp(dot(n, l), 0.0, 1.0);\n    float _3605 = sqrt(1.0 - (_3599 * _3599));\n    int _3610 = int(_3535.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3569)\n    {\n        int param_4 = _3531 + 2;\n        vec4 _3629 = fa_light_texel(param_4);\n        int param_5 = (_3531 + 3) + face;\n        vec4 _3636 = fa_light_texel(param_5);\n        if (_3636.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3647 = world - lpos;\n        vec3 axis;\n        if (_3573)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3647;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3605;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3531 + 4;\n            vec3 _3677 = fa_light_texel(param_12).xyz;\n            int param_13 = _3531 + 5;\n            vec3 _3683 = fa_light_texel(param_13).xyz;\n            int param_14 = _3531 + 6;\n            vec3 _3689 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3647, _3677), dot(_3647, _3683), dot(_3647, _3689));\n            vec3 _3709 = vec3(dot(n, _3677), dot(n, _3683), dot(n, _3689));\n            axis = _3709;\n            dq = _3709 * _3605;\n        }\n        planes = _3629.xy;\n        bool _3719 = q.z < _3629.x;\n        bool _3728;\n        if (!_3719)\n        {\n            _3728 = q.z > planes.y;\n        }\n        else\n        {\n            _3728 = _3719;\n        }\n        bool _3741;\n        if (!_3728)\n        {\n            _3741 = abs(q.x) > (_3629.w * q.z);\n        }\n        else\n        {\n            _3741 = _3728;\n        }\n        bool _3754;\n        if (!_3741)\n        {\n            _3754 = abs(q.y) > (_3629.w * q.z);\n        }\n        else\n        {\n            _3754 = _3741;\n        }\n        if (_3754)\n        {\n            return 1.0;\n        }\n        float _3761 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3540.xy, min(sqrt(1.0 - (_3761 * _3761)) / max(abs(dot(n, _3647)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3636.xy, _3629.w, 0.0);\n        int _3834 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3629.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3540.z)), int(_3636.z + 0.5), 5);\n        own = _3834;\n        bool _3839 = (_3610 == 2) && (_3834 < 5);\n        wide = _3839;\n        tries = _3839 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3848 = (_3531 + 2) + (face * 6);\n        int param_15 = _3848;\n        int param_16 = _3848 + 1;\n        int param_17 = _3848 + 3;\n        vec4 _3862 = fa_light_texel(param_17);\n        int param_18 = _3848 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3848 + 5;\n        vec4 _3871 = fa_light_texel(param_19);\n        float _3883 = _3871.x * max(dot(_3862, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3900 = clamp(dot(n, _3862.xyz), -1.0, 1.0);\n        float _3919 = min(sqrt(1.0 - (_3900 * _3900)) / max(abs(dot(n, world - lpos)) / max(dot(_3862, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3922 = _3540.y;\n        float _3924;\n        if (_3922 > 0.0)\n        {\n            _3924 = _3922;\n        }\n        else\n        {\n            _3924 = 1.5 * _3883;\n        }\n        vec4 _3944 = vec4(world + (n * (_3924 * _3605)), 1.0);\n        float _3948 = dot(_3862, _3944);\n        if (_3948 < _3871.y)\n        {\n            return 1.0;\n        }\n        vec2 _3965 = vec2(dot(fa_light_texel(param_15), _3944), dot(fa_light_texel(param_16), _3944)) / vec2(_3948);\n        uv = _3965;\n        bool _3970 = _3965.x < rect.x;\n        bool _3979;\n        if (!_3970)\n        {\n            _3979 = uv.x > rect.z;\n        }\n        else\n        {\n            _3979 = _3970;\n        }\n        bool _3988;\n        if (!_3979)\n        {\n            _3988 = uv.y < rect.y;\n        }\n        else\n        {\n            _3988 = _3979;\n        }\n        bool _3997;\n        if (!_3988)\n        {\n            _3997 = uv.y > rect.w;\n        }\n        else\n        {\n            _3997 = _3988;\n        }\n        if (_3997)\n        {\n            return 1.0;\n        }\n        float _4003 = _3540.x;\n        float _4005;\n        if (_4003 > 0.0)\n        {\n            _4005 = _4003;\n        }\n        else\n        {\n            _4005 = 1.5 * _3883;\n        }\n        z = vec4(_3948 - (_4005 * (1.0 + (0.5 * _3919))), _3883, (_3883 * min(_3919, 3.0)) * 0.5, 0.0);\n        planes = _3871.yz;\n    }\n    float s = -1.0;\n    int _4045;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4077;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3569)\n        {\n            if (wide)\n            {\n                _4045 = min((own + 2), 5);\n            }\n            else\n            {\n                _4045 = own;\n            }\n            int param_20 = _4045;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4066 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4066;\n            if (_4066 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4077 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4077 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3610;\n        float param_37 = _3535.w;\n        float param_38 = _4077;\n        float _4120 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4120 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4120;\n        if (_3569)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4140;\n    if (s < 0.0)\n    {\n        _4140 = 1.0;\n    }\n    else\n    {\n        _4140 = mix(1.0, s, fade);\n    }\n    return _4140;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5038 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5044;\n    if (_5038)\n    {\n        _5044 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5044 = _5038;\n    }\n    bool _5050;\n    if (_5044)\n    {\n        _5050 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5050 = _5044;\n    }\n    if (_5050)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5062 = fa_light_texel(param);\n        float _5063 = _5062.z;\n        if (_5063 > 0.5)\n        {\n            traced = true;\n            float _5076 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5082 = ((0.00200000009499490261077880859375 * _5076) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5088 = vec4(world, 1.0);\n            float _5093 = dot(fa_mesh_fs_params[28], _5088);\n            if (_5093 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5110 = vec2(dot(fa_mesh_fs_params[26], _5088), dot(fa_mesh_fs_params[27], _5088)) / vec2(_5093);\n                float _5115 = (_5110.x * 0.5) + 0.5;\n                float _5119;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5119 = (_5110.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5119 = 0.5 - (_5110.y * 0.5);\n                }\n                bool _5135 = _5115 >= 0.0;\n                bool _5141;\n                if (_5135)\n                {\n                    _5141 = _5115 < 1.0;\n                }\n                else\n                {\n                    _5141 = _5135;\n                }\n                bool _5147;\n                if (_5141)\n                {\n                    _5147 = _5119 >= 0.0;\n                }\n                else\n                {\n                    _5147 = _5141;\n                }\n                bool _5153;\n                if (_5147)\n                {\n                    _5153 = _5119 < 1.0;\n                }\n                else\n                {\n                    _5153 = _5147;\n                }\n                if (_5153)\n                {\n                    ivec2 _5160 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5171 = clamp(ivec2(vec2(_5115, _5119) * fa_mesh_fs_params[24].zw), ivec2(0), _5160 - ivec2(1));\n                    float _5175;\n                    if (_5063 < 1.5)\n                    {\n                        _5175 = 1.0;\n                    }\n                    else\n                    {\n                        _5175 = (_5063 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5190 = texelFetch(fa_screen_tex_fa_shadow_smp, _5171, 0);\n                    bool _5193 = _5190.w > 0.5;\n                    bool _5203;\n                    if (_5193)\n                    {\n                        _5203 = abs(_5076 - _5190.x) <= _5082;\n                    }\n                    else\n                    {\n                        _5203 = _5193;\n                    }\n                    if (_5203)\n                    {\n                        best = mod(floor(_5190.z / _5175), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5171 + ivec2(-1);\n                        ivec2 param_2 = _5160;\n                        float param_3 = _5076;\n                        float param_4 = _5082;\n                        float param_5 = _5175;\n                        float param_6 = best;\n                        float _5228 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5228;\n                        ivec2 param_7 = _5171 + ivec2(0, -1);\n                        ivec2 param_8 = _5160;\n                        float param_9 = _5076;\n                        float param_10 = _5082;\n                        float param_11 = _5175;\n                        float param_12 = _5228;\n                        float _5243 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5243;\n                        ivec2 param_13 = _5171 + ivec2(1, -1);\n                        ivec2 param_14 = _5160;\n                        float param_15 = _5076;\n                        float param_16 = _5082;\n                        float param_17 = _5175;\n                        float param_18 = _5243;\n                        float _5258 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5258;\n                        ivec2 param_19 = _5171 + ivec2(-1, 0);\n                        ivec2 param_20 = _5160;\n                        float param_21 = _5076;\n                        float param_22 = _5082;\n                        float param_23 = _5175;\n                        float param_24 = _5258;\n                        float _5273 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5273;\n                        ivec2 param_25 = _5171 + ivec2(1, 0);\n                        ivec2 param_26 = _5160;\n                        float param_27 = _5076;\n                        float param_28 = _5082;\n                        float param_29 = _5175;\n                        float param_30 = _5273;\n                        float _5288 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5288;\n                        ivec2 param_31 = _5171 + ivec2(-1, 1);\n                        ivec2 param_32 = _5160;\n                        float param_33 = _5076;\n                        float param_34 = _5082;\n                        float param_35 = _5175;\n                        float param_36 = _5288;\n                        float _5303 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5303;\n                        ivec2 param_37 = _5171 + ivec2(0, 1);\n                        ivec2 param_38 = _5160;\n                        float param_39 = _5076;\n                        float param_40 = _5082;\n                        float param_41 = _5175;\n                        float param_42 = _5303;\n                        float _5318 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5318;\n                        ivec2 param_43 = _5171 + ivec2(1);\n                        ivec2 param_44 = _5160;\n                        float param_45 = _5076;\n                        float param_46 = _5082;\n                        float param_47 = _5175;\n                        float param_48 = _5318;\n                        float _5333 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5333;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5336 = !traced;\n    bool _5343;\n    if (!_5336)\n    {\n        _5343 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5343 = _5336;\n    }\n    if (_5343)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5356 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5356;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2388;\n    if (i == 0)\n    {\n        _2388 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2406;\n        if (i == 1)\n        {\n            _2406 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2414;\n            if (i == 2)\n            {\n                _2414 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2414 = fa_shadows[24].w;\n            }\n            _2406 = _2414;\n        }\n        _2388 = _2406;\n    }\n    return _2388;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2704 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2709 = clamp(dot(n, l), 0.0, 1.0);\n    float _2715 = sqrt(1.0 - (_2709 * _2709));\n    float _2723 = min(_2715 / max(_2709, 0.20000000298023223876953125), 4.0);\n    float _2728;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2728 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2728 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2753 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2728 * _2715)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2753.xy;\n    z = vec4(0.0);\n    float _2761 = _2753.x;\n    bool _2764 = _2761 < rect.x;\n    bool _2773;\n    if (!_2764)\n    {\n        _2773 = _2761 > rect.z;\n    }\n    else\n    {\n        _2773 = _2764;\n    }\n    bool _2782;\n    if (!_2773)\n    {\n        _2782 = _2753.y < rect.y;\n    }\n    else\n    {\n        _2782 = _2773;\n    }\n    bool _2791;\n    if (!_2782)\n    {\n        _2791 = _2753.y > rect.w;\n    }\n    else\n    {\n        _2791 = _2782;\n    }\n    bool _2798;\n    if (!_2791)\n    {\n        _2798 = _2753.z > 1.0;\n    }\n    else\n    {\n        _2798 = _2791;\n    }\n    if (_2798)\n    {\n        return false;\n    }\n    float _2807;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2807 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2807 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2753.z - ((_2807 * (1.0 + (0.5 * _2723))) / _2704), fa_shadows[ci * 1 + 20].x, _2704, ((fa_shadows[ci * 1 + 20].x * min(_2723, 3.0)) * 0.5) / _2704);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2857 = fa_vsm_texel(param);\n    int _2860 = entry & 3;\n    float _2863;\n    if (_2860 == 0)\n    {\n        _2863 = _2857.x;\n    }\n    else\n    {\n        float _2871;\n        if (_2860 == 1)\n        {\n            _2871 = _2857.y;\n        }\n        else\n        {\n            float _2879;\n            if (_2860 == 2)\n            {\n                _2879 = _2857.z;\n            }\n            else\n            {\n                _2879 = _2857.w;\n            }\n            _2871 = _2879;\n        }\n        _2863 = _2871;\n    }\n    return _2863;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2906 = 0.125 * exp2(float(level));\n    float _2912 = exp2(float(got - level));\n    float _2935 = _2906 * _2912;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2906)) + vec2(0.5))) / vec2(_2912)) * _2935), _2935, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2954 = 0.125 * exp2(float(level));\n    vec2 _2963 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2954));\n    float _2965 = _2963.x;\n    bool _2966 = _2965 < 0.0;\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2963.y < 0.0;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    bool _2980;\n    if (!_2973)\n    {\n        _2980 = _2965 >= 64.0;\n    }\n    else\n    {\n        _2980 = _2973;\n    }\n    bool _2987;\n    if (!_2980)\n    {\n        _2987 = _2963.y >= 64.0;\n    }\n    else\n    {\n        _2987 = _2980;\n    }\n    if (_2987)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3003 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2963)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3003.y * 64) + _3003.x;\n    float _3015 = fa_vsm_entry(param, param_1);\n    if (_3015 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3027 = (int(_3015 + 0.5) >> 14) & 15;\n    if (_3027 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3027;\n        vec2 param_4 = _2963;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3015);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2963 * _2954), _2954, _3015);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3064 = int(found.w + 0.5);\n    int _3072 = (_3064 & 16383) - 1;\n    int _3078 = int(fa_shadows[44].w + 0.5);\n    float _3082 = found.z * 0.0078125;\n    float _3087;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3087 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3087 = found.z * 0.01171875;\n    }\n    float _3100 = _3087 * b.z;\n    int _3126 = _3072 / _3078;\n    vec2 _3137 = vec2(float(_3072 - (_3126 * _3078)), float(_3126)) * 136.0;\n    uv = ((_3137 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3100)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3137 + vec2(0.5)) / fa_shadows[46].xy, (_3137 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3171 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3176;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3176 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3176 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3100)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3176 * (1.0 + (0.5 * b.w))) / _3171), _3082, _3171, ((_3082 * min(b.w, 3.0)) * 0.5) / _3171);\n    fa_vsm_fresh = float(_3064 >> 18);\n    return (_3064 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4160 = int(fa_shadows[25].x + 0.5);\n    if (_4160 < 1)\n    {\n        return 1.0;\n    }\n    bool _4169 = fa_shadows[29].y > 0.5;\n    float _4179 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4182;\n    if (_4169)\n    {\n        _4182 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4160 - 1;\n        _4182 = fa_shadow_split_at(param);\n    }\n    if (_4179 > _4182)\n    {\n        return 1.0;\n    }\n    int _4204 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4169)\n    {\n        int _4221 = int(fa_shadows[45].w + 0.5);\n        float _4236 = log2(max(((fa_shadows[45].x * _4179) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4241 = clamp(int(floor(_4236)), 0, _4221);\n        own = _4241;\n        if (((fa_shadows[25].y > 0.0) && (_4236 > 0.0)) && (_4241 < _4221))\n        {\n            t = clamp((fract(_4236) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4266 = (_4204 == 2) && (own < _4221);\n        wide = _4266;\n        int _4268;\n        if (_4266)\n        {\n            _4268 = min((own + 2), _4221);\n        }\n        else\n        {\n            _4268 = own;\n        }\n        m = _4268;\n        end = _4221 + 1;\n        tries = _4221 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4284 = _4160 > 1;\n        bool _4291;\n        if (_4284)\n        {\n            _4291 = _4179 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4291 = _4284;\n        }\n        if (_4291)\n        {\n            m = 1;\n        }\n        bool _4295 = _4160 > 2;\n        bool _4302;\n        if (_4295)\n        {\n            _4302 = _4179 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4302 = _4295;\n        }\n        if (_4302)\n        {\n            m = 2;\n        }\n        bool _4306 = _4160 > 3;\n        bool _4313;\n        if (_4306)\n        {\n            _4313 = _4179 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4313 = _4306;\n        }\n        if (_4313)\n        {\n            m = 3;\n        }\n        int _4317 = min(_4160, 4);\n        end = _4317;\n        tries = _4317;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4169)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4353 = clamp(dot(n, l), 0.0, 1.0);\n        float _4359 = sqrt(1.0 - (_4353 * _4353));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4359, min(_4359 / max(_4353, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4452;\n    int _4523;\n    float _4551;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4169)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4406 = fa_vsm_page_at(param_1, param_2);\n            float _4408 = _4406.w;\n            bool _4409 = _4408 >= 0.0;\n            has = _4409;\n            none = (_4408 > (-1.5)) && (!_4409);\n            if (_4409)\n            {\n                vec4 param_3 = _4406;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4429 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4429;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4445 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4445;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4452 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4452 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4204;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4452;\n            float _4494 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4494;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4523 = end;\n            }\n            else\n            {\n                _4523 = m + 1;\n            }\n            m = _4523;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4169)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4551 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4551 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4570 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4551, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4179 - (fa_shadow_split_at(param_29) - _4570)) / _4570, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4169)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4169)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4619 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4179 - (fa_shadows[24].x - _4619)) / _4619, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4640;\n        if ((found + 1) < _4160)\n        {\n            _4640 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4640 = 1.0;\n        }\n        s = mix(s, _4640, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4812 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4818;\n    if (_4812)\n    {\n        _4818 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4818 = _4812;\n    }\n    if (_4818)\n    {\n        float _4832 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4840 = vec4(fa_world_pos, 1.0);\n        float _4846 = dot(fa_mesh_fs_params[28], _4840);\n        if (_4846 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4865 = vec2(dot(fa_mesh_fs_params[26], _4840), dot(fa_mesh_fs_params[27], _4840)) / vec2(_4846);\n            float _4870 = (_4865.x * 0.5) + 0.5;\n            float _4874;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4874 = (_4865.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4874 = 0.5 - (_4865.y * 0.5);\n            }\n            bool _4890 = _4870 >= 0.0;\n            bool _4896;\n            if (_4890)\n            {\n                _4896 = _4870 < 1.0;\n            }\n            else\n            {\n                _4896 = _4890;\n            }\n            bool _4902;\n            if (_4896)\n            {\n                _4902 = _4874 >= 0.0;\n            }\n            else\n            {\n                _4902 = _4896;\n            }\n            bool _4908;\n            if (_4902)\n            {\n                _4908 = _4874 < 1.0;\n            }\n            else\n            {\n                _4908 = _4902;\n            }\n            if (_4908)\n            {\n                vec4 _4933 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4870, _4874) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4936 = _4933.w > 0.5;\n                bool _4952;\n                if (_4936)\n                {\n                    _4952 = abs(_4832 - _4933.x) <= (((0.00200000009499490261077880859375 * _4832) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4952 = _4936;\n                }\n                if (_4952)\n                {\n                    rt_hit = true;\n                    rt_vis = _4933.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4959 = !rt_hit;\n    bool _4966;\n    if (!_4959)\n    {\n        _4966 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4966 = _4959;\n    }\n    if (_4966)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4975 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4975;\n    }\n    if (rt_hit)\n    {\n        float _4982;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4982 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4982 = rt_vis;\n        }\n        return _4982;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7055 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7062;\n    if (!_7055)\n    {\n        _7062 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7062 = _7055;\n    }\n    if (_7062)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7075 = fa_light_texel(param);\n    float _7076 = _7075.y;\n    float len = _7076;\n    if (_7076 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7086 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7094;\n    if (_7086)\n    {\n        _7094 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7094 = _7086;\n    }\n    vec4 _7095;\n    if (_7094)\n    {\n        _7095 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7095 = fa_mesh_fs_params[0];\n    }\n    float _7106 = length(world - _7095.xyz);\n    float _7115 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7106);\n    if (_7115 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7121 = len;\n    float _7124 = min(_7121, 0.89999997615814208984375 * dist);\n    len = _7124;\n    float _7129 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7106);\n    float _7134 = _7129 + (0.5 * _7124);\n    vec3 _7140 = world + (gn * _7129);\n    float _7142 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7203;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7157 = (float(k) + _7142) * 0.083333335816860198974609375;\n        vec3 _7165 = _7140 + (l * (_7157 * len));\n        vec4 _7171 = vec4(_7165, 1.0);\n        float _7176 = dot(fa_mesh_fs_params[28], _7171);\n        if (_7176 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7194 = vec2(dot(fa_mesh_fs_params[26], _7171), dot(fa_mesh_fs_params[27], _7171)) / vec2(_7176);\n        float _7198 = _7194.x * 0.5;\n        float _7199 = _7198 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7203 = (_7194.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7203 = 0.5 - (_7194.y * 0.5);\n        }\n        bool _7219 = _7199 < 0.0;\n        bool _7226;\n        if (!_7219)\n        {\n            _7226 = _7199 >= 1.0;\n        }\n        else\n        {\n            _7226 = _7219;\n        }\n        bool _7233;\n        if (!_7226)\n        {\n            _7233 = _7203 < 0.0;\n        }\n        else\n        {\n            _7233 = _7226;\n        }\n        bool _7240;\n        if (!_7233)\n        {\n            _7240 = _7203 >= 1.0;\n        }\n        else\n        {\n            _7240 = _7233;\n        }\n        if (_7240)\n        {\n            break;\n        }\n        vec4 _7264 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7199, _7203) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7264.w < 0.5)\n        {\n            continue;\n        }\n        float _7282 = (dot(fa_mesh_fs_params[29].xyz, _7165) + fa_mesh_fs_params[29].w) - _7264.x;\n        if ((_7282 > _7129) && (_7282 < _7134))\n        {\n            occ = max(occ, (1.0 - (_7157 * _7157)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7199, 0.5 - _7198), min(_7203, 1.0 - _7203))));\n        }\n    }\n    return 1.0 - (occ * _7115);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7414 = fa_baked_keep(param);\n    if (_7414 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7440 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11564 = _7440.color;\n    float _11565 = _7440.attenuation;\n    float _11566 = _7440.shadow;\n    bool _7444 = shadow_always || fa_light_is_area;\n    bool _7451;\n    if (!_7444)\n    {\n        _7451 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7451 = _7444;\n    }\n    bool _7460;\n    if (!_7451)\n    {\n        _7460 = dot(seen, _7440.direction) > 0.0;\n    }\n    else\n    {\n        _7460 = _7451;\n    }\n    bool _7469;\n    if (!_7460)\n    {\n        _7469 = dot(coat, _7440.direction) > 0.0;\n    }\n    else\n    {\n        _7469 = _7460;\n    }\n    bool _7476;\n    if (_7469)\n    {\n        _7476 = _7440.type == 0;\n    }\n    else\n    {\n        _7476 = _7469;\n    }\n    if (_7476 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7440.direction;\n        float _7487 = fa_shadow_factor(param_5, param_6);\n        _11566 = _7487;\n        _11564 *= _7487;\n    }\n    else\n    {\n        bool _7502;\n        if (_7469)\n        {\n            _7502 = _7440.type != 0;\n        }\n        else\n        {\n            _7502 = _7469;\n        }\n        bool _7508;\n        if (_7502)\n        {\n            _7508 = _11565 > 0.0;\n        }\n        else\n        {\n            _7508 = _7502;\n        }\n        if (_7508)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7440.direction;\n            float _7527 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11566 = _7527;\n            _11564 *= _7527;\n        }\n    }\n    bool _7541;\n    if (_7469)\n    {\n        _7541 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7541 = _7469;\n    }\n    bool _7547;\n    if (_7541)\n    {\n        _7547 = _11565 > 0.0;\n    }\n    else\n    {\n        _7547 = _7541;\n    }\n    if (_7547)\n    {\n        float _7554;\n        if (_7440.type == 0)\n        {\n            _7554 = 1000000000.0;\n        }\n        else\n        {\n            _7554 = _7440._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7440.direction;\n        float param_18 = _7554;\n        float _7572 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11566 *= _7572;\n        _11564 *= _7572;\n    }\n    float _7585 = _11565;\n    float _7586 = _7585 * _7414;\n    _11565 = _7586;\n    vec3 _7590 = _11564;\n    vec3 _7591 = _7590 * _7414;\n    _11564 = _7591;\n    return LightSample(_7440.direction, _7591, _7586, _11566, _7440._distance, _7440.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4684 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4687;\n            if (_4684 == 0)\n            {\n                _4687 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4695;\n                if (_4684 == 1)\n                {\n                    _4695 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4703;\n                    if (_4684 == 2)\n                    {\n                        _4703 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4711;\n                        if (_4684 == 3)\n                        {\n                            _4711 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4721 = bvec3(_4684 == 4);\n                            _4711 = vec3(_4721.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4721.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4721.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4703 = _4711;\n                    }\n                    _4695 = _4703;\n                }\n                _4687 = _4695;\n            }\n            paint = mix(_4687, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4743 = int(fa_shadows[25].x + 0.5);\n    float _4753 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4756 = _4743 > 0;\n    bool _4765;\n    if (_4756)\n    {\n        int param = _4743 - 1;\n        _4765 = _4753 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4765 = _4756;\n    }\n    if (_4765)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4769 = _4743 > 1;\n        bool _4776;\n        if (_4769)\n        {\n            _4776 = _4753 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4776 = _4769;\n        }\n        if (_4776)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4780 = _4743 > 2;\n        bool _4787;\n        if (_4780)\n        {\n            _4787 = _4753 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4787 = _4780;\n        }\n        if (_4787)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4791 = _4743 > 3;\n        bool _4798;\n        if (_4791)\n        {\n            _4798 = _4753 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4798 = _4791;\n        }\n        if (_4798)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10369 = int(fa_pv_info.x + 0.5);\n    vec3 _10373;\n    if (_10369 == 0)\n    {\n        _10373 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10380;\n        if (_10369 == 1)\n        {\n            _10380 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10390 = bvec3(_10369 == 2);\n            _10380 = vec3(_10390.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10390.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10390.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10373 = _10380;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10373 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7673 = ivec2(frag) & ivec2(3);\n    int _7676 = _7673.x;\n    int _7679 = _7673.y;\n    int _7680 = _7679 & 1;\n    int _7693 = _7679 >> 1;\n    return (float((4 * ((2 * ((_7676 & 1) ^ _7680)) + _7680)) + ((2 * ((_7676 >> 1) ^ _7693)) + _7693)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7716 = fa_mesh_fs_params[54].z > 0.5;\n    if (_7716)\n    {\n        vec3 param = c;\n        vec3 _7721 = fa_linear_to_srgb(param);\n        c = _7721;\n    }\n    float _7726 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _7731;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _7741;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _7741 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _7741 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7741, 0.0);\n        _7731 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7731 = 0.5;\n    }\n    c = floor((c * _7726) + vec3(_7731)) / vec3(_7726);\n    if (_7716)\n    {\n        vec3 param_2 = c;\n        vec3 _7771 = fa_srgb_to_linear(param_2);\n        c = _7771;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11125 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11125 = -_11125;\n    }\n    vec2 param = fa_uv;\n    vec2 _10622 = fa_retro_uv(param);\n    bool _10629 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10637;\n    if (_10629)\n    {\n        _10637 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10637 = _10629;\n    }\n    vec4 _10638;\n    if (_10637)\n    {\n        _10638 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10638 = fa_mesh_fs_params[0];\n    }\n    vec3 _10650 = normalize(_10638.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11125, fa_world_tangent, _10622, fa_vertex_color, _10650, gl_FrontFacing);\n    Surface _10658 = fa_standard_surface(param_2);\n    vec3 _11164 = _10658.albedo;\n    float _11165 = _10658.alpha;\n    vec3 _11166 = _10658.normal;\n    float _11167 = _10658.metallic;\n    float _11168 = _10658.roughness;\n    float _11169 = _10658.occlusion;\n    vec3 _11170 = _10658.emission;\n    float _11171 = _10658.clearcoat;\n    float _11172 = _10658.clearcoat_roughness;\n    vec3 _11173 = _10658.sheen_color;\n    float _11174 = _10658.sheen_roughness;\n    float _11175 = _10658.anisotropy;\n    float _11176 = _10658.anisotropy_rotation;\n    float _11177 = _10658.specular;\n    float _11178 = _10658.ior;\n    vec3 _11179 = _10658.specular_color;\n    float _11180 = _10658.transmission;\n    float _11181 = _10658.thickness;\n    vec3 _11182 = _10658.attenuation_color;\n    float _11183 = _10658.attenuation_distance;\n    float _11184 = _10658.hair;\n    float _11185 = _10658.hair_shift;\n    float _11186 = _10658.hair_secondary_shift;\n    vec3 _11187 = _10658.hair_secondary_color;\n    float _11188 = _10658.hair_wrap;\n    vec2 _11189 = _10658.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11125, fa_world_tangent, _10622, fa_vertex_color, _10650, gl_FrontFacing);\n    Surface param_4 = _10658;\n    surface(param_3, param_4);\n    _11164 = param_4.albedo;\n    _11165 = param_4.alpha;\n    _11166 = param_4.normal;\n    _11167 = param_4.metallic;\n    _11168 = param_4.roughness;\n    _11169 = param_4.occlusion;\n    _11170 = param_4.emission;\n    _11171 = param_4.clearcoat;\n    _11172 = param_4.clearcoat_roughness;\n    _11173 = param_4.sheen_color;\n    _11174 = param_4.sheen_roughness;\n    _11175 = param_4.anisotropy;\n    _11176 = param_4.anisotropy_rotation;\n    _11177 = param_4.specular;\n    _11178 = param_4.ior;\n    _11179 = param_4.specular_color;\n    _11180 = param_4.transmission;\n    _11181 = param_4.thickness;\n    _11182 = param_4.attenuation_color;\n    _11183 = param_4.attenuation_distance;\n    _11184 = param_4.hair;\n    _11185 = param_4.hair_shift;\n    _11186 = param_4.hair_secondary_shift;\n    _11187 = param_4.hair_secondary_color;\n    _11188 = param_4.hair_wrap;\n    _11189 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11125;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11164 = param_7;\n    _11166 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11164, _11165, _11166, _11167, _11168, _11169, _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189);\n        vec3 param_10 = _11125;\n        fa_apply_weather(param_9, param_10);\n        _11164 = param_9.albedo;\n        _11165 = param_9.alpha;\n        _11166 = param_9.normal;\n        _11167 = param_9.metallic;\n        _11168 = param_9.roughness;\n        _11169 = param_9.occlusion;\n        _11170 = param_9.emission;\n        _11171 = param_9.clearcoat;\n        _11172 = param_9.clearcoat_roughness;\n        _11173 = param_9.sheen_color;\n        _11174 = param_9.sheen_roughness;\n        _11175 = param_9.anisotropy;\n        _11176 = param_9.anisotropy_rotation;\n        _11177 = param_9.specular;\n        _11178 = param_9.ior;\n        _11179 = param_9.specular_color;\n        _11180 = param_9.transmission;\n        _11181 = param_9.thickness;\n        _11182 = param_9.attenuation_color;\n        _11183 = param_9.attenuation_distance;\n        _11184 = param_9.hair;\n        _11185 = param_9.hair_shift;\n        _11186 = param_9.hair_secondary_shift;\n        _11187 = param_9.hair_secondary_color;\n        _11188 = param_9.hair_wrap;\n        _11189 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11164;\n    }\n    else\n    {\n        vec3 _10709 = _11166;\n        vec3 _10710 = normalize(_10709);\n        bool _10716 = fa_mesh_fs_params[53].z > 0.5;\n        bool _10722;\n        if (_10716)\n        {\n            _10722 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _10722 = _10716;\n        }\n        if (_10722)\n        {\n            vec3 param_11 = _10710;\n            vec3 param_12 = _10650;\n            fa_pv_apply(param_11, param_12);\n        }\n        _11166 = _10710;\n        vec3 param_13 = _10710;\n        SurfaceInput param_14 = SurfaceInput(fa_world_pos, _11125, fa_world_tangent, _10622, fa_vertex_color, _10650, gl_FrontFacing);\n        Surface param_15 = Surface(_11164, _11165, _11166, _11167, _11168, _11169, _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189);\n        vec3 param_16 = fa_indirect_diffuse(param_13);\n        vec3 lit = ambient(param_14, param_15, param_16);\n        int _10745 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _10745; ln++)\n        {\n            int param_17 = ln;\n            int _10758 = fa_cl_light(param_17);\n            int param_18 = _10758;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _10758;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _11125;\n            vec3 param_22 = _11125;\n            vec3 param_23 = _11125;\n            bool param_24 = true;\n            LightSample _10779 = fa_light_shadowed(param_19, param_20, param_21, param_22, param_23, param_24);\n            SurfaceInput param_25 = SurfaceInput(fa_world_pos, _11125, fa_world_tangent, _10622, fa_vertex_color, _10650, gl_FrontFacing);\n            Surface param_26 = Surface(_11164, _11165, _11166, _11167, _11168, _11169, _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189);\n            LightSample param_27 = _10779;\n            lit += light(param_25, param_26, param_27);\n        }\n        result = lit;\n    }\n    vec3 _10794 = result;\n    vec3 _10795 = _10794 + _11170;\n    result = _10795;\n    vec3 param_28 = _10795;\n    vec3 param_29 = fa_world_pos;\n    vec3 _10801 = fa_shadow_debug(param_28, param_29);\n    result = _10801;\n    vec3 param_30 = _10801;\n    result = fa_pv_debug(param_30);\n    bool _10807 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10814;\n    if (!_10807)\n    {\n        _10814 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10814 = _10807;\n    }\n    if (_10814)\n    {\n        bool _10830;\n        if (_10629)\n        {\n            _10830 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _10830 = _10629;\n        }\n        vec4 _10831;\n        if (_10830)\n        {\n            _10831 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _10831 = fa_mesh_fs_params[0];\n        }\n        vec3 _10841 = fa_world_pos - _10831.xyz;\n        float _10847 = dot(_10841, fa_mesh_fs_params[9].xyz);\n        bool _10851 = fa_mesh_fs_params[9].w > 0.5;\n        float _10852;\n        if (_10851)\n        {\n            _10852 = _10847;\n        }\n        else\n        {\n            _10852 = length(_10841);\n        }\n        float _10864 = _10852 - fa_mesh_fs_params[8].x;\n        if (_10864 > 0.0)\n        {\n            float _10873 = fa_mesh_fs_params[7].w * _10864;\n            float tau = _10873 * _10873;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10889;\n                if (_10851)\n                {\n                    _10889 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10847);\n                }\n                else\n                {\n                    bool _10909;\n                    if (_10629)\n                    {\n                        _10909 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _10909 = _10629;\n                    }\n                    vec4 _10910;\n                    if (_10909)\n                    {\n                        _10910 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _10910 = fa_mesh_fs_params[0];\n                    }\n                    _10889 = _10910.y;\n                }\n                float _10929 = mix(_10889, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10852, 0.0, 1.0));\n                float _10933 = fa_world_pos.y - _10929;\n                float _10938 = _10929 - fa_mesh_fs_params[8].z;\n                float _10943 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10946 = _10938 <= 0.0;\n                bool _10947 = !_10946;\n                bool _10953;\n                if (_10947)\n                {\n                    _10953 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10953 = _10946;\n                }\n                float _10954;\n                if (_10953)\n                {\n                    _10954 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10954 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10938, 80.0));\n                }\n                bool _10981;\n                if (_10947)\n                {\n                    _10981 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10981 = _10946;\n                }\n                float _10982;\n                if (_10981)\n                {\n                    _10982 = fa_mesh_fs_params[8].y * _10938;\n                }\n                else\n                {\n                    _10982 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10938, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11007 = _10943 <= 0.0;\n                bool _11014;\n                if (!_11007)\n                {\n                    _11014 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11014 = _11007;\n                }\n                float _11015;\n                if (_11014)\n                {\n                    _11015 = fa_mesh_fs_params[8].y * _10943;\n                }\n                else\n                {\n                    _11015 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10943, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11042;\n                if (abs(_10933) < 0.001000000047497451305389404296875)\n                {\n                    _11042 = _10954;\n                }\n                else\n                {\n                    _11042 = (_11015 - _10982) / _10933;\n                }\n                tau += (_10864 * max(_11042, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10852 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_31 = result;\n        vec3 _11112 = fa_retro_depth(param_31);\n        result = _11112;\n    }\n    fa_frag_color = vec4(result, _11165);\n}\n\n",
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
            "inst_name": "_713",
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
            "inst_name": "_2400",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
            "inst_name": "_713",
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
            "inst_name": "_2400",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
            "inst_name": "_713",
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
            "inst_name": "_2400",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
            "inst_name": "_713",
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
            "inst_name": "_2400",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _209;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    vec3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    vec3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    vec3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _262 = fa_tex_fix(param_2, param_3);\n    vec4 _1024 = base_t;\n    _1024.x = _262.x;\n    _1024.y = _262.y;\n    _1024.z = _262.z;\n    base_t = _1024;\n    vec4 _278 = (_1024 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _967 = i.world_normal;\n    vec2 _990 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _317 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_317 * 2.0) - vec3(1.0);\n        bool _325 = fa_mesh_fs_params[57].w > 0.5;\n        bool _332;\n        if (_325)\n        {\n            _332 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _990 = m.xy;\n        }\n        else\n        {\n            vec3 _341 = m;\n            vec2 _343 = _341.xy * fa_mesh_fs_params[6].x;\n            vec3 _1032 = _341;\n            _1032.x = _343.x;\n            _1032.y = _343.y;\n            m = _1032;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1032;\n            _967 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _374 = fa_tex_fix(param_12, param_13);\n    vec4 _1035 = mrt;\n    _1035.x = _374.x;\n    _1035.y = _374.y;\n    _1035.z = _374.z;\n    mrt = _1035;\n    vec4 _406 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _450 = fa_tex_fix(param_20, param_21);\n    float _972 = fa_mesh_fs_params[20].x;\n    float _973 = fa_mesh_fs_params[20].y;\n    float _976 = fa_mesh_fs_params[20].z;\n    float _975 = fa_mesh_fs_params[21].w;\n    float _978 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _972 *= _418.y;\n            _973 *= _418.z;\n            _975 *= _406.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _976 *= mrt.x;\n            _978 *= mrt.w;\n        }\n    }\n    return Surface(_278.xyz, _278.w, _967, clamp(fa_mesh_fs_params[5].x * _374.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _374.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_418.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _450), _972, _973, fa_mesh_fs_params[21].xyz, _975, _976, fa_mesh_fs_params[20].w, _978, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _990);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _838 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _838 = -_838;\n    }\n    vec2 param = fa_uv;\n    vec2 _620 = fa_retro_uv(param);\n    bool _628 = fa_mesh_fs_params[65].x > 0.0;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    vec4 _637;\n    if (_636)\n    {\n        _637 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _637 = fa_mesh_fs_params[0];\n    }\n    vec3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _838, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _838, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _665 = normalize(param_3.normal);\n    vec3 _680 = normalize(vec3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    vec2 e = _680.xy / vec2((abs(_680.x) + abs(_680.y)) + abs(_692));\n    if (_692 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
