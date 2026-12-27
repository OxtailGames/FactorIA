{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
  "slang": "glsl430",
  "params": [
    "speed"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _206 = cross(model[1].xyz, model[2].xyz);\n    float _210 = (dot(model[0].xyz, _206) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_206 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _210, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _210), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _436 = _294.uv;\n    VertexData param_6 = _294;\n    vertex(param_6);\n    _436 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _325 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _325;\n    vec4 param_7 = _325;\n    vec4 _328 = fa_retro_snap(param_7);\n    clip = _328;\n    vec2 param_8 = _436;\n    vec4 param_9 = _328;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7017[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[67];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10287;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _10287 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10287 = uv;\n    }\n    return _10287;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1881 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1888;\n    if (!_1881)\n    {\n        _1888 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1888 = _1881;\n    }\n    bool _1896;\n    if (!_1888)\n    {\n        _1896 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1896 = _1888;\n    }\n    bool _1903;\n    if (!_1896)\n    {\n        _1903 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1903 = _1896;\n    }\n    bool _1910;\n    if (!_1903)\n    {\n        _1910 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1910 = _1903;\n    }\n    if (_1910)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1920 = vec4(world_pos, 1.0);\n    float _1926 = dot(fa_mesh_fs_params[16], _1920);\n    if (!(_1926 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1948 = vec2(dot(fa_mesh_fs_params[14], _1920), dot(fa_mesh_fs_params[15], _1920)) / vec2(_1926);\n    int _1952 = int(fa_mesh_fs_params[18].x);\n    int _1956 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1956) + clamp(int(floor(((_1948.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1956 - 1)) * _1952)) + clamp(int(floor(((_1948.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1952 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2032 = fa_cluster_texel(param);\n    return ivec2(int(_2032.x), int(_2032.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8999 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9002 = fwidth(_8999);\n    bool _9005 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9012;\n    if (!_9005)\n    {\n        _9012 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9012 = _9005;\n    }\n    if (_9012)\n    {\n        fa_rt_slope = min(1.5 * _9002, 0.100000001490116119384765625 * _8999);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9027 = fa_cluster_lookup(param);\n    fa_cl_slot = _9027.x;\n    fa_cl_local = _9027.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10271 = fa_linear_to_srgb(param);\n        c = _10271;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10279 = fa_srgb_to_linear(param_1);\n            c = _10279;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _732;\n    if (i.front_facing)\n    {\n        _732 = i.world_normal;\n    }\n    else\n    {\n        _732 = -i.world_normal;\n    }\n    vec3 _756 = normalize(i.world_tangent.xyz - (_732 * dot(_732, i.world_tangent.xyz)));\n    vec3 _783 = normalize(((_756 * m.x) + ((cross(_732, _756) * i.world_tangent.w) * m.y)) + (_732 * m.z));\n    vec3 _786;\n    if (i.front_facing)\n    {\n        _786 = _783;\n    }\n    else\n    {\n        _786 = -_783;\n    }\n    return _786;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _10433 = fa_tex_fix(param_2, param_3);\n    vec4 _15327 = base_t;\n    _15327.x = _10433.x;\n    _15327.y = _10433.y;\n    _15327.z = _10433.z;\n    base_t = _15327;\n    vec4 _10447 = (_15327 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _14987 = i.world_normal;\n    vec2 _15010 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _10482 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_10482 * 2.0) - vec3(1.0);\n        bool _10489 = fa_mesh_fs_params[58].w > 0.5;\n        bool _10496;\n        if (_10489)\n        {\n            _10496 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _10496 = _10489;\n        }\n        if (_10496)\n        {\n            _15010 = m.xy;\n        }\n        else\n        {\n            vec3 _10505 = m;\n            vec2 _10507 = _10505.xy * fa_mesh_fs_params[6].x;\n            vec3 _15335 = _10505;\n            _15335.x = _10507.x;\n            _15335.y = _10507.y;\n            m = _15335;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _15335;\n            _14987 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _10537 = fa_tex_fix(param_12, param_13);\n    vec4 _15338 = mrt;\n    _15338.x = _10537.x;\n    _15338.y = _10537.y;\n    _15338.z = _10537.z;\n    mrt = _15338;\n    vec4 _10567 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10567.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10578 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10610 = fa_tex_fix(param_20, param_21);\n    float _14992 = fa_mesh_fs_params[20].x;\n    float _14993 = fa_mesh_fs_params[20].y;\n    float _14996 = fa_mesh_fs_params[20].z;\n    float _14995 = fa_mesh_fs_params[21].w;\n    float _14998 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _14992 *= _10578.y;\n            _14993 *= _10578.z;\n            _14995 *= _10567.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _14996 *= mrt.x;\n            _14998 *= mrt.w;\n        }\n    }\n    return Surface(_10447.xyz, _10447.w, _14987, clamp(fa_mesh_fs_params[5].x * _10537.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10537.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10578.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10610), _14992, _14993, fa_mesh_fs_params[21].xyz, _14995, _14996, fa_mesh_fs_params[20].w, _14998, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _15010);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2112 = rect.zw - rect.xy;\n    vec2 _2116 = _2112 * atlas;\n    vec2 _2120 = ddx * _2116;\n    vec2 _2124 = ddy * _2116;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2112), clamp(0.5 * log2(max(max(dot(_2120, _2120), dot(_2124, _2124)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2157 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2164;\n    if (!_2157)\n    {\n        _2164 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2164 = _2157;\n    }\n    if (_2164)\n    {\n        return;\n    }\n    vec3 _2170 = dFdx(world_pos);\n    vec3 _2173 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2177 = fa_cluster_texel(param);\n    int _2181 = int(_2177.w);\n    if (_2181 < 1)\n    {\n        return;\n    }\n    int _2191 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2191;\n    vec4 _2195 = fa_light_texel(param_1);\n    vec2 _2198 = _2195.yz;\n    int _2202 = int(_2195.w);\n    int param_2 = _2191 + 1;\n    vec4 _2207 = fa_light_texel(param_2);\n    float _2208 = _2207.x;\n    int _2214 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2218 = int(_2177.z);\n    vec3 _2483;\n    for (int k = 0; k < _2181; k++)\n    {\n        int _2231 = _2218 + k;\n        int param_3 = _2202 + (_2231 >> 2);\n        int _2248 = (_2191 + 2) + (int(fa_light_texel(param_3)[_2231 & 3]) * 7);\n        int param_4 = _2248 + 6;\n        vec4 _2253 = fa_light_texel(param_4);\n        if (((int(_2253.w + 0.5) >> _2214) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2248;\n        vec4 _2268 = fa_light_texel(param_5);\n        int param_6 = _2248 + 1;\n        vec4 _2273 = fa_light_texel(param_6);\n        int param_7 = _2248 + 2;\n        vec4 _2278 = fa_light_texel(param_7);\n        vec3 _2281 = _2268.xyz;\n        float _2286 = dot(_2281, world_pos) + _2268.w;\n        vec3 _2288 = _2273.xyz;\n        float _2293 = dot(_2288, world_pos) + _2273.w;\n        vec3 _2295 = _2278.xyz;\n        float _2300 = dot(_2295, world_pos) + _2278.w;\n        bool _2305 = abs(_2286) > 0.5;\n        bool _2313;\n        if (!_2305)\n        {\n            _2313 = abs(_2293) > 0.5;\n        }\n        else\n        {\n            _2313 = _2305;\n        }\n        bool _2321;\n        if (!_2313)\n        {\n            _2321 = abs(_2300) > 0.5;\n        }\n        else\n        {\n            _2321 = _2313;\n        }\n        if (_2321)\n        {\n            continue;\n        }\n        float _2336 = clamp(dot(geo_normal, normalize(_2295)) * _2253.z, 0.0, 1.0);\n        if (_2336 <= 0.0)\n        {\n            continue;\n        }\n        float _2356 = (clamp((0.5 - abs(_2300)) * 10.0, 0.0, 1.0) * _2336) * _2253.x;\n        vec2 _2364 = vec2(_2286 + 0.5, 0.5 - _2293);\n        vec2 _2374 = vec2(dot(_2281, _2170), dot(_2288, _2170));\n        vec2 _2384 = vec2(dot(_2281, _2173), dot(_2288, _2173));\n        int param_8 = _2248 + 5;\n        vec4 _2389 = fa_light_texel(param_8);\n        int param_9 = _2248 + 3;\n        vec4 _2394 = fa_light_texel(param_9);\n        int param_10 = _2248 + 4;\n        vec4 _2399 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2389.xyz;\n        bool _2409 = _2394.z > _2394.x;\n        if (_2409)\n        {\n            vec4 param_11 = _2394;\n            vec2 param_12 = _2364;\n            vec2 param_13 = _2198;\n            vec2 param_14 = _2374;\n            vec2 param_15 = _2384;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2208 > 0.5) && (_2208 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2435 = fa_dc_to_linear(param_16);\n                vec4 _15088 = tx;\n                _15088.x = _2435.x;\n                _15088.y = _2435.y;\n                _15088.z = _2435.z;\n                tx = _15088;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2356 * tex_a) * _2389.w, 0.0, 1.0)));\n        if (_2399.z > _2399.x)\n        {\n            vec4 param_17 = _2399;\n            vec2 param_18 = _2364;\n            vec2 param_19 = _2198;\n            vec2 param_20 = _2374;\n            vec2 param_21 = _2384;\n            vec4 _2479 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2208 > 1.5)\n            {\n                vec3 param_22 = _2479.xyz;\n                vec3 _2489 = fa_dc_to_srgb(param_22);\n                _2483 = _2489;\n            }\n            else\n            {\n                _2483 = _2479.xyz;\n            }\n            vec3 _2498 = (_2483 * 2.0) - vec3(1.0);\n            vec2 _2503 = _2498.xy * _2253.y;\n            vec3 _2525 = (normalize(_2281) * _2503.x) + (normalize(_2288) * _2503.y);\n            vec3 _2528 = normalize(normal);\n            normal = normalize(mix(_2528, normalize((_2528 * max(_2498.z, 0.0500000007450580596923828125)) + (_2525 - (_2528 * dot(_2528, _2525)))), vec3(clamp(_2356 * (_2409 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10939 = ix < org.x;\n    bool _10948;\n    if (!_10939)\n    {\n        _10948 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10948 = _10939;\n    }\n    bool _10956;\n    if (!_10948)\n    {\n        _10956 = iz < org.y;\n    }\n    else\n    {\n        _10956 = _10948;\n    }\n    bool _10965;\n    if (!_10956)\n    {\n        _10965 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10965 = _10956;\n    }\n    if (_10965)\n    {\n        return 0.0;\n    }\n    int _10975 = ((ix & 31) * 32) + (iz & 31);\n    int _10980 = base + (_10975 >> 2);\n    vec4 _10991 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10980 & 1023, _10980 >> 10), 0);\n    int _10994 = _10975 & 3;\n    float _10998;\n    if (_10994 == 0)\n    {\n        _10998 = _10991.x;\n    }\n    else\n    {\n        float _11006;\n        if (_10994 == 1)\n        {\n            _11006 = _10991.y;\n        }\n        else\n        {\n            float _11014;\n            if (_10994 == 2)\n            {\n                _11014 = _10991.z;\n            }\n            else\n            {\n                _11014 = _10991.w;\n            }\n            _11006 = _11014;\n        }\n        _10998 = _11006;\n    }\n    return float(y < (_10998 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[63].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11044 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11049 = _11044.xz - vec2(0.5);\n    vec2 _11052 = floor(_11049);\n    vec2 _11056 = _11049 - _11052;\n    int _11060 = int(_11052.x);\n    int _11064 = int(_11052.y);\n    int _11068 = int(fa_mesh_fs_params[63].x);\n    ivec2 _11076 = ivec2(int(fa_mesh_fs_params[63].y), int(fa_mesh_fs_params[63].z));\n    int param = _11060;\n    int param_1 = _11064;\n    float _11084 = _11044.y;\n    float param_2 = _11084;\n    int param_3 = _11068;\n    ivec2 param_4 = _11076;\n    int _11092 = _11060 + 1;\n    int param_5 = _11092;\n    int param_6 = _11064;\n    float param_7 = _11084;\n    int param_8 = _11068;\n    ivec2 param_9 = _11076;\n    int _11106 = _11064 + 1;\n    int param_10 = _11060;\n    int param_11 = _11106;\n    float param_12 = _11084;\n    int param_13 = _11068;\n    ivec2 param_14 = _11076;\n    int param_15 = _11092;\n    int param_16 = _11106;\n    float param_17 = _11084;\n    int param_18 = _11068;\n    ivec2 param_19 = _11076;\n    float _11136 = _11056.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11136), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11136), _11056.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[64].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10726 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10736 = _10726 + vec3(dot(_10726, _10726.yzx + vec3(33.3300018310546875)));\n    return fract((_10736.x + _10736.y) * _10736.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10750 = floor(p);\n    vec2 _10753 = fract(p);\n    vec2 _10761 = (_10753 * _10753) * (vec2(3.0) - (_10753 * 2.0));\n    vec2 _10766 = mod(_10750, vec2(period));\n    vec2 _10773 = mod(_10750 + vec2(1.0), vec2(period));\n    vec2 param = _10766;\n    vec2 param_1 = vec2(_10773.x, _10766.y);\n    float _10785 = _10761.x;\n    vec2 param_2 = vec2(_10766.x, _10773.y);\n    vec2 param_3 = _10773;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10785), mix(fa_hash21(param_2), fa_hash21(param_3), _10785), _10761.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10828 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10828 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10836 = xz * 3.0;\n    vec2 _10842 = mod(floor(_10836), vec2(3840.0));\n    vec2 param = _10842 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10860 = fract(_10836) - vec2(0.5);\n    vec2 param_1 = _10842 + vec2(3.0);\n    vec2 param_2 = _10842 + vec2(29.0);\n    vec2 _10878 = _10860 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10842 + vec2(17.0);\n    float _10890 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10893 = length(_10878);\n    float _10898 = _10893 - (_10890 * 0.3499999940395355224609375);\n    return (_10878 / vec2(max(_10893, 9.9999997473787516355514526367188e-05))) * ((sin(_10898 * 70.0) * (((1.0 - _10890) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10898)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10860.x), abs(_10860.y))))) * _10828);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _11152 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _11152;\n    float _11156 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _11156;\n    float _11160 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _11160;\n    if (((_11152 <= 0.0) && (_11156 <= 0.0)) && (_11160 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _11178 = 1.0 - fa_shelter(param);\n    float _11180 = wet;\n    float _11181 = _11180 * _11178;\n    wet = _11181;\n    float _11183 = snow;\n    float _11184 = _11183 * _11178;\n    snow = _11184;\n    float _11186 = pud;\n    float _11187 = _11186 * _11178;\n    pud = _11187;\n    if (((_11181 <= 0.0) && (_11184 <= 0.0)) && (_11187 <= 0.0))\n    {\n        return;\n    }\n    vec3 _11202 = s.normal;\n    float _11206 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_11202).y);\n    float _11209 = s.metallic;\n    float _11211 = 1.0 - clamp(_11209, 0.0, 1.0);\n    float _11215 = 1.0 - _11206;\n    float _11216 = wet * _11215;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11216) * _11211));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _11216);\n    float _11239 = (0.300000011920928955078125 * _11216) * _11211;\n    if (_11239 > s.clearcoat)\n    {\n        s.clearcoat = _11239;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11252;\n    if (pud > 0.0)\n    {\n        _11252 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11252 = 0.0;\n    }\n    if (_11252 > 0.0)\n    {\n        vec2 _11270 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _11270 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_11270 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11303 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11252) * _11215;\n        if (_11303 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_11303));\n            float _11318 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_11318 > 0.0)\n            {\n                vec2 param_5 = _11270;\n                float param_6 = _11318;\n                float param_7 = fa_footprint;\n                vec2 _11330 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_11330.x, 0.0, _11330.y) * _11303);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11303));\n            s.metallic *= (1.0 - _11303);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11303);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11303);\n            s.clearcoat = max(s.clearcoat, _11303);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_11206 * 0.949999988079071044921875));\n    s.metallic *= _11215;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11206);\n    s.clearcoat *= _11215;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _12032 = float(3 << rootLevel);\n    float span = _12032;\n    vec3 _12038 = floor(rel / vec3(_12032));\n    bool _12041 = any(lessThan(_12038, vec3(0.0)));\n    bool _12049;\n    if (!_12041)\n    {\n        _12049 = any(greaterThanEqual(_12038, dims));\n    }\n    else\n    {\n        _12049 = _12041;\n    }\n    if (_12049)\n    {\n        return 0;\n    }\n    int _12069 = int((_12038.x + (dims.x * (_12038.y + (dims.y * _12038.z)))) + 0.5);\n    int param = base + (_12069 / 4);\n    int code = int(fa_light_texel(param)[_12069 & 3]);\n    vec3 org = _12038 * span;\n    int _12087 = rootLevel + 2;\n    for (int k = 0; (k < _12087) && (code > 0); k++)\n    {\n        float _12100 = span;\n        float _12101 = _12100 * 0.5;\n        span = _12101;\n        vec3 _12103 = org;\n        vec3 _12108 = step(_12103 + vec3(_12101), rel);\n        org = _12103 + (_12108 * _12101);\n        int _12126 = int(((_12108.x + (2.0 * _12108.y)) + (4.0 * _12108.z)) + 0.5);\n        int param_1 = (base + code) + (_12126 / 4);\n        code = int(fa_light_texel(param_1)[_12126 & 3]);\n    }\n    int _12143;\n    if (code < 0)\n    {\n        _12143 = -code;\n    }\n    else\n    {\n        _12143 = 0;\n    }\n    return _12143;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6123 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6126 = _6123.x;\n    float _6128 = _6123.z;\n    vec2 e = vec2(_6126, _6128);\n    if (_6123.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6128)) * ((_6126 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6126)) * ((_6128 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _12158 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _12166 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _12174 = fa_light_texel(param_2);\n    float _12178 = max(_12158.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12186 = (fa_world_pos - _12158.xyz) / vec3(_12178);\n    int _12193 = region + int(_12174.x + 0.5);\n    int param_3 = _12193;\n    vec3 param_4 = _12186;\n    vec3 param_5 = _12166.xyz;\n    int param_6 = int(_12166.w + 0.5);\n    int _12207 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_12207 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _12221 = _12186 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _12225 = _12193 + _12207;\n    int param_7 = _12225;\n    vec4 _12227 = fa_light_texel(param_7);\n    bool _12231 = _12227.x < 0.0;\n    int _12234;\n    if (_12231)\n    {\n        _12234 = min(int(_12227.y + 0.5), 8);\n    }\n    else\n    {\n        _12234 = 1;\n    }\n    float _12248 = 0.3257350027561187744140625 * n.y;\n    float _12252 = 0.3257350027561187744140625 * n.z;\n    float _12256 = 0.3257350027561187744140625 * n.x;\n    float _12263 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12270 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12279 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12286 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12299 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _12309 = 8 + int(_12174.w);\n    int _12321;\n    float _12477;\n    float _12490;\n    float _12504;\n    for (int i = 0; i < _12234; i++)\n    {\n        if (_12231)\n        {\n            int param_8 = (_12225 + 1) + (i / 4);\n            _12321 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _12321 = _12207;\n        }\n        vec4 brick = _12227;\n        if (_12231)\n        {\n            int param_9 = _12193 + _12321;\n            brick = fa_light_texel(param_9);\n        }\n        int _12354 = int(brick.x + 0.5);\n        int _12357 = _12354 & 15;\n        float _12361 = float(1 << _12357);\n        bool _12364 = !_12231;\n        bool _12370;\n        if (_12364)\n        {\n            _12370 = (_12354 & 16) != 0;\n        }\n        else\n        {\n            _12370 = _12364;\n        }\n        bool _12374 = (_12354 & 32) != 0;\n        vec3 spot = _12186;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_12231)\n        {\n            vec3 _12383 = spot;\n            vec3 _12392 = clamp(_12383, brick.yzw, brick.yzw + vec3(3.0 * _12361));\n            float _12399 = 1.0 - (length(_12383 - _12392) / _12361);\n            within = _12399;\n            spot = _12392;\n            if (!(_12399 > 0.0))\n            {\n                continue;\n            }\n            float _12409 = 1.0 - within;\n            pull = within / max(_12409 * _12409, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _12178 * _12361;\n            info.x = float(_12357);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _12436 = (spot - brick.yzw) / vec3(_12361);\n        vec3 _12439 = floor(_12436);\n        vec3 _12440 = clamp(_12439, vec3(0.0), vec3(2.0));\n        vec3 _12445 = clamp(_12436 - _12440, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _12309; k++)\n        {\n            float _12463 = float(k & 1);\n            float _12467 = float((k >> 1) & 1);\n            float _12471 = float((k >> 2) & 1);\n            if (_12463 > 0.5)\n            {\n                _12477 = _12445.x;\n            }\n            else\n            {\n                _12477 = 1.0 - _12445.x;\n            }\n            if (_12467 > 0.5)\n            {\n                _12490 = _12445.y;\n            }\n            else\n            {\n                _12490 = 1.0 - _12445.y;\n            }\n            if (_12471 > 0.5)\n            {\n                _12504 = _12445.z;\n            }\n            else\n            {\n                _12504 = 1.0 - _12445.z;\n            }\n            float w = (_12477 * _12490) * _12504;\n            vec3 _12518 = _12440 + vec3(_12463, _12467, _12471);\n            int _12531 = int(((_12518.x + (4.0 * _12518.y)) + (16.0 * _12518.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_12193 + _12321) + 1) + (_12531 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12551 = int(blocks[_12531 & 3]);\n            if (_12551 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_12551 < 0))\n            {\n                continue;\n            }\n            vec2 _12578 = vec2(float(_12551 % 102) * 10.0, 1024.0 + (float(_12551 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_12374)\n            {\n                vec2 param_11 = _12578 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _12601 = ((_12221 - (brick.yzw + (_12518 * _12361))) * _12178) - moved;\n            float _12604 = length(_12601);\n            if (_12604 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _12613 = _12601 / vec3(_12604);\n                float _12620 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_12613, n)) * 0.5);\n                w *= (_12620 * _12620);\n                if (!_12370)\n                {\n                    vec3 param_12 = _12613;\n                    vec2 param_13 = (_12578 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _12641 = fa_gi_fetch(param_13);\n                    float _12648 = min(_12604 / _12174.y, 1.0);\n                    float _12651 = _12641.x;\n                    if (_12648 > _12651)\n                    {\n                        float _12664 = max(_12641.y - (_12651 * _12651), 0.0);\n                        float _12669 = _12648 - _12651;\n                        float _12678 = _12664 / max(_12664 + (_12669 * _12669), 9.9999999600419720025001879548654e-13);\n                        w *= ((_12678 * _12678) * _12678);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _12578 + vec2(0.5, 10.5);\n            vec4 _12698 = fa_gi_fetch(param_14);\n            vec2 param_15 = _12578 + vec2(1.5, 10.5);\n            vec4 _12703 = fa_gi_fetch(param_15);\n            vec2 param_16 = _12578 + vec2(2.5, 10.5);\n            vec4 _12708 = fa_gi_fetch(param_16);\n            vec2 param_17 = _12578 + vec2(3.5, 10.5);\n            vec4 _12713 = fa_gi_fetch(param_17);\n            vec2 param_18 = _12578 + vec2(4.5, 10.5);\n            vec4 _12718 = fa_gi_fetch(param_18);\n            vec2 param_19 = _12578 + vec2(5.5, 10.5);\n            vec4 _12723 = fa_gi_fetch(param_19);\n            vec2 param_20 = _12578 + vec2(6.5, 10.5);\n            here += ((((((((((_12698.xyz * 0.2820948064327239990234375) + (vec3(_12698.w, _12703.xy) * _12248)) + (vec3(_12703.zw, _12708.x) * _12252)) + (_12708.yzw * _12256)) + (_12713.xyz * _12263)) + (vec3(_12713.w, _12718.xy) * _12270)) + (vec3(_12718.zw, _12723.x) * _12279)) + (_12723.yzw * _12286)) + (fa_gi_fetch(param_20).xyz * _12299)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _12814 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_12814 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_12814 / total));\n        weights += _12814;\n        if (_12364 || (_12814 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_12439, vec3(1.0)), 2.0);\n        }\n        if (_12231 && (_12814 > strongest))\n        {\n            strongest = _12814;\n            spacing = _12178 * _12361;\n            info.x = float(_12357);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _12174.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _12888 = !moving;\n    bool _12895;\n    if (_12888)\n    {\n        _12895 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12895 = _12888;\n    }\n    if (_12895)\n    {\n        return;\n    }\n    vec4 _12900 = slot;\n    float _12902 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12900;\n    spacing = _12902;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _12911 = left * layer.w;\n    bool _12914 = !(left > 0.001000000047497451305389404296875);\n    bool _12921;\n    if (!_12914)\n    {\n        _12921 = !(_12911 > 0.0);\n    }\n    else\n    {\n        _12921 = _12914;\n    }\n    if (_12921)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12911);\n    left -= _12911;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _12939 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _12944 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _12944) && (i < 8); i++)\n    {\n        int param = _12939;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _12986 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _12986;\n        if (!(_12986.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12944 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6943 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6951 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6954 = int(_6943);\n    int _6957 = int(_6951);\n    float _6967 = _6951 - float(_6957);\n    int _7021 = (_6954 * 9) + _6957;\n    int _7041 = ((_6954 + 1) * 9) + _6957;\n    return mix(mix(_7017[_7021], _7017[_7021 + 1], _6967), mix(_7017[_7041], _7017[_7041 + 1], _6967), _6943 - float(_6954));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _14896 = false;\n    float _14897 = 1.0;\n    float _14898 = 1.0;\n    float _14899 = 1.0;\n    float _14900 = 0.0;\n    float _14901 = 0.0;\n    float _14902 = 0.0;\n    float _14903 = 0.0;\n    float _14905 = 1.0;\n    bool _14906 = false;\n    vec3 _14907 = vec3(0.0);\n    float _14908 = 1.0;\n    float _14909 = 1.0;\n    float _14910 = 1.0;\n    float _14911 = 0.0;\n    float _14912 = 0.0;\n    vec3 _14913 = vec3(1.0, 0.0, 0.0);\n    vec3 _14914 = vec3(0.0, 0.0, 1.0);\n    float _14915 = 1.0;\n    float _14916 = 1.0;\n    bool _14917 = false;\n    float _14918 = 0.0;\n    vec3 _14919 = vec3(1.0, 0.0, 0.0);\n    float _14920 = 0.0;\n    float _14921 = 0.0;\n    vec3 _14922 = vec3(1.0);\n    float _14923 = 0.0;\n    float _7100 = clamp(s.specular, 0.0, 1.0);\n    float _7104 = clamp(s.ior, 1.0, 3.0);\n    bool _7109 = (_7100 != 1.0) || (_7104 != 1.5);\n    bool _7117;\n    if (!_7109)\n    {\n        _7117 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7117 = _7109;\n    }\n    if (_7117)\n    {\n        float _7125 = (_7104 - 1.0) / (_7104 + 1.0);\n        f0 = mix(min(vec3(_7125 * _7125) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7100, s.albedo, vec3(metallic));\n        _14897 = mix(_7100, 1.0, metallic);\n        _14896 = true;\n    }\n    float _7152 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7152 > 0.0)\n    {\n        float _7160 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _14900 = _7152;\n        _14901 = _7160;\n        float _7167 = _7160 * _7160;\n        _14902 = _7167;\n        _14903 = _7167 * _7167;\n        float _7179 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _14905 = _7179;\n        _14898 = 1.0 - (_7152 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7179, 0.0, 1.0), 5.0))));\n        _14896 = true;\n    }\n    vec3 _7198 = max(s.sheen_color, vec3(0.0));\n    float _7207 = max(_7198.x, max(_7198.y, _7198.z));\n    if (_7207 > 0.0)\n    {\n        float _7215 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _14906 = true;\n        _14907 = _7198;\n        _14908 = _7215;\n        _14909 = _7215 * _7215;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7215;\n        float _7232 = fa_sheen_albedo(param, param_1);\n        _14911 = _7232;\n        _14910 = 1.0 - min(_7207 * _7232, 1.0);\n        _14896 = true;\n    }\n    _14899 = _14898 * _14910;\n    float _7251 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7251 != 0.0)\n    {\n        vec3 _7266 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7266;\n        if (dot(_7266, _7266) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7278 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7278.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7278.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7278.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7282 = t;\n        vec3 _7283 = normalize(_7282);\n        t = _7283;\n        vec3 _7308 = normalize((_7283 * cos(s.anisotropy_rotation)) + ((cross(n, _7283) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14913 = _7308;\n        _14914 = cross(n, _7308);\n        float _7318 = roughness * roughness;\n        float _7324 = mix(_7318, 1.0, _7251 * _7251);\n        bool _7326 = _7251 > 0.0;\n        _14915 = _7326 ? _7324 : _7318;\n        _14916 = _7326 ? _7318 : _7324;\n        _14912 = _7251;\n        _14896 = true;\n    }\n    float _7343 = clamp(s.hair, 0.0, 1.0);\n    if (_7343 > 0.0)\n    {\n        vec3 _7358 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7358;\n        if (dot(_7358, _7358) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7369 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7369.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7369.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7369.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7373 = t_1;\n        vec3 _7374 = normalize(_7373);\n        t_1 = _7374;\n        vec3 _7383 = cross(n, _7374) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14919 = normalize((t_1 * s.hair_flow.x) + (_7383 * s.hair_flow.y));\n        }\n        else\n        {\n            _14919 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7383 * sin(s.anisotropy_rotation)));\n        }\n        _14917 = true;\n        _14918 = _7343;\n        _14920 = clamp(s.hair_shift, -1.0, 1.0);\n        _14921 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14922 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _14923 = clamp(s.hair_wrap, 0.0, 1.0) * _7343;\n        _14896 = true;\n    }\n    return FaLayers(_14896, _14897, _14898, _14899, _14900, _14901, _14902, _14903, i.world_normal, _14905, _14906, _14907, _14908, _14909, _14910, _14911, _14912, _14913, _14914, _14915, _14916, _14917, _14918, _14919, _14920, _14921, _14922, _14923);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6103 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6103;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6755 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6760 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6755 > 0.0005000000237487256526947021484375)\n    {\n        if (_6760)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6755;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6755;\n        }\n    }\n    bool _6810 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6810)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6841 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6841)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6760 || _6810) || _6841)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _11418 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _11423 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _11428 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _11433 = fa_light_texel(param_3);\n    bool _11436 = _11433.z < 0.5;\n    bool _11444;\n    if (!_11436)\n    {\n        _11444 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _11444 = _11436;\n    }\n    if (_11444)\n    {\n        return vec3(0.0);\n    }\n    float _11451 = max(_11418.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11454 = _11423.xyz;\n    vec3 _11458 = _11418.xyz;\n    vec3 _11462 = (fa_world_pos - _11458) / vec3(_11451);\n    vec3 _11471 = min(_11462 + vec3(0.5), (_11454 - vec3(0.5)) - _11462);\n    float _11480 = min(_11471.x, min(_11471.y, _11471.z));\n    if (!(_11480 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11495 = _11454 - vec3(1.0);\n    vec3 _11496 = clamp(_11462, vec3(0.0), _11495);\n    vec3 _11504 = min(floor(_11496), max(_11454 - vec3(2.0), vec3(0.0)));\n    vec3 _11508 = _11496 - _11504;\n    vec3 _11519 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11451));\n    int _11524 = int(_11428.y + 0.5);\n    float _11529 = 0.3257350027561187744140625 * n.y;\n    float _11533 = 0.3257350027561187744140625 * n.z;\n    float _11537 = 0.3257350027561187744140625 * n.x;\n    float _11544 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11551 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11560 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11567 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11580 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11587 = 8 + int(_11433.w);\n    float _11614;\n    float _11627;\n    float _11641;\n    for (int k = 0; k < _11587; k++)\n    {\n        float _11600 = float(k & 1);\n        float _11604 = float((k >> 1) & 1);\n        float _11608 = float((k >> 2) & 1);\n        if (_11600 > 0.5)\n        {\n            _11614 = _11508.x;\n        }\n        else\n        {\n            _11614 = 1.0 - _11508.x;\n        }\n        if (_11604 > 0.5)\n        {\n            _11627 = _11508.y;\n        }\n        else\n        {\n            _11627 = 1.0 - _11508.y;\n        }\n        if (_11608 > 0.5)\n        {\n            _11641 = _11508.z;\n        }\n        else\n        {\n            _11641 = 1.0 - _11508.z;\n        }\n        float _11651 = (_11614 * _11627) * _11641;\n        if (!(_11651 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11664 = min(_11504 + vec3(_11600, _11604, _11608), _11495);\n        int _11684 = int(((_11428.x + _11664.x) + (_11423.x * (_11664.y + (_11423.y * _11664.z)))) + 0.5);\n        vec2 _11698 = vec2(float(_11684 % _11524) * 10.0, 1024.0 + (float(_11684 / _11524) * 11.0));\n        vec2 param_4 = _11698 + vec2(9.5, 10.5);\n        vec4 _11706 = fa_gi_fetch(param_4);\n        bool _11709 = _11706.y < 0.5;\n        bool _11718;\n        if (!_11709)\n        {\n            _11718 = _11706.x > _11433.y;\n        }\n        else\n        {\n            _11718 = _11709;\n        }\n        if (_11718)\n        {\n            continue;\n        }\n        vec3 _11730 = _11519 - (_11458 + (_11664 * _11451));\n        float _11733 = length(_11730);\n        vec3 _11739 = _11730 / vec3(max(_11733, 9.9999997473787516355514526367188e-05));\n        float _11749 = max(9.9999997473787516355514526367188e-05, (dot(-_11739, n) + 1.0) * 0.5);\n        float w = _11651 * (_11749 * _11749);\n        vec3 param_5 = _11739;\n        vec2 param_6 = (_11698 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11768 = fa_gi_fetch(param_6);\n        float _11775 = _11733 / max(_11428.z, 9.9999997473787516355514526367188e-05);\n        float _11778 = _11768.x;\n        if (_11775 > _11778)\n        {\n            float _11791 = max(_11768.y - (_11778 * _11778), 0.0);\n            float _11796 = _11775 - _11778;\n            float _11805 = _11791 / max(_11791 + (_11796 * _11796), 9.9999999600419720025001879548654e-13);\n            w *= ((_11805 * _11805) * _11805);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11698 + vec2(0.5, 10.5);\n        vec2 param_8 = _11698 + vec2(1.5, 10.5);\n        vec2 param_9 = _11698 + vec2(2.5, 10.5);\n        vec2 param_10 = _11698 + vec2(3.5, 10.5);\n        vec2 param_11 = _11698 + vec2(4.5, 10.5);\n        vec2 param_12 = _11698 + vec2(5.5, 10.5);\n        vec2 param_13 = _11698 + vec2(6.5, 10.5);\n        vec2 param_14 = _11698 + vec2(7.5, 10.5);\n        vec2 param_15 = _11698 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11529)) + (fa_gi_fetch(param_9).xyz * _11533)) + (fa_gi_fetch(param_10).xyz * _11537)) + (fa_gi_fetch(param_11).xyz * _11544)) + (fa_gi_fetch(param_12).xyz * _11551)) + (fa_gi_fetch(param_13).xyz * _11560)) + (fa_gi_fetch(param_14).xyz * _11567)) + (fa_gi_fetch(param_15).xyz * _11580)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11480 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11929;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11929 = _11433.x;\n    }\n    else\n    {\n        _11929 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_11428.w * _11929);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _11949 = fa_mesh_fs_params[66].x > 0.0;\n    bool _11957;\n    if (_11949)\n    {\n        _11957 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _11957 = _11949;\n    }\n    vec4 _11958;\n    if (_11957)\n    {\n        _11958 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _11958 = fa_mesh_fs_params[0];\n    }\n    vec3 _11970 = normalize(_11958.xyz - fa_world_pos);\n    int _11975 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11980 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11980) && (k < 8); k++)\n    {\n        int param = _11975 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11970;\n        vec3 _12005 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12010 = param_3 * left;\n        acc += (_12005 * _12010);\n        left -= _12010;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _13323 = 1.0 - fa_pv_cover;\n    float left = _13323;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_13323 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _13338 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _13338;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _13379 = vec4(fa_world_pos, 1.0);\n        vec2 _13398 = vec2(dot(fa_mesh_fs_params[26], _13379), dot(fa_mesh_fs_params[27], _13379)) / vec2(max(dot(fa_mesh_fs_params[28], _13379), 9.9999997473787516355514526367188e-05));\n        float _13407;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _13407 = (_13398.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _13407 = 0.5 - (_13398.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_13398.x * 0.5) + 0.5, _13407) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8929;\n    if (fa_lm.z > 0.5)\n    {\n        _8929 = 0.0;\n    }\n    else\n    {\n        _8929 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8945 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8929 >= 1.0) && (!_8945))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8960 = fa_light_texel(param_1);\n    bool _8975;\n    if (_8945)\n    {\n        _8975 = (int(_8960.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8975 = _8945;\n    }\n    if (_8975)\n    {\n        return 0.0;\n    }\n    bool _8980 = _8929 < 1.0;\n    bool _8986;\n    if (_8980)\n    {\n        _8986 = _8960.w > 0.5;\n    }\n    else\n    {\n        _8986 = _8980;\n    }\n    return _8986 ? _8929 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9248 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9254;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9254 = normalize(_9248);\n    }\n    else\n    {\n        _9254 = normalize(_9248 - world_pos);\n    }\n    vec3 _9269;\n    if (dot(gn, _9254) < 0.0)\n    {\n        _9269 = -gn;\n    }\n    else\n    {\n        _9269 = gn;\n    }\n    return _9269;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1110 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1123 = (c - (ru * hx)) - p;\n        vec3 _1129 = ru * (2.0 * hx);\n        float _1135 = max(dot(_1129, _1129), 9.9999999392252902907785028219223e-09);\n        float _1139 = dot(_1123, _1129);\n        float t = clamp((-_1139) / _1135, 0.0, 1.0);\n        if (_1110)\n        {\n            float _1154 = dot(r, _1129);\n            float _1160 = _1135 - (_1154 * _1154);\n            if (abs(_1160) > (9.9999997473787516355514526367188e-06 * _1135))\n            {\n                t = clamp(((dot(r, _1123) * _1154) - _1139) / _1160, 0.0, 1.0);\n            }\n        }\n        return (p + _1123) + (_1129 * t);\n    }\n    vec3 q = p;\n    float _1192 = dot(r, axis);\n    bool _1200;\n    if (_1110)\n    {\n        _1200 = abs(_1192) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1200 = _1110;\n    }\n    if (_1200)\n    {\n        float _1210 = dot(c - p, axis) / _1192;\n        if (_1210 > 0.0)\n        {\n            q = p + (r * _1210);\n        }\n    }\n    vec3 _1223 = q - c;\n    vec2 xy = vec2(dot(_1223, ru), dot(_1223, uu));\n    if (shape > 0.5)\n    {\n        float _1238 = length(xy);\n        if (_1238 > hx)\n        {\n            xy *= (hx / _1238);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _798 = abs(d);\n    float _800 = _798.x;\n    float _802 = _798.y;\n    bool _803 = _800 >= _802;\n    bool _811;\n    if (_803)\n    {\n        _811 = _800 >= _798.z;\n    }\n    else\n    {\n        _811 = _803;\n    }\n    int _812;\n    if (_811)\n    {\n        _812 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _825;\n        if (_802 >= _798.z)\n        {\n            _825 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _825 = (d.z > 0.0) ? 4 : 5;\n        }\n        _812 = _825;\n    }\n    return _812;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1029 = dot(d, right);\n    float _1033 = dot(d, up);\n    float _1044;\n    if (((_1029 * _1029) + (_1033 * _1033)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1044 = atan(_1033, _1029) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1044 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1044 - floor(_1044)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1276 = fa_light_base(param);\n    bool _1280 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1276;\n    vec4 _1284 = fa_light_texel(param_1);\n    int param_2 = _1276 + 1;\n    vec4 _1289 = fa_light_texel(param_2);\n    float _1292 = _1289.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1302 = _1280 && (_1292 > 2.5);\n    fa_light_is_area = _1302;\n    bool _1304 = _1292 < 0.5;\n    vec3 l;\n    if (_1304)\n    {\n        l = normalize(_1284.xyz);\n        if (_1280)\n        {\n            int param_3 = _1276 + 6;\n            vec4 _1318 = fa_light_texel(param_3);\n            if (_1318.z > 0.5)\n            {\n                int param_4 = _1276 + 4;\n                vec4 _1328 = fa_light_texel(param_4);\n                int param_5 = _1276 + 5;\n                vec4 _1333 = fa_light_texel(param_5);\n                vec2 param_6 = _1318.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1328.xyz) * _1328.w, (-dot(world_pos, _1333.xyz)) * _1333.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1363 = _1284.xyz;\n        vec3 _1365 = _1363 - world_pos;\n        vec3 to_light = _1365;\n        float _1368 = length(_1365);\n        float reach = _1368;\n        bool front = true;\n        if (_1302)\n        {\n            int param_8 = _1276 + 7;\n            reach = max(_1368 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1276 + 4;\n            vec4 _1392 = fa_light_texel(param_9);\n            int param_10 = _1276 + 5;\n            vec4 _1397 = fa_light_texel(param_10);\n            int param_11 = _1276 + 6;\n            vec4 _1402 = fa_light_texel(param_11);\n            float _1403 = _1402.w;\n            int param_12 = _1276 + 2;\n            vec3 _1410 = normalize(fa_light_texel(param_12).xyz);\n            bool _1412 = _1403 > 1.5;\n            bool _1420;\n            if (!_1412)\n            {\n                _1420 = dot(_1410, to_light) < 0.0;\n            }\n            else\n            {\n                _1420 = _1412;\n            }\n            front = _1420;\n            vec3 r = vec3(0.0);\n            bool _1426 = fa_mesh_fs_params[66].x > 0.0;\n            bool _1437;\n            if (_1426)\n            {\n                _1437 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n            }\n            else\n            {\n                _1437 = _1426;\n            }\n            vec4 _1438;\n            if (_1437)\n            {\n                _1438 = fa_mesh_fs_params[65];\n            }\n            else\n            {\n                _1438 = fa_mesh_fs_params[0];\n            }\n            vec3 _1451 = _1438.xyz - world_pos;\n            bool _1455 = dot(n, n) > 0.5;\n            bool _1463;\n            if (_1455)\n            {\n                _1463 = dot(_1451, _1451) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1463 = _1455;\n            }\n            if (_1463)\n            {\n                r = reflect(-normalize(_1451), normalize(n));\n            }\n            vec3 param_13 = _1363;\n            vec3 param_14 = _1410;\n            vec3 param_15 = _1392.xyz;\n            vec3 param_16 = _1397.xyz;\n            float param_17 = _1392.w;\n            float param_18 = _1397.w;\n            float param_19 = _1403;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1499 = length(to_light);\n        dist = _1499;\n        l = to_light / vec3(max(_1499, 9.9999997473787516355514526367188e-05));\n        float _1513 = reach / max(_1284.w, 0.001000000047497451305389404296875);\n        float _1519 = clamp(1.0 - (_1513 * _1513), 0.0, 1.0);\n        float _1521;\n        if (front)\n        {\n            _1521 = _1519 * _1519;\n        }\n        else\n        {\n            _1521 = 0.0;\n        }\n        atten = _1521;\n        bool _1532 = _1292 < 2.5;\n        if ((_1292 > 1.5) && _1532)\n        {\n            int param_22 = _1276 + 2;\n            vec4 _1540 = fa_light_texel(param_22);\n            float _1550 = _1540.w;\n            int param_23 = _1276 + 3;\n            vec4 _1555 = fa_light_texel(param_23);\n            float _1556 = _1555.x;\n            float cos_inner = _1556;\n            if (_1556 > 1.5)\n            {\n                cos_inner = mix(_1550, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1550, cos_inner, dot(-l, normalize(_1540.xyz)));\n        }\n        if (_1280 && (_1292 < 1.5))\n        {\n            int param_24 = _1276 + 6;\n            vec4 _1580 = fa_light_texel(param_24);\n            if (_1580.z > 0.5)\n            {\n                vec3 _1588 = -to_light;\n                int param_25 = _1276 + 4;\n                int param_26 = _1276 + 5;\n                vec3 _1602 = fa_light_texel(param_25).xyz;\n                vec3 _1606 = fa_light_texel(param_26).xyz;\n                vec3 _1615 = vec3(dot(_1588, _1602), dot(_1588, _1606), dot(_1588, cross(_1602, _1606)));\n                vec3 param_27 = _1615;\n                int _1619 = fa_cube_face(param_27);\n                int param_28 = _1619;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1646 = vec2(dot(_1615, cross(param_29, param_30)), dot(_1615, param_30)) / vec2(max(dot(_1615, param_29), 9.9999997473787516355514526367188e-05));\n                int _1650 = _1619 / 3;\n                vec2 param_31 = _1580.xy + (vec2(float(_1619 - (_1650 * 3)), float(_1650)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1646.x), 0.5 - (0.5 * _1646.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1276 + 7;\n            vec4 _1680 = fa_light_texel(param_33);\n            if (_1680.z > 0.5)\n            {\n                int param_34 = _1276 + 2;\n                int param_35 = _1276 + 4;\n                int param_36 = _1276 + 5;\n                vec2 param_37 = _1680.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1280 && _1532)\n            {\n                int param_42 = _1276 + 6;\n                vec4 _1727 = fa_light_texel(param_42);\n                int param_43 = _1276 + 7;\n                vec4 _1732 = fa_light_texel(param_43);\n                bool _1735 = _1727.z > 0.5;\n                bool _1742;\n                if (!_1735)\n                {\n                    _1742 = _1732.z > 0.5;\n                }\n                else\n                {\n                    _1742 = _1735;\n                }\n                if (_1742)\n                {\n                    int param_44 = _1276 + 2;\n                    vec4 _1749 = fa_light_texel(param_44);\n                    vec3 _1753 = normalize(_1749.xyz);\n                    int param_45 = _1276 + 4;\n                    vec4 _1758 = fa_light_texel(param_45);\n                    int param_46 = _1276 + 5;\n                    vec4 _1763 = fa_light_texel(param_46);\n                    if (_1735)\n                    {\n                        vec3 _1771 = -to_light;\n                        float _1778 = _1749.w;\n                        float _1794 = 0.5 / max(dot(_1771, _1753) * (sqrt(max(1.0 - (_1778 * _1778), 0.0)) / max(_1778, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1727.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1771, _1758.xyz) * _1794), 0.5 - (dot(_1771, _1763.xyz) * _1794));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1732.z > 0.5)\n                    {\n                        vec2 param_49 = _1732.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1753;\n                        vec3 param_52 = _1758.xyz;\n                        vec3 param_53 = _1763.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _14884 = _1289.xyz * atten;\n    if (_1280)\n    {\n        _14884 *= fa_light_tint;\n    }\n    int _1863;\n    if (_1304)\n    {\n        _1863 = 0;\n    }\n    else\n    {\n        _1863 = ((_1292 > 1.5) && (_1292 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _14884, atten, 1.0, dist, _1863);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2607;\n    if (i == 0)\n    {\n        _2607 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2625;\n        if (i == 1)\n        {\n            _2625 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2633;\n            if (i == 2)\n            {\n                _2633 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2633 = fa_shadows[24].w;\n            }\n            _2625 = _2633;\n        }\n        _2607 = _2625;\n    }\n    return _2607;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3075 = fa_vsm_texel(param);\n    int _3078 = entry & 3;\n    float _3081;\n    if (_3078 == 0)\n    {\n        _3081 = _3075.x;\n    }\n    else\n    {\n        float _3089;\n        if (_3078 == 1)\n        {\n            _3089 = _3075.y;\n        }\n        else\n        {\n            float _3097;\n            if (_3078 == 2)\n            {\n                _3097 = _3075.z;\n            }\n            else\n            {\n                _3097 = _3075.w;\n            }\n            _3089 = _3097;\n        }\n        _3081 = _3089;\n    }\n    return _3081;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3124 = 0.125 * exp2(float(level));\n    float _3130 = exp2(float(got - level));\n    float _3153 = _3124 * _3130;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3124)) + vec2(0.5))) / vec2(_3130)) * _3153), _3153, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3172 = 0.125 * exp2(float(level));\n    vec2 _3181 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3172));\n    float _3183 = _3181.x;\n    bool _3184 = _3183 < 0.0;\n    bool _3191;\n    if (!_3184)\n    {\n        _3191 = _3181.y < 0.0;\n    }\n    else\n    {\n        _3191 = _3184;\n    }\n    bool _3198;\n    if (!_3191)\n    {\n        _3198 = _3183 >= 64.0;\n    }\n    else\n    {\n        _3198 = _3191;\n    }\n    bool _3205;\n    if (!_3198)\n    {\n        _3205 = _3181.y >= 64.0;\n    }\n    else\n    {\n        _3205 = _3198;\n    }\n    if (_3205)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3221 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3181)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3221.y * 64) + _3221.x;\n    float _3233 = fa_vsm_entry(param, param_1);\n    if (_3233 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3245 = (int(_3233 + 0.5) >> 14) & 15;\n    if (_3245 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3245;\n        vec2 param_4 = _3181;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3233);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3181 * _3172), _3172, _3233);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3282 = int(found.w + 0.5);\n    int _3290 = (_3282 & 16383) - 1;\n    int _3296 = int(fa_shadows[44].w + 0.5);\n    float _3300 = found.z * 0.0078125;\n    float _3305;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3305 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3305 = found.z * 0.01171875;\n    }\n    float _3318 = _3305 * b.z;\n    int _3344 = _3290 / _3296;\n    vec2 _3355 = vec2(float(_3290 - (_3344 * _3296)), float(_3344)) * 136.0;\n    uv = ((_3355 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3318)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3355 + vec2(0.5)) / fa_shadows[46].xy, (_3355 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3389 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3394;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3394 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3394 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3318)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3394 * (1.0 + (0.5 * b.w))) / _3389), _3300, _3389, ((_3300 * min(b.w, 3.0)) * 0.5) / _3389);\n    fa_vsm_fresh = float(_3282 >> 18);\n    return (_3282 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2922 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2927 = clamp(dot(n, l), 0.0, 1.0);\n    float _2933 = sqrt(1.0 - (_2927 * _2927));\n    float _2941 = min(_2933 / max(_2927, 0.20000000298023223876953125), 4.0);\n    float _2946;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2946 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2946 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2971 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2946 * _2933)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2971.xy;\n    z = vec4(0.0);\n    float _2979 = _2971.x;\n    bool _2982 = _2979 < rect.x;\n    bool _2991;\n    if (!_2982)\n    {\n        _2991 = _2979 > rect.z;\n    }\n    else\n    {\n        _2991 = _2982;\n    }\n    bool _3000;\n    if (!_2991)\n    {\n        _3000 = _2971.y < rect.y;\n    }\n    else\n    {\n        _3000 = _2991;\n    }\n    bool _3009;\n    if (!_3000)\n    {\n        _3009 = _2971.y > rect.w;\n    }\n    else\n    {\n        _3009 = _3000;\n    }\n    bool _3016;\n    if (!_3009)\n    {\n        _3016 = _2971.z > 1.0;\n    }\n    else\n    {\n        _3016 = _3009;\n    }\n    if (_3016)\n    {\n        return false;\n    }\n    float _3025;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3025 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3025 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2971.z - ((_3025 * (1.0 + (0.5 * _2941))) / _2922), fa_shadows[ci * 1 + 20].x, _2922, ((fa_shadows[ci * 1 + 20].x * min(_2941, 3.0)) * 0.5) / _2922);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2666 = fa_shadow_depth(param, param_1);\n    float _2670;\n    if (conv.x < 0.5)\n    {\n        _2670 = _2666;\n    }\n    else\n    {\n        _2670 = (conv.y * conv.z) / (conv.z - (_2666 * (conv.z - conv.y)));\n    }\n    return _2670;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2568;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n    {\n        _2568 = fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _2568 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2568, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2716 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2722 = vec2(cos(_2716), sin(_2716));\n    vec2 dir = _2722;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2731;\n        if (k < 0.0)\n        {\n            _2731 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2731 = k;\n        }\n        float _2753 = clamp((_2731 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2771 = sqrt((float(i) + 0.5) * 0.0625) * _2753;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2771));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2785 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2785 < (zr - (_2771 * plane)))\n            {\n                sum += _2785;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2813 = sum / cnt;\n        float _2823;\n        if (k < 0.0)\n        {\n            _2823 = (-k) / max(_2813, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2823 = k;\n        }\n        fa_shadow_want = ((max(zr - _2813, 0.0) * unit) * _2823) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2722;\n    }\n    float lit = 0.0;\n    int _2857 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2857; i_1++)\n    {\n        float _2876 = sqrt((float(i_1) + 0.5) / float(_2857)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2876));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2876 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2857);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4378 = int(fa_shadows[25].x + 0.5);\n    if (_4378 < 1)\n    {\n        return 1.0;\n    }\n    bool _4387 = fa_shadows[29].y > 0.5;\n    float _4397 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4400;\n    if (_4387)\n    {\n        _4400 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4378 - 1;\n        _4400 = fa_shadow_split_at(param);\n    }\n    if (_4397 > _4400)\n    {\n        return 1.0;\n    }\n    int _4422 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4387)\n    {\n        int _4439 = int(fa_shadows[45].w + 0.5);\n        float _4454 = log2(max(((fa_shadows[45].x * _4397) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4459 = clamp(int(floor(_4454)), 0, _4439);\n        own = _4459;\n        if (((fa_shadows[25].y > 0.0) && (_4454 > 0.0)) && (_4459 < _4439))\n        {\n            t = clamp((fract(_4454) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4484 = (_4422 == 2) && (own < _4439);\n        wide = _4484;\n        int _4486;\n        if (_4484)\n        {\n            _4486 = min((own + 2), _4439);\n        }\n        else\n        {\n            _4486 = own;\n        }\n        m = _4486;\n        end = _4439 + 1;\n        tries = _4439 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4502 = _4378 > 1;\n        bool _4509;\n        if (_4502)\n        {\n            _4509 = _4397 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4509 = _4502;\n        }\n        if (_4509)\n        {\n            m = 1;\n        }\n        bool _4513 = _4378 > 2;\n        bool _4520;\n        if (_4513)\n        {\n            _4520 = _4397 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4520 = _4513;\n        }\n        if (_4520)\n        {\n            m = 2;\n        }\n        bool _4524 = _4378 > 3;\n        bool _4531;\n        if (_4524)\n        {\n            _4531 = _4397 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4531 = _4524;\n        }\n        if (_4531)\n        {\n            m = 3;\n        }\n        int _4535 = min(_4378, 4);\n        end = _4535;\n        tries = _4535;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4387)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4571 = clamp(dot(n, l), 0.0, 1.0);\n        float _4577 = sqrt(1.0 - (_4571 * _4571));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4577, min(_4577 / max(_4571, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4670;\n    int _4741;\n    float _4769;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4387)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4624 = fa_vsm_page_at(param_1, param_2);\n            float _4626 = _4624.w;\n            bool _4627 = _4626 >= 0.0;\n            has = _4627;\n            none = (_4626 > (-1.5)) && (!_4627);\n            if (_4627)\n            {\n                vec4 param_3 = _4624;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4647 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4647;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4663 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4663;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4670 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4670 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4422;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4670;\n            float _4712 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4712;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4741 = end;\n            }\n            else\n            {\n                _4741 = m + 1;\n            }\n            m = _4741;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4387)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4769 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4769 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4788 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4769, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4397 - (fa_shadow_split_at(param_29) - _4788)) / _4788, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4387)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4387)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4837 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4397 - (fa_shadows[24].x - _4837)) / _4837, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4858;\n        if ((found + 1) < _4378)\n        {\n            _4858 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4858 = 1.0;\n        }\n        s = mix(s, _4858, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5048 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5054;\n    if (_5048)\n    {\n        _5054 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5054 = _5048;\n    }\n    if (_5054)\n    {\n        float _5068 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5076 = vec4(fa_world_pos, 1.0);\n        float _5082 = dot(fa_mesh_fs_params[28], _5076);\n        if (_5082 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5101 = vec2(dot(fa_mesh_fs_params[26], _5076), dot(fa_mesh_fs_params[27], _5076)) / vec2(_5082);\n            float _5106 = (_5101.x * 0.5) + 0.5;\n            float _5110;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5110 = (_5101.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5110 = 0.5 - (_5101.y * 0.5);\n            }\n            bool _5126 = _5106 >= 0.0;\n            bool _5132;\n            if (_5126)\n            {\n                _5132 = _5106 < 1.0;\n            }\n            else\n            {\n                _5132 = _5126;\n            }\n            bool _5138;\n            if (_5132)\n            {\n                _5138 = _5110 >= 0.0;\n            }\n            else\n            {\n                _5138 = _5132;\n            }\n            bool _5144;\n            if (_5138)\n            {\n                _5144 = _5110 < 1.0;\n            }\n            else\n            {\n                _5144 = _5138;\n            }\n            if (_5144)\n            {\n                ivec2 _5160 = clamp(ivec2(vec2(_5106, _5110) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5168 = texelFetch(fa_screen_tex_fa_shadow_smp, _5160, 0);\n                bool _5171 = _5168.w > 0.5;\n                bool _5187;\n                if (_5171)\n                {\n                    _5187 = abs(_5068 - _5168.x) <= (((0.00200000009499490261077880859375 * _5068) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5187 = _5171;\n                }\n                if (_5187)\n                {\n                    rt_hit = true;\n                    rt_vis = _5168.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5207 = texelFetch(fa_screen_tex_fa_shadow_smp, _5160 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5208 = _5207.x;\n                        if (_5208 < 16777214.0)\n                        {\n                            float param = _5208;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5221 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5221)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5234 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5234;\n    }\n    if (rt_hit)\n    {\n        float _5239;\n        if (_5221)\n        {\n            _5239 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5239 = rt_vis;\n        }\n        return _5239;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5257 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5264 = texelFetch(fa_screen_tex_fa_shadow_smp, _5257, 0);\n    bool _5267 = _5264.w > 0.5;\n    bool _5277;\n    if (_5267)\n    {\n        _5277 = abs(d - _5264.x) <= tol;\n    }\n    else\n    {\n        _5277 = _5267;\n    }\n    if (_5277)\n    {\n        best = min(best, mod(floor(_5264.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5257;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3453 = int(face.y + 0.5);\n    int _3464 = 32 >> _3453;\n    int _3467 = 32 >> ((want < _3453) ? _3453 : want);\n    int n = _3467;\n    vec2 _3479 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3491 = ivec2(clamp(floor(_3479 * float(_3467)), vec2(0.0), vec2(float(_3467 - 1))));\n    ivec2 page = _3491;\n    int _3509 = (((((_3464 * _3464) - (_3467 * _3467)) * 4) / 3) + (_3491.y * _3467)) + _3491.x;\n    int param = int(face.x + 0.5) + (_3509 >> 2);\n    vec4 _3519 = fa_light_texel(param);\n    int _3522 = _3509 & 3;\n    float _3526;\n    if (_3522 == 0)\n    {\n        _3526 = _3519.x;\n    }\n    else\n    {\n        float _3534;\n        if (_3522 == 1)\n        {\n            _3534 = _3519.y;\n        }\n        else\n        {\n            float _3542;\n            if (_3522 == 2)\n            {\n                _3542 = _3519.z;\n            }\n            else\n            {\n                _3542 = _3519.w;\n            }\n            _3534 = _3542;\n        }\n        _3526 = _3534;\n    }\n    if (_3526 < 0.5)\n    {\n        return -1;\n    }\n    int _3561 = int(_3526 + 0.5);\n    int _3565 = (_3561 >> 14) & 15;\n    int _3567 = 32 >> _3565;\n    n = _3567;\n    float _3570 = float(_3567);\n    page = ivec2(clamp(floor(_3479 * _3570), vec2(0.0), vec2(float(_3567 - 1))));\n    int _3582 = (_3561 & 16383) - 1;\n    int _3587 = int(fa_shadows[44].w + 0.5);\n    float _3598 = ((2.0 * face.z) * q.z) / (_3570 * 128.0);\n    float _3603;\n    if (biases.y > 0.0)\n    {\n        _3603 = biases.y;\n    }\n    else\n    {\n        _3603 = 1.5 * _3598;\n    }\n    vec3 _3617 = q + (dq * _3603);\n    float _3625 = _3617.z;\n    int _3645 = _3582 / _3587;\n    vec2 _3655 = vec2(float(_3582 - (_3645 * _3587)), float(_3645)) * 136.0;\n    uv = ((_3655 + vec2(4.0)) + clamp(((((_3617.xy / vec2((2.0 * face.z) * max(_3625, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3655 + vec2(0.5)) / fa_shadows[46].xy, (_3655 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3685;\n    if (biases.x > 0.0)\n    {\n        _3685 = biases.x;\n    }\n    else\n    {\n        _3685 = 1.5 * _3598;\n    }\n    z = vec4(_3625 - (_3685 * (1.0 + (0.5 * biases.z))), _3598, (_3598 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3561 >> 18);\n    return _3565;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3719 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3726;\n    if (!_3719)\n    {\n        _3726 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3726 = _3719;\n    }\n    if (_3726)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3739 = fa_light_texel(param);\n    float _3740 = _3739.x;\n    if (_3740 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3749 = int(_3740 + 0.5);\n    int param_1 = _3749;\n    vec4 _3753 = fa_light_texel(param_1);\n    int param_2 = _3749 + 1;\n    vec4 _3758 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3761 = _3753.y;\n    if (_3761 > 0.0)\n    {\n        float _3778 = 1.0 - smoothstep(0.75 * _3761, _3761, length(world - fa_shadows[27].xyz));\n        fade = _3778;\n        if (_3778 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3786 = _3753.x;\n    bool _3787 = _3786 > 2.5;\n    int face = 0;\n    bool _3791 = _3786 > 3.5;\n    bool _3803;\n    if (!_3791)\n    {\n        bool _3796 = !_3787;\n        bool _3802;\n        if (_3796)\n        {\n            _3802 = _3786 > 1.5;\n        }\n        else\n        {\n            _3802 = _3796;\n        }\n        _3803 = _3802;\n    }\n    else\n    {\n        _3803 = _3791;\n    }\n    if (_3803)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3817 = clamp(dot(n, l), 0.0, 1.0);\n    float _3823 = sqrt(1.0 - (_3817 * _3817));\n    int _3828 = int(_3753.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3787)\n    {\n        int param_4 = _3749 + 2;\n        vec4 _3847 = fa_light_texel(param_4);\n        int param_5 = (_3749 + 3) + face;\n        vec4 _3854 = fa_light_texel(param_5);\n        if (_3854.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3865 = world - lpos;\n        vec3 axis;\n        if (_3791)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3865;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3823;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3749 + 4;\n            vec3 _3895 = fa_light_texel(param_12).xyz;\n            int param_13 = _3749 + 5;\n            vec3 _3901 = fa_light_texel(param_13).xyz;\n            int param_14 = _3749 + 6;\n            vec3 _3907 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3865, _3895), dot(_3865, _3901), dot(_3865, _3907));\n            vec3 _3927 = vec3(dot(n, _3895), dot(n, _3901), dot(n, _3907));\n            axis = _3927;\n            dq = _3927 * _3823;\n        }\n        planes = _3847.xy;\n        bool _3937 = q.z < _3847.x;\n        bool _3946;\n        if (!_3937)\n        {\n            _3946 = q.z > planes.y;\n        }\n        else\n        {\n            _3946 = _3937;\n        }\n        bool _3959;\n        if (!_3946)\n        {\n            _3959 = abs(q.x) > (_3847.w * q.z);\n        }\n        else\n        {\n            _3959 = _3946;\n        }\n        bool _3972;\n        if (!_3959)\n        {\n            _3972 = abs(q.y) > (_3847.w * q.z);\n        }\n        else\n        {\n            _3972 = _3959;\n        }\n        if (_3972)\n        {\n            return 1.0;\n        }\n        float _3979 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3758.xy, min(sqrt(1.0 - (_3979 * _3979)) / max(abs(dot(n, _3865)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3854.xy, _3847.w, 0.0);\n        int _4052 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3847.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3758.z)), int(_3854.z + 0.5), 5);\n        own = _4052;\n        bool _4057 = (_3828 == 2) && (_4052 < 5);\n        wide = _4057;\n        tries = _4057 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4066 = (_3749 + 2) + (face * 6);\n        int param_15 = _4066;\n        int param_16 = _4066 + 1;\n        int param_17 = _4066 + 3;\n        vec4 _4080 = fa_light_texel(param_17);\n        int param_18 = _4066 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4066 + 5;\n        vec4 _4089 = fa_light_texel(param_19);\n        float _4101 = _4089.x * max(dot(_4080, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4118 = clamp(dot(n, _4080.xyz), -1.0, 1.0);\n        float _4137 = min(sqrt(1.0 - (_4118 * _4118)) / max(abs(dot(n, world - lpos)) / max(dot(_4080, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4140 = _3758.y;\n        float _4142;\n        if (_4140 > 0.0)\n        {\n            _4142 = _4140;\n        }\n        else\n        {\n            _4142 = 1.5 * _4101;\n        }\n        vec4 _4162 = vec4(world + (n * (_4142 * _3823)), 1.0);\n        float _4166 = dot(_4080, _4162);\n        if (_4166 < _4089.y)\n        {\n            return 1.0;\n        }\n        vec2 _4183 = vec2(dot(fa_light_texel(param_15), _4162), dot(fa_light_texel(param_16), _4162)) / vec2(_4166);\n        uv = _4183;\n        bool _4188 = _4183.x < rect.x;\n        bool _4197;\n        if (!_4188)\n        {\n            _4197 = uv.x > rect.z;\n        }\n        else\n        {\n            _4197 = _4188;\n        }\n        bool _4206;\n        if (!_4197)\n        {\n            _4206 = uv.y < rect.y;\n        }\n        else\n        {\n            _4206 = _4197;\n        }\n        bool _4215;\n        if (!_4206)\n        {\n            _4215 = uv.y > rect.w;\n        }\n        else\n        {\n            _4215 = _4206;\n        }\n        if (_4215)\n        {\n            return 1.0;\n        }\n        float _4221 = _3758.x;\n        float _4223;\n        if (_4221 > 0.0)\n        {\n            _4223 = _4221;\n        }\n        else\n        {\n            _4223 = 1.5 * _4101;\n        }\n        z = vec4(_4166 - (_4223 * (1.0 + (0.5 * _4137))), _4101, (_4101 * min(_4137, 3.0)) * 0.5, 0.0);\n        planes = _4089.yz;\n    }\n    float s = -1.0;\n    int _4263;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4295;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3787)\n        {\n            if (wide)\n            {\n                _4263 = min((own + 2), 5);\n            }\n            else\n            {\n                _4263 = own;\n            }\n            int param_20 = _4263;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4284 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4284;\n            if (_4284 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4295 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4295 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3828;\n        float param_37 = _3753.w;\n        float param_38 = _4295;\n        float _4338 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4338 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4338;\n        if (_3787)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4358;\n    if (s < 0.0)\n    {\n        _4358 = 1.0;\n    }\n    else\n    {\n        _4358 = mix(1.0, s, fade);\n    }\n    return _4358;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5640 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5646;\n    if (_5640)\n    {\n        _5646 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5646 = _5640;\n    }\n    bool _5652;\n    if (_5646)\n    {\n        _5652 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5652 = _5646;\n    }\n    if (_5652)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5664 = fa_light_texel(param);\n        float _5665 = _5664.z;\n        if (_5665 > 0.5)\n        {\n            traced = true;\n            float _5678 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5683 = fa_rt_slope;\n            float _5684 = ((0.00200000009499490261077880859375 * _5678) + 0.00999999977648258209228515625) + _5683;\n            vec4 _5690 = vec4(world, 1.0);\n            float _5695 = dot(fa_mesh_fs_params[28], _5690);\n            if (_5695 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5712 = vec2(dot(fa_mesh_fs_params[26], _5690), dot(fa_mesh_fs_params[27], _5690)) / vec2(_5695);\n                float _5717 = (_5712.x * 0.5) + 0.5;\n                float _5721;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5721 = (_5712.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5721 = 0.5 - (_5712.y * 0.5);\n                }\n                bool _5737 = _5717 >= 0.0;\n                bool _5743;\n                if (_5737)\n                {\n                    _5743 = _5717 < 1.0;\n                }\n                else\n                {\n                    _5743 = _5737;\n                }\n                bool _5749;\n                if (_5743)\n                {\n                    _5749 = _5721 >= 0.0;\n                }\n                else\n                {\n                    _5749 = _5743;\n                }\n                bool _5755;\n                if (_5749)\n                {\n                    _5755 = _5721 < 1.0;\n                }\n                else\n                {\n                    _5755 = _5749;\n                }\n                if (_5755)\n                {\n                    ivec2 _5762 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5773 = clamp(ivec2(vec2(_5717, _5721) * fa_mesh_fs_params[24].zw), ivec2(0), _5762 - ivec2(1));\n                    bool _5776 = _5665 < 1.5;\n                    float _5777;\n                    if (_5776)\n                    {\n                        _5777 = 1.0;\n                    }\n                    else\n                    {\n                        _5777 = (_5665 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5791 = texelFetch(fa_screen_tex_fa_shadow_smp, _5773, 0);\n                    bool _5794 = _5791.w > 0.5;\n                    bool _5804;\n                    if (_5794)\n                    {\n                        _5804 = abs(_5678 - _5791.x) <= _5684;\n                    }\n                    else\n                    {\n                        _5804 = _5794;\n                    }\n                    if (_5804)\n                    {\n                        best = mod(floor(_5791.z / _5777), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5773;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5773 + ivec2(-1);\n                        ivec2 param_2 = _5762;\n                        float param_3 = _5678;\n                        float param_4 = _5684;\n                        float param_5 = _5777;\n                        float param_6 = best;\n                        float _5829 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5829;\n                        ivec2 param_7 = _5773 + ivec2(0, -1);\n                        ivec2 param_8 = _5762;\n                        float param_9 = _5678;\n                        float param_10 = _5684;\n                        float param_11 = _5777;\n                        float param_12 = _5829;\n                        float _5843 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5843;\n                        ivec2 param_13 = _5773 + ivec2(1, -1);\n                        ivec2 param_14 = _5762;\n                        float param_15 = _5678;\n                        float param_16 = _5684;\n                        float param_17 = _5777;\n                        float param_18 = _5843;\n                        float _5857 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5857;\n                        ivec2 param_19 = _5773 + ivec2(-1, 0);\n                        ivec2 param_20 = _5762;\n                        float param_21 = _5678;\n                        float param_22 = _5684;\n                        float param_23 = _5777;\n                        float param_24 = _5857;\n                        float _5871 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5871;\n                        ivec2 param_25 = _5773 + ivec2(1, 0);\n                        ivec2 param_26 = _5762;\n                        float param_27 = _5678;\n                        float param_28 = _5684;\n                        float param_29 = _5777;\n                        float param_30 = _5871;\n                        float _5885 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5885;\n                        ivec2 param_31 = _5773 + ivec2(-1, 1);\n                        ivec2 param_32 = _5762;\n                        float param_33 = _5678;\n                        float param_34 = _5684;\n                        float param_35 = _5777;\n                        float param_36 = _5885;\n                        float _5899 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5899;\n                        ivec2 param_37 = _5773 + ivec2(0, 1);\n                        ivec2 param_38 = _5762;\n                        float param_39 = _5678;\n                        float param_40 = _5684;\n                        float param_41 = _5777;\n                        float param_42 = _5899;\n                        float _5913 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5913;\n                        ivec2 param_43 = _5773 + ivec2(1);\n                        ivec2 param_44 = _5762;\n                        float param_45 = _5678;\n                        float param_46 = _5684;\n                        float param_47 = _5777;\n                        float param_48 = _5913;\n                        float _5927 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5927;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5946 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5762.x, 0), 0);\n                        float _5950;\n                        if (_5776)\n                        {\n                            _5950 = _5946.y;\n                        }\n                        else\n                        {\n                            float _5958;\n                            if (_5665 < 2.5)\n                            {\n                                _5958 = _5946.z;\n                            }\n                            else\n                            {\n                                _5958 = _5946.w;\n                            }\n                            _5950 = _5958;\n                        }\n                        if (_5950 < 16777214.0)\n                        {\n                            float param_49 = _5950;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5977 = !traced;\n    bool _5984;\n    if (!_5977)\n    {\n        _5984 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5984 = _5977;\n    }\n    if (_5984)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5997 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5997;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8128 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8135;\n    if (!_8128)\n    {\n        _8135 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8135 = _8128;\n    }\n    if (_8135)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8148 = fa_light_texel(param);\n    float _8149 = _8148.y;\n    float len = _8149;\n    if (_8149 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8159 = fa_mesh_fs_params[66].x > 0.0;\n    bool _8167;\n    if (_8159)\n    {\n        _8167 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _8167 = _8159;\n    }\n    vec4 _8168;\n    if (_8167)\n    {\n        _8168 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _8168 = fa_mesh_fs_params[0];\n    }\n    float _8179 = length(world - _8168.xyz);\n    float _8188 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8179);\n    if (_8188 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8194 = len;\n    float _8197 = min(_8194, 0.89999997615814208984375 * dist);\n    len = _8197;\n    float _8202 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8179);\n    float _8207 = _8202 + (0.5 * _8197);\n    vec3 _8213 = world + (gn * _8202);\n    float _8215 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8276;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8230 = (float(k) + _8215) * 0.083333335816860198974609375;\n        vec3 _8238 = _8213 + (l * (_8230 * len));\n        vec4 _8244 = vec4(_8238, 1.0);\n        float _8249 = dot(fa_mesh_fs_params[28], _8244);\n        if (_8249 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8267 = vec2(dot(fa_mesh_fs_params[26], _8244), dot(fa_mesh_fs_params[27], _8244)) / vec2(_8249);\n        float _8271 = _8267.x * 0.5;\n        float _8272 = _8271 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8276 = (_8267.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8276 = 0.5 - (_8267.y * 0.5);\n        }\n        bool _8292 = _8272 < 0.0;\n        bool _8299;\n        if (!_8292)\n        {\n            _8299 = _8272 >= 1.0;\n        }\n        else\n        {\n            _8299 = _8292;\n        }\n        bool _8306;\n        if (!_8299)\n        {\n            _8306 = _8276 < 0.0;\n        }\n        else\n        {\n            _8306 = _8299;\n        }\n        bool _8313;\n        if (!_8306)\n        {\n            _8313 = _8276 >= 1.0;\n        }\n        else\n        {\n            _8313 = _8306;\n        }\n        if (_8313)\n        {\n            break;\n        }\n        vec4 _8337 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8272, _8276) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8337.w < 0.5)\n        {\n            continue;\n        }\n        float _8355 = (dot(fa_mesh_fs_params[29].xyz, _8238) + fa_mesh_fs_params[29].w) - _8337.x;\n        if ((_8355 > _8202) && (_8355 < _8207))\n        {\n            occ = max(occ, (1.0 - (_8230 * _8230)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8272, 0.5 - _8271), min(_8276, 1.0 - _8276))));\n        }\n    }\n    return 1.0 - (occ * _8188);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9053 = fa_baked_keep(param);\n    if (_9053 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9079 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _14967 = _9079.color;\n    float _14968 = _9079.attenuation;\n    float _14969 = _9079.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9083 = shadow_always || fa_light_is_area;\n    bool _9090;\n    if (!_9083)\n    {\n        _9090 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9090 = _9083;\n    }\n    bool _9099;\n    if (!_9090)\n    {\n        _9099 = dot(seen, _9079.direction) > 0.0;\n    }\n    else\n    {\n        _9099 = _9090;\n    }\n    bool _9108;\n    if (!_9099)\n    {\n        _9108 = dot(coat, _9079.direction) > 0.0;\n    }\n    else\n    {\n        _9108 = _9099;\n    }\n    bool _9115;\n    if (_9108)\n    {\n        _9115 = _9079.type == 0;\n    }\n    else\n    {\n        _9115 = _9108;\n    }\n    if (_9115 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9079.direction;\n        float _9126 = fa_shadow_factor(param_5, param_6);\n        _14969 = _9126;\n        _14967 = (_14967 * _9126) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9143;\n        if (_9108)\n        {\n            _9143 = _9079.type != 0;\n        }\n        else\n        {\n            _9143 = _9108;\n        }\n        bool _9149;\n        if (_9143)\n        {\n            _9149 = _14968 > 0.0;\n        }\n        else\n        {\n            _9149 = _9143;\n        }\n        if (_9149)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9079.direction;\n            float _9168 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14969 = _9168;\n            _14967 = (_14967 * _9168) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9187;\n    if (_9108)\n    {\n        _9187 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9187 = _9108;\n    }\n    bool _9193;\n    if (_9187)\n    {\n        _9193 = _14968 > 0.0;\n    }\n    else\n    {\n        _9193 = _9187;\n    }\n    if (_9193)\n    {\n        float _9200;\n        if (_9079.type == 0)\n        {\n            _9200 = 1000000000.0;\n        }\n        else\n        {\n            _9200 = _9079._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9079.direction;\n        float param_18 = _9200;\n        float _9218 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14969 *= _9218;\n        _14967 *= _9218;\n    }\n    float _9231 = _14968;\n    float _9232 = _9231 * _9053;\n    _14968 = _9232;\n    vec3 _9236 = _14967;\n    vec3 _9237 = _9236 * _9053;\n    _14967 = _9237;\n    return LightSample(_9079.direction, _9237, _9232, _14969, _9079._distance, _9079.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9308 = v - (n * dot(v, n));\n    vec3 t = _9308;\n    float _9312 = dot(_9308, _9308);\n    float l2 = _9312;\n    if (_9312 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9322;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9322 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9322 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9322;\n        l2 = dot(_9322, _9322);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9709;\n    if ((j == 0) || (j == 7))\n    {\n        _9709 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9719;\n        if ((j == 3) || (j == 4))\n        {\n            _9719 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9719 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9709 = _9719;\n    }\n    float _9740;\n    if ((j == 1) || (j == 2))\n    {\n        _9740 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9749;\n        if ((j == 5) || (j == 6))\n        {\n            _9749 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9749 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9740 = _9749;\n    }\n    return (pc + (ex * _9709)) + (ey * _9740);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9357 = dot(a, a);\n    float _9361 = dot(b, b);\n    if ((_9357 < 1.0000000195414813782625560981111e-24) || (_9361 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9375 = a * inversesqrt(_9357);\n    vec3 _9380 = b * inversesqrt(_9361);\n    float _9384 = dot(_9375, _9380);\n    float _9387 = abs(_9384);\n    float g = (((((((((((0.0416471660137176513671875 * _9387) - 0.1924748718738555908203125) * _9387) + 0.4179156124591827392578125) * _9387) - 0.616057217121124267578125) * _9387) + 0.777722418308258056640625) * _9387) - 0.999542415142059326171875) * _9387) + 1.570791721343994140625;\n    if (_9384 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9384 * _9384), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9375, _9380) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9444 = a.z > 0.0;\n    bool _9448 = b.z > 0.0;\n    if (_9444 && _9448)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9444 != _9448)\n        {\n            vec3 _9483 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9483.z = 0.0;\n            if (_9444)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9483;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9483;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9483;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9483;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9532 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9558 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9584 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9610 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9532;\n    vec3 param_1 = _9558;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9558;\n    vec3 param_7 = _9584;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9584;\n    vec3 param_13 = _9610;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9610;\n    vec3 param_19 = _9532;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9778 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9796;\n    for (int k = 0; k < (2 * _9778); k++)\n    {\n        bool _9793 = k >= _9778;\n        if (_9793)\n        {\n            _9796 = k - _9778;\n        }\n        else\n        {\n            _9796 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9778 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9842 = 2 * _9796;\n            int param_4 = _9842 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9842 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9842 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9879 = bvec4(_9793);\n        vec4 param_16 = vec4(_9879.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9879.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9879.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9879.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9890 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9793)\n        {\n            vec2 _15304 = sum;\n            _15304.y = _15304.y + _9890;\n            sum = _15304;\n        }\n        else\n        {\n            vec2 _15307 = sum;\n            _15307.x = _15307.x + _9890;\n            sum = _15307;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9914 = fa_light_base(param);\n    int param_1 = _9914;\n    int param_2 = _9914 + 1;\n    int param_3 = _9914 + 2;\n    int param_4 = _9914 + 4;\n    vec4 _9936 = fa_light_texel(param_4);\n    int param_5 = _9914 + 5;\n    vec4 _9941 = fa_light_texel(param_5);\n    int param_6 = _9914 + 6;\n    vec4 _9946 = fa_light_texel(param_6);\n    float _9947 = _9946.w;\n    vec3 _9952 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9954 = _9947 < 1.5;\n    bool _9961;\n    if (_9954)\n    {\n        _9961 = dot(normalize(fa_light_texel(param_3).xyz), _9952) >= 0.0;\n    }\n    else\n    {\n        _9961 = _9954;\n    }\n    if (_9961)\n    {\n        return vec3(0.0);\n    }\n    bool _9970 = (_9947 > 0.5) && _9954;\n    float _9974 = _9970 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9977 = _9936.xyz;\n    float _9979 = _9936.w;\n    vec3 _9985 = _9941.xyz;\n    float _9987 = _9941.w;\n    vec3 up = _9985 * (_9987 * _9974);\n    float _9993;\n    if (_9970)\n    {\n        _9993 = (3.1415927410125732421875 * _9979) * _9979;\n    }\n    else\n    {\n        _9993 = (4.0 * _9979) * _9987;\n    }\n    if (_9947 > 1.5)\n    {\n        vec3 _10019 = cross(_9977, -_9952);\n        vec3 perp = _10019;\n        float _10023 = dot(_10019, _10019);\n        vec3 _10026;\n        if (_10023 > 1.0000000133514319600180897396058e-10)\n        {\n            _10026 = perp * inversesqrt(_10023);\n        }\n        else\n        {\n            _10026 = _9985;\n        }\n        perp = _10026;\n        up = _10026 * _9987;\n    }\n    float _10047 = max(_9993, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10057 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10057;\n    vec3 param_10 = n;\n    vec3 param_11 = _9952;\n    vec3 param_12 = _10057;\n    vec3 param_13 = n;\n    vec3 param_14 = _9977 * (_9979 * _9974);\n    vec3 param_15 = _10057;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10088 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10088;\n    vec2 param_21 = _10088 + vec2(64.0, 0.0);\n    vec4 _10098 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9947;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10110 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10110.x) + (((f0 * _10098.x) + ((vec3(f90) - f0) * _10098.y)) * _10110.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9952, _9952)) + _10047) / _10047) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7739 = 1.0 / alpha;\n    return ((2.0 + _7739) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7739)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7774 = max(dot(L.nc, l), 0.0);\n    float _7780 = max(dot(L.nc, h), 0.0);\n    float _7789 = ((_7780 * _7780) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7789) * _7789)) * (0.5 / max(mix((2.0 * _7774) * L.coat_ndv, _7774 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7774)) * _7774;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10147;\n    if (L.sheen_on)\n    {\n        _10147 = L.sheen_scale;\n    }\n    else\n    {\n        _10147 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10147);\n    vec3 _10160 = normalize(l + v);\n    int param = li;\n    vec3 _10171 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10180 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10160), 0.0);\n        float param_3 = _10180;\n        float param_4 = ndv;\n        result += ((L.sheen * _10171) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10180)) * _10180) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10160;\n        float param_8 = max(dot(v, _10160), 0.0);\n        result += (_10171 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7642 = tdh / at;\n    float _7646 = bdh / ab;\n    float _7658 = ((_7642 * _7642) + (_7646 * _7646)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7658) * _7658);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7842 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7846 = max(_7842 * 0.25, 1.0);\n    float _7868 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7872 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7868) * pow(sqrt(max(1.0 - (_7868 * _7868), 0.0)), _7842)) * (_7842 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7872) * pow(sqrt(max(1.0 - (_7872 * _7872), 0.0)), _7846)) * (_7846 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7919 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7932 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7998 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7998) * _7998);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7932 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7919);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7932;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7932 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7919, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7919));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5298 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5305 = texelFetch(fa_screen_tex_fa_shadow_smp, _5298, 0);\n    float _5311 = abs(d - _5305.x);\n    if ((_5305.w > 0.5) && (_5311 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5311;\n        fa_rt_many_px = _5298;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5328 = vec4(world, 1.0);\n    vec2 _5347 = vec2(dot(fa_mesh_fs_params[26], _5328), dot(fa_mesh_fs_params[27], _5328)) / vec2(max(dot(fa_mesh_fs_params[28], _5328), 9.9999997473787516355514526367188e-05));\n    float _5356;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5356 = (_5347.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5356 = 0.5 - (_5347.y * 0.5);\n    }\n    ivec2 _5374 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5385 = clamp(ivec2(vec2((_5347.x * 0.5) + 0.5, _5356) * fa_mesh_fs_params[24].zw), ivec2(0), _5374 - ivec2(1));\n    float _5394 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5385;\n    ivec2 param_1 = _5374;\n    float param_2 = _5394;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5394)))\n    {\n        ivec2 param_3 = _5385 + ivec2(-1, 0);\n        ivec2 param_4 = _5374;\n        float param_5 = _5394;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5385 + ivec2(1, 0);\n        ivec2 param_7 = _5374;\n        float param_8 = _5394;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5385 + ivec2(0, -1);\n        ivec2 param_10 = _5374;\n        float param_11 = _5394;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5385 + ivec2(0, 1);\n        ivec2 param_13 = _5374;\n        float param_14 = _5394;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5385 + ivec2(-1);\n        ivec2 param_16 = _5374;\n        float param_17 = _5394;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5385 + ivec2(1, -1);\n        ivec2 param_19 = _5374;\n        float param_20 = _5394;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5385 + ivec2(-1, 1);\n        ivec2 param_22 = _5374;\n        float param_23 = _5394;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5385 + ivec2(1);\n        ivec2 param_25 = _5374;\n        float param_26 = _5394;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5385 + ivec2(-2, 0);\n        ivec2 param_28 = _5374;\n        float param_29 = _5394;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5385 + ivec2(2, 0);\n        ivec2 param_31 = _5374;\n        float param_32 = _5394;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5385 + ivec2(0, -2);\n        ivec2 param_34 = _5374;\n        float param_35 = _5394;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5385 + ivec2(0, 2);\n        ivec2 param_37 = _5374;\n        float param_38 = _5394;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5385 + ivec2(-2);\n        ivec2 param_40 = _5374;\n        float param_41 = _5394;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5385 + ivec2(2, -2);\n        ivec2 param_43 = _5374;\n        float param_44 = _5394;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5385 + ivec2(-2, 2);\n        ivec2 param_46 = _5374;\n        float param_47 = _5394;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5385 + ivec2(2);\n        ivec2 param_49 = _5374;\n        float param_50 = _5394;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5385 + ivec2(-3, 0);\n        ivec2 param_52 = _5374;\n        float param_53 = _5394;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5385 + ivec2(3, 0);\n        ivec2 param_55 = _5374;\n        float param_56 = _5394;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5385 + ivec2(0, -3);\n        ivec2 param_58 = _5374;\n        float param_59 = _5394;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5385 + ivec2(0, 3);\n        ivec2 param_61 = _5374;\n        float param_62 = _5394;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _5608 = _5374.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _5608, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_5608, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6907 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6910 = _6907.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6910 * _6910, exp2((-9.27999973297119140625) * ndv)) * _6910) + _6907.y)) + _6907.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6342 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6349 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6356 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6362 = dot(bx.xyz, d);\n    float _6366 = dot(by.xyz, d);\n    float _6370 = dot(bz.xyz, d);\n    float _6376;\n    if (_6362 > 9.9999999747524270787835121154785e-07)\n    {\n        _6376 = (1.0 - _6342) / _6362;\n    }\n    else\n    {\n        float _6390;\n        if (_6362 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6390 = ((-1.0) - _6342) / _6362;\n        }\n        else\n        {\n            _6390 = 1000000015047466219876688855040.0;\n        }\n        _6376 = _6390;\n    }\n    float tx = _6376;\n    float _6407;\n    if (_6366 > 9.9999999747524270787835121154785e-07)\n    {\n        _6407 = (1.0 - _6349) / _6366;\n    }\n    else\n    {\n        float _6420;\n        if (_6366 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6420 = ((-1.0) - _6349) / _6366;\n        }\n        else\n        {\n            _6420 = 1000000015047466219876688855040.0;\n        }\n        _6407 = _6420;\n    }\n    float ty = _6407;\n    float _6436;\n    if (_6370 > 9.9999999747524270787835121154785e-07)\n    {\n        _6436 = (1.0 - _6356) / _6370;\n    }\n    else\n    {\n        float _6449;\n        if (_6370 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6449 = ((-1.0) - _6356) / _6370;\n        }\n        else\n        {\n            _6449 = 1000000015047466219876688855040.0;\n        }\n        _6436 = _6449;\n    }\n    float _6461 = tx;\n    float _6464 = (_6461 > 0.0) ? _6461 : 1000000015047466219876688855040.0;\n    tx = _6464;\n    float _6465 = ty;\n    float _6468 = (_6465 > 0.0) ? _6465 : 1000000015047466219876688855040.0;\n    ty = _6468;\n    float _6478 = min(_6464, min(_6468, (_6436 > 0.0) ? _6436 : 1000000015047466219876688855040.0));\n    if (_6478 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6494 = (fa_world_pos + (d * _6478)) - posw.xyz;\n    vec3 _6499;\n    if (dot(_6494, _6494) > 1.0000000133514319600180897396058e-10)\n    {\n        _6499 = normalize(_6494);\n    }\n    else\n    {\n        _6499 = d;\n    }\n    return _6499;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6175;\n    if (lv == 0)\n    {\n        _6175 = 0.0;\n    }\n    else\n    {\n        _6175 = res + 2.0;\n    }\n    float _6185;\n    if (lv == 0)\n    {\n        _6185 = 0.0;\n    }\n    else\n    {\n        _6185 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6175, _6185)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6231;\n    if (res > 64.5)\n    {\n        _6231 = 5.0;\n    }\n    else\n    {\n        _6231 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6246 = clamp(rough, 0.0, 1.0) * (_6231 - 1.0);\n    int _6253 = int(min(floor(_6246), _6231 - 2.0));\n    float _6258 = _6246 - float(_6253);\n    vec3 param = d;\n    vec2 _6262 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6253;\n    vec2 param_4 = _6262;\n    vec3 _6272 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6258 < 0.00200000009499490261077880859375)\n    {\n        return _6272;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6253 + 1;\n    vec2 param_8 = _6262;\n    return mix(_6272, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6258));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6525 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6529 = _6525 > 0.0005000000237487256526947021484375;\n    bool _6535;\n    if (_6529)\n    {\n        _6535 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6535 = _6529;\n    }\n    if (_6535)\n    {\n        float _6541 = rough * rough;\n        float _6570 = 0.60000002384185791015625 * _6541;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6541)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6570, 0.0500000007450580596923828125 + _6570, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6541 * 0.60000002384185791015625)) * _6525;\n    }\n    vec4 _6634;\n    vec4 _6655;\n    vec4 _6669;\n    vec4 _6683;\n    vec4 _6697;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6525;\n        bool _6624;\n        if (_6529)\n        {\n            _6624 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6624 = _6529;\n        }\n        bool run = _6624;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6634 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6634 = fa_mesh_fs_params[47];\n            }\n            origin = _6634.xy;\n            res = _6634.z;\n            wgt = _6634.w;\n            run = _6634.w > 0.0;\n            if (t == 1)\n            {\n                _6655 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6655 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6669 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6669 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6683 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6683 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6697 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6697 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6655;\n                vec4 param_2 = _6669;\n                vec4 param_3 = _6683;\n                vec4 param_4 = _6697;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7462 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7462, _7462) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7462), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7490;\n            if (L.aniso >= 0.0)\n            {\n                _7490 = L.b;\n            }\n            else\n            {\n                _7490 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7490, v), _7490), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7521 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7521.x) + (vec3(L.f90) * _7521.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7591 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7591.x) + _7591.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _13220 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_13220 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _13220);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8458 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8462 = fa_xm_origin(param_1);\n    vec2 _8468 = (uv * _8458) - vec2(0.5);\n    vec2 _8471 = fract(_8468);\n    vec2 _8474 = floor(_8468);\n    vec2 param_2 = _8458;\n    vec2 param_3 = _8462;\n    vec2 param_4 = _8474;\n    vec2 param_5 = _8458;\n    vec2 param_6 = _8462;\n    vec2 param_7 = _8474 + vec2(1.0, 0.0);\n    vec2 param_8 = _8458;\n    vec2 param_9 = _8462;\n    vec2 param_10 = _8474 + vec2(0.0, 1.0);\n    vec2 param_11 = _8458;\n    vec2 param_12 = _8462;\n    vec2 param_13 = _8474 + vec2(1.0);\n    vec3 _8516 = vec3(_8471.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8516), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8516), vec3(_8471.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8535 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8539 = clamp(lod, 0.0, _8535);\n    int _8543 = int(floor(_8539));\n    int param = _8543;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8553 = float(_8543);\n    float _8554 = _8539 - _8553;\n    bool _8556 = _8554 > 0.001000000047497451305389404296875;\n    bool _8563;\n    if (_8556)\n    {\n        _8563 = _8553 < _8535;\n    }\n    else\n    {\n        _8563 = _8556;\n    }\n    if (_8563)\n    {\n        int param_2 = _8543 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8554));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8589 = fa_env_brdf(param, param_1);\n    vec3 _8613 = ((vec3(1.0) - clamp((f0 * _8589.x) + (vec3(f90) * _8589.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8613;\n    float _8619 = max(s.thickness, 0.0);\n    bool _8624 = _8619 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8624)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8619);\n    }\n    bool _8649 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8655;\n    if (_8649)\n    {\n        _8655 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8655 = _8649;\n    }\n    bool _8662;\n    if (!_8655)\n    {\n        _8662 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8662 = _8655;\n    }\n    if (_8662)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8677 = vec4(fa_world_pos, 1.0);\n    float _8682 = dot(fa_mesh_fs_params[28], _8677);\n    vec2 uv0 = vec2(0.5);\n    if (_8682 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8700 = vec2(dot(fa_mesh_fs_params[26], _8677), dot(fa_mesh_fs_params[27], _8677)) / vec2(_8682);\n        float _8708;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8708 = (_8700.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8708 = 0.5 - (_8700.y * 0.5);\n        }\n        uv0 = vec2((_8700.x * 0.5) + 0.5, _8708);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8729 = fa_xm_size(param_2);\n        vec2 _8737 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8729);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8737), 0).w > 0.5)\n        {\n            int _8757 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8779 = abs(dx) > _8757;\n                    bool _8787;\n                    if (!_8779)\n                    {\n                        _8787 = abs(dy) > _8757;\n                    }\n                    else\n                    {\n                        _8787 = _8779;\n                    }\n                    if (_8787)\n                    {\n                        continue;\n                    }\n                    vec4 _8808 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8737 + vec2(float(dx), float(dy)), vec2(0.0), _8729 - vec2(1.0))), 0);\n                    if (_8808.w > 0.5)\n                    {\n                        acc += _8808.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8613 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8624)\n    {\n        vec4 _8856 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8619), 1.0);\n        float _8861 = dot(fa_mesh_fs_params[28], _8856);\n        uv = vec2(0.5);\n        if (_8861 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8878 = vec2(dot(fa_mesh_fs_params[26], _8856), dot(fa_mesh_fs_params[27], _8856)) / vec2(_8861);\n            float _8886;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8886 = (_8878.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8886 = 0.5 - (_8878.y * 0.5);\n            }\n            uv = vec2((_8878.x * 0.5) + 0.5, _8886);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4902 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4905;\n            if (_4902 == 0)\n            {\n                _4905 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4913;\n                if (_4902 == 1)\n                {\n                    _4913 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4921;\n                    if (_4902 == 2)\n                    {\n                        _4921 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4929;\n                        if (_4902 == 3)\n                        {\n                            _4929 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4939 = bvec3(_4902 == 4);\n                            _4929 = vec3(_4939.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4939.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4939.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4921 = _4929;\n                    }\n                    _4913 = _4921;\n                }\n                _4905 = _4913;\n            }\n            paint = mix(_4905, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4961 = int(fa_shadows[25].x + 0.5);\n    float _4971 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4974 = _4961 > 0;\n    bool _4983;\n    if (_4974)\n    {\n        int param = _4961 - 1;\n        _4983 = _4971 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4983 = _4974;\n    }\n    if (_4983)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4987 = _4961 > 1;\n        bool _4994;\n        if (_4987)\n        {\n            _4994 = _4971 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4994 = _4987;\n        }\n        if (_4994)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4998 = _4961 > 2;\n        bool _5005;\n        if (_4998)\n        {\n            _5005 = _4971 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5005 = _4998;\n        }\n        if (_5005)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5009 = _4961 > 3;\n        bool _5016;\n        if (_5009)\n        {\n            _5016 = _4971 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5016 = _5009;\n        }\n        if (_5016)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _13272 = int(fa_pv_info.x + 0.5);\n    vec3 _13276;\n    if (_13272 == 0)\n    {\n        _13276 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _13283;\n        if (_13272 == 1)\n        {\n            _13283 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _13293 = bvec3(_13272 == 2);\n            _13283 = vec3(_13293.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _13293.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _13293.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _13276 = _13283;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _13276 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10303 = ivec2(frag) & ivec2(3);\n    int _10306 = _10303.x;\n    int _10309 = _10303.y;\n    int _10310 = _10309 & 1;\n    int _10323 = _10309 >> 1;\n    return (float((4 * ((2 * ((_10306 & 1) ^ _10310)) + _10310)) + ((2 * ((_10306 >> 1) ^ _10323)) + _10323)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10346 = fa_mesh_fs_params[55].z > 0.5;\n    if (_10346)\n    {\n        vec3 param = c;\n        vec3 _10351 = fa_linear_to_srgb(param);\n        c = _10351;\n    }\n    float _10356 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _10361;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _10371;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n        {\n            _10371 = fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _10371 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10371, 0.0);\n        _10361 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10361 = 0.5;\n    }\n    c = floor((c * _10356) + vec3(_10361)) / vec3(_10356);\n    if (_10346)\n    {\n        vec3 param_2 = c;\n        vec3 _10401 = fa_srgb_to_linear(param_2);\n        c = _10401;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _14488 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _14488 = -_14488;\n    }\n    vec2 param = fa_uv;\n    vec2 _13525 = fa_retro_uv(param);\n    bool _13532 = fa_mesh_fs_params[66].x > 0.0;\n    bool _13540;\n    if (_13532)\n    {\n        _13540 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _13540 = _13532;\n    }\n    vec4 _13541;\n    if (_13540)\n    {\n        _13541 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _13541 = fa_mesh_fs_params[0];\n    }\n    vec3 _13553 = normalize(_13541.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _14488, fa_world_tangent, _13525, fa_vertex_color, _13553, gl_FrontFacing);\n    Surface _13561 = fa_standard_surface(param_2);\n    vec3 _14519 = _13561.albedo;\n    float _14520 = _13561.alpha;\n    vec3 _14521 = _13561.normal;\n    float _14522 = _13561.metallic;\n    float _14523 = _13561.roughness;\n    float _14524 = _13561.occlusion;\n    vec3 _14525 = _13561.emission;\n    float _14526 = _13561.clearcoat;\n    float _14527 = _13561.clearcoat_roughness;\n    vec3 _14528 = _13561.sheen_color;\n    float _14529 = _13561.sheen_roughness;\n    float _14530 = _13561.anisotropy;\n    float _14531 = _13561.anisotropy_rotation;\n    float _14532 = _13561.specular;\n    float _14533 = _13561.ior;\n    vec3 _14534 = _13561.specular_color;\n    float _14535 = _13561.transmission;\n    float _14536 = _13561.thickness;\n    vec3 _14537 = _13561.attenuation_color;\n    float _14538 = _13561.attenuation_distance;\n    float _14539 = _13561.hair;\n    float _14540 = _13561.hair_shift;\n    float _14541 = _13561.hair_secondary_shift;\n    vec3 _14542 = _13561.hair_secondary_color;\n    float _14543 = _13561.hair_wrap;\n    vec2 _14544 = _13561.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _14488, fa_world_tangent, _13525, fa_vertex_color, _13553, gl_FrontFacing);\n    Surface param_4 = _13561;\n    surface(param_3, param_4);\n    _14519 = param_4.albedo;\n    _14520 = param_4.alpha;\n    _14521 = param_4.normal;\n    _14522 = param_4.metallic;\n    _14523 = param_4.roughness;\n    _14524 = param_4.occlusion;\n    _14525 = param_4.emission;\n    _14526 = param_4.clearcoat;\n    _14527 = param_4.clearcoat_roughness;\n    _14528 = param_4.sheen_color;\n    _14529 = param_4.sheen_roughness;\n    _14530 = param_4.anisotropy;\n    _14531 = param_4.anisotropy_rotation;\n    _14532 = param_4.specular;\n    _14533 = param_4.ior;\n    _14534 = param_4.specular_color;\n    _14535 = param_4.transmission;\n    _14536 = param_4.thickness;\n    _14537 = param_4.attenuation_color;\n    _14538 = param_4.attenuation_distance;\n    _14539 = param_4.hair;\n    _14540 = param_4.hair_shift;\n    _14541 = param_4.hair_secondary_shift;\n    _14542 = param_4.hair_secondary_color;\n    _14543 = param_4.hair_wrap;\n    _14544 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _14488;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _14519 = param_7;\n    _14521 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_14519, _14520, _14521, _14522, _14523, _14524, _14525, _14526, _14527, _14528, _14529, _14530, _14531, _14532, _14533, _14534, _14535, _14536, _14537, _14538, _14539, _14540, _14541, _14542, _14543, _14544);\n        vec3 param_10 = _14488;\n        fa_apply_weather(param_9, param_10);\n        _14519 = param_9.albedo;\n        _14520 = param_9.alpha;\n        _14521 = param_9.normal;\n        _14522 = param_9.metallic;\n        _14523 = param_9.roughness;\n        _14524 = param_9.occlusion;\n        _14525 = param_9.emission;\n        _14526 = param_9.clearcoat;\n        _14527 = param_9.clearcoat_roughness;\n        _14528 = param_9.sheen_color;\n        _14529 = param_9.sheen_roughness;\n        _14530 = param_9.anisotropy;\n        _14531 = param_9.anisotropy_rotation;\n        _14532 = param_9.specular;\n        _14533 = param_9.ior;\n        _14534 = param_9.specular_color;\n        _14535 = param_9.transmission;\n        _14536 = param_9.thickness;\n        _14537 = param_9.attenuation_color;\n        _14538 = param_9.attenuation_distance;\n        _14539 = param_9.hair;\n        _14540 = param_9.hair_shift;\n        _14541 = param_9.hair_secondary_shift;\n        _14542 = param_9.hair_secondary_color;\n        _14543 = param_9.hair_wrap;\n        _14544 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _14519;\n    }\n    else\n    {\n        vec3 _13613 = normalize(_14521);\n        bool _13619 = fa_mesh_fs_params[54].y > 0.5;\n        bool _13625;\n        if (_13619)\n        {\n            _13625 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _13625 = _13619;\n        }\n        if (_13625)\n        {\n            vec3 param_11 = _13613;\n            vec3 param_12 = _13553;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _13636 = clamp(_14522, 0.0, 1.0);\n        float _13640 = clamp(_14523, 0.0500000007450580596923828125, 1.0);\n        float _13644 = _13640 * _13640;\n        float _13648 = _13644 * _13644;\n        float _13653 = max(dot(_13613, _13553), 9.9999997473787516355514526367188e-05);\n        float _13659 = 1.0 - _13636;\n        float _13660 = clamp(_14535, 0.0, 1.0) * _13659;\n        vec3 _13669 = (_14519 * _13659) * (1.0 - _13660);\n        vec3 _13676 = mix(vec3(0.039999999105930328369140625), _14519, vec3(_13636));\n        vec3 f0 = _13676;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _14488, fa_world_tangent, _13525, fa_vertex_color, _13553, gl_FrontFacing);\n        Surface param_14 = Surface(_14519, _14520, _14521, _14522, _14523, _14524, _14525, _14526, _14527, _14528, _14529, _14530, _14531, _14532, _14533, _14534, _14535, _14536, _14537, _14538, _14539, _14540, _14541, _14542, _14543, _14544);\n        vec3 param_15 = _13613;\n        vec3 param_16 = _13553;\n        float param_17 = _13636;\n        float param_18 = _13640;\n        vec3 param_19 = _13676;\n        FaLayers _13692 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        vec3 param_20 = _13613;\n        vec3 lit = (fa_indirect_diffuse(param_20) * _13669) * _14524;\n        if (_13692.on)\n        {\n            lit *= _13692.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _13790;\n        float _13861;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_21 = ln;\n            int _13733 = fa_cl_light(param_21);\n            int param_22 = _13733;\n            if (fa_baked_keep(param_22) <= 0.0)\n            {\n                continue;\n            }\n            bool _13747 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _13754;\n            if (_13747)\n            {\n                int param_23 = _13733;\n                _13754 = !fa_light_looped(param_23);\n            }\n            else\n            {\n                _13754 = _13747;\n            }\n            if (_13754)\n            {\n                continue;\n            }\n            vec3 sgn = _14488;\n            bool _13763 = fa_mesh_fs_params[59].x > 0.0;\n            bool _13770;\n            if (_13763)\n            {\n                int param_24 = _13733;\n                _13770 = fa_light_type(param_24) < 2.5;\n            }\n            else\n            {\n                _13770 = _13763;\n            }\n            if (_13770)\n            {\n                int param_25 = _13733;\n                vec3 param_26 = fa_world_pos;\n                vec3 param_27 = _14488;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27);\n            }\n            bool _13789;\n            if (_13692.on)\n            {\n                _13789 = _13692.coat > 0.0;\n            }\n            else\n            {\n                _13789 = _13692.on;\n            }\n            if (_13789)\n            {\n                _13790 = _13692.nc;\n            }\n            else\n            {\n                _13790 = _13613;\n            }\n            bool _13810;\n            if (!_13763)\n            {\n                _13810 = _13692.on && _13692.hair_on;\n            }\n            else\n            {\n                _13810 = _13763;\n            }\n            int param_28 = _13733;\n            vec3 param_29 = fa_world_pos;\n            vec3 param_30 = sgn;\n            vec3 param_31 = _13613;\n            vec3 param_32 = _13790;\n            bool param_33 = _13810;\n            LightSample _13825 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33);\n            float _13832 = dot(_13613, _13825.direction);\n            float _13833 = max(_13832, 0.0);\n            float _13839 = _13825.attenuation * _13825.shadow;\n            vec3 _13844 = normalize(_13825.direction + _13553);\n            float _13849 = max(dot(_13613, _13844), 0.0);\n            float _13854 = max(dot(_13553, _13844), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_13692.on)\n                {\n                    _13861 = _13692.f90;\n                }\n                else\n                {\n                    _13861 = 1.0;\n                }\n                int param_34 = _13733;\n                vec3 param_35 = fa_world_pos;\n                vec3 param_36 = _13613;\n                vec3 param_37 = _13553;\n                vec3 param_38 = _13669;\n                vec3 param_39 = f0;\n                float param_40 = _13861;\n                float param_41 = _13640;\n                float param_42 = _13653;\n                float param_43 = _13839;\n                vec3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43);\n                if (_13692.on)\n                {\n                    FaLayers param_44 = _13692;\n                    vec3 param_45 = area;\n                    int param_46 = _13733;\n                    vec3 param_47 = _13613;\n                    vec3 param_48 = _13553;\n                    vec3 param_49 = _13825.direction;\n                    float param_50 = _13653;\n                    float param_51 = _13839;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_13692.on)\n                {\n                    FaLayers param_52 = _13692;\n                    vec3 param_53 = _13669;\n                    vec3 param_54 = f0;\n                    vec3 param_55 = _13613;\n                    vec3 param_56 = _13553;\n                    vec3 param_57 = _13825.direction;\n                    vec3 param_58 = _13844;\n                    float param_59 = _13833;\n                    float param_60 = _13653;\n                    float param_61 = _13849;\n                    float param_62 = _13854;\n                    float param_63 = _13644;\n                    float param_64 = _13648;\n                    int param_65 = _13733;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65) * fa_light_tint) * _13839));\n                }\n                else\n                {\n                    float _13965 = ((_13849 * _13849) * (_13648 - 1.0)) + 1.0;\n                    int param_66 = _13733;\n                    lit += (((_13669 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _13854, 5.0))) * (((_13648 / ((3.1415927410125732421875 * _13965) * _13965)) * (0.5 / max(mix((2.0 * _13833) * _13653, _13833 + _13653, _13644), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _13833))) * (fa_light_rgb(param_66) * fa_light_tint)) * (_13833 * _13839));\n                }\n            }\n            if (_13763 && (!fa_light_is_area))\n            {\n                float _14033 = clamp(-_13832, 0.0, 1.0);\n                if (_14033 > 0.0)\n                {\n                    int param_67 = _13733;\n                    lit += (((_13669 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_67) * fa_light_tint)) * (((_13839 * _14033) * pow(clamp(dot(_13553, -_13825.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_68 = fa_world_pos;\n            vec3 param_69 = _13669;\n            vec3 param_70 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _14085 = fa_rt_many(param_68, param_69, param_70);\n            lit += _14085;\n        }\n        FaLayers param_71 = _13692;\n        vec3 param_72 = _13613;\n        vec3 param_73 = _13553;\n        vec3 param_74 = f0;\n        float param_75 = _13640;\n        float param_76 = _14524;\n        vec3 param_77 = _13613;\n        float param_78 = _13640;\n        lit += (fa_layers_ibl(param_71, param_72, param_73, param_74, param_75, param_76) * fa_pv_reflect(param_77, param_78));\n        if (_13660 > 0.0)\n        {\n            float _14116;\n            if (_13692.on)\n            {\n                _14116 = _13692.f90;\n            }\n            else\n            {\n                _14116 = 1.0;\n            }\n            float _14124;\n            if (_13692.on)\n            {\n                _14124 = _13692.base_scale;\n            }\n            else\n            {\n                _14124 = 1.0;\n            }\n            Surface param_79 = Surface(_14519, _14520, _14521, _14522, _14523, _14524, _14525, _14526, _14527, _14528, _14529, _14530, _14531, _14532, _14533, _14534, _14535, _14536, _14537, _14538, _14539, _14540, _14541, _14542, _14543, _14544);\n            vec3 param_80 = _13613;\n            vec3 param_81 = _13553;\n            float param_82 = _13640;\n            vec3 param_83 = f0;\n            float param_84 = _14116;\n            float param_85 = _14124;\n            float param_86 = _13660;\n            float param_87 = fa_tr_blend;\n            vec3 _14148 = fa_transmitted(param_79, param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87);\n            fa_tr_blend = param_87;\n            lit += _14148;\n        }\n        result = lit;\n    }\n    vec3 _14155 = result;\n    vec3 _14156 = _14155 + _14525;\n    result = _14156;\n    vec3 param_88 = _14156;\n    vec3 param_89 = fa_world_pos;\n    vec3 _14162 = fa_shadow_debug(param_88, param_89);\n    result = _14162;\n    vec3 param_90 = _14162;\n    result = fa_pv_debug(param_90);\n    bool _14168 = fa_mesh_fs_params[7].w > 0.0;\n    bool _14175;\n    if (!_14168)\n    {\n        _14175 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _14175 = _14168;\n    }\n    if (_14175)\n    {\n        bool _14191;\n        if (_13532)\n        {\n            _14191 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _14191 = _13532;\n        }\n        vec4 _14192;\n        if (_14191)\n        {\n            _14192 = fa_mesh_fs_params[65];\n        }\n        else\n        {\n            _14192 = fa_mesh_fs_params[0];\n        }\n        vec3 _14202 = fa_world_pos - _14192.xyz;\n        float _14208 = dot(_14202, fa_mesh_fs_params[9].xyz);\n        bool _14212 = fa_mesh_fs_params[9].w > 0.5;\n        float _14213;\n        if (_14212)\n        {\n            _14213 = _14208;\n        }\n        else\n        {\n            _14213 = length(_14202);\n        }\n        float _14225 = _14213 - fa_mesh_fs_params[8].x;\n        if (_14225 > 0.0)\n        {\n            float _14234 = fa_mesh_fs_params[7].w * _14225;\n            float tau = _14234 * _14234;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _14250;\n                if (_14212)\n                {\n                    _14250 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _14208);\n                }\n                else\n                {\n                    bool _14270;\n                    if (_13532)\n                    {\n                        _14270 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n                    }\n                    else\n                    {\n                        _14270 = _13532;\n                    }\n                    vec4 _14271;\n                    if (_14270)\n                    {\n                        _14271 = fa_mesh_fs_params[65];\n                    }\n                    else\n                    {\n                        _14271 = fa_mesh_fs_params[0];\n                    }\n                    _14250 = _14271.y;\n                }\n                float _14290 = mix(_14250, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _14213, 0.0, 1.0));\n                float _14294 = fa_world_pos.y - _14290;\n                float _14299 = _14290 - fa_mesh_fs_params[8].z;\n                float _14304 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _14307 = _14299 <= 0.0;\n                bool _14308 = !_14307;\n                bool _14314;\n                if (_14308)\n                {\n                    _14314 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14314 = _14307;\n                }\n                float _14315;\n                if (_14314)\n                {\n                    _14315 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _14315 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _14299, 80.0));\n                }\n                bool _14342;\n                if (_14308)\n                {\n                    _14342 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14342 = _14307;\n                }\n                float _14343;\n                if (_14342)\n                {\n                    _14343 = fa_mesh_fs_params[8].y * _14299;\n                }\n                else\n                {\n                    _14343 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _14299, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _14368 = _14304 <= 0.0;\n                bool _14375;\n                if (!_14368)\n                {\n                    _14375 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14375 = _14368;\n                }\n                float _14376;\n                if (_14375)\n                {\n                    _14376 = fa_mesh_fs_params[8].y * _14304;\n                }\n                else\n                {\n                    _14376 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _14304, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _14403;\n                if (abs(_14294) < 0.001000000047497451305389404296875)\n                {\n                    _14403 = _14315;\n                }\n                else\n                {\n                    _14403 = (_14376 - _14343) / _14294;\n                }\n                tau += (_14225 * max(_14403, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_14213 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _14456 = 1.0 - fa_tr_blend;\n        result /= vec3(_14456);\n        _14520 *= _14456;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_91 = result;\n        vec3 _14473 = fa_retro_depth(param_91);\n        result = _14473;\n    }\n    fa_frag_color = vec4(result, _14520);\n}\n\n",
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
            "inst_name": "_62",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_170",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
            "inst_name": "_2619",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _354 = int(fa_skin[0].y);\n    return (_354 == (-2)) ? fa_anim_header : _354;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _364 = fa_morph_header();\n    if (_364 < 0)\n    {\n        return;\n    }\n    int param = _364;\n    vec4 _373 = fa_pal_texel(param);\n    int _379 = min(int(_373.x), 64);\n    int _383 = int(_373.y);\n    int _388 = max(int(_373.z), 1);\n    int _392 = int(_373.w);\n    int _395 = _392 & 1;\n    int _396 = 1 + _395;\n    int _400 = _396 + ((_392 >> 1) & 1);\n    if (gl_VertexID >= _383)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _440;\n    for (int i = 0; i < _379; i++)\n    {\n        int param_1 = (_364 + 1) + (i >> 1);\n        vec4 _435 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _440 = _435.xy;\n        }\n        else\n        {\n            _440 = _435.zw;\n        }\n        int _458 = ((int(_440.x) * _383) + gl_VertexID) * _400;\n        int param_2 = _458;\n        int param_3 = _388;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _440.y);\n        if (shading)\n        {\n            if (_395 != 0)\n            {\n                int param_4 = _458 + 1;\n                int param_5 = _388;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _440.y);\n            }\n            if ((_392 & 2) != 0)\n            {\n                int param_6 = _458 + _396;\n                int param_7 = _388;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _440.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _517 = tangent;\n    vec3 _519 = _517.xyz + dt;\n    tangent.x = _519.x;\n    tangent.y = _519.y;\n    tangent.z = _519.z;\n    bool _533;\n    if (shading)\n    {\n        _533 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _533 = shading;\n    }\n    if (_533)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_392 & 2) != 0)\n        {\n            vec4 _549 = tangent;\n            vec4 _551 = tangent;\n            vec4 _556 = tangent;\n            vec3 _558 = _556.xyz * inversesqrt(max(dot(_549.xyz, _551.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _558.x;\n            tangent.y = _558.y;\n            tangent.z = _558.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _236 = cross(model[1].xyz, model[2].xyz);\n    float _240 = (dot(model[0].xyz, _236) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_236 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _240, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _240), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _590 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _750 = _590.uv;\n    VertexData param_6 = _590;\n    vertex(param_6);\n    _750 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _621 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _621;\n    vec4 param_7 = _621;\n    vec4 _624 = fa_retro_snap(param_7);\n    clip = _624;\n    vec2 param_8 = _750;\n    vec4 param_9 = _624;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_94",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_200",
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
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_351",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
            "inst_name": "_2619",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _328 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _328) & 65535u);\n    return float((weights[i >> 1] >> _328) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _375 = int(fa_skin[1].x);\n    if (_375 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _392 = uintBitsToFloat(weights[i]);\n            int _405 = base + ((int(joints[i]) + ((_392 < 0.0) ? 256 : 0)) * 3);\n            float _408 = abs(_392);\n            int param = _405;\n            r0 += (fa_pal_texel(param) * _408);\n            int param_1 = _405 + 1;\n            r1 += (fa_pal_texel(param_1) * _408);\n            int param_2 = _405 + 2;\n            r2 += (fa_pal_texel(param_2) * _408);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _375)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _459 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_459 == 0.0)\n            {\n                break;\n            }\n            int _470 = base + (param_6 * 3);\n            total += _459;\n            int param_7 = _470;\n            r0 += (fa_pal_texel(param_7) * _459);\n            int param_8 = _470 + 1;\n            r1 += (fa_pal_texel(param_8) * _459);\n            int param_9 = _470 + 2;\n            r2 += (fa_pal_texel(param_9) * _459);\n        }\n        if ((_375 < 8) && (total > 0.0))\n        {\n            vec4 _508 = vec4(total);\n            r0 /= _508;\n            r1 /= _508;\n            r2 /= _508;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _225 = cross(model[1].xyz, model[2].xyz);\n    float _229 = (dot(model[0].xyz, _225) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_225 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _229, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _229), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_91)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _91;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _582 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _737 = _582.uv;\n    VertexData param_6 = _582;\n    vertex(param_6);\n    _737 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _613 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _613;\n    vec4 param_7 = _613;\n    vec4 _616 = fa_retro_snap(param_7);\n    clip = _616;\n    vec2 param_8 = _737;\n    vec4 param_9 = _616;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _698 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _698;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_84",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_189",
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
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_362",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
            "inst_name": "_2619",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _613 = int(fa_skin[0].y);\n    return (_613 == (-2)) ? fa_anim_header : _613;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _623 = fa_morph_header();\n    if (_623 < 0)\n    {\n        return;\n    }\n    int param = _623;\n    vec4 _632 = fa_pal_texel(param);\n    int _638 = min(int(_632.x), 64);\n    int _642 = int(_632.y);\n    int _647 = max(int(_632.z), 1);\n    int _651 = int(_632.w);\n    int _654 = _651 & 1;\n    int _655 = 1 + _654;\n    int _659 = _655 + ((_651 >> 1) & 1);\n    if (gl_VertexID >= _642)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _699;\n    for (int i = 0; i < _638; i++)\n    {\n        int param_1 = (_623 + 1) + (i >> 1);\n        vec4 _694 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _699 = _694.xy;\n        }\n        else\n        {\n            _699 = _694.zw;\n        }\n        int _717 = ((int(_699.x) * _642) + gl_VertexID) * _659;\n        int param_2 = _717;\n        int param_3 = _647;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _699.y);\n        if (shading)\n        {\n            if (_654 != 0)\n            {\n                int param_4 = _717 + 1;\n                int param_5 = _647;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _699.y);\n            }\n            if ((_651 & 2) != 0)\n            {\n                int param_6 = _717 + _655;\n                int param_7 = _647;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _699.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _776 = tangent;\n    vec3 _778 = _776.xyz + dt;\n    tangent.x = _778.x;\n    tangent.y = _778.y;\n    tangent.z = _778.z;\n    bool _792;\n    if (shading)\n    {\n        _792 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _792 = shading;\n    }\n    if (_792)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_651 & 2) != 0)\n        {\n            vec4 _808 = tangent;\n            vec4 _810 = tangent;\n            vec4 _815 = tangent;\n            vec3 _817 = _815.xyz * inversesqrt(max(dot(_808.xyz, _810.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _817.x;\n            tangent.y = _817.y;\n            tangent.z = _817.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _354 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _354) & 65535u);\n    return float((weights[i >> 1] >> _354) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _401 = int(fa_skin[1].x);\n    if (_401 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _418 = uintBitsToFloat(weights[i]);\n            int _431 = base + ((int(joints[i]) + ((_418 < 0.0) ? 256 : 0)) * 3);\n            float _434 = abs(_418);\n            int param = _431;\n            r0 += (fa_pal_texel(param) * _434);\n            int param_1 = _431 + 1;\n            r1 += (fa_pal_texel(param_1) * _434);\n            int param_2 = _431 + 2;\n            r2 += (fa_pal_texel(param_2) * _434);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _401)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _485 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_485 == 0.0)\n            {\n                break;\n            }\n            int _496 = base + (param_6 * 3);\n            total += _485;\n            int param_7 = _496;\n            r0 += (fa_pal_texel(param_7) * _485);\n            int param_8 = _496 + 1;\n            r1 += (fa_pal_texel(param_8) * _485);\n            int param_9 = _496 + 2;\n            r2 += (fa_pal_texel(param_9) * _485);\n        }\n        if ((_401 < 8) && (total > 0.0))\n        {\n            vec4 _534 = vec4(total);\n            r0 /= _534;\n            r1 /= _534;\n            r2 /= _534;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _849 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1019 = _849.uv;\n    VertexData param_6 = _849;\n    vertex(param_6);\n    _1019 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _880 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _880;\n    vec4 param_7 = _880;\n    vec4 _883 = fa_retro_snap(param_7);\n    clip = _883;\n    vec2 param_8 = _1019;\n    vec4 param_9 = _883;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _985 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _985;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_110",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_215",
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
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_388",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
            "inst_name": "_2619",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _229) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _364;\n    if (has_prev)\n    {\n        _364 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _364 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _379 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _635 = _379.uv;\n    VertexData param_6 = _379;\n    vertex(param_6);\n    _635 = param_6.uv;\n    mat4 _387 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _394 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _413 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _394;\n    vec4 clip = _413;\n    vec4 param_7 = _413;\n    vec4 _419 = fa_retro_snap(param_7);\n    clip = _419;\n    vec2 param_8 = _635;\n    vec4 param_9 = _419;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_387 * _394).z;\n    fa_pre_r0 = vec3(_387[0].x, _387[1].x, _387[2].x);\n    fa_pre_r1 = vec3(_387[0].y, _387[1].y, _387[2].y);\n    fa_pre_r2 = vec3(_387[0].z, _387[1].z, _387[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_364)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _394).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[67];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _209;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    vec3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    vec3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    vec3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _262 = fa_tex_fix(param_2, param_3);\n    vec4 _977 = base_t;\n    _977.x = _262.x;\n    _977.y = _262.y;\n    _977.z = _262.z;\n    base_t = _977;\n    vec4 _278 = (_977 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _920 = i.world_normal;\n    vec2 _943 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _317 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_317 * 2.0) - vec3(1.0);\n        bool _325 = fa_mesh_fs_params[58].w > 0.5;\n        bool _332;\n        if (_325)\n        {\n            _332 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _943 = m.xy;\n        }\n        else\n        {\n            vec3 _341 = m;\n            vec2 _343 = _341.xy * fa_mesh_fs_params[6].x;\n            vec3 _985 = _341;\n            _985.x = _343.x;\n            _985.y = _343.y;\n            m = _985;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _985;\n            _920 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _374 = fa_tex_fix(param_12, param_13);\n    vec4 _988 = mrt;\n    _988.x = _374.x;\n    _988.y = _374.y;\n    _988.z = _374.z;\n    mrt = _988;\n    vec4 _406 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _450 = fa_tex_fix(param_20, param_21);\n    float _925 = fa_mesh_fs_params[20].x;\n    float _926 = fa_mesh_fs_params[20].y;\n    float _929 = fa_mesh_fs_params[20].z;\n    float _928 = fa_mesh_fs_params[21].w;\n    float _931 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _925 *= _418.y;\n            _926 *= _418.z;\n            _928 *= _406.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _929 *= mrt.x;\n            _931 *= mrt.w;\n        }\n    }\n    return Surface(_278.xyz, _278.w, _920, clamp(fa_mesh_fs_params[5].x * _374.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _374.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_418.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _450), _925, _926, fa_mesh_fs_params[21].xyz, _928, _929, fa_mesh_fs_params[20].w, _931, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _943);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _791 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _791 = -_791;\n    }\n    vec2 param = fa_uv;\n    vec2 _620 = fa_retro_uv(param);\n    bool _628 = fa_mesh_fs_params[66].x > 0.0;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    vec4 _637;\n    if (_636)\n    {\n        _637 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _637 = fa_mesh_fs_params[0];\n    }\n    vec3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _791, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _791, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _665 = normalize(param_3.normal);\n    vec3 _680 = normalize(vec3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    vec2 e = _680.xy / vec2((abs(_680.x) + abs(_680.y)) + abs(_692));\n    if (_692 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_80",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_193",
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
            "inst_name": "_360",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_203",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _381 = int(fa_skin[0].y);\n    return (_381 == (-2)) ? fa_anim_header : _381;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _391 = fa_morph_header();\n    if (_391 < 0)\n    {\n        return;\n    }\n    int param = _391;\n    vec4 _400 = fa_pal_texel(param);\n    int _406 = min(int(_400.x), 64);\n    int _410 = int(_400.y);\n    int _415 = max(int(_400.z), 1);\n    int _419 = int(_400.w);\n    int _422 = _419 & 1;\n    int _423 = 1 + _422;\n    int _427 = _423 + ((_419 >> 1) & 1);\n    if (gl_VertexID >= _410)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _467;\n    for (int i = 0; i < _406; i++)\n    {\n        int param_1 = (_391 + 1) + (i >> 1);\n        vec4 _462 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _410) + gl_VertexID) * _427;\n        int param_2 = _485;\n        int param_3 = _415;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _467.y);\n        if (shading)\n        {\n            if (_422 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _415;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _467.y);\n            }\n            if ((_419 & 2) != 0)\n            {\n                int param_6 = _485 + _423;\n                int param_7 = _415;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _544 = tangent;\n    vec3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n    bool _560;\n    if (shading)\n    {\n        _560 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _560 = shading;\n    }\n    if (_560)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_419 & 2) != 0)\n        {\n            vec4 _576 = tangent;\n            vec4 _578 = tangent;\n            vec4 _583 = tangent;\n            vec3 _585 = _583.xyz * inversesqrt(max(dot(_576.xyz, _578.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _585.x;\n            tangent.y = _585.y;\n            tangent.z = _585.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _124 = fa_mesh_vs_params[11].x > 0.0;\n    bool _131;\n    if (_124)\n    {\n        _131 = p.w > 0.0;\n    }\n    else\n    {\n        _131 = _124;\n    }\n    if (_131)\n    {\n        vec2 _145 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        vec2 _161 = (floor(((_146.xy / vec2(_149)) * _145) + vec2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _173;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _612 = fa_pal_texel(param);\n    int _617 = min(int(_612.x), 64);\n    int _621 = int(_612.y);\n    int _626 = max(int(_612.z), 1);\n    int _630 = int(_612.w);\n    int _638 = (1 + (_630 & 1)) + ((_630 >> 1) & 1);\n    if (gl_VertexID >= _621)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _669;\n    for (int i = 0; i < _617; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _664 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _669 = _664.xy;\n        }\n        else\n        {\n            _669 = _664.zw;\n        }\n        int param_2 = ((int(_669.x) * _621) + gl_VertexID) * _638;\n        int param_3 = _626;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _669.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _705 = int(fa_skin[0].z);\n    int hp = _705;\n    if (_705 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _818;\n    if (has_prev)\n    {\n        _818 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _818 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1111 = _833.uv;\n    VertexData param_6 = _833;\n    vertex(param_6);\n    _1111 = param_6.uv;\n    mat4 _841 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _848 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _867 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _848;\n    vec4 clip = _867;\n    vec4 param_7 = _867;\n    vec4 _873 = fa_retro_snap(param_7);\n    clip = _873;\n    vec2 param_8 = _1111;\n    vec4 param_9 = _873;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_841 * _848).z;\n    fa_pre_r0 = vec3(_841[0].x, _841[1].x, _841[2].x);\n    fa_pre_r1 = vec3(_841[0].y, _841[1].y, _841[2].y);\n    fa_pre_r2 = vec3(_841[0].z, _841[1].z, _841[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_818)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _848).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_117",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_228",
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
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_378",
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
            "inst_name": "_814",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_203",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _358 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _358) & 65535u);\n    return float((weights[i >> 1] >> _358) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _404 = int(fa_skin[1].x);\n    if (_404 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _421 = uintBitsToFloat(weights[i]);\n            int _434 = base + ((int(joints[i]) + ((_421 < 0.0) ? 256 : 0)) * 3);\n            float _437 = abs(_421);\n            int param = _434;\n            r0 += (fa_pal_texel(param) * _437);\n            int param_1 = _434 + 1;\n            r1 += (fa_pal_texel(param_1) * _437);\n            int param_2 = _434 + 2;\n            r2 += (fa_pal_texel(param_2) * _437);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _404)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _488 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_488 == 0.0)\n            {\n                break;\n            }\n            int _499 = base + (param_6 * 3);\n            total += _488;\n            int param_7 = _499;\n            r0 += (fa_pal_texel(param_7) * _488);\n            int param_8 = _499 + 1;\n            r1 += (fa_pal_texel(param_8) * _488);\n            int param_9 = _499 + 2;\n            r2 += (fa_pal_texel(param_9) * _488);\n        }\n        if ((_404 < 8) && (total > 0.0))\n        {\n            vec4 _537 = vec4(total);\n            r0 /= _537;\n            r1 /= _537;\n            r2 /= _537;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _622 = int(fa_skin[1].x);\n    if (_622 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _639 = uintBitsToFloat(weights[i]);\n            int _651 = base + ((int(joints[i]) + ((_639 < 0.0) ? 256 : 0)) * 3);\n            float _654 = abs(_639);\n            int param = _651;\n            r0 += (fa_prev_pal_texel(param) * _654);\n            int param_1 = _651 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _654);\n            int param_2 = _651 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _654);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _622)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _705 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_705 == 0.0)\n            {\n                break;\n            }\n            int _716 = base + (param_6 * 3);\n            total += _705;\n            int param_7 = _716;\n            r0 += (fa_prev_pal_texel(param_7) * _705);\n            int param_8 = _716 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _705);\n            int param_9 = _716 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _705);\n        }\n        if ((_622 < 8) && (total > 0.0))\n        {\n            vec4 _754 = vec4(total);\n            r0 /= _754;\n            r1 /= _754;\n            r2 /= _754;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _876;\n    if (has_prev)\n    {\n        _876 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _876 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _891 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1173 = _891.uv;\n    VertexData param_6 = _891;\n    vertex(param_6);\n    _1173 = param_6.uv;\n    mat4 _899 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _906 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _925 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _906;\n    vec4 clip = _925;\n    vec4 param_7 = _925;\n    vec4 _931 = fa_retro_snap(param_7);\n    clip = _931;\n    vec2 param_8 = _1173;\n    vec4 param_9 = _931;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_899 * _906).z;\n    fa_pre_r0 = vec3(_899[0].x, _899[1].x, _899[2].x);\n    fa_pre_r1 = vec3(_899[0].y, _899[1].y, _899[2].y);\n    fa_pre_r2 = vec3(_899[0].z, _899[1].z, _899[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_876)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _906).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1131;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_110",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_220",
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
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_392",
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
            "inst_name": "_872",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_203",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _864 = int(fa_skin[0].y);\n    return (_864 == (-2)) ? fa_anim_header : _864;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _874 = fa_morph_header();\n    if (_874 < 0)\n    {\n        return;\n    }\n    int param = _874;\n    vec4 _883 = fa_pal_texel(param);\n    int _889 = min(int(_883.x), 64);\n    int _893 = int(_883.y);\n    int _898 = max(int(_883.z), 1);\n    int _902 = int(_883.w);\n    int _905 = _902 & 1;\n    int _906 = 1 + _905;\n    int _910 = _906 + ((_902 >> 1) & 1);\n    if (gl_VertexID >= _893)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _950;\n    for (int i = 0; i < _889; i++)\n    {\n        int param_1 = (_874 + 1) + (i >> 1);\n        vec4 _945 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _950 = _945.xy;\n        }\n        else\n        {\n            _950 = _945.zw;\n        }\n        int _968 = ((int(_950.x) * _893) + gl_VertexID) * _910;\n        int param_2 = _968;\n        int param_3 = _898;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _950.y);\n        if (shading)\n        {\n            if (_905 != 0)\n            {\n                int param_4 = _968 + 1;\n                int param_5 = _898;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _950.y);\n            }\n            if ((_902 & 2) != 0)\n            {\n                int param_6 = _968 + _906;\n                int param_7 = _898;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _950.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1027 = tangent;\n    vec3 _1029 = _1027.xyz + dt;\n    tangent.x = _1029.x;\n    tangent.y = _1029.y;\n    tangent.z = _1029.z;\n    bool _1043;\n    if (shading)\n    {\n        _1043 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1043 = shading;\n    }\n    if (_1043)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_902 & 2) != 0)\n        {\n            vec4 _1059 = tangent;\n            vec4 _1061 = tangent;\n            vec4 _1066 = tangent;\n            vec3 _1068 = _1066.xyz * inversesqrt(max(dot(_1059.xyz, _1061.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1068.x;\n            tangent.y = _1068.y;\n            tangent.z = _1068.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _389 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _389) & 65535u);\n    return float((weights[i >> 1] >> _389) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _435 = int(fa_skin[1].x);\n    if (_435 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _452 = uintBitsToFloat(weights[i]);\n            int _465 = base + ((int(joints[i]) + ((_452 < 0.0) ? 256 : 0)) * 3);\n            float _468 = abs(_452);\n            int param = _465;\n            r0 += (fa_pal_texel(param) * _468);\n            int param_1 = _465 + 1;\n            r1 += (fa_pal_texel(param_1) * _468);\n            int param_2 = _465 + 2;\n            r2 += (fa_pal_texel(param_2) * _468);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _435)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _519 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_519 == 0.0)\n            {\n                break;\n            }\n            int _530 = base + (param_6 * 3);\n            total += _519;\n            int param_7 = _530;\n            r0 += (fa_pal_texel(param_7) * _519);\n            int param_8 = _530 + 1;\n            r1 += (fa_pal_texel(param_8) * _519);\n            int param_9 = _530 + 2;\n            r2 += (fa_pal_texel(param_9) * _519);\n        }\n        if ((_435 < 8) && (total > 0.0))\n        {\n            vec4 _568 = vec4(total);\n            r0 /= _568;\n            r1 /= _568;\n            r2 /= _568;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _287 = cross(model[1].xyz, model[2].xyz);\n    float _291 = (dot(model[0].xyz, _287) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_287 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _291, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _291), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _147 = fa_mesh_vs_params[11].x > 0.0;\n    bool _154;\n    if (_147)\n    {\n        _154 = p.w > 0.0;\n    }\n    else\n    {\n        _154 = _147;\n    }\n    if (_154)\n    {\n        vec2 _168 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        vec2 _184 = (floor(((_169.xy / vec2(_172)) * _168) + vec2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _196;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _653 = int(fa_skin[1].x);\n    if (_653 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _670 = uintBitsToFloat(weights[i]);\n            int _682 = base + ((int(joints[i]) + ((_670 < 0.0) ? 256 : 0)) * 3);\n            float _685 = abs(_670);\n            int param = _682;\n            r0 += (fa_prev_pal_texel(param) * _685);\n            int param_1 = _682 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _685);\n            int param_2 = _682 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _685);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _653)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _736 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_736 == 0.0)\n            {\n                break;\n            }\n            int _747 = base + (param_6 * 3);\n            total += _736;\n            int param_7 = _747;\n            r0 += (fa_prev_pal_texel(param_7) * _736);\n            int param_8 = _747 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _736);\n            int param_9 = _747 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _736);\n        }\n        if ((_653 < 8) && (total > 0.0))\n        {\n            vec4 _785 = vec4(total);\n            r0 /= _785;\n            r1 /= _785;\n            r2 /= _785;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1095 = fa_pal_texel(param);\n    int _1100 = min(int(_1095.x), 64);\n    int _1104 = int(_1095.y);\n    int _1109 = max(int(_1095.z), 1);\n    int _1113 = int(_1095.w);\n    int _1121 = (1 + (_1113 & 1)) + ((_1113 >> 1) & 1);\n    if (gl_VertexID >= _1104)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1152;\n    for (int i = 0; i < _1100; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1147 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1152 = _1147.xy;\n        }\n        else\n        {\n            _1152 = _1147.zw;\n        }\n        int param_2 = ((int(_1152.x) * _1104) + gl_VertexID) * _1121;\n        int param_3 = _1109;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1152.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1188 = int(fa_skin[0].z);\n    int hp = _1188;\n    if (_1188 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1490 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1490) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1296;\n    if (has_prev)\n    {\n        _1296 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1296 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1311 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1610 = _1311.uv;\n    VertexData param_6 = _1311;\n    vertex(param_6);\n    _1610 = param_6.uv;\n    mat4 _1319 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1326 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1345 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1326;\n    vec4 clip = _1345;\n    vec4 param_7 = _1345;\n    vec4 _1351 = fa_retro_snap(param_7);\n    clip = _1351;\n    vec2 param_8 = _1610;\n    vec4 param_9 = _1351;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1319 * _1326).z;\n    fa_pre_r0 = vec3(_1319[0].x, _1319[1].x, _1319[2].x);\n    fa_pre_r1 = vec3(_1319[0].y, _1319[1].y, _1319[2].y);\n    fa_pre_r2 = vec3(_1319[0].z, _1319[1].z, _1319[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1296)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1326).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1572 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1572;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_141",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_251",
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
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_423",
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
            "inst_name": "_1292",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_203",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_88",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _277 = int(fa_skin[0].y);\n    return (_277 == (-2)) ? fa_anim_header : _277;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _287 = fa_morph_header();\n    if (_287 < 0)\n    {\n        return;\n    }\n    int param = _287;\n    vec4 _296 = fa_pal_texel(param);\n    int _302 = min(int(_296.x), 64);\n    int _306 = int(_296.y);\n    int _311 = max(int(_296.z), 1);\n    int _315 = int(_296.w);\n    int _318 = _315 & 1;\n    int _319 = 1 + _318;\n    int _323 = _319 + ((_315 >> 1) & 1);\n    if (gl_VertexID >= _306)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _363;\n    for (int i = 0; i < _302; i++)\n    {\n        int param_1 = (_287 + 1) + (i >> 1);\n        vec4 _358 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _363 = _358.xy;\n        }\n        else\n        {\n            _363 = _358.zw;\n        }\n        int _381 = ((int(_363.x) * _306) + gl_VertexID) * _323;\n        int param_2 = _381;\n        int param_3 = _311;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _363.y);\n        if (shading)\n        {\n            if (_318 != 0)\n            {\n                int param_4 = _381 + 1;\n                int param_5 = _311;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _363.y);\n            }\n            if ((_315 & 2) != 0)\n            {\n                int param_6 = _381 + _319;\n                int param_7 = _311;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _363.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _440 = tangent;\n    vec3 _442 = _440.xyz + dt;\n    tangent.x = _442.x;\n    tangent.y = _442.y;\n    tangent.z = _442.z;\n    bool _456;\n    if (shading)\n    {\n        _456 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _456 = shading;\n    }\n    if (_456)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_315 & 2) != 0)\n        {\n            vec4 _472 = tangent;\n            vec4 _474 = tangent;\n            vec4 _479 = tangent;\n            vec3 _481 = _479.xyz * inversesqrt(max(dot(_472.xyz, _474.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _481.x;\n            tangent.y = _481.y;\n            tangent.z = _481.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _159 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _159, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _159), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_109",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_118",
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
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_274",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _251 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _251) & 65535u);\n    return float((weights[i >> 1] >> _251) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _298 = int(fa_skin[1].x);\n    if (_298 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _315 = uintBitsToFloat(weights[i]);\n            int _328 = base + ((int(joints[i]) + ((_315 < 0.0) ? 256 : 0)) * 3);\n            float _331 = abs(_315);\n            int param = _328;\n            r0 += (fa_pal_texel(param) * _331);\n            int param_1 = _328 + 1;\n            r1 += (fa_pal_texel(param_1) * _331);\n            int param_2 = _328 + 2;\n            r2 += (fa_pal_texel(param_2) * _331);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _298)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _382 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_382 == 0.0)\n            {\n                break;\n            }\n            int _393 = base + (param_6 * 3);\n            total += _382;\n            int param_7 = _393;\n            r0 += (fa_pal_texel(param_7) * _382);\n            int param_8 = _393 + 1;\n            r1 += (fa_pal_texel(param_8) * _382);\n            int param_9 = _393 + 2;\n            r2 += (fa_pal_texel(param_9) * _382);\n        }\n        if ((_298 < 8) && (total > 0.0))\n        {\n            vec4 _431 = vec4(total);\n            r0 /= _431;\n            r1 /= _431;\n            r2 /= _431;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _143 = cross(model[1].xyz, model[2].xyz);\n    float _148 = (dot(model[0].xyz, _143) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_143 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _148, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _148), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _559 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _559;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_99",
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_285",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _277 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _277) & 65535u);\n    return float((weights[i >> 1] >> _277) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _324 = int(fa_skin[1].x);\n    if (_324 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _341 = uintBitsToFloat(weights[i]);\n            int _354 = base + ((int(joints[i]) + ((_341 < 0.0) ? 256 : 0)) * 3);\n            float _357 = abs(_341);\n            int param = _354;\n            r0 += (fa_pal_texel(param) * _357);\n            int param_1 = _354 + 1;\n            r1 += (fa_pal_texel(param_1) * _357);\n            int param_2 = _354 + 2;\n            r2 += (fa_pal_texel(param_2) * _357);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _324)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _408 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_408 == 0.0)\n            {\n                break;\n            }\n            int _419 = base + (param_6 * 3);\n            total += _408;\n            int param_7 = _419;\n            r0 += (fa_pal_texel(param_7) * _408);\n            int param_8 = _419 + 1;\n            r1 += (fa_pal_texel(param_8) * _408);\n            int param_9 = _419 + 2;\n            r2 += (fa_pal_texel(param_9) * _408);\n        }\n        if ((_324 < 8) && (total > 0.0))\n        {\n            vec4 _457 = vec4(total);\n            r0 /= _457;\n            r1 /= _457;\n            r2 /= _457;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _536 = int(fa_skin[0].y);\n    return (_536 == (-2)) ? fa_anim_header : _536;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _546 = fa_morph_header();\n    if (_546 < 0)\n    {\n        return;\n    }\n    int param = _546;\n    vec4 _555 = fa_pal_texel(param);\n    int _561 = min(int(_555.x), 64);\n    int _565 = int(_555.y);\n    int _570 = max(int(_555.z), 1);\n    int _574 = int(_555.w);\n    int _577 = _574 & 1;\n    int _578 = 1 + _577;\n    int _582 = _578 + ((_574 >> 1) & 1);\n    if (gl_VertexID >= _565)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _622;\n    for (int i = 0; i < _561; i++)\n    {\n        int param_1 = (_546 + 1) + (i >> 1);\n        vec4 _617 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _622 = _617.xy;\n        }\n        else\n        {\n            _622 = _617.zw;\n        }\n        int _640 = ((int(_622.x) * _565) + gl_VertexID) * _582;\n        int param_2 = _640;\n        int param_3 = _570;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _622.y);\n        if (shading)\n        {\n            if (_577 != 0)\n            {\n                int param_4 = _640 + 1;\n                int param_5 = _570;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _622.y);\n            }\n            if ((_574 & 2) != 0)\n            {\n                int param_6 = _640 + _578;\n                int param_7 = _570;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _622.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _699 = tangent;\n    vec3 _701 = _699.xyz + dt;\n    tangent.x = _701.x;\n    tangent.y = _701.y;\n    tangent.z = _701.z;\n    bool _715;\n    if (shading)\n    {\n        _715 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _715 = shading;\n    }\n    if (_715)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_574 & 2) != 0)\n        {\n            vec4 _731 = tangent;\n            vec4 _733 = tangent;\n            vec4 _738 = tangent;\n            vec3 _740 = _738.xyz * inversesqrt(max(dot(_731.xyz, _733.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _740.x;\n            tangent.y = _740.y;\n            tangent.z = _740.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _169 = cross(model[1].xyz, model[2].xyz);\n    float _174 = (dot(model[0].xyz, _169) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_169 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _174, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _174), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _826 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _826;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_125",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_133",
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
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_311",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
      },
      "fsFrom": "shadow"
    }
  }
}
