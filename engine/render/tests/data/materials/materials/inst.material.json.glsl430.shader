{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _150 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_150 >> 16) & 255), float((_150 >> 8) & 255), float(_150 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _211 = cross(model[1].xyz, model[2].xyz);\n    float _215 = (dot(model[0].xyz, _211) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_211 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _215, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _215), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _77 = fa_mesh_vs_params[11].x > 0.0;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        vec2 _98 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        vec2 _114 = (floor(((_99.xy / vec2(_102)) * _98) + vec2(0.5)) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _126;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _300 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _458 = _300.uv;\n    VertexData param_6 = _300;\n    vertex(param_6);\n    _458 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _331 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _331;\n    vec4 param_7 = _331;\n    vec4 _334 = fa_retro_snap(param_7);\n    clip = _334;\n    vec2 param_8 = _458;\n    vec4 param_9 = _334;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7023[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[67];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10322;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _10322 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10322 = uv;\n    }\n    return _10322;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1887 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1894;\n    if (!_1887)\n    {\n        _1894 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1894 = _1887;\n    }\n    bool _1902;\n    if (!_1894)\n    {\n        _1902 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1902 = _1894;\n    }\n    bool _1909;\n    if (!_1902)\n    {\n        _1909 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1909 = _1902;\n    }\n    bool _1916;\n    if (!_1909)\n    {\n        _1916 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1916 = _1909;\n    }\n    if (_1916)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1926 = vec4(world_pos, 1.0);\n    float _1932 = dot(fa_mesh_fs_params[16], _1926);\n    if (!(_1932 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1954 = vec2(dot(fa_mesh_fs_params[14], _1926), dot(fa_mesh_fs_params[15], _1926)) / vec2(_1932);\n    int _1958 = int(fa_mesh_fs_params[18].x);\n    int _1962 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1962) + clamp(int(floor(((_1954.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1962 - 1)) * _1958)) + clamp(int(floor(((_1954.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1958 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2038 = fa_cluster_texel(param);\n    return ivec2(int(_2038.x), int(_2038.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _9005 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9008 = fwidth(_9005);\n    bool _9011 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9018;\n    if (!_9011)\n    {\n        _9018 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9018 = _9011;\n    }\n    if (_9018)\n    {\n        fa_rt_slope = min(1.5 * _9008, 0.100000001490116119384765625 * _9005);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9033 = fa_cluster_lookup(param);\n    fa_cl_slot = _9033.x;\n    fa_cl_local = _9033.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10306 = fa_linear_to_srgb(param);\n        c = _10306;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10314 = fa_srgb_to_linear(param_1);\n            c = _10314;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _738;\n    if (i.front_facing)\n    {\n        _738 = i.world_normal;\n    }\n    else\n    {\n        _738 = -i.world_normal;\n    }\n    vec3 _762 = normalize(i.world_tangent.xyz - (_738 * dot(_738, i.world_tangent.xyz)));\n    vec3 _789 = normalize(((_762 * m.x) + ((cross(_738, _762) * i.world_tangent.w) * m.y)) + (_738 * m.z));\n    vec3 _792;\n    if (i.front_facing)\n    {\n        _792 = _789;\n    }\n    else\n    {\n        _792 = -_789;\n    }\n    return _792;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _10468 = fa_tex_fix(param_2, param_3);\n    vec4 _15359 = base_t;\n    _15359.x = _10468.x;\n    _15359.y = _10468.y;\n    _15359.z = _10468.z;\n    base_t = _15359;\n    vec4 _10482 = (_15359 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _15019 = i.world_normal;\n    vec2 _15042 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _10517 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_10517 * 2.0) - vec3(1.0);\n        bool _10524 = fa_mesh_fs_params[58].w > 0.5;\n        bool _10531;\n        if (_10524)\n        {\n            _10531 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _10531 = _10524;\n        }\n        if (_10531)\n        {\n            _15042 = m.xy;\n        }\n        else\n        {\n            vec3 _10540 = m;\n            vec2 _10542 = _10540.xy * fa_mesh_fs_params[6].x;\n            vec3 _15367 = _10540;\n            _15367.x = _10542.x;\n            _15367.y = _10542.y;\n            m = _15367;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _15367;\n            _15019 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _10572 = fa_tex_fix(param_12, param_13);\n    vec4 _15370 = mrt;\n    _15370.x = _10572.x;\n    _15370.y = _10572.y;\n    _15370.z = _10572.z;\n    mrt = _15370;\n    vec4 _10602 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10602.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10613 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10645 = fa_tex_fix(param_20, param_21);\n    float _15024 = fa_mesh_fs_params[20].x;\n    float _15025 = fa_mesh_fs_params[20].y;\n    float _15028 = fa_mesh_fs_params[20].z;\n    float _15027 = fa_mesh_fs_params[21].w;\n    float _15030 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _15024 *= _10613.y;\n            _15025 *= _10613.z;\n            _15027 *= _10602.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _15028 *= mrt.x;\n            _15030 *= mrt.w;\n        }\n    }\n    return Surface(_10482.xyz, _10482.w, _15019, clamp(fa_mesh_fs_params[5].x * _10572.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10572.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10613.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10645), _15024, _15025, fa_mesh_fs_params[21].xyz, _15027, _15028, fa_mesh_fs_params[20].w, _15030, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _15042);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2118 = rect.zw - rect.xy;\n    vec2 _2122 = _2118 * atlas;\n    vec2 _2126 = ddx * _2122;\n    vec2 _2130 = ddy * _2122;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2118), clamp(0.5 * log2(max(max(dot(_2126, _2126), dot(_2130, _2130)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2163 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2170;\n    if (!_2163)\n    {\n        _2170 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2170 = _2163;\n    }\n    if (_2170)\n    {\n        return;\n    }\n    vec3 _2176 = dFdx(world_pos);\n    vec3 _2179 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2183 = fa_cluster_texel(param);\n    int _2187 = int(_2183.w);\n    if (_2187 < 1)\n    {\n        return;\n    }\n    int _2197 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2197;\n    vec4 _2201 = fa_light_texel(param_1);\n    vec2 _2204 = _2201.yz;\n    int _2208 = int(_2201.w);\n    int param_2 = _2197 + 1;\n    vec4 _2213 = fa_light_texel(param_2);\n    float _2214 = _2213.x;\n    int _2220 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2224 = int(_2183.z);\n    vec3 _2489;\n    for (int k = 0; k < _2187; k++)\n    {\n        int _2237 = _2224 + k;\n        int param_3 = _2208 + (_2237 >> 2);\n        int _2254 = (_2197 + 2) + (int(fa_light_texel(param_3)[_2237 & 3]) * 7);\n        int param_4 = _2254 + 6;\n        vec4 _2259 = fa_light_texel(param_4);\n        if (((int(_2259.w + 0.5) >> _2220) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2254;\n        vec4 _2274 = fa_light_texel(param_5);\n        int param_6 = _2254 + 1;\n        vec4 _2279 = fa_light_texel(param_6);\n        int param_7 = _2254 + 2;\n        vec4 _2284 = fa_light_texel(param_7);\n        vec3 _2287 = _2274.xyz;\n        float _2292 = dot(_2287, world_pos) + _2274.w;\n        vec3 _2294 = _2279.xyz;\n        float _2299 = dot(_2294, world_pos) + _2279.w;\n        vec3 _2301 = _2284.xyz;\n        float _2306 = dot(_2301, world_pos) + _2284.w;\n        bool _2311 = abs(_2292) > 0.5;\n        bool _2319;\n        if (!_2311)\n        {\n            _2319 = abs(_2299) > 0.5;\n        }\n        else\n        {\n            _2319 = _2311;\n        }\n        bool _2327;\n        if (!_2319)\n        {\n            _2327 = abs(_2306) > 0.5;\n        }\n        else\n        {\n            _2327 = _2319;\n        }\n        if (_2327)\n        {\n            continue;\n        }\n        float _2342 = clamp(dot(geo_normal, normalize(_2301)) * _2259.z, 0.0, 1.0);\n        if (_2342 <= 0.0)\n        {\n            continue;\n        }\n        float _2362 = (clamp((0.5 - abs(_2306)) * 10.0, 0.0, 1.0) * _2342) * _2259.x;\n        vec2 _2370 = vec2(_2292 + 0.5, 0.5 - _2299);\n        vec2 _2380 = vec2(dot(_2287, _2176), dot(_2294, _2176));\n        vec2 _2390 = vec2(dot(_2287, _2179), dot(_2294, _2179));\n        int param_8 = _2254 + 5;\n        vec4 _2395 = fa_light_texel(param_8);\n        int param_9 = _2254 + 3;\n        vec4 _2400 = fa_light_texel(param_9);\n        int param_10 = _2254 + 4;\n        vec4 _2405 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2395.xyz;\n        bool _2415 = _2400.z > _2400.x;\n        if (_2415)\n        {\n            vec4 param_11 = _2400;\n            vec2 param_12 = _2370;\n            vec2 param_13 = _2204;\n            vec2 param_14 = _2380;\n            vec2 param_15 = _2390;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2214 > 0.5) && (_2214 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2441 = fa_dc_to_linear(param_16);\n                vec4 _15120 = tx;\n                _15120.x = _2441.x;\n                _15120.y = _2441.y;\n                _15120.z = _2441.z;\n                tx = _15120;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2362 * tex_a) * _2395.w, 0.0, 1.0)));\n        if (_2405.z > _2405.x)\n        {\n            vec4 param_17 = _2405;\n            vec2 param_18 = _2370;\n            vec2 param_19 = _2204;\n            vec2 param_20 = _2380;\n            vec2 param_21 = _2390;\n            vec4 _2485 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2214 > 1.5)\n            {\n                vec3 param_22 = _2485.xyz;\n                vec3 _2495 = fa_dc_to_srgb(param_22);\n                _2489 = _2495;\n            }\n            else\n            {\n                _2489 = _2485.xyz;\n            }\n            vec3 _2504 = (_2489 * 2.0) - vec3(1.0);\n            vec2 _2509 = _2504.xy * _2259.y;\n            vec3 _2531 = (normalize(_2287) * _2509.x) + (normalize(_2294) * _2509.y);\n            vec3 _2534 = normalize(normal);\n            normal = normalize(mix(_2534, normalize((_2534 * max(_2504.z, 0.0500000007450580596923828125)) + (_2531 - (_2534 * dot(_2534, _2531)))), vec3(clamp(_2362 * (_2415 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10974 = ix < org.x;\n    bool _10983;\n    if (!_10974)\n    {\n        _10983 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10983 = _10974;\n    }\n    bool _10991;\n    if (!_10983)\n    {\n        _10991 = iz < org.y;\n    }\n    else\n    {\n        _10991 = _10983;\n    }\n    bool _11000;\n    if (!_10991)\n    {\n        _11000 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11000 = _10991;\n    }\n    if (_11000)\n    {\n        return 0.0;\n    }\n    int _11010 = ((ix & 31) * 32) + (iz & 31);\n    int _11015 = base + (_11010 >> 2);\n    vec4 _11026 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11015 & 1023, _11015 >> 10), 0);\n    int _11029 = _11010 & 3;\n    float _11033;\n    if (_11029 == 0)\n    {\n        _11033 = _11026.x;\n    }\n    else\n    {\n        float _11041;\n        if (_11029 == 1)\n        {\n            _11041 = _11026.y;\n        }\n        else\n        {\n            float _11049;\n            if (_11029 == 2)\n            {\n                _11049 = _11026.z;\n            }\n            else\n            {\n                _11049 = _11026.w;\n            }\n            _11041 = _11049;\n        }\n        _11033 = _11041;\n    }\n    return float(y < (_11033 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[63].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11079 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11084 = _11079.xz - vec2(0.5);\n    vec2 _11087 = floor(_11084);\n    vec2 _11091 = _11084 - _11087;\n    int _11095 = int(_11087.x);\n    int _11099 = int(_11087.y);\n    int _11103 = int(fa_mesh_fs_params[63].x);\n    ivec2 _11111 = ivec2(int(fa_mesh_fs_params[63].y), int(fa_mesh_fs_params[63].z));\n    int param = _11095;\n    int param_1 = _11099;\n    float _11119 = _11079.y;\n    float param_2 = _11119;\n    int param_3 = _11103;\n    ivec2 param_4 = _11111;\n    int _11127 = _11095 + 1;\n    int param_5 = _11127;\n    int param_6 = _11099;\n    float param_7 = _11119;\n    int param_8 = _11103;\n    ivec2 param_9 = _11111;\n    int _11141 = _11099 + 1;\n    int param_10 = _11095;\n    int param_11 = _11141;\n    float param_12 = _11119;\n    int param_13 = _11103;\n    ivec2 param_14 = _11111;\n    int param_15 = _11127;\n    int param_16 = _11141;\n    float param_17 = _11119;\n    int param_18 = _11103;\n    ivec2 param_19 = _11111;\n    float _11171 = _11091.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11171), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11171), _11091.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[64].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10761 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10771 = _10761 + vec3(dot(_10761, _10761.yzx + vec3(33.3300018310546875)));\n    return fract((_10771.x + _10771.y) * _10771.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10785 = floor(p);\n    vec2 _10788 = fract(p);\n    vec2 _10796 = (_10788 * _10788) * (vec2(3.0) - (_10788 * 2.0));\n    vec2 _10801 = mod(_10785, vec2(period));\n    vec2 _10808 = mod(_10785 + vec2(1.0), vec2(period));\n    vec2 param = _10801;\n    vec2 param_1 = vec2(_10808.x, _10801.y);\n    float _10820 = _10796.x;\n    vec2 param_2 = vec2(_10801.x, _10808.y);\n    vec2 param_3 = _10808;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10820), mix(fa_hash21(param_2), fa_hash21(param_3), _10820), _10796.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10863 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10863 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10871 = xz * 3.0;\n    vec2 _10877 = mod(floor(_10871), vec2(3840.0));\n    vec2 param = _10877 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10895 = fract(_10871) - vec2(0.5);\n    vec2 param_1 = _10877 + vec2(3.0);\n    vec2 param_2 = _10877 + vec2(29.0);\n    vec2 _10913 = _10895 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10877 + vec2(17.0);\n    float _10925 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10928 = length(_10913);\n    float _10933 = _10928 - (_10925 * 0.3499999940395355224609375);\n    return (_10913 / vec2(max(_10928, 9.9999997473787516355514526367188e-05))) * ((sin(_10933 * 70.0) * (((1.0 - _10925) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10933)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10895.x), abs(_10895.y))))) * _10863);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _11187 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _11187;\n    float _11191 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _11191;\n    float _11195 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _11195;\n    if (((_11187 <= 0.0) && (_11191 <= 0.0)) && (_11195 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _11213 = 1.0 - fa_shelter(param);\n    float _11215 = wet;\n    float _11216 = _11215 * _11213;\n    wet = _11216;\n    float _11218 = snow;\n    float _11219 = _11218 * _11213;\n    snow = _11219;\n    float _11221 = pud;\n    float _11222 = _11221 * _11213;\n    pud = _11222;\n    if (((_11216 <= 0.0) && (_11219 <= 0.0)) && (_11222 <= 0.0))\n    {\n        return;\n    }\n    vec3 _11237 = s.normal;\n    float _11241 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_11237).y);\n    float _11244 = s.metallic;\n    float _11246 = 1.0 - clamp(_11244, 0.0, 1.0);\n    float _11250 = 1.0 - _11241;\n    float _11251 = wet * _11250;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11251) * _11246));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _11251);\n    float _11274 = (0.300000011920928955078125 * _11251) * _11246;\n    if (_11274 > s.clearcoat)\n    {\n        s.clearcoat = _11274;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11287;\n    if (pud > 0.0)\n    {\n        _11287 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11287 = 0.0;\n    }\n    if (_11287 > 0.0)\n    {\n        vec2 _11305 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _11305 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_11305 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11338 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11287) * _11250;\n        if (_11338 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_11338));\n            float _11353 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_11353 > 0.0)\n            {\n                vec2 param_5 = _11305;\n                float param_6 = _11353;\n                float param_7 = fa_footprint;\n                vec2 _11365 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_11365.x, 0.0, _11365.y) * _11338);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11338));\n            s.metallic *= (1.0 - _11338);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11338);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11338);\n            s.clearcoat = max(s.clearcoat, _11338);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_11241 * 0.949999988079071044921875));\n    s.metallic *= _11250;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11241);\n    s.clearcoat *= _11250;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _12067 = float(3 << rootLevel);\n    float span = _12067;\n    vec3 _12073 = floor(rel / vec3(_12067));\n    bool _12076 = any(lessThan(_12073, vec3(0.0)));\n    bool _12084;\n    if (!_12076)\n    {\n        _12084 = any(greaterThanEqual(_12073, dims));\n    }\n    else\n    {\n        _12084 = _12076;\n    }\n    if (_12084)\n    {\n        return 0;\n    }\n    int _12104 = int((_12073.x + (dims.x * (_12073.y + (dims.y * _12073.z)))) + 0.5);\n    int param = base + (_12104 / 4);\n    int code = int(fa_light_texel(param)[_12104 & 3]);\n    vec3 org = _12073 * span;\n    int _12122 = rootLevel + 2;\n    for (int k = 0; (k < _12122) && (code > 0); k++)\n    {\n        float _12135 = span;\n        float _12136 = _12135 * 0.5;\n        span = _12136;\n        vec3 _12138 = org;\n        vec3 _12143 = step(_12138 + vec3(_12136), rel);\n        org = _12138 + (_12143 * _12136);\n        int _12161 = int(((_12143.x + (2.0 * _12143.y)) + (4.0 * _12143.z)) + 0.5);\n        int param_1 = (base + code) + (_12161 / 4);\n        code = int(fa_light_texel(param_1)[_12161 & 3]);\n    }\n    int _12178;\n    if (code < 0)\n    {\n        _12178 = -code;\n    }\n    else\n    {\n        _12178 = 0;\n    }\n    return _12178;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6129 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6132 = _6129.x;\n    float _6134 = _6129.z;\n    vec2 e = vec2(_6132, _6134);\n    if (_6129.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6134)) * ((_6132 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6132)) * ((_6134 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _12193 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _12201 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _12209 = fa_light_texel(param_2);\n    float _12213 = max(_12193.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12221 = (fa_world_pos - _12193.xyz) / vec3(_12213);\n    int _12228 = region + int(_12209.x + 0.5);\n    int param_3 = _12228;\n    vec3 param_4 = _12221;\n    vec3 param_5 = _12201.xyz;\n    int param_6 = int(_12201.w + 0.5);\n    int _12242 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_12242 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _12256 = _12221 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _12260 = _12228 + _12242;\n    int param_7 = _12260;\n    vec4 _12262 = fa_light_texel(param_7);\n    bool _12266 = _12262.x < 0.0;\n    int _12269;\n    if (_12266)\n    {\n        _12269 = min(int(_12262.y + 0.5), 8);\n    }\n    else\n    {\n        _12269 = 1;\n    }\n    float _12283 = 0.3257350027561187744140625 * n.y;\n    float _12287 = 0.3257350027561187744140625 * n.z;\n    float _12291 = 0.3257350027561187744140625 * n.x;\n    float _12298 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12305 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12314 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12321 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12334 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _12344 = 8 + int(_12209.w);\n    int _12356;\n    float _12512;\n    float _12525;\n    float _12539;\n    for (int i = 0; i < _12269; i++)\n    {\n        if (_12266)\n        {\n            int param_8 = (_12260 + 1) + (i / 4);\n            _12356 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _12356 = _12242;\n        }\n        vec4 brick = _12262;\n        if (_12266)\n        {\n            int param_9 = _12228 + _12356;\n            brick = fa_light_texel(param_9);\n        }\n        int _12389 = int(brick.x + 0.5);\n        int _12392 = _12389 & 15;\n        float _12396 = float(1 << _12392);\n        bool _12399 = !_12266;\n        bool _12405;\n        if (_12399)\n        {\n            _12405 = (_12389 & 16) != 0;\n        }\n        else\n        {\n            _12405 = _12399;\n        }\n        bool _12409 = (_12389 & 32) != 0;\n        vec3 spot = _12221;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_12266)\n        {\n            vec3 _12418 = spot;\n            vec3 _12427 = clamp(_12418, brick.yzw, brick.yzw + vec3(3.0 * _12396));\n            float _12434 = 1.0 - (length(_12418 - _12427) / _12396);\n            within = _12434;\n            spot = _12427;\n            if (!(_12434 > 0.0))\n            {\n                continue;\n            }\n            float _12444 = 1.0 - within;\n            pull = within / max(_12444 * _12444, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _12213 * _12396;\n            info.x = float(_12392);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _12471 = (spot - brick.yzw) / vec3(_12396);\n        vec3 _12474 = floor(_12471);\n        vec3 _12475 = clamp(_12474, vec3(0.0), vec3(2.0));\n        vec3 _12480 = clamp(_12471 - _12475, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _12344; k++)\n        {\n            float _12498 = float(k & 1);\n            float _12502 = float((k >> 1) & 1);\n            float _12506 = float((k >> 2) & 1);\n            if (_12498 > 0.5)\n            {\n                _12512 = _12480.x;\n            }\n            else\n            {\n                _12512 = 1.0 - _12480.x;\n            }\n            if (_12502 > 0.5)\n            {\n                _12525 = _12480.y;\n            }\n            else\n            {\n                _12525 = 1.0 - _12480.y;\n            }\n            if (_12506 > 0.5)\n            {\n                _12539 = _12480.z;\n            }\n            else\n            {\n                _12539 = 1.0 - _12480.z;\n            }\n            float w = (_12512 * _12525) * _12539;\n            vec3 _12553 = _12475 + vec3(_12498, _12502, _12506);\n            int _12566 = int(((_12553.x + (4.0 * _12553.y)) + (16.0 * _12553.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_12228 + _12356) + 1) + (_12566 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12586 = int(blocks[_12566 & 3]);\n            if (_12586 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_12586 < 0))\n            {\n                continue;\n            }\n            vec2 _12613 = vec2(float(_12586 % 102) * 10.0, 1024.0 + (float(_12586 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_12409)\n            {\n                vec2 param_11 = _12613 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _12636 = ((_12256 - (brick.yzw + (_12553 * _12396))) * _12213) - moved;\n            float _12639 = length(_12636);\n            if (_12639 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _12648 = _12636 / vec3(_12639);\n                float _12655 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_12648, n)) * 0.5);\n                w *= (_12655 * _12655);\n                if (!_12405)\n                {\n                    vec3 param_12 = _12648;\n                    vec2 param_13 = (_12613 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _12676 = fa_gi_fetch(param_13);\n                    float _12683 = min(_12639 / _12209.y, 1.0);\n                    float _12686 = _12676.x;\n                    if (_12683 > _12686)\n                    {\n                        float _12699 = max(_12676.y - (_12686 * _12686), 0.0);\n                        float _12704 = _12683 - _12686;\n                        float _12713 = _12699 / max(_12699 + (_12704 * _12704), 9.9999999600419720025001879548654e-13);\n                        w *= ((_12713 * _12713) * _12713);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _12613 + vec2(0.5, 10.5);\n            vec4 _12733 = fa_gi_fetch(param_14);\n            vec2 param_15 = _12613 + vec2(1.5, 10.5);\n            vec4 _12738 = fa_gi_fetch(param_15);\n            vec2 param_16 = _12613 + vec2(2.5, 10.5);\n            vec4 _12743 = fa_gi_fetch(param_16);\n            vec2 param_17 = _12613 + vec2(3.5, 10.5);\n            vec4 _12748 = fa_gi_fetch(param_17);\n            vec2 param_18 = _12613 + vec2(4.5, 10.5);\n            vec4 _12753 = fa_gi_fetch(param_18);\n            vec2 param_19 = _12613 + vec2(5.5, 10.5);\n            vec4 _12758 = fa_gi_fetch(param_19);\n            vec2 param_20 = _12613 + vec2(6.5, 10.5);\n            here += ((((((((((_12733.xyz * 0.2820948064327239990234375) + (vec3(_12733.w, _12738.xy) * _12283)) + (vec3(_12738.zw, _12743.x) * _12287)) + (_12743.yzw * _12291)) + (_12748.xyz * _12298)) + (vec3(_12748.w, _12753.xy) * _12305)) + (vec3(_12753.zw, _12758.x) * _12314)) + (_12758.yzw * _12321)) + (fa_gi_fetch(param_20).xyz * _12334)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _12849 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_12849 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_12849 / total));\n        weights += _12849;\n        if (_12399 || (_12849 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_12474, vec3(1.0)), 2.0);\n        }\n        if (_12266 && (_12849 > strongest))\n        {\n            strongest = _12849;\n            spacing = _12213 * _12396;\n            info.x = float(_12392);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _12209.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _12923 = !moving;\n    bool _12930;\n    if (_12923)\n    {\n        _12930 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12930 = _12923;\n    }\n    if (_12930)\n    {\n        return;\n    }\n    vec4 _12935 = slot;\n    float _12937 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12935;\n    spacing = _12937;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _12946 = left * layer.w;\n    bool _12949 = !(left > 0.001000000047497451305389404296875);\n    bool _12956;\n    if (!_12949)\n    {\n        _12956 = !(_12946 > 0.0);\n    }\n    else\n    {\n        _12956 = _12949;\n    }\n    if (_12956)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12946);\n    left -= _12946;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _12974 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _12979 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _12979) && (i < 8); i++)\n    {\n        int param = _12974;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _13021 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _13021;\n        if (!(_13021.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12979 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6949 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6957 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6960 = int(_6949);\n    int _6963 = int(_6957);\n    float _6973 = _6957 - float(_6963);\n    int _7027 = (_6960 * 9) + _6963;\n    int _7047 = ((_6960 + 1) * 9) + _6963;\n    return mix(mix(_7023[_7027], _7023[_7027 + 1], _6973), mix(_7023[_7047], _7023[_7047 + 1], _6973), _6949 - float(_6960));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _14928 = false;\n    float _14929 = 1.0;\n    float _14930 = 1.0;\n    float _14931 = 1.0;\n    float _14932 = 0.0;\n    float _14933 = 0.0;\n    float _14934 = 0.0;\n    float _14935 = 0.0;\n    float _14937 = 1.0;\n    bool _14938 = false;\n    vec3 _14939 = vec3(0.0);\n    float _14940 = 1.0;\n    float _14941 = 1.0;\n    float _14942 = 1.0;\n    float _14943 = 0.0;\n    float _14944 = 0.0;\n    vec3 _14945 = vec3(1.0, 0.0, 0.0);\n    vec3 _14946 = vec3(0.0, 0.0, 1.0);\n    float _14947 = 1.0;\n    float _14948 = 1.0;\n    bool _14949 = false;\n    float _14950 = 0.0;\n    vec3 _14951 = vec3(1.0, 0.0, 0.0);\n    float _14952 = 0.0;\n    float _14953 = 0.0;\n    vec3 _14954 = vec3(1.0);\n    float _14955 = 0.0;\n    float _7106 = clamp(s.specular, 0.0, 1.0);\n    float _7110 = clamp(s.ior, 1.0, 3.0);\n    bool _7115 = (_7106 != 1.0) || (_7110 != 1.5);\n    bool _7123;\n    if (!_7115)\n    {\n        _7123 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7123 = _7115;\n    }\n    if (_7123)\n    {\n        float _7131 = (_7110 - 1.0) / (_7110 + 1.0);\n        f0 = mix(min(vec3(_7131 * _7131) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7106, s.albedo, vec3(metallic));\n        _14929 = mix(_7106, 1.0, metallic);\n        _14928 = true;\n    }\n    float _7158 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7158 > 0.0)\n    {\n        float _7166 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _14932 = _7158;\n        _14933 = _7166;\n        float _7173 = _7166 * _7166;\n        _14934 = _7173;\n        _14935 = _7173 * _7173;\n        float _7185 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _14937 = _7185;\n        _14930 = 1.0 - (_7158 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7185, 0.0, 1.0), 5.0))));\n        _14928 = true;\n    }\n    vec3 _7204 = max(s.sheen_color, vec3(0.0));\n    float _7213 = max(_7204.x, max(_7204.y, _7204.z));\n    if (_7213 > 0.0)\n    {\n        float _7221 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _14938 = true;\n        _14939 = _7204;\n        _14940 = _7221;\n        _14941 = _7221 * _7221;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7221;\n        float _7238 = fa_sheen_albedo(param, param_1);\n        _14943 = _7238;\n        _14942 = 1.0 - min(_7213 * _7238, 1.0);\n        _14928 = true;\n    }\n    _14931 = _14930 * _14942;\n    float _7257 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7257 != 0.0)\n    {\n        vec3 _7272 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7272;\n        if (dot(_7272, _7272) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7284 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7284.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7284.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7284.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7288 = t;\n        vec3 _7289 = normalize(_7288);\n        t = _7289;\n        vec3 _7314 = normalize((_7289 * cos(s.anisotropy_rotation)) + ((cross(n, _7289) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14945 = _7314;\n        _14946 = cross(n, _7314);\n        float _7324 = roughness * roughness;\n        float _7330 = mix(_7324, 1.0, _7257 * _7257);\n        bool _7332 = _7257 > 0.0;\n        _14947 = _7332 ? _7330 : _7324;\n        _14948 = _7332 ? _7324 : _7330;\n        _14944 = _7257;\n        _14928 = true;\n    }\n    float _7349 = clamp(s.hair, 0.0, 1.0);\n    if (_7349 > 0.0)\n    {\n        vec3 _7364 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7364;\n        if (dot(_7364, _7364) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7375 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7375.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7375.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7375.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7379 = t_1;\n        vec3 _7380 = normalize(_7379);\n        t_1 = _7380;\n        vec3 _7389 = cross(n, _7380) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14951 = normalize((t_1 * s.hair_flow.x) + (_7389 * s.hair_flow.y));\n        }\n        else\n        {\n            _14951 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7389 * sin(s.anisotropy_rotation)));\n        }\n        _14949 = true;\n        _14950 = _7349;\n        _14952 = clamp(s.hair_shift, -1.0, 1.0);\n        _14953 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14954 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _14955 = clamp(s.hair_wrap, 0.0, 1.0) * _7349;\n        _14928 = true;\n    }\n    return FaLayers(_14928, _14929, _14930, _14931, _14932, _14933, _14934, _14935, i.world_normal, _14937, _14938, _14939, _14940, _14941, _14942, _14943, _14944, _14945, _14946, _14947, _14948, _14949, _14950, _14951, _14952, _14953, _14954, _14955);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6109 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6109;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6761 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6766 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6761 > 0.0005000000237487256526947021484375)\n    {\n        if (_6766)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6761;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6761;\n        }\n    }\n    bool _6816 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6816)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6847 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6847)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6766 || _6816) || _6847)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _11453 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _11458 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _11463 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _11468 = fa_light_texel(param_3);\n    bool _11471 = _11468.z < 0.5;\n    bool _11479;\n    if (!_11471)\n    {\n        _11479 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _11479 = _11471;\n    }\n    if (_11479)\n    {\n        return vec3(0.0);\n    }\n    float _11486 = max(_11453.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11489 = _11458.xyz;\n    vec3 _11493 = _11453.xyz;\n    vec3 _11497 = (fa_world_pos - _11493) / vec3(_11486);\n    vec3 _11506 = min(_11497 + vec3(0.5), (_11489 - vec3(0.5)) - _11497);\n    float _11515 = min(_11506.x, min(_11506.y, _11506.z));\n    if (!(_11515 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11530 = _11489 - vec3(1.0);\n    vec3 _11531 = clamp(_11497, vec3(0.0), _11530);\n    vec3 _11539 = min(floor(_11531), max(_11489 - vec3(2.0), vec3(0.0)));\n    vec3 _11543 = _11531 - _11539;\n    vec3 _11554 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11486));\n    int _11559 = int(_11463.y + 0.5);\n    float _11564 = 0.3257350027561187744140625 * n.y;\n    float _11568 = 0.3257350027561187744140625 * n.z;\n    float _11572 = 0.3257350027561187744140625 * n.x;\n    float _11579 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11586 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11595 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11602 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11615 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11622 = 8 + int(_11468.w);\n    float _11649;\n    float _11662;\n    float _11676;\n    for (int k = 0; k < _11622; k++)\n    {\n        float _11635 = float(k & 1);\n        float _11639 = float((k >> 1) & 1);\n        float _11643 = float((k >> 2) & 1);\n        if (_11635 > 0.5)\n        {\n            _11649 = _11543.x;\n        }\n        else\n        {\n            _11649 = 1.0 - _11543.x;\n        }\n        if (_11639 > 0.5)\n        {\n            _11662 = _11543.y;\n        }\n        else\n        {\n            _11662 = 1.0 - _11543.y;\n        }\n        if (_11643 > 0.5)\n        {\n            _11676 = _11543.z;\n        }\n        else\n        {\n            _11676 = 1.0 - _11543.z;\n        }\n        float _11686 = (_11649 * _11662) * _11676;\n        if (!(_11686 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11699 = min(_11539 + vec3(_11635, _11639, _11643), _11530);\n        int _11719 = int(((_11463.x + _11699.x) + (_11458.x * (_11699.y + (_11458.y * _11699.z)))) + 0.5);\n        vec2 _11733 = vec2(float(_11719 % _11559) * 10.0, 1024.0 + (float(_11719 / _11559) * 11.0));\n        vec2 param_4 = _11733 + vec2(9.5, 10.5);\n        vec4 _11741 = fa_gi_fetch(param_4);\n        bool _11744 = _11741.y < 0.5;\n        bool _11753;\n        if (!_11744)\n        {\n            _11753 = _11741.x > _11468.y;\n        }\n        else\n        {\n            _11753 = _11744;\n        }\n        if (_11753)\n        {\n            continue;\n        }\n        vec3 _11765 = _11554 - (_11493 + (_11699 * _11486));\n        float _11768 = length(_11765);\n        vec3 _11774 = _11765 / vec3(max(_11768, 9.9999997473787516355514526367188e-05));\n        float _11784 = max(9.9999997473787516355514526367188e-05, (dot(-_11774, n) + 1.0) * 0.5);\n        float w = _11686 * (_11784 * _11784);\n        vec3 param_5 = _11774;\n        vec2 param_6 = (_11733 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11803 = fa_gi_fetch(param_6);\n        float _11810 = _11768 / max(_11463.z, 9.9999997473787516355514526367188e-05);\n        float _11813 = _11803.x;\n        if (_11810 > _11813)\n        {\n            float _11826 = max(_11803.y - (_11813 * _11813), 0.0);\n            float _11831 = _11810 - _11813;\n            float _11840 = _11826 / max(_11826 + (_11831 * _11831), 9.9999999600419720025001879548654e-13);\n            w *= ((_11840 * _11840) * _11840);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11733 + vec2(0.5, 10.5);\n        vec2 param_8 = _11733 + vec2(1.5, 10.5);\n        vec2 param_9 = _11733 + vec2(2.5, 10.5);\n        vec2 param_10 = _11733 + vec2(3.5, 10.5);\n        vec2 param_11 = _11733 + vec2(4.5, 10.5);\n        vec2 param_12 = _11733 + vec2(5.5, 10.5);\n        vec2 param_13 = _11733 + vec2(6.5, 10.5);\n        vec2 param_14 = _11733 + vec2(7.5, 10.5);\n        vec2 param_15 = _11733 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11564)) + (fa_gi_fetch(param_9).xyz * _11568)) + (fa_gi_fetch(param_10).xyz * _11572)) + (fa_gi_fetch(param_11).xyz * _11579)) + (fa_gi_fetch(param_12).xyz * _11586)) + (fa_gi_fetch(param_13).xyz * _11595)) + (fa_gi_fetch(param_14).xyz * _11602)) + (fa_gi_fetch(param_15).xyz * _11615)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11515 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11964;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11964 = _11468.x;\n    }\n    else\n    {\n        _11964 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_11463.w * _11964);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _11984 = fa_mesh_fs_params[66].x > 0.0;\n    bool _11992;\n    if (_11984)\n    {\n        _11992 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _11992 = _11984;\n    }\n    vec4 _11993;\n    if (_11992)\n    {\n        _11993 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _11993 = fa_mesh_fs_params[0];\n    }\n    vec3 _12005 = normalize(_11993.xyz - fa_world_pos);\n    int _12010 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12015 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12015) && (k < 8); k++)\n    {\n        int param = _12010 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12005;\n        vec3 _12040 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12045 = param_3 * left;\n        acc += (_12040 * _12045);\n        left -= _12045;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _13358 = 1.0 - fa_pv_cover;\n    float left = _13358;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_13358 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _13373 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _13373;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _13414 = vec4(fa_world_pos, 1.0);\n        vec2 _13433 = vec2(dot(fa_mesh_fs_params[26], _13414), dot(fa_mesh_fs_params[27], _13414)) / vec2(max(dot(fa_mesh_fs_params[28], _13414), 9.9999997473787516355514526367188e-05));\n        float _13442;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _13442 = (_13433.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _13442 = 0.5 - (_13433.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_13433.x * 0.5) + 0.5, _13442) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8935;\n    if (fa_lm.z > 0.5)\n    {\n        _8935 = 0.0;\n    }\n    else\n    {\n        _8935 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8951 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8935 >= 1.0) && (!_8951))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8966 = fa_light_texel(param_1);\n    bool _8981;\n    if (_8951)\n    {\n        _8981 = (int(_8966.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8981 = _8951;\n    }\n    if (_8981)\n    {\n        return 0.0;\n    }\n    bool _8986 = _8935 < 1.0;\n    bool _8992;\n    if (_8986)\n    {\n        _8992 = _8966.w > 0.5;\n    }\n    else\n    {\n        _8992 = _8986;\n    }\n    return _8992 ? _8935 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9254 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9260;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9260 = normalize(_9254);\n    }\n    else\n    {\n        _9260 = normalize(_9254 - world_pos);\n    }\n    vec3 _9275;\n    if (dot(gn, _9260) < 0.0)\n    {\n        _9275 = -gn;\n    }\n    else\n    {\n        _9275 = gn;\n    }\n    return _9275;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1116 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1129 = (c - (ru * hx)) - p;\n        vec3 _1135 = ru * (2.0 * hx);\n        float _1141 = max(dot(_1135, _1135), 9.9999999392252902907785028219223e-09);\n        float _1145 = dot(_1129, _1135);\n        float t = clamp((-_1145) / _1141, 0.0, 1.0);\n        if (_1116)\n        {\n            float _1160 = dot(r, _1135);\n            float _1166 = _1141 - (_1160 * _1160);\n            if (abs(_1166) > (9.9999997473787516355514526367188e-06 * _1141))\n            {\n                t = clamp(((dot(r, _1129) * _1160) - _1145) / _1166, 0.0, 1.0);\n            }\n        }\n        return (p + _1129) + (_1135 * t);\n    }\n    vec3 q = p;\n    float _1198 = dot(r, axis);\n    bool _1206;\n    if (_1116)\n    {\n        _1206 = abs(_1198) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1206 = _1116;\n    }\n    if (_1206)\n    {\n        float _1216 = dot(c - p, axis) / _1198;\n        if (_1216 > 0.0)\n        {\n            q = p + (r * _1216);\n        }\n    }\n    vec3 _1229 = q - c;\n    vec2 xy = vec2(dot(_1229, ru), dot(_1229, uu));\n    if (shape > 0.5)\n    {\n        float _1244 = length(xy);\n        if (_1244 > hx)\n        {\n            xy *= (hx / _1244);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _804 = abs(d);\n    float _806 = _804.x;\n    float _808 = _804.y;\n    bool _809 = _806 >= _808;\n    bool _817;\n    if (_809)\n    {\n        _817 = _806 >= _804.z;\n    }\n    else\n    {\n        _817 = _809;\n    }\n    int _818;\n    if (_817)\n    {\n        _818 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _831;\n        if (_808 >= _804.z)\n        {\n            _831 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _831 = (d.z > 0.0) ? 4 : 5;\n        }\n        _818 = _831;\n    }\n    return _818;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1035 = dot(d, right);\n    float _1039 = dot(d, up);\n    float _1050;\n    if (((_1035 * _1035) + (_1039 * _1039)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1050 = atan(_1039, _1035) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1050 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1050 - floor(_1050)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1282 = fa_light_base(param);\n    bool _1286 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1282;\n    vec4 _1290 = fa_light_texel(param_1);\n    int param_2 = _1282 + 1;\n    vec4 _1295 = fa_light_texel(param_2);\n    float _1298 = _1295.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1308 = _1286 && (_1298 > 2.5);\n    fa_light_is_area = _1308;\n    bool _1310 = _1298 < 0.5;\n    vec3 l;\n    if (_1310)\n    {\n        l = normalize(_1290.xyz);\n        if (_1286)\n        {\n            int param_3 = _1282 + 6;\n            vec4 _1324 = fa_light_texel(param_3);\n            if (_1324.z > 0.5)\n            {\n                int param_4 = _1282 + 4;\n                vec4 _1334 = fa_light_texel(param_4);\n                int param_5 = _1282 + 5;\n                vec4 _1339 = fa_light_texel(param_5);\n                vec2 param_6 = _1324.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1334.xyz) * _1334.w, (-dot(world_pos, _1339.xyz)) * _1339.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1369 = _1290.xyz;\n        vec3 _1371 = _1369 - world_pos;\n        vec3 to_light = _1371;\n        float _1374 = length(_1371);\n        float reach = _1374;\n        bool front = true;\n        if (_1308)\n        {\n            int param_8 = _1282 + 7;\n            reach = max(_1374 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1282 + 4;\n            vec4 _1398 = fa_light_texel(param_9);\n            int param_10 = _1282 + 5;\n            vec4 _1403 = fa_light_texel(param_10);\n            int param_11 = _1282 + 6;\n            vec4 _1408 = fa_light_texel(param_11);\n            float _1409 = _1408.w;\n            int param_12 = _1282 + 2;\n            vec3 _1416 = normalize(fa_light_texel(param_12).xyz);\n            bool _1418 = _1409 > 1.5;\n            bool _1426;\n            if (!_1418)\n            {\n                _1426 = dot(_1416, to_light) < 0.0;\n            }\n            else\n            {\n                _1426 = _1418;\n            }\n            front = _1426;\n            vec3 r = vec3(0.0);\n            bool _1432 = fa_mesh_fs_params[66].x > 0.0;\n            bool _1443;\n            if (_1432)\n            {\n                _1443 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n            }\n            else\n            {\n                _1443 = _1432;\n            }\n            vec4 _1444;\n            if (_1443)\n            {\n                _1444 = fa_mesh_fs_params[65];\n            }\n            else\n            {\n                _1444 = fa_mesh_fs_params[0];\n            }\n            vec3 _1457 = _1444.xyz - world_pos;\n            bool _1461 = dot(n, n) > 0.5;\n            bool _1469;\n            if (_1461)\n            {\n                _1469 = dot(_1457, _1457) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1469 = _1461;\n            }\n            if (_1469)\n            {\n                r = reflect(-normalize(_1457), normalize(n));\n            }\n            vec3 param_13 = _1369;\n            vec3 param_14 = _1416;\n            vec3 param_15 = _1398.xyz;\n            vec3 param_16 = _1403.xyz;\n            float param_17 = _1398.w;\n            float param_18 = _1403.w;\n            float param_19 = _1409;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1505 = length(to_light);\n        dist = _1505;\n        l = to_light / vec3(max(_1505, 9.9999997473787516355514526367188e-05));\n        float _1519 = reach / max(_1290.w, 0.001000000047497451305389404296875);\n        float _1525 = clamp(1.0 - (_1519 * _1519), 0.0, 1.0);\n        float _1527;\n        if (front)\n        {\n            _1527 = _1525 * _1525;\n        }\n        else\n        {\n            _1527 = 0.0;\n        }\n        atten = _1527;\n        bool _1538 = _1298 < 2.5;\n        if ((_1298 > 1.5) && _1538)\n        {\n            int param_22 = _1282 + 2;\n            vec4 _1546 = fa_light_texel(param_22);\n            float _1556 = _1546.w;\n            int param_23 = _1282 + 3;\n            vec4 _1561 = fa_light_texel(param_23);\n            float _1562 = _1561.x;\n            float cos_inner = _1562;\n            if (_1562 > 1.5)\n            {\n                cos_inner = mix(_1556, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1556, cos_inner, dot(-l, normalize(_1546.xyz)));\n        }\n        if (_1286 && (_1298 < 1.5))\n        {\n            int param_24 = _1282 + 6;\n            vec4 _1586 = fa_light_texel(param_24);\n            if (_1586.z > 0.5)\n            {\n                vec3 _1594 = -to_light;\n                int param_25 = _1282 + 4;\n                int param_26 = _1282 + 5;\n                vec3 _1608 = fa_light_texel(param_25).xyz;\n                vec3 _1612 = fa_light_texel(param_26).xyz;\n                vec3 _1621 = vec3(dot(_1594, _1608), dot(_1594, _1612), dot(_1594, cross(_1608, _1612)));\n                vec3 param_27 = _1621;\n                int _1625 = fa_cube_face(param_27);\n                int param_28 = _1625;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1652 = vec2(dot(_1621, cross(param_29, param_30)), dot(_1621, param_30)) / vec2(max(dot(_1621, param_29), 9.9999997473787516355514526367188e-05));\n                int _1656 = _1625 / 3;\n                vec2 param_31 = _1586.xy + (vec2(float(_1625 - (_1656 * 3)), float(_1656)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1652.x), 0.5 - (0.5 * _1652.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1282 + 7;\n            vec4 _1686 = fa_light_texel(param_33);\n            if (_1686.z > 0.5)\n            {\n                int param_34 = _1282 + 2;\n                int param_35 = _1282 + 4;\n                int param_36 = _1282 + 5;\n                vec2 param_37 = _1686.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1286 && _1538)\n            {\n                int param_42 = _1282 + 6;\n                vec4 _1733 = fa_light_texel(param_42);\n                int param_43 = _1282 + 7;\n                vec4 _1738 = fa_light_texel(param_43);\n                bool _1741 = _1733.z > 0.5;\n                bool _1748;\n                if (!_1741)\n                {\n                    _1748 = _1738.z > 0.5;\n                }\n                else\n                {\n                    _1748 = _1741;\n                }\n                if (_1748)\n                {\n                    int param_44 = _1282 + 2;\n                    vec4 _1755 = fa_light_texel(param_44);\n                    vec3 _1759 = normalize(_1755.xyz);\n                    int param_45 = _1282 + 4;\n                    vec4 _1764 = fa_light_texel(param_45);\n                    int param_46 = _1282 + 5;\n                    vec4 _1769 = fa_light_texel(param_46);\n                    if (_1741)\n                    {\n                        vec3 _1777 = -to_light;\n                        float _1784 = _1755.w;\n                        float _1800 = 0.5 / max(dot(_1777, _1759) * (sqrt(max(1.0 - (_1784 * _1784), 0.0)) / max(_1784, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1733.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1777, _1764.xyz) * _1800), 0.5 - (dot(_1777, _1769.xyz) * _1800));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1738.z > 0.5)\n                    {\n                        vec2 param_49 = _1738.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1759;\n                        vec3 param_52 = _1764.xyz;\n                        vec3 param_53 = _1769.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _14916 = _1295.xyz * atten;\n    if (_1286)\n    {\n        _14916 *= fa_light_tint;\n    }\n    int _1869;\n    if (_1310)\n    {\n        _1869 = 0;\n    }\n    else\n    {\n        _1869 = ((_1298 > 1.5) && (_1298 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _14916, atten, 1.0, dist, _1869);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2613;\n    if (i == 0)\n    {\n        _2613 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2631;\n        if (i == 1)\n        {\n            _2631 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2639;\n            if (i == 2)\n            {\n                _2639 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2639 = fa_shadows[24].w;\n            }\n            _2631 = _2639;\n        }\n        _2613 = _2631;\n    }\n    return _2613;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3081 = fa_vsm_texel(param);\n    int _3084 = entry & 3;\n    float _3087;\n    if (_3084 == 0)\n    {\n        _3087 = _3081.x;\n    }\n    else\n    {\n        float _3095;\n        if (_3084 == 1)\n        {\n            _3095 = _3081.y;\n        }\n        else\n        {\n            float _3103;\n            if (_3084 == 2)\n            {\n                _3103 = _3081.z;\n            }\n            else\n            {\n                _3103 = _3081.w;\n            }\n            _3095 = _3103;\n        }\n        _3087 = _3095;\n    }\n    return _3087;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3130 = 0.125 * exp2(float(level));\n    float _3136 = exp2(float(got - level));\n    float _3159 = _3130 * _3136;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3130)) + vec2(0.5))) / vec2(_3136)) * _3159), _3159, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3178 = 0.125 * exp2(float(level));\n    vec2 _3187 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3178));\n    float _3189 = _3187.x;\n    bool _3190 = _3189 < 0.0;\n    bool _3197;\n    if (!_3190)\n    {\n        _3197 = _3187.y < 0.0;\n    }\n    else\n    {\n        _3197 = _3190;\n    }\n    bool _3204;\n    if (!_3197)\n    {\n        _3204 = _3189 >= 64.0;\n    }\n    else\n    {\n        _3204 = _3197;\n    }\n    bool _3211;\n    if (!_3204)\n    {\n        _3211 = _3187.y >= 64.0;\n    }\n    else\n    {\n        _3211 = _3204;\n    }\n    if (_3211)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3227 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3187)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3227.y * 64) + _3227.x;\n    float _3239 = fa_vsm_entry(param, param_1);\n    if (_3239 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3251 = (int(_3239 + 0.5) >> 14) & 15;\n    if (_3251 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3251;\n        vec2 param_4 = _3187;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3239);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3187 * _3178), _3178, _3239);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3288 = int(found.w + 0.5);\n    int _3296 = (_3288 & 16383) - 1;\n    int _3302 = int(fa_shadows[44].w + 0.5);\n    float _3306 = found.z * 0.0078125;\n    float _3311;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3311 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3311 = found.z * 0.01171875;\n    }\n    float _3324 = _3311 * b.z;\n    int _3350 = _3296 / _3302;\n    vec2 _3361 = vec2(float(_3296 - (_3350 * _3302)), float(_3350)) * 136.0;\n    uv = ((_3361 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3324)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3361 + vec2(0.5)) / fa_shadows[46].xy, (_3361 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3395 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3400;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3400 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3400 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3324)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3400 * (1.0 + (0.5 * b.w))) / _3395), _3306, _3395, ((_3306 * min(b.w, 3.0)) * 0.5) / _3395);\n    fa_vsm_fresh = float(_3288 >> 18);\n    return (_3288 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2928 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2933 = clamp(dot(n, l), 0.0, 1.0);\n    float _2939 = sqrt(1.0 - (_2933 * _2933));\n    float _2947 = min(_2939 / max(_2933, 0.20000000298023223876953125), 4.0);\n    float _2952;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2952 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2952 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2977 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2952 * _2939)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2977.xy;\n    z = vec4(0.0);\n    float _2985 = _2977.x;\n    bool _2988 = _2985 < rect.x;\n    bool _2997;\n    if (!_2988)\n    {\n        _2997 = _2985 > rect.z;\n    }\n    else\n    {\n        _2997 = _2988;\n    }\n    bool _3006;\n    if (!_2997)\n    {\n        _3006 = _2977.y < rect.y;\n    }\n    else\n    {\n        _3006 = _2997;\n    }\n    bool _3015;\n    if (!_3006)\n    {\n        _3015 = _2977.y > rect.w;\n    }\n    else\n    {\n        _3015 = _3006;\n    }\n    bool _3022;\n    if (!_3015)\n    {\n        _3022 = _2977.z > 1.0;\n    }\n    else\n    {\n        _3022 = _3015;\n    }\n    if (_3022)\n    {\n        return false;\n    }\n    float _3031;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3031 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3031 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2977.z - ((_3031 * (1.0 + (0.5 * _2947))) / _2928), fa_shadows[ci * 1 + 20].x, _2928, ((fa_shadows[ci * 1 + 20].x * min(_2947, 3.0)) * 0.5) / _2928);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2672 = fa_shadow_depth(param, param_1);\n    float _2676;\n    if (conv.x < 0.5)\n    {\n        _2676 = _2672;\n    }\n    else\n    {\n        _2676 = (conv.y * conv.z) / (conv.z - (_2672 * (conv.z - conv.y)));\n    }\n    return _2676;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2574;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n    {\n        _2574 = fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _2574 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2574, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2722 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2728 = vec2(cos(_2722), sin(_2722));\n    vec2 dir = _2728;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2737;\n        if (k < 0.0)\n        {\n            _2737 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2737 = k;\n        }\n        float _2759 = clamp((_2737 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2777 = sqrt((float(i) + 0.5) * 0.0625) * _2759;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2777));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2791 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2791 < (zr - (_2777 * plane)))\n            {\n                sum += _2791;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2819 = sum / cnt;\n        float _2829;\n        if (k < 0.0)\n        {\n            _2829 = (-k) / max(_2819, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2829 = k;\n        }\n        fa_shadow_want = ((max(zr - _2819, 0.0) * unit) * _2829) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2728;\n    }\n    float lit = 0.0;\n    int _2863 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2863; i_1++)\n    {\n        float _2882 = sqrt((float(i_1) + 0.5) / float(_2863)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2882));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2882 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2863);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4384 = int(fa_shadows[25].x + 0.5);\n    if (_4384 < 1)\n    {\n        return 1.0;\n    }\n    bool _4393 = fa_shadows[29].y > 0.5;\n    float _4403 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4406;\n    if (_4393)\n    {\n        _4406 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4384 - 1;\n        _4406 = fa_shadow_split_at(param);\n    }\n    if (_4403 > _4406)\n    {\n        return 1.0;\n    }\n    int _4428 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4393)\n    {\n        int _4445 = int(fa_shadows[45].w + 0.5);\n        float _4460 = log2(max(((fa_shadows[45].x * _4403) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4465 = clamp(int(floor(_4460)), 0, _4445);\n        own = _4465;\n        if (((fa_shadows[25].y > 0.0) && (_4460 > 0.0)) && (_4465 < _4445))\n        {\n            t = clamp((fract(_4460) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4490 = (_4428 == 2) && (own < _4445);\n        wide = _4490;\n        int _4492;\n        if (_4490)\n        {\n            _4492 = min((own + 2), _4445);\n        }\n        else\n        {\n            _4492 = own;\n        }\n        m = _4492;\n        end = _4445 + 1;\n        tries = _4445 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4508 = _4384 > 1;\n        bool _4515;\n        if (_4508)\n        {\n            _4515 = _4403 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4515 = _4508;\n        }\n        if (_4515)\n        {\n            m = 1;\n        }\n        bool _4519 = _4384 > 2;\n        bool _4526;\n        if (_4519)\n        {\n            _4526 = _4403 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4526 = _4519;\n        }\n        if (_4526)\n        {\n            m = 2;\n        }\n        bool _4530 = _4384 > 3;\n        bool _4537;\n        if (_4530)\n        {\n            _4537 = _4403 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4537 = _4530;\n        }\n        if (_4537)\n        {\n            m = 3;\n        }\n        int _4541 = min(_4384, 4);\n        end = _4541;\n        tries = _4541;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4393)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4577 = clamp(dot(n, l), 0.0, 1.0);\n        float _4583 = sqrt(1.0 - (_4577 * _4577));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4583, min(_4583 / max(_4577, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4676;\n    int _4747;\n    float _4775;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4393)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4630 = fa_vsm_page_at(param_1, param_2);\n            float _4632 = _4630.w;\n            bool _4633 = _4632 >= 0.0;\n            has = _4633;\n            none = (_4632 > (-1.5)) && (!_4633);\n            if (_4633)\n            {\n                vec4 param_3 = _4630;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4653 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4653;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4669 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4669;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4676 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4676 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4428;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4676;\n            float _4718 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4718;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4747 = end;\n            }\n            else\n            {\n                _4747 = m + 1;\n            }\n            m = _4747;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4393)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4775 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4775 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4794 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4775, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4403 - (fa_shadow_split_at(param_29) - _4794)) / _4794, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4393)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4393)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4843 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4403 - (fa_shadows[24].x - _4843)) / _4843, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4864;\n        if ((found + 1) < _4384)\n        {\n            _4864 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4864 = 1.0;\n        }\n        s = mix(s, _4864, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5054 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5060;\n    if (_5054)\n    {\n        _5060 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5060 = _5054;\n    }\n    if (_5060)\n    {\n        float _5074 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5082 = vec4(fa_world_pos, 1.0);\n        float _5088 = dot(fa_mesh_fs_params[28], _5082);\n        if (_5088 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5107 = vec2(dot(fa_mesh_fs_params[26], _5082), dot(fa_mesh_fs_params[27], _5082)) / vec2(_5088);\n            float _5112 = (_5107.x * 0.5) + 0.5;\n            float _5116;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5116 = (_5107.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5116 = 0.5 - (_5107.y * 0.5);\n            }\n            bool _5132 = _5112 >= 0.0;\n            bool _5138;\n            if (_5132)\n            {\n                _5138 = _5112 < 1.0;\n            }\n            else\n            {\n                _5138 = _5132;\n            }\n            bool _5144;\n            if (_5138)\n            {\n                _5144 = _5116 >= 0.0;\n            }\n            else\n            {\n                _5144 = _5138;\n            }\n            bool _5150;\n            if (_5144)\n            {\n                _5150 = _5116 < 1.0;\n            }\n            else\n            {\n                _5150 = _5144;\n            }\n            if (_5150)\n            {\n                ivec2 _5166 = clamp(ivec2(vec2(_5112, _5116) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5174 = texelFetch(fa_screen_tex_fa_shadow_smp, _5166, 0);\n                bool _5177 = _5174.w > 0.5;\n                bool _5193;\n                if (_5177)\n                {\n                    _5193 = abs(_5074 - _5174.x) <= (((0.00200000009499490261077880859375 * _5074) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5193 = _5177;\n                }\n                if (_5193)\n                {\n                    rt_hit = true;\n                    rt_vis = _5174.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5213 = texelFetch(fa_screen_tex_fa_shadow_smp, _5166 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5214 = _5213.x;\n                        if (_5214 < 16777214.0)\n                        {\n                            float param = _5214;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5227 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5227)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5240 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5240;\n    }\n    if (rt_hit)\n    {\n        float _5245;\n        if (_5227)\n        {\n            _5245 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5245 = rt_vis;\n        }\n        return _5245;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5263 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5270 = texelFetch(fa_screen_tex_fa_shadow_smp, _5263, 0);\n    bool _5273 = _5270.w > 0.5;\n    bool _5283;\n    if (_5273)\n    {\n        _5283 = abs(d - _5270.x) <= tol;\n    }\n    else\n    {\n        _5283 = _5273;\n    }\n    if (_5283)\n    {\n        best = min(best, mod(floor(_5270.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5263;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3459 = int(face.y + 0.5);\n    int _3470 = 32 >> _3459;\n    int _3473 = 32 >> ((want < _3459) ? _3459 : want);\n    int n = _3473;\n    vec2 _3485 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3497 = ivec2(clamp(floor(_3485 * float(_3473)), vec2(0.0), vec2(float(_3473 - 1))));\n    ivec2 page = _3497;\n    int _3515 = (((((_3470 * _3470) - (_3473 * _3473)) * 4) / 3) + (_3497.y * _3473)) + _3497.x;\n    int param = int(face.x + 0.5) + (_3515 >> 2);\n    vec4 _3525 = fa_light_texel(param);\n    int _3528 = _3515 & 3;\n    float _3532;\n    if (_3528 == 0)\n    {\n        _3532 = _3525.x;\n    }\n    else\n    {\n        float _3540;\n        if (_3528 == 1)\n        {\n            _3540 = _3525.y;\n        }\n        else\n        {\n            float _3548;\n            if (_3528 == 2)\n            {\n                _3548 = _3525.z;\n            }\n            else\n            {\n                _3548 = _3525.w;\n            }\n            _3540 = _3548;\n        }\n        _3532 = _3540;\n    }\n    if (_3532 < 0.5)\n    {\n        return -1;\n    }\n    int _3567 = int(_3532 + 0.5);\n    int _3571 = (_3567 >> 14) & 15;\n    int _3573 = 32 >> _3571;\n    n = _3573;\n    float _3576 = float(_3573);\n    page = ivec2(clamp(floor(_3485 * _3576), vec2(0.0), vec2(float(_3573 - 1))));\n    int _3588 = (_3567 & 16383) - 1;\n    int _3593 = int(fa_shadows[44].w + 0.5);\n    float _3604 = ((2.0 * face.z) * q.z) / (_3576 * 128.0);\n    float _3609;\n    if (biases.y > 0.0)\n    {\n        _3609 = biases.y;\n    }\n    else\n    {\n        _3609 = 1.5 * _3604;\n    }\n    vec3 _3623 = q + (dq * _3609);\n    float _3631 = _3623.z;\n    int _3651 = _3588 / _3593;\n    vec2 _3661 = vec2(float(_3588 - (_3651 * _3593)), float(_3651)) * 136.0;\n    uv = ((_3661 + vec2(4.0)) + clamp(((((_3623.xy / vec2((2.0 * face.z) * max(_3631, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3661 + vec2(0.5)) / fa_shadows[46].xy, (_3661 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3691;\n    if (biases.x > 0.0)\n    {\n        _3691 = biases.x;\n    }\n    else\n    {\n        _3691 = 1.5 * _3604;\n    }\n    z = vec4(_3631 - (_3691 * (1.0 + (0.5 * biases.z))), _3604, (_3604 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3567 >> 18);\n    return _3571;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3725 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3732;\n    if (!_3725)\n    {\n        _3732 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3732 = _3725;\n    }\n    if (_3732)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3745 = fa_light_texel(param);\n    float _3746 = _3745.x;\n    if (_3746 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3755 = int(_3746 + 0.5);\n    int param_1 = _3755;\n    vec4 _3759 = fa_light_texel(param_1);\n    int param_2 = _3755 + 1;\n    vec4 _3764 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3767 = _3759.y;\n    if (_3767 > 0.0)\n    {\n        float _3784 = 1.0 - smoothstep(0.75 * _3767, _3767, length(world - fa_shadows[27].xyz));\n        fade = _3784;\n        if (_3784 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3792 = _3759.x;\n    bool _3793 = _3792 > 2.5;\n    int face = 0;\n    bool _3797 = _3792 > 3.5;\n    bool _3809;\n    if (!_3797)\n    {\n        bool _3802 = !_3793;\n        bool _3808;\n        if (_3802)\n        {\n            _3808 = _3792 > 1.5;\n        }\n        else\n        {\n            _3808 = _3802;\n        }\n        _3809 = _3808;\n    }\n    else\n    {\n        _3809 = _3797;\n    }\n    if (_3809)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3823 = clamp(dot(n, l), 0.0, 1.0);\n    float _3829 = sqrt(1.0 - (_3823 * _3823));\n    int _3834 = int(_3759.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3793)\n    {\n        int param_4 = _3755 + 2;\n        vec4 _3853 = fa_light_texel(param_4);\n        int param_5 = (_3755 + 3) + face;\n        vec4 _3860 = fa_light_texel(param_5);\n        if (_3860.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3871 = world - lpos;\n        vec3 axis;\n        if (_3797)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3871;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3829;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3755 + 4;\n            vec3 _3901 = fa_light_texel(param_12).xyz;\n            int param_13 = _3755 + 5;\n            vec3 _3907 = fa_light_texel(param_13).xyz;\n            int param_14 = _3755 + 6;\n            vec3 _3913 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3871, _3901), dot(_3871, _3907), dot(_3871, _3913));\n            vec3 _3933 = vec3(dot(n, _3901), dot(n, _3907), dot(n, _3913));\n            axis = _3933;\n            dq = _3933 * _3829;\n        }\n        planes = _3853.xy;\n        bool _3943 = q.z < _3853.x;\n        bool _3952;\n        if (!_3943)\n        {\n            _3952 = q.z > planes.y;\n        }\n        else\n        {\n            _3952 = _3943;\n        }\n        bool _3965;\n        if (!_3952)\n        {\n            _3965 = abs(q.x) > (_3853.w * q.z);\n        }\n        else\n        {\n            _3965 = _3952;\n        }\n        bool _3978;\n        if (!_3965)\n        {\n            _3978 = abs(q.y) > (_3853.w * q.z);\n        }\n        else\n        {\n            _3978 = _3965;\n        }\n        if (_3978)\n        {\n            return 1.0;\n        }\n        float _3985 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3764.xy, min(sqrt(1.0 - (_3985 * _3985)) / max(abs(dot(n, _3871)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3860.xy, _3853.w, 0.0);\n        int _4058 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3853.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3764.z)), int(_3860.z + 0.5), 5);\n        own = _4058;\n        bool _4063 = (_3834 == 2) && (_4058 < 5);\n        wide = _4063;\n        tries = _4063 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4072 = (_3755 + 2) + (face * 6);\n        int param_15 = _4072;\n        int param_16 = _4072 + 1;\n        int param_17 = _4072 + 3;\n        vec4 _4086 = fa_light_texel(param_17);\n        int param_18 = _4072 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4072 + 5;\n        vec4 _4095 = fa_light_texel(param_19);\n        float _4107 = _4095.x * max(dot(_4086, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4124 = clamp(dot(n, _4086.xyz), -1.0, 1.0);\n        float _4143 = min(sqrt(1.0 - (_4124 * _4124)) / max(abs(dot(n, world - lpos)) / max(dot(_4086, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4146 = _3764.y;\n        float _4148;\n        if (_4146 > 0.0)\n        {\n            _4148 = _4146;\n        }\n        else\n        {\n            _4148 = 1.5 * _4107;\n        }\n        vec4 _4168 = vec4(world + (n * (_4148 * _3829)), 1.0);\n        float _4172 = dot(_4086, _4168);\n        if (_4172 < _4095.y)\n        {\n            return 1.0;\n        }\n        vec2 _4189 = vec2(dot(fa_light_texel(param_15), _4168), dot(fa_light_texel(param_16), _4168)) / vec2(_4172);\n        uv = _4189;\n        bool _4194 = _4189.x < rect.x;\n        bool _4203;\n        if (!_4194)\n        {\n            _4203 = uv.x > rect.z;\n        }\n        else\n        {\n            _4203 = _4194;\n        }\n        bool _4212;\n        if (!_4203)\n        {\n            _4212 = uv.y < rect.y;\n        }\n        else\n        {\n            _4212 = _4203;\n        }\n        bool _4221;\n        if (!_4212)\n        {\n            _4221 = uv.y > rect.w;\n        }\n        else\n        {\n            _4221 = _4212;\n        }\n        if (_4221)\n        {\n            return 1.0;\n        }\n        float _4227 = _3764.x;\n        float _4229;\n        if (_4227 > 0.0)\n        {\n            _4229 = _4227;\n        }\n        else\n        {\n            _4229 = 1.5 * _4107;\n        }\n        z = vec4(_4172 - (_4229 * (1.0 + (0.5 * _4143))), _4107, (_4107 * min(_4143, 3.0)) * 0.5, 0.0);\n        planes = _4095.yz;\n    }\n    float s = -1.0;\n    int _4269;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4301;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3793)\n        {\n            if (wide)\n            {\n                _4269 = min((own + 2), 5);\n            }\n            else\n            {\n                _4269 = own;\n            }\n            int param_20 = _4269;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4290 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4290;\n            if (_4290 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4301 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4301 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3834;\n        float param_37 = _3759.w;\n        float param_38 = _4301;\n        float _4344 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4344 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4344;\n        if (_3793)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4364;\n    if (s < 0.0)\n    {\n        _4364 = 1.0;\n    }\n    else\n    {\n        _4364 = mix(1.0, s, fade);\n    }\n    return _4364;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5646 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5652;\n    if (_5646)\n    {\n        _5652 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5652 = _5646;\n    }\n    bool _5658;\n    if (_5652)\n    {\n        _5658 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5658 = _5652;\n    }\n    if (_5658)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5670 = fa_light_texel(param);\n        float _5671 = _5670.z;\n        if (_5671 > 0.5)\n        {\n            traced = true;\n            float _5684 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5689 = fa_rt_slope;\n            float _5690 = ((0.00200000009499490261077880859375 * _5684) + 0.00999999977648258209228515625) + _5689;\n            vec4 _5696 = vec4(world, 1.0);\n            float _5701 = dot(fa_mesh_fs_params[28], _5696);\n            if (_5701 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5718 = vec2(dot(fa_mesh_fs_params[26], _5696), dot(fa_mesh_fs_params[27], _5696)) / vec2(_5701);\n                float _5723 = (_5718.x * 0.5) + 0.5;\n                float _5727;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5727 = (_5718.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5727 = 0.5 - (_5718.y * 0.5);\n                }\n                bool _5743 = _5723 >= 0.0;\n                bool _5749;\n                if (_5743)\n                {\n                    _5749 = _5723 < 1.0;\n                }\n                else\n                {\n                    _5749 = _5743;\n                }\n                bool _5755;\n                if (_5749)\n                {\n                    _5755 = _5727 >= 0.0;\n                }\n                else\n                {\n                    _5755 = _5749;\n                }\n                bool _5761;\n                if (_5755)\n                {\n                    _5761 = _5727 < 1.0;\n                }\n                else\n                {\n                    _5761 = _5755;\n                }\n                if (_5761)\n                {\n                    ivec2 _5768 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5779 = clamp(ivec2(vec2(_5723, _5727) * fa_mesh_fs_params[24].zw), ivec2(0), _5768 - ivec2(1));\n                    bool _5782 = _5671 < 1.5;\n                    float _5783;\n                    if (_5782)\n                    {\n                        _5783 = 1.0;\n                    }\n                    else\n                    {\n                        _5783 = (_5671 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5797 = texelFetch(fa_screen_tex_fa_shadow_smp, _5779, 0);\n                    bool _5800 = _5797.w > 0.5;\n                    bool _5810;\n                    if (_5800)\n                    {\n                        _5810 = abs(_5684 - _5797.x) <= _5690;\n                    }\n                    else\n                    {\n                        _5810 = _5800;\n                    }\n                    if (_5810)\n                    {\n                        best = mod(floor(_5797.z / _5783), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5779;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5779 + ivec2(-1);\n                        ivec2 param_2 = _5768;\n                        float param_3 = _5684;\n                        float param_4 = _5690;\n                        float param_5 = _5783;\n                        float param_6 = best;\n                        float _5835 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5835;\n                        ivec2 param_7 = _5779 + ivec2(0, -1);\n                        ivec2 param_8 = _5768;\n                        float param_9 = _5684;\n                        float param_10 = _5690;\n                        float param_11 = _5783;\n                        float param_12 = _5835;\n                        float _5849 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5849;\n                        ivec2 param_13 = _5779 + ivec2(1, -1);\n                        ivec2 param_14 = _5768;\n                        float param_15 = _5684;\n                        float param_16 = _5690;\n                        float param_17 = _5783;\n                        float param_18 = _5849;\n                        float _5863 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5863;\n                        ivec2 param_19 = _5779 + ivec2(-1, 0);\n                        ivec2 param_20 = _5768;\n                        float param_21 = _5684;\n                        float param_22 = _5690;\n                        float param_23 = _5783;\n                        float param_24 = _5863;\n                        float _5877 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5877;\n                        ivec2 param_25 = _5779 + ivec2(1, 0);\n                        ivec2 param_26 = _5768;\n                        float param_27 = _5684;\n                        float param_28 = _5690;\n                        float param_29 = _5783;\n                        float param_30 = _5877;\n                        float _5891 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5891;\n                        ivec2 param_31 = _5779 + ivec2(-1, 1);\n                        ivec2 param_32 = _5768;\n                        float param_33 = _5684;\n                        float param_34 = _5690;\n                        float param_35 = _5783;\n                        float param_36 = _5891;\n                        float _5905 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5905;\n                        ivec2 param_37 = _5779 + ivec2(0, 1);\n                        ivec2 param_38 = _5768;\n                        float param_39 = _5684;\n                        float param_40 = _5690;\n                        float param_41 = _5783;\n                        float param_42 = _5905;\n                        float _5919 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5919;\n                        ivec2 param_43 = _5779 + ivec2(1);\n                        ivec2 param_44 = _5768;\n                        float param_45 = _5684;\n                        float param_46 = _5690;\n                        float param_47 = _5783;\n                        float param_48 = _5919;\n                        float _5933 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5933;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5952 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5768.x, 0), 0);\n                        float _5956;\n                        if (_5782)\n                        {\n                            _5956 = _5952.y;\n                        }\n                        else\n                        {\n                            float _5964;\n                            if (_5671 < 2.5)\n                            {\n                                _5964 = _5952.z;\n                            }\n                            else\n                            {\n                                _5964 = _5952.w;\n                            }\n                            _5956 = _5964;\n                        }\n                        if (_5956 < 16777214.0)\n                        {\n                            float param_49 = _5956;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5983 = !traced;\n    bool _5990;\n    if (!_5983)\n    {\n        _5990 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5990 = _5983;\n    }\n    if (_5990)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _6003 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6003;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8134 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8141;\n    if (!_8134)\n    {\n        _8141 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8141 = _8134;\n    }\n    if (_8141)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8154 = fa_light_texel(param);\n    float _8155 = _8154.y;\n    float len = _8155;\n    if (_8155 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8165 = fa_mesh_fs_params[66].x > 0.0;\n    bool _8173;\n    if (_8165)\n    {\n        _8173 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _8173 = _8165;\n    }\n    vec4 _8174;\n    if (_8173)\n    {\n        _8174 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _8174 = fa_mesh_fs_params[0];\n    }\n    float _8185 = length(world - _8174.xyz);\n    float _8194 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8185);\n    if (_8194 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8200 = len;\n    float _8203 = min(_8200, 0.89999997615814208984375 * dist);\n    len = _8203;\n    float _8208 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8185);\n    float _8213 = _8208 + (0.5 * _8203);\n    vec3 _8219 = world + (gn * _8208);\n    float _8221 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8282;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8236 = (float(k) + _8221) * 0.083333335816860198974609375;\n        vec3 _8244 = _8219 + (l * (_8236 * len));\n        vec4 _8250 = vec4(_8244, 1.0);\n        float _8255 = dot(fa_mesh_fs_params[28], _8250);\n        if (_8255 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8273 = vec2(dot(fa_mesh_fs_params[26], _8250), dot(fa_mesh_fs_params[27], _8250)) / vec2(_8255);\n        float _8277 = _8273.x * 0.5;\n        float _8278 = _8277 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8282 = (_8273.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8282 = 0.5 - (_8273.y * 0.5);\n        }\n        bool _8298 = _8278 < 0.0;\n        bool _8305;\n        if (!_8298)\n        {\n            _8305 = _8278 >= 1.0;\n        }\n        else\n        {\n            _8305 = _8298;\n        }\n        bool _8312;\n        if (!_8305)\n        {\n            _8312 = _8282 < 0.0;\n        }\n        else\n        {\n            _8312 = _8305;\n        }\n        bool _8319;\n        if (!_8312)\n        {\n            _8319 = _8282 >= 1.0;\n        }\n        else\n        {\n            _8319 = _8312;\n        }\n        if (_8319)\n        {\n            break;\n        }\n        vec4 _8343 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8278, _8282) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8343.w < 0.5)\n        {\n            continue;\n        }\n        float _8361 = (dot(fa_mesh_fs_params[29].xyz, _8244) + fa_mesh_fs_params[29].w) - _8343.x;\n        if ((_8361 > _8208) && (_8361 < _8213))\n        {\n            occ = max(occ, (1.0 - (_8236 * _8236)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8278, 0.5 - _8277), min(_8282, 1.0 - _8282))));\n        }\n    }\n    return 1.0 - (occ * _8194);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9059 = fa_baked_keep(param);\n    if (_9059 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9085 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _14999 = _9085.color;\n    float _15000 = _9085.attenuation;\n    float _15001 = _9085.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9089 = shadow_always || fa_light_is_area;\n    bool _9096;\n    if (!_9089)\n    {\n        _9096 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9096 = _9089;\n    }\n    bool _9105;\n    if (!_9096)\n    {\n        _9105 = dot(seen, _9085.direction) > 0.0;\n    }\n    else\n    {\n        _9105 = _9096;\n    }\n    bool _9114;\n    if (!_9105)\n    {\n        _9114 = dot(coat, _9085.direction) > 0.0;\n    }\n    else\n    {\n        _9114 = _9105;\n    }\n    bool _9121;\n    if (_9114)\n    {\n        _9121 = _9085.type == 0;\n    }\n    else\n    {\n        _9121 = _9114;\n    }\n    if (_9121 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9085.direction;\n        float _9132 = fa_shadow_factor(param_5, param_6);\n        _15001 = _9132;\n        _14999 = (_14999 * _9132) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9149;\n        if (_9114)\n        {\n            _9149 = _9085.type != 0;\n        }\n        else\n        {\n            _9149 = _9114;\n        }\n        bool _9155;\n        if (_9149)\n        {\n            _9155 = _15000 > 0.0;\n        }\n        else\n        {\n            _9155 = _9149;\n        }\n        if (_9155)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9085.direction;\n            float _9174 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _15001 = _9174;\n            _14999 = (_14999 * _9174) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9193;\n    if (_9114)\n    {\n        _9193 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9193 = _9114;\n    }\n    bool _9199;\n    if (_9193)\n    {\n        _9199 = _15000 > 0.0;\n    }\n    else\n    {\n        _9199 = _9193;\n    }\n    if (_9199)\n    {\n        float _9206;\n        if (_9085.type == 0)\n        {\n            _9206 = 1000000000.0;\n        }\n        else\n        {\n            _9206 = _9085._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9085.direction;\n        float param_18 = _9206;\n        float _9224 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _15001 *= _9224;\n        _14999 *= _9224;\n    }\n    float _9237 = _15000;\n    float _9238 = _9237 * _9059;\n    _15000 = _9238;\n    vec3 _9242 = _14999;\n    vec3 _9243 = _9242 * _9059;\n    _14999 = _9243;\n    return LightSample(_9085.direction, _9243, _9238, _15001, _9085._distance, _9085.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9314 = v - (n * dot(v, n));\n    vec3 t = _9314;\n    float _9318 = dot(_9314, _9314);\n    float l2 = _9318;\n    if (_9318 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9328;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9328 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9328 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9328;\n        l2 = dot(_9328, _9328);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9715;\n    if ((j == 0) || (j == 7))\n    {\n        _9715 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9725;\n        if ((j == 3) || (j == 4))\n        {\n            _9725 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9725 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9715 = _9725;\n    }\n    float _9746;\n    if ((j == 1) || (j == 2))\n    {\n        _9746 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9755;\n        if ((j == 5) || (j == 6))\n        {\n            _9755 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9755 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9746 = _9755;\n    }\n    return (pc + (ex * _9715)) + (ey * _9746);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9363 = dot(a, a);\n    float _9367 = dot(b, b);\n    if ((_9363 < 1.0000000195414813782625560981111e-24) || (_9367 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9381 = a * inversesqrt(_9363);\n    vec3 _9386 = b * inversesqrt(_9367);\n    float _9390 = dot(_9381, _9386);\n    float _9393 = abs(_9390);\n    float g = (((((((((((0.0416471660137176513671875 * _9393) - 0.1924748718738555908203125) * _9393) + 0.4179156124591827392578125) * _9393) - 0.616057217121124267578125) * _9393) + 0.777722418308258056640625) * _9393) - 0.999542415142059326171875) * _9393) + 1.570791721343994140625;\n    if (_9390 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9390 * _9390), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9381, _9386) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9450 = a.z > 0.0;\n    bool _9454 = b.z > 0.0;\n    if (_9450 && _9454)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9450 != _9454)\n        {\n            vec3 _9489 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9489.z = 0.0;\n            if (_9450)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9489;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9489;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9489;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9489;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9538 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9564 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9590 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9616 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9538;\n    vec3 param_1 = _9564;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9564;\n    vec3 param_7 = _9590;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9590;\n    vec3 param_13 = _9616;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9616;\n    vec3 param_19 = _9538;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9784 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9802;\n    for (int k = 0; k < (2 * _9784); k++)\n    {\n        bool _9799 = k >= _9784;\n        if (_9799)\n        {\n            _9802 = k - _9784;\n        }\n        else\n        {\n            _9802 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9784 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9848 = 2 * _9802;\n            int param_4 = _9848 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9848 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9848 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9885 = bvec4(_9799);\n        vec4 param_16 = vec4(_9885.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9885.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9885.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9885.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9896 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9799)\n        {\n            vec2 _15336 = sum;\n            _15336.y = _15336.y + _9896;\n            sum = _15336;\n        }\n        else\n        {\n            vec2 _15339 = sum;\n            _15339.x = _15339.x + _9896;\n            sum = _15339;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9920 = fa_light_base(param);\n    int param_1 = _9920;\n    int param_2 = _9920 + 1;\n    int param_3 = _9920 + 2;\n    int param_4 = _9920 + 4;\n    vec4 _9942 = fa_light_texel(param_4);\n    int param_5 = _9920 + 5;\n    vec4 _9947 = fa_light_texel(param_5);\n    int param_6 = _9920 + 6;\n    vec4 _9952 = fa_light_texel(param_6);\n    float _9953 = _9952.w;\n    vec3 _9958 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9960 = _9953 < 1.5;\n    bool _9967;\n    if (_9960)\n    {\n        _9967 = dot(normalize(fa_light_texel(param_3).xyz), _9958) >= 0.0;\n    }\n    else\n    {\n        _9967 = _9960;\n    }\n    if (_9967)\n    {\n        return vec3(0.0);\n    }\n    bool _9976 = (_9953 > 0.5) && _9960;\n    float _9980 = _9976 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9983 = _9942.xyz;\n    float _9985 = _9942.w;\n    vec3 _9991 = _9947.xyz;\n    float _9993 = _9947.w;\n    vec3 up = _9991 * (_9993 * _9980);\n    float _9999;\n    if (_9976)\n    {\n        _9999 = (3.1415927410125732421875 * _9985) * _9985;\n    }\n    else\n    {\n        _9999 = (4.0 * _9985) * _9993;\n    }\n    if (_9953 > 1.5)\n    {\n        vec3 _10025 = cross(_9983, -_9958);\n        vec3 perp = _10025;\n        float _10029 = dot(_10025, _10025);\n        vec3 _10032;\n        if (_10029 > 1.0000000133514319600180897396058e-10)\n        {\n            _10032 = perp * inversesqrt(_10029);\n        }\n        else\n        {\n            _10032 = _9991;\n        }\n        perp = _10032;\n        up = _10032 * _9993;\n    }\n    float _10053 = max(_9999, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10063 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10063;\n    vec3 param_10 = n;\n    vec3 param_11 = _9958;\n    vec3 param_12 = _10063;\n    vec3 param_13 = n;\n    vec3 param_14 = _9983 * (_9985 * _9980);\n    vec3 param_15 = _10063;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10094 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10094;\n    vec2 param_21 = _10094 + vec2(64.0, 0.0);\n    vec4 _10104 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9953;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10116 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10116.x) + (((f0 * _10104.x) + ((vec3(f90) - f0) * _10104.y)) * _10116.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9958, _9958)) + _10053) / _10053) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7745 = 1.0 / alpha;\n    return ((2.0 + _7745) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7745)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7780 = max(dot(L.nc, l), 0.0);\n    float _7786 = max(dot(L.nc, h), 0.0);\n    float _7795 = ((_7786 * _7786) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7795) * _7795)) * (0.5 / max(mix((2.0 * _7780) * L.coat_ndv, _7780 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7780)) * _7780;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10153;\n    if (L.sheen_on)\n    {\n        _10153 = L.sheen_scale;\n    }\n    else\n    {\n        _10153 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10153);\n    vec3 _10166 = normalize(l + v);\n    int param = li;\n    vec3 _10177 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10186 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10166), 0.0);\n        float param_3 = _10186;\n        float param_4 = ndv;\n        result += ((L.sheen * _10177) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10186)) * _10186) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10166;\n        float param_8 = max(dot(v, _10166), 0.0);\n        result += (_10177 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7648 = tdh / at;\n    float _7652 = bdh / ab;\n    float _7664 = ((_7648 * _7648) + (_7652 * _7652)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7664) * _7664);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7848 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7852 = max(_7848 * 0.25, 1.0);\n    float _7874 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7878 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7874) * pow(sqrt(max(1.0 - (_7874 * _7874), 0.0)), _7848)) * (_7848 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7878) * pow(sqrt(max(1.0 - (_7878 * _7878), 0.0)), _7852)) * (_7852 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7925 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7938 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8004 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8004) * _8004);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7938 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7925);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7938;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7938 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7925, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7925));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5304 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5311 = texelFetch(fa_screen_tex_fa_shadow_smp, _5304, 0);\n    float _5317 = abs(d - _5311.x);\n    if ((_5311.w > 0.5) && (_5317 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5317;\n        fa_rt_many_px = _5304;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5334 = vec4(world, 1.0);\n    vec2 _5353 = vec2(dot(fa_mesh_fs_params[26], _5334), dot(fa_mesh_fs_params[27], _5334)) / vec2(max(dot(fa_mesh_fs_params[28], _5334), 9.9999997473787516355514526367188e-05));\n    float _5362;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5362 = (_5353.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5362 = 0.5 - (_5353.y * 0.5);\n    }\n    ivec2 _5380 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5391 = clamp(ivec2(vec2((_5353.x * 0.5) + 0.5, _5362) * fa_mesh_fs_params[24].zw), ivec2(0), _5380 - ivec2(1));\n    float _5400 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5391;\n    ivec2 param_1 = _5380;\n    float param_2 = _5400;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5400)))\n    {\n        ivec2 param_3 = _5391 + ivec2(-1, 0);\n        ivec2 param_4 = _5380;\n        float param_5 = _5400;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5391 + ivec2(1, 0);\n        ivec2 param_7 = _5380;\n        float param_8 = _5400;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5391 + ivec2(0, -1);\n        ivec2 param_10 = _5380;\n        float param_11 = _5400;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5391 + ivec2(0, 1);\n        ivec2 param_13 = _5380;\n        float param_14 = _5400;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5391 + ivec2(-1);\n        ivec2 param_16 = _5380;\n        float param_17 = _5400;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5391 + ivec2(1, -1);\n        ivec2 param_19 = _5380;\n        float param_20 = _5400;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5391 + ivec2(-1, 1);\n        ivec2 param_22 = _5380;\n        float param_23 = _5400;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5391 + ivec2(1);\n        ivec2 param_25 = _5380;\n        float param_26 = _5400;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5391 + ivec2(-2, 0);\n        ivec2 param_28 = _5380;\n        float param_29 = _5400;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5391 + ivec2(2, 0);\n        ivec2 param_31 = _5380;\n        float param_32 = _5400;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5391 + ivec2(0, -2);\n        ivec2 param_34 = _5380;\n        float param_35 = _5400;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5391 + ivec2(0, 2);\n        ivec2 param_37 = _5380;\n        float param_38 = _5400;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5391 + ivec2(-2);\n        ivec2 param_40 = _5380;\n        float param_41 = _5400;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5391 + ivec2(2, -2);\n        ivec2 param_43 = _5380;\n        float param_44 = _5400;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5391 + ivec2(-2, 2);\n        ivec2 param_46 = _5380;\n        float param_47 = _5400;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5391 + ivec2(2);\n        ivec2 param_49 = _5380;\n        float param_50 = _5400;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5391 + ivec2(-3, 0);\n        ivec2 param_52 = _5380;\n        float param_53 = _5400;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5391 + ivec2(3, 0);\n        ivec2 param_55 = _5380;\n        float param_56 = _5400;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5391 + ivec2(0, -3);\n        ivec2 param_58 = _5380;\n        float param_59 = _5400;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5391 + ivec2(0, 3);\n        ivec2 param_61 = _5380;\n        float param_62 = _5400;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _5614 = _5380.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _5614, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_5614, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6913 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6916 = _6913.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6916 * _6916, exp2((-9.27999973297119140625) * ndv)) * _6916) + _6913.y)) + _6913.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6348 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6355 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6362 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6368 = dot(bx.xyz, d);\n    float _6372 = dot(by.xyz, d);\n    float _6376 = dot(bz.xyz, d);\n    float _6382;\n    if (_6368 > 9.9999999747524270787835121154785e-07)\n    {\n        _6382 = (1.0 - _6348) / _6368;\n    }\n    else\n    {\n        float _6396;\n        if (_6368 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6396 = ((-1.0) - _6348) / _6368;\n        }\n        else\n        {\n            _6396 = 1000000015047466219876688855040.0;\n        }\n        _6382 = _6396;\n    }\n    float tx = _6382;\n    float _6413;\n    if (_6372 > 9.9999999747524270787835121154785e-07)\n    {\n        _6413 = (1.0 - _6355) / _6372;\n    }\n    else\n    {\n        float _6426;\n        if (_6372 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6426 = ((-1.0) - _6355) / _6372;\n        }\n        else\n        {\n            _6426 = 1000000015047466219876688855040.0;\n        }\n        _6413 = _6426;\n    }\n    float ty = _6413;\n    float _6442;\n    if (_6376 > 9.9999999747524270787835121154785e-07)\n    {\n        _6442 = (1.0 - _6362) / _6376;\n    }\n    else\n    {\n        float _6455;\n        if (_6376 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6455 = ((-1.0) - _6362) / _6376;\n        }\n        else\n        {\n            _6455 = 1000000015047466219876688855040.0;\n        }\n        _6442 = _6455;\n    }\n    float _6467 = tx;\n    float _6470 = (_6467 > 0.0) ? _6467 : 1000000015047466219876688855040.0;\n    tx = _6470;\n    float _6471 = ty;\n    float _6474 = (_6471 > 0.0) ? _6471 : 1000000015047466219876688855040.0;\n    ty = _6474;\n    float _6484 = min(_6470, min(_6474, (_6442 > 0.0) ? _6442 : 1000000015047466219876688855040.0));\n    if (_6484 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6500 = (fa_world_pos + (d * _6484)) - posw.xyz;\n    vec3 _6505;\n    if (dot(_6500, _6500) > 1.0000000133514319600180897396058e-10)\n    {\n        _6505 = normalize(_6500);\n    }\n    else\n    {\n        _6505 = d;\n    }\n    return _6505;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6181;\n    if (lv == 0)\n    {\n        _6181 = 0.0;\n    }\n    else\n    {\n        _6181 = res + 2.0;\n    }\n    float _6191;\n    if (lv == 0)\n    {\n        _6191 = 0.0;\n    }\n    else\n    {\n        _6191 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6181, _6191)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6237;\n    if (res > 64.5)\n    {\n        _6237 = 5.0;\n    }\n    else\n    {\n        _6237 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6252 = clamp(rough, 0.0, 1.0) * (_6237 - 1.0);\n    int _6259 = int(min(floor(_6252), _6237 - 2.0));\n    float _6264 = _6252 - float(_6259);\n    vec3 param = d;\n    vec2 _6268 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6259;\n    vec2 param_4 = _6268;\n    vec3 _6278 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6264 < 0.00200000009499490261077880859375)\n    {\n        return _6278;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6259 + 1;\n    vec2 param_8 = _6268;\n    return mix(_6278, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6264));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6531 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6535 = _6531 > 0.0005000000237487256526947021484375;\n    bool _6541;\n    if (_6535)\n    {\n        _6541 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6541 = _6535;\n    }\n    if (_6541)\n    {\n        float _6547 = rough * rough;\n        float _6576 = 0.60000002384185791015625 * _6547;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6547)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6576, 0.0500000007450580596923828125 + _6576, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6547 * 0.60000002384185791015625)) * _6531;\n    }\n    vec4 _6640;\n    vec4 _6661;\n    vec4 _6675;\n    vec4 _6689;\n    vec4 _6703;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6531;\n        bool _6630;\n        if (_6535)\n        {\n            _6630 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6630 = _6535;\n        }\n        bool run = _6630;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6640 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6640 = fa_mesh_fs_params[47];\n            }\n            origin = _6640.xy;\n            res = _6640.z;\n            wgt = _6640.w;\n            run = _6640.w > 0.0;\n            if (t == 1)\n            {\n                _6661 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6661 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6675 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6675 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6689 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6689 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6703 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6703 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6661;\n                vec4 param_2 = _6675;\n                vec4 param_3 = _6689;\n                vec4 param_4 = _6703;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7468 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7468, _7468) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7468), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7496;\n            if (L.aniso >= 0.0)\n            {\n                _7496 = L.b;\n            }\n            else\n            {\n                _7496 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7496, v), _7496), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7527 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7527.x) + (vec3(L.f90) * _7527.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7597 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7597.x) + _7597.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _13255 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_13255 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _13255);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8464 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8468 = fa_xm_origin(param_1);\n    vec2 _8474 = (uv * _8464) - vec2(0.5);\n    vec2 _8477 = fract(_8474);\n    vec2 _8480 = floor(_8474);\n    vec2 param_2 = _8464;\n    vec2 param_3 = _8468;\n    vec2 param_4 = _8480;\n    vec2 param_5 = _8464;\n    vec2 param_6 = _8468;\n    vec2 param_7 = _8480 + vec2(1.0, 0.0);\n    vec2 param_8 = _8464;\n    vec2 param_9 = _8468;\n    vec2 param_10 = _8480 + vec2(0.0, 1.0);\n    vec2 param_11 = _8464;\n    vec2 param_12 = _8468;\n    vec2 param_13 = _8480 + vec2(1.0);\n    vec3 _8522 = vec3(_8477.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8522), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8522), vec3(_8477.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8541 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8545 = clamp(lod, 0.0, _8541);\n    int _8549 = int(floor(_8545));\n    int param = _8549;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8559 = float(_8549);\n    float _8560 = _8545 - _8559;\n    bool _8562 = _8560 > 0.001000000047497451305389404296875;\n    bool _8569;\n    if (_8562)\n    {\n        _8569 = _8559 < _8541;\n    }\n    else\n    {\n        _8569 = _8562;\n    }\n    if (_8569)\n    {\n        int param_2 = _8549 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8560));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8595 = fa_env_brdf(param, param_1);\n    vec3 _8619 = ((vec3(1.0) - clamp((f0 * _8595.x) + (vec3(f90) * _8595.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8619;\n    float _8625 = max(s.thickness, 0.0);\n    bool _8630 = _8625 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8630)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8625);\n    }\n    bool _8655 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8661;\n    if (_8655)\n    {\n        _8661 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8661 = _8655;\n    }\n    bool _8668;\n    if (!_8661)\n    {\n        _8668 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8668 = _8661;\n    }\n    if (_8668)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8683 = vec4(fa_world_pos, 1.0);\n    float _8688 = dot(fa_mesh_fs_params[28], _8683);\n    vec2 uv0 = vec2(0.5);\n    if (_8688 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8706 = vec2(dot(fa_mesh_fs_params[26], _8683), dot(fa_mesh_fs_params[27], _8683)) / vec2(_8688);\n        float _8714;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8714 = (_8706.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8714 = 0.5 - (_8706.y * 0.5);\n        }\n        uv0 = vec2((_8706.x * 0.5) + 0.5, _8714);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8735 = fa_xm_size(param_2);\n        vec2 _8743 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8735);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8743), 0).w > 0.5)\n        {\n            int _8763 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8785 = abs(dx) > _8763;\n                    bool _8793;\n                    if (!_8785)\n                    {\n                        _8793 = abs(dy) > _8763;\n                    }\n                    else\n                    {\n                        _8793 = _8785;\n                    }\n                    if (_8793)\n                    {\n                        continue;\n                    }\n                    vec4 _8814 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8743 + vec2(float(dx), float(dy)), vec2(0.0), _8735 - vec2(1.0))), 0);\n                    if (_8814.w > 0.5)\n                    {\n                        acc += _8814.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8619 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8630)\n    {\n        vec4 _8862 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8625), 1.0);\n        float _8867 = dot(fa_mesh_fs_params[28], _8862);\n        uv = vec2(0.5);\n        if (_8867 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8884 = vec2(dot(fa_mesh_fs_params[26], _8862), dot(fa_mesh_fs_params[27], _8862)) / vec2(_8867);\n            float _8892;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8892 = (_8884.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8892 = 0.5 - (_8884.y * 0.5);\n            }\n            uv = vec2((_8884.x * 0.5) + 0.5, _8892);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4908 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4911;\n            if (_4908 == 0)\n            {\n                _4911 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4919;\n                if (_4908 == 1)\n                {\n                    _4919 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4927;\n                    if (_4908 == 2)\n                    {\n                        _4927 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4935;\n                        if (_4908 == 3)\n                        {\n                            _4935 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4945 = bvec3(_4908 == 4);\n                            _4935 = vec3(_4945.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4945.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4945.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4927 = _4935;\n                    }\n                    _4919 = _4927;\n                }\n                _4911 = _4919;\n            }\n            paint = mix(_4911, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4967 = int(fa_shadows[25].x + 0.5);\n    float _4977 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _4980 = _4967 > 0;\n    bool _4989;\n    if (_4980)\n    {\n        int param = _4967 - 1;\n        _4989 = _4977 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4989 = _4980;\n    }\n    if (_4989)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4993 = _4967 > 1;\n        bool _5000;\n        if (_4993)\n        {\n            _5000 = _4977 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5000 = _4993;\n        }\n        if (_5000)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5004 = _4967 > 2;\n        bool _5011;\n        if (_5004)\n        {\n            _5011 = _4977 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5011 = _5004;\n        }\n        if (_5011)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5015 = _4967 > 3;\n        bool _5022;\n        if (_5015)\n        {\n            _5022 = _4977 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5022 = _5015;\n        }\n        if (_5022)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _13307 = int(fa_pv_info.x + 0.5);\n    vec3 _13311;\n    if (_13307 == 0)\n    {\n        _13311 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _13318;\n        if (_13307 == 1)\n        {\n            _13318 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _13328 = bvec3(_13307 == 2);\n            _13318 = vec3(_13328.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _13328.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _13328.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _13311 = _13318;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _13311 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10338 = ivec2(frag) & ivec2(3);\n    int _10341 = _10338.x;\n    int _10344 = _10338.y;\n    int _10345 = _10344 & 1;\n    int _10358 = _10344 >> 1;\n    return (float((4 * ((2 * ((_10341 & 1) ^ _10345)) + _10345)) + ((2 * ((_10341 >> 1) ^ _10358)) + _10358)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10381 = fa_mesh_fs_params[55].z > 0.5;\n    if (_10381)\n    {\n        vec3 param = c;\n        vec3 _10386 = fa_linear_to_srgb(param);\n        c = _10386;\n    }\n    float _10391 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _10396;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _10406;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n        {\n            _10406 = fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _10406 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10406, 0.0);\n        _10396 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10396 = 0.5;\n    }\n    c = floor((c * _10391) + vec3(_10396)) / vec3(_10391);\n    if (_10381)\n    {\n        vec3 param_2 = c;\n        vec3 _10436 = fa_srgb_to_linear(param_2);\n        c = _10436;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _14520 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _14520 = -_14520;\n    }\n    vec2 param = fa_uv;\n    vec2 _13560 = fa_retro_uv(param);\n    bool _13567 = fa_mesh_fs_params[66].x > 0.0;\n    bool _13575;\n    if (_13567)\n    {\n        _13575 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _13575 = _13567;\n    }\n    vec4 _13576;\n    if (_13575)\n    {\n        _13576 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _13576 = fa_mesh_fs_params[0];\n    }\n    vec3 _13588 = normalize(_13576.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _14520, fa_world_tangent, _13560, fa_vertex_color, _13588, gl_FrontFacing);\n    Surface _13596 = fa_standard_surface(param_2);\n    vec3 _14551 = _13596.albedo;\n    float _14552 = _13596.alpha;\n    vec3 _14553 = _13596.normal;\n    float _14554 = _13596.metallic;\n    float _14555 = _13596.roughness;\n    float _14556 = _13596.occlusion;\n    vec3 _14557 = _13596.emission;\n    float _14558 = _13596.clearcoat;\n    float _14559 = _13596.clearcoat_roughness;\n    vec3 _14560 = _13596.sheen_color;\n    float _14561 = _13596.sheen_roughness;\n    float _14562 = _13596.anisotropy;\n    float _14563 = _13596.anisotropy_rotation;\n    float _14564 = _13596.specular;\n    float _14565 = _13596.ior;\n    vec3 _14566 = _13596.specular_color;\n    float _14567 = _13596.transmission;\n    float _14568 = _13596.thickness;\n    vec3 _14569 = _13596.attenuation_color;\n    float _14570 = _13596.attenuation_distance;\n    float _14571 = _13596.hair;\n    float _14572 = _13596.hair_shift;\n    float _14573 = _13596.hair_secondary_shift;\n    vec3 _14574 = _13596.hair_secondary_color;\n    float _14575 = _13596.hair_wrap;\n    vec2 _14576 = _13596.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _14520, fa_world_tangent, _13560, fa_vertex_color, _13588, gl_FrontFacing);\n    Surface param_4 = _13596;\n    surface(param_3, param_4);\n    _14551 = param_4.albedo;\n    _14552 = param_4.alpha;\n    _14553 = param_4.normal;\n    _14554 = param_4.metallic;\n    _14555 = param_4.roughness;\n    _14556 = param_4.occlusion;\n    _14557 = param_4.emission;\n    _14558 = param_4.clearcoat;\n    _14559 = param_4.clearcoat_roughness;\n    _14560 = param_4.sheen_color;\n    _14561 = param_4.sheen_roughness;\n    _14562 = param_4.anisotropy;\n    _14563 = param_4.anisotropy_rotation;\n    _14564 = param_4.specular;\n    _14565 = param_4.ior;\n    _14566 = param_4.specular_color;\n    _14567 = param_4.transmission;\n    _14568 = param_4.thickness;\n    _14569 = param_4.attenuation_color;\n    _14570 = param_4.attenuation_distance;\n    _14571 = param_4.hair;\n    _14572 = param_4.hair_shift;\n    _14573 = param_4.hair_secondary_shift;\n    _14574 = param_4.hair_secondary_color;\n    _14575 = param_4.hair_wrap;\n    _14576 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _14520;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _14551 = param_7;\n    _14553 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_14551, _14552, _14553, _14554, _14555, _14556, _14557, _14558, _14559, _14560, _14561, _14562, _14563, _14564, _14565, _14566, _14567, _14568, _14569, _14570, _14571, _14572, _14573, _14574, _14575, _14576);\n        vec3 param_10 = _14520;\n        fa_apply_weather(param_9, param_10);\n        _14551 = param_9.albedo;\n        _14552 = param_9.alpha;\n        _14553 = param_9.normal;\n        _14554 = param_9.metallic;\n        _14555 = param_9.roughness;\n        _14556 = param_9.occlusion;\n        _14557 = param_9.emission;\n        _14558 = param_9.clearcoat;\n        _14559 = param_9.clearcoat_roughness;\n        _14560 = param_9.sheen_color;\n        _14561 = param_9.sheen_roughness;\n        _14562 = param_9.anisotropy;\n        _14563 = param_9.anisotropy_rotation;\n        _14564 = param_9.specular;\n        _14565 = param_9.ior;\n        _14566 = param_9.specular_color;\n        _14567 = param_9.transmission;\n        _14568 = param_9.thickness;\n        _14569 = param_9.attenuation_color;\n        _14570 = param_9.attenuation_distance;\n        _14571 = param_9.hair;\n        _14572 = param_9.hair_shift;\n        _14573 = param_9.hair_secondary_shift;\n        _14574 = param_9.hair_secondary_color;\n        _14575 = param_9.hair_wrap;\n        _14576 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _14551;\n    }\n    else\n    {\n        vec3 _13648 = normalize(_14553);\n        bool _13654 = fa_mesh_fs_params[54].y > 0.5;\n        bool _13660;\n        if (_13654)\n        {\n            _13660 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _13660 = _13654;\n        }\n        if (_13660)\n        {\n            vec3 param_11 = _13648;\n            vec3 param_12 = _13588;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _13671 = clamp(_14554, 0.0, 1.0);\n        float _13675 = clamp(_14555, 0.0500000007450580596923828125, 1.0);\n        float _13679 = _13675 * _13675;\n        float _13683 = _13679 * _13679;\n        float _13688 = max(dot(_13648, _13588), 9.9999997473787516355514526367188e-05);\n        float _13694 = 1.0 - _13671;\n        float _13695 = clamp(_14567, 0.0, 1.0) * _13694;\n        vec3 _13704 = (_14551 * _13694) * (1.0 - _13695);\n        vec3 _13711 = mix(vec3(0.039999999105930328369140625), _14551, vec3(_13671));\n        vec3 f0 = _13711;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _14520, fa_world_tangent, _13560, fa_vertex_color, _13588, gl_FrontFacing);\n        Surface param_14 = Surface(_14551, _14552, _14553, _14554, _14555, _14556, _14557, _14558, _14559, _14560, _14561, _14562, _14563, _14564, _14565, _14566, _14567, _14568, _14569, _14570, _14571, _14572, _14573, _14574, _14575, _14576);\n        vec3 param_15 = _13648;\n        vec3 param_16 = _13588;\n        float param_17 = _13671;\n        float param_18 = _13675;\n        vec3 param_19 = _13711;\n        FaLayers _13727 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        vec3 param_20 = _13648;\n        vec3 lit = (fa_indirect_diffuse(param_20) * _13704) * _14556;\n        if (_13727.on)\n        {\n            lit *= _13727.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _13825;\n        float _13896;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_21 = ln;\n            int _13768 = fa_cl_light(param_21);\n            int param_22 = _13768;\n            if (fa_baked_keep(param_22) <= 0.0)\n            {\n                continue;\n            }\n            bool _13782 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _13789;\n            if (_13782)\n            {\n                int param_23 = _13768;\n                _13789 = !fa_light_looped(param_23);\n            }\n            else\n            {\n                _13789 = _13782;\n            }\n            if (_13789)\n            {\n                continue;\n            }\n            vec3 sgn = _14520;\n            bool _13798 = fa_mesh_fs_params[59].x > 0.0;\n            bool _13805;\n            if (_13798)\n            {\n                int param_24 = _13768;\n                _13805 = fa_light_type(param_24) < 2.5;\n            }\n            else\n            {\n                _13805 = _13798;\n            }\n            if (_13805)\n            {\n                int param_25 = _13768;\n                vec3 param_26 = fa_world_pos;\n                vec3 param_27 = _14520;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27);\n            }\n            bool _13824;\n            if (_13727.on)\n            {\n                _13824 = _13727.coat > 0.0;\n            }\n            else\n            {\n                _13824 = _13727.on;\n            }\n            if (_13824)\n            {\n                _13825 = _13727.nc;\n            }\n            else\n            {\n                _13825 = _13648;\n            }\n            bool _13845;\n            if (!_13798)\n            {\n                _13845 = _13727.on && _13727.hair_on;\n            }\n            else\n            {\n                _13845 = _13798;\n            }\n            int param_28 = _13768;\n            vec3 param_29 = fa_world_pos;\n            vec3 param_30 = sgn;\n            vec3 param_31 = _13648;\n            vec3 param_32 = _13825;\n            bool param_33 = _13845;\n            LightSample _13860 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33);\n            float _13867 = dot(_13648, _13860.direction);\n            float _13868 = max(_13867, 0.0);\n            float _13874 = _13860.attenuation * _13860.shadow;\n            vec3 _13879 = normalize(_13860.direction + _13588);\n            float _13884 = max(dot(_13648, _13879), 0.0);\n            float _13889 = max(dot(_13588, _13879), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_13727.on)\n                {\n                    _13896 = _13727.f90;\n                }\n                else\n                {\n                    _13896 = 1.0;\n                }\n                int param_34 = _13768;\n                vec3 param_35 = fa_world_pos;\n                vec3 param_36 = _13648;\n                vec3 param_37 = _13588;\n                vec3 param_38 = _13704;\n                vec3 param_39 = f0;\n                float param_40 = _13896;\n                float param_41 = _13675;\n                float param_42 = _13688;\n                float param_43 = _13874;\n                vec3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43);\n                if (_13727.on)\n                {\n                    FaLayers param_44 = _13727;\n                    vec3 param_45 = area;\n                    int param_46 = _13768;\n                    vec3 param_47 = _13648;\n                    vec3 param_48 = _13588;\n                    vec3 param_49 = _13860.direction;\n                    float param_50 = _13688;\n                    float param_51 = _13874;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_13727.on)\n                {\n                    FaLayers param_52 = _13727;\n                    vec3 param_53 = _13704;\n                    vec3 param_54 = f0;\n                    vec3 param_55 = _13648;\n                    vec3 param_56 = _13588;\n                    vec3 param_57 = _13860.direction;\n                    vec3 param_58 = _13879;\n                    float param_59 = _13868;\n                    float param_60 = _13688;\n                    float param_61 = _13884;\n                    float param_62 = _13889;\n                    float param_63 = _13679;\n                    float param_64 = _13683;\n                    int param_65 = _13768;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65) * fa_light_tint) * _13874));\n                }\n                else\n                {\n                    float _14000 = ((_13884 * _13884) * (_13683 - 1.0)) + 1.0;\n                    int param_66 = _13768;\n                    lit += (((_13704 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _13889, 5.0))) * (((_13683 / ((3.1415927410125732421875 * _14000) * _14000)) * (0.5 / max(mix((2.0 * _13868) * _13688, _13868 + _13688, _13679), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _13868))) * (fa_light_rgb(param_66) * fa_light_tint)) * (_13868 * _13874));\n                }\n            }\n            if (_13798 && (!fa_light_is_area))\n            {\n                float _14068 = clamp(-_13867, 0.0, 1.0);\n                if (_14068 > 0.0)\n                {\n                    int param_67 = _13768;\n                    lit += (((_13704 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_67) * fa_light_tint)) * (((_13874 * _14068) * pow(clamp(dot(_13588, -_13860.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_68 = fa_world_pos;\n            vec3 param_69 = _13704;\n            vec3 param_70 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _14120 = fa_rt_many(param_68, param_69, param_70);\n            lit += _14120;\n        }\n        FaLayers param_71 = _13727;\n        vec3 param_72 = _13648;\n        vec3 param_73 = _13588;\n        vec3 param_74 = f0;\n        float param_75 = _13675;\n        float param_76 = _14556;\n        vec3 param_77 = _13648;\n        float param_78 = _13675;\n        lit += (fa_layers_ibl(param_71, param_72, param_73, param_74, param_75, param_76) * fa_pv_reflect(param_77, param_78));\n        if (_13695 > 0.0)\n        {\n            float _14151;\n            if (_13727.on)\n            {\n                _14151 = _13727.f90;\n            }\n            else\n            {\n                _14151 = 1.0;\n            }\n            float _14159;\n            if (_13727.on)\n            {\n                _14159 = _13727.base_scale;\n            }\n            else\n            {\n                _14159 = 1.0;\n            }\n            Surface param_79 = Surface(_14551, _14552, _14553, _14554, _14555, _14556, _14557, _14558, _14559, _14560, _14561, _14562, _14563, _14564, _14565, _14566, _14567, _14568, _14569, _14570, _14571, _14572, _14573, _14574, _14575, _14576);\n            vec3 param_80 = _13648;\n            vec3 param_81 = _13588;\n            float param_82 = _13675;\n            vec3 param_83 = f0;\n            float param_84 = _14151;\n            float param_85 = _14159;\n            float param_86 = _13695;\n            float param_87 = fa_tr_blend;\n            vec3 _14183 = fa_transmitted(param_79, param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87);\n            fa_tr_blend = param_87;\n            lit += _14183;\n        }\n        result = lit;\n    }\n    vec3 _14190 = result;\n    vec3 _14191 = _14190 + _14557;\n    result = _14191;\n    vec3 param_88 = _14191;\n    vec3 param_89 = fa_world_pos;\n    vec3 _14197 = fa_shadow_debug(param_88, param_89);\n    result = _14197;\n    vec3 param_90 = _14197;\n    result = fa_pv_debug(param_90);\n    bool _14203 = fa_mesh_fs_params[7].w > 0.0;\n    bool _14210;\n    if (!_14203)\n    {\n        _14210 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _14210 = _14203;\n    }\n    if (_14210)\n    {\n        bool _14226;\n        if (_13567)\n        {\n            _14226 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _14226 = _13567;\n        }\n        vec4 _14227;\n        if (_14226)\n        {\n            _14227 = fa_mesh_fs_params[65];\n        }\n        else\n        {\n            _14227 = fa_mesh_fs_params[0];\n        }\n        vec3 _14237 = fa_world_pos - _14227.xyz;\n        float _14243 = dot(_14237, fa_mesh_fs_params[9].xyz);\n        bool _14247 = fa_mesh_fs_params[9].w > 0.5;\n        float _14248;\n        if (_14247)\n        {\n            _14248 = _14243;\n        }\n        else\n        {\n            _14248 = length(_14237);\n        }\n        float _14260 = _14248 - fa_mesh_fs_params[8].x;\n        if (_14260 > 0.0)\n        {\n            float _14269 = fa_mesh_fs_params[7].w * _14260;\n            float tau = _14269 * _14269;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _14285;\n                if (_14247)\n                {\n                    _14285 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _14243);\n                }\n                else\n                {\n                    bool _14305;\n                    if (_13567)\n                    {\n                        _14305 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n                    }\n                    else\n                    {\n                        _14305 = _13567;\n                    }\n                    vec4 _14306;\n                    if (_14305)\n                    {\n                        _14306 = fa_mesh_fs_params[65];\n                    }\n                    else\n                    {\n                        _14306 = fa_mesh_fs_params[0];\n                    }\n                    _14285 = _14306.y;\n                }\n                float _14325 = mix(_14285, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _14248, 0.0, 1.0));\n                float _14329 = fa_world_pos.y - _14325;\n                float _14334 = _14325 - fa_mesh_fs_params[8].z;\n                float _14339 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _14342 = _14334 <= 0.0;\n                bool _14343 = !_14342;\n                bool _14349;\n                if (_14343)\n                {\n                    _14349 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14349 = _14342;\n                }\n                float _14350;\n                if (_14349)\n                {\n                    _14350 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _14350 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _14334, 80.0));\n                }\n                bool _14377;\n                if (_14343)\n                {\n                    _14377 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14377 = _14342;\n                }\n                float _14378;\n                if (_14377)\n                {\n                    _14378 = fa_mesh_fs_params[8].y * _14334;\n                }\n                else\n                {\n                    _14378 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _14334, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _14403 = _14339 <= 0.0;\n                bool _14410;\n                if (!_14403)\n                {\n                    _14410 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14410 = _14403;\n                }\n                float _14411;\n                if (_14410)\n                {\n                    _14411 = fa_mesh_fs_params[8].y * _14339;\n                }\n                else\n                {\n                    _14411 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _14339, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _14438;\n                if (abs(_14329) < 0.001000000047497451305389404296875)\n                {\n                    _14438 = _14350;\n                }\n                else\n                {\n                    _14438 = (_14411 - _14378) / _14329;\n                }\n                tau += (_14260 * max(_14438, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_14248 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _14491 = 1.0 - fa_tr_blend;\n        result /= vec3(_14491);\n        _14552 *= _14491;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_91 = result;\n        vec3 _14508 = fa_retro_depth(param_91);\n        result = _14508;\n    }\n    fa_frag_color = vec4(result, _14552);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_68",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_929",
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
            "inst_name": "_2625",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10254",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _180 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_180 >> 16) & 255), float((_180 >> 8) & 255), float(_180 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _360 = int(fa_skin[0].y);\n    return (_360 == (-2)) ? fa_anim_header : _360;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _370 = fa_morph_header();\n    if (_370 < 0)\n    {\n        return;\n    }\n    int param = _370;\n    vec4 _379 = fa_pal_texel(param);\n    int _385 = min(int(_379.x), 64);\n    int _389 = int(_379.y);\n    int _394 = max(int(_379.z), 1);\n    int _398 = int(_379.w);\n    int _401 = _398 & 1;\n    int _402 = 1 + _401;\n    int _406 = _402 + ((_398 >> 1) & 1);\n    if (gl_VertexID >= _389)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _446;\n    for (int i = 0; i < _385; i++)\n    {\n        int param_1 = (_370 + 1) + (i >> 1);\n        vec4 _441 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _446 = _441.xy;\n        }\n        else\n        {\n            _446 = _441.zw;\n        }\n        int _464 = ((int(_446.x) * _389) + gl_VertexID) * _406;\n        int param_2 = _464;\n        int param_3 = _394;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _446.y);\n        if (shading)\n        {\n            if (_401 != 0)\n            {\n                int param_4 = _464 + 1;\n                int param_5 = _394;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _446.y);\n            }\n            if ((_398 & 2) != 0)\n            {\n                int param_6 = _464 + _402;\n                int param_7 = _394;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _446.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _523 = tangent;\n    vec3 _525 = _523.xyz + dt;\n    tangent.x = _525.x;\n    tangent.y = _525.y;\n    tangent.z = _525.z;\n    bool _539;\n    if (shading)\n    {\n        _539 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _539 = shading;\n    }\n    if (_539)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_398 & 2) != 0)\n        {\n            vec4 _555 = tangent;\n            vec4 _557 = tangent;\n            vec4 _562 = tangent;\n            vec3 _564 = _562.xyz * inversesqrt(max(dot(_555.xyz, _557.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _564.x;\n            tangent.y = _564.y;\n            tangent.z = _564.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _108 = fa_mesh_vs_params[11].x > 0.0;\n    bool _115;\n    if (_108)\n    {\n        _115 = p.w > 0.0;\n    }\n    else\n    {\n        _115 = _108;\n    }\n    if (_115)\n    {\n        vec2 _129 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _130 = p;\n        float _133 = p.w;\n        float _144 = p.w;\n        vec2 _145 = (floor(((_130.xy / vec2(_133)) * _129) + vec2(0.5)) / _129) * _144;\n        p.x = _145.x;\n        p.y = _145.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _157;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _157 = uv * p.w;\n    }\n    else\n    {\n        _157 = uv;\n    }\n    return _157;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _772 = _596.uv;\n    VertexData param_6 = _596;\n    vertex(param_6);\n    _772 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _627 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _627;\n    vec4 param_7 = _627;\n    vec4 _630 = fa_retro_snap(param_7);\n    clip = _630;\n    vec2 param_8 = _772;\n    vec4 param_9 = _630;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_100",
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
            "inst_name": "_357",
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
            "inst_name": "_929",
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
            "inst_name": "_2625",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10254",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _334 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _334) & 65535u);\n    return float((weights[i >> 1] >> _334) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _381 = int(fa_skin[1].x);\n    if (_381 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _398 = uintBitsToFloat(weights[i]);\n            int _411 = base + ((int(joints[i]) + ((_398 < 0.0) ? 256 : 0)) * 3);\n            float _414 = abs(_398);\n            int param = _411;\n            r0 += (fa_pal_texel(param) * _414);\n            int param_1 = _411 + 1;\n            r1 += (fa_pal_texel(param_1) * _414);\n            int param_2 = _411 + 2;\n            r2 += (fa_pal_texel(param_2) * _414);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _381)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _465 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_465 == 0.0)\n            {\n                break;\n            }\n            int _476 = base + (param_6 * 3);\n            total += _465;\n            int param_7 = _476;\n            r0 += (fa_pal_texel(param_7) * _465);\n            int param_8 = _476 + 1;\n            r1 += (fa_pal_texel(param_8) * _465);\n            int param_9 = _476 + 2;\n            r2 += (fa_pal_texel(param_9) * _465);\n        }\n        if ((_381 < 8) && (total > 0.0))\n        {\n            vec4 _514 = vec4(total);\n            r0 /= _514;\n            r1 /= _514;\n            r2 /= _514;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _588 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _758 = _588.uv;\n    VertexData param_6 = _588;\n    vertex(param_6);\n    _758 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _619 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _619;\n    vec4 param_7 = _619;\n    vec4 _622 = fa_retro_snap(param_7);\n    clip = _622;\n    vec2 param_8 = _758;\n    vec4 param_9 = _622;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _716 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _716;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_90",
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
            "inst_name": "_368",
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
            "inst_name": "_929",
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
            "inst_name": "_2625",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10254",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _619 = int(fa_skin[0].y);\n    return (_619 == (-2)) ? fa_anim_header : _619;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _629 = fa_morph_header();\n    if (_629 < 0)\n    {\n        return;\n    }\n    int param = _629;\n    vec4 _638 = fa_pal_texel(param);\n    int _644 = min(int(_638.x), 64);\n    int _648 = int(_638.y);\n    int _653 = max(int(_638.z), 1);\n    int _657 = int(_638.w);\n    int _660 = _657 & 1;\n    int _661 = 1 + _660;\n    int _665 = _661 + ((_657 >> 1) & 1);\n    if (gl_VertexID >= _648)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _705;\n    for (int i = 0; i < _644; i++)\n    {\n        int param_1 = (_629 + 1) + (i >> 1);\n        vec4 _700 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _705 = _700.xy;\n        }\n        else\n        {\n            _705 = _700.zw;\n        }\n        int _723 = ((int(_705.x) * _648) + gl_VertexID) * _665;\n        int param_2 = _723;\n        int param_3 = _653;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _705.y);\n        if (shading)\n        {\n            if (_660 != 0)\n            {\n                int param_4 = _723 + 1;\n                int param_5 = _653;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _705.y);\n            }\n            if ((_657 & 2) != 0)\n            {\n                int param_6 = _723 + _661;\n                int param_7 = _653;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _705.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _782 = tangent;\n    vec3 _784 = _782.xyz + dt;\n    tangent.x = _784.x;\n    tangent.y = _784.y;\n    tangent.z = _784.z;\n    bool _798;\n    if (shading)\n    {\n        _798 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _798 = shading;\n    }\n    if (_798)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_657 & 2) != 0)\n        {\n            vec4 _814 = tangent;\n            vec4 _816 = tangent;\n            vec4 _821 = tangent;\n            vec3 _823 = _821.xyz * inversesqrt(max(dot(_814.xyz, _816.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _823.x;\n            tangent.y = _823.y;\n            tangent.z = _823.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _360 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _360) & 65535u);\n    return float((weights[i >> 1] >> _360) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _407 = int(fa_skin[1].x);\n    if (_407 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _424 = uintBitsToFloat(weights[i]);\n            int _437 = base + ((int(joints[i]) + ((_424 < 0.0) ? 256 : 0)) * 3);\n            float _440 = abs(_424);\n            int param = _437;\n            r0 += (fa_pal_texel(param) * _440);\n            int param_1 = _437 + 1;\n            r1 += (fa_pal_texel(param_1) * _440);\n            int param_2 = _437 + 2;\n            r2 += (fa_pal_texel(param_2) * _440);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _407)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _491 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_491 == 0.0)\n            {\n                break;\n            }\n            int _502 = base + (param_6 * 3);\n            total += _491;\n            int param_7 = _502;\n            r0 += (fa_pal_texel(param_7) * _491);\n            int param_8 = _502 + 1;\n            r1 += (fa_pal_texel(param_8) * _491);\n            int param_9 = _502 + 2;\n            r2 += (fa_pal_texel(param_9) * _491);\n        }\n        if ((_407 < 8) && (total > 0.0))\n        {\n            vec4 _540 = vec4(total);\n            r0 /= _540;\n            r1 /= _540;\n            r2 /= _540;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _123 = fa_mesh_vs_params[11].x > 0.0;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        vec2 _144 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        vec2 _160 = (floor(((_145.xy / vec2(_148)) * _144) + vec2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _172;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _855 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1040 = _855.uv;\n    VertexData param_6 = _855;\n    vertex(param_6);\n    _1040 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _886 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _886;\n    vec4 param_7 = _886;\n    vec4 _889 = fa_retro_snap(param_7);\n    clip = _889;\n    vec2 param_8 = _1040;\n    vec4 param_9 = _889;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1003 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1003;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_116",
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
            "inst_name": "_394",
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
            "inst_name": "_929",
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
            "inst_name": "_2625",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10254",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _94 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_94)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _94;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _368;\n    if (has_prev)\n    {\n        _368 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _368 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _383 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _654 = _383.uv;\n    VertexData param_6 = _383;\n    vertex(param_6);\n    _654 = param_6.uv;\n    mat4 _391 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _398 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _417 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _398;\n    vec4 clip = _417;\n    vec4 param_7 = _417;\n    vec4 _423 = fa_retro_snap(param_7);\n    clip = _423;\n    vec2 param_8 = _654;\n    vec4 param_9 = _423;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_391 * _398).z;\n    fa_pre_r0 = vec3(_391[0].x, _391[1].x, _391[2].x);\n    fa_pre_r1 = vec3(_391[0].y, _391[1].y, _391[2].y);\n    fa_pre_r2 = vec3(_391[0].z, _391[1].z, _391[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_368)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _398).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[67];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _247;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _247 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _247 = uv;\n    }\n    return _247;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _225 = fa_linear_to_srgb(param);\n        c = _225;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _234 = fa_srgb_to_linear(param_1);\n            c = _234;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _79;\n    if (i.front_facing)\n    {\n        _79 = i.world_normal;\n    }\n    else\n    {\n        _79 = -i.world_normal;\n    }\n    vec3 _103 = normalize(i.world_tangent.xyz - (_79 * dot(_79, i.world_tangent.xyz)));\n    vec3 _131 = normalize(((_103 * m.x) + ((cross(_79, _103) * i.world_tangent.w) * m.y)) + (_79 * m.z));\n    vec3 _134;\n    if (i.front_facing)\n    {\n        _134 = _131;\n    }\n    else\n    {\n        _134 = -_131;\n    }\n    return _134;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _299 = fa_tex_fix(param_2, param_3);\n    vec4 _1010 = base_t;\n    _1010.x = _299.x;\n    _1010.y = _299.y;\n    _1010.z = _299.z;\n    base_t = _1010;\n    vec4 _315 = (_1010 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _953 = i.world_normal;\n    vec2 _976 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _353 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_353 * 2.0) - vec3(1.0);\n        bool _361 = fa_mesh_fs_params[58].w > 0.5;\n        bool _368;\n        if (_361)\n        {\n            _368 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _368 = _361;\n        }\n        if (_368)\n        {\n            _976 = m.xy;\n        }\n        else\n        {\n            vec3 _377 = m;\n            vec2 _379 = _377.xy * fa_mesh_fs_params[6].x;\n            vec3 _1018 = _377;\n            _1018.x = _379.x;\n            _1018.y = _379.y;\n            m = _1018;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1018;\n            _953 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _410 = fa_tex_fix(param_12, param_13);\n    vec4 _1021 = mrt;\n    _1021.x = _410.x;\n    _1021.y = _410.y;\n    _1021.z = _410.z;\n    mrt = _1021;\n    vec4 _442 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _442.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _454 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _486 = fa_tex_fix(param_20, param_21);\n    float _958 = fa_mesh_fs_params[20].x;\n    float _959 = fa_mesh_fs_params[20].y;\n    float _962 = fa_mesh_fs_params[20].z;\n    float _961 = fa_mesh_fs_params[21].w;\n    float _964 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _958 *= _454.y;\n            _959 *= _454.z;\n            _961 *= _442.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _962 *= mrt.x;\n            _964 *= mrt.w;\n        }\n    }\n    return Surface(_315.xyz, _315.w, _953, clamp(fa_mesh_fs_params[5].x * _410.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _410.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_454.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _486), _958, _959, fa_mesh_fs_params[21].xyz, _961, _962, fa_mesh_fs_params[20].w, _964, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _976);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _824 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _824 = -_824;\n    }\n    vec2 param = fa_uv;\n    vec2 _656 = fa_retro_uv(param);\n    bool _664 = fa_mesh_fs_params[66].x > 0.0;\n    bool _672;\n    if (_664)\n    {\n        _672 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _672 = _664;\n    }\n    vec4 _673;\n    if (_672)\n    {\n        _673 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _673 = fa_mesh_fs_params[0];\n    }\n    vec3 _686 = normalize(_673.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _824, fa_world_tangent, _656, fa_vertex_color, _686, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _824, fa_world_tangent, _656, fa_vertex_color, _686, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _701 = normalize(param_3.normal);\n    vec3 _716 = normalize(vec3(dot(fa_pre_r0, _701), dot(fa_pre_r1, _701), dot(fa_pre_r2, _701)));\n    float _728 = _716.z;\n    vec2 e = _716.xy / vec2((abs(_716.x) + abs(_716.y)) + abs(_728));\n    if (_728 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _771 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _778;\n    if (_771)\n    {\n        _778 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _778 = _771;\n    }\n    if (_778)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_86",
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
            "inst_name": "_364",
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
            "inst_name": "_157",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _202 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_202 >> 16) & 255), float((_202 >> 8) & 255), float(_202 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _385 = int(fa_skin[0].y);\n    return (_385 == (-2)) ? fa_anim_header : _385;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _395 = fa_morph_header();\n    if (_395 < 0)\n    {\n        return;\n    }\n    int param = _395;\n    vec4 _404 = fa_pal_texel(param);\n    int _410 = min(int(_404.x), 64);\n    int _414 = int(_404.y);\n    int _419 = max(int(_404.z), 1);\n    int _423 = int(_404.w);\n    int _426 = _423 & 1;\n    int _427 = 1 + _426;\n    int _431 = _427 + ((_423 >> 1) & 1);\n    if (gl_VertexID >= _414)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _471;\n    for (int i = 0; i < _410; i++)\n    {\n        int param_1 = (_395 + 1) + (i >> 1);\n        vec4 _466 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _471 = _466.xy;\n        }\n        else\n        {\n            _471 = _466.zw;\n        }\n        int _489 = ((int(_471.x) * _414) + gl_VertexID) * _431;\n        int param_2 = _489;\n        int param_3 = _419;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _471.y);\n        if (shading)\n        {\n            if (_426 != 0)\n            {\n                int param_4 = _489 + 1;\n                int param_5 = _419;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _471.y);\n            }\n            if ((_423 & 2) != 0)\n            {\n                int param_6 = _489 + _427;\n                int param_7 = _419;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _471.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _548 = tangent;\n    vec3 _550 = _548.xyz + dt;\n    tangent.x = _550.x;\n    tangent.y = _550.y;\n    tangent.z = _550.z;\n    bool _564;\n    if (shading)\n    {\n        _564 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _564 = shading;\n    }\n    if (_564)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_423 & 2) != 0)\n        {\n            vec4 _580 = tangent;\n            vec4 _582 = tangent;\n            vec4 _587 = tangent;\n            vec3 _589 = _587.xyz * inversesqrt(max(dot(_580.xyz, _582.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _589.x;\n            tangent.y = _589.y;\n            tangent.z = _589.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _130 = fa_mesh_vs_params[11].x > 0.0;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        vec2 _151 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _152 = p;\n        float _155 = p.w;\n        float _166 = p.w;\n        vec2 _167 = (floor(((_152.xy / vec2(_155)) * _151) + vec2(0.5)) / _151) * _166;\n        p.x = _167.x;\n        p.y = _167.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _179;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _179 = uv * p.w;\n    }\n    else\n    {\n        _179 = uv;\n    }\n    return _179;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _616 = fa_pal_texel(param);\n    int _621 = min(int(_616.x), 64);\n    int _625 = int(_616.y);\n    int _630 = max(int(_616.z), 1);\n    int _634 = int(_616.w);\n    int _642 = (1 + (_634 & 1)) + ((_634 >> 1) & 1);\n    if (gl_VertexID >= _625)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _673;\n    for (int i = 0; i < _621; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _668 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _673 = _668.xy;\n        }\n        else\n        {\n            _673 = _668.zw;\n        }\n        int param_2 = ((int(_673.x) * _625) + gl_VertexID) * _642;\n        int param_3 = _630;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _673.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _709 = int(fa_skin[0].z);\n    int hp = _709;\n    if (_709 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _822;\n    if (has_prev)\n    {\n        _822 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _822 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _837 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1130 = _837.uv;\n    VertexData param_6 = _837;\n    vertex(param_6);\n    _1130 = param_6.uv;\n    mat4 _845 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _852 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _871 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _852;\n    vec4 clip = _871;\n    vec4 param_7 = _871;\n    vec4 _877 = fa_retro_snap(param_7);\n    clip = _877;\n    vec2 param_8 = _1130;\n    vec4 param_9 = _877;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_845 * _852).z;\n    fa_pre_r0 = vec3(_845[0].x, _845[1].x, _845[2].x);\n    fa_pre_r1 = vec3(_845[0].y, _845[1].y, _845[2].y);\n    fa_pre_r2 = vec3(_845[0].z, _845[1].z, _845[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_822)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _852).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_123",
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
            "inst_name": "_382",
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
            "inst_name": "_818",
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
            "inst_name": "_157",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _194 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_194 >> 16) & 255), float((_194 >> 8) & 255), float(_194 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _362 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _362) & 65535u);\n    return float((weights[i >> 1] >> _362) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _408 = int(fa_skin[1].x);\n    if (_408 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _425 = uintBitsToFloat(weights[i]);\n            int _438 = base + ((int(joints[i]) + ((_425 < 0.0) ? 256 : 0)) * 3);\n            float _441 = abs(_425);\n            int param = _438;\n            r0 += (fa_pal_texel(param) * _441);\n            int param_1 = _438 + 1;\n            r1 += (fa_pal_texel(param_1) * _441);\n            int param_2 = _438 + 2;\n            r2 += (fa_pal_texel(param_2) * _441);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _408)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _492 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_492 == 0.0)\n            {\n                break;\n            }\n            int _503 = base + (param_6 * 3);\n            total += _492;\n            int param_7 = _503;\n            r0 += (fa_pal_texel(param_7) * _492);\n            int param_8 = _503 + 1;\n            r1 += (fa_pal_texel(param_8) * _492);\n            int param_9 = _503 + 2;\n            r2 += (fa_pal_texel(param_9) * _492);\n        }\n        if ((_408 < 8) && (total > 0.0))\n        {\n            vec4 _541 = vec4(total);\n            r0 /= _541;\n            r1 /= _541;\n            r2 /= _541;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _260 = cross(model[1].xyz, model[2].xyz);\n    float _264 = (dot(model[0].xyz, _260) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_260 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _264, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _264), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _122 = fa_mesh_vs_params[11].x > 0.0;\n    bool _129;\n    if (_122)\n    {\n        _129 = p.w > 0.0;\n    }\n    else\n    {\n        _129 = _122;\n    }\n    if (_129)\n    {\n        vec2 _143 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _144 = p;\n        float _147 = p.w;\n        float _158 = p.w;\n        vec2 _159 = (floor(((_144.xy / vec2(_147)) * _143) + vec2(0.5)) / _143) * _158;\n        p.x = _159.x;\n        p.y = _159.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _171;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _171 = uv * p.w;\n    }\n    else\n    {\n        _171 = uv;\n    }\n    return _171;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _626 = int(fa_skin[1].x);\n    if (_626 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _643 = uintBitsToFloat(weights[i]);\n            int _655 = base + ((int(joints[i]) + ((_643 < 0.0) ? 256 : 0)) * 3);\n            float _658 = abs(_643);\n            int param = _655;\n            r0 += (fa_prev_pal_texel(param) * _658);\n            int param_1 = _655 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _658);\n            int param_2 = _655 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _658);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _626)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _709 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_709 == 0.0)\n            {\n                break;\n            }\n            int _720 = base + (param_6 * 3);\n            total += _709;\n            int param_7 = _720;\n            r0 += (fa_prev_pal_texel(param_7) * _709);\n            int param_8 = _720 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _709);\n            int param_9 = _720 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _709);\n        }\n        if ((_626 < 8) && (total > 0.0))\n        {\n            vec4 _758 = vec4(total);\n            r0 /= _758;\n            r1 /= _758;\n            r2 /= _758;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1087 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1087;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _880;\n    if (has_prev)\n    {\n        _880 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _880 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _895 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1192 = _895.uv;\n    VertexData param_6 = _895;\n    vertex(param_6);\n    _1192 = param_6.uv;\n    mat4 _903 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _910 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _929 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _910;\n    vec4 clip = _929;\n    vec4 param_7 = _929;\n    vec4 _935 = fa_retro_snap(param_7);\n    clip = _935;\n    vec2 param_8 = _1192;\n    vec4 param_9 = _935;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_903 * _910).z;\n    fa_pre_r0 = vec3(_903[0].x, _903[1].x, _903[2].x);\n    fa_pre_r1 = vec3(_903[0].y, _903[1].y, _903[2].y);\n    fa_pre_r2 = vec3(_903[0].z, _903[1].z, _903[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_880)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _910).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1147 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1147;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_116",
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
            "inst_name": "_396",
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
            "inst_name": "_876",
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
            "inst_name": "_157",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _868 = int(fa_skin[0].y);\n    return (_868 == (-2)) ? fa_anim_header : _868;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _878 = fa_morph_header();\n    if (_878 < 0)\n    {\n        return;\n    }\n    int param = _878;\n    vec4 _887 = fa_pal_texel(param);\n    int _893 = min(int(_887.x), 64);\n    int _897 = int(_887.y);\n    int _902 = max(int(_887.z), 1);\n    int _906 = int(_887.w);\n    int _909 = _906 & 1;\n    int _910 = 1 + _909;\n    int _914 = _910 + ((_906 >> 1) & 1);\n    if (gl_VertexID >= _897)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _954;\n    for (int i = 0; i < _893; i++)\n    {\n        int param_1 = (_878 + 1) + (i >> 1);\n        vec4 _949 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _954 = _949.xy;\n        }\n        else\n        {\n            _954 = _949.zw;\n        }\n        int _972 = ((int(_954.x) * _897) + gl_VertexID) * _914;\n        int param_2 = _972;\n        int param_3 = _902;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _954.y);\n        if (shading)\n        {\n            if (_909 != 0)\n            {\n                int param_4 = _972 + 1;\n                int param_5 = _902;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _954.y);\n            }\n            if ((_906 & 2) != 0)\n            {\n                int param_6 = _972 + _910;\n                int param_7 = _902;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _954.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1031 = tangent;\n    vec3 _1033 = _1031.xyz + dt;\n    tangent.x = _1033.x;\n    tangent.y = _1033.y;\n    tangent.z = _1033.z;\n    bool _1047;\n    if (shading)\n    {\n        _1047 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1047 = shading;\n    }\n    if (_1047)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_906 & 2) != 0)\n        {\n            vec4 _1063 = tangent;\n            vec4 _1065 = tangent;\n            vec4 _1070 = tangent;\n            vec3 _1072 = _1070.xyz * inversesqrt(max(dot(_1063.xyz, _1065.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1072.x;\n            tangent.y = _1072.y;\n            tangent.z = _1072.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _393 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _393) & 65535u);\n    return float((weights[i >> 1] >> _393) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _439 = int(fa_skin[1].x);\n    if (_439 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _456 = uintBitsToFloat(weights[i]);\n            int _469 = base + ((int(joints[i]) + ((_456 < 0.0) ? 256 : 0)) * 3);\n            float _472 = abs(_456);\n            int param = _469;\n            r0 += (fa_pal_texel(param) * _472);\n            int param_1 = _469 + 1;\n            r1 += (fa_pal_texel(param_1) * _472);\n            int param_2 = _469 + 2;\n            r2 += (fa_pal_texel(param_2) * _472);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _439)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _523 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_523 == 0.0)\n            {\n                break;\n            }\n            int _534 = base + (param_6 * 3);\n            total += _523;\n            int param_7 = _534;\n            r0 += (fa_pal_texel(param_7) * _523);\n            int param_8 = _534 + 1;\n            r1 += (fa_pal_texel(param_8) * _523);\n            int param_9 = _534 + 2;\n            r2 += (fa_pal_texel(param_9) * _523);\n        }\n        if ((_439 < 8) && (total > 0.0))\n        {\n            vec4 _572 = vec4(total);\n            r0 /= _572;\n            r1 /= _572;\n            r2 /= _572;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _291 = cross(model[1].xyz, model[2].xyz);\n    float _295 = (dot(model[0].xyz, _291) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_291 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _295, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _295), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _153 = fa_mesh_vs_params[11].x > 0.0;\n    bool _160;\n    if (_153)\n    {\n        _160 = p.w > 0.0;\n    }\n    else\n    {\n        _160 = _153;\n    }\n    if (_160)\n    {\n        vec2 _174 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _175 = p;\n        float _178 = p.w;\n        float _189 = p.w;\n        vec2 _190 = (floor(((_175.xy / vec2(_178)) * _174) + vec2(0.5)) / _174) * _189;\n        p.x = _190.x;\n        p.y = _190.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _202;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _202 = uv * p.w;\n    }\n    else\n    {\n        _202 = uv;\n    }\n    return _202;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _657 = int(fa_skin[1].x);\n    if (_657 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _674 = uintBitsToFloat(weights[i]);\n            int _686 = base + ((int(joints[i]) + ((_674 < 0.0) ? 256 : 0)) * 3);\n            float _689 = abs(_674);\n            int param = _686;\n            r0 += (fa_prev_pal_texel(param) * _689);\n            int param_1 = _686 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _689);\n            int param_2 = _686 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _689);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _657)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _740 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_740 == 0.0)\n            {\n                break;\n            }\n            int _751 = base + (param_6 * 3);\n            total += _740;\n            int param_7 = _751;\n            r0 += (fa_prev_pal_texel(param_7) * _740);\n            int param_8 = _751 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _740);\n            int param_9 = _751 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _740);\n        }\n        if ((_657 < 8) && (total > 0.0))\n        {\n            vec4 _789 = vec4(total);\n            r0 /= _789;\n            r1 /= _789;\n            r2 /= _789;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1099 = fa_pal_texel(param);\n    int _1104 = min(int(_1099.x), 64);\n    int _1108 = int(_1099.y);\n    int _1113 = max(int(_1099.z), 1);\n    int _1117 = int(_1099.w);\n    int _1125 = (1 + (_1117 & 1)) + ((_1117 >> 1) & 1);\n    if (gl_VertexID >= _1108)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1156;\n    for (int i = 0; i < _1104; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1151 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1156 = _1151.xy;\n        }\n        else\n        {\n            _1156 = _1151.zw;\n        }\n        int param_2 = ((int(_1156.x) * _1108) + gl_VertexID) * _1125;\n        int param_3 = _1113;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1156.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1192 = int(fa_skin[0].z);\n    int hp = _1192;\n    if (_1192 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1506 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1506) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1300;\n    if (has_prev)\n    {\n        _1300 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1300 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1315 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1629 = _1315.uv;\n    VertexData param_6 = _1315;\n    vertex(param_6);\n    _1629 = param_6.uv;\n    mat4 _1323 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1330 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1349 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1330;\n    vec4 clip = _1349;\n    vec4 param_7 = _1349;\n    vec4 _1355 = fa_retro_snap(param_7);\n    clip = _1355;\n    vec2 param_8 = _1629;\n    vec4 param_9 = _1355;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1323 * _1330).z;\n    fa_pre_r0 = vec3(_1323[0].x, _1323[1].x, _1323[2].x);\n    fa_pre_r1 = vec3(_1323[0].y, _1323[1].y, _1323[2].y);\n    fa_pre_r2 = vec3(_1323[0].z, _1323[1].z, _1323[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1300)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1330).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1588 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1588;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_147",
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
            "inst_name": "_427",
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
            "inst_name": "_1296",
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
            "inst_name": "_157",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _62 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_62 >> 16) & 255), float((_62 >> 8) & 255), float(_62 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _126 = cross(model[1].xyz, model[2].xyz);\n    float _131 = (dot(model[0].xyz, _126) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_126 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _131, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _131), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_184",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _92 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_92 >> 16) & 255), float((_92 >> 8) & 255), float(_92 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nint fa_morph_header()\n{\n    int _283 = int(fa_skin[0].y);\n    return (_283 == (-2)) ? fa_anim_header : _283;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _293 = fa_morph_header();\n    if (_293 < 0)\n    {\n        return;\n    }\n    int param = _293;\n    vec4 _302 = fa_pal_texel(param);\n    int _308 = min(int(_302.x), 64);\n    int _312 = int(_302.y);\n    int _317 = max(int(_302.z), 1);\n    int _321 = int(_302.w);\n    int _324 = _321 & 1;\n    int _325 = 1 + _324;\n    int _329 = _325 + ((_321 >> 1) & 1);\n    if (gl_VertexID >= _312)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _369;\n    for (int i = 0; i < _308; i++)\n    {\n        int param_1 = (_293 + 1) + (i >> 1);\n        vec4 _364 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _369 = _364.xy;\n        }\n        else\n        {\n            _369 = _364.zw;\n        }\n        int _387 = ((int(_369.x) * _312) + gl_VertexID) * _329;\n        int param_2 = _387;\n        int param_3 = _317;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _369.y);\n        if (shading)\n        {\n            if (_324 != 0)\n            {\n                int param_4 = _387 + 1;\n                int param_5 = _317;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _369.y);\n            }\n            if ((_321 & 2) != 0)\n            {\n                int param_6 = _387 + _325;\n                int param_7 = _317;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _369.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _446 = tangent;\n    vec3 _448 = _446.xyz + dt;\n    tangent.x = _448.x;\n    tangent.y = _448.y;\n    tangent.z = _448.z;\n    bool _462;\n    if (shading)\n    {\n        _462 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _462 = shading;\n    }\n    if (_462)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_321 & 2) != 0)\n        {\n            vec4 _478 = tangent;\n            vec4 _480 = tangent;\n            vec4 _485 = tangent;\n            vec3 _487 = _485.xyz * inversesqrt(max(dot(_478.xyz, _480.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _487.x;\n            tangent.y = _487.y;\n            tangent.z = _487.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _156 = cross(model[1].xyz, model[2].xyz);\n    float _161 = (dot(model[0].xyz, _156) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_156 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _161, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _161), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_214",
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
            "inst_name": "_279",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _256 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _256) & 65535u);\n    return float((weights[i >> 1] >> _256) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _304 = int(fa_skin[1].x);\n    if (_304 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _321 = uintBitsToFloat(weights[i]);\n            int _334 = base + ((int(joints[i]) + ((_321 < 0.0) ? 256 : 0)) * 3);\n            float _337 = abs(_321);\n            int param = _334;\n            r0 += (fa_pal_texel(param) * _337);\n            int param_1 = _334 + 1;\n            r1 += (fa_pal_texel(param_1) * _337);\n            int param_2 = _334 + 2;\n            r2 += (fa_pal_texel(param_2) * _337);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _304)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _388 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_388 == 0.0)\n            {\n                break;\n            }\n            int _399 = base + (param_6 * 3);\n            total += _388;\n            int param_7 = _399;\n            r0 += (fa_pal_texel(param_7) * _388);\n            int param_8 = _399 + 1;\n            r1 += (fa_pal_texel(param_8) * _388);\n            int param_9 = _399 + 2;\n            r2 += (fa_pal_texel(param_9) * _388);\n        }\n        if ((_304 < 8) && (total > 0.0))\n        {\n            vec4 _437 = vec4(total);\n            r0 /= _437;\n            r1 /= _437;\n            r2 /= _437;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _82 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_82 >> 16) & 255), float((_82 >> 8) & 255), float(_82 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _573 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _573;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_203",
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
            "inst_name": "_290",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _282 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _282) & 65535u);\n    return float((weights[i >> 1] >> _282) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _330 = int(fa_skin[1].x);\n    if (_330 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _347 = uintBitsToFloat(weights[i]);\n            int _360 = base + ((int(joints[i]) + ((_347 < 0.0) ? 256 : 0)) * 3);\n            float _363 = abs(_347);\n            int param = _360;\n            r0 += (fa_pal_texel(param) * _363);\n            int param_1 = _360 + 1;\n            r1 += (fa_pal_texel(param_1) * _363);\n            int param_2 = _360 + 2;\n            r2 += (fa_pal_texel(param_2) * _363);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _330)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _414 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_414 == 0.0)\n            {\n                break;\n            }\n            int _425 = base + (param_6 * 3);\n            total += _414;\n            int param_7 = _425;\n            r0 += (fa_pal_texel(param_7) * _414);\n            int param_8 = _425 + 1;\n            r1 += (fa_pal_texel(param_8) * _414);\n            int param_9 = _425 + 2;\n            r2 += (fa_pal_texel(param_9) * _414);\n        }\n        if ((_330 < 8) && (total > 0.0))\n        {\n            vec4 _463 = vec4(total);\n            r0 /= _463;\n            r1 /= _463;\n            r2 /= _463;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _108 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_108 >> 16) & 255), float((_108 >> 8) & 255), float(_108 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nint fa_morph_header()\n{\n    int _542 = int(fa_skin[0].y);\n    return (_542 == (-2)) ? fa_anim_header : _542;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _552 = fa_morph_header();\n    if (_552 < 0)\n    {\n        return;\n    }\n    int param = _552;\n    vec4 _561 = fa_pal_texel(param);\n    int _567 = min(int(_561.x), 64);\n    int _571 = int(_561.y);\n    int _576 = max(int(_561.z), 1);\n    int _580 = int(_561.w);\n    int _583 = _580 & 1;\n    int _584 = 1 + _583;\n    int _588 = _584 + ((_580 >> 1) & 1);\n    if (gl_VertexID >= _571)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _628;\n    for (int i = 0; i < _567; i++)\n    {\n        int param_1 = (_552 + 1) + (i >> 1);\n        vec4 _623 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _628 = _623.xy;\n        }\n        else\n        {\n            _628 = _623.zw;\n        }\n        int _646 = ((int(_628.x) * _571) + gl_VertexID) * _588;\n        int param_2 = _646;\n        int param_3 = _576;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _628.y);\n        if (shading)\n        {\n            if (_583 != 0)\n            {\n                int param_4 = _646 + 1;\n                int param_5 = _576;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _628.y);\n            }\n            if ((_580 & 2) != 0)\n            {\n                int param_6 = _646 + _584;\n                int param_7 = _576;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _628.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _705 = tangent;\n    vec3 _707 = _705.xyz + dt;\n    tangent.x = _707.x;\n    tangent.y = _707.y;\n    tangent.z = _707.z;\n    bool _721;\n    if (shading)\n    {\n        _721 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _721 = shading;\n    }\n    if (_721)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_580 & 2) != 0)\n        {\n            vec4 _737 = tangent;\n            vec4 _739 = tangent;\n            vec4 _744 = tangent;\n            vec3 _746 = _744.xyz * inversesqrt(max(dot(_737.xyz, _739.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _746.x;\n            tangent.y = _746.y;\n            tangent.z = _746.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _171 = cross(model[1].xyz, model[2].xyz);\n    float _176 = (dot(model[0].xyz, _171) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_171 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _176, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _176), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _840 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _840;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_229",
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
            "inst_name": "_316",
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
