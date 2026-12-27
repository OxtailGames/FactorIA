{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "63db66cfe57b492c0bf0870334b6f25602d52114be882351142736c01e755dbd",
  "slang": "glsl430",
  "params": [
    "offset"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _207 = (dot(model[0].xyz, _203) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _207, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _207), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _292 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _434 = _292.uv;\n    VertexData param_6 = _292;\n    vertex(param_6);\n    _434 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _323 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _323;\n    vec4 param_7 = _323;\n    vec4 _326 = fa_retro_snap(param_7);\n    clip = _326;\n    vec2 param_8 = _434;\n    vec4 param_9 = _326;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5427[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8620;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8620 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8620 = uv;\n    }\n    return _8620;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1699 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1706;\n    if (!_1699)\n    {\n        _1706 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1706 = _1699;\n    }\n    bool _1714;\n    if (!_1706)\n    {\n        _1714 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1714 = _1706;\n    }\n    bool _1721;\n    if (!_1714)\n    {\n        _1721 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1721 = _1714;\n    }\n    bool _1728;\n    if (!_1721)\n    {\n        _1728 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1728 = _1721;\n    }\n    if (_1728)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1738 = vec4(world_pos, 1.0);\n    float _1744 = dot(fa_mesh_fs_params[16], _1738);\n    if (!(_1744 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1766 = vec2(dot(fa_mesh_fs_params[14], _1738), dot(fa_mesh_fs_params[15], _1738)) / vec2(_1744);\n    int _1770 = int(fa_mesh_fs_params[18].x);\n    int _1774 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1774) + clamp(int(floor(((_1766.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1774 - 1)) * _1770)) + clamp(int(floor(((_1766.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1770 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1850 = fa_cluster_texel(param);\n    return ivec2(int(_1850.x), int(_1850.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7373 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7376 = fwidth(_7373);\n    bool _7379 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7386;\n    if (!_7379)\n    {\n        _7386 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7386 = _7379;\n    }\n    if (_7386)\n    {\n        fa_rt_slope = min(1.5 * _7376, 0.100000001490116119384765625 * _7373);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7401 = fa_cluster_lookup(param);\n    fa_cl_slot = _7401.x;\n    fa_cl_local = _7401.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8604 = fa_linear_to_srgb(param);\n        c = _8604;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8612 = fa_srgb_to_linear(param_1);\n            c = _8612;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _625;\n    if (i.front_facing)\n    {\n        _625 = i.world_normal;\n    }\n    else\n    {\n        _625 = -i.world_normal;\n    }\n    vec3 _649 = normalize(i.world_tangent.xyz - (_625 * dot(_625, i.world_tangent.xyz)));\n    vec3 _676 = normalize(((_649 * m.x) + ((cross(_625, _649) * i.world_tangent.w) * m.y)) + (_625 * m.z));\n    vec3 _679;\n    if (i.front_facing)\n    {\n        _679 = _676;\n    }\n    else\n    {\n        _679 = -_676;\n    }\n    return _679;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8766 = fa_tex_fix(param_2, param_3);\n    vec4 _12237 = base_t;\n    _12237.x = _8766.x;\n    _12237.y = _8766.y;\n    _12237.z = _8766.z;\n    base_t = _12237;\n    vec4 _8780 = (_12237 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11952 = i.world_normal;\n    vec2 _11975 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8815 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8815 * 2.0) - vec3(1.0);\n        bool _8822 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8829;\n        if (_8822)\n        {\n            _8829 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8829 = _8822;\n        }\n        if (_8829)\n        {\n            _11975 = m.xy;\n        }\n        else\n        {\n            vec3 _8838 = m;\n            vec2 _8840 = _8838.xy * fa_mesh_fs_params[6].x;\n            vec3 _12245 = _8838;\n            _12245.x = _8840.x;\n            _12245.y = _8840.y;\n            m = _12245;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12245;\n            _11952 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8870 = fa_tex_fix(param_12, param_13);\n    vec4 _12248 = mrt;\n    _12248.x = _8870.x;\n    _12248.y = _8870.y;\n    _12248.z = _8870.z;\n    mrt = _12248;\n    vec4 _8900 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8900.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8911 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8943 = fa_tex_fix(param_20, param_21);\n    float _11957 = fa_mesh_fs_params[20].x;\n    float _11958 = fa_mesh_fs_params[20].y;\n    float _11961 = fa_mesh_fs_params[20].z;\n    float _11960 = fa_mesh_fs_params[21].w;\n    float _11963 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11957 *= _8911.y;\n            _11958 *= _8911.z;\n            _11960 *= _8900.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11961 *= mrt.x;\n            _11963 *= mrt.w;\n        }\n    }\n    return Surface(_8780.xyz, _8780.w, _11952, clamp(fa_mesh_fs_params[5].x * _8870.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8870.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8911.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8943), _11957, _11958, fa_mesh_fs_params[21].xyz, _11960, _11961, fa_mesh_fs_params[20].w, _11963, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11975);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1930 = rect.zw - rect.xy;\n    vec2 _1934 = _1930 * atlas;\n    vec2 _1938 = ddx * _1934;\n    vec2 _1942 = ddy * _1934;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1930), clamp(0.5 * log2(max(max(dot(_1938, _1938), dot(_1942, _1942)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1975 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1982;\n    if (!_1975)\n    {\n        _1982 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1982 = _1975;\n    }\n    if (_1982)\n    {\n        return;\n    }\n    vec3 _1988 = dFdx(world_pos);\n    vec3 _1991 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1995 = fa_cluster_texel(param);\n    int _1999 = int(_1995.w);\n    if (_1999 < 1)\n    {\n        return;\n    }\n    int _2009 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2009;\n    vec4 _2013 = fa_light_texel(param_1);\n    vec2 _2016 = _2013.yz;\n    int _2020 = int(_2013.w);\n    int param_2 = _2009 + 1;\n    vec4 _2025 = fa_light_texel(param_2);\n    float _2026 = _2025.x;\n    int _2032 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2036 = int(_1995.z);\n    vec3 _2301;\n    for (int k = 0; k < _1999; k++)\n    {\n        int _2049 = _2036 + k;\n        int param_3 = _2020 + (_2049 >> 2);\n        int _2066 = (_2009 + 2) + (int(fa_light_texel(param_3)[_2049 & 3]) * 7);\n        int param_4 = _2066 + 6;\n        vec4 _2071 = fa_light_texel(param_4);\n        if (((int(_2071.w + 0.5) >> _2032) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2066;\n        vec4 _2086 = fa_light_texel(param_5);\n        int param_6 = _2066 + 1;\n        vec4 _2091 = fa_light_texel(param_6);\n        int param_7 = _2066 + 2;\n        vec4 _2096 = fa_light_texel(param_7);\n        vec3 _2099 = _2086.xyz;\n        float _2104 = dot(_2099, world_pos) + _2086.w;\n        vec3 _2106 = _2091.xyz;\n        float _2111 = dot(_2106, world_pos) + _2091.w;\n        vec3 _2113 = _2096.xyz;\n        float _2118 = dot(_2113, world_pos) + _2096.w;\n        bool _2123 = abs(_2104) > 0.5;\n        bool _2131;\n        if (!_2123)\n        {\n            _2131 = abs(_2111) > 0.5;\n        }\n        else\n        {\n            _2131 = _2123;\n        }\n        bool _2139;\n        if (!_2131)\n        {\n            _2139 = abs(_2118) > 0.5;\n        }\n        else\n        {\n            _2139 = _2131;\n        }\n        if (_2139)\n        {\n            continue;\n        }\n        float _2154 = clamp(dot(geo_normal, normalize(_2113)) * _2071.z, 0.0, 1.0);\n        if (_2154 <= 0.0)\n        {\n            continue;\n        }\n        float _2174 = (clamp((0.5 - abs(_2118)) * 10.0, 0.0, 1.0) * _2154) * _2071.x;\n        vec2 _2182 = vec2(_2104 + 0.5, 0.5 - _2111);\n        vec2 _2192 = vec2(dot(_2099, _1988), dot(_2106, _1988));\n        vec2 _2202 = vec2(dot(_2099, _1991), dot(_2106, _1991));\n        int param_8 = _2066 + 5;\n        vec4 _2207 = fa_light_texel(param_8);\n        int param_9 = _2066 + 3;\n        vec4 _2212 = fa_light_texel(param_9);\n        int param_10 = _2066 + 4;\n        vec4 _2217 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2207.xyz;\n        bool _2227 = _2212.z > _2212.x;\n        if (_2227)\n        {\n            vec4 param_11 = _2212;\n            vec2 param_12 = _2182;\n            vec2 param_13 = _2016;\n            vec2 param_14 = _2192;\n            vec2 param_15 = _2202;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2026 > 0.5) && (_2026 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2253 = fa_dc_to_linear(param_16);\n                vec4 _12053 = tx;\n                _12053.x = _2253.x;\n                _12053.y = _2253.y;\n                _12053.z = _2253.z;\n                tx = _12053;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2174 * tex_a) * _2207.w, 0.0, 1.0)));\n        if (_2217.z > _2217.x)\n        {\n            vec4 param_17 = _2217;\n            vec2 param_18 = _2182;\n            vec2 param_19 = _2016;\n            vec2 param_20 = _2192;\n            vec2 param_21 = _2202;\n            vec4 _2297 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2026 > 1.5)\n            {\n                vec3 param_22 = _2297.xyz;\n                vec3 _2307 = fa_dc_to_srgb(param_22);\n                _2301 = _2307;\n            }\n            else\n            {\n                _2301 = _2297.xyz;\n            }\n            vec3 _2316 = (_2301 * 2.0) - vec3(1.0);\n            vec2 _2321 = _2316.xy * _2071.y;\n            vec3 _2343 = (normalize(_2099) * _2321.x) + (normalize(_2106) * _2321.y);\n            vec3 _2346 = normalize(normal);\n            normal = normalize(mix(_2346, normalize((_2346 * max(_2316.z, 0.0500000007450580596923828125)) + (_2343 - (_2346 * dot(_2346, _2343)))), vec3(clamp(_2174 * (_2227 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9272 = ix < org.x;\n    bool _9281;\n    if (!_9272)\n    {\n        _9281 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9281 = _9272;\n    }\n    bool _9289;\n    if (!_9281)\n    {\n        _9289 = iz < org.y;\n    }\n    else\n    {\n        _9289 = _9281;\n    }\n    bool _9298;\n    if (!_9289)\n    {\n        _9298 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9298 = _9289;\n    }\n    if (_9298)\n    {\n        return 0.0;\n    }\n    int _9308 = ((ix & 31) * 32) + (iz & 31);\n    int _9313 = base + (_9308 >> 2);\n    vec4 _9324 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9313 & 1023, _9313 >> 10), 0);\n    int _9327 = _9308 & 3;\n    float _9331;\n    if (_9327 == 0)\n    {\n        _9331 = _9324.x;\n    }\n    else\n    {\n        float _9339;\n        if (_9327 == 1)\n        {\n            _9339 = _9324.y;\n        }\n        else\n        {\n            float _9347;\n            if (_9327 == 2)\n            {\n                _9347 = _9324.z;\n            }\n            else\n            {\n                _9347 = _9324.w;\n            }\n            _9339 = _9347;\n        }\n        _9331 = _9339;\n    }\n    return float(y < (_9331 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9377 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9382 = _9377.xz - vec2(0.5);\n    vec2 _9385 = floor(_9382);\n    vec2 _9389 = _9382 - _9385;\n    int _9393 = int(_9385.x);\n    int _9397 = int(_9385.y);\n    int _9401 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9409 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9393;\n    int param_1 = _9397;\n    float _9417 = _9377.y;\n    float param_2 = _9417;\n    int param_3 = _9401;\n    ivec2 param_4 = _9409;\n    int _9425 = _9393 + 1;\n    int param_5 = _9425;\n    int param_6 = _9397;\n    float param_7 = _9417;\n    int param_8 = _9401;\n    ivec2 param_9 = _9409;\n    int _9439 = _9397 + 1;\n    int param_10 = _9393;\n    int param_11 = _9439;\n    float param_12 = _9417;\n    int param_13 = _9401;\n    ivec2 param_14 = _9409;\n    int param_15 = _9425;\n    int param_16 = _9439;\n    float param_17 = _9417;\n    int param_18 = _9401;\n    ivec2 param_19 = _9409;\n    float _9469 = _9389.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9469), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9469), _9389.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9059 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9069 = _9059 + vec3(dot(_9059, _9059.yzx + vec3(33.3300018310546875)));\n    return fract((_9069.x + _9069.y) * _9069.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9083 = floor(p);\n    vec2 _9086 = fract(p);\n    vec2 _9094 = (_9086 * _9086) * (vec2(3.0) - (_9086 * 2.0));\n    vec2 _9099 = mod(_9083, vec2(period));\n    vec2 _9106 = mod(_9083 + vec2(1.0), vec2(period));\n    vec2 param = _9099;\n    vec2 param_1 = vec2(_9106.x, _9099.y);\n    float _9118 = _9094.x;\n    vec2 param_2 = vec2(_9099.x, _9106.y);\n    vec2 param_3 = _9106;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9118), mix(fa_hash21(param_2), fa_hash21(param_3), _9118), _9094.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9161 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9161 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9169 = xz * 3.0;\n    vec2 _9175 = mod(floor(_9169), vec2(3840.0));\n    vec2 param = _9175 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9193 = fract(_9169) - vec2(0.5);\n    vec2 param_1 = _9175 + vec2(3.0);\n    vec2 param_2 = _9175 + vec2(29.0);\n    vec2 _9211 = _9193 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9175 + vec2(17.0);\n    float _9223 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9226 = length(_9211);\n    float _9231 = _9226 - (_9223 * 0.3499999940395355224609375);\n    return (_9211 / vec2(max(_9226, 9.9999997473787516355514526367188e-05))) * ((sin(_9231 * 70.0) * (((1.0 - _9223) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9231)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9193.x), abs(_9193.y))))) * _9161);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9485 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9485;\n    float _9489 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9489;\n    float _9493 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9493;\n    if (((_9485 <= 0.0) && (_9489 <= 0.0)) && (_9493 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9511 = 1.0 - fa_shelter(param);\n    float _9513 = wet;\n    float _9514 = _9513 * _9511;\n    wet = _9514;\n    float _9516 = snow;\n    float _9517 = _9516 * _9511;\n    snow = _9517;\n    float _9519 = pud;\n    float _9520 = _9519 * _9511;\n    pud = _9520;\n    if (((_9514 <= 0.0) && (_9517 <= 0.0)) && (_9520 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9535 = s.normal;\n    float _9539 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9535).y);\n    float _9542 = s.metallic;\n    float _9544 = 1.0 - clamp(_9542, 0.0, 1.0);\n    float _9548 = 1.0 - _9539;\n    float _9549 = wet * _9548;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9549) * _9544));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9549);\n    float _9572 = (0.300000011920928955078125 * _9549) * _9544;\n    if (_9572 > s.clearcoat)\n    {\n        s.clearcoat = _9572;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9585;\n    if (pud > 0.0)\n    {\n        _9585 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9585 = 0.0;\n    }\n    if (_9585 > 0.0)\n    {\n        vec2 _9603 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9603 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9603 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9636 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9585) * _9548;\n        if (_9636 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9636));\n            float _9651 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9651 > 0.0)\n            {\n                vec2 param_5 = _9603;\n                float param_6 = _9651;\n                float param_7 = fa_footprint;\n                vec2 _9663 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9663.x, 0.0, _9663.y) * _9636);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9636));\n            s.metallic *= (1.0 - _9636);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9636);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9636);\n            s.clearcoat = max(s.clearcoat, _9636);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9539 * 0.949999988079071044921875));\n    s.metallic *= _9548;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9539);\n    s.clearcoat *= _9548;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5353 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5361 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5364 = int(_5353);\n    int _5367 = int(_5361);\n    float _5377 = _5361 - float(_5367);\n    int _5431 = (_5364 * 9) + _5367;\n    int _5451 = ((_5364 + 1) * 9) + _5367;\n    return mix(mix(_5427[_5431], _5427[_5431 + 1], _5377), mix(_5427[_5451], _5427[_5451 + 1], _5377), _5353 - float(_5364));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11861 = false;\n    float _11862 = 1.0;\n    float _11863 = 1.0;\n    float _11864 = 1.0;\n    float _11865 = 0.0;\n    float _11866 = 0.0;\n    float _11867 = 0.0;\n    float _11868 = 0.0;\n    float _11870 = 1.0;\n    bool _11871 = false;\n    vec3 _11872 = vec3(0.0);\n    float _11873 = 1.0;\n    float _11874 = 1.0;\n    float _11875 = 1.0;\n    float _11876 = 0.0;\n    float _11877 = 0.0;\n    vec3 _11878 = vec3(1.0, 0.0, 0.0);\n    vec3 _11879 = vec3(0.0, 0.0, 1.0);\n    float _11880 = 1.0;\n    float _11881 = 1.0;\n    bool _11882 = false;\n    float _11883 = 0.0;\n    vec3 _11884 = vec3(1.0, 0.0, 0.0);\n    float _11885 = 0.0;\n    float _11886 = 0.0;\n    vec3 _11887 = vec3(1.0);\n    float _11888 = 0.0;\n    float _5511 = clamp(s.specular, 0.0, 1.0);\n    float _5515 = clamp(s.ior, 1.0, 3.0);\n    bool _5520 = (_5511 != 1.0) || (_5515 != 1.5);\n    bool _5529;\n    if (!_5520)\n    {\n        _5529 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5529 = _5520;\n    }\n    if (_5529)\n    {\n        float _5537 = (_5515 - 1.0) / (_5515 + 1.0);\n        f0 = mix(min(vec3(_5537 * _5537) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5511, s.albedo, vec3(metallic));\n        _11862 = mix(_5511, 1.0, metallic);\n        _11861 = true;\n    }\n    float _5564 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5564 > 0.0)\n    {\n        float _5572 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11865 = _5564;\n        _11866 = _5572;\n        float _5579 = _5572 * _5572;\n        _11867 = _5579;\n        _11868 = _5579 * _5579;\n        float _5591 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11870 = _5591;\n        _11863 = 1.0 - (_5564 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5591, 0.0, 1.0), 5.0))));\n        _11861 = true;\n    }\n    vec3 _5610 = max(s.sheen_color, vec3(0.0));\n    float _5619 = max(_5610.x, max(_5610.y, _5610.z));\n    if (_5619 > 0.0)\n    {\n        float _5627 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11871 = true;\n        _11872 = _5610;\n        _11873 = _5627;\n        _11874 = _5627 * _5627;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5627;\n        float _5644 = fa_sheen_albedo(param, param_1);\n        _11876 = _5644;\n        _11875 = 1.0 - min(_5619 * _5644, 1.0);\n        _11861 = true;\n    }\n    _11864 = _11863 * _11875;\n    float _5663 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5663 != 0.0)\n    {\n        vec3 _5678 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5678;\n        if (dot(_5678, _5678) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5690 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5690.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5690.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5690.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5694 = t;\n        vec3 _5695 = normalize(_5694);\n        t = _5695;\n        vec3 _5720 = normalize((_5695 * cos(s.anisotropy_rotation)) + ((cross(n, _5695) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11878 = _5720;\n        _11879 = cross(n, _5720);\n        float _5730 = roughness * roughness;\n        float _5736 = mix(_5730, 1.0, _5663 * _5663);\n        bool _5738 = _5663 > 0.0;\n        _11880 = _5738 ? _5736 : _5730;\n        _11881 = _5738 ? _5730 : _5736;\n        _11877 = _5663;\n        _11861 = true;\n    }\n    float _5755 = clamp(s.hair, 0.0, 1.0);\n    if (_5755 > 0.0)\n    {\n        vec3 _5770 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5770;\n        if (dot(_5770, _5770) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5781 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5781.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5781.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5781.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5785 = t_1;\n        vec3 _5786 = normalize(_5785);\n        t_1 = _5786;\n        vec3 _5795 = cross(n, _5786) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11884 = normalize((t_1 * s.hair_flow.x) + (_5795 * s.hair_flow.y));\n        }\n        else\n        {\n            _11884 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5795 * sin(s.anisotropy_rotation)));\n        }\n        _11882 = true;\n        _11883 = _5755;\n        _11885 = clamp(s.hair_shift, -1.0, 1.0);\n        _11886 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11887 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11888 = clamp(s.hair_wrap, 0.0, 1.0) * _5755;\n        _11861 = true;\n    }\n    return FaLayers(_11861, _11862, _11863, _11864, _11865, _11866, _11867, _11868, i.world_normal, _11870, _11871, _11872, _11873, _11874, _11875, _11876, _11877, _11878, _11879, _11880, _11881, _11882, _11883, _11884, _11885, _11886, _11887, _11888);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4508 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4508;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5164 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5169 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5164 > 0.0005000000237487256526947021484375)\n    {\n        if (_5169)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5164;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5164;\n        }\n    }\n    bool _5220 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5220)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5251 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5251)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5169 || _5220) || _5251)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4528 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4531 = _4528.x;\n    float _4533 = _4528.z;\n    vec2 e = vec2(_4531, _4533);\n    if (_4528.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4533)) * ((_4531 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4531)) * ((_4533 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9752 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9757 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9762 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9767 = fa_light_texel(param_3);\n    bool _9770 = _9767.z < 0.5;\n    bool _9778;\n    if (!_9770)\n    {\n        _9778 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9778 = _9770;\n    }\n    if (_9778)\n    {\n        return vec3(0.0);\n    }\n    float _9785 = max(_9752.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9788 = _9757.xyz;\n    vec3 _9792 = _9752.xyz;\n    vec3 _9796 = (fa_world_pos - _9792) / vec3(_9785);\n    vec3 _9805 = min(_9796 + vec3(0.5), (_9788 - vec3(0.5)) - _9796);\n    float _9814 = min(_9805.x, min(_9805.y, _9805.z));\n    if (!(_9814 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9829 = _9788 - vec3(1.0);\n    vec3 _9830 = clamp(_9796, vec3(0.0), _9829);\n    vec3 _9838 = min(floor(_9830), max(_9788 - vec3(2.0), vec3(0.0)));\n    vec3 _9842 = _9830 - _9838;\n    vec3 _9853 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9785));\n    int _9858 = int(_9762.y + 0.5);\n    float _9863 = 0.3257350027561187744140625 * n.y;\n    float _9867 = 0.3257350027561187744140625 * n.z;\n    float _9871 = 0.3257350027561187744140625 * n.x;\n    float _9878 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9885 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9894 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9901 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9914 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9921 = 8 + int(_9767.w);\n    float _9948;\n    float _9961;\n    float _9975;\n    for (int k = 0; k < _9921; k++)\n    {\n        float _9934 = float(k & 1);\n        float _9938 = float((k >> 1) & 1);\n        float _9942 = float((k >> 2) & 1);\n        if (_9934 > 0.5)\n        {\n            _9948 = _9842.x;\n        }\n        else\n        {\n            _9948 = 1.0 - _9842.x;\n        }\n        if (_9938 > 0.5)\n        {\n            _9961 = _9842.y;\n        }\n        else\n        {\n            _9961 = 1.0 - _9842.y;\n        }\n        if (_9942 > 0.5)\n        {\n            _9975 = _9842.z;\n        }\n        else\n        {\n            _9975 = 1.0 - _9842.z;\n        }\n        float _9985 = (_9948 * _9961) * _9975;\n        if (!(_9985 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9998 = min(_9838 + vec3(_9934, _9938, _9942), _9829);\n        int _10018 = int(((_9762.x + _9998.x) + (_9757.x * (_9998.y + (_9757.y * _9998.z)))) + 0.5);\n        vec2 _10033 = vec2(float(_10018 % _9858) * 10.0, 1024.0 + (float(_10018 / _9858) * 11.0));\n        vec2 param_4 = _10033 + vec2(9.5, 10.5);\n        vec4 _10041 = fa_gi_fetch(param_4);\n        bool _10044 = _10041.y < 0.5;\n        bool _10053;\n        if (!_10044)\n        {\n            _10053 = _10041.x > _9767.y;\n        }\n        else\n        {\n            _10053 = _10044;\n        }\n        if (_10053)\n        {\n            continue;\n        }\n        vec3 _10065 = _9853 - (_9792 + (_9998 * _9785));\n        float _10068 = length(_10065);\n        vec3 _10074 = _10065 / vec3(max(_10068, 9.9999997473787516355514526367188e-05));\n        float _10084 = max(9.9999997473787516355514526367188e-05, (dot(-_10074, n) + 1.0) * 0.5);\n        float w = _9985 * (_10084 * _10084);\n        vec3 param_5 = _10074;\n        vec2 param_6 = (_10033 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10103 = fa_gi_fetch(param_6);\n        float _10110 = _10068 / max(_9762.z, 9.9999997473787516355514526367188e-05);\n        float _10113 = _10103.x;\n        if (_10110 > _10113)\n        {\n            float _10126 = max(_10103.y - (_10113 * _10113), 0.0);\n            float _10131 = _10110 - _10113;\n            float _10140 = _10126 / max(_10126 + (_10131 * _10131), 9.9999999600419720025001879548654e-13);\n            w *= ((_10140 * _10140) * _10140);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10033 + vec2(0.5, 10.5);\n        vec2 param_8 = _10033 + vec2(1.5, 10.5);\n        vec2 param_9 = _10033 + vec2(2.5, 10.5);\n        vec2 param_10 = _10033 + vec2(3.5, 10.5);\n        vec2 param_11 = _10033 + vec2(4.5, 10.5);\n        vec2 param_12 = _10033 + vec2(5.5, 10.5);\n        vec2 param_13 = _10033 + vec2(6.5, 10.5);\n        vec2 param_14 = _10033 + vec2(7.5, 10.5);\n        vec2 param_15 = _10033 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9863)) + (fa_gi_fetch(param_9).xyz * _9867)) + (fa_gi_fetch(param_10).xyz * _9871)) + (fa_gi_fetch(param_11).xyz * _9878)) + (fa_gi_fetch(param_12).xyz * _9885)) + (fa_gi_fetch(param_13).xyz * _9894)) + (fa_gi_fetch(param_14).xyz * _9901)) + (fa_gi_fetch(param_15).xyz * _9914)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9814 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10264;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10264 = _9767.x;\n    }\n    else\n    {\n        _10264 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9762.w * _10264);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10285 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10293;\n    if (_10285)\n    {\n        _10293 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10293 = _10285;\n    }\n    vec4 _10294;\n    if (_10293)\n    {\n        _10294 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10294 = fa_mesh_fs_params[0];\n    }\n    vec3 _10306 = normalize(_10294.xyz - fa_world_pos);\n    int _10311 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10316 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10316) && (k < 8); k++)\n    {\n        int param = _10311 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10306;\n        vec3 _10341 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10346 = param_3 * left;\n        acc += (_10341 * _10346);\n        left -= _10346;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10375 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10375;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10417 = vec4(fa_world_pos, 1.0);\n        vec2 _10436 = vec2(dot(fa_mesh_fs_params[26], _10417), dot(fa_mesh_fs_params[27], _10417)) / vec2(max(dot(fa_mesh_fs_params[28], _10417), 9.9999997473787516355514526367188e-05));\n        float _10445;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10445 = (_10436.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10445 = 0.5 - (_10436.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10436.x * 0.5) + 0.5, _10445) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7343;\n    if (fa_lm.z > 0.5)\n    {\n        _7343 = 0.0;\n    }\n    else\n    {\n        _7343 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7354 = _7343 < 1.0;\n    bool _7360;\n    if (_7354)\n    {\n        int param = li;\n        _7360 = fa_light_baked(param);\n    }\n    else\n    {\n        _7360 = _7354;\n    }\n    return _7360 ? _7343 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7581 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7587;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7587 = normalize(_7581);\n    }\n    else\n    {\n        _7587 = normalize(_7581 - world_pos);\n    }\n    vec3 _7602;\n    if (dot(gn, _7587) < 0.0)\n    {\n        _7602 = -gn;\n    }\n    else\n    {\n        _7602 = gn;\n    }\n    return _7602;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _927 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _940 = (c - (ru * hx)) - p;\n        vec3 _946 = ru * (2.0 * hx);\n        float _952 = max(dot(_946, _946), 9.9999999392252902907785028219223e-09);\n        float _956 = dot(_940, _946);\n        float t = clamp((-_956) / _952, 0.0, 1.0);\n        if (_927)\n        {\n            float _971 = dot(r, _946);\n            float _977 = _952 - (_971 * _971);\n            if (abs(_977) > (9.9999997473787516355514526367188e-06 * _952))\n            {\n                t = clamp(((dot(r, _940) * _971) - _956) / _977, 0.0, 1.0);\n            }\n        }\n        return (p + _940) + (_946 * t);\n    }\n    vec3 q = p;\n    float _1009 = dot(r, axis);\n    bool _1017;\n    if (_927)\n    {\n        _1017 = abs(_1009) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1017 = _927;\n    }\n    if (_1017)\n    {\n        float _1027 = dot(c - p, axis) / _1009;\n        if (_1027 > 0.0)\n        {\n            q = p + (r * _1027);\n        }\n    }\n    vec3 _1040 = q - c;\n    vec2 xy = vec2(dot(_1040, ru), dot(_1040, uu));\n    if (shape > 0.5)\n    {\n        float _1055 = length(xy);\n        if (_1055 > hx)\n        {\n            xy *= (hx / _1055);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _691 = abs(d);\n    float _693 = _691.x;\n    float _695 = _691.y;\n    bool _696 = _693 >= _695;\n    bool _704;\n    if (_696)\n    {\n        _704 = _693 >= _691.z;\n    }\n    else\n    {\n        _704 = _696;\n    }\n    int _705;\n    if (_704)\n    {\n        _705 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _718;\n        if (_695 >= _691.z)\n        {\n            _718 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _718 = (d.z > 0.0) ? 4 : 5;\n        }\n        _705 = _718;\n    }\n    return _705;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _847 = dot(d, right);\n    float _851 = dot(d, up);\n    float _862;\n    if (((_847 * _847) + (_851 * _851)) > 1.0000000133514319600180897396058e-10)\n    {\n        _862 = atan(_851, _847) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _862 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_862 - floor(_862)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1093 = fa_light_base(param);\n    bool _1097 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1093;\n    vec4 _1101 = fa_light_texel(param_1);\n    int param_2 = _1093 + 1;\n    vec4 _1106 = fa_light_texel(param_2);\n    float _1109 = _1106.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1119 = _1097 && (_1109 > 2.5);\n    fa_light_is_area = _1119;\n    bool _1121 = _1109 < 0.5;\n    vec3 l;\n    if (_1121)\n    {\n        l = normalize(_1101.xyz);\n        if (_1097)\n        {\n            int param_3 = _1093 + 6;\n            vec4 _1135 = fa_light_texel(param_3);\n            if (_1135.z > 0.5)\n            {\n                int param_4 = _1093 + 4;\n                vec4 _1145 = fa_light_texel(param_4);\n                int param_5 = _1093 + 5;\n                vec4 _1150 = fa_light_texel(param_5);\n                vec2 param_6 = _1135.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1145.xyz) * _1145.w, (-dot(world_pos, _1150.xyz)) * _1150.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1180 = _1101.xyz;\n        vec3 _1182 = _1180 - world_pos;\n        vec3 to_light = _1182;\n        float _1185 = length(_1182);\n        float reach = _1185;\n        bool front = true;\n        if (_1119)\n        {\n            int param_8 = _1093 + 7;\n            reach = max(_1185 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1093 + 4;\n            vec4 _1209 = fa_light_texel(param_9);\n            int param_10 = _1093 + 5;\n            vec4 _1214 = fa_light_texel(param_10);\n            int param_11 = _1093 + 6;\n            vec4 _1219 = fa_light_texel(param_11);\n            float _1220 = _1219.w;\n            int param_12 = _1093 + 2;\n            vec3 _1227 = normalize(fa_light_texel(param_12).xyz);\n            bool _1229 = _1220 > 1.5;\n            bool _1237;\n            if (!_1229)\n            {\n                _1237 = dot(_1227, to_light) < 0.0;\n            }\n            else\n            {\n                _1237 = _1229;\n            }\n            front = _1237;\n            vec3 r = vec3(0.0);\n            bool _1244 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1255;\n            if (_1244)\n            {\n                _1255 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1255 = _1244;\n            }\n            vec4 _1256;\n            if (_1255)\n            {\n                _1256 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1256 = fa_mesh_fs_params[0];\n            }\n            vec3 _1269 = _1256.xyz - world_pos;\n            bool _1273 = dot(n, n) > 0.5;\n            bool _1281;\n            if (_1273)\n            {\n                _1281 = dot(_1269, _1269) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1281 = _1273;\n            }\n            if (_1281)\n            {\n                r = reflect(-normalize(_1269), normalize(n));\n            }\n            vec3 param_13 = _1180;\n            vec3 param_14 = _1227;\n            vec3 param_15 = _1209.xyz;\n            vec3 param_16 = _1214.xyz;\n            float param_17 = _1209.w;\n            float param_18 = _1214.w;\n            float param_19 = _1220;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1317 = length(to_light);\n        dist = _1317;\n        l = to_light / vec3(max(_1317, 9.9999997473787516355514526367188e-05));\n        float _1331 = reach / max(_1101.w, 0.001000000047497451305389404296875);\n        float _1337 = clamp(1.0 - (_1331 * _1331), 0.0, 1.0);\n        float _1339;\n        if (front)\n        {\n            _1339 = _1337 * _1337;\n        }\n        else\n        {\n            _1339 = 0.0;\n        }\n        atten = _1339;\n        bool _1350 = _1109 < 2.5;\n        if ((_1109 > 1.5) && _1350)\n        {\n            int param_22 = _1093 + 2;\n            vec4 _1358 = fa_light_texel(param_22);\n            float _1368 = _1358.w;\n            int param_23 = _1093 + 3;\n            vec4 _1373 = fa_light_texel(param_23);\n            float _1374 = _1373.x;\n            float cos_inner = _1374;\n            if (_1374 > 1.5)\n            {\n                cos_inner = mix(_1368, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1368, cos_inner, dot(-l, normalize(_1358.xyz)));\n        }\n        if (_1097 && (_1109 < 1.5))\n        {\n            int param_24 = _1093 + 6;\n            vec4 _1398 = fa_light_texel(param_24);\n            if (_1398.z > 0.5)\n            {\n                vec3 _1406 = -to_light;\n                int param_25 = _1093 + 4;\n                int param_26 = _1093 + 5;\n                vec3 _1420 = fa_light_texel(param_25).xyz;\n                vec3 _1424 = fa_light_texel(param_26).xyz;\n                vec3 _1433 = vec3(dot(_1406, _1420), dot(_1406, _1424), dot(_1406, cross(_1420, _1424)));\n                vec3 param_27 = _1433;\n                int _1437 = fa_cube_face(param_27);\n                int param_28 = _1437;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1464 = vec2(dot(_1433, cross(param_29, param_30)), dot(_1433, param_30)) / vec2(max(dot(_1433, param_29), 9.9999997473787516355514526367188e-05));\n                int _1468 = _1437 / 3;\n                vec2 param_31 = _1398.xy + (vec2(float(_1437 - (_1468 * 3)), float(_1468)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1464.x), 0.5 - (0.5 * _1464.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1093 + 7;\n            vec4 _1498 = fa_light_texel(param_33);\n            if (_1498.z > 0.5)\n            {\n                int param_34 = _1093 + 2;\n                int param_35 = _1093 + 4;\n                int param_36 = _1093 + 5;\n                vec2 param_37 = _1498.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1097 && _1350)\n            {\n                int param_42 = _1093 + 6;\n                vec4 _1545 = fa_light_texel(param_42);\n                int param_43 = _1093 + 7;\n                vec4 _1550 = fa_light_texel(param_43);\n                bool _1553 = _1545.z > 0.5;\n                bool _1560;\n                if (!_1553)\n                {\n                    _1560 = _1550.z > 0.5;\n                }\n                else\n                {\n                    _1560 = _1553;\n                }\n                if (_1560)\n                {\n                    int param_44 = _1093 + 2;\n                    vec4 _1567 = fa_light_texel(param_44);\n                    vec3 _1571 = normalize(_1567.xyz);\n                    int param_45 = _1093 + 4;\n                    vec4 _1576 = fa_light_texel(param_45);\n                    int param_46 = _1093 + 5;\n                    vec4 _1581 = fa_light_texel(param_46);\n                    if (_1553)\n                    {\n                        vec3 _1589 = -to_light;\n                        float _1596 = _1567.w;\n                        float _1612 = 0.5 / max(dot(_1589, _1571) * (sqrt(max(1.0 - (_1596 * _1596), 0.0)) / max(_1596, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1545.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1589, _1576.xyz) * _1612), 0.5 - (dot(_1589, _1581.xyz) * _1612));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1550.z > 0.5)\n                    {\n                        vec2 param_49 = _1550.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1571;\n                        vec3 param_52 = _1576.xyz;\n                        vec3 param_53 = _1581.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11849 = _1106.xyz * atten;\n    if (_1097)\n    {\n        _11849 *= fa_light_tint;\n    }\n    int _1681;\n    if (_1121)\n    {\n        _1681 = 0;\n    }\n    else\n    {\n        _1681 = ((_1109 > 1.5) && (_1109 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11849, atten, 1.0, dist, _1681);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2425;\n    if (i == 0)\n    {\n        _2425 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2441;\n        if (i == 1)\n        {\n            _2441 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2449;\n            if (i == 2)\n            {\n                _2449 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2449 = fa_shadows[24].w;\n            }\n            _2441 = _2449;\n        }\n        _2425 = _2441;\n    }\n    return _2425;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2482 = fa_shadow_depth(param, param_1);\n    float _2486;\n    if (conv.x < 0.5)\n    {\n        _2486 = _2482;\n    }\n    else\n    {\n        _2486 = (conv.y * conv.z) / (conv.z - (_2482 * (conv.z - conv.y)));\n    }\n    return _2486;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2386;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2386 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2386 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2386, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2532 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2538 = vec2(cos(_2532), sin(_2532));\n    vec2 dir = _2538;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2547;\n        if (k < 0.0)\n        {\n            _2547 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2547 = k;\n        }\n        float _2566 = clamp((_2547 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2585 = sqrt((float(i) + 0.5) * 0.0625) * _2566;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2585));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2599 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2599 < (zr - (_2585 * plane)))\n            {\n                sum += _2599;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2627 = sum / cnt;\n        float _2637;\n        if (k < 0.0)\n        {\n            _2637 = (-k) / max(_2627, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2637 = k;\n        }\n        radius = clamp(((max(zr - _2627, 0.0) * unit) * _2637) / texel_m, 1.5, 16.0);\n        dir = _2538;\n    }\n    float lit = 0.0;\n    int _2663 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2663; i_1++)\n    {\n        float _2682 = sqrt((float(i_1) + 0.5) / float(_2663)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2682));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2682 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2663);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2728 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2733 = clamp(dot(n, l), 0.0, 1.0);\n    float _2739 = sqrt(1.0 - (_2733 * _2733));\n    float _2747 = min(_2739 / max(_2733, 0.20000000298023223876953125), 4.0);\n    float _2752;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2752 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2752 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2777 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2752 * _2739)), 1.0);\n    float _2784 = _2777.x;\n    bool _2787 = _2784 < fa_shadows[ci * 1 + 16].x;\n    bool _2796;\n    if (!_2787)\n    {\n        _2796 = _2784 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2796 = _2787;\n    }\n    bool _2805;\n    if (!_2796)\n    {\n        _2805 = _2777.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2805 = _2796;\n    }\n    bool _2814;\n    if (!_2805)\n    {\n        _2814 = _2777.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2814 = _2805;\n    }\n    bool _2821;\n    if (!_2814)\n    {\n        _2821 = _2777.z > 1.0;\n    }\n    else\n    {\n        _2821 = _2814;\n    }\n    if (_2821)\n    {\n        return -1.0;\n    }\n    float _2829;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2829 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2829 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2777.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2777.z - ((_2829 * (1.0 + (0.5 * _2747))) / _2728);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2728;\n    float param_5 = _2728 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2747, 3.0)) * 0.5) / _2728;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3207 = int(fa_shadows[25].x + 0.5);\n    if (_3207 < 1)\n    {\n        return 1.0;\n    }\n    float _3222 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3207 - 1;\n    if (_3222 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3234 = _3207 > 1;\n    bool _3241;\n    if (_3234)\n    {\n        _3241 = _3222 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3241 = _3234;\n    }\n    if (_3241)\n    {\n        ci = 1;\n    }\n    bool _3245 = _3207 > 2;\n    bool _3252;\n    if (_3245)\n    {\n        _3252 = _3222 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3252 = _3245;\n    }\n    if (_3252)\n    {\n        ci = 2;\n    }\n    bool _3256 = _3207 > 3;\n    bool _3263;\n    if (_3256)\n    {\n        _3263 = _3222 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3263 = _3256;\n    }\n    if (_3263)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3274 = min(_3207, 4);\n    float _3315;\n    for (int c = ci; c < _3274; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3294 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3294;\n            break;\n        }\n        if (_3294 < 0.0)\n        {\n            continue;\n        }\n        s = _3294;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3315 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3315 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3334 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3315, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3222 - (fa_shadow_split_at(param_7) - _3334)) / _3334, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3366;\n        if ((ci + 1) < _3207)\n        {\n            _3366 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3366 = 1.0;\n        }\n        s = mix(s, _3366, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _3492 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3498;\n    if (_3492)\n    {\n        _3498 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3498 = _3492;\n    }\n    if (_3498)\n    {\n        float _3512 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3520 = vec4(fa_world_pos, 1.0);\n        float _3526 = dot(fa_mesh_fs_params[28], _3520);\n        if (_3526 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3545 = vec2(dot(fa_mesh_fs_params[26], _3520), dot(fa_mesh_fs_params[27], _3520)) / vec2(_3526);\n            float _3550 = (_3545.x * 0.5) + 0.5;\n            float _3554;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3554 = (_3545.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3554 = 0.5 - (_3545.y * 0.5);\n            }\n            bool _3570 = _3550 >= 0.0;\n            bool _3576;\n            if (_3570)\n            {\n                _3576 = _3550 < 1.0;\n            }\n            else\n            {\n                _3576 = _3570;\n            }\n            bool _3582;\n            if (_3576)\n            {\n                _3582 = _3554 >= 0.0;\n            }\n            else\n            {\n                _3582 = _3576;\n            }\n            bool _3588;\n            if (_3582)\n            {\n                _3588 = _3554 < 1.0;\n            }\n            else\n            {\n                _3588 = _3582;\n            }\n            if (_3588)\n            {\n                ivec2 _3604 = clamp(ivec2(vec2(_3550, _3554) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _3612 = texelFetch(fa_screen_tex_fa_shadow_smp, _3604, 0);\n                bool _3615 = _3612.w > 0.5;\n                bool _3631;\n                if (_3615)\n                {\n                    _3631 = abs(_3512 - _3612.x) <= (((0.00200000009499490261077880859375 * _3512) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3631 = _3615;\n                }\n                if (_3631)\n                {\n                    rt_hit = true;\n                    rt_vis = _3612.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _3651 = texelFetch(fa_screen_tex_fa_shadow_smp, _3604 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _3652 = _3651.x;\n                        if (_3652 < 16777214.0)\n                        {\n                            float param = _3652;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3665 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _3665)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3);\n    }\n    if (rt_hit)\n    {\n        float _3683;\n        if (_3665)\n        {\n            _3683 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3683 = rt_vis;\n        }\n        return _3683;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _3701 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _3708 = texelFetch(fa_screen_tex_fa_shadow_smp, _3701, 0);\n    bool _3711 = _3708.w > 0.5;\n    bool _3721;\n    if (_3711)\n    {\n        _3721 = abs(d - _3708.x) <= tol;\n    }\n    else\n    {\n        _3721 = _3711;\n    }\n    if (_3721)\n    {\n        best = min(best, mod(floor(_3708.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3701;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2887 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2894;\n    if (!_2887)\n    {\n        _2894 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2894 = _2887;\n    }\n    if (_2894)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2907 = fa_light_texel(param);\n    float _2908 = _2907.x;\n    if (_2908 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2917 = int(_2908 + 0.5);\n    int param_1 = _2917;\n    vec4 _2921 = fa_light_texel(param_1);\n    int param_2 = _2917 + 1;\n    vec4 _2926 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2929 = _2921.y;\n    if (_2929 > 0.0)\n    {\n        float _2946 = 1.0 - smoothstep(0.75 * _2929, _2929, length(world - fa_shadows[27].xyz));\n        fade = _2946;\n        if (_2946 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2921.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2970 = (_2917 + 2) + (face * 6);\n    int param_4 = _2970;\n    int param_5 = _2970 + 1;\n    int param_6 = _2970 + 3;\n    vec4 _2984 = fa_light_texel(param_6);\n    int param_7 = _2970 + 4;\n    vec4 _2989 = fa_light_texel(param_7);\n    int param_8 = _2970 + 5;\n    vec4 _2994 = fa_light_texel(param_8);\n    float _3006 = _2994.x * max(dot(_2984, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3011 = clamp(dot(n, l), 0.0, 1.0);\n    float _3034 = clamp(dot(n, _2984.xyz), -1.0, 1.0);\n    float _3053 = min(sqrt(1.0 - (_3034 * _3034)) / max(abs(dot(n, world - lpos)) / max(dot(_2984, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3056 = _2926.y;\n    float _3058;\n    if (_3056 > 0.0)\n    {\n        _3058 = _3056;\n    }\n    else\n    {\n        _3058 = 1.5 * _3006;\n    }\n    vec4 _3078 = vec4(world + (n * (_3058 * sqrt(1.0 - (_3011 * _3011)))), 1.0);\n    float _3082 = dot(_2984, _3078);\n    float _3085 = _2994.y;\n    if (_3082 < _3085)\n    {\n        return 1.0;\n    }\n    vec2 _3100 = vec2(dot(fa_light_texel(param_4), _3078), dot(fa_light_texel(param_5), _3078)) / vec2(_3082);\n    float _3102 = _3100.x;\n    bool _3105 = _3102 < _2989.x;\n    bool _3114;\n    if (!_3105)\n    {\n        _3114 = _3102 > _2989.z;\n    }\n    else\n    {\n        _3114 = _3105;\n    }\n    bool _3123;\n    if (!_3114)\n    {\n        _3123 = _3100.y < _2989.y;\n    }\n    else\n    {\n        _3123 = _3114;\n    }\n    bool _3132;\n    if (!_3123)\n    {\n        _3132 = _3100.y > _2989.w;\n    }\n    else\n    {\n        _3132 = _3123;\n    }\n    if (_3132)\n    {\n        return 1.0;\n    }\n    float _3138 = _2926.x;\n    float _3140;\n    if (_3138 > 0.0)\n    {\n        _3140 = _3138;\n    }\n    else\n    {\n        _3140 = 1.5 * _3006;\n    }\n    vec2 param_9 = _3100;\n    vec4 param_10 = _2989;\n    float param_11 = _3082 - (_3140 * (1.0 + (0.5 * _3053)));\n    float param_12 = _3006;\n    float param_13 = 1.0;\n    float param_14 = _2994.z * 0.25;\n    float param_15 = (_3006 * min(_3053, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3085, _2994.z);\n    int param_17 = int(_2921.z + 0.5);\n    float param_18 = _2921.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4045 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4051;\n    if (_4045)\n    {\n        _4051 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4051 = _4045;\n    }\n    bool _4057;\n    if (_4051)\n    {\n        _4057 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4057 = _4051;\n    }\n    if (_4057)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4069 = fa_light_texel(param);\n        float _4070 = _4069.z;\n        if (_4070 > 0.5)\n        {\n            traced = true;\n            float _4083 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4088 = fa_rt_slope;\n            float _4089 = ((0.00200000009499490261077880859375 * _4083) + 0.00999999977648258209228515625) + _4088;\n            vec4 _4095 = vec4(world, 1.0);\n            float _4100 = dot(fa_mesh_fs_params[28], _4095);\n            if (_4100 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4117 = vec2(dot(fa_mesh_fs_params[26], _4095), dot(fa_mesh_fs_params[27], _4095)) / vec2(_4100);\n                float _4122 = (_4117.x * 0.5) + 0.5;\n                float _4126;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4126 = (_4117.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4126 = 0.5 - (_4117.y * 0.5);\n                }\n                bool _4142 = _4122 >= 0.0;\n                bool _4148;\n                if (_4142)\n                {\n                    _4148 = _4122 < 1.0;\n                }\n                else\n                {\n                    _4148 = _4142;\n                }\n                bool _4154;\n                if (_4148)\n                {\n                    _4154 = _4126 >= 0.0;\n                }\n                else\n                {\n                    _4154 = _4148;\n                }\n                bool _4160;\n                if (_4154)\n                {\n                    _4160 = _4126 < 1.0;\n                }\n                else\n                {\n                    _4160 = _4154;\n                }\n                if (_4160)\n                {\n                    ivec2 _4167 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4178 = clamp(ivec2(vec2(_4122, _4126) * fa_mesh_fs_params[24].zw), ivec2(0), _4167 - ivec2(1));\n                    bool _4181 = _4070 < 1.5;\n                    float _4182;\n                    if (_4181)\n                    {\n                        _4182 = 1.0;\n                    }\n                    else\n                    {\n                        _4182 = (_4070 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4196 = texelFetch(fa_screen_tex_fa_shadow_smp, _4178, 0);\n                    bool _4199 = _4196.w > 0.5;\n                    bool _4209;\n                    if (_4199)\n                    {\n                        _4209 = abs(_4083 - _4196.x) <= _4089;\n                    }\n                    else\n                    {\n                        _4209 = _4199;\n                    }\n                    if (_4209)\n                    {\n                        best = mod(floor(_4196.z / _4182), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _4178;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4178 + ivec2(-1);\n                        ivec2 param_2 = _4167;\n                        float param_3 = _4083;\n                        float param_4 = _4089;\n                        float param_5 = _4182;\n                        float param_6 = best;\n                        float _4234 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4234;\n                        ivec2 param_7 = _4178 + ivec2(0, -1);\n                        ivec2 param_8 = _4167;\n                        float param_9 = _4083;\n                        float param_10 = _4089;\n                        float param_11 = _4182;\n                        float param_12 = _4234;\n                        float _4248 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4248;\n                        ivec2 param_13 = _4178 + ivec2(1, -1);\n                        ivec2 param_14 = _4167;\n                        float param_15 = _4083;\n                        float param_16 = _4089;\n                        float param_17 = _4182;\n                        float param_18 = _4248;\n                        float _4262 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4262;\n                        ivec2 param_19 = _4178 + ivec2(-1, 0);\n                        ivec2 param_20 = _4167;\n                        float param_21 = _4083;\n                        float param_22 = _4089;\n                        float param_23 = _4182;\n                        float param_24 = _4262;\n                        float _4276 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4276;\n                        ivec2 param_25 = _4178 + ivec2(1, 0);\n                        ivec2 param_26 = _4167;\n                        float param_27 = _4083;\n                        float param_28 = _4089;\n                        float param_29 = _4182;\n                        float param_30 = _4276;\n                        float _4290 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4290;\n                        ivec2 param_31 = _4178 + ivec2(-1, 1);\n                        ivec2 param_32 = _4167;\n                        float param_33 = _4083;\n                        float param_34 = _4089;\n                        float param_35 = _4182;\n                        float param_36 = _4290;\n                        float _4304 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4304;\n                        ivec2 param_37 = _4178 + ivec2(0, 1);\n                        ivec2 param_38 = _4167;\n                        float param_39 = _4083;\n                        float param_40 = _4089;\n                        float param_41 = _4182;\n                        float param_42 = _4304;\n                        float _4318 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4318;\n                        ivec2 param_43 = _4178 + ivec2(1);\n                        ivec2 param_44 = _4167;\n                        float param_45 = _4083;\n                        float param_46 = _4089;\n                        float param_47 = _4182;\n                        float param_48 = _4318;\n                        float _4332 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4332;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _4351 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_4167.x, 0), 0);\n                        float _4355;\n                        if (_4181)\n                        {\n                            _4355 = _4351.y;\n                        }\n                        else\n                        {\n                            float _4363;\n                            if (_4070 < 2.5)\n                            {\n                                _4363 = _4351.z;\n                            }\n                            else\n                            {\n                                _4363 = _4351.w;\n                            }\n                            _4355 = _4363;\n                        }\n                        if (_4355 < 16777214.0)\n                        {\n                            float param_49 = _4355;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4382 = !traced;\n    bool _4389;\n    if (!_4382)\n    {\n        _4389 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4389 = _4382;\n    }\n    if (_4389)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6540 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6547;\n    if (!_6540)\n    {\n        _6547 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6547 = _6540;\n    }\n    if (_6547)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6560 = fa_light_texel(param);\n    float _6561 = _6560.y;\n    float len = _6561;\n    if (_6561 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6571 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6579;\n    if (_6571)\n    {\n        _6579 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6579 = _6571;\n    }\n    vec4 _6580;\n    if (_6579)\n    {\n        _6580 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6580 = fa_mesh_fs_params[0];\n    }\n    float _6591 = length(world - _6580.xyz);\n    float _6600 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6591);\n    if (_6600 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6606 = len;\n    float _6609 = min(_6606, 0.89999997615814208984375 * dist);\n    len = _6609;\n    float _6614 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6591);\n    float _6619 = _6614 + (0.5 * _6609);\n    vec3 _6625 = world + (gn * _6614);\n    float _6627 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6688;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6642 = (float(k) + _6627) * 0.083333335816860198974609375;\n        vec3 _6650 = _6625 + (l * (_6642 * len));\n        vec4 _6656 = vec4(_6650, 1.0);\n        float _6661 = dot(fa_mesh_fs_params[28], _6656);\n        if (_6661 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6679 = vec2(dot(fa_mesh_fs_params[26], _6656), dot(fa_mesh_fs_params[27], _6656)) / vec2(_6661);\n        float _6683 = _6679.x * 0.5;\n        float _6684 = _6683 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6688 = (_6679.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6688 = 0.5 - (_6679.y * 0.5);\n        }\n        bool _6704 = _6684 < 0.0;\n        bool _6711;\n        if (!_6704)\n        {\n            _6711 = _6684 >= 1.0;\n        }\n        else\n        {\n            _6711 = _6704;\n        }\n        bool _6718;\n        if (!_6711)\n        {\n            _6718 = _6688 < 0.0;\n        }\n        else\n        {\n            _6718 = _6711;\n        }\n        bool _6725;\n        if (!_6718)\n        {\n            _6725 = _6688 >= 1.0;\n        }\n        else\n        {\n            _6725 = _6718;\n        }\n        if (_6725)\n        {\n            break;\n        }\n        vec4 _6749 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6684, _6688) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6749.w < 0.5)\n        {\n            continue;\n        }\n        float _6767 = (dot(fa_mesh_fs_params[29].xyz, _6650) + fa_mesh_fs_params[29].w) - _6749.x;\n        if ((_6767 > _6614) && (_6767 < _6619))\n        {\n            occ = max(occ, (1.0 - (_6642 * _6642)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6684, 0.5 - _6683), min(_6688, 1.0 - _6688))));\n        }\n    }\n    return 1.0 - (occ * _6600);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7427 = fa_baked_keep(param);\n    if (_7427 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7453 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11932 = _7453.color;\n    float _11933 = _7453.attenuation;\n    float _11934 = _7453.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7456 = _7453.type == 0;\n    if (_7456 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7453.direction;\n        float _7467 = fa_shadow_factor(param_5, param_6);\n        _11934 = _7467;\n        _11932 = (_11932 * _7467) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7480 = _7453.type != 0;\n        bool _7486;\n        if (_7480)\n        {\n            _7486 = _11933 > 0.0;\n        }\n        else\n        {\n            _7486 = _7480;\n        }\n        if (_7486)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7453.direction;\n            float _7505 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11934 = _7505;\n            _11932 = (_11932 * _7505) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7520 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7526;\n    if (_7520)\n    {\n        _7526 = _11933 > 0.0;\n    }\n    else\n    {\n        _7526 = _7520;\n    }\n    if (_7526)\n    {\n        float _7533;\n        if (_7456)\n        {\n            _7533 = 1000000000.0;\n        }\n        else\n        {\n            _7533 = _7453._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7453.direction;\n        float param_18 = _7533;\n        float _7551 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11934 *= _7551;\n        _11932 *= _7551;\n    }\n    float _7564 = _11933;\n    float _7565 = _7564 * _7427;\n    _11933 = _7565;\n    vec3 _7569 = _11932;\n    vec3 _7570 = _7569 * _7427;\n    _11932 = _7570;\n    return LightSample(_7453.direction, _7570, _7565, _11934, _7453._distance, _7453.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7641 = v - (n * dot(v, n));\n    vec3 t = _7641;\n    float _7645 = dot(_7641, _7641);\n    float l2 = _7645;\n    if (_7645 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7655;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7655 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7655 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7655;\n        l2 = dot(_7655, _7655);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _8042;\n    if ((j == 0) || (j == 7))\n    {\n        _8042 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8052;\n        if ((j == 3) || (j == 4))\n        {\n            _8052 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8052 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8042 = _8052;\n    }\n    float _8073;\n    if ((j == 1) || (j == 2))\n    {\n        _8073 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8082;\n        if ((j == 5) || (j == 6))\n        {\n            _8082 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8082 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8073 = _8082;\n    }\n    return (pc + (ex * _8042)) + (ey * _8073);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7690 = dot(a, a);\n    float _7694 = dot(b, b);\n    if ((_7690 < 1.0000000195414813782625560981111e-24) || (_7694 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7708 = a * inversesqrt(_7690);\n    vec3 _7713 = b * inversesqrt(_7694);\n    float _7717 = dot(_7708, _7713);\n    float _7720 = abs(_7717);\n    float g = (((((((((((0.0416471660137176513671875 * _7720) - 0.1924748718738555908203125) * _7720) + 0.4179156124591827392578125) * _7720) - 0.616057217121124267578125) * _7720) + 0.777722418308258056640625) * _7720) - 0.999542415142059326171875) * _7720) + 1.570791721343994140625;\n    if (_7717 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7717 * _7717), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7708, _7713) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7777 = a.z > 0.0;\n    bool _7781 = b.z > 0.0;\n    if (_7777 && _7781)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7777 != _7781)\n        {\n            vec3 _7816 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7816.z = 0.0;\n            if (_7777)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7816;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7816;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7816;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7816;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7865 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7891 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7917 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7943 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7865;\n    vec3 param_1 = _7891;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7891;\n    vec3 param_7 = _7917;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7917;\n    vec3 param_13 = _7943;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7943;\n    vec3 param_19 = _7865;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _8111 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _8129;\n    for (int k = 0; k < (2 * _8111); k++)\n    {\n        bool _8126 = k >= _8111;\n        if (_8126)\n        {\n            _8129 = k - _8111;\n        }\n        else\n        {\n            _8129 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_8111 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8175 = 2 * _8129;\n            int param_4 = _8175 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8175 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8175 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _8212 = bvec4(_8126);\n        vec4 param_16 = vec4(_8212.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _8212.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _8212.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _8212.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _8223 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8126)\n        {\n            vec2 _12214 = sum;\n            _12214.y = _12214.y + _8223;\n            sum = _12214;\n        }\n        else\n        {\n            vec2 _12217 = sum;\n            _12217.x = _12217.x + _8223;\n            sum = _12217;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8247 = fa_light_base(param);\n    int param_1 = _8247;\n    int param_2 = _8247 + 1;\n    int param_3 = _8247 + 2;\n    int param_4 = _8247 + 4;\n    vec4 _8269 = fa_light_texel(param_4);\n    int param_5 = _8247 + 5;\n    vec4 _8274 = fa_light_texel(param_5);\n    int param_6 = _8247 + 6;\n    vec4 _8279 = fa_light_texel(param_6);\n    float _8280 = _8279.w;\n    vec3 _8285 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8287 = _8280 < 1.5;\n    bool _8294;\n    if (_8287)\n    {\n        _8294 = dot(normalize(fa_light_texel(param_3).xyz), _8285) >= 0.0;\n    }\n    else\n    {\n        _8294 = _8287;\n    }\n    if (_8294)\n    {\n        return vec3(0.0);\n    }\n    bool _8303 = (_8280 > 0.5) && _8287;\n    float _8307 = _8303 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8310 = _8269.xyz;\n    float _8312 = _8269.w;\n    vec3 _8318 = _8274.xyz;\n    float _8320 = _8274.w;\n    vec3 up = _8318 * (_8320 * _8307);\n    float _8326;\n    if (_8303)\n    {\n        _8326 = (3.1415927410125732421875 * _8312) * _8312;\n    }\n    else\n    {\n        _8326 = (4.0 * _8312) * _8320;\n    }\n    if (_8280 > 1.5)\n    {\n        vec3 _8352 = cross(_8310, -_8285);\n        vec3 perp = _8352;\n        float _8356 = dot(_8352, _8352);\n        vec3 _8359;\n        if (_8356 > 1.0000000133514319600180897396058e-10)\n        {\n            _8359 = perp * inversesqrt(_8356);\n        }\n        else\n        {\n            _8359 = _8318;\n        }\n        perp = _8359;\n        up = _8359 * _8320;\n    }\n    float _8380 = max(_8326, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8390 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8390;\n    vec3 param_10 = n;\n    vec3 param_11 = _8285;\n    vec3 param_12 = _8390;\n    vec3 param_13 = n;\n    vec3 param_14 = _8310 * (_8312 * _8307);\n    vec3 param_15 = _8390;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8421 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8421;\n    vec2 param_21 = _8421 + vec2(64.0, 0.0);\n    vec4 _8431 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8280;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8443 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8443.x) + (((f0 * _8431.x) + ((vec3(f90) - f0) * _8431.y)) * _8443.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_8285, _8285)) + _8380) / _8380) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6151 = 1.0 / alpha;\n    return ((2.0 + _6151) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6151)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _6186 = max(dot(L.nc, l), 0.0);\n    float _6192 = max(dot(L.nc, h), 0.0);\n    float _6201 = ((_6192 * _6192) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6201) * _6201)) * (0.5 / max(mix((2.0 * _6186) * L.coat_ndv, _6186 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6186)) * _6186;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8480;\n    if (L.sheen_on)\n    {\n        _8480 = L.sheen_scale;\n    }\n    else\n    {\n        _8480 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8480);\n    vec3 _8493 = normalize(l + v);\n    int param = li;\n    vec3 _8504 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8513 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8493), 0.0);\n        float param_3 = _8513;\n        float param_4 = ndv;\n        result += ((L.sheen * _8504) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8513)) * _8513) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8493;\n        float param_8 = max(dot(v, _8493), 0.0);\n        result += (_8504 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6054 = tdh / at;\n    float _6058 = bdh / ab;\n    float _6070 = ((_6054 * _6054) + (_6058 * _6058)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6070) * _6070);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _6254 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6258 = max(_6254 * 0.25, 1.0);\n    float _6280 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6284 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6280) * pow(sqrt(max(1.0 - (_6280 * _6280), 0.0)), _6254)) * (_6254 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6284) * pow(sqrt(max(1.0 - (_6284 * _6284), 0.0)), _6258)) * (_6258 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6331 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6344 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6410 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6410) * _6410);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6344 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6331);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6344;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6344 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6331, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6331));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _3742 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _3749 = texelFetch(fa_screen_tex_fa_shadow_smp, _3742, 0);\n    float _3755 = abs(d - _3749.x);\n    if ((_3749.w > 0.5) && (_3755 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _3755;\n        fa_rt_many_px = _3742;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _3772 = vec4(world, 1.0);\n    vec2 _3791 = vec2(dot(fa_mesh_fs_params[26], _3772), dot(fa_mesh_fs_params[27], _3772)) / vec2(max(dot(fa_mesh_fs_params[28], _3772), 9.9999997473787516355514526367188e-05));\n    float _3800;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _3800 = (_3791.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _3800 = 0.5 - (_3791.y * 0.5);\n    }\n    ivec2 _3818 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _3829 = clamp(ivec2(vec2((_3791.x * 0.5) + 0.5, _3800) * fa_mesh_fs_params[24].zw), ivec2(0), _3818 - ivec2(1));\n    float _3838 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _3829;\n    ivec2 param_1 = _3818;\n    float param_2 = _3838;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _3838)))\n    {\n        ivec2 param_3 = _3829 + ivec2(-1, 0);\n        ivec2 param_4 = _3818;\n        float param_5 = _3838;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _3829 + ivec2(1, 0);\n        ivec2 param_7 = _3818;\n        float param_8 = _3838;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _3829 + ivec2(0, -1);\n        ivec2 param_10 = _3818;\n        float param_11 = _3838;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _3829 + ivec2(0, 1);\n        ivec2 param_13 = _3818;\n        float param_14 = _3838;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _3829 + ivec2(-1);\n        ivec2 param_16 = _3818;\n        float param_17 = _3838;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _3829 + ivec2(1, -1);\n        ivec2 param_19 = _3818;\n        float param_20 = _3838;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _3829 + ivec2(-1, 1);\n        ivec2 param_22 = _3818;\n        float param_23 = _3838;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _3829 + ivec2(1);\n        ivec2 param_25 = _3818;\n        float param_26 = _3838;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    int r = 2;\n    for (;;)\n    {\n        bool _3932 = r <= 3;\n        bool _3939;\n        if (_3932)\n        {\n            _3939 = fa_rt_many_px.x < 0;\n        }\n        else\n        {\n            _3939 = _3932;\n        }\n        if (_3939)\n        {\n            int _3942 = -r;\n            for (int k = _3942; k <= r; k++)\n            {\n                ivec2 param_27 = _3829 + ivec2(k, -r);\n                ivec2 param_28 = _3818;\n                float param_29 = _3838;\n                fa_rt_many_tap(param_27, param_28, param_29);\n                ivec2 param_30 = _3829 + ivec2(k, r);\n                ivec2 param_31 = _3818;\n                float param_32 = _3838;\n                fa_rt_many_tap(param_30, param_31, param_32);\n                ivec2 param_33 = _3829 + ivec2(-r, k);\n                ivec2 param_34 = _3818;\n                float param_35 = _3838;\n                fa_rt_many_tap(param_33, param_34, param_35);\n                ivec2 param_36 = _3829 + ivec2(r, k);\n                ivec2 param_37 = _3818;\n                float param_38 = _3838;\n                fa_rt_many_tap(param_36, param_37, param_38);\n            }\n            r++;\n            continue;\n        }\n        else\n        {\n            break;\n        }\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _4013 = _3818.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _4013, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_4013, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5317 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5320 = _5317.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5320 * _5320, exp2((-9.27999973297119140625) * ndv)) * _5320) + _5317.y)) + _5317.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4748 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4755 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4762 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4768 = dot(bx.xyz, d);\n    float _4772 = dot(by.xyz, d);\n    float _4776 = dot(bz.xyz, d);\n    float _4782;\n    if (_4768 > 9.9999999747524270787835121154785e-07)\n    {\n        _4782 = (1.0 - _4748) / _4768;\n    }\n    else\n    {\n        float _4796;\n        if (_4768 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4796 = ((-1.0) - _4748) / _4768;\n        }\n        else\n        {\n            _4796 = 1000000015047466219876688855040.0;\n        }\n        _4782 = _4796;\n    }\n    float tx = _4782;\n    float _4813;\n    if (_4772 > 9.9999999747524270787835121154785e-07)\n    {\n        _4813 = (1.0 - _4755) / _4772;\n    }\n    else\n    {\n        float _4826;\n        if (_4772 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4826 = ((-1.0) - _4755) / _4772;\n        }\n        else\n        {\n            _4826 = 1000000015047466219876688855040.0;\n        }\n        _4813 = _4826;\n    }\n    float ty = _4813;\n    float _4842;\n    if (_4776 > 9.9999999747524270787835121154785e-07)\n    {\n        _4842 = (1.0 - _4762) / _4776;\n    }\n    else\n    {\n        float _4855;\n        if (_4776 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4855 = ((-1.0) - _4762) / _4776;\n        }\n        else\n        {\n            _4855 = 1000000015047466219876688855040.0;\n        }\n        _4842 = _4855;\n    }\n    float _4867 = tx;\n    float _4870 = (_4867 > 0.0) ? _4867 : 1000000015047466219876688855040.0;\n    tx = _4870;\n    float _4871 = ty;\n    float _4874 = (_4871 > 0.0) ? _4871 : 1000000015047466219876688855040.0;\n    ty = _4874;\n    float _4884 = min(_4870, min(_4874, (_4842 > 0.0) ? _4842 : 1000000015047466219876688855040.0));\n    if (_4884 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4900 = (fa_world_pos + (d * _4884)) - posw.xyz;\n    vec3 _4905;\n    if (dot(_4900, _4900) > 1.0000000133514319600180897396058e-10)\n    {\n        _4905 = normalize(_4900);\n    }\n    else\n    {\n        _4905 = d;\n    }\n    return _4905;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4580;\n    if (lv == 0)\n    {\n        _4580 = 0.0;\n    }\n    else\n    {\n        _4580 = res + 2.0;\n    }\n    float _4590;\n    if (lv == 0)\n    {\n        _4590 = 0.0;\n    }\n    else\n    {\n        _4590 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4580, _4590)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4636;\n    if (res > 64.5)\n    {\n        _4636 = 5.0;\n    }\n    else\n    {\n        _4636 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4651 = clamp(rough, 0.0, 1.0) * (_4636 - 1.0);\n    int _4658 = int(min(floor(_4651), _4636 - 2.0));\n    float _4663 = _4651 - float(_4658);\n    vec3 param = d;\n    vec2 _4667 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4658;\n    vec2 param_4 = _4667;\n    vec3 _4677 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4663 < 0.00200000009499490261077880859375)\n    {\n        return _4677;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4658 + 1;\n    vec2 param_8 = _4667;\n    return mix(_4677, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4663));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4931 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4935 = _4931 > 0.0005000000237487256526947021484375;\n    bool _4942;\n    if (_4935)\n    {\n        _4942 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4942 = _4935;\n    }\n    if (_4942)\n    {\n        float _4948 = rough * rough;\n        float _4979 = 0.60000002384185791015625 * _4948;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4948)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4979, 0.0500000007450580596923828125 + _4979, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4948 * 0.60000002384185791015625)) * _4931;\n    }\n    vec4 _5043;\n    vec4 _5064;\n    vec4 _5078;\n    vec4 _5092;\n    vec4 _5106;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4931;\n        bool _5033;\n        if (_4935)\n        {\n            _5033 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5033 = _4935;\n        }\n        bool run = _5033;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5043 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5043 = fa_mesh_fs_params[47];\n            }\n            origin = _5043.xy;\n            res = _5043.z;\n            wgt = _5043.w;\n            run = _5043.w > 0.0;\n            if (t == 1)\n            {\n                _5064 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5064 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5078 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5078 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5092 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5092 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5106 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5106 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5064;\n                vec4 param_2 = _5078;\n                vec4 param_3 = _5092;\n                vec4 param_4 = _5106;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5874 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5874, _5874) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5874), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5902;\n            if (L.aniso >= 0.0)\n            {\n                _5902 = L.b;\n            }\n            else\n            {\n                _5902 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5902, v), _5902), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5933 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5933.x) + (vec3(L.f90) * _5933.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6003 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6003.x) + _6003.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6871 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6875 = fa_xm_origin(param_1);\n    vec2 _6881 = (uv * _6871) - vec2(0.5);\n    vec2 _6884 = fract(_6881);\n    vec2 _6887 = floor(_6881);\n    vec2 param_2 = _6871;\n    vec2 param_3 = _6875;\n    vec2 param_4 = _6887;\n    vec2 param_5 = _6871;\n    vec2 param_6 = _6875;\n    vec2 param_7 = _6887 + vec2(1.0, 0.0);\n    vec2 param_8 = _6871;\n    vec2 param_9 = _6875;\n    vec2 param_10 = _6887 + vec2(0.0, 1.0);\n    vec2 param_11 = _6871;\n    vec2 param_12 = _6875;\n    vec2 param_13 = _6887 + vec2(1.0);\n    vec3 _6929 = vec3(_6884.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6929), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6929), vec3(_6884.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6948 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6952 = clamp(lod, 0.0, _6948);\n    int _6956 = int(floor(_6952));\n    int param = _6956;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6966 = float(_6956);\n    float _6967 = _6952 - _6966;\n    bool _6969 = _6967 > 0.001000000047497451305389404296875;\n    bool _6976;\n    if (_6969)\n    {\n        _6976 = _6966 < _6948;\n    }\n    else\n    {\n        _6976 = _6969;\n    }\n    if (_6976)\n    {\n        int param_2 = _6956 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6967));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7002 = fa_env_brdf(param, param_1);\n    vec3 _7026 = ((vec3(1.0) - clamp((f0 * _7002.x) + (vec3(f90) * _7002.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _7026;\n    float _7032 = max(s.thickness, 0.0);\n    bool _7037 = _7032 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7037)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _7032);\n    }\n    bool _7062 = fa_mesh_fs_params[30].w > 1.5;\n    bool _7068;\n    if (_7062)\n    {\n        _7068 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _7068 = _7062;\n    }\n    bool _7075;\n    if (!_7068)\n    {\n        _7075 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _7075 = _7068;\n    }\n    if (_7075)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _7090 = vec4(fa_world_pos, 1.0);\n    float _7095 = dot(fa_mesh_fs_params[28], _7090);\n    vec2 uv0 = vec2(0.5);\n    if (_7095 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _7113 = vec2(dot(fa_mesh_fs_params[26], _7090), dot(fa_mesh_fs_params[27], _7090)) / vec2(_7095);\n        float _7121;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7121 = (_7113.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7121 = 0.5 - (_7113.y * 0.5);\n        }\n        uv0 = vec2((_7113.x * 0.5) + 0.5, _7121);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _7142 = fa_xm_size(param_2);\n        vec2 _7150 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _7142);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_7150), 0).w > 0.5)\n        {\n            int _7170 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7193 = abs(dx) > _7170;\n                    bool _7201;\n                    if (!_7193)\n                    {\n                        _7201 = abs(dy) > _7170;\n                    }\n                    else\n                    {\n                        _7201 = _7193;\n                    }\n                    if (_7201)\n                    {\n                        continue;\n                    }\n                    vec4 _7222 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_7150 + vec2(float(dx), float(dy)), vec2(0.0), _7142 - vec2(1.0))), 0);\n                    if (_7222.w > 0.5)\n                    {\n                        acc += _7222.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7026 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_7037)\n    {\n        vec4 _7270 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _7032), 1.0);\n        float _7275 = dot(fa_mesh_fs_params[28], _7270);\n        uv = vec2(0.5);\n        if (_7275 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _7292 = vec2(dot(fa_mesh_fs_params[26], _7270), dot(fa_mesh_fs_params[27], _7270)) / vec2(_7275);\n            float _7300;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _7300 = (_7292.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7300 = 0.5 - (_7292.y * 0.5);\n            }\n            uv = vec2((_7292.x * 0.5) + 0.5, _7300);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3394 = int(fa_shadows[25].x + 0.5);\n    float _3404 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3409 = _3394 > 0;\n    bool _3418;\n    if (_3409)\n    {\n        int param = _3394 - 1;\n        _3418 = _3404 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3418 = _3409;\n    }\n    if (_3418)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3424 = _3394 > 1;\n        bool _3431;\n        if (_3424)\n        {\n            _3431 = _3404 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3431 = _3424;\n        }\n        if (_3431)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3437 = _3394 > 2;\n        bool _3444;\n        if (_3437)\n        {\n            _3444 = _3404 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3444 = _3437;\n        }\n        if (_3444)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3450 = _3394 > 3;\n        bool _3457;\n        if (_3450)\n        {\n            _3457 = _3404 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3457 = _3450;\n        }\n        if (_3457)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8636 = ivec2(frag) & ivec2(3);\n    int _8639 = _8636.x;\n    int _8642 = _8636.y;\n    int _8643 = _8642 & 1;\n    int _8656 = _8642 >> 1;\n    return (float((4 * ((2 * ((_8639 & 1) ^ _8643)) + _8643)) + ((2 * ((_8639 >> 1) ^ _8656)) + _8656)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8679 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8679)\n    {\n        vec3 param = c;\n        vec3 _8684 = fa_linear_to_srgb(param);\n        c = _8684;\n    }\n    float _8689 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8694;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8704;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8704 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8704 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8704, 0.0);\n        _8694 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8694 = 0.5;\n    }\n    c = floor((c * _8689) + vec3(_8694)) / vec3(_8689);\n    if (_8679)\n    {\n        vec3 param_2 = c;\n        vec3 _8734 = fa_srgb_to_linear(param_2);\n        c = _8734;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11453 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11453 = -_11453;\n    }\n    vec2 param = fa_uv;\n    vec2 _10551 = fa_retro_uv(param);\n    bool _10558 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10566;\n    if (_10558)\n    {\n        _10566 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10566 = _10558;\n    }\n    vec4 _10567;\n    if (_10566)\n    {\n        _10567 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10567 = fa_mesh_fs_params[0];\n    }\n    vec3 _10579 = normalize(_10567.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11453, fa_world_tangent, _10551, fa_vertex_color, _10579, gl_FrontFacing);\n    Surface _10587 = fa_standard_surface(param_2);\n    vec3 _11484 = _10587.albedo;\n    float _11485 = _10587.alpha;\n    vec3 _11486 = _10587.normal;\n    float _11487 = _10587.metallic;\n    float _11488 = _10587.roughness;\n    float _11489 = _10587.occlusion;\n    vec3 _11490 = _10587.emission;\n    float _11491 = _10587.clearcoat;\n    float _11492 = _10587.clearcoat_roughness;\n    vec3 _11493 = _10587.sheen_color;\n    float _11494 = _10587.sheen_roughness;\n    float _11495 = _10587.anisotropy;\n    float _11496 = _10587.anisotropy_rotation;\n    float _11497 = _10587.specular;\n    float _11498 = _10587.ior;\n    vec3 _11499 = _10587.specular_color;\n    float _11500 = _10587.transmission;\n    float _11501 = _10587.thickness;\n    vec3 _11502 = _10587.attenuation_color;\n    float _11503 = _10587.attenuation_distance;\n    float _11504 = _10587.hair;\n    float _11505 = _10587.hair_shift;\n    float _11506 = _10587.hair_secondary_shift;\n    vec3 _11507 = _10587.hair_secondary_color;\n    float _11508 = _10587.hair_wrap;\n    vec2 _11509 = _10587.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11453, fa_world_tangent, _10551, fa_vertex_color, _10579, gl_FrontFacing);\n    Surface param_4 = _10587;\n    surface(param_3, param_4);\n    _11484 = param_4.albedo;\n    _11485 = param_4.alpha;\n    _11486 = param_4.normal;\n    _11487 = param_4.metallic;\n    _11488 = param_4.roughness;\n    _11489 = param_4.occlusion;\n    _11490 = param_4.emission;\n    _11491 = param_4.clearcoat;\n    _11492 = param_4.clearcoat_roughness;\n    _11493 = param_4.sheen_color;\n    _11494 = param_4.sheen_roughness;\n    _11495 = param_4.anisotropy;\n    _11496 = param_4.anisotropy_rotation;\n    _11497 = param_4.specular;\n    _11498 = param_4.ior;\n    _11499 = param_4.specular_color;\n    _11500 = param_4.transmission;\n    _11501 = param_4.thickness;\n    _11502 = param_4.attenuation_color;\n    _11503 = param_4.attenuation_distance;\n    _11504 = param_4.hair;\n    _11505 = param_4.hair_shift;\n    _11506 = param_4.hair_secondary_shift;\n    _11507 = param_4.hair_secondary_color;\n    _11508 = param_4.hair_wrap;\n    _11509 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11453;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11484 = param_7;\n    _11486 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11484, _11485, _11486, _11487, _11488, _11489, _11490, _11491, _11492, _11493, _11494, _11495, _11496, _11497, _11498, _11499, _11500, _11501, _11502, _11503, _11504, _11505, _11506, _11507, _11508, _11509);\n        vec3 param_10 = _11453;\n        fa_apply_weather(param_9, param_10);\n        _11484 = param_9.albedo;\n        _11485 = param_9.alpha;\n        _11486 = param_9.normal;\n        _11487 = param_9.metallic;\n        _11488 = param_9.roughness;\n        _11489 = param_9.occlusion;\n        _11490 = param_9.emission;\n        _11491 = param_9.clearcoat;\n        _11492 = param_9.clearcoat_roughness;\n        _11493 = param_9.sheen_color;\n        _11494 = param_9.sheen_roughness;\n        _11495 = param_9.anisotropy;\n        _11496 = param_9.anisotropy_rotation;\n        _11497 = param_9.specular;\n        _11498 = param_9.ior;\n        _11499 = param_9.specular_color;\n        _11500 = param_9.transmission;\n        _11501 = param_9.thickness;\n        _11502 = param_9.attenuation_color;\n        _11503 = param_9.attenuation_distance;\n        _11504 = param_9.hair;\n        _11505 = param_9.hair_shift;\n        _11506 = param_9.hair_secondary_shift;\n        _11507 = param_9.hair_secondary_color;\n        _11508 = param_9.hair_wrap;\n        _11509 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11484;\n    }\n    else\n    {\n        vec3 _10639 = normalize(_11486);\n        float _10646 = clamp(_11487, 0.0, 1.0);\n        float _10650 = clamp(_11488, 0.0500000007450580596923828125, 1.0);\n        float _10654 = _10650 * _10650;\n        float _10658 = _10654 * _10654;\n        float _10663 = max(dot(_10639, _10579), 9.9999997473787516355514526367188e-05);\n        float _10669 = 1.0 - _10646;\n        float _10670 = clamp(_11500, 0.0, 1.0) * _10669;\n        vec3 _10679 = (_11484 * _10669) * (1.0 - _10670);\n        vec3 _10686 = mix(vec3(0.039999999105930328369140625), _11484, vec3(_10646));\n        vec3 f0 = _10686;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _11453, fa_world_tangent, _10551, fa_vertex_color, _10579, gl_FrontFacing);\n        Surface param_12 = Surface(_11484, _11485, _11486, _11487, _11488, _11489, _11490, _11491, _11492, _11493, _11494, _11495, _11496, _11497, _11498, _11499, _11500, _11501, _11502, _11503, _11504, _11505, _11506, _11507, _11508, _11509);\n        vec3 param_13 = _10639;\n        vec3 param_14 = _10579;\n        float param_15 = _10646;\n        float param_16 = _10650;\n        vec3 param_17 = _10686;\n        FaLayers _10702 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _10639;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _10679) * _11489;\n        if (_10702.on)\n        {\n            lit *= _10702.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].y > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float _10835;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_19 = ln;\n            int _10743 = fa_cl_light(param_19);\n            int param_20 = _10743;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            bool _10757 = (fa_mesh_fs_params[53].y > 0.5) && (ln >= fa_cl_ndir);\n            bool _10764;\n            if (_10757)\n            {\n                int param_21 = _10743;\n                _10764 = !fa_light_baked(param_21);\n            }\n            else\n            {\n                _10764 = _10757;\n            }\n            if (_10764)\n            {\n                continue;\n            }\n            vec3 sgn = _11453;\n            bool _10773 = fa_mesh_fs_params[58].x > 0.0;\n            bool _10780;\n            if (_10773)\n            {\n                int param_22 = _10743;\n                _10780 = fa_light_type(param_22) < 2.5;\n            }\n            else\n            {\n                _10780 = _10773;\n            }\n            if (_10780)\n            {\n                int param_23 = _10743;\n                vec3 param_24 = fa_world_pos;\n                vec3 param_25 = _11453;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n            }\n            int param_26 = _10743;\n            vec3 param_27 = fa_world_pos;\n            vec3 param_28 = sgn;\n            LightSample _10799 = fa_light_shadowed(param_26, param_27, param_28);\n            float _10806 = dot(_10639, _10799.direction);\n            float _10807 = max(_10806, 0.0);\n            float _10813 = _10799.attenuation * _10799.shadow;\n            vec3 _10818 = normalize(_10799.direction + _10579);\n            float _10823 = max(dot(_10639, _10818), 0.0);\n            float _10828 = max(dot(_10579, _10818), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10702.on)\n                {\n                    _10835 = _10702.f90;\n                }\n                else\n                {\n                    _10835 = 1.0;\n                }\n                int param_29 = _10743;\n                vec3 param_30 = fa_world_pos;\n                vec3 param_31 = _10639;\n                vec3 param_32 = _10579;\n                vec3 param_33 = _10679;\n                vec3 param_34 = f0;\n                float param_35 = _10835;\n                float param_36 = _10650;\n                float param_37 = _10663;\n                float param_38 = _10813;\n                vec3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                if (_10702.on)\n                {\n                    FaLayers param_39 = _10702;\n                    vec3 param_40 = area;\n                    int param_41 = _10743;\n                    vec3 param_42 = _10639;\n                    vec3 param_43 = _10579;\n                    vec3 param_44 = _10799.direction;\n                    float param_45 = _10663;\n                    float param_46 = _10813;\n                    area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10702.on)\n                {\n                    FaLayers param_47 = _10702;\n                    vec3 param_48 = _10679;\n                    vec3 param_49 = f0;\n                    vec3 param_50 = _10639;\n                    vec3 param_51 = _10579;\n                    vec3 param_52 = _10799.direction;\n                    vec3 param_53 = _10818;\n                    float param_54 = _10807;\n                    float param_55 = _10663;\n                    float param_56 = _10823;\n                    float param_57 = _10828;\n                    float param_58 = _10654;\n                    float param_59 = _10658;\n                    int param_60 = _10743;\n                    lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _10813));\n                }\n                else\n                {\n                    float _10939 = ((_10823 * _10823) * (_10658 - 1.0)) + 1.0;\n                    int param_61 = _10743;\n                    lit += (((_10679 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10828, 5.0))) * (((_10658 / ((3.1415927410125732421875 * _10939) * _10939)) * (0.5 / max(mix((2.0 * _10807) * _10663, _10807 + _10663, _10654), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10807))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_10807 * _10813));\n                }\n            }\n            if (_10773 && (!fa_light_is_area))\n            {\n                float _11007 = clamp(-_10806, 0.0, 1.0);\n                if (_11007 > 0.0)\n                {\n                    int param_62 = _10743;\n                    lit += (((_10679 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_10813 * _11007) * pow(clamp(dot(_10579, -_10799.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].y > 0.5)\n        {\n            vec3 param_63 = fa_world_pos;\n            vec3 param_64 = _10679;\n            vec3 param_65 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _11059 = fa_rt_many(param_63, param_64, param_65);\n            lit += _11059;\n        }\n        FaLayers param_66 = _10702;\n        vec3 param_67 = _10639;\n        vec3 param_68 = _10579;\n        vec3 param_69 = f0;\n        float param_70 = _10650;\n        float param_71 = _11489;\n        lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71);\n        if (_10670 > 0.0)\n        {\n            float _11084;\n            if (_10702.on)\n            {\n                _11084 = _10702.f90;\n            }\n            else\n            {\n                _11084 = 1.0;\n            }\n            float _11092;\n            if (_10702.on)\n            {\n                _11092 = _10702.base_scale;\n            }\n            else\n            {\n                _11092 = 1.0;\n            }\n            Surface param_72 = Surface(_11484, _11485, _11486, _11487, _11488, _11489, _11490, _11491, _11492, _11493, _11494, _11495, _11496, _11497, _11498, _11499, _11500, _11501, _11502, _11503, _11504, _11505, _11506, _11507, _11508, _11509);\n            vec3 param_73 = _10639;\n            vec3 param_74 = _10579;\n            float param_75 = _10650;\n            vec3 param_76 = f0;\n            float param_77 = _11084;\n            float param_78 = _11092;\n            float param_79 = _10670;\n            float param_80 = fa_tr_blend;\n            vec3 _11116 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80);\n            fa_tr_blend = param_80;\n            lit += _11116;\n        }\n        result = lit;\n    }\n    vec3 _11123 = result;\n    vec3 _11124 = _11123 + _11490;\n    result = _11124;\n    vec3 param_81 = _11124;\n    vec3 param_82 = fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82);\n    bool _11133 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11140;\n    if (!_11133)\n    {\n        _11140 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11140 = _11133;\n    }\n    if (_11140)\n    {\n        bool _11156;\n        if (_10558)\n        {\n            _11156 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11156 = _10558;\n        }\n        vec4 _11157;\n        if (_11156)\n        {\n            _11157 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11157 = fa_mesh_fs_params[0];\n        }\n        vec3 _11167 = fa_world_pos - _11157.xyz;\n        float _11173 = dot(_11167, fa_mesh_fs_params[9].xyz);\n        bool _11177 = fa_mesh_fs_params[9].w > 0.5;\n        float _11178;\n        if (_11177)\n        {\n            _11178 = _11173;\n        }\n        else\n        {\n            _11178 = length(_11167);\n        }\n        float _11190 = _11178 - fa_mesh_fs_params[8].x;\n        if (_11190 > 0.0)\n        {\n            float _11199 = fa_mesh_fs_params[7].w * _11190;\n            float tau = _11199 * _11199;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11215;\n                if (_11177)\n                {\n                    _11215 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11173);\n                }\n                else\n                {\n                    bool _11235;\n                    if (_10558)\n                    {\n                        _11235 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11235 = _10558;\n                    }\n                    vec4 _11236;\n                    if (_11235)\n                    {\n                        _11236 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11236 = fa_mesh_fs_params[0];\n                    }\n                    _11215 = _11236.y;\n                }\n                float _11255 = mix(_11215, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11178, 0.0, 1.0));\n                float _11259 = fa_world_pos.y - _11255;\n                float _11264 = _11255 - fa_mesh_fs_params[8].z;\n                float _11269 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11272 = _11264 <= 0.0;\n                bool _11273 = !_11272;\n                bool _11279;\n                if (_11273)\n                {\n                    _11279 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11279 = _11272;\n                }\n                float _11280;\n                if (_11279)\n                {\n                    _11280 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11280 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11264, 80.0));\n                }\n                bool _11307;\n                if (_11273)\n                {\n                    _11307 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11307 = _11272;\n                }\n                float _11308;\n                if (_11307)\n                {\n                    _11308 = fa_mesh_fs_params[8].y * _11264;\n                }\n                else\n                {\n                    _11308 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11264, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11333 = _11269 <= 0.0;\n                bool _11340;\n                if (!_11333)\n                {\n                    _11340 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11340 = _11333;\n                }\n                float _11341;\n                if (_11340)\n                {\n                    _11341 = fa_mesh_fs_params[8].y * _11269;\n                }\n                else\n                {\n                    _11341 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11269, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11368;\n                if (abs(_11259) < 0.001000000047497451305389404296875)\n                {\n                    _11368 = _11280;\n                }\n                else\n                {\n                    _11368 = (_11341 - _11308) / _11259;\n                }\n                tau += (_11190 * max(_11368, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11178 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11421 = 1.0 - fa_tr_blend;\n        result /= vec3(_11421);\n        _11485 *= _11421;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_83 = result;\n        vec3 _11438 = fa_retro_depth(param_83);\n        result = _11438;\n    }\n    fa_frag_color = vec4(result, _11485);\n}\n\n",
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
            "inst_name": "_167",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_741",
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
            "inst_name": "_2435",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _352 = int(fa_skin[0].y);\n    return (_352 == (-2)) ? fa_anim_header : _352;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _362 = fa_morph_header();\n    if (_362 < 0)\n    {\n        return;\n    }\n    int param = _362;\n    vec4 _371 = fa_pal_texel(param);\n    int _377 = min(int(_371.x), 64);\n    int _381 = int(_371.y);\n    int _386 = max(int(_371.z), 1);\n    int _390 = int(_371.w);\n    int _393 = _390 & 1;\n    int _394 = 1 + _393;\n    int _398 = _394 + ((_390 >> 1) & 1);\n    if (gl_VertexID >= _381)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _438;\n    for (int i = 0; i < _377; i++)\n    {\n        int param_1 = (_362 + 1) + (i >> 1);\n        vec4 _433 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _438 = _433.xy;\n        }\n        else\n        {\n            _438 = _433.zw;\n        }\n        int _456 = ((int(_438.x) * _381) + gl_VertexID) * _398;\n        int param_2 = _456;\n        int param_3 = _386;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _438.y);\n        if (shading)\n        {\n            if (_393 != 0)\n            {\n                int param_4 = _456 + 1;\n                int param_5 = _386;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _438.y);\n            }\n            if ((_390 & 2) != 0)\n            {\n                int param_6 = _456 + _394;\n                int param_7 = _386;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _438.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _515 = tangent;\n    vec3 _517 = _515.xyz + dt;\n    tangent.x = _517.x;\n    tangent.y = _517.y;\n    tangent.z = _517.z;\n    bool _531;\n    if (shading)\n    {\n        _531 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _531 = shading;\n    }\n    if (_531)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_390 & 2) != 0)\n        {\n            vec4 _547 = tangent;\n            vec4 _549 = tangent;\n            vec4 _554 = tangent;\n            vec3 _556 = _554.xyz * inversesqrt(max(dot(_547.xyz, _549.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _556.x;\n            tangent.y = _556.y;\n            tangent.z = _556.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _588 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _748 = _588.uv;\n    VertexData param_6 = _588;\n    vertex(param_6);\n    _748 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _619 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _619;\n    vec4 param_7 = _619;\n    vec4 _622 = fa_retro_snap(param_7);\n    clip = _622;\n    vec2 param_8 = _748;\n    vec4 param_9 = _622;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_197",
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
            "inst_name": "_349",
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
            "inst_name": "_741",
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
            "inst_name": "_2435",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _326 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _326) & 65535u);\n    return float((weights[i >> 1] >> _326) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _373 = int(fa_skin[1].x);\n    if (_373 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _390 = uintBitsToFloat(weights[i]);\n            int _403 = base + ((int(joints[i]) + ((_390 < 0.0) ? 256 : 0)) * 3);\n            float _406 = abs(_390);\n            int param = _403;\n            r0 += (fa_pal_texel(param) * _406);\n            int param_1 = _403 + 1;\n            r1 += (fa_pal_texel(param_1) * _406);\n            int param_2 = _403 + 2;\n            r2 += (fa_pal_texel(param_2) * _406);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _373)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _457 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_457 == 0.0)\n            {\n                break;\n            }\n            int _468 = base + (param_6 * 3);\n            total += _457;\n            int param_7 = _468;\n            r0 += (fa_pal_texel(param_7) * _457);\n            int param_8 = _468 + 1;\n            r1 += (fa_pal_texel(param_8) * _457);\n            int param_9 = _468 + 2;\n            r2 += (fa_pal_texel(param_9) * _457);\n        }\n        if ((_373 < 8) && (total > 0.0))\n        {\n            vec4 _506 = vec4(total);\n            r0 /= _506;\n            r1 /= _506;\n            r2 /= _506;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _222 = cross(model[1].xyz, model[2].xyz);\n    float _226 = (dot(model[0].xyz, _222) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_222 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _226, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _226), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_91)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _91;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _580 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _735 = _580.uv;\n    VertexData param_6 = _580;\n    vertex(param_6);\n    _735 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _611 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _611;\n    vec4 param_7 = _611;\n    vec4 _614 = fa_retro_snap(param_7);\n    clip = _614;\n    vec2 param_8 = _735;\n    vec4 param_9 = _614;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _696 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _696;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_186",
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
            "inst_name": "_360",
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
            "inst_name": "_741",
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
            "inst_name": "_2435",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _611 = int(fa_skin[0].y);\n    return (_611 == (-2)) ? fa_anim_header : _611;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _621 = fa_morph_header();\n    if (_621 < 0)\n    {\n        return;\n    }\n    int param = _621;\n    vec4 _630 = fa_pal_texel(param);\n    int _636 = min(int(_630.x), 64);\n    int _640 = int(_630.y);\n    int _645 = max(int(_630.z), 1);\n    int _649 = int(_630.w);\n    int _652 = _649 & 1;\n    int _653 = 1 + _652;\n    int _657 = _653 + ((_649 >> 1) & 1);\n    if (gl_VertexID >= _640)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _697;\n    for (int i = 0; i < _636; i++)\n    {\n        int param_1 = (_621 + 1) + (i >> 1);\n        vec4 _692 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _697 = _692.xy;\n        }\n        else\n        {\n            _697 = _692.zw;\n        }\n        int _715 = ((int(_697.x) * _640) + gl_VertexID) * _657;\n        int param_2 = _715;\n        int param_3 = _645;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _697.y);\n        if (shading)\n        {\n            if (_652 != 0)\n            {\n                int param_4 = _715 + 1;\n                int param_5 = _645;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _697.y);\n            }\n            if ((_649 & 2) != 0)\n            {\n                int param_6 = _715 + _653;\n                int param_7 = _645;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _697.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _774 = tangent;\n    vec3 _776 = _774.xyz + dt;\n    tangent.x = _776.x;\n    tangent.y = _776.y;\n    tangent.z = _776.z;\n    bool _790;\n    if (shading)\n    {\n        _790 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _790 = shading;\n    }\n    if (_790)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_649 & 2) != 0)\n        {\n            vec4 _806 = tangent;\n            vec4 _808 = tangent;\n            vec4 _813 = tangent;\n            vec3 _815 = _813.xyz * inversesqrt(max(dot(_806.xyz, _808.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _815.x;\n            tangent.y = _815.y;\n            tangent.z = _815.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _352 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _352) & 65535u);\n    return float((weights[i >> 1] >> _352) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _399 = int(fa_skin[1].x);\n    if (_399 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _416 = uintBitsToFloat(weights[i]);\n            int _429 = base + ((int(joints[i]) + ((_416 < 0.0) ? 256 : 0)) * 3);\n            float _432 = abs(_416);\n            int param = _429;\n            r0 += (fa_pal_texel(param) * _432);\n            int param_1 = _429 + 1;\n            r1 += (fa_pal_texel(param_1) * _432);\n            int param_2 = _429 + 2;\n            r2 += (fa_pal_texel(param_2) * _432);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _399)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _483 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_483 == 0.0)\n            {\n                break;\n            }\n            int _494 = base + (param_6 * 3);\n            total += _483;\n            int param_7 = _494;\n            r0 += (fa_pal_texel(param_7) * _483);\n            int param_8 = _494 + 1;\n            r1 += (fa_pal_texel(param_8) * _483);\n            int param_9 = _494 + 2;\n            r2 += (fa_pal_texel(param_9) * _483);\n        }\n        if ((_399 < 8) && (total > 0.0))\n        {\n            vec4 _532 = vec4(total);\n            r0 /= _532;\n            r1 /= _532;\n            r2 /= _532;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _847 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1017 = _847.uv;\n    VertexData param_6 = _847;\n    vertex(param_6);\n    _1017 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _878 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _878;\n    vec4 param_7 = _878;\n    vec4 _881 = fa_retro_snap(param_7);\n    clip = _881;\n    vec2 param_8 = _1017;\n    vec4 param_9 = _881;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _983 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _983;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_212",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_741",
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
            "inst_name": "_2435",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _226 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _226) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_226 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _361;\n    if (has_prev)\n    {\n        _361 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _361 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _376 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _633 = _376.uv;\n    VertexData param_6 = _376;\n    vertex(param_6);\n    _633 = param_6.uv;\n    mat4 _384 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _391 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _410 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _391;\n    vec4 clip = _410;\n    vec4 param_7 = _410;\n    vec4 _416 = fa_retro_snap(param_7);\n    clip = _416;\n    vec2 param_8 = _633;\n    vec4 param_9 = _416;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_384 * _391).z;\n    fa_pre_r0 = vec3(_384[0].x, _384[1].x, _384[2].x);\n    fa_pre_r1 = vec3(_384[0].y, _384[1].y, _384[2].y);\n    fa_pre_r2 = vec3(_384[0].z, _384[1].z, _384[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_361)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _391).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _205;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _258 = fa_tex_fix(param_2, param_3);\n    vec4 _973 = base_t;\n    _973.x = _258.x;\n    _973.y = _258.y;\n    _973.z = _258.z;\n    base_t = _973;\n    vec4 _274 = (_973 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _916 = i.world_normal;\n    vec2 _939 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_313 * 2.0) - vec3(1.0);\n        bool _321 = fa_mesh_fs_params[57].w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _939 = m.xy;\n        }\n        else\n        {\n            vec3 _337 = m;\n            vec2 _339 = _337.xy * fa_mesh_fs_params[6].x;\n            vec3 _981 = _337;\n            _981.x = _339.x;\n            _981.y = _339.y;\n            m = _981;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _981;\n            _916 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _370 = fa_tex_fix(param_12, param_13);\n    vec4 _984 = mrt;\n    _984.x = _370.x;\n    _984.y = _370.y;\n    _984.z = _370.z;\n    mrt = _984;\n    vec4 _402 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _446 = fa_tex_fix(param_20, param_21);\n    float _921 = fa_mesh_fs_params[20].x;\n    float _922 = fa_mesh_fs_params[20].y;\n    float _925 = fa_mesh_fs_params[20].z;\n    float _924 = fa_mesh_fs_params[21].w;\n    float _927 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _921 *= _414.y;\n            _922 *= _414.z;\n            _924 *= _402.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _925 *= mrt.x;\n            _927 *= mrt.w;\n        }\n    }\n    return Surface(_274.xyz, _274.w, _916, clamp(fa_mesh_fs_params[5].x * _370.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_414.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _446), _921, _922, fa_mesh_fs_params[21].xyz, _924, _925, fa_mesh_fs_params[20].w, _927, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _939);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _787 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _787 = -_787;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    bool _624 = fa_mesh_fs_params[65].x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    vec4 _633;\n    if (_632)\n    {\n        _633 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _633 = fa_mesh_fs_params[0];\n    }\n    vec3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _787, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _787, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _661 = normalize(param_3.normal);\n    vec3 _676 = normalize(vec3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    vec2 e = _676.xy / vec2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_190",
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
            "inst_name": "_357",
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
            "inst_name": "_199",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _378 = int(fa_skin[0].y);\n    return (_378 == (-2)) ? fa_anim_header : _378;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _388 = fa_morph_header();\n    if (_388 < 0)\n    {\n        return;\n    }\n    int param = _388;\n    vec4 _397 = fa_pal_texel(param);\n    int _403 = min(int(_397.x), 64);\n    int _407 = int(_397.y);\n    int _412 = max(int(_397.z), 1);\n    int _416 = int(_397.w);\n    int _419 = _416 & 1;\n    int _420 = 1 + _419;\n    int _424 = _420 + ((_416 >> 1) & 1);\n    if (gl_VertexID >= _407)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _464;\n    for (int i = 0; i < _403; i++)\n    {\n        int param_1 = (_388 + 1) + (i >> 1);\n        vec4 _459 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _464 = _459.xy;\n        }\n        else\n        {\n            _464 = _459.zw;\n        }\n        int _482 = ((int(_464.x) * _407) + gl_VertexID) * _424;\n        int param_2 = _482;\n        int param_3 = _412;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _464.y);\n        if (shading)\n        {\n            if (_419 != 0)\n            {\n                int param_4 = _482 + 1;\n                int param_5 = _412;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _464.y);\n            }\n            if ((_416 & 2) != 0)\n            {\n                int param_6 = _482 + _420;\n                int param_7 = _412;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _464.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _541 = tangent;\n    vec3 _543 = _541.xyz + dt;\n    tangent.x = _543.x;\n    tangent.y = _543.y;\n    tangent.z = _543.z;\n    bool _557;\n    if (shading)\n    {\n        _557 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _557 = shading;\n    }\n    if (_557)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_416 & 2) != 0)\n        {\n            vec4 _573 = tangent;\n            vec4 _575 = tangent;\n            vec4 _580 = tangent;\n            vec3 _582 = _580.xyz * inversesqrt(max(dot(_573.xyz, _575.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _582.x;\n            tangent.y = _582.y;\n            tangent.z = _582.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _261 = cross(model[1].xyz, model[2].xyz);\n    float _265 = (dot(model[0].xyz, _261) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_261 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _265, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _265), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _124 = fa_mesh_vs_params[11].x > 0.0;\n    bool _131;\n    if (_124)\n    {\n        _131 = p.w > 0.0;\n    }\n    else\n    {\n        _131 = _124;\n    }\n    if (_131)\n    {\n        vec2 _145 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        vec2 _161 = (floor(((_146.xy / vec2(_149)) * _145) + vec2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _173;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _609 = fa_pal_texel(param);\n    int _614 = min(int(_609.x), 64);\n    int _618 = int(_609.y);\n    int _623 = max(int(_609.z), 1);\n    int _627 = int(_609.w);\n    int _635 = (1 + (_627 & 1)) + ((_627 >> 1) & 1);\n    if (gl_VertexID >= _618)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _666;\n    for (int i = 0; i < _614; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _661 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _666 = _661.xy;\n        }\n        else\n        {\n            _666 = _661.zw;\n        }\n        int param_2 = ((int(_666.x) * _618) + gl_VertexID) * _635;\n        int param_3 = _623;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _666.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _702 = int(fa_skin[0].z);\n    int hp = _702;\n    if (_702 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _815;\n    if (has_prev)\n    {\n        _815 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _815 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _830 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1109 = _830.uv;\n    VertexData param_6 = _830;\n    vertex(param_6);\n    _1109 = param_6.uv;\n    mat4 _838 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _845 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _864 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _845;\n    vec4 clip = _864;\n    vec4 param_7 = _864;\n    vec4 _870 = fa_retro_snap(param_7);\n    clip = _870;\n    vec2 param_8 = _1109;\n    vec4 param_9 = _870;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_838 * _845).z;\n    fa_pre_r0 = vec3(_838[0].x, _838[1].x, _838[2].x);\n    fa_pre_r1 = vec3(_838[0].y, _838[1].y, _838[2].y);\n    fa_pre_r2 = vec3(_838[0].z, _838[1].z, _838[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_815)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _845).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_225",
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
            "inst_name": "_811",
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
            "inst_name": "_199",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _355 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _355) & 65535u);\n    return float((weights[i >> 1] >> _355) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _401 = int(fa_skin[1].x);\n    if (_401 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _418 = uintBitsToFloat(weights[i]);\n            int _431 = base + ((int(joints[i]) + ((_418 < 0.0) ? 256 : 0)) * 3);\n            float _434 = abs(_418);\n            int param = _431;\n            r0 += (fa_pal_texel(param) * _434);\n            int param_1 = _431 + 1;\n            r1 += (fa_pal_texel(param_1) * _434);\n            int param_2 = _431 + 2;\n            r2 += (fa_pal_texel(param_2) * _434);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _401)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _485 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_485 == 0.0)\n            {\n                break;\n            }\n            int _496 = base + (param_6 * 3);\n            total += _485;\n            int param_7 = _496;\n            r0 += (fa_pal_texel(param_7) * _485);\n            int param_8 = _496 + 1;\n            r1 += (fa_pal_texel(param_8) * _485);\n            int param_9 = _496 + 2;\n            r2 += (fa_pal_texel(param_9) * _485);\n        }\n        if ((_401 < 8) && (total > 0.0))\n        {\n            vec4 _534 = vec4(total);\n            r0 /= _534;\n            r1 /= _534;\n            r2 /= _534;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _619 = int(fa_skin[1].x);\n    if (_619 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _636 = uintBitsToFloat(weights[i]);\n            int _648 = base + ((int(joints[i]) + ((_636 < 0.0) ? 256 : 0)) * 3);\n            float _651 = abs(_636);\n            int param = _648;\n            r0 += (fa_prev_pal_texel(param) * _651);\n            int param_1 = _648 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _651);\n            int param_2 = _648 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _651);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _619)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _702 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_702 == 0.0)\n            {\n                break;\n            }\n            int _713 = base + (param_6 * 3);\n            total += _702;\n            int param_7 = _713;\n            r0 += (fa_prev_pal_texel(param_7) * _702);\n            int param_8 = _713 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _702);\n            int param_9 = _713 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _702);\n        }\n        if ((_619 < 8) && (total > 0.0))\n        {\n            vec4 _751 = vec4(total);\n            r0 /= _751;\n            r1 /= _751;\n            r2 /= _751;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1069 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1069;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _873;\n    if (has_prev)\n    {\n        _873 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _873 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _888 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1171 = _888.uv;\n    VertexData param_6 = _888;\n    vertex(param_6);\n    _1171 = param_6.uv;\n    mat4 _896 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _903 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _922 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _903;\n    vec4 clip = _922;\n    vec4 param_7 = _922;\n    vec4 _928 = fa_retro_snap(param_7);\n    clip = _928;\n    vec2 param_8 = _1171;\n    vec4 param_9 = _928;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_896 * _903).z;\n    fa_pre_r0 = vec3(_896[0].x, _896[1].x, _896[2].x);\n    fa_pre_r1 = vec3(_896[0].y, _896[1].y, _896[2].y);\n    fa_pre_r2 = vec3(_896[0].z, _896[1].z, _896[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_873)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _903).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1129 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1129;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_217",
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
            "inst_name": "_389",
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
            "inst_name": "_869",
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
            "inst_name": "_199",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _861 = int(fa_skin[0].y);\n    return (_861 == (-2)) ? fa_anim_header : _861;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _871 = fa_morph_header();\n    if (_871 < 0)\n    {\n        return;\n    }\n    int param = _871;\n    vec4 _880 = fa_pal_texel(param);\n    int _886 = min(int(_880.x), 64);\n    int _890 = int(_880.y);\n    int _895 = max(int(_880.z), 1);\n    int _899 = int(_880.w);\n    int _902 = _899 & 1;\n    int _903 = 1 + _902;\n    int _907 = _903 + ((_899 >> 1) & 1);\n    if (gl_VertexID >= _890)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _947;\n    for (int i = 0; i < _886; i++)\n    {\n        int param_1 = (_871 + 1) + (i >> 1);\n        vec4 _942 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _947 = _942.xy;\n        }\n        else\n        {\n            _947 = _942.zw;\n        }\n        int _965 = ((int(_947.x) * _890) + gl_VertexID) * _907;\n        int param_2 = _965;\n        int param_3 = _895;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _947.y);\n        if (shading)\n        {\n            if (_902 != 0)\n            {\n                int param_4 = _965 + 1;\n                int param_5 = _895;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _947.y);\n            }\n            if ((_899 & 2) != 0)\n            {\n                int param_6 = _965 + _903;\n                int param_7 = _895;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _947.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1024 = tangent;\n    vec3 _1026 = _1024.xyz + dt;\n    tangent.x = _1026.x;\n    tangent.y = _1026.y;\n    tangent.z = _1026.z;\n    bool _1040;\n    if (shading)\n    {\n        _1040 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1040 = shading;\n    }\n    if (_1040)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_899 & 2) != 0)\n        {\n            vec4 _1056 = tangent;\n            vec4 _1058 = tangent;\n            vec4 _1063 = tangent;\n            vec3 _1065 = _1063.xyz * inversesqrt(max(dot(_1056.xyz, _1058.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1065.x;\n            tangent.y = _1065.y;\n            tangent.z = _1065.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _386 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _386) & 65535u);\n    return float((weights[i >> 1] >> _386) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _432 = int(fa_skin[1].x);\n    if (_432 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _449 = uintBitsToFloat(weights[i]);\n            int _462 = base + ((int(joints[i]) + ((_449 < 0.0) ? 256 : 0)) * 3);\n            float _465 = abs(_449);\n            int param = _462;\n            r0 += (fa_pal_texel(param) * _465);\n            int param_1 = _462 + 1;\n            r1 += (fa_pal_texel(param_1) * _465);\n            int param_2 = _462 + 2;\n            r2 += (fa_pal_texel(param_2) * _465);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _432)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _516 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_516 == 0.0)\n            {\n                break;\n            }\n            int _527 = base + (param_6 * 3);\n            total += _516;\n            int param_7 = _527;\n            r0 += (fa_pal_texel(param_7) * _516);\n            int param_8 = _527 + 1;\n            r1 += (fa_pal_texel(param_8) * _516);\n            int param_9 = _527 + 2;\n            r2 += (fa_pal_texel(param_9) * _516);\n        }\n        if ((_432 < 8) && (total > 0.0))\n        {\n            vec4 _565 = vec4(total);\n            r0 /= _565;\n            r1 /= _565;\n            r2 /= _565;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _284 = cross(model[1].xyz, model[2].xyz);\n    float _288 = (dot(model[0].xyz, _284) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_284 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _288, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _288), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _147 = fa_mesh_vs_params[11].x > 0.0;\n    bool _154;\n    if (_147)\n    {\n        _154 = p.w > 0.0;\n    }\n    else\n    {\n        _154 = _147;\n    }\n    if (_154)\n    {\n        vec2 _168 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        vec2 _184 = (floor(((_169.xy / vec2(_172)) * _168) + vec2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _196;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _650 = int(fa_skin[1].x);\n    if (_650 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _667 = uintBitsToFloat(weights[i]);\n            int _679 = base + ((int(joints[i]) + ((_667 < 0.0) ? 256 : 0)) * 3);\n            float _682 = abs(_667);\n            int param = _679;\n            r0 += (fa_prev_pal_texel(param) * _682);\n            int param_1 = _679 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _682);\n            int param_2 = _679 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _682);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _650)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _733 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_733 == 0.0)\n            {\n                break;\n            }\n            int _744 = base + (param_6 * 3);\n            total += _733;\n            int param_7 = _744;\n            r0 += (fa_prev_pal_texel(param_7) * _733);\n            int param_8 = _744 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _733);\n            int param_9 = _744 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _733);\n        }\n        if ((_650 < 8) && (total > 0.0))\n        {\n            vec4 _782 = vec4(total);\n            r0 /= _782;\n            r1 /= _782;\n            r2 /= _782;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1092 = fa_pal_texel(param);\n    int _1097 = min(int(_1092.x), 64);\n    int _1101 = int(_1092.y);\n    int _1106 = max(int(_1092.z), 1);\n    int _1110 = int(_1092.w);\n    int _1118 = (1 + (_1110 & 1)) + ((_1110 >> 1) & 1);\n    if (gl_VertexID >= _1101)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1149;\n    for (int i = 0; i < _1097; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1144 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1149 = _1144.xy;\n        }\n        else\n        {\n            _1149 = _1144.zw;\n        }\n        int param_2 = ((int(_1149.x) * _1101) + gl_VertexID) * _1118;\n        int param_3 = _1106;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1149.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1185 = int(fa_skin[0].z);\n    int hp = _1185;\n    if (_1185 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1488 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1488) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1293;\n    if (has_prev)\n    {\n        _1293 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1293 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1308 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1608 = _1308.uv;\n    VertexData param_6 = _1308;\n    vertex(param_6);\n    _1608 = param_6.uv;\n    mat4 _1316 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1323 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1342 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1323;\n    vec4 clip = _1342;\n    vec4 param_7 = _1342;\n    vec4 _1348 = fa_retro_snap(param_7);\n    clip = _1348;\n    vec2 param_8 = _1608;\n    vec4 param_9 = _1348;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1316 * _1323).z;\n    fa_pre_r0 = vec3(_1316[0].x, _1316[1].x, _1316[2].x);\n    fa_pre_r1 = vec3(_1316[0].y, _1316[1].y, _1316[2].y);\n    fa_pre_r2 = vec3(_1316[0].z, _1316[1].z, _1316[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1293)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1323).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1570 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1570;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_248",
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
            "inst_name": "_420",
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
            "inst_name": "_1289",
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
            "inst_name": "_199",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_79",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_176",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _275 = int(fa_skin[0].y);\n    return (_275 == (-2)) ? fa_anim_header : _275;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _285 = fa_morph_header();\n    if (_285 < 0)\n    {\n        return;\n    }\n    int param = _285;\n    vec4 _294 = fa_pal_texel(param);\n    int _300 = min(int(_294.x), 64);\n    int _304 = int(_294.y);\n    int _309 = max(int(_294.z), 1);\n    int _313 = int(_294.w);\n    int _316 = _313 & 1;\n    int _317 = 1 + _316;\n    int _321 = _317 + ((_313 >> 1) & 1);\n    if (gl_VertexID >= _304)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _361;\n    for (int i = 0; i < _300; i++)\n    {\n        int param_1 = (_285 + 1) + (i >> 1);\n        vec4 _356 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _361 = _356.xy;\n        }\n        else\n        {\n            _361 = _356.zw;\n        }\n        int _379 = ((int(_361.x) * _304) + gl_VertexID) * _321;\n        int param_2 = _379;\n        int param_3 = _309;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _361.y);\n        if (shading)\n        {\n            if (_316 != 0)\n            {\n                int param_4 = _379 + 1;\n                int param_5 = _309;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _361.y);\n            }\n            if ((_313 & 2) != 0)\n            {\n                int param_6 = _379 + _317;\n                int param_7 = _309;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _361.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _438 = tangent;\n    vec3 _440 = _438.xyz + dt;\n    tangent.x = _440.x;\n    tangent.y = _440.y;\n    tangent.z = _440.z;\n    bool _454;\n    if (shading)\n    {\n        _454 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _454 = shading;\n    }\n    if (_454)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_313 & 2) != 0)\n        {\n            vec4 _470 = tangent;\n            vec4 _472 = tangent;\n            vec4 _477 = tangent;\n            vec3 _479 = _477.xyz * inversesqrt(max(dot(_470.xyz, _472.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _479.x;\n            tangent.y = _479.y;\n            tangent.z = _479.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_109",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_206",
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
            "inst_name": "_271",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _248 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _248) & 65535u);\n    return float((weights[i >> 1] >> _248) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _296 = int(fa_skin[1].x);\n    if (_296 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _313 = uintBitsToFloat(weights[i]);\n            int _326 = base + ((int(joints[i]) + ((_313 < 0.0) ? 256 : 0)) * 3);\n            float _329 = abs(_313);\n            int param = _326;\n            r0 += (fa_pal_texel(param) * _329);\n            int param_1 = _326 + 1;\n            r1 += (fa_pal_texel(param_1) * _329);\n            int param_2 = _326 + 2;\n            r2 += (fa_pal_texel(param_2) * _329);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _296)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _380 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_380 == 0.0)\n            {\n                break;\n            }\n            int _391 = base + (param_6 * 3);\n            total += _380;\n            int param_7 = _391;\n            r0 += (fa_pal_texel(param_7) * _380);\n            int param_8 = _391 + 1;\n            r1 += (fa_pal_texel(param_8) * _380);\n            int param_9 = _391 + 2;\n            r2 += (fa_pal_texel(param_9) * _380);\n        }\n        if ((_296 < 8) && (total > 0.0))\n        {\n            vec4 _429 = vec4(total);\n            r0 /= _429;\n            r1 /= _429;\n            r2 /= _429;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _140 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _140, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _140), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _557 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _557;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_99",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_195",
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
            "inst_name": "_282",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _274 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _274) & 65535u);\n    return float((weights[i >> 1] >> _274) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _322 = int(fa_skin[1].x);\n    if (_322 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _339 = uintBitsToFloat(weights[i]);\n            int _352 = base + ((int(joints[i]) + ((_339 < 0.0) ? 256 : 0)) * 3);\n            float _355 = abs(_339);\n            int param = _352;\n            r0 += (fa_pal_texel(param) * _355);\n            int param_1 = _352 + 1;\n            r1 += (fa_pal_texel(param_1) * _355);\n            int param_2 = _352 + 2;\n            r2 += (fa_pal_texel(param_2) * _355);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _322)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _406 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_406 == 0.0)\n            {\n                break;\n            }\n            int _417 = base + (param_6 * 3);\n            total += _406;\n            int param_7 = _417;\n            r0 += (fa_pal_texel(param_7) * _406);\n            int param_8 = _417 + 1;\n            r1 += (fa_pal_texel(param_8) * _406);\n            int param_9 = _417 + 2;\n            r2 += (fa_pal_texel(param_9) * _406);\n        }\n        if ((_322 < 8) && (total > 0.0))\n        {\n            vec4 _455 = vec4(total);\n            r0 /= _455;\n            r1 /= _455;\n            r2 /= _455;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _534 = int(fa_skin[0].y);\n    return (_534 == (-2)) ? fa_anim_header : _534;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _544 = fa_morph_header();\n    if (_544 < 0)\n    {\n        return;\n    }\n    int param = _544;\n    vec4 _553 = fa_pal_texel(param);\n    int _559 = min(int(_553.x), 64);\n    int _563 = int(_553.y);\n    int _568 = max(int(_553.z), 1);\n    int _572 = int(_553.w);\n    int _575 = _572 & 1;\n    int _576 = 1 + _575;\n    int _580 = _576 + ((_572 >> 1) & 1);\n    if (gl_VertexID >= _563)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _620;\n    for (int i = 0; i < _559; i++)\n    {\n        int param_1 = (_544 + 1) + (i >> 1);\n        vec4 _615 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _620 = _615.xy;\n        }\n        else\n        {\n            _620 = _615.zw;\n        }\n        int _638 = ((int(_620.x) * _563) + gl_VertexID) * _580;\n        int param_2 = _638;\n        int param_3 = _568;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _620.y);\n        if (shading)\n        {\n            if (_575 != 0)\n            {\n                int param_4 = _638 + 1;\n                int param_5 = _568;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _620.y);\n            }\n            if ((_572 & 2) != 0)\n            {\n                int param_6 = _638 + _576;\n                int param_7 = _568;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _620.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _697 = tangent;\n    vec3 _699 = _697.xyz + dt;\n    tangent.x = _699.x;\n    tangent.y = _699.y;\n    tangent.z = _699.z;\n    bool _713;\n    if (shading)\n    {\n        _713 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _713 = shading;\n    }\n    if (_713)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_572 & 2) != 0)\n        {\n            vec4 _729 = tangent;\n            vec4 _731 = tangent;\n            vec4 _736 = tangent;\n            vec3 _738 = _736.xyz * inversesqrt(max(dot(_729.xyz, _731.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _738.x;\n            tangent.y = _738.y;\n            tangent.z = _738.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _161 = cross(model[1].xyz, model[2].xyz);\n    float _166 = (dot(model[0].xyz, _161) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_161 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _166, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _166), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _824 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _824;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_125",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_221",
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
            "inst_name": "_308",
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
