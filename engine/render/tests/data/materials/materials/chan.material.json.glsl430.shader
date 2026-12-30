{
  "format": "factoria.shader/1",
  "engine": "0.85.0",
  "template": "e7ab4f46ee1961c80b76735e18c54c746e01f917723be2f71980bbecd0f6cfa0",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "vertexAttributes": [
    "color1",
    "uv1"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _207 = (dot(model[0].xyz, _203) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _207, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _207), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _290 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _451 = _290.uv;\n    VertexData param_6 = _290;\n    vertex(param_6);\n    _451 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _321 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _321;\n    vec4 param_7 = _321;\n    vec4 _324 = fa_retro_snap(param_7);\n    clip = _324;\n    vec2 param_8 = _451;\n    vec4 param_9 = _324;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3((fa_attr_uv1 * fa_mesh_vs_params[10].xy) + fa_mesh_vs_params[10].zw, float(fa_mesh_vs_params[10].x > 0.0));\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5468[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_water_see;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8693;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8693 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8693 = uv;\n    }\n    return _8693;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1700 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1707;\n    if (!_1700)\n    {\n        _1707 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1707 = _1700;\n    }\n    bool _1715;\n    if (!_1707)\n    {\n        _1715 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1715 = _1707;\n    }\n    bool _1722;\n    if (!_1715)\n    {\n        _1722 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1722 = _1715;\n    }\n    bool _1729;\n    if (!_1722)\n    {\n        _1729 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1729 = _1722;\n    }\n    if (_1729)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1739 = vec4(world_pos, 1.0);\n    float _1745 = dot(fa_mesh_fs_params[16], _1739);\n    if (!(_1745 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1767 = vec2(dot(fa_mesh_fs_params[14], _1739), dot(fa_mesh_fs_params[15], _1739)) / vec2(_1745);\n    int _1771 = int(fa_mesh_fs_params[18].x);\n    int _1775 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1775) + clamp(int(floor(((_1767.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1775 - 1)) * _1771)) + clamp(int(floor(((_1767.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1771 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1851 = fa_cluster_texel(param);\n    return ivec2(int(_1851.x), int(_1851.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7435 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7438 = fwidth(_7435);\n    bool _7441 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7448;\n    if (!_7441)\n    {\n        _7448 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7448 = _7441;\n    }\n    if (_7448)\n    {\n        fa_rt_slope = min(1.5 * _7438, 0.100000001490116119384765625 * _7435);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7463 = fa_cluster_lookup(param);\n    fa_cl_slot = _7463.x;\n    fa_cl_local = _7463.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8677 = fa_linear_to_srgb(param);\n        c = _8677;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8685 = fa_srgb_to_linear(param_1);\n            c = _8685;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _626;\n    if (i.front_facing)\n    {\n        _626 = i.world_normal;\n    }\n    else\n    {\n        _626 = -i.world_normal;\n    }\n    vec3 _650 = normalize(i.world_tangent.xyz - (_626 * dot(_626, i.world_tangent.xyz)));\n    vec3 _677 = normalize(((_650 * m.x) + ((cross(_626, _650) * i.world_tangent.w) * m.y)) + (_626 * m.z));\n    vec3 _680;\n    if (i.front_facing)\n    {\n        _680 = _677;\n    }\n    else\n    {\n        _680 = -_677;\n    }\n    return _680;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8839 = fa_tex_fix(param_2, param_3);\n    vec4 _12312 = base_t;\n    _12312.x = _8839.x;\n    _12312.y = _8839.y;\n    _12312.z = _8839.z;\n    base_t = _12312;\n    vec4 _8853 = (_12312 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12026 = i.world_normal;\n    vec2 _12049 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8888 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8888 * 2.0) - vec3(1.0);\n        bool _8895 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8902;\n        if (_8895)\n        {\n            _8902 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8902 = _8895;\n        }\n        if (_8902)\n        {\n            _12049 = m.xy;\n        }\n        else\n        {\n            vec3 _8911 = m;\n            vec2 _8913 = _8911.xy * fa_mesh_fs_params[6].x;\n            vec3 _12320 = _8911;\n            _12320.x = _8913.x;\n            _12320.y = _8913.y;\n            m = _12320;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12320;\n            _12026 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8943 = fa_tex_fix(param_12, param_13);\n    vec4 _12323 = mrt;\n    _12323.x = _8943.x;\n    _12323.y = _8943.y;\n    _12323.z = _8943.z;\n    mrt = _12323;\n    vec4 _8973 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8973.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8984 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _9016 = fa_tex_fix(param_20, param_21);\n    float _12031 = fa_mesh_fs_params[20].x;\n    float _12032 = fa_mesh_fs_params[20].y;\n    float _12035 = fa_mesh_fs_params[20].z;\n    float _12034 = fa_mesh_fs_params[21].w;\n    float _12037 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12031 *= _8984.y;\n            _12032 *= _8984.z;\n            _12034 *= _8973.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12035 *= mrt.x;\n            _12037 *= mrt.w;\n        }\n    }\n    return Surface(_8853.xyz, _8853.w, _12026, clamp(fa_mesh_fs_params[5].x * _8943.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8943.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8984.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9016), _12031, _12032, fa_mesh_fs_params[21].xyz, _12034, _12035, fa_mesh_fs_params[20].w, _12037, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _12049);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1931 = rect.zw - rect.xy;\n    vec2 _1935 = _1931 * atlas;\n    vec2 _1939 = ddx * _1935;\n    vec2 _1943 = ddy * _1935;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1931), clamp(0.5 * log2(max(max(dot(_1939, _1939), dot(_1943, _1943)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1976 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1983;\n    if (!_1976)\n    {\n        _1983 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1983 = _1976;\n    }\n    if (_1983)\n    {\n        return;\n    }\n    vec3 _1989 = dFdx(world_pos);\n    vec3 _1992 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1996 = fa_cluster_texel(param);\n    int _2000 = int(_1996.w);\n    if (_2000 < 1)\n    {\n        return;\n    }\n    int _2010 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2010;\n    vec4 _2014 = fa_light_texel(param_1);\n    vec2 _2017 = _2014.yz;\n    int _2021 = int(_2014.w);\n    int param_2 = _2010 + 1;\n    vec4 _2026 = fa_light_texel(param_2);\n    float _2027 = _2026.x;\n    int _2033 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2037 = int(_1996.z);\n    vec3 _2302;\n    for (int k = 0; k < _2000; k++)\n    {\n        int _2050 = _2037 + k;\n        int param_3 = _2021 + (_2050 >> 2);\n        int _2067 = (_2010 + 2) + (int(fa_light_texel(param_3)[_2050 & 3]) * 7);\n        int param_4 = _2067 + 6;\n        vec4 _2072 = fa_light_texel(param_4);\n        if (((int(_2072.w + 0.5) >> _2033) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2067;\n        vec4 _2087 = fa_light_texel(param_5);\n        int param_6 = _2067 + 1;\n        vec4 _2092 = fa_light_texel(param_6);\n        int param_7 = _2067 + 2;\n        vec4 _2097 = fa_light_texel(param_7);\n        vec3 _2100 = _2087.xyz;\n        float _2105 = dot(_2100, world_pos) + _2087.w;\n        vec3 _2107 = _2092.xyz;\n        float _2112 = dot(_2107, world_pos) + _2092.w;\n        vec3 _2114 = _2097.xyz;\n        float _2119 = dot(_2114, world_pos) + _2097.w;\n        bool _2124 = abs(_2105) > 0.5;\n        bool _2132;\n        if (!_2124)\n        {\n            _2132 = abs(_2112) > 0.5;\n        }\n        else\n        {\n            _2132 = _2124;\n        }\n        bool _2140;\n        if (!_2132)\n        {\n            _2140 = abs(_2119) > 0.5;\n        }\n        else\n        {\n            _2140 = _2132;\n        }\n        if (_2140)\n        {\n            continue;\n        }\n        float _2155 = clamp(dot(geo_normal, normalize(_2114)) * _2072.z, 0.0, 1.0);\n        if (_2155 <= 0.0)\n        {\n            continue;\n        }\n        float _2175 = (clamp((0.5 - abs(_2119)) * 10.0, 0.0, 1.0) * _2155) * _2072.x;\n        vec2 _2183 = vec2(_2105 + 0.5, 0.5 - _2112);\n        vec2 _2193 = vec2(dot(_2100, _1989), dot(_2107, _1989));\n        vec2 _2203 = vec2(dot(_2100, _1992), dot(_2107, _1992));\n        int param_8 = _2067 + 5;\n        vec4 _2208 = fa_light_texel(param_8);\n        int param_9 = _2067 + 3;\n        vec4 _2213 = fa_light_texel(param_9);\n        int param_10 = _2067 + 4;\n        vec4 _2218 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2208.xyz;\n        bool _2228 = _2213.z > _2213.x;\n        if (_2228)\n        {\n            vec4 param_11 = _2213;\n            vec2 param_12 = _2183;\n            vec2 param_13 = _2017;\n            vec2 param_14 = _2193;\n            vec2 param_15 = _2203;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2027 > 0.5) && (_2027 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2254 = fa_dc_to_linear(param_16);\n                vec4 _12127 = tx;\n                _12127.x = _2254.x;\n                _12127.y = _2254.y;\n                _12127.z = _2254.z;\n                tx = _12127;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2175 * tex_a) * _2208.w, 0.0, 1.0)));\n        if (_2218.z > _2218.x)\n        {\n            vec4 param_17 = _2218;\n            vec2 param_18 = _2183;\n            vec2 param_19 = _2017;\n            vec2 param_20 = _2193;\n            vec2 param_21 = _2203;\n            vec4 _2298 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2027 > 1.5)\n            {\n                vec3 param_22 = _2298.xyz;\n                vec3 _2308 = fa_dc_to_srgb(param_22);\n                _2302 = _2308;\n            }\n            else\n            {\n                _2302 = _2298.xyz;\n            }\n            vec3 _2317 = (_2302 * 2.0) - vec3(1.0);\n            vec2 _2322 = _2317.xy * _2072.y;\n            vec3 _2344 = (normalize(_2100) * _2322.x) + (normalize(_2107) * _2322.y);\n            vec3 _2347 = normalize(normal);\n            normal = normalize(mix(_2347, normalize((_2347 * max(_2317.z, 0.0500000007450580596923828125)) + (_2344 - (_2347 * dot(_2347, _2344)))), vec3(clamp(_2175 * (_2228 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9345 = ix < org.x;\n    bool _9354;\n    if (!_9345)\n    {\n        _9354 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9354 = _9345;\n    }\n    bool _9362;\n    if (!_9354)\n    {\n        _9362 = iz < org.y;\n    }\n    else\n    {\n        _9362 = _9354;\n    }\n    bool _9371;\n    if (!_9362)\n    {\n        _9371 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9371 = _9362;\n    }\n    if (_9371)\n    {\n        return 0.0;\n    }\n    int _9381 = ((ix & 31) * 32) + (iz & 31);\n    int _9386 = base + (_9381 >> 2);\n    vec4 _9397 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9386 & 1023, _9386 >> 10), 0);\n    int _9400 = _9381 & 3;\n    float _9404;\n    if (_9400 == 0)\n    {\n        _9404 = _9397.x;\n    }\n    else\n    {\n        float _9412;\n        if (_9400 == 1)\n        {\n            _9412 = _9397.y;\n        }\n        else\n        {\n            float _9420;\n            if (_9400 == 2)\n            {\n                _9420 = _9397.z;\n            }\n            else\n            {\n                _9420 = _9397.w;\n            }\n            _9412 = _9420;\n        }\n        _9404 = _9412;\n    }\n    return float(y < (_9404 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9450 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9455 = _9450.xz - vec2(0.5);\n    vec2 _9458 = floor(_9455);\n    vec2 _9462 = _9455 - _9458;\n    int _9466 = int(_9458.x);\n    int _9470 = int(_9458.y);\n    int _9474 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9482 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9466;\n    int param_1 = _9470;\n    float _9490 = _9450.y;\n    float param_2 = _9490;\n    int param_3 = _9474;\n    ivec2 param_4 = _9482;\n    int _9498 = _9466 + 1;\n    int param_5 = _9498;\n    int param_6 = _9470;\n    float param_7 = _9490;\n    int param_8 = _9474;\n    ivec2 param_9 = _9482;\n    int _9512 = _9470 + 1;\n    int param_10 = _9466;\n    int param_11 = _9512;\n    float param_12 = _9490;\n    int param_13 = _9474;\n    ivec2 param_14 = _9482;\n    int param_15 = _9498;\n    int param_16 = _9512;\n    float param_17 = _9490;\n    int param_18 = _9474;\n    ivec2 param_19 = _9482;\n    float _9542 = _9462.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9542), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9542), _9462.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9132 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9142 = _9132 + vec3(dot(_9132, _9132.yzx + vec3(33.3300018310546875)));\n    return fract((_9142.x + _9142.y) * _9142.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9156 = floor(p);\n    vec2 _9159 = fract(p);\n    vec2 _9167 = (_9159 * _9159) * (vec2(3.0) - (_9159 * 2.0));\n    vec2 _9172 = mod(_9156, vec2(period));\n    vec2 _9179 = mod(_9156 + vec2(1.0), vec2(period));\n    vec2 param = _9172;\n    vec2 param_1 = vec2(_9179.x, _9172.y);\n    float _9191 = _9167.x;\n    vec2 param_2 = vec2(_9172.x, _9179.y);\n    vec2 param_3 = _9179;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9191), mix(fa_hash21(param_2), fa_hash21(param_3), _9191), _9167.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9234 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9234 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9242 = xz * 3.0;\n    vec2 _9248 = mod(floor(_9242), vec2(3840.0));\n    vec2 param = _9248 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9266 = fract(_9242) - vec2(0.5);\n    vec2 param_1 = _9248 + vec2(3.0);\n    vec2 param_2 = _9248 + vec2(29.0);\n    vec2 _9284 = _9266 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9248 + vec2(17.0);\n    float _9296 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9299 = length(_9284);\n    float _9304 = _9299 - (_9296 * 0.3499999940395355224609375);\n    return (_9284 / vec2(max(_9299, 9.9999997473787516355514526367188e-05))) * ((sin(_9304 * 70.0) * (((1.0 - _9296) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9304)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9266.x), abs(_9266.y))))) * _9234);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9558 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9558;\n    float _9562 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9562;\n    float _9566 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9566;\n    if (((_9558 <= 0.0) && (_9562 <= 0.0)) && (_9566 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9584 = 1.0 - fa_shelter(param);\n    float _9586 = wet;\n    float _9587 = _9586 * _9584;\n    wet = _9587;\n    float _9589 = snow;\n    float _9590 = _9589 * _9584;\n    snow = _9590;\n    float _9592 = pud;\n    float _9593 = _9592 * _9584;\n    pud = _9593;\n    if (((_9587 <= 0.0) && (_9590 <= 0.0)) && (_9593 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9608 = s.normal;\n    float _9612 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9608).y);\n    float _9615 = s.metallic;\n    float _9617 = 1.0 - clamp(_9615, 0.0, 1.0);\n    float _9621 = 1.0 - _9612;\n    float _9622 = wet * _9621;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9622) * _9617));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9622);\n    float _9645 = (0.300000011920928955078125 * _9622) * _9617;\n    if (_9645 > s.clearcoat)\n    {\n        s.clearcoat = _9645;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9658;\n    if (pud > 0.0)\n    {\n        _9658 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9658 = 0.0;\n    }\n    if (_9658 > 0.0)\n    {\n        vec2 _9676 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9676 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9676 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9709 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9658) * _9621;\n        if (_9709 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9709));\n            float _9724 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9724 > 0.0)\n            {\n                vec2 param_5 = _9676;\n                float param_6 = _9724;\n                float param_7 = fa_footprint;\n                vec2 _9736 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9736.x, 0.0, _9736.y) * _9709);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9709));\n            s.metallic *= (1.0 - _9709);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9709);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9709);\n            s.clearcoat = max(s.clearcoat, _9709);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9612 * 0.949999988079071044921875));\n    s.metallic *= _9621;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9612);\n    s.clearcoat *= _9621;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5394 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5402 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5405 = int(_5394);\n    int _5408 = int(_5402);\n    float _5418 = _5402 - float(_5408);\n    int _5472 = (_5405 * 9) + _5408;\n    int _5492 = ((_5405 + 1) * 9) + _5408;\n    return mix(mix(_5468[_5472], _5468[_5472 + 1], _5418), mix(_5468[_5492], _5468[_5492 + 1], _5418), _5394 - float(_5405));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11935 = false;\n    float _11936 = 1.0;\n    float _11937 = 1.0;\n    float _11938 = 1.0;\n    float _11939 = 0.0;\n    float _11940 = 0.0;\n    float _11941 = 0.0;\n    float _11942 = 0.0;\n    float _11944 = 1.0;\n    bool _11945 = false;\n    vec3 _11946 = vec3(0.0);\n    float _11947 = 1.0;\n    float _11948 = 1.0;\n    float _11949 = 1.0;\n    float _11950 = 0.0;\n    float _11951 = 0.0;\n    vec3 _11952 = vec3(1.0, 0.0, 0.0);\n    vec3 _11953 = vec3(0.0, 0.0, 1.0);\n    float _11954 = 1.0;\n    float _11955 = 1.0;\n    bool _11956 = false;\n    float _11957 = 0.0;\n    vec3 _11958 = vec3(1.0, 0.0, 0.0);\n    float _11959 = 0.0;\n    float _11960 = 0.0;\n    vec3 _11961 = vec3(1.0);\n    float _11962 = 0.0;\n    float _5552 = clamp(s.specular, 0.0, 1.0);\n    float _5556 = clamp(s.ior, 1.0, 3.0);\n    bool _5561 = (_5552 != 1.0) || (_5556 != 1.5);\n    bool _5570;\n    if (!_5561)\n    {\n        _5570 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5570 = _5561;\n    }\n    if (_5570)\n    {\n        float _5578 = (_5556 - 1.0) / (_5556 + 1.0);\n        f0 = mix(min(vec3(_5578 * _5578) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5552, s.albedo, vec3(metallic));\n        _11936 = mix(_5552, 1.0, metallic);\n        _11935 = true;\n    }\n    float _5605 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5605 > 0.0)\n    {\n        float _5613 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11939 = _5605;\n        _11940 = _5613;\n        float _5620 = _5613 * _5613;\n        _11941 = _5620;\n        _11942 = _5620 * _5620;\n        float _5632 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11944 = _5632;\n        _11937 = 1.0 - (_5605 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5632, 0.0, 1.0), 5.0))));\n        _11935 = true;\n    }\n    vec3 _5651 = max(s.sheen_color, vec3(0.0));\n    float _5660 = max(_5651.x, max(_5651.y, _5651.z));\n    if (_5660 > 0.0)\n    {\n        float _5668 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11945 = true;\n        _11946 = _5651;\n        _11947 = _5668;\n        _11948 = _5668 * _5668;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5668;\n        float _5685 = fa_sheen_albedo(param, param_1);\n        _11950 = _5685;\n        _11949 = 1.0 - min(_5660 * _5685, 1.0);\n        _11935 = true;\n    }\n    _11938 = _11937 * _11949;\n    float _5704 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5704 != 0.0)\n    {\n        vec3 _5719 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5719;\n        if (dot(_5719, _5719) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5731 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5731.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5731.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5731.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5735 = t;\n        vec3 _5736 = normalize(_5735);\n        t = _5736;\n        vec3 _5761 = normalize((_5736 * cos(s.anisotropy_rotation)) + ((cross(n, _5736) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11952 = _5761;\n        _11953 = cross(n, _5761);\n        float _5771 = roughness * roughness;\n        float _5777 = mix(_5771, 1.0, _5704 * _5704);\n        bool _5779 = _5704 > 0.0;\n        _11954 = _5779 ? _5777 : _5771;\n        _11955 = _5779 ? _5771 : _5777;\n        _11951 = _5704;\n        _11935 = true;\n    }\n    float _5796 = clamp(s.hair, 0.0, 1.0);\n    if (_5796 > 0.0)\n    {\n        vec3 _5811 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5811;\n        if (dot(_5811, _5811) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5822 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5822.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5822.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5822.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5826 = t_1;\n        vec3 _5827 = normalize(_5826);\n        t_1 = _5827;\n        vec3 _5836 = cross(n, _5827) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11958 = normalize((t_1 * s.hair_flow.x) + (_5836 * s.hair_flow.y));\n        }\n        else\n        {\n            _11958 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5836 * sin(s.anisotropy_rotation)));\n        }\n        _11956 = true;\n        _11957 = _5796;\n        _11959 = clamp(s.hair_shift, -1.0, 1.0);\n        _11960 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11961 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11962 = clamp(s.hair_wrap, 0.0, 1.0) * _5796;\n        _11935 = true;\n    }\n    return FaLayers(_11935, _11936, _11937, _11938, _11939, _11940, _11941, _11942, i.world_normal, _11944, _11945, _11946, _11947, _11948, _11949, _11950, _11951, _11952, _11953, _11954, _11955, _11956, _11957, _11958, _11959, _11960, _11961, _11962);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4549 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4549;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5205 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5210 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5205 > 0.0005000000237487256526947021484375)\n    {\n        if (_5210)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5205;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5205;\n        }\n    }\n    bool _5261 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5261)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5292 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5292)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5210 || _5261) || _5292)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4569 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4572 = _4569.x;\n    float _4574 = _4569.z;\n    vec2 e = vec2(_4572, _4574);\n    if (_4569.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4574)) * ((_4572 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4572)) * ((_4574 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9825 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9830 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9835 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9840 = fa_light_texel(param_3);\n    bool _9843 = _9840.z < 0.5;\n    bool _9851;\n    if (!_9843)\n    {\n        _9851 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9851 = _9843;\n    }\n    if (_9851)\n    {\n        return vec3(0.0);\n    }\n    float _9858 = max(_9825.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9861 = _9830.xyz;\n    vec3 _9865 = _9825.xyz;\n    vec3 _9869 = (fa_world_pos - _9865) / vec3(_9858);\n    vec3 _9878 = min(_9869 + vec3(0.5), (_9861 - vec3(0.5)) - _9869);\n    float _9887 = min(_9878.x, min(_9878.y, _9878.z));\n    if (!(_9887 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9902 = _9861 - vec3(1.0);\n    vec3 _9903 = clamp(_9869, vec3(0.0), _9902);\n    vec3 _9911 = min(floor(_9903), max(_9861 - vec3(2.0), vec3(0.0)));\n    vec3 _9915 = _9903 - _9911;\n    vec3 _9926 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9858));\n    int _9931 = int(_9835.y + 0.5);\n    float _9936 = 0.3257350027561187744140625 * n.y;\n    float _9940 = 0.3257350027561187744140625 * n.z;\n    float _9944 = 0.3257350027561187744140625 * n.x;\n    float _9951 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9958 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9967 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9974 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9987 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9994 = 8 + int(_9840.w);\n    float _10021;\n    float _10034;\n    float _10048;\n    for (int k = 0; k < _9994; k++)\n    {\n        float _10007 = float(k & 1);\n        float _10011 = float((k >> 1) & 1);\n        float _10015 = float((k >> 2) & 1);\n        if (_10007 > 0.5)\n        {\n            _10021 = _9915.x;\n        }\n        else\n        {\n            _10021 = 1.0 - _9915.x;\n        }\n        if (_10011 > 0.5)\n        {\n            _10034 = _9915.y;\n        }\n        else\n        {\n            _10034 = 1.0 - _9915.y;\n        }\n        if (_10015 > 0.5)\n        {\n            _10048 = _9915.z;\n        }\n        else\n        {\n            _10048 = 1.0 - _9915.z;\n        }\n        float _10058 = (_10021 * _10034) * _10048;\n        if (!(_10058 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10071 = min(_9911 + vec3(_10007, _10011, _10015), _9902);\n        int _10091 = int(((_9835.x + _10071.x) + (_9830.x * (_10071.y + (_9830.y * _10071.z)))) + 0.5);\n        vec2 _10106 = vec2(float(_10091 % _9931) * 10.0, 1024.0 + (float(_10091 / _9931) * 11.0));\n        vec2 param_4 = _10106 + vec2(9.5, 10.5);\n        vec4 _10114 = fa_gi_fetch(param_4);\n        bool _10117 = _10114.y < 0.5;\n        bool _10126;\n        if (!_10117)\n        {\n            _10126 = _10114.x > _9840.y;\n        }\n        else\n        {\n            _10126 = _10117;\n        }\n        if (_10126)\n        {\n            continue;\n        }\n        vec3 _10138 = _9926 - (_9865 + (_10071 * _9858));\n        float _10141 = length(_10138);\n        vec3 _10147 = _10138 / vec3(max(_10141, 9.9999997473787516355514526367188e-05));\n        float _10157 = max(9.9999997473787516355514526367188e-05, (dot(-_10147, n) + 1.0) * 0.5);\n        float w = _10058 * (_10157 * _10157);\n        vec3 param_5 = _10147;\n        vec2 param_6 = (_10106 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10176 = fa_gi_fetch(param_6);\n        float _10183 = _10141 / max(_9835.z, 9.9999997473787516355514526367188e-05);\n        float _10186 = _10176.x;\n        if (_10183 > _10186)\n        {\n            float _10199 = max(_10176.y - (_10186 * _10186), 0.0);\n            float _10204 = _10183 - _10186;\n            float _10213 = _10199 / max(_10199 + (_10204 * _10204), 9.9999999600419720025001879548654e-13);\n            w *= ((_10213 * _10213) * _10213);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10106 + vec2(0.5, 10.5);\n        vec2 param_8 = _10106 + vec2(1.5, 10.5);\n        vec2 param_9 = _10106 + vec2(2.5, 10.5);\n        vec2 param_10 = _10106 + vec2(3.5, 10.5);\n        vec2 param_11 = _10106 + vec2(4.5, 10.5);\n        vec2 param_12 = _10106 + vec2(5.5, 10.5);\n        vec2 param_13 = _10106 + vec2(6.5, 10.5);\n        vec2 param_14 = _10106 + vec2(7.5, 10.5);\n        vec2 param_15 = _10106 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9936)) + (fa_gi_fetch(param_9).xyz * _9940)) + (fa_gi_fetch(param_10).xyz * _9944)) + (fa_gi_fetch(param_11).xyz * _9951)) + (fa_gi_fetch(param_12).xyz * _9958)) + (fa_gi_fetch(param_13).xyz * _9967)) + (fa_gi_fetch(param_14).xyz * _9974)) + (fa_gi_fetch(param_15).xyz * _9987)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9887 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10337;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10337 = _9840.x;\n    }\n    else\n    {\n        _10337 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9835.w * _10337);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10358 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10366;\n    if (_10358)\n    {\n        _10366 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10366 = _10358;\n    }\n    vec4 _10367;\n    if (_10366)\n    {\n        _10367 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10367 = fa_mesh_fs_params[0];\n    }\n    vec3 _10379 = normalize(_10367.xyz - fa_world_pos);\n    int _10384 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10389 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10389) && (k < 8); k++)\n    {\n        int param = _10384 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10379;\n        vec3 _10414 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10419 = param_3 * left;\n        acc += (_10414 * _10419);\n        left -= _10419;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10448 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10448;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10490 = vec4(fa_world_pos, 1.0);\n        vec2 _10509 = vec2(dot(fa_mesh_fs_params[26], _10490), dot(fa_mesh_fs_params[27], _10490)) / vec2(max(dot(fa_mesh_fs_params[28], _10490), 9.9999997473787516355514526367188e-05));\n        float _10518;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10518 = (_10509.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10518 = 0.5 - (_10509.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10509.x * 0.5) + 0.5, _10518) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7405;\n    if (fa_lm.z > 0.5)\n    {\n        _7405 = 0.0;\n    }\n    else\n    {\n        _7405 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7416 = _7405 < 1.0;\n    bool _7422;\n    if (_7416)\n    {\n        int param = li;\n        _7422 = fa_light_baked(param);\n    }\n    else\n    {\n        _7422 = _7416;\n    }\n    return _7422 ? _7405 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7643 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7649;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7649 = normalize(_7643);\n    }\n    else\n    {\n        _7649 = normalize(_7643 - world_pos);\n    }\n    vec3 _7664;\n    if (dot(gn, _7649) < 0.0)\n    {\n        _7664 = -gn;\n    }\n    else\n    {\n        _7664 = gn;\n    }\n    return _7664;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _928 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _941 = (c - (ru * hx)) - p;\n        vec3 _947 = ru * (2.0 * hx);\n        float _953 = max(dot(_947, _947), 9.9999999392252902907785028219223e-09);\n        float _957 = dot(_941, _947);\n        float t = clamp((-_957) / _953, 0.0, 1.0);\n        if (_928)\n        {\n            float _972 = dot(r, _947);\n            float _978 = _953 - (_972 * _972);\n            if (abs(_978) > (9.9999997473787516355514526367188e-06 * _953))\n            {\n                t = clamp(((dot(r, _941) * _972) - _957) / _978, 0.0, 1.0);\n            }\n        }\n        return (p + _941) + (_947 * t);\n    }\n    vec3 q = p;\n    float _1010 = dot(r, axis);\n    bool _1018;\n    if (_928)\n    {\n        _1018 = abs(_1010) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1018 = _928;\n    }\n    if (_1018)\n    {\n        float _1028 = dot(c - p, axis) / _1010;\n        if (_1028 > 0.0)\n        {\n            q = p + (r * _1028);\n        }\n    }\n    vec3 _1041 = q - c;\n    vec2 xy = vec2(dot(_1041, ru), dot(_1041, uu));\n    if (shape > 0.5)\n    {\n        float _1056 = length(xy);\n        if (_1056 > hx)\n        {\n            xy *= (hx / _1056);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _692 = abs(d);\n    float _694 = _692.x;\n    float _696 = _692.y;\n    bool _697 = _694 >= _696;\n    bool _705;\n    if (_697)\n    {\n        _705 = _694 >= _692.z;\n    }\n    else\n    {\n        _705 = _697;\n    }\n    int _706;\n    if (_705)\n    {\n        _706 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _719;\n        if (_696 >= _692.z)\n        {\n            _719 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _719 = (d.z > 0.0) ? 4 : 5;\n        }\n        _706 = _719;\n    }\n    return _706;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _848 = dot(d, right);\n    float _852 = dot(d, up);\n    float _863;\n    if (((_848 * _848) + (_852 * _852)) > 1.0000000133514319600180897396058e-10)\n    {\n        _863 = atan(_852, _848) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _863 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_863 - floor(_863)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1094 = fa_light_base(param);\n    bool _1098 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1094;\n    vec4 _1102 = fa_light_texel(param_1);\n    int param_2 = _1094 + 1;\n    vec4 _1107 = fa_light_texel(param_2);\n    float _1110 = _1107.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1120 = _1098 && (_1110 > 2.5);\n    fa_light_is_area = _1120;\n    bool _1122 = _1110 < 0.5;\n    vec3 l;\n    if (_1122)\n    {\n        l = normalize(_1102.xyz);\n        if (_1098)\n        {\n            int param_3 = _1094 + 6;\n            vec4 _1136 = fa_light_texel(param_3);\n            if (_1136.z > 0.5)\n            {\n                int param_4 = _1094 + 4;\n                vec4 _1146 = fa_light_texel(param_4);\n                int param_5 = _1094 + 5;\n                vec4 _1151 = fa_light_texel(param_5);\n                vec2 param_6 = _1136.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1146.xyz) * _1146.w, (-dot(world_pos, _1151.xyz)) * _1151.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1181 = _1102.xyz;\n        vec3 _1183 = _1181 - world_pos;\n        vec3 to_light = _1183;\n        float _1186 = length(_1183);\n        float reach = _1186;\n        bool front = true;\n        if (_1120)\n        {\n            int param_8 = _1094 + 7;\n            reach = max(_1186 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1094 + 4;\n            vec4 _1210 = fa_light_texel(param_9);\n            int param_10 = _1094 + 5;\n            vec4 _1215 = fa_light_texel(param_10);\n            int param_11 = _1094 + 6;\n            vec4 _1220 = fa_light_texel(param_11);\n            float _1221 = _1220.w;\n            int param_12 = _1094 + 2;\n            vec3 _1228 = normalize(fa_light_texel(param_12).xyz);\n            bool _1230 = _1221 > 1.5;\n            bool _1238;\n            if (!_1230)\n            {\n                _1238 = dot(_1228, to_light) < 0.0;\n            }\n            else\n            {\n                _1238 = _1230;\n            }\n            front = _1238;\n            vec3 r = vec3(0.0);\n            bool _1245 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1256;\n            if (_1245)\n            {\n                _1256 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1256 = _1245;\n            }\n            vec4 _1257;\n            if (_1256)\n            {\n                _1257 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1257 = fa_mesh_fs_params[0];\n            }\n            vec3 _1270 = _1257.xyz - world_pos;\n            bool _1274 = dot(n, n) > 0.5;\n            bool _1282;\n            if (_1274)\n            {\n                _1282 = dot(_1270, _1270) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1282 = _1274;\n            }\n            if (_1282)\n            {\n                r = reflect(-normalize(_1270), normalize(n));\n            }\n            vec3 param_13 = _1181;\n            vec3 param_14 = _1228;\n            vec3 param_15 = _1210.xyz;\n            vec3 param_16 = _1215.xyz;\n            float param_17 = _1210.w;\n            float param_18 = _1215.w;\n            float param_19 = _1221;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1318 = length(to_light);\n        dist = _1318;\n        l = to_light / vec3(max(_1318, 9.9999997473787516355514526367188e-05));\n        float _1332 = reach / max(_1102.w, 0.001000000047497451305389404296875);\n        float _1338 = clamp(1.0 - (_1332 * _1332), 0.0, 1.0);\n        float _1340;\n        if (front)\n        {\n            _1340 = _1338 * _1338;\n        }\n        else\n        {\n            _1340 = 0.0;\n        }\n        atten = _1340;\n        bool _1351 = _1110 < 2.5;\n        if ((_1110 > 1.5) && _1351)\n        {\n            int param_22 = _1094 + 2;\n            vec4 _1359 = fa_light_texel(param_22);\n            float _1369 = _1359.w;\n            int param_23 = _1094 + 3;\n            vec4 _1374 = fa_light_texel(param_23);\n            float _1375 = _1374.x;\n            float cos_inner = _1375;\n            if (_1375 > 1.5)\n            {\n                cos_inner = mix(_1369, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1369, cos_inner, dot(-l, normalize(_1359.xyz)));\n        }\n        if (_1098 && (_1110 < 1.5))\n        {\n            int param_24 = _1094 + 6;\n            vec4 _1399 = fa_light_texel(param_24);\n            if (_1399.z > 0.5)\n            {\n                vec3 _1407 = -to_light;\n                int param_25 = _1094 + 4;\n                int param_26 = _1094 + 5;\n                vec3 _1421 = fa_light_texel(param_25).xyz;\n                vec3 _1425 = fa_light_texel(param_26).xyz;\n                vec3 _1434 = vec3(dot(_1407, _1421), dot(_1407, _1425), dot(_1407, cross(_1421, _1425)));\n                vec3 param_27 = _1434;\n                int _1438 = fa_cube_face(param_27);\n                int param_28 = _1438;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1465 = vec2(dot(_1434, cross(param_29, param_30)), dot(_1434, param_30)) / vec2(max(dot(_1434, param_29), 9.9999997473787516355514526367188e-05));\n                int _1469 = _1438 / 3;\n                vec2 param_31 = _1399.xy + (vec2(float(_1438 - (_1469 * 3)), float(_1469)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1465.x), 0.5 - (0.5 * _1465.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1094 + 7;\n            vec4 _1499 = fa_light_texel(param_33);\n            if (_1499.z > 0.5)\n            {\n                int param_34 = _1094 + 2;\n                int param_35 = _1094 + 4;\n                int param_36 = _1094 + 5;\n                vec2 param_37 = _1499.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1098 && _1351)\n            {\n                int param_42 = _1094 + 6;\n                vec4 _1546 = fa_light_texel(param_42);\n                int param_43 = _1094 + 7;\n                vec4 _1551 = fa_light_texel(param_43);\n                bool _1554 = _1546.z > 0.5;\n                bool _1561;\n                if (!_1554)\n                {\n                    _1561 = _1551.z > 0.5;\n                }\n                else\n                {\n                    _1561 = _1554;\n                }\n                if (_1561)\n                {\n                    int param_44 = _1094 + 2;\n                    vec4 _1568 = fa_light_texel(param_44);\n                    vec3 _1572 = normalize(_1568.xyz);\n                    int param_45 = _1094 + 4;\n                    vec4 _1577 = fa_light_texel(param_45);\n                    int param_46 = _1094 + 5;\n                    vec4 _1582 = fa_light_texel(param_46);\n                    if (_1554)\n                    {\n                        vec3 _1590 = -to_light;\n                        float _1597 = _1568.w;\n                        float _1613 = 0.5 / max(dot(_1590, _1572) * (sqrt(max(1.0 - (_1597 * _1597), 0.0)) / max(_1597, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1546.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1590, _1577.xyz) * _1613), 0.5 - (dot(_1590, _1582.xyz) * _1613));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1551.z > 0.5)\n                    {\n                        vec2 param_49 = _1551.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1572;\n                        vec3 param_52 = _1577.xyz;\n                        vec3 param_53 = _1582.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11923 = _1107.xyz * atten;\n    if (_1098)\n    {\n        _11923 *= fa_light_tint;\n    }\n    int _1682;\n    if (_1122)\n    {\n        _1682 = 0;\n    }\n    else\n    {\n        _1682 = ((_1110 > 1.5) && (_1110 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11923, atten, 1.0, dist, _1682);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2426;\n    if (i == 0)\n    {\n        _2426 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2442;\n        if (i == 1)\n        {\n            _2442 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2450;\n            if (i == 2)\n            {\n                _2450 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2450 = fa_shadows[24].w;\n            }\n            _2442 = _2450;\n        }\n        _2426 = _2442;\n    }\n    return _2426;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2483 = fa_shadow_depth(param, param_1);\n    float _2487;\n    if (conv.x < 0.5)\n    {\n        _2487 = _2483;\n    }\n    else\n    {\n        _2487 = (conv.y * conv.z) / (conv.z - (_2483 * (conv.z - conv.y)));\n    }\n    return _2487;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2387;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2387 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2387 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2387, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2533 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2539 = vec2(cos(_2533), sin(_2533));\n    vec2 dir = _2539;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2548;\n        if (k < 0.0)\n        {\n            _2548 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2548 = k;\n        }\n        float _2567 = clamp((_2548 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2586 = sqrt((float(i) + 0.5) * 0.0625) * _2567;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2586));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2600 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2600 < (zr - (_2586 * plane)))\n            {\n                sum += _2600;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2628 = sum / cnt;\n        float _2638;\n        if (k < 0.0)\n        {\n            _2638 = (-k) / max(_2628, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2638 = k;\n        }\n        radius = clamp(((max(zr - _2628, 0.0) * unit) * _2638) / texel_m, 1.5, 16.0);\n        dir = _2539;\n    }\n    float lit = 0.0;\n    int _2664 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2664; i_1++)\n    {\n        float _2683 = sqrt((float(i_1) + 0.5) / float(_2664)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2683));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2683 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2664);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2729 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2734 = clamp(dot(n, l), 0.0, 1.0);\n    float _2740 = sqrt(1.0 - (_2734 * _2734));\n    float _2748 = min(_2740 / max(_2734, 0.20000000298023223876953125), 4.0);\n    float _2753;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2753 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2753 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2778 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2753 * _2740)), 1.0);\n    float _2785 = _2778.x;\n    bool _2788 = _2785 < fa_shadows[ci * 1 + 16].x;\n    bool _2797;\n    if (!_2788)\n    {\n        _2797 = _2785 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2797 = _2788;\n    }\n    bool _2806;\n    if (!_2797)\n    {\n        _2806 = _2778.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2806 = _2797;\n    }\n    bool _2815;\n    if (!_2806)\n    {\n        _2815 = _2778.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2815 = _2806;\n    }\n    bool _2822;\n    if (!_2815)\n    {\n        _2822 = _2778.z > 1.0;\n    }\n    else\n    {\n        _2822 = _2815;\n    }\n    if (_2822)\n    {\n        return -1.0;\n    }\n    float _2830;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2830 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2830 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2778.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2778.z - ((_2830 * (1.0 + (0.5 * _2748))) / _2729);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2729;\n    float param_5 = _2729 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2748, 3.0)) * 0.5) / _2729;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3208 = int(fa_shadows[25].x + 0.5);\n    if (_3208 < 1)\n    {\n        return 1.0;\n    }\n    float _3223 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3208 - 1;\n    if (_3223 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3235 = _3208 > 1;\n    bool _3242;\n    if (_3235)\n    {\n        _3242 = _3223 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3242 = _3235;\n    }\n    if (_3242)\n    {\n        ci = 1;\n    }\n    bool _3246 = _3208 > 2;\n    bool _3253;\n    if (_3246)\n    {\n        _3253 = _3223 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3253 = _3246;\n    }\n    if (_3253)\n    {\n        ci = 2;\n    }\n    bool _3257 = _3208 > 3;\n    bool _3264;\n    if (_3257)\n    {\n        _3264 = _3223 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3264 = _3257;\n    }\n    if (_3264)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3275 = min(_3208, 4);\n    float _3316;\n    for (int c = ci; c < _3275; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3295 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3295;\n            break;\n        }\n        if (_3295 < 0.0)\n        {\n            continue;\n        }\n        s = _3295;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3316 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3316 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3335 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3316, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3223 - (fa_shadow_split_at(param_7) - _3335)) / _3335, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3367;\n        if ((ci + 1) < _3208)\n        {\n            _3367 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3367 = 1.0;\n        }\n        s = mix(s, _3367, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _3493 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3499;\n    if (_3493)\n    {\n        _3499 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3499 = _3493;\n    }\n    if (_3499)\n    {\n        float _3513 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3521 = vec4(fa_world_pos, 1.0);\n        float _3527 = dot(fa_mesh_fs_params[28], _3521);\n        if (_3527 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3546 = vec2(dot(fa_mesh_fs_params[26], _3521), dot(fa_mesh_fs_params[27], _3521)) / vec2(_3527);\n            float _3551 = (_3546.x * 0.5) + 0.5;\n            float _3555;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3555 = (_3546.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3555 = 0.5 - (_3546.y * 0.5);\n            }\n            bool _3571 = _3551 >= 0.0;\n            bool _3577;\n            if (_3571)\n            {\n                _3577 = _3551 < 1.0;\n            }\n            else\n            {\n                _3577 = _3571;\n            }\n            bool _3583;\n            if (_3577)\n            {\n                _3583 = _3555 >= 0.0;\n            }\n            else\n            {\n                _3583 = _3577;\n            }\n            bool _3589;\n            if (_3583)\n            {\n                _3589 = _3555 < 1.0;\n            }\n            else\n            {\n                _3589 = _3583;\n            }\n            if (_3589)\n            {\n                ivec2 _3605 = clamp(ivec2(vec2(_3551, _3555) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _3613 = texelFetch(fa_screen_tex_fa_shadow_smp, _3605, 0);\n                bool _3616 = _3613.w > 0.5;\n                bool _3632;\n                if (_3616)\n                {\n                    _3632 = abs(_3513 - _3613.x) <= (((0.00200000009499490261077880859375 * _3513) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3632 = _3616;\n                }\n                if (_3632)\n                {\n                    rt_hit = true;\n                    rt_vis = _3613.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _3652 = texelFetch(fa_screen_tex_fa_shadow_smp, _3605 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _3653 = _3652.x;\n                        if (_3653 < 16777214.0)\n                        {\n                            float param = _3653;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3666 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _3666)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3);\n    }\n    if (rt_hit)\n    {\n        float _3684;\n        if (_3666)\n        {\n            _3684 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3684 = rt_vis;\n        }\n        return _3684;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _3702 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _3709 = texelFetch(fa_screen_tex_fa_shadow_smp, _3702, 0);\n    bool _3712 = _3709.w > 0.5;\n    bool _3722;\n    if (_3712)\n    {\n        _3722 = abs(d - _3709.x) <= tol;\n    }\n    else\n    {\n        _3722 = _3712;\n    }\n    if (_3722)\n    {\n        best = min(best, mod(floor(_3709.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3702;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2888 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2895;\n    if (!_2888)\n    {\n        _2895 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2895 = _2888;\n    }\n    if (_2895)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2908 = fa_light_texel(param);\n    float _2909 = _2908.x;\n    if (_2909 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2918 = int(_2909 + 0.5);\n    int param_1 = _2918;\n    vec4 _2922 = fa_light_texel(param_1);\n    int param_2 = _2918 + 1;\n    vec4 _2927 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2930 = _2922.y;\n    if (_2930 > 0.0)\n    {\n        float _2947 = 1.0 - smoothstep(0.75 * _2930, _2930, length(world - fa_shadows[27].xyz));\n        fade = _2947;\n        if (_2947 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2922.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2971 = (_2918 + 2) + (face * 6);\n    int param_4 = _2971;\n    int param_5 = _2971 + 1;\n    int param_6 = _2971 + 3;\n    vec4 _2985 = fa_light_texel(param_6);\n    int param_7 = _2971 + 4;\n    vec4 _2990 = fa_light_texel(param_7);\n    int param_8 = _2971 + 5;\n    vec4 _2995 = fa_light_texel(param_8);\n    float _3007 = _2995.x * max(dot(_2985, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3012 = clamp(dot(n, l), 0.0, 1.0);\n    float _3035 = clamp(dot(n, _2985.xyz), -1.0, 1.0);\n    float _3054 = min(sqrt(1.0 - (_3035 * _3035)) / max(abs(dot(n, world - lpos)) / max(dot(_2985, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3057 = _2927.y;\n    float _3059;\n    if (_3057 > 0.0)\n    {\n        _3059 = _3057;\n    }\n    else\n    {\n        _3059 = 1.5 * _3007;\n    }\n    vec4 _3079 = vec4(world + (n * (_3059 * sqrt(1.0 - (_3012 * _3012)))), 1.0);\n    float _3083 = dot(_2985, _3079);\n    float _3086 = _2995.y;\n    if (_3083 < _3086)\n    {\n        return 1.0;\n    }\n    vec2 _3101 = vec2(dot(fa_light_texel(param_4), _3079), dot(fa_light_texel(param_5), _3079)) / vec2(_3083);\n    float _3103 = _3101.x;\n    bool _3106 = _3103 < _2990.x;\n    bool _3115;\n    if (!_3106)\n    {\n        _3115 = _3103 > _2990.z;\n    }\n    else\n    {\n        _3115 = _3106;\n    }\n    bool _3124;\n    if (!_3115)\n    {\n        _3124 = _3101.y < _2990.y;\n    }\n    else\n    {\n        _3124 = _3115;\n    }\n    bool _3133;\n    if (!_3124)\n    {\n        _3133 = _3101.y > _2990.w;\n    }\n    else\n    {\n        _3133 = _3124;\n    }\n    if (_3133)\n    {\n        return 1.0;\n    }\n    float _3139 = _2927.x;\n    float _3141;\n    if (_3139 > 0.0)\n    {\n        _3141 = _3139;\n    }\n    else\n    {\n        _3141 = 1.5 * _3007;\n    }\n    vec2 param_9 = _3101;\n    vec4 param_10 = _2990;\n    float param_11 = _3083 - (_3141 * (1.0 + (0.5 * _3054)));\n    float param_12 = _3007;\n    float param_13 = 1.0;\n    float param_14 = _2995.z * 0.25;\n    float param_15 = (_3007 * min(_3054, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3086, _2995.z);\n    int param_17 = int(_2922.z + 0.5);\n    float param_18 = _2922.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4086 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4092;\n    if (_4086)\n    {\n        _4092 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4092 = _4086;\n    }\n    bool _4098;\n    if (_4092)\n    {\n        _4098 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4098 = _4092;\n    }\n    if (_4098)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4110 = fa_light_texel(param);\n        float _4111 = _4110.z;\n        if (_4111 > 0.5)\n        {\n            traced = true;\n            float _4124 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4129 = fa_rt_slope;\n            float _4130 = ((0.00200000009499490261077880859375 * _4124) + 0.00999999977648258209228515625) + _4129;\n            vec4 _4136 = vec4(world, 1.0);\n            float _4141 = dot(fa_mesh_fs_params[28], _4136);\n            if (_4141 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4158 = vec2(dot(fa_mesh_fs_params[26], _4136), dot(fa_mesh_fs_params[27], _4136)) / vec2(_4141);\n                float _4163 = (_4158.x * 0.5) + 0.5;\n                float _4167;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4167 = (_4158.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4167 = 0.5 - (_4158.y * 0.5);\n                }\n                bool _4183 = _4163 >= 0.0;\n                bool _4189;\n                if (_4183)\n                {\n                    _4189 = _4163 < 1.0;\n                }\n                else\n                {\n                    _4189 = _4183;\n                }\n                bool _4195;\n                if (_4189)\n                {\n                    _4195 = _4167 >= 0.0;\n                }\n                else\n                {\n                    _4195 = _4189;\n                }\n                bool _4201;\n                if (_4195)\n                {\n                    _4201 = _4167 < 1.0;\n                }\n                else\n                {\n                    _4201 = _4195;\n                }\n                if (_4201)\n                {\n                    ivec2 _4208 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4219 = clamp(ivec2(vec2(_4163, _4167) * fa_mesh_fs_params[24].zw), ivec2(0), _4208 - ivec2(1));\n                    bool _4222 = _4111 < 1.5;\n                    float _4223;\n                    if (_4222)\n                    {\n                        _4223 = 1.0;\n                    }\n                    else\n                    {\n                        _4223 = (_4111 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4237 = texelFetch(fa_screen_tex_fa_shadow_smp, _4219, 0);\n                    bool _4240 = _4237.w > 0.5;\n                    bool _4250;\n                    if (_4240)\n                    {\n                        _4250 = abs(_4124 - _4237.x) <= _4130;\n                    }\n                    else\n                    {\n                        _4250 = _4240;\n                    }\n                    if (_4250)\n                    {\n                        best = mod(floor(_4237.z / _4223), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _4219;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4219 + ivec2(-1);\n                        ivec2 param_2 = _4208;\n                        float param_3 = _4124;\n                        float param_4 = _4130;\n                        float param_5 = _4223;\n                        float param_6 = best;\n                        float _4275 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4275;\n                        ivec2 param_7 = _4219 + ivec2(0, -1);\n                        ivec2 param_8 = _4208;\n                        float param_9 = _4124;\n                        float param_10 = _4130;\n                        float param_11 = _4223;\n                        float param_12 = _4275;\n                        float _4289 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4289;\n                        ivec2 param_13 = _4219 + ivec2(1, -1);\n                        ivec2 param_14 = _4208;\n                        float param_15 = _4124;\n                        float param_16 = _4130;\n                        float param_17 = _4223;\n                        float param_18 = _4289;\n                        float _4303 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4303;\n                        ivec2 param_19 = _4219 + ivec2(-1, 0);\n                        ivec2 param_20 = _4208;\n                        float param_21 = _4124;\n                        float param_22 = _4130;\n                        float param_23 = _4223;\n                        float param_24 = _4303;\n                        float _4317 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4317;\n                        ivec2 param_25 = _4219 + ivec2(1, 0);\n                        ivec2 param_26 = _4208;\n                        float param_27 = _4124;\n                        float param_28 = _4130;\n                        float param_29 = _4223;\n                        float param_30 = _4317;\n                        float _4331 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4331;\n                        ivec2 param_31 = _4219 + ivec2(-1, 1);\n                        ivec2 param_32 = _4208;\n                        float param_33 = _4124;\n                        float param_34 = _4130;\n                        float param_35 = _4223;\n                        float param_36 = _4331;\n                        float _4345 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4345;\n                        ivec2 param_37 = _4219 + ivec2(0, 1);\n                        ivec2 param_38 = _4208;\n                        float param_39 = _4124;\n                        float param_40 = _4130;\n                        float param_41 = _4223;\n                        float param_42 = _4345;\n                        float _4359 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4359;\n                        ivec2 param_43 = _4219 + ivec2(1);\n                        ivec2 param_44 = _4208;\n                        float param_45 = _4124;\n                        float param_46 = _4130;\n                        float param_47 = _4223;\n                        float param_48 = _4359;\n                        float _4373 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4373;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _4392 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_4208.x, 0), 0);\n                        float _4396;\n                        if (_4222)\n                        {\n                            _4396 = _4392.y;\n                        }\n                        else\n                        {\n                            float _4404;\n                            if (_4111 < 2.5)\n                            {\n                                _4404 = _4392.z;\n                            }\n                            else\n                            {\n                                _4404 = _4392.w;\n                            }\n                            _4396 = _4404;\n                        }\n                        if (_4396 < 16777214.0)\n                        {\n                            float param_49 = _4396;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4423 = !traced;\n    bool _4430;\n    if (!_4423)\n    {\n        _4430 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4430 = _4423;\n    }\n    if (_4430)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6581 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6588;\n    if (!_6581)\n    {\n        _6588 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6588 = _6581;\n    }\n    if (_6588)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6601 = fa_light_texel(param);\n    float _6602 = _6601.y;\n    float len = _6602;\n    if (_6602 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6612 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6620;\n    if (_6612)\n    {\n        _6620 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6620 = _6612;\n    }\n    vec4 _6621;\n    if (_6620)\n    {\n        _6621 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6621 = fa_mesh_fs_params[0];\n    }\n    float _6632 = length(world - _6621.xyz);\n    float _6641 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6632);\n    if (_6641 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6647 = len;\n    float _6650 = min(_6647, 0.89999997615814208984375 * dist);\n    len = _6650;\n    float _6655 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6632);\n    float _6660 = _6655 + (0.5 * _6650);\n    vec3 _6666 = world + (gn * _6655);\n    float _6668 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6729;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6683 = (float(k) + _6668) * 0.083333335816860198974609375;\n        vec3 _6691 = _6666 + (l * (_6683 * len));\n        vec4 _6697 = vec4(_6691, 1.0);\n        float _6702 = dot(fa_mesh_fs_params[28], _6697);\n        if (_6702 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6720 = vec2(dot(fa_mesh_fs_params[26], _6697), dot(fa_mesh_fs_params[27], _6697)) / vec2(_6702);\n        float _6724 = _6720.x * 0.5;\n        float _6725 = _6724 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6729 = (_6720.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6729 = 0.5 - (_6720.y * 0.5);\n        }\n        bool _6745 = _6725 < 0.0;\n        bool _6752;\n        if (!_6745)\n        {\n            _6752 = _6725 >= 1.0;\n        }\n        else\n        {\n            _6752 = _6745;\n        }\n        bool _6759;\n        if (!_6752)\n        {\n            _6759 = _6729 < 0.0;\n        }\n        else\n        {\n            _6759 = _6752;\n        }\n        bool _6766;\n        if (!_6759)\n        {\n            _6766 = _6729 >= 1.0;\n        }\n        else\n        {\n            _6766 = _6759;\n        }\n        if (_6766)\n        {\n            break;\n        }\n        vec4 _6790 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6725, _6729) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6790.w < 0.5)\n        {\n            continue;\n        }\n        float _6808 = (dot(fa_mesh_fs_params[29].xyz, _6691) + fa_mesh_fs_params[29].w) - _6790.x;\n        if ((_6808 > _6655) && (_6808 < _6660))\n        {\n            occ = max(occ, (1.0 - (_6683 * _6683)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6725, 0.5 - _6724), min(_6729, 1.0 - _6729))));\n        }\n    }\n    return 1.0 - (occ * _6641);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7489 = fa_baked_keep(param);\n    if (_7489 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7515 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12006 = _7515.color;\n    float _12007 = _7515.attenuation;\n    float _12008 = _7515.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7518 = _7515.type == 0;\n    if (_7518 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7515.direction;\n        float _7529 = fa_shadow_factor(param_5, param_6);\n        _12008 = _7529;\n        _12006 = (_12006 * _7529) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7542 = _7515.type != 0;\n        bool _7548;\n        if (_7542)\n        {\n            _7548 = _12007 > 0.0;\n        }\n        else\n        {\n            _7548 = _7542;\n        }\n        if (_7548)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7515.direction;\n            float _7567 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12008 = _7567;\n            _12006 = (_12006 * _7567) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7582 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7588;\n    if (_7582)\n    {\n        _7588 = _12007 > 0.0;\n    }\n    else\n    {\n        _7588 = _7582;\n    }\n    if (_7588)\n    {\n        float _7595;\n        if (_7518)\n        {\n            _7595 = 1000000000.0;\n        }\n        else\n        {\n            _7595 = _7515._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7515.direction;\n        float param_18 = _7595;\n        float _7613 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12008 *= _7613;\n        _12006 *= _7613;\n    }\n    float _7626 = _12007;\n    float _7627 = _7626 * _7489;\n    _12007 = _7627;\n    vec3 _7631 = _12006;\n    vec3 _7632 = _7631 * _7489;\n    _12006 = _7632;\n    return LightSample(_7515.direction, _7632, _7627, _12008, _7515._distance, _7515.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7703 = v - (n * dot(v, n));\n    vec3 t = _7703;\n    float _7707 = dot(_7703, _7703);\n    float l2 = _7707;\n    if (_7707 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7717;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7717 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7717 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7717;\n        l2 = dot(_7717, _7717);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _8104;\n    if ((j == 0) || (j == 7))\n    {\n        _8104 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8114;\n        if ((j == 3) || (j == 4))\n        {\n            _8114 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8114 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8104 = _8114;\n    }\n    float _8135;\n    if ((j == 1) || (j == 2))\n    {\n        _8135 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8144;\n        if ((j == 5) || (j == 6))\n        {\n            _8144 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8144 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8135 = _8144;\n    }\n    return (pc + (ex * _8104)) + (ey * _8135);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7752 = dot(a, a);\n    float _7756 = dot(b, b);\n    if ((_7752 < 1.0000000195414813782625560981111e-24) || (_7756 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7770 = a * inversesqrt(_7752);\n    vec3 _7775 = b * inversesqrt(_7756);\n    float _7779 = dot(_7770, _7775);\n    float _7782 = abs(_7779);\n    float g = (((((((((((0.0416471660137176513671875 * _7782) - 0.1924748718738555908203125) * _7782) + 0.4179156124591827392578125) * _7782) - 0.616057217121124267578125) * _7782) + 0.777722418308258056640625) * _7782) - 0.999542415142059326171875) * _7782) + 1.570791721343994140625;\n    if (_7779 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7779 * _7779), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7770, _7775) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7839 = a.z > 0.0;\n    bool _7843 = b.z > 0.0;\n    if (_7839 && _7843)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7839 != _7843)\n        {\n            vec3 _7878 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7878.z = 0.0;\n            if (_7839)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7878;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7878;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7878;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7878;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7927 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7953 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7979 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _8005 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7927;\n    vec3 param_1 = _7953;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7953;\n    vec3 param_7 = _7979;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7979;\n    vec3 param_13 = _8005;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _8005;\n    vec3 param_19 = _7927;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _8173 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _8191;\n    for (int k = 0; k < (2 * _8173); k++)\n    {\n        bool _8188 = k >= _8173;\n        if (_8188)\n        {\n            _8191 = k - _8173;\n        }\n        else\n        {\n            _8191 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_8173 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8237 = 2 * _8191;\n            int param_4 = _8237 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8237 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8237 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _8274 = bvec4(_8188);\n        vec4 param_16 = vec4(_8274.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _8274.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _8274.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _8274.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _8285 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8188)\n        {\n            vec2 _12289 = sum;\n            _12289.y = _12289.y + _8285;\n            sum = _12289;\n        }\n        else\n        {\n            vec2 _12292 = sum;\n            _12292.x = _12292.x + _8285;\n            sum = _12292;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8309 = fa_light_base(param);\n    int param_1 = _8309;\n    int param_2 = _8309 + 1;\n    int param_3 = _8309 + 2;\n    int param_4 = _8309 + 4;\n    vec4 _8331 = fa_light_texel(param_4);\n    int param_5 = _8309 + 5;\n    vec4 _8336 = fa_light_texel(param_5);\n    int param_6 = _8309 + 6;\n    vec4 _8341 = fa_light_texel(param_6);\n    float _8342 = _8341.w;\n    vec3 _8347 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8349 = _8342 < 1.5;\n    bool _8356;\n    if (_8349)\n    {\n        _8356 = dot(normalize(fa_light_texel(param_3).xyz), _8347) >= 0.0;\n    }\n    else\n    {\n        _8356 = _8349;\n    }\n    if (_8356)\n    {\n        return vec3(0.0);\n    }\n    bool _8365 = (_8342 > 0.5) && _8349;\n    float _8369 = _8365 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8372 = _8331.xyz;\n    float _8374 = _8331.w;\n    vec3 _8380 = _8336.xyz;\n    float _8382 = _8336.w;\n    vec3 up = _8380 * (_8382 * _8369);\n    float _8388;\n    if (_8365)\n    {\n        _8388 = (3.1415927410125732421875 * _8374) * _8374;\n    }\n    else\n    {\n        _8388 = (4.0 * _8374) * _8382;\n    }\n    if (_8342 > 1.5)\n    {\n        vec3 _8414 = cross(_8372, -_8347);\n        vec3 perp = _8414;\n        float _8418 = dot(_8414, _8414);\n        vec3 _8421;\n        if (_8418 > 1.0000000133514319600180897396058e-10)\n        {\n            _8421 = perp * inversesqrt(_8418);\n        }\n        else\n        {\n            _8421 = _8380;\n        }\n        perp = _8421;\n        up = _8421 * _8382;\n    }\n    float _8442 = max(_8388, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8452 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8452;\n    vec3 param_10 = n;\n    vec3 param_11 = _8347;\n    vec3 param_12 = _8452;\n    vec3 param_13 = n;\n    vec3 param_14 = _8372 * (_8374 * _8369);\n    vec3 param_15 = _8452;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8483 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8483;\n    vec2 param_21 = _8483 + vec2(64.0, 0.0);\n    vec4 _8493 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8342;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8505 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8505.x) + (((f0 * _8493.x) + ((vec3(f90) - f0) * _8493.y)) * _8505.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_8347, _8347)) + _8442) / _8442) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6192 = 1.0 / alpha;\n    return ((2.0 + _6192) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6192)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _6227 = max(dot(L.nc, l), 0.0);\n    float _6233 = max(dot(L.nc, h), 0.0);\n    float _6242 = ((_6233 * _6233) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6242) * _6242)) * (0.5 / max(mix((2.0 * _6227) * L.coat_ndv, _6227 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6227)) * _6227;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8542;\n    if (L.sheen_on)\n    {\n        _8542 = L.sheen_scale;\n    }\n    else\n    {\n        _8542 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8542);\n    vec3 _8555 = normalize(l + v);\n    int param = li;\n    vec3 _8566 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8575 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8555), 0.0);\n        float param_3 = _8575;\n        float param_4 = ndv;\n        result += ((L.sheen * _8566) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8575)) * _8575) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8555;\n        float param_8 = max(dot(v, _8555), 0.0);\n        result += (_8566 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6095 = tdh / at;\n    float _6099 = bdh / ab;\n    float _6111 = ((_6095 * _6095) + (_6099 * _6099)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6111) * _6111);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _6295 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6299 = max(_6295 * 0.25, 1.0);\n    float _6321 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6325 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6321) * pow(sqrt(max(1.0 - (_6321 * _6321), 0.0)), _6295)) * (_6295 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6325) * pow(sqrt(max(1.0 - (_6325 * _6325), 0.0)), _6299)) * (_6299 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6372 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6385 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6451 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6451) * _6451);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6385 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6372);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6385;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6385 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6372, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6372));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _3743 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _3750 = texelFetch(fa_screen_tex_fa_shadow_smp, _3743, 0);\n    float _3756 = abs(d - _3750.x);\n    if ((_3750.w > 0.5) && (_3756 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _3756;\n        fa_rt_many_px = _3743;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _3773 = vec4(world, 1.0);\n    vec2 _3792 = vec2(dot(fa_mesh_fs_params[26], _3773), dot(fa_mesh_fs_params[27], _3773)) / vec2(max(dot(fa_mesh_fs_params[28], _3773), 9.9999997473787516355514526367188e-05));\n    float _3801;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _3801 = (_3792.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _3801 = 0.5 - (_3792.y * 0.5);\n    }\n    ivec2 _3819 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _3830 = clamp(ivec2(vec2((_3792.x * 0.5) + 0.5, _3801) * fa_mesh_fs_params[24].zw), ivec2(0), _3819 - ivec2(1));\n    float _3839 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _3830;\n    ivec2 param_1 = _3819;\n    float param_2 = _3839;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _3839)))\n    {\n        ivec2 param_3 = _3830 + ivec2(-1, 0);\n        ivec2 param_4 = _3819;\n        float param_5 = _3839;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _3830 + ivec2(1, 0);\n        ivec2 param_7 = _3819;\n        float param_8 = _3839;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _3830 + ivec2(0, -1);\n        ivec2 param_10 = _3819;\n        float param_11 = _3839;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _3830 + ivec2(0, 1);\n        ivec2 param_13 = _3819;\n        float param_14 = _3839;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _3830 + ivec2(-1);\n        ivec2 param_16 = _3819;\n        float param_17 = _3839;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _3830 + ivec2(1, -1);\n        ivec2 param_19 = _3819;\n        float param_20 = _3839;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _3830 + ivec2(-1, 1);\n        ivec2 param_22 = _3819;\n        float param_23 = _3839;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _3830 + ivec2(1);\n        ivec2 param_25 = _3819;\n        float param_26 = _3839;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _3830 + ivec2(-2, 0);\n        ivec2 param_28 = _3819;\n        float param_29 = _3839;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _3830 + ivec2(2, 0);\n        ivec2 param_31 = _3819;\n        float param_32 = _3839;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _3830 + ivec2(0, -2);\n        ivec2 param_34 = _3819;\n        float param_35 = _3839;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _3830 + ivec2(0, 2);\n        ivec2 param_37 = _3819;\n        float param_38 = _3839;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _3830 + ivec2(-2);\n        ivec2 param_40 = _3819;\n        float param_41 = _3839;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _3830 + ivec2(2, -2);\n        ivec2 param_43 = _3819;\n        float param_44 = _3839;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _3830 + ivec2(-2, 2);\n        ivec2 param_46 = _3819;\n        float param_47 = _3839;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _3830 + ivec2(2);\n        ivec2 param_49 = _3819;\n        float param_50 = _3839;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _3830 + ivec2(-3, 0);\n        ivec2 param_52 = _3819;\n        float param_53 = _3839;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _3830 + ivec2(3, 0);\n        ivec2 param_55 = _3819;\n        float param_56 = _3839;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _3830 + ivec2(0, -3);\n        ivec2 param_58 = _3819;\n        float param_59 = _3839;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _3830 + ivec2(0, 3);\n        ivec2 param_61 = _3819;\n        float param_62 = _3839;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _4054 = _3819.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _4054, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_4054, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5358 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5361 = _5358.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5361 * _5361, exp2((-9.27999973297119140625) * ndv)) * _5361) + _5358.y)) + _5358.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4789 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4796 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4803 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4809 = dot(bx.xyz, d);\n    float _4813 = dot(by.xyz, d);\n    float _4817 = dot(bz.xyz, d);\n    float _4823;\n    if (_4809 > 9.9999999747524270787835121154785e-07)\n    {\n        _4823 = (1.0 - _4789) / _4809;\n    }\n    else\n    {\n        float _4837;\n        if (_4809 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4837 = ((-1.0) - _4789) / _4809;\n        }\n        else\n        {\n            _4837 = 1000000015047466219876688855040.0;\n        }\n        _4823 = _4837;\n    }\n    float tx = _4823;\n    float _4854;\n    if (_4813 > 9.9999999747524270787835121154785e-07)\n    {\n        _4854 = (1.0 - _4796) / _4813;\n    }\n    else\n    {\n        float _4867;\n        if (_4813 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4867 = ((-1.0) - _4796) / _4813;\n        }\n        else\n        {\n            _4867 = 1000000015047466219876688855040.0;\n        }\n        _4854 = _4867;\n    }\n    float ty = _4854;\n    float _4883;\n    if (_4817 > 9.9999999747524270787835121154785e-07)\n    {\n        _4883 = (1.0 - _4803) / _4817;\n    }\n    else\n    {\n        float _4896;\n        if (_4817 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4896 = ((-1.0) - _4803) / _4817;\n        }\n        else\n        {\n            _4896 = 1000000015047466219876688855040.0;\n        }\n        _4883 = _4896;\n    }\n    float _4908 = tx;\n    float _4911 = (_4908 > 0.0) ? _4908 : 1000000015047466219876688855040.0;\n    tx = _4911;\n    float _4912 = ty;\n    float _4915 = (_4912 > 0.0) ? _4912 : 1000000015047466219876688855040.0;\n    ty = _4915;\n    float _4925 = min(_4911, min(_4915, (_4883 > 0.0) ? _4883 : 1000000015047466219876688855040.0));\n    if (_4925 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4941 = (fa_world_pos + (d * _4925)) - posw.xyz;\n    vec3 _4946;\n    if (dot(_4941, _4941) > 1.0000000133514319600180897396058e-10)\n    {\n        _4946 = normalize(_4941);\n    }\n    else\n    {\n        _4946 = d;\n    }\n    return _4946;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4621;\n    if (lv == 0)\n    {\n        _4621 = 0.0;\n    }\n    else\n    {\n        _4621 = res + 2.0;\n    }\n    float _4631;\n    if (lv == 0)\n    {\n        _4631 = 0.0;\n    }\n    else\n    {\n        _4631 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4621, _4631)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4677;\n    if (res > 64.5)\n    {\n        _4677 = 5.0;\n    }\n    else\n    {\n        _4677 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4692 = clamp(rough, 0.0, 1.0) * (_4677 - 1.0);\n    int _4699 = int(min(floor(_4692), _4677 - 2.0));\n    float _4704 = _4692 - float(_4699);\n    vec3 param = d;\n    vec2 _4708 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4699;\n    vec2 param_4 = _4708;\n    vec3 _4718 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4704 < 0.00200000009499490261077880859375)\n    {\n        return _4718;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4699 + 1;\n    vec2 param_8 = _4708;\n    return mix(_4718, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4704));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4972 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4976 = _4972 > 0.0005000000237487256526947021484375;\n    bool _4983;\n    if (_4976)\n    {\n        _4983 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4983 = _4976;\n    }\n    if (_4983)\n    {\n        float _4989 = rough * rough;\n        float _5020 = 0.60000002384185791015625 * _4989;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4989)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5020, 0.0500000007450580596923828125 + _5020, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4989 * 0.60000002384185791015625)) * _4972;\n    }\n    vec4 _5084;\n    vec4 _5105;\n    vec4 _5119;\n    vec4 _5133;\n    vec4 _5147;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4972;\n        bool _5074;\n        if (_4976)\n        {\n            _5074 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5074 = _4976;\n        }\n        bool run = _5074;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5084 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5084 = fa_mesh_fs_params[47];\n            }\n            origin = _5084.xy;\n            res = _5084.z;\n            wgt = _5084.w;\n            run = _5084.w > 0.0;\n            if (t == 1)\n            {\n                _5105 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5105 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5119 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5119 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5133 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5133 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5147 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5147 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5105;\n                vec4 param_2 = _5119;\n                vec4 param_3 = _5133;\n                vec4 param_4 = _5147;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5915 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5915, _5915) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5915), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5943;\n            if (L.aniso >= 0.0)\n            {\n                _5943 = L.b;\n            }\n            else\n            {\n                _5943 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5943, v), _5943), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5974 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5974.x) + (vec3(L.f90) * _5974.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6044 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6044.x) + _6044.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec4 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0);\n}\n\nvec4 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6911 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6915 = fa_xm_origin(param_1);\n    vec2 _6921 = (uv * _6911) - vec2(0.5);\n    vec2 _6924 = fract(_6921);\n    vec2 _6927 = floor(_6921);\n    vec2 param_2 = _6911;\n    vec2 param_3 = _6915;\n    vec2 param_4 = _6927;\n    vec2 param_5 = _6911;\n    vec2 param_6 = _6915;\n    vec2 param_7 = _6927 + vec2(1.0, 0.0);\n    vec2 param_8 = _6911;\n    vec2 param_9 = _6915;\n    vec2 param_10 = _6927 + vec2(0.0, 1.0);\n    vec2 param_11 = _6911;\n    vec2 param_12 = _6915;\n    vec2 param_13 = _6927 + vec2(1.0);\n    vec4 _6969 = vec4(_6924.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6969), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6969), vec4(_6924.y));\n}\n\nvec4 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6988 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6992 = clamp(lod, 0.0, _6988);\n    int _6996 = int(floor(_6992));\n    int param = _6996;\n    vec2 param_1 = uv;\n    vec4 c = fa_xm_level(param, param_1);\n    float _7006 = float(_6996);\n    float _7007 = _6992 - _7006;\n    bool _7009 = _7007 > 0.001000000047497451305389404296875;\n    bool _7016;\n    if (_7009)\n    {\n        _7016 = _7006 < _6988;\n    }\n    else\n    {\n        _7016 = _7009;\n    }\n    if (_7016)\n    {\n        int param_2 = _6996 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec4(_7007));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7042 = fa_env_brdf(param, param_1);\n    vec3 _7066 = ((vec3(1.0) - clamp((f0 * _7042.x) + (vec3(f90) * _7042.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _7066;\n    float _7072 = max(s.thickness, 0.0);\n    bool _7077 = _7072 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7077)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _7072);\n    }\n    bool _7102 = fa_mesh_fs_params[30].w > 1.5;\n    bool _7108;\n    if (_7102)\n    {\n        _7108 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _7108 = _7102;\n    }\n    bool _7115;\n    if (!_7108)\n    {\n        _7115 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _7115 = _7108;\n    }\n    if (_7115)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _7130 = vec4(fa_world_pos, 1.0);\n    float _7135 = dot(fa_mesh_fs_params[28], _7130);\n    vec2 uv0 = vec2(0.5);\n    if (_7135 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _7153 = vec2(dot(fa_mesh_fs_params[26], _7130), dot(fa_mesh_fs_params[27], _7130)) / vec2(_7135);\n        float _7161;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7161 = (_7153.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7161 = 0.5 - (_7153.y * 0.5);\n        }\n        uv0 = vec2((_7153.x * 0.5) + 0.5, _7161);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _7182 = fa_xm_size(param_2);\n        vec2 _7190 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _7182);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_7190), 0).w > 0.5)\n        {\n            int _7210 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7232 = abs(dx) > _7210;\n                    bool _7240;\n                    if (!_7232)\n                    {\n                        _7240 = abs(dy) > _7210;\n                    }\n                    else\n                    {\n                        _7240 = _7232;\n                    }\n                    if (_7240)\n                    {\n                        continue;\n                    }\n                    vec4 _7261 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_7190 + vec2(float(dx), float(dy)), vec2(0.0), _7182 - vec2(1.0))), 0);\n                    if (_7261.w > 0.5)\n                    {\n                        acc += _7261.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7066 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_7077)\n    {\n        vec4 _7309 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _7072), 1.0);\n        float _7314 = dot(fa_mesh_fs_params[28], _7309);\n        uv = vec2(0.5);\n        if (_7314 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _7331 = vec2(dot(fa_mesh_fs_params[26], _7309), dot(fa_mesh_fs_params[27], _7309)) / vec2(_7314);\n            float _7339;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _7339 = (_7331.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7339 = 0.5 - (_7331.y * 0.5);\n            }\n            uv = vec2((_7331.x * 0.5) + 0.5, _7339);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    vec4 _7373 = fa_xm_sample(param_3, param_4);\n    bool _7377 = fa_mesh_fs_params[30].w > 1.10000002384185791015625;\n    bool _7383;\n    if (_7377)\n    {\n        _7383 = fa_mesh_fs_params[30].w < 1.5;\n    }\n    else\n    {\n        _7383 = _7377;\n    }\n    if (_7383)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)) * (1.0 - clamp(_7373.w, 0.0, 1.0)), 0.0, 0.980000019073486328125);\n    }\n    return through * _7373.xyz;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3395 = int(fa_shadows[25].x + 0.5);\n    float _3405 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3410 = _3395 > 0;\n    bool _3419;\n    if (_3410)\n    {\n        int param = _3395 - 1;\n        _3419 = _3405 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3419 = _3410;\n    }\n    if (_3419)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3425 = _3395 > 1;\n        bool _3432;\n        if (_3425)\n        {\n            _3432 = _3405 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3432 = _3425;\n        }\n        if (_3432)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3438 = _3395 > 2;\n        bool _3445;\n        if (_3438)\n        {\n            _3445 = _3405 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3445 = _3438;\n        }\n        if (_3445)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3451 = _3395 > 3;\n        bool _3458;\n        if (_3451)\n        {\n            _3458 = _3405 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3458 = _3451;\n        }\n        if (_3458)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8709 = ivec2(frag) & ivec2(3);\n    int _8712 = _8709.x;\n    int _8715 = _8709.y;\n    int _8716 = _8715 & 1;\n    int _8729 = _8715 >> 1;\n    return (float((4 * ((2 * ((_8712 & 1) ^ _8716)) + _8716)) + ((2 * ((_8712 >> 1) ^ _8729)) + _8729)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8752 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8752)\n    {\n        vec3 param = c;\n        vec3 _8757 = fa_linear_to_srgb(param);\n        c = _8757;\n    }\n    float _8762 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8767;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8777;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8777 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8777 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8777, 0.0);\n        _8767 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8767 = 0.5;\n    }\n    c = floor((c * _8762) + vec3(_8767)) / vec3(_8762);\n    if (_8752)\n    {\n        vec3 param_2 = c;\n        vec3 _8807 = fa_srgb_to_linear(param_2);\n        c = _8807;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11527 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11527 = -_11527;\n    }\n    vec2 param = fa_uv;\n    vec2 _10624 = fa_retro_uv(param);\n    bool _10631 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10639;\n    if (_10631)\n    {\n        _10639 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10639 = _10631;\n    }\n    vec4 _10640;\n    if (_10639)\n    {\n        _10640 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10640 = fa_mesh_fs_params[0];\n    }\n    vec3 _10652 = normalize(_10640.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11527, fa_world_tangent, _10624, fa_vertex_color, _10652, gl_FrontFacing);\n    Surface _10660 = fa_standard_surface(param_2);\n    vec3 _11558 = _10660.albedo;\n    float _11559 = _10660.alpha;\n    vec3 _11560 = _10660.normal;\n    float _11561 = _10660.metallic;\n    float _11562 = _10660.roughness;\n    float _11563 = _10660.occlusion;\n    vec3 _11564 = _10660.emission;\n    float _11565 = _10660.clearcoat;\n    float _11566 = _10660.clearcoat_roughness;\n    vec3 _11567 = _10660.sheen_color;\n    float _11568 = _10660.sheen_roughness;\n    float _11569 = _10660.anisotropy;\n    float _11570 = _10660.anisotropy_rotation;\n    float _11571 = _10660.specular;\n    float _11572 = _10660.ior;\n    vec3 _11573 = _10660.specular_color;\n    float _11574 = _10660.transmission;\n    float _11575 = _10660.thickness;\n    vec3 _11576 = _10660.attenuation_color;\n    float _11577 = _10660.attenuation_distance;\n    float _11578 = _10660.hair;\n    float _11579 = _10660.hair_shift;\n    float _11580 = _10660.hair_secondary_shift;\n    vec3 _11581 = _10660.hair_secondary_color;\n    float _11582 = _10660.hair_wrap;\n    vec2 _11583 = _10660.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11527, fa_world_tangent, _10624, fa_vertex_color, _10652, gl_FrontFacing);\n    Surface param_4 = _10660;\n    surface(param_3, param_4);\n    _11558 = param_4.albedo;\n    _11559 = param_4.alpha;\n    _11560 = param_4.normal;\n    _11561 = param_4.metallic;\n    _11562 = param_4.roughness;\n    _11563 = param_4.occlusion;\n    _11564 = param_4.emission;\n    _11565 = param_4.clearcoat;\n    _11566 = param_4.clearcoat_roughness;\n    _11567 = param_4.sheen_color;\n    _11568 = param_4.sheen_roughness;\n    _11569 = param_4.anisotropy;\n    _11570 = param_4.anisotropy_rotation;\n    _11571 = param_4.specular;\n    _11572 = param_4.ior;\n    _11573 = param_4.specular_color;\n    _11574 = param_4.transmission;\n    _11575 = param_4.thickness;\n    _11576 = param_4.attenuation_color;\n    _11577 = param_4.attenuation_distance;\n    _11578 = param_4.hair;\n    _11579 = param_4.hair_shift;\n    _11580 = param_4.hair_secondary_shift;\n    _11581 = param_4.hair_secondary_color;\n    _11582 = param_4.hair_wrap;\n    _11583 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11527;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11558 = param_7;\n    _11560 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574, _11575, _11576, _11577, _11578, _11579, _11580, _11581, _11582, _11583);\n        vec3 param_10 = _11527;\n        fa_apply_weather(param_9, param_10);\n        _11558 = param_9.albedo;\n        _11559 = param_9.alpha;\n        _11560 = param_9.normal;\n        _11561 = param_9.metallic;\n        _11562 = param_9.roughness;\n        _11563 = param_9.occlusion;\n        _11564 = param_9.emission;\n        _11565 = param_9.clearcoat;\n        _11566 = param_9.clearcoat_roughness;\n        _11567 = param_9.sheen_color;\n        _11568 = param_9.sheen_roughness;\n        _11569 = param_9.anisotropy;\n        _11570 = param_9.anisotropy_rotation;\n        _11571 = param_9.specular;\n        _11572 = param_9.ior;\n        _11573 = param_9.specular_color;\n        _11574 = param_9.transmission;\n        _11575 = param_9.thickness;\n        _11576 = param_9.attenuation_color;\n        _11577 = param_9.attenuation_distance;\n        _11578 = param_9.hair;\n        _11579 = param_9.hair_shift;\n        _11580 = param_9.hair_secondary_shift;\n        _11581 = param_9.hair_secondary_color;\n        _11582 = param_9.hair_wrap;\n        _11583 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11558;\n    }\n    else\n    {\n        vec3 _10712 = normalize(_11560);\n        float _10719 = clamp(_11561, 0.0, 1.0);\n        float _10723 = clamp(_11562, 0.0500000007450580596923828125, 1.0);\n        float _10727 = _10723 * _10723;\n        float _10731 = _10727 * _10727;\n        float _10736 = max(dot(_10712, _10652), 9.9999997473787516355514526367188e-05);\n        float _10742 = 1.0 - _10719;\n        float _10743 = clamp(_11574, 0.0, 1.0) * _10742;\n        vec3 _10752 = (_11558 * _10742) * (1.0 - _10743);\n        vec3 _10759 = mix(vec3(0.039999999105930328369140625), _11558, vec3(_10719));\n        vec3 f0 = _10759;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _11527, fa_world_tangent, _10624, fa_vertex_color, _10652, gl_FrontFacing);\n        Surface param_12 = Surface(_11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574, _11575, _11576, _11577, _11578, _11579, _11580, _11581, _11582, _11583);\n        vec3 param_13 = _10712;\n        vec3 param_14 = _10652;\n        float param_15 = _10719;\n        float param_16 = _10723;\n        vec3 param_17 = _10759;\n        FaLayers _10775 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _10712;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _10752) * _11563;\n        if (_10775.on)\n        {\n            lit *= _10775.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].y > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float _10908;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_19 = ln;\n            int _10816 = fa_cl_light(param_19);\n            int param_20 = _10816;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            bool _10830 = (fa_mesh_fs_params[53].y > 0.5) && (ln >= fa_cl_ndir);\n            bool _10837;\n            if (_10830)\n            {\n                int param_21 = _10816;\n                _10837 = !fa_light_baked(param_21);\n            }\n            else\n            {\n                _10837 = _10830;\n            }\n            if (_10837)\n            {\n                continue;\n            }\n            vec3 sgn = _11527;\n            bool _10846 = fa_mesh_fs_params[58].x > 0.0;\n            bool _10853;\n            if (_10846)\n            {\n                int param_22 = _10816;\n                _10853 = fa_light_type(param_22) < 2.5;\n            }\n            else\n            {\n                _10853 = _10846;\n            }\n            if (_10853)\n            {\n                int param_23 = _10816;\n                vec3 param_24 = fa_world_pos;\n                vec3 param_25 = _11527;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n            }\n            int param_26 = _10816;\n            vec3 param_27 = fa_world_pos;\n            vec3 param_28 = sgn;\n            LightSample _10872 = fa_light_shadowed(param_26, param_27, param_28);\n            float _10879 = dot(_10712, _10872.direction);\n            float _10880 = max(_10879, 0.0);\n            float _10886 = _10872.attenuation * _10872.shadow;\n            vec3 _10891 = normalize(_10872.direction + _10652);\n            float _10896 = max(dot(_10712, _10891), 0.0);\n            float _10901 = max(dot(_10652, _10891), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10775.on)\n                {\n                    _10908 = _10775.f90;\n                }\n                else\n                {\n                    _10908 = 1.0;\n                }\n                int param_29 = _10816;\n                vec3 param_30 = fa_world_pos;\n                vec3 param_31 = _10712;\n                vec3 param_32 = _10652;\n                vec3 param_33 = _10752;\n                vec3 param_34 = f0;\n                float param_35 = _10908;\n                float param_36 = _10723;\n                float param_37 = _10736;\n                float param_38 = _10886;\n                vec3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                if (_10775.on)\n                {\n                    FaLayers param_39 = _10775;\n                    vec3 param_40 = area;\n                    int param_41 = _10816;\n                    vec3 param_42 = _10712;\n                    vec3 param_43 = _10652;\n                    vec3 param_44 = _10872.direction;\n                    float param_45 = _10736;\n                    float param_46 = _10886;\n                    area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10775.on)\n                {\n                    FaLayers param_47 = _10775;\n                    vec3 param_48 = _10752;\n                    vec3 param_49 = f0;\n                    vec3 param_50 = _10712;\n                    vec3 param_51 = _10652;\n                    vec3 param_52 = _10872.direction;\n                    vec3 param_53 = _10891;\n                    float param_54 = _10880;\n                    float param_55 = _10736;\n                    float param_56 = _10896;\n                    float param_57 = _10901;\n                    float param_58 = _10727;\n                    float param_59 = _10731;\n                    int param_60 = _10816;\n                    lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _10886));\n                }\n                else\n                {\n                    float _11012 = ((_10896 * _10896) * (_10731 - 1.0)) + 1.0;\n                    int param_61 = _10816;\n                    lit += (((_10752 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10901, 5.0))) * (((_10731 / ((3.1415927410125732421875 * _11012) * _11012)) * (0.5 / max(mix((2.0 * _10880) * _10736, _10880 + _10736, _10727), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10880))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_10880 * _10886));\n                }\n            }\n            if (_10846 && (!fa_light_is_area))\n            {\n                float _11080 = clamp(-_10879, 0.0, 1.0);\n                if (_11080 > 0.0)\n                {\n                    int param_62 = _10816;\n                    lit += (((_10752 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_10886 * _11080) * pow(clamp(dot(_10652, -_10872.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].y > 0.5)\n        {\n            vec3 param_63 = fa_world_pos;\n            vec3 param_64 = _10752;\n            vec3 param_65 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _11132 = fa_rt_many(param_63, param_64, param_65);\n            lit += _11132;\n        }\n        FaLayers param_66 = _10775;\n        vec3 param_67 = _10712;\n        vec3 param_68 = _10652;\n        vec3 param_69 = f0;\n        float param_70 = _10723;\n        float param_71 = _11563;\n        lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71);\n        if (_10743 > 0.0)\n        {\n            float _11157;\n            if (_10775.on)\n            {\n                _11157 = _10775.f90;\n            }\n            else\n            {\n                _11157 = 1.0;\n            }\n            float _11165;\n            if (_10775.on)\n            {\n                _11165 = _10775.base_scale;\n            }\n            else\n            {\n                _11165 = 1.0;\n            }\n            Surface param_72 = Surface(_11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574, _11575, _11576, _11577, _11578, _11579, _11580, _11581, _11582, _11583);\n            vec3 param_73 = _10712;\n            vec3 param_74 = _10652;\n            float param_75 = _10723;\n            vec3 param_76 = f0;\n            float param_77 = _11157;\n            float param_78 = _11165;\n            float param_79 = _10743;\n            float param_80 = fa_tr_blend;\n            vec3 _11189 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80);\n            fa_tr_blend = param_80;\n            lit += _11189;\n        }\n        result = lit;\n    }\n    vec3 _11196 = result;\n    vec3 _11197 = _11196 + _11564;\n    result = _11197;\n    vec3 param_81 = _11197;\n    vec3 param_82 = fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82);\n    bool _11206 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11213;\n    if (!_11206)\n    {\n        _11213 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11213 = _11206;\n    }\n    if (_11213)\n    {\n        bool _11229;\n        if (_10631)\n        {\n            _11229 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11229 = _10631;\n        }\n        vec4 _11230;\n        if (_11229)\n        {\n            _11230 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11230 = fa_mesh_fs_params[0];\n        }\n        vec3 _11240 = fa_world_pos - _11230.xyz;\n        float _11246 = dot(_11240, fa_mesh_fs_params[9].xyz);\n        bool _11250 = fa_mesh_fs_params[9].w > 0.5;\n        float _11251;\n        if (_11250)\n        {\n            _11251 = _11246;\n        }\n        else\n        {\n            _11251 = length(_11240);\n        }\n        float _11263 = _11251 - fa_mesh_fs_params[8].x;\n        if (_11263 > 0.0)\n        {\n            float _11272 = fa_mesh_fs_params[7].w * _11263;\n            float tau = _11272 * _11272;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11288;\n                if (_11250)\n                {\n                    _11288 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11246);\n                }\n                else\n                {\n                    bool _11308;\n                    if (_10631)\n                    {\n                        _11308 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11308 = _10631;\n                    }\n                    vec4 _11309;\n                    if (_11308)\n                    {\n                        _11309 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11309 = fa_mesh_fs_params[0];\n                    }\n                    _11288 = _11309.y;\n                }\n                float _11328 = mix(_11288, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11251, 0.0, 1.0));\n                float _11332 = fa_world_pos.y - _11328;\n                float _11337 = _11328 - fa_mesh_fs_params[8].z;\n                float _11342 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11345 = _11337 <= 0.0;\n                bool _11346 = !_11345;\n                bool _11352;\n                if (_11346)\n                {\n                    _11352 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11352 = _11345;\n                }\n                float _11353;\n                if (_11352)\n                {\n                    _11353 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11353 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11337, 80.0));\n                }\n                bool _11380;\n                if (_11346)\n                {\n                    _11380 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11380 = _11345;\n                }\n                float _11381;\n                if (_11380)\n                {\n                    _11381 = fa_mesh_fs_params[8].y * _11337;\n                }\n                else\n                {\n                    _11381 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11337, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11406 = _11342 <= 0.0;\n                bool _11413;\n                if (!_11406)\n                {\n                    _11413 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11413 = _11406;\n                }\n                float _11414;\n                if (_11413)\n                {\n                    _11414 = fa_mesh_fs_params[8].y * _11342;\n                }\n                else\n                {\n                    _11414 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11342, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11441;\n                if (abs(_11332) < 0.001000000047497451305389404296875)\n                {\n                    _11441 = _11353;\n                }\n                else\n                {\n                    _11441 = (_11414 - _11381) / _11332;\n                }\n                tau += (_11263 * max(_11441, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11251 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _11489 = fa_tr_blend;\n    float _11492 = max(_11489, min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _11492;\n    if (_11492 > 0.0)\n    {\n        float _11498 = 1.0 - fa_tr_blend;\n        result /= vec3(_11498);\n        _11559 *= _11498;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_83 = result;\n        vec3 _11515 = fa_retro_depth(param_83);\n        result = _11515;\n    }\n    fa_frag_color = vec4(result, _11559);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_742",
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
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _350 = int(fa_skin[0].y);\n    return (_350 == (-2)) ? fa_anim_header : _350;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _360 = fa_morph_header();\n    if (_360 < 0)\n    {\n        return;\n    }\n    int param = _360;\n    vec4 _369 = fa_pal_texel(param);\n    int _375 = min(int(_369.x), 64);\n    int _379 = int(_369.y);\n    int _384 = max(int(_369.z), 1);\n    int _388 = int(_369.w);\n    int _391 = _388 & 1;\n    int _392 = 1 + _391;\n    int _396 = _392 + ((_388 >> 1) & 1);\n    if (gl_VertexID >= _379)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _436;\n    for (int i = 0; i < _375; i++)\n    {\n        int param_1 = (_360 + 1) + (i >> 1);\n        vec4 _431 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _436 = _431.xy;\n        }\n        else\n        {\n            _436 = _431.zw;\n        }\n        int _454 = ((int(_436.x) * _379) + gl_VertexID) * _396;\n        int param_2 = _454;\n        int param_3 = _384;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _436.y);\n        if (shading)\n        {\n            if (_391 != 0)\n            {\n                int param_4 = _454 + 1;\n                int param_5 = _384;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _436.y);\n            }\n            if ((_388 & 2) != 0)\n            {\n                int param_6 = _454 + _392;\n                int param_7 = _384;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _436.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _513 = tangent;\n    vec3 _515 = _513.xyz + dt;\n    tangent.x = _515.x;\n    tangent.y = _515.y;\n    tangent.z = _515.z;\n    bool _529;\n    if (shading)\n    {\n        _529 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _529 = shading;\n    }\n    if (_529)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_388 & 2) != 0)\n        {\n            vec4 _545 = tangent;\n            vec4 _547 = tangent;\n            vec4 _552 = tangent;\n            vec3 _554 = _552.xyz * inversesqrt(max(dot(_545.xyz, _547.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _554.x;\n            tangent.y = _554.y;\n            tangent.z = _554.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _586 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _766 = _586.uv;\n    VertexData param_6 = _586;\n    vertex(param_6);\n    _766 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _617 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _617;\n    vec4 param_7 = _617;\n    vec4 _620 = fa_retro_snap(param_7);\n    clip = _620;\n    vec2 param_8 = _766;\n    vec4 param_9 = _620;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3((fa_attr_uv1 * fa_mesh_vs_params[10].xy) + fa_mesh_vs_params[10].zw, float(fa_mesh_vs_params[10].x > 0.0));\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_347",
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
            "inst_name": "_742",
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
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _324 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _324) & 65535u);\n    return float((weights[i >> 1] >> _324) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _371 = int(fa_skin[1].x);\n    if (_371 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _388 = uintBitsToFloat(weights[i]);\n            int _401 = base + ((int(joints[i]) + ((_388 < 0.0) ? 256 : 0)) * 3);\n            float _404 = abs(_388);\n            int param = _401;\n            r0 += (fa_pal_texel(param) * _404);\n            int param_1 = _401 + 1;\n            r1 += (fa_pal_texel(param_1) * _404);\n            int param_2 = _401 + 2;\n            r2 += (fa_pal_texel(param_2) * _404);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _371)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _455 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_455 == 0.0)\n            {\n                break;\n            }\n            int _466 = base + (param_6 * 3);\n            total += _455;\n            int param_7 = _466;\n            r0 += (fa_pal_texel(param_7) * _455);\n            int param_8 = _466 + 1;\n            r1 += (fa_pal_texel(param_8) * _455);\n            int param_9 = _466 + 2;\n            r2 += (fa_pal_texel(param_9) * _455);\n        }\n        if ((_371 < 8) && (total > 0.0))\n        {\n            vec4 _504 = vec4(total);\n            r0 /= _504;\n            r1 /= _504;\n            r2 /= _504;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _222 = cross(model[1].xyz, model[2].xyz);\n    float _226 = (dot(model[0].xyz, _222) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_222 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _226, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _226), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_91)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _91;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _578 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _737 = _578.uv;\n    VertexData param_6 = _578;\n    vertex(param_6);\n    _737 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _609 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _609;\n    vec4 param_7 = _609;\n    vec4 _612 = fa_retro_snap(param_7);\n    clip = _612;\n    vec2 param_8 = _737;\n    vec4 param_9 = _612;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _699 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _699;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_358",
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
            "inst_name": "_742",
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
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _609 = int(fa_skin[0].y);\n    return (_609 == (-2)) ? fa_anim_header : _609;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _619 = fa_morph_header();\n    if (_619 < 0)\n    {\n        return;\n    }\n    int param = _619;\n    vec4 _628 = fa_pal_texel(param);\n    int _634 = min(int(_628.x), 64);\n    int _638 = int(_628.y);\n    int _643 = max(int(_628.z), 1);\n    int _647 = int(_628.w);\n    int _650 = _647 & 1;\n    int _651 = 1 + _650;\n    int _655 = _651 + ((_647 >> 1) & 1);\n    if (gl_VertexID >= _638)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _695;\n    for (int i = 0; i < _634; i++)\n    {\n        int param_1 = (_619 + 1) + (i >> 1);\n        vec4 _690 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _695 = _690.xy;\n        }\n        else\n        {\n            _695 = _690.zw;\n        }\n        int _713 = ((int(_695.x) * _638) + gl_VertexID) * _655;\n        int param_2 = _713;\n        int param_3 = _643;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _695.y);\n        if (shading)\n        {\n            if (_650 != 0)\n            {\n                int param_4 = _713 + 1;\n                int param_5 = _643;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _695.y);\n            }\n            if ((_647 & 2) != 0)\n            {\n                int param_6 = _713 + _651;\n                int param_7 = _643;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _695.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _772 = tangent;\n    vec3 _774 = _772.xyz + dt;\n    tangent.x = _774.x;\n    tangent.y = _774.y;\n    tangent.z = _774.z;\n    bool _788;\n    if (shading)\n    {\n        _788 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _788 = shading;\n    }\n    if (_788)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_647 & 2) != 0)\n        {\n            vec4 _804 = tangent;\n            vec4 _806 = tangent;\n            vec4 _811 = tangent;\n            vec3 _813 = _811.xyz * inversesqrt(max(dot(_804.xyz, _806.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _813.x;\n            tangent.y = _813.y;\n            tangent.z = _813.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _350 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _350) & 65535u);\n    return float((weights[i >> 1] >> _350) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _397 = int(fa_skin[1].x);\n    if (_397 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _414 = uintBitsToFloat(weights[i]);\n            int _427 = base + ((int(joints[i]) + ((_414 < 0.0) ? 256 : 0)) * 3);\n            float _430 = abs(_414);\n            int param = _427;\n            r0 += (fa_pal_texel(param) * _430);\n            int param_1 = _427 + 1;\n            r1 += (fa_pal_texel(param_1) * _430);\n            int param_2 = _427 + 2;\n            r2 += (fa_pal_texel(param_2) * _430);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _397)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _481 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_481 == 0.0)\n            {\n                break;\n            }\n            int _492 = base + (param_6 * 3);\n            total += _481;\n            int param_7 = _492;\n            r0 += (fa_pal_texel(param_7) * _481);\n            int param_8 = _492 + 1;\n            r1 += (fa_pal_texel(param_8) * _481);\n            int param_9 = _492 + 2;\n            r2 += (fa_pal_texel(param_9) * _481);\n        }\n        if ((_397 < 8) && (total > 0.0))\n        {\n            vec4 _530 = vec4(total);\n            r0 /= _530;\n            r1 /= _530;\n            r2 /= _530;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _845 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1019 = _845.uv;\n    VertexData param_6 = _845;\n    vertex(param_6);\n    _1019 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _876 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _876;\n    vec4 param_7 = _876;\n    vec4 _879 = fa_retro_snap(param_7);\n    clip = _879;\n    vec2 param_8 = _1019;\n    vec4 param_9 = _879;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _986 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _986;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_384",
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
            "inst_name": "_742",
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
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _224 = cross(model[1].xyz, model[2].xyz);\n    float _228 = (dot(model[0].xyz, _224) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_224 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _228, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _228), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _358;\n    if (has_prev)\n    {\n        _358 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _358 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _373 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _634 = _373.uv;\n    VertexData param_6 = _373;\n    vertex(param_6);\n    _634 = param_6.uv;\n    mat4 _381 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _388 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _407 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _388;\n    vec4 clip = _407;\n    vec4 param_7 = _407;\n    vec4 _413 = fa_retro_snap(param_7);\n    clip = _413;\n    vec2 param_8 = _634;\n    vec4 param_9 = _413;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_381 * _388).z;\n    fa_pre_r0 = vec3(_381[0].x, _381[1].x, _381[2].x);\n    fa_pre_r1 = vec3(_381[0].y, _381[1].y, _381[2].y);\n    fa_pre_r2 = vec3(_381[0].z, _381[1].z, _381[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_358)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _388).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_water_see;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _220;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _220 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _220 = uv;\n    }\n    return _220;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _197 = fa_linear_to_srgb(param);\n        c = _197;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _206 = fa_srgb_to_linear(param_1);\n            c = _206;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    vec3 _93 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    vec3 _121 = normalize(((_93 * m.x) + ((cross(_68, _93) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    vec3 _124;\n    if (i.front_facing)\n    {\n        _124 = _121;\n    }\n    else\n    {\n        _124 = -_121;\n    }\n    return _124;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _272 = fa_tex_fix(param_2, param_3);\n    vec4 _982 = base_t;\n    _982.x = _272.x;\n    _982.y = _272.y;\n    _982.z = _272.z;\n    base_t = _982;\n    vec4 _287 = (_982 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _925 = i.world_normal;\n    vec2 _948 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _326 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_326 * 2.0) - vec3(1.0);\n        bool _333 = fa_mesh_fs_params[57].w > 0.5;\n        bool _340;\n        if (_333)\n        {\n            _340 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _340 = _333;\n        }\n        if (_340)\n        {\n            _948 = m.xy;\n        }\n        else\n        {\n            vec3 _349 = m;\n            vec2 _351 = _349.xy * fa_mesh_fs_params[6].x;\n            vec3 _990 = _349;\n            _990.x = _351.x;\n            _990.y = _351.y;\n            m = _990;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _990;\n            _925 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _382 = fa_tex_fix(param_12, param_13);\n    vec4 _993 = mrt;\n    _993.x = _382.x;\n    _993.y = _382.y;\n    _993.z = _382.z;\n    mrt = _993;\n    vec4 _414 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _414.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _426 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _458 = fa_tex_fix(param_20, param_21);\n    float _930 = fa_mesh_fs_params[20].x;\n    float _931 = fa_mesh_fs_params[20].y;\n    float _934 = fa_mesh_fs_params[20].z;\n    float _933 = fa_mesh_fs_params[21].w;\n    float _936 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _930 *= _426.y;\n            _931 *= _426.z;\n            _933 *= _414.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _934 *= mrt.x;\n            _936 *= mrt.w;\n        }\n    }\n    return Surface(_287.xyz, _287.w, _925, clamp(fa_mesh_fs_params[5].x * _382.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _382.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_426.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _458), _930, _931, fa_mesh_fs_params[21].xyz, _933, _934, fa_mesh_fs_params[20].w, _936, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _948);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _796 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _796 = -_796;\n    }\n    vec2 param = fa_uv;\n    vec2 _628 = fa_retro_uv(param);\n    bool _636 = fa_mesh_fs_params[65].x > 0.0;\n    bool _644;\n    if (_636)\n    {\n        _644 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _644 = _636;\n    }\n    vec4 _645;\n    if (_644)\n    {\n        _645 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _645 = fa_mesh_fs_params[0];\n    }\n    vec3 _658 = normalize(_645.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _796, fa_world_tangent, _628, fa_vertex_color, _658, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _796, fa_world_tangent, _628, fa_vertex_color, _658, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _673 = normalize(param_3.normal);\n    vec3 _688 = normalize(vec3(dot(fa_pre_r0, _673), dot(fa_pre_r1, _673), dot(fa_pre_r2, _673)));\n    float _700 = _688.z;\n    vec2 e = _688.xy / vec2((abs(_688.x) + abs(_688.y)) + abs(_700));\n    if (_700 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _743 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _750;\n    if (_743)\n    {\n        _750 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _750 = _743;\n    }\n    if (_750)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_354",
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
            "inst_name": "_214",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _375 = int(fa_skin[0].y);\n    return (_375 == (-2)) ? fa_anim_header : _375;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _385 = fa_morph_header();\n    if (_385 < 0)\n    {\n        return;\n    }\n    int param = _385;\n    vec4 _394 = fa_pal_texel(param);\n    int _400 = min(int(_394.x), 64);\n    int _404 = int(_394.y);\n    int _409 = max(int(_394.z), 1);\n    int _413 = int(_394.w);\n    int _416 = _413 & 1;\n    int _417 = 1 + _416;\n    int _421 = _417 + ((_413 >> 1) & 1);\n    if (gl_VertexID >= _404)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _461;\n    for (int i = 0; i < _400; i++)\n    {\n        int param_1 = (_385 + 1) + (i >> 1);\n        vec4 _456 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _461 = _456.xy;\n        }\n        else\n        {\n            _461 = _456.zw;\n        }\n        int _479 = ((int(_461.x) * _404) + gl_VertexID) * _421;\n        int param_2 = _479;\n        int param_3 = _409;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _461.y);\n        if (shading)\n        {\n            if (_416 != 0)\n            {\n                int param_4 = _479 + 1;\n                int param_5 = _409;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _461.y);\n            }\n            if ((_413 & 2) != 0)\n            {\n                int param_6 = _479 + _417;\n                int param_7 = _409;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _461.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _538 = tangent;\n    vec3 _540 = _538.xyz + dt;\n    tangent.x = _540.x;\n    tangent.y = _540.y;\n    tangent.z = _540.z;\n    bool _554;\n    if (shading)\n    {\n        _554 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _554 = shading;\n    }\n    if (_554)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_413 & 2) != 0)\n        {\n            vec4 _570 = tangent;\n            vec4 _572 = tangent;\n            vec4 _577 = tangent;\n            vec3 _579 = _577.xyz * inversesqrt(max(dot(_570.xyz, _572.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _579.x;\n            tangent.y = _579.y;\n            tangent.z = _579.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _259 = cross(model[1].xyz, model[2].xyz);\n    float _263 = (dot(model[0].xyz, _259) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_259 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _263, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _263), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _124 = fa_mesh_vs_params[11].x > 0.0;\n    bool _131;\n    if (_124)\n    {\n        _131 = p.w > 0.0;\n    }\n    else\n    {\n        _131 = _124;\n    }\n    if (_131)\n    {\n        vec2 _145 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        vec2 _161 = (floor(((_146.xy / vec2(_149)) * _145) + vec2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _173;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _606 = fa_pal_texel(param);\n    int _611 = min(int(_606.x), 64);\n    int _615 = int(_606.y);\n    int _620 = max(int(_606.z), 1);\n    int _624 = int(_606.w);\n    int _632 = (1 + (_624 & 1)) + ((_624 >> 1) & 1);\n    if (gl_VertexID >= _615)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _663;\n    for (int i = 0; i < _611; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _658 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _663 = _658.xy;\n        }\n        else\n        {\n            _663 = _658.zw;\n        }\n        int param_2 = ((int(_663.x) * _615) + gl_VertexID) * _632;\n        int param_3 = _620;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _663.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _699 = int(fa_skin[0].z);\n    int hp = _699;\n    if (_699 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _812;\n    if (has_prev)\n    {\n        _812 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _812 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _827 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1110 = _827.uv;\n    VertexData param_6 = _827;\n    vertex(param_6);\n    _1110 = param_6.uv;\n    mat4 _835 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _842 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _861 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _842;\n    vec4 clip = _861;\n    vec4 param_7 = _861;\n    vec4 _867 = fa_retro_snap(param_7);\n    clip = _867;\n    vec2 param_8 = _1110;\n    vec4 param_9 = _867;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_835 * _842).z;\n    fa_pre_r0 = vec3(_835[0].x, _835[1].x, _835[2].x);\n    fa_pre_r1 = vec3(_835[0].y, _835[1].y, _835[2].y);\n    fa_pre_r2 = vec3(_835[0].z, _835[1].z, _835[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_812)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _842).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_808",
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
            "inst_name": "_214",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _352 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _352) & 65535u);\n    return float((weights[i >> 1] >> _352) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _398 = int(fa_skin[1].x);\n    if (_398 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _415 = uintBitsToFloat(weights[i]);\n            int _428 = base + ((int(joints[i]) + ((_415 < 0.0) ? 256 : 0)) * 3);\n            float _431 = abs(_415);\n            int param = _428;\n            r0 += (fa_pal_texel(param) * _431);\n            int param_1 = _428 + 1;\n            r1 += (fa_pal_texel(param_1) * _431);\n            int param_2 = _428 + 2;\n            r2 += (fa_pal_texel(param_2) * _431);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _398)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _482 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_482 == 0.0)\n            {\n                break;\n            }\n            int _493 = base + (param_6 * 3);\n            total += _482;\n            int param_7 = _493;\n            r0 += (fa_pal_texel(param_7) * _482);\n            int param_8 = _493 + 1;\n            r1 += (fa_pal_texel(param_8) * _482);\n            int param_9 = _493 + 2;\n            r2 += (fa_pal_texel(param_9) * _482);\n        }\n        if ((_398 < 8) && (total > 0.0))\n        {\n            vec4 _531 = vec4(total);\n            r0 /= _531;\n            r1 /= _531;\n            r2 /= _531;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _616 = int(fa_skin[1].x);\n    if (_616 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _633 = uintBitsToFloat(weights[i]);\n            int _645 = base + ((int(joints[i]) + ((_633 < 0.0) ? 256 : 0)) * 3);\n            float _648 = abs(_633);\n            int param = _645;\n            r0 += (fa_prev_pal_texel(param) * _648);\n            int param_1 = _645 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _648);\n            int param_2 = _645 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _648);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _616)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _699 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_699 == 0.0)\n            {\n                break;\n            }\n            int _710 = base + (param_6 * 3);\n            total += _699;\n            int param_7 = _710;\n            r0 += (fa_prev_pal_texel(param_7) * _699);\n            int param_8 = _710 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _699);\n            int param_9 = _710 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _699);\n        }\n        if ((_616 < 8) && (total > 0.0))\n        {\n            vec4 _748 = vec4(total);\n            r0 /= _748;\n            r1 /= _748;\n            r2 /= _748;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _870;\n    if (has_prev)\n    {\n        _870 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _870 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _885 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1172 = _885.uv;\n    VertexData param_6 = _885;\n    vertex(param_6);\n    _1172 = param_6.uv;\n    mat4 _893 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _900 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _919 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _900;\n    vec4 clip = _919;\n    vec4 param_7 = _919;\n    vec4 _925 = fa_retro_snap(param_7);\n    clip = _925;\n    vec2 param_8 = _1172;\n    vec4 param_9 = _925;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_893 * _900).z;\n    fa_pre_r0 = vec3(_893[0].x, _893[1].x, _893[2].x);\n    fa_pre_r1 = vec3(_893[0].y, _893[1].y, _893[2].y);\n    fa_pre_r2 = vec3(_893[0].z, _893[1].z, _893[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_870)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _900).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1131;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_386",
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
            "inst_name": "_866",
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
            "inst_name": "_214",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _858 = int(fa_skin[0].y);\n    return (_858 == (-2)) ? fa_anim_header : _858;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _868 = fa_morph_header();\n    if (_868 < 0)\n    {\n        return;\n    }\n    int param = _868;\n    vec4 _877 = fa_pal_texel(param);\n    int _883 = min(int(_877.x), 64);\n    int _887 = int(_877.y);\n    int _892 = max(int(_877.z), 1);\n    int _896 = int(_877.w);\n    int _899 = _896 & 1;\n    int _900 = 1 + _899;\n    int _904 = _900 + ((_896 >> 1) & 1);\n    if (gl_VertexID >= _887)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _944;\n    for (int i = 0; i < _883; i++)\n    {\n        int param_1 = (_868 + 1) + (i >> 1);\n        vec4 _939 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _944 = _939.xy;\n        }\n        else\n        {\n            _944 = _939.zw;\n        }\n        int _962 = ((int(_944.x) * _887) + gl_VertexID) * _904;\n        int param_2 = _962;\n        int param_3 = _892;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _944.y);\n        if (shading)\n        {\n            if (_899 != 0)\n            {\n                int param_4 = _962 + 1;\n                int param_5 = _892;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _944.y);\n            }\n            if ((_896 & 2) != 0)\n            {\n                int param_6 = _962 + _900;\n                int param_7 = _892;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _944.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1021 = tangent;\n    vec3 _1023 = _1021.xyz + dt;\n    tangent.x = _1023.x;\n    tangent.y = _1023.y;\n    tangent.z = _1023.z;\n    bool _1037;\n    if (shading)\n    {\n        _1037 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1037 = shading;\n    }\n    if (_1037)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_896 & 2) != 0)\n        {\n            vec4 _1053 = tangent;\n            vec4 _1055 = tangent;\n            vec4 _1060 = tangent;\n            vec3 _1062 = _1060.xyz * inversesqrt(max(dot(_1053.xyz, _1055.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1062.x;\n            tangent.y = _1062.y;\n            tangent.z = _1062.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _383 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _383) & 65535u);\n    return float((weights[i >> 1] >> _383) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _429 = int(fa_skin[1].x);\n    if (_429 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _446 = uintBitsToFloat(weights[i]);\n            int _459 = base + ((int(joints[i]) + ((_446 < 0.0) ? 256 : 0)) * 3);\n            float _462 = abs(_446);\n            int param = _459;\n            r0 += (fa_pal_texel(param) * _462);\n            int param_1 = _459 + 1;\n            r1 += (fa_pal_texel(param_1) * _462);\n            int param_2 = _459 + 2;\n            r2 += (fa_pal_texel(param_2) * _462);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _429)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _513 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_513 == 0.0)\n            {\n                break;\n            }\n            int _524 = base + (param_6 * 3);\n            total += _513;\n            int param_7 = _524;\n            r0 += (fa_pal_texel(param_7) * _513);\n            int param_8 = _524 + 1;\n            r1 += (fa_pal_texel(param_8) * _513);\n            int param_9 = _524 + 2;\n            r2 += (fa_pal_texel(param_9) * _513);\n        }\n        if ((_429 < 8) && (total > 0.0))\n        {\n            vec4 _562 = vec4(total);\n            r0 /= _562;\n            r1 /= _562;\n            r2 /= _562;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _147 = fa_mesh_vs_params[11].x > 0.0;\n    bool _154;\n    if (_147)\n    {\n        _154 = p.w > 0.0;\n    }\n    else\n    {\n        _154 = _147;\n    }\n    if (_154)\n    {\n        vec2 _168 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        vec2 _184 = (floor(((_169.xy / vec2(_172)) * _168) + vec2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _196;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _647 = int(fa_skin[1].x);\n    if (_647 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _664 = uintBitsToFloat(weights[i]);\n            int _676 = base + ((int(joints[i]) + ((_664 < 0.0) ? 256 : 0)) * 3);\n            float _679 = abs(_664);\n            int param = _676;\n            r0 += (fa_prev_pal_texel(param) * _679);\n            int param_1 = _676 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _679);\n            int param_2 = _676 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _679);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _647)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _730 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_730 == 0.0)\n            {\n                break;\n            }\n            int _741 = base + (param_6 * 3);\n            total += _730;\n            int param_7 = _741;\n            r0 += (fa_prev_pal_texel(param_7) * _730);\n            int param_8 = _741 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _730);\n            int param_9 = _741 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _730);\n        }\n        if ((_647 < 8) && (total > 0.0))\n        {\n            vec4 _779 = vec4(total);\n            r0 /= _779;\n            r1 /= _779;\n            r2 /= _779;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1089 = fa_pal_texel(param);\n    int _1094 = min(int(_1089.x), 64);\n    int _1098 = int(_1089.y);\n    int _1103 = max(int(_1089.z), 1);\n    int _1107 = int(_1089.w);\n    int _1115 = (1 + (_1107 & 1)) + ((_1107 >> 1) & 1);\n    if (gl_VertexID >= _1098)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1146;\n    for (int i = 0; i < _1094; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1141 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1146 = _1141.xy;\n        }\n        else\n        {\n            _1146 = _1141.zw;\n        }\n        int param_2 = ((int(_1146.x) * _1098) + gl_VertexID) * _1115;\n        int param_3 = _1103;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1146.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1182 = int(fa_skin[0].z);\n    int hp = _1182;\n    if (_1182 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1490 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1490) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1290;\n    if (has_prev)\n    {\n        _1290 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1290 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1305 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1609 = _1305.uv;\n    VertexData param_6 = _1305;\n    vertex(param_6);\n    _1609 = param_6.uv;\n    mat4 _1313 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1320 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1339 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1320;\n    vec4 clip = _1339;\n    vec4 param_7 = _1339;\n    vec4 _1345 = fa_retro_snap(param_7);\n    clip = _1345;\n    vec2 param_8 = _1609;\n    vec4 param_9 = _1345;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1313 * _1320).z;\n    fa_pre_r0 = vec3(_1313[0].x, _1313[1].x, _1313[2].x);\n    fa_pre_r1 = vec3(_1313[0].y, _1313[1].y, _1313[2].y);\n    fa_pre_r2 = vec3(_1313[0].z, _1313[1].z, _1313[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1290)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1320).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1572 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1572;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_417",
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
            "inst_name": "_1286",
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
            "inst_name": "_214",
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
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_175",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _273 = int(fa_skin[0].y);\n    return (_273 == (-2)) ? fa_anim_header : _273;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _283 = fa_morph_header();\n    if (_283 < 0)\n    {\n        return;\n    }\n    int param = _283;\n    vec4 _292 = fa_pal_texel(param);\n    int _298 = min(int(_292.x), 64);\n    int _302 = int(_292.y);\n    int _307 = max(int(_292.z), 1);\n    int _311 = int(_292.w);\n    int _314 = _311 & 1;\n    int _315 = 1 + _314;\n    int _319 = _315 + ((_311 >> 1) & 1);\n    if (gl_VertexID >= _302)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _359;\n    for (int i = 0; i < _298; i++)\n    {\n        int param_1 = (_283 + 1) + (i >> 1);\n        vec4 _354 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _359 = _354.xy;\n        }\n        else\n        {\n            _359 = _354.zw;\n        }\n        int _377 = ((int(_359.x) * _302) + gl_VertexID) * _319;\n        int param_2 = _377;\n        int param_3 = _307;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _359.y);\n        if (shading)\n        {\n            if (_314 != 0)\n            {\n                int param_4 = _377 + 1;\n                int param_5 = _307;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _359.y);\n            }\n            if ((_311 & 2) != 0)\n            {\n                int param_6 = _377 + _315;\n                int param_7 = _307;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _359.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _436 = tangent;\n    vec3 _438 = _436.xyz + dt;\n    tangent.x = _438.x;\n    tangent.y = _438.y;\n    tangent.z = _438.z;\n    bool _452;\n    if (shading)\n    {\n        _452 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _452 = shading;\n    }\n    if (_452)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_311 & 2) != 0)\n        {\n            vec4 _468 = tangent;\n            vec4 _470 = tangent;\n            vec4 _475 = tangent;\n            vec3 _477 = _475.xyz * inversesqrt(max(dot(_468.xyz, _470.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _477.x;\n            tangent.y = _477.y;\n            tangent.z = _477.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_205",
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
            "inst_name": "_269",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _246 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _246) & 65535u);\n    return float((weights[i >> 1] >> _246) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _294 = int(fa_skin[1].x);\n    if (_294 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _311 = uintBitsToFloat(weights[i]);\n            int _324 = base + ((int(joints[i]) + ((_311 < 0.0) ? 256 : 0)) * 3);\n            float _327 = abs(_311);\n            int param = _324;\n            r0 += (fa_pal_texel(param) * _327);\n            int param_1 = _324 + 1;\n            r1 += (fa_pal_texel(param_1) * _327);\n            int param_2 = _324 + 2;\n            r2 += (fa_pal_texel(param_2) * _327);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _294)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _378 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_378 == 0.0)\n            {\n                break;\n            }\n            int _389 = base + (param_6 * 3);\n            total += _378;\n            int param_7 = _389;\n            r0 += (fa_pal_texel(param_7) * _378);\n            int param_8 = _389 + 1;\n            r1 += (fa_pal_texel(param_8) * _378);\n            int param_9 = _389 + 2;\n            r2 += (fa_pal_texel(param_9) * _378);\n        }\n        if ((_294 < 8) && (total > 0.0))\n        {\n            vec4 _427 = vec4(total);\n            r0 /= _427;\n            r1 /= _427;\n            r2 /= _427;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _140 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _140, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _140), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _560 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _560;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_194",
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
            "inst_name": "_280",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _272 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _272) & 65535u);\n    return float((weights[i >> 1] >> _272) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _320 = int(fa_skin[1].x);\n    if (_320 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _337 = uintBitsToFloat(weights[i]);\n            int _350 = base + ((int(joints[i]) + ((_337 < 0.0) ? 256 : 0)) * 3);\n            float _353 = abs(_337);\n            int param = _350;\n            r0 += (fa_pal_texel(param) * _353);\n            int param_1 = _350 + 1;\n            r1 += (fa_pal_texel(param_1) * _353);\n            int param_2 = _350 + 2;\n            r2 += (fa_pal_texel(param_2) * _353);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _320)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _404 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_404 == 0.0)\n            {\n                break;\n            }\n            int _415 = base + (param_6 * 3);\n            total += _404;\n            int param_7 = _415;\n            r0 += (fa_pal_texel(param_7) * _404);\n            int param_8 = _415 + 1;\n            r1 += (fa_pal_texel(param_8) * _404);\n            int param_9 = _415 + 2;\n            r2 += (fa_pal_texel(param_9) * _404);\n        }\n        if ((_320 < 8) && (total > 0.0))\n        {\n            vec4 _453 = vec4(total);\n            r0 /= _453;\n            r1 /= _453;\n            r2 /= _453;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _532 = int(fa_skin[0].y);\n    return (_532 == (-2)) ? fa_anim_header : _532;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _542 = fa_morph_header();\n    if (_542 < 0)\n    {\n        return;\n    }\n    int param = _542;\n    vec4 _551 = fa_pal_texel(param);\n    int _557 = min(int(_551.x), 64);\n    int _561 = int(_551.y);\n    int _566 = max(int(_551.z), 1);\n    int _570 = int(_551.w);\n    int _573 = _570 & 1;\n    int _574 = 1 + _573;\n    int _578 = _574 + ((_570 >> 1) & 1);\n    if (gl_VertexID >= _561)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _618;\n    for (int i = 0; i < _557; i++)\n    {\n        int param_1 = (_542 + 1) + (i >> 1);\n        vec4 _613 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _618 = _613.xy;\n        }\n        else\n        {\n            _618 = _613.zw;\n        }\n        int _636 = ((int(_618.x) * _561) + gl_VertexID) * _578;\n        int param_2 = _636;\n        int param_3 = _566;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _618.y);\n        if (shading)\n        {\n            if (_573 != 0)\n            {\n                int param_4 = _636 + 1;\n                int param_5 = _566;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _618.y);\n            }\n            if ((_570 & 2) != 0)\n            {\n                int param_6 = _636 + _574;\n                int param_7 = _566;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _618.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _695 = tangent;\n    vec3 _697 = _695.xyz + dt;\n    tangent.x = _697.x;\n    tangent.y = _697.y;\n    tangent.z = _697.z;\n    bool _711;\n    if (shading)\n    {\n        _711 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _711 = shading;\n    }\n    if (_711)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_570 & 2) != 0)\n        {\n            vec4 _727 = tangent;\n            vec4 _729 = tangent;\n            vec4 _734 = tangent;\n            vec3 _736 = _734.xyz * inversesqrt(max(dot(_727.xyz, _729.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _736.x;\n            tangent.y = _736.y;\n            tangent.z = _736.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _161 = cross(model[1].xyz, model[2].xyz);\n    float _166 = (dot(model[0].xyz, _161) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_161 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _166, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _166), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _827 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _827;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_220",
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
            "inst_name": "_306",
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
