{
  "format": "factoria.shader/1",
  "engine": "0.85.0",
  "template": "e7ab4f46ee1961c80b76735e18c54c746e01f917723be2f71980bbecd0f6cfa0",
  "slang": "glsl430",
  "params": [
    "alphaCutoff"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5437[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_water_see;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8664;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8664 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8664 = uv;\n    }\n    return _8664;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1759 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1766;\n    if (!_1759)\n    {\n        _1766 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1766 = _1759;\n    }\n    bool _1774;\n    if (!_1766)\n    {\n        _1774 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1774 = _1766;\n    }\n    bool _1781;\n    if (!_1774)\n    {\n        _1781 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1781 = _1774;\n    }\n    bool _1788;\n    if (!_1781)\n    {\n        _1788 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1788 = _1781;\n    }\n    if (_1788)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1798 = vec4(world_pos, 1.0);\n    float _1804 = dot(fa_mesh_fs_params[16], _1798);\n    if (!(_1804 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1826 = vec2(dot(fa_mesh_fs_params[14], _1798), dot(fa_mesh_fs_params[15], _1798)) / vec2(_1804);\n    int _1830 = int(fa_mesh_fs_params[18].x);\n    int _1834 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1834) + clamp(int(floor(((_1826.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1834 - 1)) * _1830)) + clamp(int(floor(((_1826.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1830 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1910 = fa_cluster_texel(param);\n    return ivec2(int(_1910.x), int(_1910.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7404 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7407 = fwidth(_7404);\n    bool _7410 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7417;\n    if (!_7410)\n    {\n        _7417 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7417 = _7410;\n    }\n    if (_7417)\n    {\n        fa_rt_slope = min(1.5 * _7407, 0.100000001490116119384765625 * _7404);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7432 = fa_cluster_lookup(param);\n    fa_cl_slot = _7432.x;\n    fa_cl_local = _7432.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8648 = fa_linear_to_srgb(param);\n        c = _8648;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8656 = fa_srgb_to_linear(param_1);\n            c = _8656;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _630;\n    if (i.front_facing)\n    {\n        _630 = i.world_normal;\n    }\n    else\n    {\n        _630 = -i.world_normal;\n    }\n    vec3 _654 = normalize(i.world_tangent.xyz - (_630 * dot(_630, i.world_tangent.xyz)));\n    vec3 _681 = normalize(((_654 * m.x) + ((cross(_630, _654) * i.world_tangent.w) * m.y)) + (_630 * m.z));\n    vec3 _684;\n    if (i.front_facing)\n    {\n        _684 = _681;\n    }\n    else\n    {\n        _684 = -_681;\n    }\n    return _684;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8810 = fa_tex_fix(param_2, param_3);\n    vec4 _12284 = base_t;\n    _12284.x = _8810.x;\n    _12284.y = _8810.y;\n    _12284.z = _8810.z;\n    base_t = _12284;\n    vec4 _8824 = (_12284 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12002 = i.world_normal;\n    vec2 _12025 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8859 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8859 * 2.0) - vec3(1.0);\n        bool _8866 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8873;\n        if (_8866)\n        {\n            _8873 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8873 = _8866;\n        }\n        if (_8873)\n        {\n            _12025 = m.xy;\n        }\n        else\n        {\n            vec3 _8882 = m;\n            vec2 _8884 = _8882.xy * fa_mesh_fs_params[6].x;\n            vec3 _12292 = _8882;\n            _12292.x = _8884.x;\n            _12292.y = _8884.y;\n            m = _12292;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12292;\n            _12002 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8914 = fa_tex_fix(param_12, param_13);\n    vec4 _12295 = mrt;\n    _12295.x = _8914.x;\n    _12295.y = _8914.y;\n    _12295.z = _8914.z;\n    mrt = _12295;\n    vec4 _8944 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8944.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8955 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8987 = fa_tex_fix(param_20, param_21);\n    float _12007 = fa_mesh_fs_params[20].x;\n    float _12008 = fa_mesh_fs_params[20].y;\n    float _12011 = fa_mesh_fs_params[20].z;\n    float _12010 = fa_mesh_fs_params[21].w;\n    float _12013 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12007 *= _8955.y;\n            _12008 *= _8955.z;\n            _12010 *= _8944.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12011 *= mrt.x;\n            _12013 *= mrt.w;\n        }\n    }\n    return Surface(_8824.xyz, _8824.w, _12002, clamp(fa_mesh_fs_params[5].x * _8914.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8914.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8955.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8987), _12007, _12008, fa_mesh_fs_params[21].xyz, _12010, _12011, fa_mesh_fs_params[20].w, _12013, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _12025);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1990 = rect.zw - rect.xy;\n    vec2 _1994 = _1990 * atlas;\n    vec2 _1998 = ddx * _1994;\n    vec2 _2002 = ddy * _1994;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1990), clamp(0.5 * log2(max(max(dot(_1998, _1998), dot(_2002, _2002)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2035 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2042;\n    if (!_2035)\n    {\n        _2042 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2042 = _2035;\n    }\n    if (_2042)\n    {\n        return;\n    }\n    vec3 _2048 = dFdx(world_pos);\n    vec3 _2051 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2055 = fa_cluster_texel(param);\n    int _2059 = int(_2055.w);\n    if (_2059 < 1)\n    {\n        return;\n    }\n    int _2069 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2069;\n    vec4 _2073 = fa_light_texel(param_1);\n    vec2 _2076 = _2073.yz;\n    int _2080 = int(_2073.w);\n    int param_2 = _2069 + 1;\n    vec4 _2085 = fa_light_texel(param_2);\n    float _2086 = _2085.x;\n    int _2092 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2096 = int(_2055.z);\n    vec3 _2361;\n    for (int k = 0; k < _2059; k++)\n    {\n        int _2109 = _2096 + k;\n        int param_3 = _2080 + (_2109 >> 2);\n        int _2126 = (_2069 + 2) + (int(fa_light_texel(param_3)[_2109 & 3]) * 7);\n        int param_4 = _2126 + 6;\n        vec4 _2131 = fa_light_texel(param_4);\n        if (((int(_2131.w + 0.5) >> _2092) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2126;\n        vec4 _2146 = fa_light_texel(param_5);\n        int param_6 = _2126 + 1;\n        vec4 _2151 = fa_light_texel(param_6);\n        int param_7 = _2126 + 2;\n        vec4 _2156 = fa_light_texel(param_7);\n        vec3 _2159 = _2146.xyz;\n        float _2164 = dot(_2159, world_pos) + _2146.w;\n        vec3 _2166 = _2151.xyz;\n        float _2171 = dot(_2166, world_pos) + _2151.w;\n        vec3 _2173 = _2156.xyz;\n        float _2178 = dot(_2173, world_pos) + _2156.w;\n        bool _2183 = abs(_2164) > 0.5;\n        bool _2191;\n        if (!_2183)\n        {\n            _2191 = abs(_2171) > 0.5;\n        }\n        else\n        {\n            _2191 = _2183;\n        }\n        bool _2199;\n        if (!_2191)\n        {\n            _2199 = abs(_2178) > 0.5;\n        }\n        else\n        {\n            _2199 = _2191;\n        }\n        if (_2199)\n        {\n            continue;\n        }\n        float _2214 = clamp(dot(geo_normal, normalize(_2173)) * _2131.z, 0.0, 1.0);\n        if (_2214 <= 0.0)\n        {\n            continue;\n        }\n        float _2234 = (clamp((0.5 - abs(_2178)) * 10.0, 0.0, 1.0) * _2214) * _2131.x;\n        vec2 _2242 = vec2(_2164 + 0.5, 0.5 - _2171);\n        vec2 _2252 = vec2(dot(_2159, _2048), dot(_2166, _2048));\n        vec2 _2262 = vec2(dot(_2159, _2051), dot(_2166, _2051));\n        int param_8 = _2126 + 5;\n        vec4 _2267 = fa_light_texel(param_8);\n        int param_9 = _2126 + 3;\n        vec4 _2272 = fa_light_texel(param_9);\n        int param_10 = _2126 + 4;\n        vec4 _2277 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2267.xyz;\n        bool _2287 = _2272.z > _2272.x;\n        if (_2287)\n        {\n            vec4 param_11 = _2272;\n            vec2 param_12 = _2242;\n            vec2 param_13 = _2076;\n            vec2 param_14 = _2252;\n            vec2 param_15 = _2262;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2086 > 0.5) && (_2086 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2313 = fa_dc_to_linear(param_16);\n                vec4 _12103 = tx;\n                _12103.x = _2313.x;\n                _12103.y = _2313.y;\n                _12103.z = _2313.z;\n                tx = _12103;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2234 * tex_a) * _2267.w, 0.0, 1.0)));\n        if (_2277.z > _2277.x)\n        {\n            vec4 param_17 = _2277;\n            vec2 param_18 = _2242;\n            vec2 param_19 = _2076;\n            vec2 param_20 = _2252;\n            vec2 param_21 = _2262;\n            vec4 _2357 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2086 > 1.5)\n            {\n                vec3 param_22 = _2357.xyz;\n                vec3 _2367 = fa_dc_to_srgb(param_22);\n                _2361 = _2367;\n            }\n            else\n            {\n                _2361 = _2357.xyz;\n            }\n            vec3 _2376 = (_2361 * 2.0) - vec3(1.0);\n            vec2 _2381 = _2376.xy * _2131.y;\n            vec3 _2403 = (normalize(_2159) * _2381.x) + (normalize(_2166) * _2381.y);\n            vec3 _2406 = normalize(normal);\n            normal = normalize(mix(_2406, normalize((_2406 * max(_2376.z, 0.0500000007450580596923828125)) + (_2403 - (_2406 * dot(_2406, _2403)))), vec3(clamp(_2234 * (_2287 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9316 = ix < org.x;\n    bool _9325;\n    if (!_9316)\n    {\n        _9325 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9325 = _9316;\n    }\n    bool _9333;\n    if (!_9325)\n    {\n        _9333 = iz < org.y;\n    }\n    else\n    {\n        _9333 = _9325;\n    }\n    bool _9342;\n    if (!_9333)\n    {\n        _9342 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9342 = _9333;\n    }\n    if (_9342)\n    {\n        return 0.0;\n    }\n    int _9352 = ((ix & 31) * 32) + (iz & 31);\n    int _9357 = base + (_9352 >> 2);\n    vec4 _9368 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9357 & 1023, _9357 >> 10), 0);\n    int _9371 = _9352 & 3;\n    float _9375;\n    if (_9371 == 0)\n    {\n        _9375 = _9368.x;\n    }\n    else\n    {\n        float _9383;\n        if (_9371 == 1)\n        {\n            _9383 = _9368.y;\n        }\n        else\n        {\n            float _9391;\n            if (_9371 == 2)\n            {\n                _9391 = _9368.z;\n            }\n            else\n            {\n                _9391 = _9368.w;\n            }\n            _9383 = _9391;\n        }\n        _9375 = _9383;\n    }\n    return float(y < (_9375 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9421 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9426 = _9421.xz - vec2(0.5);\n    vec2 _9429 = floor(_9426);\n    vec2 _9433 = _9426 - _9429;\n    int _9437 = int(_9429.x);\n    int _9441 = int(_9429.y);\n    int _9445 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9453 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9437;\n    int param_1 = _9441;\n    float _9461 = _9421.y;\n    float param_2 = _9461;\n    int param_3 = _9445;\n    ivec2 param_4 = _9453;\n    int _9469 = _9437 + 1;\n    int param_5 = _9469;\n    int param_6 = _9441;\n    float param_7 = _9461;\n    int param_8 = _9445;\n    ivec2 param_9 = _9453;\n    int _9483 = _9441 + 1;\n    int param_10 = _9437;\n    int param_11 = _9483;\n    float param_12 = _9461;\n    int param_13 = _9445;\n    ivec2 param_14 = _9453;\n    int param_15 = _9469;\n    int param_16 = _9483;\n    float param_17 = _9461;\n    int param_18 = _9445;\n    ivec2 param_19 = _9453;\n    float _9513 = _9433.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9513), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9513), _9433.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9103 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9113 = _9103 + vec3(dot(_9103, _9103.yzx + vec3(33.3300018310546875)));\n    return fract((_9113.x + _9113.y) * _9113.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9127 = floor(p);\n    vec2 _9130 = fract(p);\n    vec2 _9138 = (_9130 * _9130) * (vec2(3.0) - (_9130 * 2.0));\n    vec2 _9143 = mod(_9127, vec2(period));\n    vec2 _9150 = mod(_9127 + vec2(1.0), vec2(period));\n    vec2 param = _9143;\n    vec2 param_1 = vec2(_9150.x, _9143.y);\n    float _9162 = _9138.x;\n    vec2 param_2 = vec2(_9143.x, _9150.y);\n    vec2 param_3 = _9150;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9162), mix(fa_hash21(param_2), fa_hash21(param_3), _9162), _9138.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9205 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9205 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9213 = xz * 3.0;\n    vec2 _9219 = mod(floor(_9213), vec2(3840.0));\n    vec2 param = _9219 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9237 = fract(_9213) - vec2(0.5);\n    vec2 param_1 = _9219 + vec2(3.0);\n    vec2 param_2 = _9219 + vec2(29.0);\n    vec2 _9255 = _9237 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9219 + vec2(17.0);\n    float _9267 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9270 = length(_9255);\n    float _9275 = _9270 - (_9267 * 0.3499999940395355224609375);\n    return (_9255 / vec2(max(_9270, 9.9999997473787516355514526367188e-05))) * ((sin(_9275 * 70.0) * (((1.0 - _9267) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9275)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9237.x), abs(_9237.y))))) * _9205);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9529 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9529;\n    float _9533 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9533;\n    float _9537 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9537;\n    if (((_9529 <= 0.0) && (_9533 <= 0.0)) && (_9537 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9555 = 1.0 - fa_shelter(param);\n    float _9557 = wet;\n    float _9558 = _9557 * _9555;\n    wet = _9558;\n    float _9560 = snow;\n    float _9561 = _9560 * _9555;\n    snow = _9561;\n    float _9563 = pud;\n    float _9564 = _9563 * _9555;\n    pud = _9564;\n    if (((_9558 <= 0.0) && (_9561 <= 0.0)) && (_9564 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9579 = s.normal;\n    float _9583 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9579).y);\n    float _9586 = s.metallic;\n    float _9588 = 1.0 - clamp(_9586, 0.0, 1.0);\n    float _9592 = 1.0 - _9583;\n    float _9593 = wet * _9592;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9593) * _9588));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9593);\n    float _9616 = (0.300000011920928955078125 * _9593) * _9588;\n    if (_9616 > s.clearcoat)\n    {\n        s.clearcoat = _9616;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9629;\n    if (pud > 0.0)\n    {\n        _9629 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9629 = 0.0;\n    }\n    if (_9629 > 0.0)\n    {\n        vec2 _9647 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9647 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9647 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9680 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9629) * _9592;\n        if (_9680 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9680));\n            float _9695 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9695 > 0.0)\n            {\n                vec2 param_5 = _9647;\n                float param_6 = _9695;\n                float param_7 = fa_footprint;\n                vec2 _9707 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9707.x, 0.0, _9707.y) * _9680);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9680));\n            s.metallic *= (1.0 - _9680);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9680);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9680);\n            s.clearcoat = max(s.clearcoat, _9680);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9583 * 0.949999988079071044921875));\n    s.metallic *= _9592;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9583);\n    s.clearcoat *= _9592;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _712;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _712 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _712 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_712, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _740 = fa_dither_noise();\n        bool _743;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _743 = _740 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _743 = _740 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_743)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5363 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5371 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5374 = int(_5363);\n    int _5377 = int(_5371);\n    float _5387 = _5371 - float(_5377);\n    int _5441 = (_5374 * 9) + _5377;\n    int _5461 = ((_5374 + 1) * 9) + _5377;\n    return mix(mix(_5437[_5441], _5437[_5441 + 1], _5387), mix(_5437[_5461], _5437[_5461 + 1], _5387), _5363 - float(_5374));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11911 = false;\n    float _11912 = 1.0;\n    float _11913 = 1.0;\n    float _11914 = 1.0;\n    float _11915 = 0.0;\n    float _11916 = 0.0;\n    float _11917 = 0.0;\n    float _11918 = 0.0;\n    float _11920 = 1.0;\n    bool _11921 = false;\n    vec3 _11922 = vec3(0.0);\n    float _11923 = 1.0;\n    float _11924 = 1.0;\n    float _11925 = 1.0;\n    float _11926 = 0.0;\n    float _11927 = 0.0;\n    vec3 _11928 = vec3(1.0, 0.0, 0.0);\n    vec3 _11929 = vec3(0.0, 0.0, 1.0);\n    float _11930 = 1.0;\n    float _11931 = 1.0;\n    bool _11932 = false;\n    float _11933 = 0.0;\n    vec3 _11934 = vec3(1.0, 0.0, 0.0);\n    float _11935 = 0.0;\n    float _11936 = 0.0;\n    vec3 _11937 = vec3(1.0);\n    float _11938 = 0.0;\n    float _5521 = clamp(s.specular, 0.0, 1.0);\n    float _5525 = clamp(s.ior, 1.0, 3.0);\n    bool _5530 = (_5521 != 1.0) || (_5525 != 1.5);\n    bool _5539;\n    if (!_5530)\n    {\n        _5539 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5539 = _5530;\n    }\n    if (_5539)\n    {\n        float _5547 = (_5525 - 1.0) / (_5525 + 1.0);\n        f0 = mix(min(vec3(_5547 * _5547) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5521, s.albedo, vec3(metallic));\n        _11912 = mix(_5521, 1.0, metallic);\n        _11911 = true;\n    }\n    float _5574 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5574 > 0.0)\n    {\n        float _5582 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11915 = _5574;\n        _11916 = _5582;\n        float _5589 = _5582 * _5582;\n        _11917 = _5589;\n        _11918 = _5589 * _5589;\n        float _5601 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11920 = _5601;\n        _11913 = 1.0 - (_5574 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5601, 0.0, 1.0), 5.0))));\n        _11911 = true;\n    }\n    vec3 _5620 = max(s.sheen_color, vec3(0.0));\n    float _5629 = max(_5620.x, max(_5620.y, _5620.z));\n    if (_5629 > 0.0)\n    {\n        float _5637 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11921 = true;\n        _11922 = _5620;\n        _11923 = _5637;\n        _11924 = _5637 * _5637;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5637;\n        float _5654 = fa_sheen_albedo(param, param_1);\n        _11926 = _5654;\n        _11925 = 1.0 - min(_5629 * _5654, 1.0);\n        _11911 = true;\n    }\n    _11914 = _11913 * _11925;\n    float _5673 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5673 != 0.0)\n    {\n        vec3 _5688 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5688;\n        if (dot(_5688, _5688) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5700 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5700.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5700.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5700.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5704 = t;\n        vec3 _5705 = normalize(_5704);\n        t = _5705;\n        vec3 _5730 = normalize((_5705 * cos(s.anisotropy_rotation)) + ((cross(n, _5705) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11928 = _5730;\n        _11929 = cross(n, _5730);\n        float _5740 = roughness * roughness;\n        float _5746 = mix(_5740, 1.0, _5673 * _5673);\n        bool _5748 = _5673 > 0.0;\n        _11930 = _5748 ? _5746 : _5740;\n        _11931 = _5748 ? _5740 : _5746;\n        _11927 = _5673;\n        _11911 = true;\n    }\n    float _5765 = clamp(s.hair, 0.0, 1.0);\n    if (_5765 > 0.0)\n    {\n        vec3 _5780 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5780;\n        if (dot(_5780, _5780) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5791 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5791.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5791.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5791.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5795 = t_1;\n        vec3 _5796 = normalize(_5795);\n        t_1 = _5796;\n        vec3 _5805 = cross(n, _5796) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11934 = normalize((t_1 * s.hair_flow.x) + (_5805 * s.hair_flow.y));\n        }\n        else\n        {\n            _11934 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5805 * sin(s.anisotropy_rotation)));\n        }\n        _11932 = true;\n        _11933 = _5765;\n        _11935 = clamp(s.hair_shift, -1.0, 1.0);\n        _11936 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11937 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11938 = clamp(s.hair_wrap, 0.0, 1.0) * _5765;\n        _11911 = true;\n    }\n    return FaLayers(_11911, _11912, _11913, _11914, _11915, _11916, _11917, _11918, i.world_normal, _11920, _11921, _11922, _11923, _11924, _11925, _11926, _11927, _11928, _11929, _11930, _11931, _11932, _11933, _11934, _11935, _11936, _11937, _11938);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4518 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4518;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5174 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5179 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5174 > 0.0005000000237487256526947021484375)\n    {\n        if (_5179)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5174;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5174;\n        }\n    }\n    bool _5230 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5230)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5261 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5261)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5179 || _5230) || _5261)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4538 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4541 = _4538.x;\n    float _4543 = _4538.z;\n    vec2 e = vec2(_4541, _4543);\n    if (_4538.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4543)) * ((_4541 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4541)) * ((_4543 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9796 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9801 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9806 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9811 = fa_light_texel(param_3);\n    bool _9814 = _9811.z < 0.5;\n    bool _9822;\n    if (!_9814)\n    {\n        _9822 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9822 = _9814;\n    }\n    if (_9822)\n    {\n        return vec3(0.0);\n    }\n    float _9829 = max(_9796.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9832 = _9801.xyz;\n    vec3 _9836 = _9796.xyz;\n    vec3 _9840 = (fa_world_pos - _9836) / vec3(_9829);\n    vec3 _9849 = min(_9840 + vec3(0.5), (_9832 - vec3(0.5)) - _9840);\n    float _9858 = min(_9849.x, min(_9849.y, _9849.z));\n    if (!(_9858 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9873 = _9832 - vec3(1.0);\n    vec3 _9874 = clamp(_9840, vec3(0.0), _9873);\n    vec3 _9882 = min(floor(_9874), max(_9832 - vec3(2.0), vec3(0.0)));\n    vec3 _9886 = _9874 - _9882;\n    vec3 _9897 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9829));\n    int _9902 = int(_9806.y + 0.5);\n    float _9907 = 0.3257350027561187744140625 * n.y;\n    float _9911 = 0.3257350027561187744140625 * n.z;\n    float _9915 = 0.3257350027561187744140625 * n.x;\n    float _9922 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9929 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9938 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9945 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9958 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9965 = 8 + int(_9811.w);\n    float _9992;\n    float _10005;\n    float _10019;\n    for (int k = 0; k < _9965; k++)\n    {\n        float _9978 = float(k & 1);\n        float _9982 = float((k >> 1) & 1);\n        float _9986 = float((k >> 2) & 1);\n        if (_9978 > 0.5)\n        {\n            _9992 = _9886.x;\n        }\n        else\n        {\n            _9992 = 1.0 - _9886.x;\n        }\n        if (_9982 > 0.5)\n        {\n            _10005 = _9886.y;\n        }\n        else\n        {\n            _10005 = 1.0 - _9886.y;\n        }\n        if (_9986 > 0.5)\n        {\n            _10019 = _9886.z;\n        }\n        else\n        {\n            _10019 = 1.0 - _9886.z;\n        }\n        float _10029 = (_9992 * _10005) * _10019;\n        if (!(_10029 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10042 = min(_9882 + vec3(_9978, _9982, _9986), _9873);\n        int _10062 = int(((_9806.x + _10042.x) + (_9801.x * (_10042.y + (_9801.y * _10042.z)))) + 0.5);\n        vec2 _10077 = vec2(float(_10062 % _9902) * 10.0, 1024.0 + (float(_10062 / _9902) * 11.0));\n        vec2 param_4 = _10077 + vec2(9.5, 10.5);\n        vec4 _10085 = fa_gi_fetch(param_4);\n        bool _10088 = _10085.y < 0.5;\n        bool _10097;\n        if (!_10088)\n        {\n            _10097 = _10085.x > _9811.y;\n        }\n        else\n        {\n            _10097 = _10088;\n        }\n        if (_10097)\n        {\n            continue;\n        }\n        vec3 _10109 = _9897 - (_9836 + (_10042 * _9829));\n        float _10112 = length(_10109);\n        vec3 _10118 = _10109 / vec3(max(_10112, 9.9999997473787516355514526367188e-05));\n        float _10128 = max(9.9999997473787516355514526367188e-05, (dot(-_10118, n) + 1.0) * 0.5);\n        float w = _10029 * (_10128 * _10128);\n        vec3 param_5 = _10118;\n        vec2 param_6 = (_10077 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10147 = fa_gi_fetch(param_6);\n        float _10154 = _10112 / max(_9806.z, 9.9999997473787516355514526367188e-05);\n        float _10157 = _10147.x;\n        if (_10154 > _10157)\n        {\n            float _10170 = max(_10147.y - (_10157 * _10157), 0.0);\n            float _10175 = _10154 - _10157;\n            float _10184 = _10170 / max(_10170 + (_10175 * _10175), 9.9999999600419720025001879548654e-13);\n            w *= ((_10184 * _10184) * _10184);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10077 + vec2(0.5, 10.5);\n        vec2 param_8 = _10077 + vec2(1.5, 10.5);\n        vec2 param_9 = _10077 + vec2(2.5, 10.5);\n        vec2 param_10 = _10077 + vec2(3.5, 10.5);\n        vec2 param_11 = _10077 + vec2(4.5, 10.5);\n        vec2 param_12 = _10077 + vec2(5.5, 10.5);\n        vec2 param_13 = _10077 + vec2(6.5, 10.5);\n        vec2 param_14 = _10077 + vec2(7.5, 10.5);\n        vec2 param_15 = _10077 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9907)) + (fa_gi_fetch(param_9).xyz * _9911)) + (fa_gi_fetch(param_10).xyz * _9915)) + (fa_gi_fetch(param_11).xyz * _9922)) + (fa_gi_fetch(param_12).xyz * _9929)) + (fa_gi_fetch(param_13).xyz * _9938)) + (fa_gi_fetch(param_14).xyz * _9945)) + (fa_gi_fetch(param_15).xyz * _9958)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9858 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10307;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10307 = _9811.x;\n    }\n    else\n    {\n        _10307 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9806.w * _10307);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10328 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10336;\n    if (_10328)\n    {\n        _10336 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10336 = _10328;\n    }\n    vec4 _10337;\n    if (_10336)\n    {\n        _10337 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10337 = fa_mesh_fs_params[0];\n    }\n    vec3 _10349 = normalize(_10337.xyz - fa_world_pos);\n    int _10354 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10359 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10359) && (k < 8); k++)\n    {\n        int param = _10354 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10349;\n        vec3 _10384 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10389 = param_3 * left;\n        acc += (_10384 * _10389);\n        left -= _10389;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10418 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10418;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10460 = vec4(fa_world_pos, 1.0);\n        vec2 _10479 = vec2(dot(fa_mesh_fs_params[26], _10460), dot(fa_mesh_fs_params[27], _10460)) / vec2(max(dot(fa_mesh_fs_params[28], _10460), 9.9999997473787516355514526367188e-05));\n        float _10488;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10488 = (_10479.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10488 = 0.5 - (_10479.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10479.x * 0.5) + 0.5, _10488) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7374;\n    if (fa_lm.z > 0.5)\n    {\n        _7374 = 0.0;\n    }\n    else\n    {\n        _7374 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7385 = _7374 < 1.0;\n    bool _7391;\n    if (_7385)\n    {\n        int param = li;\n        _7391 = fa_light_baked(param);\n    }\n    else\n    {\n        _7391 = _7385;\n    }\n    return _7391 ? _7374 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7612 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7618;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7618 = normalize(_7612);\n    }\n    else\n    {\n        _7618 = normalize(_7612 - world_pos);\n    }\n    vec3 _7633;\n    if (dot(gn, _7618) < 0.0)\n    {\n        _7633 = -gn;\n    }\n    else\n    {\n        _7633 = gn;\n    }\n    return _7633;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _991 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1004 = (c - (ru * hx)) - p;\n        vec3 _1010 = ru * (2.0 * hx);\n        float _1016 = max(dot(_1010, _1010), 9.9999999392252902907785028219223e-09);\n        float _1020 = dot(_1004, _1010);\n        float t = clamp((-_1020) / _1016, 0.0, 1.0);\n        if (_991)\n        {\n            float _1035 = dot(r, _1010);\n            float _1041 = _1016 - (_1035 * _1035);\n            if (abs(_1041) > (9.9999997473787516355514526367188e-06 * _1016))\n            {\n                t = clamp(((dot(r, _1004) * _1035) - _1020) / _1041, 0.0, 1.0);\n            }\n        }\n        return (p + _1004) + (_1010 * t);\n    }\n    vec3 q = p;\n    float _1073 = dot(r, axis);\n    bool _1081;\n    if (_991)\n    {\n        _1081 = abs(_1073) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1081 = _991;\n    }\n    if (_1081)\n    {\n        float _1091 = dot(c - p, axis) / _1073;\n        if (_1091 > 0.0)\n        {\n            q = p + (r * _1091);\n        }\n    }\n    vec3 _1104 = q - c;\n    vec2 xy = vec2(dot(_1104, ru), dot(_1104, uu));\n    if (shape > 0.5)\n    {\n        float _1119 = length(xy);\n        if (_1119 > hx)\n        {\n            xy *= (hx / _1119);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _760 = abs(d);\n    float _762 = _760.x;\n    float _764 = _760.y;\n    bool _765 = _762 >= _764;\n    bool _773;\n    if (_765)\n    {\n        _773 = _762 >= _760.z;\n    }\n    else\n    {\n        _773 = _765;\n    }\n    int _774;\n    if (_773)\n    {\n        _774 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _787;\n        if (_764 >= _760.z)\n        {\n            _787 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _787 = (d.z > 0.0) ? 4 : 5;\n        }\n        _774 = _787;\n    }\n    return _774;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _911 = dot(d, right);\n    float _915 = dot(d, up);\n    float _926;\n    if (((_911 * _911) + (_915 * _915)) > 1.0000000133514319600180897396058e-10)\n    {\n        _926 = atan(_915, _911) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _926 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_926 - floor(_926)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1157 = fa_light_base(param);\n    bool _1161 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1157;\n    vec4 _1165 = fa_light_texel(param_1);\n    int param_2 = _1157 + 1;\n    vec4 _1170 = fa_light_texel(param_2);\n    float _1173 = _1170.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1183 = _1161 && (_1173 > 2.5);\n    fa_light_is_area = _1183;\n    bool _1185 = _1173 < 0.5;\n    vec3 l;\n    if (_1185)\n    {\n        l = normalize(_1165.xyz);\n        if (_1161)\n        {\n            int param_3 = _1157 + 6;\n            vec4 _1199 = fa_light_texel(param_3);\n            if (_1199.z > 0.5)\n            {\n                int param_4 = _1157 + 4;\n                vec4 _1209 = fa_light_texel(param_4);\n                int param_5 = _1157 + 5;\n                vec4 _1214 = fa_light_texel(param_5);\n                vec2 param_6 = _1199.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1209.xyz) * _1209.w, (-dot(world_pos, _1214.xyz)) * _1214.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1244 = _1165.xyz;\n        vec3 _1246 = _1244 - world_pos;\n        vec3 to_light = _1246;\n        float _1249 = length(_1246);\n        float reach = _1249;\n        bool front = true;\n        if (_1183)\n        {\n            int param_8 = _1157 + 7;\n            reach = max(_1249 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1157 + 4;\n            vec4 _1273 = fa_light_texel(param_9);\n            int param_10 = _1157 + 5;\n            vec4 _1278 = fa_light_texel(param_10);\n            int param_11 = _1157 + 6;\n            vec4 _1283 = fa_light_texel(param_11);\n            float _1284 = _1283.w;\n            int param_12 = _1157 + 2;\n            vec3 _1291 = normalize(fa_light_texel(param_12).xyz);\n            bool _1293 = _1284 > 1.5;\n            bool _1301;\n            if (!_1293)\n            {\n                _1301 = dot(_1291, to_light) < 0.0;\n            }\n            else\n            {\n                _1301 = _1293;\n            }\n            front = _1301;\n            vec3 r = vec3(0.0);\n            bool _1307 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1315;\n            if (_1307)\n            {\n                _1315 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1315 = _1307;\n            }\n            vec4 _1316;\n            if (_1315)\n            {\n                _1316 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1316 = fa_mesh_fs_params[0];\n            }\n            vec3 _1329 = _1316.xyz - world_pos;\n            bool _1333 = dot(n, n) > 0.5;\n            bool _1341;\n            if (_1333)\n            {\n                _1341 = dot(_1329, _1329) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1341 = _1333;\n            }\n            if (_1341)\n            {\n                r = reflect(-normalize(_1329), normalize(n));\n            }\n            vec3 param_13 = _1244;\n            vec3 param_14 = _1291;\n            vec3 param_15 = _1273.xyz;\n            vec3 param_16 = _1278.xyz;\n            float param_17 = _1273.w;\n            float param_18 = _1278.w;\n            float param_19 = _1284;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1377 = length(to_light);\n        dist = _1377;\n        l = to_light / vec3(max(_1377, 9.9999997473787516355514526367188e-05));\n        float _1391 = reach / max(_1165.w, 0.001000000047497451305389404296875);\n        float _1397 = clamp(1.0 - (_1391 * _1391), 0.0, 1.0);\n        float _1399;\n        if (front)\n        {\n            _1399 = _1397 * _1397;\n        }\n        else\n        {\n            _1399 = 0.0;\n        }\n        atten = _1399;\n        bool _1410 = _1173 < 2.5;\n        if ((_1173 > 1.5) && _1410)\n        {\n            int param_22 = _1157 + 2;\n            vec4 _1418 = fa_light_texel(param_22);\n            float _1428 = _1418.w;\n            int param_23 = _1157 + 3;\n            vec4 _1433 = fa_light_texel(param_23);\n            float _1434 = _1433.x;\n            float cos_inner = _1434;\n            if (_1434 > 1.5)\n            {\n                cos_inner = mix(_1428, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1428, cos_inner, dot(-l, normalize(_1418.xyz)));\n        }\n        if (_1161 && (_1173 < 1.5))\n        {\n            int param_24 = _1157 + 6;\n            vec4 _1458 = fa_light_texel(param_24);\n            if (_1458.z > 0.5)\n            {\n                vec3 _1466 = -to_light;\n                int param_25 = _1157 + 4;\n                int param_26 = _1157 + 5;\n                vec3 _1480 = fa_light_texel(param_25).xyz;\n                vec3 _1484 = fa_light_texel(param_26).xyz;\n                vec3 _1493 = vec3(dot(_1466, _1480), dot(_1466, _1484), dot(_1466, cross(_1480, _1484)));\n                vec3 param_27 = _1493;\n                int _1497 = fa_cube_face(param_27);\n                int param_28 = _1497;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1524 = vec2(dot(_1493, cross(param_29, param_30)), dot(_1493, param_30)) / vec2(max(dot(_1493, param_29), 9.9999997473787516355514526367188e-05));\n                int _1528 = _1497 / 3;\n                vec2 param_31 = _1458.xy + (vec2(float(_1497 - (_1528 * 3)), float(_1528)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1524.x), 0.5 - (0.5 * _1524.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1157 + 7;\n            vec4 _1558 = fa_light_texel(param_33);\n            if (_1558.z > 0.5)\n            {\n                int param_34 = _1157 + 2;\n                int param_35 = _1157 + 4;\n                int param_36 = _1157 + 5;\n                vec2 param_37 = _1558.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1161 && _1410)\n            {\n                int param_42 = _1157 + 6;\n                vec4 _1605 = fa_light_texel(param_42);\n                int param_43 = _1157 + 7;\n                vec4 _1610 = fa_light_texel(param_43);\n                bool _1613 = _1605.z > 0.5;\n                bool _1620;\n                if (!_1613)\n                {\n                    _1620 = _1610.z > 0.5;\n                }\n                else\n                {\n                    _1620 = _1613;\n                }\n                if (_1620)\n                {\n                    int param_44 = _1157 + 2;\n                    vec4 _1627 = fa_light_texel(param_44);\n                    vec3 _1631 = normalize(_1627.xyz);\n                    int param_45 = _1157 + 4;\n                    vec4 _1636 = fa_light_texel(param_45);\n                    int param_46 = _1157 + 5;\n                    vec4 _1641 = fa_light_texel(param_46);\n                    if (_1613)\n                    {\n                        vec3 _1649 = -to_light;\n                        float _1656 = _1627.w;\n                        float _1672 = 0.5 / max(dot(_1649, _1631) * (sqrt(max(1.0 - (_1656 * _1656), 0.0)) / max(_1656, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1605.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1649, _1636.xyz) * _1672), 0.5 - (dot(_1649, _1641.xyz) * _1672));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1610.z > 0.5)\n                    {\n                        vec2 param_49 = _1610.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1631;\n                        vec3 param_52 = _1636.xyz;\n                        vec3 param_53 = _1641.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11899 = _1170.xyz * atten;\n    if (_1161)\n    {\n        _11899 *= fa_light_tint;\n    }\n    int _1741;\n    if (_1185)\n    {\n        _1741 = 0;\n    }\n    else\n    {\n        _1741 = ((_1173 > 1.5) && (_1173 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11899, atten, 1.0, dist, _1741);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2481;\n    if (i == 0)\n    {\n        _2481 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2497;\n        if (i == 1)\n        {\n            _2497 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2505;\n            if (i == 2)\n            {\n                _2505 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2505 = fa_shadows[24].w;\n            }\n            _2497 = _2505;\n        }\n        _2481 = _2497;\n    }\n    return _2481;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2538 = fa_shadow_depth(param, param_1);\n    float _2542;\n    if (conv.x < 0.5)\n    {\n        _2542 = _2538;\n    }\n    else\n    {\n        _2542 = (conv.y * conv.z) / (conv.z - (_2538 * (conv.z - conv.y)));\n    }\n    return _2542;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2445;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2445 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2445 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2445, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2588 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2594 = vec2(cos(_2588), sin(_2588));\n    vec2 dir = _2594;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2603;\n        if (k < 0.0)\n        {\n            _2603 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2603 = k;\n        }\n        float _2622 = clamp((_2603 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2641 = sqrt((float(i) + 0.5) * 0.0625) * _2622;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2641));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2655 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2655 < (zr - (_2641 * plane)))\n            {\n                sum += _2655;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2683 = sum / cnt;\n        float _2693;\n        if (k < 0.0)\n        {\n            _2693 = (-k) / max(_2683, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2693 = k;\n        }\n        radius = clamp(((max(zr - _2683, 0.0) * unit) * _2693) / texel_m, 1.5, 16.0);\n        dir = _2594;\n    }\n    float lit = 0.0;\n    int _2719 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2719; i_1++)\n    {\n        float _2738 = sqrt((float(i_1) + 0.5) / float(_2719)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2738));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2738 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2719);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2784 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2789 = clamp(dot(n, l), 0.0, 1.0);\n    float _2795 = sqrt(1.0 - (_2789 * _2789));\n    float _2803 = min(_2795 / max(_2789, 0.20000000298023223876953125), 4.0);\n    float _2808;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2808 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2808 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2833 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2808 * _2795)), 1.0);\n    float _2840 = _2833.x;\n    bool _2843 = _2840 < fa_shadows[ci * 1 + 16].x;\n    bool _2852;\n    if (!_2843)\n    {\n        _2852 = _2840 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2852 = _2843;\n    }\n    bool _2861;\n    if (!_2852)\n    {\n        _2861 = _2833.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2861 = _2852;\n    }\n    bool _2870;\n    if (!_2861)\n    {\n        _2870 = _2833.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2870 = _2861;\n    }\n    bool _2877;\n    if (!_2870)\n    {\n        _2877 = _2833.z > 1.0;\n    }\n    else\n    {\n        _2877 = _2870;\n    }\n    if (_2877)\n    {\n        return -1.0;\n    }\n    float _2885;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2885 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2885 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2833.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2833.z - ((_2885 * (1.0 + (0.5 * _2803))) / _2784);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2784;\n    float param_5 = _2784 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2803, 3.0)) * 0.5) / _2784;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3263 = int(fa_shadows[25].x + 0.5);\n    if (_3263 < 1)\n    {\n        return 1.0;\n    }\n    float _3278 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3263 - 1;\n    if (_3278 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3290 = _3263 > 1;\n    bool _3297;\n    if (_3290)\n    {\n        _3297 = _3278 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3297 = _3290;\n    }\n    if (_3297)\n    {\n        ci = 1;\n    }\n    bool _3301 = _3263 > 2;\n    bool _3308;\n    if (_3301)\n    {\n        _3308 = _3278 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3308 = _3301;\n    }\n    if (_3308)\n    {\n        ci = 2;\n    }\n    bool _3312 = _3263 > 3;\n    bool _3319;\n    if (_3312)\n    {\n        _3319 = _3278 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3319 = _3312;\n    }\n    if (_3319)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3330 = min(_3263, 4);\n    float _3371;\n    for (int c = ci; c < _3330; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3350 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3350;\n            break;\n        }\n        if (_3350 < 0.0)\n        {\n            continue;\n        }\n        s = _3350;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3371 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3371 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3390 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3371, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3278 - (fa_shadow_split_at(param_7) - _3390)) / _3390, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3422;\n        if ((ci + 1) < _3263)\n        {\n            _3422 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3422 = 1.0;\n        }\n        s = mix(s, _3422, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _3532 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3538;\n    if (_3532)\n    {\n        _3538 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3538 = _3532;\n    }\n    if (_3538)\n    {\n        float _3552 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3560 = vec4(fa_world_pos, 1.0);\n        float _3566 = dot(fa_mesh_fs_params[28], _3560);\n        if (_3566 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3585 = vec2(dot(fa_mesh_fs_params[26], _3560), dot(fa_mesh_fs_params[27], _3560)) / vec2(_3566);\n            float _3590 = (_3585.x * 0.5) + 0.5;\n            float _3594;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3594 = (_3585.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3594 = 0.5 - (_3585.y * 0.5);\n            }\n            bool _3610 = _3590 >= 0.0;\n            bool _3616;\n            if (_3610)\n            {\n                _3616 = _3590 < 1.0;\n            }\n            else\n            {\n                _3616 = _3610;\n            }\n            bool _3622;\n            if (_3616)\n            {\n                _3622 = _3594 >= 0.0;\n            }\n            else\n            {\n                _3622 = _3616;\n            }\n            bool _3628;\n            if (_3622)\n            {\n                _3628 = _3594 < 1.0;\n            }\n            else\n            {\n                _3628 = _3622;\n            }\n            if (_3628)\n            {\n                vec4 _3652 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3590, _3594) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3655 = _3652.w > 0.5;\n                bool _3671;\n                if (_3655)\n                {\n                    _3671 = abs(_3552 - _3652.x) <= (((0.00200000009499490261077880859375 * _3552) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3671 = _3655;\n                }\n                if (_3671)\n                {\n                    rt_hit = true;\n                    rt_vis = _3652.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3680 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _3680)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3698;\n        if (_3680)\n        {\n            _3698 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3698 = rt_vis;\n        }\n        return _3698;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _3716 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _3723 = texelFetch(fa_screen_tex_fa_shadow_smp, _3716, 0);\n    bool _3726 = _3723.w > 0.5;\n    bool _3736;\n    if (_3726)\n    {\n        _3736 = abs(d - _3723.x) <= tol;\n    }\n    else\n    {\n        _3736 = _3726;\n    }\n    if (_3736)\n    {\n        best = min(best, mod(floor(_3723.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3716;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2943 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2950;\n    if (!_2943)\n    {\n        _2950 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2950 = _2943;\n    }\n    if (_2950)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2963 = fa_light_texel(param);\n    float _2964 = _2963.x;\n    if (_2964 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2973 = int(_2964 + 0.5);\n    int param_1 = _2973;\n    vec4 _2977 = fa_light_texel(param_1);\n    int param_2 = _2973 + 1;\n    vec4 _2982 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2985 = _2977.y;\n    if (_2985 > 0.0)\n    {\n        float _3002 = 1.0 - smoothstep(0.75 * _2985, _2985, length(world - fa_shadows[27].xyz));\n        fade = _3002;\n        if (_3002 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2977.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3026 = (_2973 + 2) + (face * 6);\n    int param_4 = _3026;\n    int param_5 = _3026 + 1;\n    int param_6 = _3026 + 3;\n    vec4 _3040 = fa_light_texel(param_6);\n    int param_7 = _3026 + 4;\n    vec4 _3045 = fa_light_texel(param_7);\n    int param_8 = _3026 + 5;\n    vec4 _3050 = fa_light_texel(param_8);\n    float _3062 = _3050.x * max(dot(_3040, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3067 = clamp(dot(n, l), 0.0, 1.0);\n    float _3090 = clamp(dot(n, _3040.xyz), -1.0, 1.0);\n    float _3109 = min(sqrt(1.0 - (_3090 * _3090)) / max(abs(dot(n, world - lpos)) / max(dot(_3040, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3112 = _2982.y;\n    float _3114;\n    if (_3112 > 0.0)\n    {\n        _3114 = _3112;\n    }\n    else\n    {\n        _3114 = 1.5 * _3062;\n    }\n    vec4 _3134 = vec4(world + (n * (_3114 * sqrt(1.0 - (_3067 * _3067)))), 1.0);\n    float _3138 = dot(_3040, _3134);\n    float _3141 = _3050.y;\n    if (_3138 < _3141)\n    {\n        return 1.0;\n    }\n    vec2 _3156 = vec2(dot(fa_light_texel(param_4), _3134), dot(fa_light_texel(param_5), _3134)) / vec2(_3138);\n    float _3158 = _3156.x;\n    bool _3161 = _3158 < _3045.x;\n    bool _3170;\n    if (!_3161)\n    {\n        _3170 = _3158 > _3045.z;\n    }\n    else\n    {\n        _3170 = _3161;\n    }\n    bool _3179;\n    if (!_3170)\n    {\n        _3179 = _3156.y < _3045.y;\n    }\n    else\n    {\n        _3179 = _3170;\n    }\n    bool _3188;\n    if (!_3179)\n    {\n        _3188 = _3156.y > _3045.w;\n    }\n    else\n    {\n        _3188 = _3179;\n    }\n    if (_3188)\n    {\n        return 1.0;\n    }\n    float _3194 = _2982.x;\n    float _3196;\n    if (_3194 > 0.0)\n    {\n        _3196 = _3194;\n    }\n    else\n    {\n        _3196 = 1.5 * _3062;\n    }\n    vec2 param_9 = _3156;\n    vec4 param_10 = _3045;\n    float param_11 = _3138 - (_3196 * (1.0 + (0.5 * _3109)));\n    float param_12 = _3062;\n    float param_13 = 1.0;\n    float param_14 = _3050.z * 0.25;\n    float param_15 = (_3062 * min(_3109, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3141, _3050.z);\n    int param_17 = int(_2977.z + 0.5);\n    float param_18 = _2977.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4101 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4107;\n    if (_4101)\n    {\n        _4107 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4107 = _4101;\n    }\n    bool _4113;\n    if (_4107)\n    {\n        _4113 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4113 = _4107;\n    }\n    if (_4113)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4125 = fa_light_texel(param);\n        float _4126 = _4125.z;\n        if (_4126 > 0.5)\n        {\n            traced = true;\n            float _4139 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4144 = fa_rt_slope;\n            float _4145 = ((0.00200000009499490261077880859375 * _4139) + 0.00999999977648258209228515625) + _4144;\n            vec4 _4151 = vec4(world, 1.0);\n            float _4156 = dot(fa_mesh_fs_params[28], _4151);\n            if (_4156 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4173 = vec2(dot(fa_mesh_fs_params[26], _4151), dot(fa_mesh_fs_params[27], _4151)) / vec2(_4156);\n                float _4178 = (_4173.x * 0.5) + 0.5;\n                float _4182;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4182 = (_4173.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4182 = 0.5 - (_4173.y * 0.5);\n                }\n                bool _4198 = _4178 >= 0.0;\n                bool _4204;\n                if (_4198)\n                {\n                    _4204 = _4178 < 1.0;\n                }\n                else\n                {\n                    _4204 = _4198;\n                }\n                bool _4210;\n                if (_4204)\n                {\n                    _4210 = _4182 >= 0.0;\n                }\n                else\n                {\n                    _4210 = _4204;\n                }\n                bool _4216;\n                if (_4210)\n                {\n                    _4216 = _4182 < 1.0;\n                }\n                else\n                {\n                    _4216 = _4210;\n                }\n                if (_4216)\n                {\n                    ivec2 _4223 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4234 = clamp(ivec2(vec2(_4178, _4182) * fa_mesh_fs_params[24].zw), ivec2(0), _4223 - ivec2(1));\n                    float _4238;\n                    if (_4126 < 1.5)\n                    {\n                        _4238 = 1.0;\n                    }\n                    else\n                    {\n                        _4238 = (_4126 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4253 = texelFetch(fa_screen_tex_fa_shadow_smp, _4234, 0);\n                    bool _4256 = _4253.w > 0.5;\n                    bool _4266;\n                    if (_4256)\n                    {\n                        _4266 = abs(_4139 - _4253.x) <= _4145;\n                    }\n                    else\n                    {\n                        _4266 = _4256;\n                    }\n                    if (_4266)\n                    {\n                        best = mod(floor(_4253.z / _4238), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _4234;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4234 + ivec2(-1);\n                        ivec2 param_2 = _4223;\n                        float param_3 = _4139;\n                        float param_4 = _4145;\n                        float param_5 = _4238;\n                        float param_6 = best;\n                        float _4291 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4291;\n                        ivec2 param_7 = _4234 + ivec2(0, -1);\n                        ivec2 param_8 = _4223;\n                        float param_9 = _4139;\n                        float param_10 = _4145;\n                        float param_11 = _4238;\n                        float param_12 = _4291;\n                        float _4305 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4305;\n                        ivec2 param_13 = _4234 + ivec2(1, -1);\n                        ivec2 param_14 = _4223;\n                        float param_15 = _4139;\n                        float param_16 = _4145;\n                        float param_17 = _4238;\n                        float param_18 = _4305;\n                        float _4319 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4319;\n                        ivec2 param_19 = _4234 + ivec2(-1, 0);\n                        ivec2 param_20 = _4223;\n                        float param_21 = _4139;\n                        float param_22 = _4145;\n                        float param_23 = _4238;\n                        float param_24 = _4319;\n                        float _4333 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4333;\n                        ivec2 param_25 = _4234 + ivec2(1, 0);\n                        ivec2 param_26 = _4223;\n                        float param_27 = _4139;\n                        float param_28 = _4145;\n                        float param_29 = _4238;\n                        float param_30 = _4333;\n                        float _4347 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4347;\n                        ivec2 param_31 = _4234 + ivec2(-1, 1);\n                        ivec2 param_32 = _4223;\n                        float param_33 = _4139;\n                        float param_34 = _4145;\n                        float param_35 = _4238;\n                        float param_36 = _4347;\n                        float _4361 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4361;\n                        ivec2 param_37 = _4234 + ivec2(0, 1);\n                        ivec2 param_38 = _4223;\n                        float param_39 = _4139;\n                        float param_40 = _4145;\n                        float param_41 = _4238;\n                        float param_42 = _4361;\n                        float _4375 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4375;\n                        ivec2 param_43 = _4234 + ivec2(1);\n                        ivec2 param_44 = _4223;\n                        float param_45 = _4139;\n                        float param_46 = _4145;\n                        float param_47 = _4238;\n                        float param_48 = _4375;\n                        float _4389 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4389;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4392 = !traced;\n    bool _4399;\n    if (!_4392)\n    {\n        _4399 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4399 = _4392;\n    }\n    if (_4399)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6550 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6557;\n    if (!_6550)\n    {\n        _6557 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6557 = _6550;\n    }\n    if (_6557)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6570 = fa_light_texel(param);\n    float _6571 = _6570.y;\n    float len = _6571;\n    if (_6571 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6581 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6589;\n    if (_6581)\n    {\n        _6589 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6589 = _6581;\n    }\n    vec4 _6590;\n    if (_6589)\n    {\n        _6590 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6590 = fa_mesh_fs_params[0];\n    }\n    float _6601 = length(world - _6590.xyz);\n    float _6610 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6601);\n    if (_6610 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6616 = len;\n    float _6619 = min(_6616, 0.89999997615814208984375 * dist);\n    len = _6619;\n    float _6624 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6601);\n    float _6629 = _6624 + (0.5 * _6619);\n    vec3 _6635 = world + (gn * _6624);\n    float _6637 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6698;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6652 = (float(k) + _6637) * 0.083333335816860198974609375;\n        vec3 _6660 = _6635 + (l * (_6652 * len));\n        vec4 _6666 = vec4(_6660, 1.0);\n        float _6671 = dot(fa_mesh_fs_params[28], _6666);\n        if (_6671 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6689 = vec2(dot(fa_mesh_fs_params[26], _6666), dot(fa_mesh_fs_params[27], _6666)) / vec2(_6671);\n        float _6693 = _6689.x * 0.5;\n        float _6694 = _6693 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6698 = (_6689.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6698 = 0.5 - (_6689.y * 0.5);\n        }\n        bool _6714 = _6694 < 0.0;\n        bool _6721;\n        if (!_6714)\n        {\n            _6721 = _6694 >= 1.0;\n        }\n        else\n        {\n            _6721 = _6714;\n        }\n        bool _6728;\n        if (!_6721)\n        {\n            _6728 = _6698 < 0.0;\n        }\n        else\n        {\n            _6728 = _6721;\n        }\n        bool _6735;\n        if (!_6728)\n        {\n            _6735 = _6698 >= 1.0;\n        }\n        else\n        {\n            _6735 = _6728;\n        }\n        if (_6735)\n        {\n            break;\n        }\n        vec4 _6759 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6694, _6698) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6759.w < 0.5)\n        {\n            continue;\n        }\n        float _6777 = (dot(fa_mesh_fs_params[29].xyz, _6660) + fa_mesh_fs_params[29].w) - _6759.x;\n        if ((_6777 > _6624) && (_6777 < _6629))\n        {\n            occ = max(occ, (1.0 - (_6652 * _6652)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6694, 0.5 - _6693), min(_6698, 1.0 - _6698))));\n        }\n    }\n    return 1.0 - (occ * _6610);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7458 = fa_baked_keep(param);\n    if (_7458 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7484 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11982 = _7484.color;\n    float _11983 = _7484.attenuation;\n    float _11984 = _7484.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7487 = _7484.type == 0;\n    if (_7487 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7484.direction;\n        float _7498 = fa_shadow_factor(param_5, param_6);\n        _11984 = _7498;\n        _11982 = (_11982 * _7498) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7511 = _7484.type != 0;\n        bool _7517;\n        if (_7511)\n        {\n            _7517 = _11983 > 0.0;\n        }\n        else\n        {\n            _7517 = _7511;\n        }\n        if (_7517)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7484.direction;\n            float _7536 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11984 = _7536;\n            _11982 = (_11982 * _7536) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7551 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7557;\n    if (_7551)\n    {\n        _7557 = _11983 > 0.0;\n    }\n    else\n    {\n        _7557 = _7551;\n    }\n    if (_7557)\n    {\n        float _7564;\n        if (_7487)\n        {\n            _7564 = 1000000000.0;\n        }\n        else\n        {\n            _7564 = _7484._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7484.direction;\n        float param_18 = _7564;\n        float _7582 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11984 *= _7582;\n        _11982 *= _7582;\n    }\n    float _7595 = _11983;\n    float _7596 = _7595 * _7458;\n    _11983 = _7596;\n    vec3 _7600 = _11982;\n    vec3 _7601 = _7600 * _7458;\n    _11982 = _7601;\n    return LightSample(_7484.direction, _7601, _7596, _11984, _7484._distance, _7484.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7672 = v - (n * dot(v, n));\n    vec3 t = _7672;\n    float _7676 = dot(_7672, _7672);\n    float l2 = _7676;\n    if (_7676 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7686;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7686 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7686 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7686;\n        l2 = dot(_7686, _7686);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _8073;\n    if ((j == 0) || (j == 7))\n    {\n        _8073 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8083;\n        if ((j == 3) || (j == 4))\n        {\n            _8083 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8083 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8073 = _8083;\n    }\n    float _8104;\n    if ((j == 1) || (j == 2))\n    {\n        _8104 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8113;\n        if ((j == 5) || (j == 6))\n        {\n            _8113 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8113 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8104 = _8113;\n    }\n    return (pc + (ex * _8073)) + (ey * _8104);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7721 = dot(a, a);\n    float _7725 = dot(b, b);\n    if ((_7721 < 1.0000000195414813782625560981111e-24) || (_7725 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7739 = a * inversesqrt(_7721);\n    vec3 _7744 = b * inversesqrt(_7725);\n    float _7748 = dot(_7739, _7744);\n    float _7751 = abs(_7748);\n    float g = (((((((((((0.0416471660137176513671875 * _7751) - 0.1924748718738555908203125) * _7751) + 0.4179156124591827392578125) * _7751) - 0.616057217121124267578125) * _7751) + 0.777722418308258056640625) * _7751) - 0.999542415142059326171875) * _7751) + 1.570791721343994140625;\n    if (_7748 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7748 * _7748), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7739, _7744) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7808 = a.z > 0.0;\n    bool _7812 = b.z > 0.0;\n    if (_7808 && _7812)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7808 != _7812)\n        {\n            vec3 _7847 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7847.z = 0.0;\n            if (_7808)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7847;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7847;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7847;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7847;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7896 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7922 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7948 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7974 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7896;\n    vec3 param_1 = _7922;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7922;\n    vec3 param_7 = _7948;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7948;\n    vec3 param_13 = _7974;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7974;\n    vec3 param_19 = _7896;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _8142 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _8160;\n    for (int k = 0; k < (2 * _8142); k++)\n    {\n        bool _8157 = k >= _8142;\n        if (_8157)\n        {\n            _8160 = k - _8142;\n        }\n        else\n        {\n            _8160 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_8142 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8206 = 2 * _8160;\n            int param_4 = _8206 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8206 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8206 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _8243 = bvec4(_8157);\n        vec4 param_16 = vec4(_8243.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _8243.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _8243.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _8243.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _8254 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8157)\n        {\n            vec2 _12261 = sum;\n            _12261.y = _12261.y + _8254;\n            sum = _12261;\n        }\n        else\n        {\n            vec2 _12264 = sum;\n            _12264.x = _12264.x + _8254;\n            sum = _12264;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8278 = fa_light_base(param);\n    int param_1 = _8278;\n    int param_2 = _8278 + 1;\n    int param_3 = _8278 + 2;\n    int param_4 = _8278 + 4;\n    vec4 _8300 = fa_light_texel(param_4);\n    int param_5 = _8278 + 5;\n    vec4 _8305 = fa_light_texel(param_5);\n    int param_6 = _8278 + 6;\n    vec4 _8310 = fa_light_texel(param_6);\n    float _8311 = _8310.w;\n    vec3 _8316 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8318 = _8311 < 1.5;\n    bool _8325;\n    if (_8318)\n    {\n        _8325 = dot(normalize(fa_light_texel(param_3).xyz), _8316) >= 0.0;\n    }\n    else\n    {\n        _8325 = _8318;\n    }\n    if (_8325)\n    {\n        return vec3(0.0);\n    }\n    bool _8334 = (_8311 > 0.5) && _8318;\n    float _8338 = _8334 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8341 = _8300.xyz;\n    float _8343 = _8300.w;\n    vec3 _8349 = _8305.xyz;\n    float _8351 = _8305.w;\n    vec3 up = _8349 * (_8351 * _8338);\n    float _8357;\n    if (_8334)\n    {\n        _8357 = (3.1415927410125732421875 * _8343) * _8343;\n    }\n    else\n    {\n        _8357 = (4.0 * _8343) * _8351;\n    }\n    if (_8311 > 1.5)\n    {\n        vec3 _8383 = cross(_8341, -_8316);\n        vec3 perp = _8383;\n        float _8387 = dot(_8383, _8383);\n        vec3 _8390;\n        if (_8387 > 1.0000000133514319600180897396058e-10)\n        {\n            _8390 = perp * inversesqrt(_8387);\n        }\n        else\n        {\n            _8390 = _8349;\n        }\n        perp = _8390;\n        up = _8390 * _8351;\n    }\n    float _8411 = max(_8357, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8421 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8421;\n    vec3 param_10 = n;\n    vec3 param_11 = _8316;\n    vec3 param_12 = _8421;\n    vec3 param_13 = n;\n    vec3 param_14 = _8341 * (_8343 * _8338);\n    vec3 param_15 = _8421;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8452 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8452;\n    vec2 param_21 = _8452 + vec2(64.0, 0.0);\n    vec4 _8462 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8311;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8474 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8474.x) + (((f0 * _8462.x) + ((vec3(f90) - f0) * _8462.y)) * _8474.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_8316, _8316)) + _8411) / _8411) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6161 = 1.0 / alpha;\n    return ((2.0 + _6161) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6161)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _6196 = max(dot(L.nc, l), 0.0);\n    float _6202 = max(dot(L.nc, h), 0.0);\n    float _6211 = ((_6202 * _6202) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6211) * _6211)) * (0.5 / max(mix((2.0 * _6196) * L.coat_ndv, _6196 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6196)) * _6196;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8511;\n    if (L.sheen_on)\n    {\n        _8511 = L.sheen_scale;\n    }\n    else\n    {\n        _8511 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8511);\n    vec3 _8524 = normalize(l + v);\n    int param = li;\n    vec3 _8535 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8544 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8524), 0.0);\n        float param_3 = _8544;\n        float param_4 = ndv;\n        result += ((L.sheen * _8535) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8544)) * _8544) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8524;\n        float param_8 = max(dot(v, _8524), 0.0);\n        result += (_8535 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6064 = tdh / at;\n    float _6068 = bdh / ab;\n    float _6080 = ((_6064 * _6064) + (_6068 * _6068)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6080) * _6080);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _6264 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6268 = max(_6264 * 0.25, 1.0);\n    float _6290 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6294 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6290) * pow(sqrt(max(1.0 - (_6290 * _6290), 0.0)), _6264)) * (_6264 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6294) * pow(sqrt(max(1.0 - (_6294 * _6294), 0.0)), _6268)) * (_6268 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6341 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6354 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6420 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6420) * _6420);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6354 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6341);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6354;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6354 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6341, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6341));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _3758 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _3765 = texelFetch(fa_screen_tex_fa_shadow_smp, _3758, 0);\n    float _3771 = abs(d - _3765.x);\n    if ((_3765.w > 0.5) && (_3771 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _3771;\n        fa_rt_many_px = _3758;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _3788 = vec4(world, 1.0);\n    vec2 _3807 = vec2(dot(fa_mesh_fs_params[26], _3788), dot(fa_mesh_fs_params[27], _3788)) / vec2(max(dot(fa_mesh_fs_params[28], _3788), 9.9999997473787516355514526367188e-05));\n    float _3816;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _3816 = (_3807.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _3816 = 0.5 - (_3807.y * 0.5);\n    }\n    ivec2 _3834 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _3845 = clamp(ivec2(vec2((_3807.x * 0.5) + 0.5, _3816) * fa_mesh_fs_params[24].zw), ivec2(0), _3834 - ivec2(1));\n    float _3854 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _3845;\n    ivec2 param_1 = _3834;\n    float param_2 = _3854;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _3854)))\n    {\n        ivec2 param_3 = _3845 + ivec2(-1, 0);\n        ivec2 param_4 = _3834;\n        float param_5 = _3854;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _3845 + ivec2(1, 0);\n        ivec2 param_7 = _3834;\n        float param_8 = _3854;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _3845 + ivec2(0, -1);\n        ivec2 param_10 = _3834;\n        float param_11 = _3854;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _3845 + ivec2(0, 1);\n        ivec2 param_13 = _3834;\n        float param_14 = _3854;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _3845 + ivec2(-1);\n        ivec2 param_16 = _3834;\n        float param_17 = _3854;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _3845 + ivec2(1, -1);\n        ivec2 param_19 = _3834;\n        float param_20 = _3854;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _3845 + ivec2(-1, 1);\n        ivec2 param_22 = _3834;\n        float param_23 = _3854;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _3845 + ivec2(1);\n        ivec2 param_25 = _3834;\n        float param_26 = _3854;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _3845 + ivec2(-2, 0);\n        ivec2 param_28 = _3834;\n        float param_29 = _3854;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _3845 + ivec2(2, 0);\n        ivec2 param_31 = _3834;\n        float param_32 = _3854;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _3845 + ivec2(0, -2);\n        ivec2 param_34 = _3834;\n        float param_35 = _3854;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _3845 + ivec2(0, 2);\n        ivec2 param_37 = _3834;\n        float param_38 = _3854;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _3845 + ivec2(-2);\n        ivec2 param_40 = _3834;\n        float param_41 = _3854;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _3845 + ivec2(2, -2);\n        ivec2 param_43 = _3834;\n        float param_44 = _3854;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _3845 + ivec2(-2, 2);\n        ivec2 param_46 = _3834;\n        float param_47 = _3854;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _3845 + ivec2(2);\n        ivec2 param_49 = _3834;\n        float param_50 = _3854;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _3845 + ivec2(-3, 0);\n        ivec2 param_52 = _3834;\n        float param_53 = _3854;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _3845 + ivec2(3, 0);\n        ivec2 param_55 = _3834;\n        float param_56 = _3854;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _3845 + ivec2(0, -3);\n        ivec2 param_58 = _3834;\n        float param_59 = _3854;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _3845 + ivec2(0, 3);\n        ivec2 param_61 = _3834;\n        float param_62 = _3854;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _4069 = _3834.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _4069, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_4069, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5327 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5330 = _5327.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5330 * _5330, exp2((-9.27999973297119140625) * ndv)) * _5330) + _5327.y)) + _5327.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4758 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4765 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4772 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4778 = dot(bx.xyz, d);\n    float _4782 = dot(by.xyz, d);\n    float _4786 = dot(bz.xyz, d);\n    float _4792;\n    if (_4778 > 9.9999999747524270787835121154785e-07)\n    {\n        _4792 = (1.0 - _4758) / _4778;\n    }\n    else\n    {\n        float _4806;\n        if (_4778 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4806 = ((-1.0) - _4758) / _4778;\n        }\n        else\n        {\n            _4806 = 1000000015047466219876688855040.0;\n        }\n        _4792 = _4806;\n    }\n    float tx = _4792;\n    float _4823;\n    if (_4782 > 9.9999999747524270787835121154785e-07)\n    {\n        _4823 = (1.0 - _4765) / _4782;\n    }\n    else\n    {\n        float _4836;\n        if (_4782 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4836 = ((-1.0) - _4765) / _4782;\n        }\n        else\n        {\n            _4836 = 1000000015047466219876688855040.0;\n        }\n        _4823 = _4836;\n    }\n    float ty = _4823;\n    float _4852;\n    if (_4786 > 9.9999999747524270787835121154785e-07)\n    {\n        _4852 = (1.0 - _4772) / _4786;\n    }\n    else\n    {\n        float _4865;\n        if (_4786 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4865 = ((-1.0) - _4772) / _4786;\n        }\n        else\n        {\n            _4865 = 1000000015047466219876688855040.0;\n        }\n        _4852 = _4865;\n    }\n    float _4877 = tx;\n    float _4880 = (_4877 > 0.0) ? _4877 : 1000000015047466219876688855040.0;\n    tx = _4880;\n    float _4881 = ty;\n    float _4884 = (_4881 > 0.0) ? _4881 : 1000000015047466219876688855040.0;\n    ty = _4884;\n    float _4894 = min(_4880, min(_4884, (_4852 > 0.0) ? _4852 : 1000000015047466219876688855040.0));\n    if (_4894 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4910 = (fa_world_pos + (d * _4894)) - posw.xyz;\n    vec3 _4915;\n    if (dot(_4910, _4910) > 1.0000000133514319600180897396058e-10)\n    {\n        _4915 = normalize(_4910);\n    }\n    else\n    {\n        _4915 = d;\n    }\n    return _4915;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4590;\n    if (lv == 0)\n    {\n        _4590 = 0.0;\n    }\n    else\n    {\n        _4590 = res + 2.0;\n    }\n    float _4600;\n    if (lv == 0)\n    {\n        _4600 = 0.0;\n    }\n    else\n    {\n        _4600 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4590, _4600)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4646;\n    if (res > 64.5)\n    {\n        _4646 = 5.0;\n    }\n    else\n    {\n        _4646 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4661 = clamp(rough, 0.0, 1.0) * (_4646 - 1.0);\n    int _4668 = int(min(floor(_4661), _4646 - 2.0));\n    float _4673 = _4661 - float(_4668);\n    vec3 param = d;\n    vec2 _4677 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4668;\n    vec2 param_4 = _4677;\n    vec3 _4687 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4673 < 0.00200000009499490261077880859375)\n    {\n        return _4687;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4668 + 1;\n    vec2 param_8 = _4677;\n    return mix(_4687, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4673));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4941 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4945 = _4941 > 0.0005000000237487256526947021484375;\n    bool _4952;\n    if (_4945)\n    {\n        _4952 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4952 = _4945;\n    }\n    if (_4952)\n    {\n        float _4958 = rough * rough;\n        float _4989 = 0.60000002384185791015625 * _4958;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4958)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4989, 0.0500000007450580596923828125 + _4989, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4958 * 0.60000002384185791015625)) * _4941;\n    }\n    vec4 _5053;\n    vec4 _5074;\n    vec4 _5088;\n    vec4 _5102;\n    vec4 _5116;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4941;\n        bool _5043;\n        if (_4945)\n        {\n            _5043 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5043 = _4945;\n        }\n        bool run = _5043;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5053 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5053 = fa_mesh_fs_params[47];\n            }\n            origin = _5053.xy;\n            res = _5053.z;\n            wgt = _5053.w;\n            run = _5053.w > 0.0;\n            if (t == 1)\n            {\n                _5074 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5074 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5088 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5088 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5102 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5102 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5116 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5116 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5074;\n                vec4 param_2 = _5088;\n                vec4 param_3 = _5102;\n                vec4 param_4 = _5116;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5884 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5884, _5884) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5884), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5912;\n            if (L.aniso >= 0.0)\n            {\n                _5912 = L.b;\n            }\n            else\n            {\n                _5912 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5912, v), _5912), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5943 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5943.x) + (vec3(L.f90) * _5943.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6013 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6013.x) + _6013.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec4 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0);\n}\n\nvec4 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6880 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6884 = fa_xm_origin(param_1);\n    vec2 _6890 = (uv * _6880) - vec2(0.5);\n    vec2 _6893 = fract(_6890);\n    vec2 _6896 = floor(_6890);\n    vec2 param_2 = _6880;\n    vec2 param_3 = _6884;\n    vec2 param_4 = _6896;\n    vec2 param_5 = _6880;\n    vec2 param_6 = _6884;\n    vec2 param_7 = _6896 + vec2(1.0, 0.0);\n    vec2 param_8 = _6880;\n    vec2 param_9 = _6884;\n    vec2 param_10 = _6896 + vec2(0.0, 1.0);\n    vec2 param_11 = _6880;\n    vec2 param_12 = _6884;\n    vec2 param_13 = _6896 + vec2(1.0);\n    vec4 _6938 = vec4(_6893.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6938), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6938), vec4(_6893.y));\n}\n\nvec4 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6957 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6961 = clamp(lod, 0.0, _6957);\n    int _6965 = int(floor(_6961));\n    int param = _6965;\n    vec2 param_1 = uv;\n    vec4 c = fa_xm_level(param, param_1);\n    float _6975 = float(_6965);\n    float _6976 = _6961 - _6975;\n    bool _6978 = _6976 > 0.001000000047497451305389404296875;\n    bool _6985;\n    if (_6978)\n    {\n        _6985 = _6975 < _6957;\n    }\n    else\n    {\n        _6985 = _6978;\n    }\n    if (_6985)\n    {\n        int param_2 = _6965 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec4(_6976));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7011 = fa_env_brdf(param, param_1);\n    vec3 _7035 = ((vec3(1.0) - clamp((f0 * _7011.x) + (vec3(f90) * _7011.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _7035;\n    float _7041 = max(s.thickness, 0.0);\n    bool _7046 = _7041 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7046)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _7041);\n    }\n    bool _7071 = fa_mesh_fs_params[30].w > 1.5;\n    bool _7077;\n    if (_7071)\n    {\n        _7077 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _7077 = _7071;\n    }\n    bool _7084;\n    if (!_7077)\n    {\n        _7084 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _7084 = _7077;\n    }\n    if (_7084)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _7099 = vec4(fa_world_pos, 1.0);\n    float _7104 = dot(fa_mesh_fs_params[28], _7099);\n    vec2 uv0 = vec2(0.5);\n    if (_7104 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _7122 = vec2(dot(fa_mesh_fs_params[26], _7099), dot(fa_mesh_fs_params[27], _7099)) / vec2(_7104);\n        float _7130;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7130 = (_7122.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7130 = 0.5 - (_7122.y * 0.5);\n        }\n        uv0 = vec2((_7122.x * 0.5) + 0.5, _7130);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _7151 = fa_xm_size(param_2);\n        vec2 _7159 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _7151);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_7159), 0).w > 0.5)\n        {\n            int _7179 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7201 = abs(dx) > _7179;\n                    bool _7209;\n                    if (!_7201)\n                    {\n                        _7209 = abs(dy) > _7179;\n                    }\n                    else\n                    {\n                        _7209 = _7201;\n                    }\n                    if (_7209)\n                    {\n                        continue;\n                    }\n                    vec4 _7230 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_7159 + vec2(float(dx), float(dy)), vec2(0.0), _7151 - vec2(1.0))), 0);\n                    if (_7230.w > 0.5)\n                    {\n                        acc += _7230.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7035 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_7046)\n    {\n        vec4 _7278 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _7041), 1.0);\n        float _7283 = dot(fa_mesh_fs_params[28], _7278);\n        uv = vec2(0.5);\n        if (_7283 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _7300 = vec2(dot(fa_mesh_fs_params[26], _7278), dot(fa_mesh_fs_params[27], _7278)) / vec2(_7283);\n            float _7308;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _7308 = (_7300.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7308 = 0.5 - (_7300.y * 0.5);\n            }\n            uv = vec2((_7300.x * 0.5) + 0.5, _7308);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    vec4 _7342 = fa_xm_sample(param_3, param_4);\n    bool _7346 = fa_mesh_fs_params[30].w > 1.10000002384185791015625;\n    bool _7352;\n    if (_7346)\n    {\n        _7352 = fa_mesh_fs_params[30].w < 1.5;\n    }\n    else\n    {\n        _7352 = _7346;\n    }\n    if (_7352)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)) * (1.0 - clamp(_7342.w, 0.0, 1.0)), 0.0, 0.980000019073486328125);\n    }\n    return through * _7342.xyz;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3450 = int(fa_shadows[25].x + 0.5);\n    float _3460 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3465 = _3450 > 0;\n    bool _3474;\n    if (_3465)\n    {\n        int param = _3450 - 1;\n        _3474 = _3460 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3474 = _3465;\n    }\n    if (_3474)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3480 = _3450 > 1;\n        bool _3487;\n        if (_3480)\n        {\n            _3487 = _3460 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3487 = _3480;\n        }\n        if (_3487)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3493 = _3450 > 2;\n        bool _3500;\n        if (_3493)\n        {\n            _3500 = _3460 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3500 = _3493;\n        }\n        if (_3500)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3506 = _3450 > 3;\n        bool _3513;\n        if (_3506)\n        {\n            _3513 = _3460 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3513 = _3506;\n        }\n        if (_3513)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8680 = ivec2(frag) & ivec2(3);\n    int _8683 = _8680.x;\n    int _8686 = _8680.y;\n    int _8687 = _8686 & 1;\n    int _8700 = _8686 >> 1;\n    return (float((4 * ((2 * ((_8683 & 1) ^ _8687)) + _8687)) + ((2 * ((_8683 >> 1) ^ _8700)) + _8700)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8723 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8723)\n    {\n        vec3 param = c;\n        vec3 _8728 = fa_linear_to_srgb(param);\n        c = _8728;\n    }\n    float _8733 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8738;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8748;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8748 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8748 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8748, 0.0);\n        _8738 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8738 = 0.5;\n    }\n    c = floor((c * _8733) + vec3(_8738)) / vec3(_8733);\n    if (_8723)\n    {\n        vec3 param_2 = c;\n        vec3 _8778 = fa_srgb_to_linear(param_2);\n        c = _8778;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11503 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11503 = -_11503;\n    }\n    vec2 param = fa_uv;\n    vec2 _10594 = fa_retro_uv(param);\n    bool _10601 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10609;\n    if (_10601)\n    {\n        _10609 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10609 = _10601;\n    }\n    vec4 _10610;\n    if (_10609)\n    {\n        _10610 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10610 = fa_mesh_fs_params[0];\n    }\n    vec3 _10622 = normalize(_10610.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11503, fa_world_tangent, _10594, fa_vertex_color, _10622, gl_FrontFacing);\n    Surface _10630 = fa_standard_surface(param_2);\n    vec3 _11534 = _10630.albedo;\n    float _11535 = _10630.alpha;\n    vec3 _11536 = _10630.normal;\n    float _11537 = _10630.metallic;\n    float _11538 = _10630.roughness;\n    float _11539 = _10630.occlusion;\n    vec3 _11540 = _10630.emission;\n    float _11541 = _10630.clearcoat;\n    float _11542 = _10630.clearcoat_roughness;\n    vec3 _11543 = _10630.sheen_color;\n    float _11544 = _10630.sheen_roughness;\n    float _11545 = _10630.anisotropy;\n    float _11546 = _10630.anisotropy_rotation;\n    float _11547 = _10630.specular;\n    float _11548 = _10630.ior;\n    vec3 _11549 = _10630.specular_color;\n    float _11550 = _10630.transmission;\n    float _11551 = _10630.thickness;\n    vec3 _11552 = _10630.attenuation_color;\n    float _11553 = _10630.attenuation_distance;\n    float _11554 = _10630.hair;\n    float _11555 = _10630.hair_shift;\n    float _11556 = _10630.hair_secondary_shift;\n    vec3 _11557 = _10630.hair_secondary_color;\n    float _11558 = _10630.hair_wrap;\n    vec2 _11559 = _10630.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11503, fa_world_tangent, _10594, fa_vertex_color, _10622, gl_FrontFacing);\n    Surface param_4 = _10630;\n    surface(param_3, param_4);\n    _11534 = param_4.albedo;\n    _11535 = param_4.alpha;\n    _11536 = param_4.normal;\n    _11537 = param_4.metallic;\n    _11538 = param_4.roughness;\n    _11539 = param_4.occlusion;\n    _11540 = param_4.emission;\n    _11541 = param_4.clearcoat;\n    _11542 = param_4.clearcoat_roughness;\n    _11543 = param_4.sheen_color;\n    _11544 = param_4.sheen_roughness;\n    _11545 = param_4.anisotropy;\n    _11546 = param_4.anisotropy_rotation;\n    _11547 = param_4.specular;\n    _11548 = param_4.ior;\n    _11549 = param_4.specular_color;\n    _11550 = param_4.transmission;\n    _11551 = param_4.thickness;\n    _11552 = param_4.attenuation_color;\n    _11553 = param_4.attenuation_distance;\n    _11554 = param_4.hair;\n    _11555 = param_4.hair_shift;\n    _11556 = param_4.hair_secondary_shift;\n    _11557 = param_4.hair_secondary_color;\n    _11558 = param_4.hair_wrap;\n    _11559 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11503;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11534 = param_7;\n    _11536 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11534, _11535, _11536, _11537, _11538, _11539, _11540, _11541, _11542, _11543, _11544, _11545, _11546, _11547, _11548, _11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559);\n        vec3 param_10 = _11503;\n        fa_apply_weather(param_9, param_10);\n        _11534 = param_9.albedo;\n        _11535 = param_9.alpha;\n        _11536 = param_9.normal;\n        _11537 = param_9.metallic;\n        _11538 = param_9.roughness;\n        _11539 = param_9.occlusion;\n        _11540 = param_9.emission;\n        _11541 = param_9.clearcoat;\n        _11542 = param_9.clearcoat_roughness;\n        _11543 = param_9.sheen_color;\n        _11544 = param_9.sheen_roughness;\n        _11545 = param_9.anisotropy;\n        _11546 = param_9.anisotropy_rotation;\n        _11547 = param_9.specular;\n        _11548 = param_9.ior;\n        _11549 = param_9.specular_color;\n        _11550 = param_9.transmission;\n        _11551 = param_9.thickness;\n        _11552 = param_9.attenuation_color;\n        _11553 = param_9.attenuation_distance;\n        _11554 = param_9.hair;\n        _11555 = param_9.hair_shift;\n        _11556 = param_9.hair_secondary_shift;\n        _11557 = param_9.hair_secondary_color;\n        _11558 = param_9.hair_wrap;\n        _11559 = param_9.hair_flow;\n    }\n    float param_11 = _11535;\n    float _10669 = fa_alpha_clip(param_11);\n    _11535 = _10669;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11534;\n    }\n    else\n    {\n        vec3 _10688 = normalize(_11536);\n        float _10695 = clamp(_11537, 0.0, 1.0);\n        float _10699 = clamp(_11538, 0.0500000007450580596923828125, 1.0);\n        float _10703 = _10699 * _10699;\n        float _10707 = _10703 * _10703;\n        float _10712 = max(dot(_10688, _10622), 9.9999997473787516355514526367188e-05);\n        float _10718 = 1.0 - _10695;\n        float _10719 = clamp(_11550, 0.0, 1.0) * _10718;\n        vec3 _10728 = (_11534 * _10718) * (1.0 - _10719);\n        vec3 _10735 = mix(vec3(0.039999999105930328369140625), _11534, vec3(_10695));\n        vec3 f0 = _10735;\n        SurfaceInput param_12 = SurfaceInput(fa_world_pos, _11503, fa_world_tangent, _10594, fa_vertex_color, _10622, gl_FrontFacing);\n        Surface param_13 = Surface(_11534, _11535, _11536, _11537, _11538, _11539, _11540, _11541, _11542, _11543, _11544, _11545, _11546, _11547, _11548, _11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559);\n        vec3 param_14 = _10688;\n        vec3 param_15 = _10622;\n        float param_16 = _10695;\n        float param_17 = _10699;\n        vec3 param_18 = _10735;\n        FaLayers _10751 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        vec3 param_19 = _10688;\n        vec3 lit = (fa_indirect_diffuse(param_19) * _10728) * _11539;\n        if (_10751.on)\n        {\n            lit *= _10751.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].y > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float _10884;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_20 = ln;\n            int _10792 = fa_cl_light(param_20);\n            int param_21 = _10792;\n            if (fa_baked_keep(param_21) <= 0.0)\n            {\n                continue;\n            }\n            bool _10806 = (fa_mesh_fs_params[53].y > 0.5) && (ln >= fa_cl_ndir);\n            bool _10813;\n            if (_10806)\n            {\n                int param_22 = _10792;\n                _10813 = !fa_light_baked(param_22);\n            }\n            else\n            {\n                _10813 = _10806;\n            }\n            if (_10813)\n            {\n                continue;\n            }\n            vec3 sgn = _11503;\n            bool _10822 = fa_mesh_fs_params[58].x > 0.0;\n            bool _10829;\n            if (_10822)\n            {\n                int param_23 = _10792;\n                _10829 = fa_light_type(param_23) < 2.5;\n            }\n            else\n            {\n                _10829 = _10822;\n            }\n            if (_10829)\n            {\n                int param_24 = _10792;\n                vec3 param_25 = fa_world_pos;\n                vec3 param_26 = _11503;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            int param_27 = _10792;\n            vec3 param_28 = fa_world_pos;\n            vec3 param_29 = sgn;\n            LightSample _10848 = fa_light_shadowed(param_27, param_28, param_29);\n            float _10855 = dot(_10688, _10848.direction);\n            float _10856 = max(_10855, 0.0);\n            float _10862 = _10848.attenuation * _10848.shadow;\n            vec3 _10867 = normalize(_10848.direction + _10622);\n            float _10872 = max(dot(_10688, _10867), 0.0);\n            float _10877 = max(dot(_10622, _10867), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10751.on)\n                {\n                    _10884 = _10751.f90;\n                }\n                else\n                {\n                    _10884 = 1.0;\n                }\n                int param_30 = _10792;\n                vec3 param_31 = fa_world_pos;\n                vec3 param_32 = _10688;\n                vec3 param_33 = _10622;\n                vec3 param_34 = _10728;\n                vec3 param_35 = f0;\n                float param_36 = _10884;\n                float param_37 = _10699;\n                float param_38 = _10712;\n                float param_39 = _10862;\n                vec3 area = fa_area_shade(param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                if (_10751.on)\n                {\n                    FaLayers param_40 = _10751;\n                    vec3 param_41 = area;\n                    int param_42 = _10792;\n                    vec3 param_43 = _10688;\n                    vec3 param_44 = _10622;\n                    vec3 param_45 = _10848.direction;\n                    float param_46 = _10712;\n                    float param_47 = _10862;\n                    area = fa_area_layers(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10751.on)\n                {\n                    FaLayers param_48 = _10751;\n                    vec3 param_49 = _10728;\n                    vec3 param_50 = f0;\n                    vec3 param_51 = _10688;\n                    vec3 param_52 = _10622;\n                    vec3 param_53 = _10848.direction;\n                    vec3 param_54 = _10867;\n                    float param_55 = _10856;\n                    float param_56 = _10712;\n                    float param_57 = _10872;\n                    float param_58 = _10877;\n                    float param_59 = _10703;\n                    float param_60 = _10707;\n                    int param_61 = _10792;\n                    lit += (fa_layers_light(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60) * ((fa_light_rgb(param_61) * fa_light_tint) * _10862));\n                }\n                else\n                {\n                    float _10988 = ((_10872 * _10872) * (_10707 - 1.0)) + 1.0;\n                    int param_62 = _10792;\n                    lit += (((_10728 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10877, 5.0))) * (((_10707 / ((3.1415927410125732421875 * _10988) * _10988)) * (0.5 / max(mix((2.0 * _10856) * _10712, _10856 + _10712, _10703), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10856))) * (fa_light_rgb(param_62) * fa_light_tint)) * (_10856 * _10862));\n                }\n            }\n            if (_10822 && (!fa_light_is_area))\n            {\n                float _11056 = clamp(-_10855, 0.0, 1.0);\n                if (_11056 > 0.0)\n                {\n                    int param_63 = _10792;\n                    lit += (((_10728 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_63) * fa_light_tint)) * (((_10862 * _11056) * pow(clamp(dot(_10622, -_10848.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].y > 0.5)\n        {\n            vec3 param_64 = fa_world_pos;\n            vec3 param_65 = _10728;\n            vec3 param_66 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _11108 = fa_rt_many(param_64, param_65, param_66);\n            lit += _11108;\n        }\n        FaLayers param_67 = _10751;\n        vec3 param_68 = _10688;\n        vec3 param_69 = _10622;\n        vec3 param_70 = f0;\n        float param_71 = _10699;\n        float param_72 = _11539;\n        lit += fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72);\n        if (_10719 > 0.0)\n        {\n            float _11133;\n            if (_10751.on)\n            {\n                _11133 = _10751.f90;\n            }\n            else\n            {\n                _11133 = 1.0;\n            }\n            float _11141;\n            if (_10751.on)\n            {\n                _11141 = _10751.base_scale;\n            }\n            else\n            {\n                _11141 = 1.0;\n            }\n            Surface param_73 = Surface(_11534, _11535, _11536, _11537, _11538, _11539, _11540, _11541, _11542, _11543, _11544, _11545, _11546, _11547, _11548, _11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559);\n            vec3 param_74 = _10688;\n            vec3 param_75 = _10622;\n            float param_76 = _10699;\n            vec3 param_77 = f0;\n            float param_78 = _11133;\n            float param_79 = _11141;\n            float param_80 = _10719;\n            float param_81 = fa_tr_blend;\n            vec3 _11165 = fa_transmitted(param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80, param_81);\n            fa_tr_blend = param_81;\n            lit += _11165;\n        }\n        result = lit;\n    }\n    vec3 _11172 = result;\n    vec3 _11173 = _11172 + _11540;\n    result = _11173;\n    vec3 param_82 = _11173;\n    vec3 param_83 = fa_world_pos;\n    result = fa_shadow_debug(param_82, param_83);\n    bool _11182 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11189;\n    if (!_11182)\n    {\n        _11189 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11189 = _11182;\n    }\n    if (_11189)\n    {\n        bool _11205;\n        if (_10601)\n        {\n            _11205 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11205 = _10601;\n        }\n        vec4 _11206;\n        if (_11205)\n        {\n            _11206 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11206 = fa_mesh_fs_params[0];\n        }\n        vec3 _11216 = fa_world_pos - _11206.xyz;\n        float _11222 = dot(_11216, fa_mesh_fs_params[9].xyz);\n        bool _11226 = fa_mesh_fs_params[9].w > 0.5;\n        float _11227;\n        if (_11226)\n        {\n            _11227 = _11222;\n        }\n        else\n        {\n            _11227 = length(_11216);\n        }\n        float _11239 = _11227 - fa_mesh_fs_params[8].x;\n        if (_11239 > 0.0)\n        {\n            float _11248 = fa_mesh_fs_params[7].w * _11239;\n            float tau = _11248 * _11248;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11264;\n                if (_11226)\n                {\n                    _11264 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11222);\n                }\n                else\n                {\n                    bool _11284;\n                    if (_10601)\n                    {\n                        _11284 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11284 = _10601;\n                    }\n                    vec4 _11285;\n                    if (_11284)\n                    {\n                        _11285 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11285 = fa_mesh_fs_params[0];\n                    }\n                    _11264 = _11285.y;\n                }\n                float _11304 = mix(_11264, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11227, 0.0, 1.0));\n                float _11308 = fa_world_pos.y - _11304;\n                float _11313 = _11304 - fa_mesh_fs_params[8].z;\n                float _11318 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11321 = _11313 <= 0.0;\n                bool _11322 = !_11321;\n                bool _11328;\n                if (_11322)\n                {\n                    _11328 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11328 = _11321;\n                }\n                float _11329;\n                if (_11328)\n                {\n                    _11329 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11329 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11313, 80.0));\n                }\n                bool _11356;\n                if (_11322)\n                {\n                    _11356 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11356 = _11321;\n                }\n                float _11357;\n                if (_11356)\n                {\n                    _11357 = fa_mesh_fs_params[8].y * _11313;\n                }\n                else\n                {\n                    _11357 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11313, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11382 = _11318 <= 0.0;\n                bool _11389;\n                if (!_11382)\n                {\n                    _11389 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11389 = _11382;\n                }\n                float _11390;\n                if (_11389)\n                {\n                    _11390 = fa_mesh_fs_params[8].y * _11318;\n                }\n                else\n                {\n                    _11390 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11318, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11417;\n                if (abs(_11308) < 0.001000000047497451305389404296875)\n                {\n                    _11417 = _11329;\n                }\n                else\n                {\n                    _11417 = (_11390 - _11357) / _11308;\n                }\n                tau += (_11239 * max(_11417, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11227 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _11465 = fa_tr_blend;\n    float _11468 = max(_11465, min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _11468;\n    if (_11468 > 0.0)\n    {\n        float _11474 = 1.0 - fa_tr_blend;\n        result /= vec3(_11474);\n        _11535 *= _11474;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_84 = result;\n        vec3 _11491 = fa_retro_depth(param_84);\n        result = _11491;\n    }\n    fa_frag_color = vec4(result, _11535);\n}\n\n",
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
            "inst_name": "_706",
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
            "inst_name": "_2491",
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
            "inst_name": "_8602",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(fa_skin[0].y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    vec4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexID >= _367)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        vec4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexID) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _501 = tangent;\n    vec3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            vec4 _533 = tangent;\n            vec4 _535 = tangent;\n            vec4 _540 = tangent;\n            vec3 _542 = _540.xyz * inversesqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _736 = _574.world_pos;\n    fa_world_pos = _736;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    vec4 _601 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_736, 1.0);\n    vec4 clip = _601;\n    vec4 param_6 = _601;\n    vec4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    vec2 param_7 = _574.uv;\n    vec4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_706",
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
            "inst_name": "_2491",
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
            "inst_name": "_8602",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _723 = _566.world_pos;\n    fa_world_pos = _723;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_723, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_706",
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
            "inst_name": "_2491",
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
            "inst_name": "_8602",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _597 = int(fa_skin[0].y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _607 = fa_morph_header();\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    vec4 _616 = fa_pal_texel(param);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (gl_VertexID >= _626)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        vec4 _678 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + gl_VertexID) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _760 = tangent;\n    vec3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            vec4 _792 = tangent;\n            vec4 _794 = tangent;\n            vec4 _799 = tangent;\n            vec3 _801 = _799.xyz * inversesqrt(max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _385 = int(fa_skin[1].x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = uintBitsToFloat(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            vec4 _518 = vec4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1005 = _833.world_pos;\n    fa_world_pos = _1005;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    vec4 _860 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1005, 1.0);\n    vec4 clip = _860;\n    vec4 param_6 = _860;\n    vec4 _863 = fa_retro_snap(param_6);\n    clip = _863;\n    vec2 param_7 = _833.uv;\n    vec4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _965 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _965;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_706",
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
            "inst_name": "_2491",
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
            "inst_name": "_8602",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_water_see;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _287;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _287 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _287 = uv;\n    }\n    return _287;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _270 = fa_linear_to_srgb(param);\n        c = _270;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _279 = fa_srgb_to_linear(param_1);\n            c = _279;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _76;\n    if (i.front_facing)\n    {\n        _76 = i.world_normal;\n    }\n    else\n    {\n        _76 = -i.world_normal;\n    }\n    vec3 _101 = normalize(i.world_tangent.xyz - (_76 * dot(_76, i.world_tangent.xyz)));\n    vec3 _129 = normalize(((_101 * m.x) + ((cross(_76, _101) * i.world_tangent.w) * m.y)) + (_76 * m.z));\n    vec3 _132;\n    if (i.front_facing)\n    {\n        _132 = _129;\n    }\n    else\n    {\n        _132 = -_129;\n    }\n    return _132;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _337 = fa_tex_fix(param_2, param_3);\n    vec4 _1053 = base_t;\n    _1053.x = _337.x;\n    _1053.y = _337.y;\n    _1053.z = _337.z;\n    base_t = _1053;\n    vec4 _353 = (_1053 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _996 = i.world_normal;\n    vec2 _1019 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _391 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_391 * 2.0) - vec3(1.0);\n        bool _399 = fa_mesh_fs_params[57].w > 0.5;\n        bool _406;\n        if (_399)\n        {\n            _406 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _406 = _399;\n        }\n        if (_406)\n        {\n            _1019 = m.xy;\n        }\n        else\n        {\n            vec3 _415 = m;\n            vec2 _417 = _415.xy * fa_mesh_fs_params[6].x;\n            vec3 _1061 = _415;\n            _1061.x = _417.x;\n            _1061.y = _417.y;\n            m = _1061;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1061;\n            _996 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _448 = fa_tex_fix(param_12, param_13);\n    vec4 _1064 = mrt;\n    _1064.x = _448.x;\n    _1064.y = _448.y;\n    _1064.z = _448.z;\n    mrt = _1064;\n    vec4 _480 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _480.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _492 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _524 = fa_tex_fix(param_20, param_21);\n    float _1001 = fa_mesh_fs_params[20].x;\n    float _1002 = fa_mesh_fs_params[20].y;\n    float _1005 = fa_mesh_fs_params[20].z;\n    float _1004 = fa_mesh_fs_params[21].w;\n    float _1007 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1001 *= _492.y;\n            _1002 *= _492.z;\n            _1004 *= _480.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1005 *= mrt.x;\n            _1007 *= mrt.w;\n        }\n    }\n    return Surface(_353.xyz, _353.w, _996, clamp(fa_mesh_fs_params[5].x * _448.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _448.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_492.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _524), _1001, _1002, fa_mesh_fs_params[21].xyz, _1004, _1005, fa_mesh_fs_params[20].w, _1007, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _1019);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _161;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _161 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _161 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_161, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _189 = fa_dither_noise();\n        bool _192;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _192 = _189 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _192 = _189 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_192)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _867 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _867 = -_867;\n    }\n    vec2 param = fa_uv;\n    vec2 _694 = fa_retro_uv(param);\n    bool _701 = fa_mesh_fs_params[65].x > 0.0;\n    bool _709;\n    if (_701)\n    {\n        _709 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _709 = _701;\n    }\n    vec4 _710;\n    if (_709)\n    {\n        _710 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _710 = fa_mesh_fs_params[0];\n    }\n    vec3 _723 = normalize(_710.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _867, fa_world_tangent, _694, fa_vertex_color, _723, gl_FrontFacing);\n    Surface _728 = fa_standard_surface(param_1);\n    vec3 _891 = _728.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _867, fa_world_tangent, _694, fa_vertex_color, _723, gl_FrontFacing);\n    Surface param_3 = _728;\n    surface(param_2, param_3);\n    _891 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _738 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _744 = normalize(_891);\n    vec3 _759 = normalize(vec3(dot(fa_pre_r0, _744), dot(fa_pre_r1, _744), dot(fa_pre_r2, _744)));\n    float _771 = _759.z;\n    vec2 e = _759.xy / vec2((abs(_759.x) + abs(_759.y)) + abs(_771));\n    if (_771 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _814 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _821;\n    if (_814)\n    {\n        _821 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _821 = _814;\n    }\n    if (_821)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_155",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_210",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(fa_skin[0].y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    vec4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexID >= _393)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        vec4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexID) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _527 = tangent;\n    vec3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            vec4 _559 = tangent;\n            vec4 _561 = tangent;\n            vec4 _566 = tangent;\n            vec3 _568 = _566.xyz * inversesqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexID >= _604)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexID) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _688 = int(fa_skin[0].z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1091 = _816.world_pos;\n    mat4 _820 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _827 = vec4(_1091, 1.0);\n    fa_world_pos = _1091;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    vec4 _846 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _827;\n    vec4 clip = _846;\n    vec4 param_6 = _846;\n    vec4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    vec2 param_7 = _816.uv;\n    vec4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_820 * _827).z;\n    fa_pre_r0 = vec3(_820[0].x, _820[1].x, _820[2].x);\n    fa_pre_r1 = vec3(_820[0].y, _820[1].y, _820[2].y);\n    fa_pre_r2 = vec3(_820[0].z, _820[1].z, _820[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_801)\n    {\n        vec4 _915 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _827).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1091 + (fa_prev_model() * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_155",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_210",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1153 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1153, 1.0);\n    fa_world_pos = _1153;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1153 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_155",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_210",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _847 = int(fa_skin[0].y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _857 = fa_morph_header();\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    vec4 _866 = fa_pal_texel(param);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (gl_VertexID >= _876)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        vec4 _928 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + gl_VertexID) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1010 = tangent;\n    vec3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            vec4 _1042 = tangent;\n            vec4 _1044 = tangent;\n            vec4 _1049 = tangent;\n            vec3 _1051 = _1049.xyz * inversesqrt(max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _418 = int(fa_skin[1].x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = uintBitsToFloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            vec4 _551 = vec4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _142 = fa_mesh_vs_params[11].x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        vec2 _163 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        vec2 _179 = (floor(((_164.xy / vec2(_167)) * _163) + vec2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _191;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _636 = int(fa_skin[1].x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = uintBitsToFloat(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            vec4 _768 = vec4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1078 = fa_pal_texel(param);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (gl_VertexID >= _1087)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1130 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + gl_VertexID) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1135.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1171 = int(fa_skin[0].z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1590 = _1294.world_pos;\n    mat4 _1298 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1305 = vec4(_1590, 1.0);\n    fa_world_pos = _1590;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    vec4 _1324 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1305;\n    vec4 clip = _1324;\n    vec4 param_6 = _1324;\n    vec4 _1330 = fa_retro_snap(param_6);\n    clip = _1330;\n    vec2 param_7 = _1294.uv;\n    vec4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1298 * _1305).z;\n    fa_pre_r0 = vec3(_1298[0].x, _1298[1].x, _1298[2].x);\n    fa_pre_r1 = vec3(_1298[0].y, _1298[1].y, _1298[2].y);\n    fa_pre_r2 = vec3(_1298[0].z, _1298[1].z, _1298[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1279)\n    {\n        vec4 _1393 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1305).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1590 + (fa_prev_model() * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1546 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1546;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_155",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_210",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _307 = _264.world_pos;\n    fa_world_pos = _307;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_307, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_water_see;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _175 = fa_linear_to_srgb(param);\n        c = _175;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _184 = fa_srgb_to_linear(param_1);\n            c = _184;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _60;\n    if (i.front_facing)\n    {\n        _60 = i.world_normal;\n    }\n    else\n    {\n        _60 = -i.world_normal;\n    }\n    vec3 _85 = normalize(i.world_tangent.xyz - (_60 * dot(_60, i.world_tangent.xyz)));\n    vec3 _113 = normalize(((_85 * m.x) + ((cross(_60, _85) * i.world_tangent.w) * m.y)) + (_60 * m.z));\n    vec3 _116;\n    if (i.front_facing)\n    {\n        _116 = _113;\n    }\n    else\n    {\n        _116 = -_113;\n    }\n    return _116;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _233 = fa_tex_fix(param_2, param_3);\n    vec4 _829 = base_t;\n    _829.x = _233.x;\n    _829.y = _233.y;\n    _829.z = _233.z;\n    base_t = _829;\n    vec4 _249 = (_829 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _778 = i.world_normal;\n    vec2 _801 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _288 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_288 * 2.0) - vec3(1.0);\n        bool _296 = fa_mesh_fs_params[57].w > 0.5;\n        bool _303;\n        if (_296)\n        {\n            _303 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _303 = _296;\n        }\n        if (_303)\n        {\n            _801 = m.xy;\n        }\n        else\n        {\n            vec3 _312 = m;\n            vec2 _314 = _312.xy * fa_mesh_fs_params[6].x;\n            vec3 _837 = _312;\n            _837.x = _314.x;\n            _837.y = _314.y;\n            m = _837;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _837;\n            _778 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _345 = fa_tex_fix(param_12, param_13);\n    vec4 _840 = mrt;\n    _840.x = _345.x;\n    _840.y = _345.y;\n    _840.z = _345.z;\n    mrt = _840;\n    vec4 _377 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _377.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _389 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _421 = fa_tex_fix(param_20, param_21);\n    float _783 = fa_mesh_fs_params[20].x;\n    float _784 = fa_mesh_fs_params[20].y;\n    float _787 = fa_mesh_fs_params[20].z;\n    float _786 = fa_mesh_fs_params[21].w;\n    float _789 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _783 *= _389.y;\n            _784 *= _389.z;\n            _786 *= _377.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _787 *= mrt.x;\n            _789 *= mrt.w;\n        }\n    }\n    return Surface(_249.xyz, _249.w, _778, clamp(fa_mesh_fs_params[5].x * _345.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _345.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_389.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _421), _783, _784, fa_mesh_fs_params[21].xyz, _786, _787, fa_mesh_fs_params[20].w, _789, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _801);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    vec3 _649 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _649 = -_649;\n    }\n    bool _588 = fa_mesh_fs_params[65].x > 0.0;\n    bool _598;\n    if (_588)\n    {\n        _598 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _598 = _588;\n    }\n    vec4 _599;\n    if (_598)\n    {\n        _599 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _599 = fa_mesh_fs_params[0];\n    }\n    vec3 _612 = normalize(_599.xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _649, fa_world_tangent, fa_uv, fa_vertex_color, _612, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _649, fa_world_tangent, fa_uv, fa_vertex_color, _612, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "inst_name": "_162",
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
            "inst_name": "_217",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_628",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(fa_skin[0].y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    vec4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexID >= _290)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        vec4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexID) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _424 = tangent;\n    vec3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_299 & 2) != 0)\n        {\n            vec4 _456 = tangent;\n            vec4 _458 = tangent;\n            vec4 _463 = tangent;\n            vec3 _465 = _463.xyz * inversesqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _623 = _580.world_pos;\n    fa_world_pos = _623;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_623, 1.0);\n}\n\n",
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
            "inst_name": "_192",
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
            "inst_name": "_257",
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
            "inst_name": "_217",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_628",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _282 = int(fa_skin[1].x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = uintBitsToFloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0))\n        {\n            vec4 _415 = vec4(total);\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _543;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _609 = _566.world_pos;\n    fa_world_pos = _609;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_609, 1.0);\n}\n\n",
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
            "inst_name": "_181",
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
            "inst_name": "_268",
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
            "inst_name": "_217",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_628",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _308 = int(fa_skin[1].x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = uintBitsToFloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0))\n        {\n            vec4 _441 = vec4(total);\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(fa_skin[0].y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    vec4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexID >= _549)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        vec4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexID) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _683 = tangent;\n    vec3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_558 & 2) != 0)\n        {\n            vec4 _715 = tangent;\n            vec4 _717 = tangent;\n            vec4 _722 = tangent;\n            vec3 _724 = _722.xyz * inversesqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _810 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _810;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vec3 _892 = _849.world_pos;\n    fa_world_pos = _892;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_892, 1.0);\n}\n\n",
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
            "inst_name": "_207",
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
            "inst_name": "_294",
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
            "inst_name": "_217",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_628",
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
