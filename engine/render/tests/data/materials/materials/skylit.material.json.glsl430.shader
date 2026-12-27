{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6391[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7671;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _7671 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7671 = uv;\n    }\n    return _7671;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1676 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    bool _1691;\n    if (!_1683)\n    {\n        _1691 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1691 = _1683;\n    }\n    bool _1698;\n    if (!_1691)\n    {\n        _1698 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1698 = _1691;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    if (_1705)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1715 = vec4(world_pos, 1.0);\n    float _1721 = dot(fa_mesh_fs_params[16], _1715);\n    if (!(_1721 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1743 = vec2(dot(fa_mesh_fs_params[14], _1715), dot(fa_mesh_fs_params[15], _1715)) / vec2(_1721);\n    int _1747 = int(fa_mesh_fs_params[18].x);\n    int _1751 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1751) + clamp(int(floor(((_1743.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1751 - 1)) * _1747)) + clamp(int(floor(((_1743.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1747 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1827 = fa_cluster_texel(param);\n    return ivec2(int(_1827.x), int(_1827.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7374 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7377 = fwidth(_7374);\n    bool _7380 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7387;\n    if (!_7380)\n    {\n        _7387 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7387 = _7380;\n    }\n    if (_7387)\n    {\n        fa_rt_slope = min(1.5 * _7377, 0.100000001490116119384765625 * _7374);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7402 = fa_cluster_lookup(param);\n    fa_cl_slot = _7402.x;\n    fa_cl_local = _7402.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7655 = fa_linear_to_srgb(param);\n        c = _7655;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7663 = fa_srgb_to_linear(param_1);\n            c = _7663;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _535;\n    if (i.front_facing)\n    {\n        _535 = i.world_normal;\n    }\n    else\n    {\n        _535 = -i.world_normal;\n    }\n    vec3 _559 = normalize(i.world_tangent.xyz - (_535 * dot(_535, i.world_tangent.xyz)));\n    vec3 _586 = normalize(((_559 * m.x) + ((cross(_535, _559) * i.world_tangent.w) * m.y)) + (_535 * m.z));\n    vec3 _589;\n    if (i.front_facing)\n    {\n        _589 = _586;\n    }\n    else\n    {\n        _589 = -_586;\n    }\n    return _589;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7817 = fa_tex_fix(param_2, param_3);\n    vec4 _12131 = base_t;\n    _12131.x = _7817.x;\n    _12131.y = _7817.y;\n    _12131.z = _7817.z;\n    base_t = _12131;\n    vec4 _7831 = (_12131 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11839 = i.world_normal;\n    vec2 _11862 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7866 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_7866 * 2.0) - vec3(1.0);\n        bool _7873 = fa_mesh_fs_params[57].w > 0.5;\n        bool _7880;\n        if (_7873)\n        {\n            _7880 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _7880 = _7873;\n        }\n        if (_7880)\n        {\n            _11862 = m.xy;\n        }\n        else\n        {\n            vec3 _7889 = m;\n            vec2 _7891 = _7889.xy * fa_mesh_fs_params[6].x;\n            vec3 _12139 = _7889;\n            _12139.x = _7891.x;\n            _12139.y = _7891.y;\n            m = _12139;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12139;\n            _11839 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _7921 = fa_tex_fix(param_12, param_13);\n    vec4 _12142 = mrt;\n    _12142.x = _7921.x;\n    _12142.y = _7921.y;\n    _12142.z = _7921.z;\n    mrt = _12142;\n    vec4 _7951 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _7951.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _7962 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _7994 = fa_tex_fix(param_20, param_21);\n    float _11844 = fa_mesh_fs_params[20].x;\n    float _11845 = fa_mesh_fs_params[20].y;\n    float _11848 = fa_mesh_fs_params[20].z;\n    float _11847 = fa_mesh_fs_params[21].w;\n    float _11850 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11844 *= _7962.y;\n            _11845 *= _7962.z;\n            _11847 *= _7951.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11848 *= mrt.x;\n            _11850 *= mrt.w;\n        }\n    }\n    return Surface(_7831.xyz, _7831.w, _11839, clamp(fa_mesh_fs_params[5].x * _7921.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7921.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7962.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7994), _11844, _11845, fa_mesh_fs_params[21].xyz, _11847, _11848, fa_mesh_fs_params[20].w, _11850, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11862);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1907 = rect.zw - rect.xy;\n    vec2 _1911 = _1907 * atlas;\n    vec2 _1915 = ddx * _1911;\n    vec2 _1919 = ddy * _1911;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1907), clamp(0.5 * log2(max(max(dot(_1915, _1915), dot(_1919, _1919)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1952 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1959;\n    if (!_1952)\n    {\n        _1959 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1959 = _1952;\n    }\n    if (_1959)\n    {\n        return;\n    }\n    vec3 _1965 = dFdx(world_pos);\n    vec3 _1968 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1972 = fa_cluster_texel(param);\n    int _1976 = int(_1972.w);\n    if (_1976 < 1)\n    {\n        return;\n    }\n    int _1986 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1986;\n    vec4 _1990 = fa_light_texel(param_1);\n    vec2 _1993 = _1990.yz;\n    int _1997 = int(_1990.w);\n    int param_2 = _1986 + 1;\n    vec4 _2002 = fa_light_texel(param_2);\n    float _2003 = _2002.x;\n    int _2009 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2013 = int(_1972.z);\n    vec3 _2278;\n    for (int k = 0; k < _1976; k++)\n    {\n        int _2026 = _2013 + k;\n        int param_3 = _1997 + (_2026 >> 2);\n        int _2043 = (_1986 + 2) + (int(fa_light_texel(param_3)[_2026 & 3]) * 7);\n        int param_4 = _2043 + 6;\n        vec4 _2048 = fa_light_texel(param_4);\n        if (((int(_2048.w + 0.5) >> _2009) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2043;\n        vec4 _2063 = fa_light_texel(param_5);\n        int param_6 = _2043 + 1;\n        vec4 _2068 = fa_light_texel(param_6);\n        int param_7 = _2043 + 2;\n        vec4 _2073 = fa_light_texel(param_7);\n        vec3 _2076 = _2063.xyz;\n        float _2081 = dot(_2076, world_pos) + _2063.w;\n        vec3 _2083 = _2068.xyz;\n        float _2088 = dot(_2083, world_pos) + _2068.w;\n        vec3 _2090 = _2073.xyz;\n        float _2095 = dot(_2090, world_pos) + _2073.w;\n        bool _2100 = abs(_2081) > 0.5;\n        bool _2108;\n        if (!_2100)\n        {\n            _2108 = abs(_2088) > 0.5;\n        }\n        else\n        {\n            _2108 = _2100;\n        }\n        bool _2116;\n        if (!_2108)\n        {\n            _2116 = abs(_2095) > 0.5;\n        }\n        else\n        {\n            _2116 = _2108;\n        }\n        if (_2116)\n        {\n            continue;\n        }\n        float _2131 = clamp(dot(geo_normal, normalize(_2090)) * _2048.z, 0.0, 1.0);\n        if (_2131 <= 0.0)\n        {\n            continue;\n        }\n        float _2151 = (clamp((0.5 - abs(_2095)) * 10.0, 0.0, 1.0) * _2131) * _2048.x;\n        vec2 _2159 = vec2(_2081 + 0.5, 0.5 - _2088);\n        vec2 _2169 = vec2(dot(_2076, _1965), dot(_2083, _1965));\n        vec2 _2179 = vec2(dot(_2076, _1968), dot(_2083, _1968));\n        int param_8 = _2043 + 5;\n        vec4 _2184 = fa_light_texel(param_8);\n        int param_9 = _2043 + 3;\n        vec4 _2189 = fa_light_texel(param_9);\n        int param_10 = _2043 + 4;\n        vec4 _2194 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2184.xyz;\n        bool _2204 = _2189.z > _2189.x;\n        if (_2204)\n        {\n            vec4 param_11 = _2189;\n            vec2 param_12 = _2159;\n            vec2 param_13 = _1993;\n            vec2 param_14 = _2169;\n            vec2 param_15 = _2179;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2003 > 0.5) && (_2003 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2230 = fa_dc_to_linear(param_16);\n                vec4 _11940 = tx;\n                _11940.x = _2230.x;\n                _11940.y = _2230.y;\n                _11940.z = _2230.z;\n                tx = _11940;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2151 * tex_a) * _2184.w, 0.0, 1.0)));\n        if (_2194.z > _2194.x)\n        {\n            vec4 param_17 = _2194;\n            vec2 param_18 = _2159;\n            vec2 param_19 = _1993;\n            vec2 param_20 = _2169;\n            vec2 param_21 = _2179;\n            vec4 _2274 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2003 > 1.5)\n            {\n                vec3 param_22 = _2274.xyz;\n                vec3 _2284 = fa_dc_to_srgb(param_22);\n                _2278 = _2284;\n            }\n            else\n            {\n                _2278 = _2274.xyz;\n            }\n            vec3 _2293 = (_2278 * 2.0) - vec3(1.0);\n            vec2 _2298 = _2293.xy * _2048.y;\n            vec3 _2320 = (normalize(_2076) * _2298.x) + (normalize(_2083) * _2298.y);\n            vec3 _2323 = normalize(normal);\n            normal = normalize(mix(_2323, normalize((_2323 * max(_2293.z, 0.0500000007450580596923828125)) + (_2320 - (_2323 * dot(_2323, _2320)))), vec3(clamp(_2151 * (_2204 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8325 = ix < org.x;\n    bool _8334;\n    if (!_8325)\n    {\n        _8334 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8334 = _8325;\n    }\n    bool _8342;\n    if (!_8334)\n    {\n        _8342 = iz < org.y;\n    }\n    else\n    {\n        _8342 = _8334;\n    }\n    bool _8351;\n    if (!_8342)\n    {\n        _8351 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8351 = _8342;\n    }\n    if (_8351)\n    {\n        return 0.0;\n    }\n    int _8361 = ((ix & 31) * 32) + (iz & 31);\n    int _8366 = base + (_8361 >> 2);\n    vec4 _8377 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8366 & 1023, _8366 >> 10), 0);\n    int _8380 = _8361 & 3;\n    float _8384;\n    if (_8380 == 0)\n    {\n        _8384 = _8377.x;\n    }\n    else\n    {\n        float _8392;\n        if (_8380 == 1)\n        {\n            _8392 = _8377.y;\n        }\n        else\n        {\n            float _8400;\n            if (_8380 == 2)\n            {\n                _8400 = _8377.z;\n            }\n            else\n            {\n                _8400 = _8377.w;\n            }\n            _8392 = _8400;\n        }\n        _8384 = _8392;\n    }\n    return float(y < (_8384 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8430 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8435 = _8430.xz - vec2(0.5);\n    vec2 _8438 = floor(_8435);\n    vec2 _8442 = _8435 - _8438;\n    int _8446 = int(_8438.x);\n    int _8450 = int(_8438.y);\n    int _8454 = int(fa_mesh_fs_params[62].x);\n    ivec2 _8462 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _8446;\n    int param_1 = _8450;\n    float _8470 = _8430.y;\n    float param_2 = _8470;\n    int param_3 = _8454;\n    ivec2 param_4 = _8462;\n    int _8478 = _8446 + 1;\n    int param_5 = _8478;\n    int param_6 = _8450;\n    float param_7 = _8470;\n    int param_8 = _8454;\n    ivec2 param_9 = _8462;\n    int _8492 = _8450 + 1;\n    int param_10 = _8446;\n    int param_11 = _8492;\n    float param_12 = _8470;\n    int param_13 = _8454;\n    ivec2 param_14 = _8462;\n    int param_15 = _8478;\n    int param_16 = _8492;\n    float param_17 = _8470;\n    int param_18 = _8454;\n    ivec2 param_19 = _8462;\n    float _8522 = _8442.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8522), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8522), _8442.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8112 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8122 = _8112 + vec3(dot(_8112, _8112.yzx + vec3(33.3300018310546875)));\n    return fract((_8122.x + _8122.y) * _8122.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8136 = floor(p);\n    vec2 _8139 = fract(p);\n    vec2 _8147 = (_8139 * _8139) * (vec2(3.0) - (_8139 * 2.0));\n    vec2 _8152 = mod(_8136, vec2(period));\n    vec2 _8159 = mod(_8136 + vec2(1.0), vec2(period));\n    vec2 param = _8152;\n    vec2 param_1 = vec2(_8159.x, _8152.y);\n    float _8171 = _8147.x;\n    vec2 param_2 = vec2(_8152.x, _8159.y);\n    vec2 param_3 = _8159;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8171), mix(fa_hash21(param_2), fa_hash21(param_3), _8171), _8147.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8214 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8214 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8222 = xz * 3.0;\n    vec2 _8228 = mod(floor(_8222), vec2(3840.0));\n    vec2 param = _8228 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8246 = fract(_8222) - vec2(0.5);\n    vec2 param_1 = _8228 + vec2(3.0);\n    vec2 param_2 = _8228 + vec2(29.0);\n    vec2 _8264 = _8246 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8228 + vec2(17.0);\n    float _8276 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8279 = length(_8264);\n    float _8284 = _8279 - (_8276 * 0.3499999940395355224609375);\n    return (_8264 / vec2(max(_8279, 9.9999997473787516355514526367188e-05))) * ((sin(_8284 * 70.0) * (((1.0 - _8276) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8284)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8246.x), abs(_8246.y))))) * _8214);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8538 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _8538;\n    float _8542 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _8542;\n    float _8546 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _8546;\n    if (((_8538 <= 0.0) && (_8542 <= 0.0)) && (_8546 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8564 = 1.0 - fa_shelter(param);\n    float _8566 = wet;\n    float _8567 = _8566 * _8564;\n    wet = _8567;\n    float _8569 = snow;\n    float _8570 = _8569 * _8564;\n    snow = _8570;\n    float _8572 = pud;\n    float _8573 = _8572 * _8564;\n    pud = _8573;\n    if (((_8567 <= 0.0) && (_8570 <= 0.0)) && (_8573 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8588 = s.normal;\n    float _8592 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8588).y);\n    float _8595 = s.metallic;\n    float _8597 = 1.0 - clamp(_8595, 0.0, 1.0);\n    float _8601 = 1.0 - _8592;\n    float _8602 = wet * _8601;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8602) * _8597));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8602);\n    float _8625 = (0.300000011920928955078125 * _8602) * _8597;\n    if (_8625 > s.clearcoat)\n    {\n        s.clearcoat = _8625;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8638;\n    if (pud > 0.0)\n    {\n        _8638 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8638 = 0.0;\n    }\n    if (_8638 > 0.0)\n    {\n        vec2 _8656 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8656 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8656 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8690 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8638) * _8601;\n        if (_8690 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8690));\n            float _8705 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_8705 > 0.0)\n            {\n                vec2 param_5 = _8656;\n                float param_6 = _8705;\n                float param_7 = fa_footprint;\n                vec2 _8717 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8717.x, 0.0, _8717.y) * _8690);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8690));\n            s.metallic *= (1.0 - _8690);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8690);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8690);\n            s.clearcoat = max(s.clearcoat, _8690);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8592 * 0.949999988079071044921875));\n    s.metallic *= _8601;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8592);\n    s.clearcoat *= _8601;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9421 = float(3 << rootLevel);\n    float span = _9421;\n    vec3 _9427 = floor(rel / vec3(_9421));\n    bool _9430 = any(lessThan(_9427, vec3(0.0)));\n    bool _9438;\n    if (!_9430)\n    {\n        _9438 = any(greaterThanEqual(_9427, dims));\n    }\n    else\n    {\n        _9438 = _9430;\n    }\n    if (_9438)\n    {\n        return 0;\n    }\n    int _9458 = int((_9427.x + (dims.x * (_9427.y + (dims.y * _9427.z)))) + 0.5);\n    int param = base + (_9458 / 4);\n    int code = int(fa_light_texel(param)[_9458 & 3]);\n    vec3 org = _9427 * span;\n    int _9476 = rootLevel + 2;\n    for (int k = 0; (k < _9476) && (code > 0); k++)\n    {\n        float _9489 = span;\n        float _9490 = _9489 * 0.5;\n        span = _9490;\n        vec3 _9492 = org;\n        vec3 _9497 = step(_9492 + vec3(_9490), rel);\n        org = _9492 + (_9497 * _9490);\n        int _9515 = int(((_9497.x + (2.0 * _9497.y)) + (4.0 * _9497.z)) + 0.5);\n        int param_1 = (base + code) + (_9515 / 4);\n        code = int(fa_light_texel(param_1)[_9515 & 3]);\n    }\n    int _9532;\n    if (code < 0)\n    {\n        _9532 = -code;\n    }\n    else\n    {\n        _9532 = 0;\n    }\n    return _9532;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5496 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5499 = _5496.x;\n    float _5501 = _5496.z;\n    vec2 e = vec2(_5499, _5501);\n    if (_5496.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5501)) * ((_5499 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5499)) * ((_5501 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9547 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9555 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9563 = fa_light_texel(param_2);\n    float _9567 = max(_9547.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9575 = (fa_world_pos - _9547.xyz) / vec3(_9567);\n    int _9582 = region + int(_9563.x + 0.5);\n    int param_3 = _9582;\n    vec3 param_4 = _9575;\n    vec3 param_5 = _9555.xyz;\n    int param_6 = int(_9555.w + 0.5);\n    int _9596 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9596 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9610 = _9575 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9614 = _9582 + _9596;\n    int param_7 = _9614;\n    vec4 _9616 = fa_light_texel(param_7);\n    bool _9620 = _9616.x < 0.0;\n    int _9623;\n    if (_9620)\n    {\n        _9623 = min(int(_9616.y + 0.5), 8);\n    }\n    else\n    {\n        _9623 = 1;\n    }\n    float _9637 = 0.3257350027561187744140625 * n.y;\n    float _9641 = 0.3257350027561187744140625 * n.z;\n    float _9645 = 0.3257350027561187744140625 * n.x;\n    float _9652 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9659 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9668 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9675 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9688 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9698 = 8 + int(_9563.w);\n    int _9710;\n    float _9866;\n    float _9879;\n    float _9893;\n    for (int i = 0; i < _9623; i++)\n    {\n        if (_9620)\n        {\n            int param_8 = (_9614 + 1) + (i / 4);\n            _9710 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9710 = _9596;\n        }\n        vec4 brick = _9616;\n        if (_9620)\n        {\n            int param_9 = _9582 + _9710;\n            brick = fa_light_texel(param_9);\n        }\n        int _9743 = int(brick.x + 0.5);\n        int _9746 = _9743 & 15;\n        float _9750 = float(1 << _9746);\n        bool _9753 = !_9620;\n        bool _9759;\n        if (_9753)\n        {\n            _9759 = (_9743 & 16) != 0;\n        }\n        else\n        {\n            _9759 = _9753;\n        }\n        bool _9763 = (_9743 & 32) != 0;\n        vec3 spot = _9575;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9620)\n        {\n            vec3 _9772 = spot;\n            vec3 _9781 = clamp(_9772, brick.yzw, brick.yzw + vec3(3.0 * _9750));\n            float _9788 = 1.0 - (length(_9772 - _9781) / _9750);\n            within = _9788;\n            spot = _9781;\n            if (!(_9788 > 0.0))\n            {\n                continue;\n            }\n            float _9798 = 1.0 - within;\n            pull = within / max(_9798 * _9798, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9567 * _9750;\n            info.x = float(_9746);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9825 = (spot - brick.yzw) / vec3(_9750);\n        vec3 _9828 = floor(_9825);\n        vec3 _9829 = clamp(_9828, vec3(0.0), vec3(2.0));\n        vec3 _9834 = clamp(_9825 - _9829, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _9698; k++)\n        {\n            float _9852 = float(k & 1);\n            float _9856 = float((k >> 1) & 1);\n            float _9860 = float((k >> 2) & 1);\n            if (_9852 > 0.5)\n            {\n                _9866 = _9834.x;\n            }\n            else\n            {\n                _9866 = 1.0 - _9834.x;\n            }\n            if (_9856 > 0.5)\n            {\n                _9879 = _9834.y;\n            }\n            else\n            {\n                _9879 = 1.0 - _9834.y;\n            }\n            if (_9860 > 0.5)\n            {\n                _9893 = _9834.z;\n            }\n            else\n            {\n                _9893 = 1.0 - _9834.z;\n            }\n            float w = (_9866 * _9879) * _9893;\n            vec3 _9907 = _9829 + vec3(_9852, _9856, _9860);\n            int _9920 = int(((_9907.x + (4.0 * _9907.y)) + (16.0 * _9907.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9582 + _9710) + 1) + (_9920 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9940 = int(blocks[_9920 & 3]);\n            if (_9940 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9940 < 0))\n            {\n                continue;\n            }\n            vec2 _9967 = vec2(float(_9940 % 102) * 10.0, 1024.0 + (float(_9940 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9763)\n            {\n                vec2 param_11 = _9967 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _9990 = ((_9610 - (brick.yzw + (_9907 * _9750))) * _9567) - moved;\n            float _9993 = length(_9990);\n            if (_9993 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _10002 = _9990 / vec3(_9993);\n                float _10009 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_10002, n)) * 0.5);\n                w *= (_10009 * _10009);\n                if (!_9759)\n                {\n                    vec3 param_12 = _10002;\n                    vec2 param_13 = (_9967 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _10030 = fa_gi_fetch(param_13);\n                    float _10037 = min(_9993 / _9563.y, 1.0);\n                    float _10040 = _10030.x;\n                    if (_10037 > _10040)\n                    {\n                        float _10053 = max(_10030.y - (_10040 * _10040), 0.0);\n                        float _10058 = _10037 - _10040;\n                        float _10067 = _10053 / max(_10053 + (_10058 * _10058), 9.9999999600419720025001879548654e-13);\n                        w *= ((_10067 * _10067) * _10067);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9967 + vec2(0.5, 10.5);\n            vec4 _10087 = fa_gi_fetch(param_14);\n            vec2 param_15 = _9967 + vec2(1.5, 10.5);\n            vec4 _10092 = fa_gi_fetch(param_15);\n            vec2 param_16 = _9967 + vec2(2.5, 10.5);\n            vec4 _10097 = fa_gi_fetch(param_16);\n            vec2 param_17 = _9967 + vec2(3.5, 10.5);\n            vec4 _10102 = fa_gi_fetch(param_17);\n            vec2 param_18 = _9967 + vec2(4.5, 10.5);\n            vec4 _10107 = fa_gi_fetch(param_18);\n            vec2 param_19 = _9967 + vec2(5.5, 10.5);\n            vec4 _10112 = fa_gi_fetch(param_19);\n            vec2 param_20 = _9967 + vec2(6.5, 10.5);\n            here += ((((((((((_10087.xyz * 0.2820948064327239990234375) + (vec3(_10087.w, _10092.xy) * _9637)) + (vec3(_10092.zw, _10097.x) * _9641)) + (_10097.yzw * _9645)) + (_10102.xyz * _9652)) + (vec3(_10102.w, _10107.xy) * _9659)) + (vec3(_10107.zw, _10112.x) * _9668)) + (_10112.yzw * _9675)) + (fa_gi_fetch(param_20).xyz * _9688)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10203 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10203 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10203 / total));\n        weights += _10203;\n        if (_9753 || (_10203 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9828, vec3(1.0)), 2.0);\n        }\n        if (_9620 && (_10203 > strongest))\n        {\n            strongest = _10203;\n            spacing = _9567 * _9750;\n            info.x = float(_9746);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9563.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _10277 = !moving;\n    bool _10284;\n    if (_10277)\n    {\n        _10284 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10284 = _10277;\n    }\n    if (_10284)\n    {\n        return;\n    }\n    vec4 _10289 = slot;\n    float _10291 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10289;\n    spacing = _10291;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _10300 = left * layer.w;\n    bool _10303 = !(left > 0.001000000047497451305389404296875);\n    bool _10310;\n    if (!_10303)\n    {\n        _10310 = !(_10300 > 0.0);\n    }\n    else\n    {\n        _10310 = _10303;\n    }\n    if (_10310)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10300);\n    left -= _10300;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _10328 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _10333 = int(fa_mesh_fs_params[53].z + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _10333) && (i < 8); i++)\n    {\n        int param = _10328;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10375 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10375;\n        if (!(_10375.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10333 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5476 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5476;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6128 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6133 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6128 > 0.0005000000237487256526947021484375)\n    {\n        if (_6133)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6128;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6128;\n        }\n    }\n    bool _6183 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6183)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6214 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6214)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6133 || _6183) || _6214)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8806 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8811 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8816 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8821 = fa_light_texel(param_3);\n    bool _8824 = _8821.z < 0.5;\n    bool _8832;\n    if (!_8824)\n    {\n        _8832 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8832 = _8824;\n    }\n    if (_8832)\n    {\n        return vec3(0.0);\n    }\n    float _8839 = max(_8806.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8842 = _8811.xyz;\n    vec3 _8846 = _8806.xyz;\n    vec3 _8850 = (fa_world_pos - _8846) / vec3(_8839);\n    vec3 _8859 = min(_8850 + vec3(0.5), (_8842 - vec3(0.5)) - _8850);\n    float _8868 = min(_8859.x, min(_8859.y, _8859.z));\n    if (!(_8868 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8883 = _8842 - vec3(1.0);\n    vec3 _8884 = clamp(_8850, vec3(0.0), _8883);\n    vec3 _8892 = min(floor(_8884), max(_8842 - vec3(2.0), vec3(0.0)));\n    vec3 _8896 = _8884 - _8892;\n    vec3 _8907 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8839));\n    int _8912 = int(_8816.y + 0.5);\n    float _8917 = 0.3257350027561187744140625 * n.y;\n    float _8921 = 0.3257350027561187744140625 * n.z;\n    float _8925 = 0.3257350027561187744140625 * n.x;\n    float _8932 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8939 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8948 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8955 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8968 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8975 = 8 + int(_8821.w);\n    float _9002;\n    float _9015;\n    float _9029;\n    for (int k = 0; k < _8975; k++)\n    {\n        float _8988 = float(k & 1);\n        float _8992 = float((k >> 1) & 1);\n        float _8996 = float((k >> 2) & 1);\n        if (_8988 > 0.5)\n        {\n            _9002 = _8896.x;\n        }\n        else\n        {\n            _9002 = 1.0 - _8896.x;\n        }\n        if (_8992 > 0.5)\n        {\n            _9015 = _8896.y;\n        }\n        else\n        {\n            _9015 = 1.0 - _8896.y;\n        }\n        if (_8996 > 0.5)\n        {\n            _9029 = _8896.z;\n        }\n        else\n        {\n            _9029 = 1.0 - _8896.z;\n        }\n        float _9039 = (_9002 * _9015) * _9029;\n        if (!(_9039 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9052 = min(_8892 + vec3(_8988, _8992, _8996), _8883);\n        int _9072 = int(((_8816.x + _9052.x) + (_8811.x * (_9052.y + (_8811.y * _9052.z)))) + 0.5);\n        vec2 _9086 = vec2(float(_9072 % _8912) * 10.0, 1024.0 + (float(_9072 / _8912) * 11.0));\n        vec2 param_4 = _9086 + vec2(9.5, 10.5);\n        vec4 _9094 = fa_gi_fetch(param_4);\n        bool _9097 = _9094.y < 0.5;\n        bool _9106;\n        if (!_9097)\n        {\n            _9106 = _9094.x > _8821.y;\n        }\n        else\n        {\n            _9106 = _9097;\n        }\n        if (_9106)\n        {\n            continue;\n        }\n        vec3 _9118 = _8907 - (_8846 + (_9052 * _8839));\n        float _9121 = length(_9118);\n        vec3 _9127 = _9118 / vec3(max(_9121, 9.9999997473787516355514526367188e-05));\n        float _9137 = max(9.9999997473787516355514526367188e-05, (dot(-_9127, n) + 1.0) * 0.5);\n        float w = _9039 * (_9137 * _9137);\n        vec3 param_5 = _9127;\n        vec2 param_6 = (_9086 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9156 = fa_gi_fetch(param_6);\n        float _9163 = _9121 / max(_8816.z, 9.9999997473787516355514526367188e-05);\n        float _9166 = _9156.x;\n        if (_9163 > _9166)\n        {\n            float _9179 = max(_9156.y - (_9166 * _9166), 0.0);\n            float _9184 = _9163 - _9166;\n            float _9193 = _9179 / max(_9179 + (_9184 * _9184), 9.9999999600419720025001879548654e-13);\n            w *= ((_9193 * _9193) * _9193);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9086 + vec2(0.5, 10.5);\n        vec2 param_8 = _9086 + vec2(1.5, 10.5);\n        vec2 param_9 = _9086 + vec2(2.5, 10.5);\n        vec2 param_10 = _9086 + vec2(3.5, 10.5);\n        vec2 param_11 = _9086 + vec2(4.5, 10.5);\n        vec2 param_12 = _9086 + vec2(5.5, 10.5);\n        vec2 param_13 = _9086 + vec2(6.5, 10.5);\n        vec2 param_14 = _9086 + vec2(7.5, 10.5);\n        vec2 param_15 = _9086 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8917)) + (fa_gi_fetch(param_9).xyz * _8921)) + (fa_gi_fetch(param_10).xyz * _8925)) + (fa_gi_fetch(param_11).xyz * _8932)) + (fa_gi_fetch(param_12).xyz * _8939)) + (fa_gi_fetch(param_13).xyz * _8948)) + (fa_gi_fetch(param_14).xyz * _8955)) + (fa_gi_fetch(param_15).xyz * _8968)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8868 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9318;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9318 = _8821.x;\n    }\n    else\n    {\n        _9318 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8816.w * _9318);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _9338 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9346;\n    if (_9338)\n    {\n        _9346 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9346 = _9338;\n    }\n    vec4 _9347;\n    if (_9346)\n    {\n        _9347 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9347 = fa_mesh_fs_params[0];\n    }\n    vec3 _9359 = normalize(_9347.xyz - fa_world_pos);\n    int _9364 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9369 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9369) && (k < 8); k++)\n    {\n        int param = _9364 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9359;\n        vec3 _9394 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9399 = param_3 * left;\n        acc += (_9394 * _9399);\n        left -= _9399;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _10675 = 1.0 - fa_pv_cover;\n    float left = _10675;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_10675 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _10690 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10690;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10731 = vec4(fa_world_pos, 1.0);\n        vec2 _10750 = vec2(dot(fa_mesh_fs_params[26], _10731), dot(fa_mesh_fs_params[27], _10731)) / vec2(max(dot(fa_mesh_fs_params[28], _10731), 9.9999997473787516355514526367188e-05));\n        float _10759;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10759 = (_10750.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10759 = 0.5 - (_10750.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10750.x * 0.5) + 0.5, _10759) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6316 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6324 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6327 = int(_6316);\n    int _6330 = int(_6324);\n    float _6340 = _6324 - float(_6330);\n    int _6395 = (_6327 * 9) + _6330;\n    int _6415 = ((_6327 + 1) * 9) + _6330;\n    return mix(mix(_6391[_6395], _6391[_6395 + 1], _6340), mix(_6391[_6415], _6391[_6415 + 1], _6340), _6316 - float(_6327));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11663 = false;\n    float _11664 = 1.0;\n    float _11665 = 1.0;\n    float _11666 = 1.0;\n    float _11667 = 0.0;\n    float _11668 = 0.0;\n    float _11669 = 0.0;\n    float _11670 = 0.0;\n    float _11672 = 1.0;\n    bool _11673 = false;\n    vec3 _11674 = vec3(0.0);\n    float _11675 = 1.0;\n    float _11676 = 1.0;\n    float _11677 = 1.0;\n    float _11678 = 0.0;\n    float _11679 = 0.0;\n    vec3 _11680 = vec3(1.0, 0.0, 0.0);\n    vec3 _11681 = vec3(0.0, 0.0, 1.0);\n    float _11682 = 1.0;\n    float _11683 = 1.0;\n    bool _11684 = false;\n    float _11685 = 0.0;\n    vec3 _11686 = vec3(1.0, 0.0, 0.0);\n    float _11687 = 0.0;\n    float _11688 = 0.0;\n    vec3 _11689 = vec3(1.0);\n    float _11690 = 0.0;\n    float _6474 = clamp(s.specular, 0.0, 1.0);\n    float _6478 = clamp(s.ior, 1.0, 3.0);\n    bool _6483 = (_6474 != 1.0) || (_6478 != 1.5);\n    bool _6491;\n    if (!_6483)\n    {\n        _6491 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6491 = _6483;\n    }\n    if (_6491)\n    {\n        float _6499 = (_6478 - 1.0) / (_6478 + 1.0);\n        f0 = mix(min(vec3(_6499 * _6499) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6474, s.albedo, vec3(metallic));\n        _11664 = mix(_6474, 1.0, metallic);\n        _11663 = true;\n    }\n    float _6526 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6526 > 0.0)\n    {\n        float _6534 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11667 = _6526;\n        _11668 = _6534;\n        float _6541 = _6534 * _6534;\n        _11669 = _6541;\n        _11670 = _6541 * _6541;\n        float _6553 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11672 = _6553;\n        _11665 = 1.0 - (_6526 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6553, 0.0, 1.0), 5.0))));\n        _11663 = true;\n    }\n    vec3 _6572 = max(s.sheen_color, vec3(0.0));\n    float _6581 = max(_6572.x, max(_6572.y, _6572.z));\n    if (_6581 > 0.0)\n    {\n        float _6589 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11673 = true;\n        _11674 = _6572;\n        _11675 = _6589;\n        _11676 = _6589 * _6589;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6589;\n        float _6606 = fa_sheen_albedo(param, param_1);\n        _11678 = _6606;\n        _11677 = 1.0 - min(_6581 * _6606, 1.0);\n        _11663 = true;\n    }\n    _11666 = _11665 * _11677;\n    float _6625 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6625 != 0.0)\n    {\n        vec3 _6640 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6640;\n        if (dot(_6640, _6640) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6652 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6652.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6652.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6652.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6656 = t;\n        vec3 _6657 = normalize(_6656);\n        t = _6657;\n        vec3 _6682 = normalize((_6657 * cos(s.anisotropy_rotation)) + ((cross(n, _6657) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11680 = _6682;\n        _11681 = cross(n, _6682);\n        float _6692 = roughness * roughness;\n        float _6698 = mix(_6692, 1.0, _6625 * _6625);\n        bool _6700 = _6625 > 0.0;\n        _11682 = _6700 ? _6698 : _6692;\n        _11683 = _6700 ? _6692 : _6698;\n        _11679 = _6625;\n        _11663 = true;\n    }\n    float _6717 = clamp(s.hair, 0.0, 1.0);\n    if (_6717 > 0.0)\n    {\n        vec3 _6732 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6732;\n        if (dot(_6732, _6732) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6743 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6743.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6743.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6743.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6747 = t_1;\n        vec3 _6748 = normalize(_6747);\n        t_1 = _6748;\n        vec3 _6757 = cross(n, _6748) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11686 = normalize((t_1 * s.hair_flow.x) + (_6757 * s.hair_flow.y));\n        }\n        else\n        {\n            _11686 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6757 * sin(s.anisotropy_rotation)));\n        }\n        _11684 = true;\n        _11685 = _6717;\n        _11687 = clamp(s.hair_shift, -1.0, 1.0);\n        _11688 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11689 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11690 = clamp(s.hair_wrap, 0.0, 1.0) * _6717;\n        _11663 = true;\n    }\n    return FaLayers(_11663, _11664, _11665, _11666, _11667, _11668, _11669, _11670, i.world_normal, _11672, _11673, _11674, _11675, _11676, _11677, _11678, _11679, _11680, _11681, _11682, _11683, _11684, _11685, _11686, _11687, _11688, _11689, _11690);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6280 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6283 = _6280.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6283 * _6283, exp2((-9.27999973297119140625) * ndv)) * _6283) + _6280.y)) + _6280.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5715 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5722 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5729 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5735 = dot(bx.xyz, d);\n    float _5739 = dot(by.xyz, d);\n    float _5743 = dot(bz.xyz, d);\n    float _5749;\n    if (_5735 > 9.9999999747524270787835121154785e-07)\n    {\n        _5749 = (1.0 - _5715) / _5735;\n    }\n    else\n    {\n        float _5763;\n        if (_5735 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5763 = ((-1.0) - _5715) / _5735;\n        }\n        else\n        {\n            _5763 = 1000000015047466219876688855040.0;\n        }\n        _5749 = _5763;\n    }\n    float tx = _5749;\n    float _5780;\n    if (_5739 > 9.9999999747524270787835121154785e-07)\n    {\n        _5780 = (1.0 - _5722) / _5739;\n    }\n    else\n    {\n        float _5793;\n        if (_5739 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5793 = ((-1.0) - _5722) / _5739;\n        }\n        else\n        {\n            _5793 = 1000000015047466219876688855040.0;\n        }\n        _5780 = _5793;\n    }\n    float ty = _5780;\n    float _5809;\n    if (_5743 > 9.9999999747524270787835121154785e-07)\n    {\n        _5809 = (1.0 - _5729) / _5743;\n    }\n    else\n    {\n        float _5822;\n        if (_5743 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5822 = ((-1.0) - _5729) / _5743;\n        }\n        else\n        {\n            _5822 = 1000000015047466219876688855040.0;\n        }\n        _5809 = _5822;\n    }\n    float _5834 = tx;\n    float _5837 = (_5834 > 0.0) ? _5834 : 1000000015047466219876688855040.0;\n    tx = _5837;\n    float _5838 = ty;\n    float _5841 = (_5838 > 0.0) ? _5838 : 1000000015047466219876688855040.0;\n    ty = _5841;\n    float _5851 = min(_5837, min(_5841, (_5809 > 0.0) ? _5809 : 1000000015047466219876688855040.0));\n    if (_5851 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5867 = (fa_world_pos + (d * _5851)) - posw.xyz;\n    vec3 _5872;\n    if (dot(_5867, _5867) > 1.0000000133514319600180897396058e-10)\n    {\n        _5872 = normalize(_5867);\n    }\n    else\n    {\n        _5872 = d;\n    }\n    return _5872;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5548;\n    if (lv == 0)\n    {\n        _5548 = 0.0;\n    }\n    else\n    {\n        _5548 = res + 2.0;\n    }\n    float _5558;\n    if (lv == 0)\n    {\n        _5558 = 0.0;\n    }\n    else\n    {\n        _5558 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5548, _5558)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5604;\n    if (res > 64.5)\n    {\n        _5604 = 5.0;\n    }\n    else\n    {\n        _5604 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5619 = clamp(rough, 0.0, 1.0) * (_5604 - 1.0);\n    int _5626 = int(min(floor(_5619), _5604 - 2.0));\n    float _5631 = _5619 - float(_5626);\n    vec3 param = d;\n    vec2 _5635 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5626;\n    vec2 param_4 = _5635;\n    vec3 _5645 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5631 < 0.00200000009499490261077880859375)\n    {\n        return _5645;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5626 + 1;\n    vec2 param_8 = _5635;\n    return mix(_5645, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5631));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5898 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5902 = _5898 > 0.0005000000237487256526947021484375;\n    bool _5908;\n    if (_5902)\n    {\n        _5908 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5908 = _5902;\n    }\n    if (_5908)\n    {\n        float _5914 = rough * rough;\n        float _5943 = 0.60000002384185791015625 * _5914;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5914)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5943, 0.0500000007450580596923828125 + _5943, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5914 * 0.60000002384185791015625)) * _5898;\n    }\n    vec4 _6007;\n    vec4 _6028;\n    vec4 _6042;\n    vec4 _6056;\n    vec4 _6070;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5898;\n        bool _5997;\n        if (_5902)\n        {\n            _5997 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5997 = _5902;\n        }\n        bool run = _5997;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6007 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6007 = fa_mesh_fs_params[47];\n            }\n            origin = _6007.xy;\n            res = _6007.z;\n            wgt = _6007.w;\n            run = _6007.w > 0.0;\n            if (t == 1)\n            {\n                _6028 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6028 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6042 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6042 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6056 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6056 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6070 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6070 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6028;\n                vec4 param_2 = _6042;\n                vec4 param_3 = _6056;\n                vec4 param_4 = _6070;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6836 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6836, _6836) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6836), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6864;\n            if (L.aniso >= 0.0)\n            {\n                _6864 = L.b;\n            }\n            else\n            {\n                _6864 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6864, v), _6864), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6895 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6895.x) + (vec3(L.f90) * _6895.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6965 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6965.x) + _6965.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7016 = clamp(s.metallic, 0.0, 1.0);\n    float _7020 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _7031 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _7031;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _7016;\n    float param_5 = _7020;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_7016));\n    FaLayers _7048 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7048;\n    vec3 param_8 = _7031;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _7020;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7342;\n    if (fa_lm.z > 0.5)\n    {\n        _7342 = 0.0;\n    }\n    else\n    {\n        _7342 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7355 = _7342 < 1.0;\n    bool _7361;\n    if (_7355)\n    {\n        int param = li;\n        _7361 = fa_light_baked(param);\n    }\n    else\n    {\n        _7361 = _7355;\n    }\n    return _7361 ? _7342 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _905 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _918 = (c - (ru * hx)) - p;\n        vec3 _924 = ru * (2.0 * hx);\n        float _930 = max(dot(_924, _924), 9.9999999392252902907785028219223e-09);\n        float _934 = dot(_918, _924);\n        float t = clamp((-_934) / _930, 0.0, 1.0);\n        if (_905)\n        {\n            float _949 = dot(r, _924);\n            float _955 = _930 - (_949 * _949);\n            if (abs(_955) > (9.9999997473787516355514526367188e-06 * _930))\n            {\n                t = clamp(((dot(r, _918) * _949) - _934) / _955, 0.0, 1.0);\n            }\n        }\n        return (p + _918) + (_924 * t);\n    }\n    vec3 q = p;\n    float _987 = dot(r, axis);\n    bool _995;\n    if (_905)\n    {\n        _995 = abs(_987) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _995 = _905;\n    }\n    if (_995)\n    {\n        float _1005 = dot(c - p, axis) / _987;\n        if (_1005 > 0.0)\n        {\n            q = p + (r * _1005);\n        }\n    }\n    vec3 _1018 = q - c;\n    vec2 xy = vec2(dot(_1018, ru), dot(_1018, uu));\n    if (shape > 0.5)\n    {\n        float _1033 = length(xy);\n        if (_1033 > hx)\n        {\n            xy *= (hx / _1033);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _825 = dot(d, right);\n    float _829 = dot(d, up);\n    float _840;\n    if (((_825 * _825) + (_829 * _829)) > 1.0000000133514319600180897396058e-10)\n    {\n        _840 = atan(_829, _825) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _840 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_840 - floor(_840)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _601 = abs(d);\n    float _603 = _601.x;\n    float _605 = _601.y;\n    bool _606 = _603 >= _605;\n    bool _614;\n    if (_606)\n    {\n        _614 = _603 >= _601.z;\n    }\n    else\n    {\n        _614 = _606;\n    }\n    int _615;\n    if (_614)\n    {\n        _615 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _629;\n        if (_605 >= _601.z)\n        {\n            _629 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _629 = (d.z > 0.0) ? 4 : 5;\n        }\n        _615 = _629;\n    }\n    return _615;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1071 = fa_light_base(param);\n    bool _1075 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1071;\n    vec4 _1079 = fa_light_texel(param_1);\n    int param_2 = _1071 + 1;\n    vec4 _1084 = fa_light_texel(param_2);\n    float _1087 = _1084.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1098 = _1075 && (_1087 > 2.5);\n    fa_light_is_area = _1098;\n    bool _1100 = _1087 < 0.5;\n    vec3 l;\n    if (_1100)\n    {\n        l = normalize(_1079.xyz);\n        if (_1075)\n        {\n            int param_3 = _1071 + 6;\n            vec4 _1114 = fa_light_texel(param_3);\n            if (_1114.z > 0.5)\n            {\n                int param_4 = _1071 + 4;\n                vec4 _1124 = fa_light_texel(param_4);\n                int param_5 = _1071 + 5;\n                vec4 _1129 = fa_light_texel(param_5);\n                vec2 param_6 = _1114.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1124.xyz) * _1124.w, (-dot(world_pos, _1129.xyz)) * _1129.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1159 = _1079.xyz;\n        vec3 _1161 = _1159 - world_pos;\n        vec3 to_light = _1161;\n        float _1164 = length(_1161);\n        float reach = _1164;\n        bool front = true;\n        if (_1098)\n        {\n            int param_8 = _1071 + 7;\n            reach = max(_1164 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1071 + 4;\n            vec4 _1188 = fa_light_texel(param_9);\n            int param_10 = _1071 + 5;\n            vec4 _1193 = fa_light_texel(param_10);\n            int param_11 = _1071 + 6;\n            vec4 _1198 = fa_light_texel(param_11);\n            float _1199 = _1198.w;\n            int param_12 = _1071 + 2;\n            vec3 _1206 = normalize(fa_light_texel(param_12).xyz);\n            bool _1208 = _1199 > 1.5;\n            bool _1216;\n            if (!_1208)\n            {\n                _1216 = dot(_1206, to_light) < 0.0;\n            }\n            else\n            {\n                _1216 = _1208;\n            }\n            front = _1216;\n            vec3 r = vec3(0.0);\n            bool _1222 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1233;\n            if (_1222)\n            {\n                _1233 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1233 = _1222;\n            }\n            vec4 _1234;\n            if (_1233)\n            {\n                _1234 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1234 = fa_mesh_fs_params[0];\n            }\n            vec3 _1247 = _1234.xyz - world_pos;\n            bool _1251 = dot(n, n) > 0.5;\n            bool _1259;\n            if (_1251)\n            {\n                _1259 = dot(_1247, _1247) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1259 = _1251;\n            }\n            if (_1259)\n            {\n                r = reflect(-normalize(_1247), normalize(n));\n            }\n            vec3 param_13 = _1159;\n            vec3 param_14 = _1206;\n            vec3 param_15 = _1188.xyz;\n            vec3 param_16 = _1193.xyz;\n            float param_17 = _1188.w;\n            float param_18 = _1193.w;\n            float param_19 = _1199;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1295 = length(to_light);\n        dist = _1295;\n        l = to_light / vec3(max(_1295, 9.9999997473787516355514526367188e-05));\n        float _1309 = reach / max(_1079.w, 0.001000000047497451305389404296875);\n        float _1315 = clamp(1.0 - (_1309 * _1309), 0.0, 1.0);\n        float _1317;\n        if (front)\n        {\n            _1317 = _1315 * _1315;\n        }\n        else\n        {\n            _1317 = 0.0;\n        }\n        atten = _1317;\n        bool _1328 = _1087 < 2.5;\n        if ((_1087 > 1.5) && _1328)\n        {\n            int param_22 = _1071 + 2;\n            vec4 _1336 = fa_light_texel(param_22);\n            float _1346 = _1336.w;\n            int param_23 = _1071 + 3;\n            vec4 _1351 = fa_light_texel(param_23);\n            float _1352 = _1351.x;\n            float cos_inner = _1352;\n            if (_1352 > 1.5)\n            {\n                cos_inner = mix(_1346, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1346, cos_inner, dot(-l, normalize(_1336.xyz)));\n        }\n        if (_1075 && (_1087 < 1.5))\n        {\n            int param_24 = _1071 + 6;\n            vec4 _1376 = fa_light_texel(param_24);\n            if (_1376.z > 0.5)\n            {\n                vec3 _1384 = -to_light;\n                int param_25 = _1071 + 4;\n                int param_26 = _1071 + 5;\n                vec3 _1398 = fa_light_texel(param_25).xyz;\n                vec3 _1402 = fa_light_texel(param_26).xyz;\n                vec3 _1411 = vec3(dot(_1384, _1398), dot(_1384, _1402), dot(_1384, cross(_1398, _1402)));\n                vec3 param_27 = _1411;\n                int _1415 = fa_cube_face(param_27);\n                int param_28 = _1415;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1442 = vec2(dot(_1411, cross(param_29, param_30)), dot(_1411, param_30)) / vec2(max(dot(_1411, param_29), 9.9999997473787516355514526367188e-05));\n                int _1446 = _1415 / 3;\n                vec2 param_31 = _1376.xy + (vec2(float(_1415 - (_1446 * 3)), float(_1446)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1442.x), 0.5 - (0.5 * _1442.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1071 + 7;\n            vec4 _1476 = fa_light_texel(param_33);\n            if (_1476.z > 0.5)\n            {\n                int param_34 = _1071 + 2;\n                int param_35 = _1071 + 4;\n                int param_36 = _1071 + 5;\n                vec2 param_37 = _1476.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1075 && _1328)\n            {\n                int param_42 = _1071 + 6;\n                vec4 _1523 = fa_light_texel(param_42);\n                int param_43 = _1071 + 7;\n                vec4 _1528 = fa_light_texel(param_43);\n                bool _1531 = _1523.z > 0.5;\n                bool _1538;\n                if (!_1531)\n                {\n                    _1538 = _1528.z > 0.5;\n                }\n                else\n                {\n                    _1538 = _1531;\n                }\n                if (_1538)\n                {\n                    int param_44 = _1071 + 2;\n                    vec4 _1545 = fa_light_texel(param_44);\n                    vec3 _1549 = normalize(_1545.xyz);\n                    int param_45 = _1071 + 4;\n                    vec4 _1554 = fa_light_texel(param_45);\n                    int param_46 = _1071 + 5;\n                    vec4 _1559 = fa_light_texel(param_46);\n                    if (_1531)\n                    {\n                        vec3 _1567 = -to_light;\n                        float _1574 = _1545.w;\n                        float _1590 = 0.5 / max(dot(_1567, _1549) * (sqrt(max(1.0 - (_1574 * _1574), 0.0)) / max(_1574, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1523.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1567, _1554.xyz) * _1590), 0.5 - (dot(_1567, _1559.xyz) * _1590));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1528.z > 0.5)\n                    {\n                        vec2 param_49 = _1528.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1549;\n                        vec3 param_52 = _1554.xyz;\n                        vec3 param_53 = _1559.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11651 = _1084.xyz * atten;\n    if (_1075)\n    {\n        _11651 *= fa_light_tint;\n    }\n    int _1658;\n    if (_1100)\n    {\n        _1658 = 0;\n    }\n    else\n    {\n        _1658 = ((_1087 > 1.5) && (_1087 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11651, atten, 1.0, dist, _1658);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5019 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5022 = _5019.w > 0.5;\n    bool _5032;\n    if (_5022)\n    {\n        _5032 = abs(d - _5019.x) <= tol;\n    }\n    else\n    {\n        _5032 = _5022;\n    }\n    if (_5032)\n    {\n        best = min(best, mod(floor(_5019.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3249 = int(face.y + 0.5);\n    int _3260 = 32 >> _3249;\n    int _3263 = 32 >> ((want < _3249) ? _3249 : want);\n    int n = _3263;\n    vec2 _3275 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3287 = ivec2(clamp(floor(_3275 * float(_3263)), vec2(0.0), vec2(float(_3263 - 1))));\n    ivec2 page = _3287;\n    int _3305 = (((((_3260 * _3260) - (_3263 * _3263)) * 4) / 3) + (_3287.y * _3263)) + _3287.x;\n    int param = int(face.x + 0.5) + (_3305 >> 2);\n    vec4 _3315 = fa_light_texel(param);\n    int _3318 = _3305 & 3;\n    float _3322;\n    if (_3318 == 0)\n    {\n        _3322 = _3315.x;\n    }\n    else\n    {\n        float _3330;\n        if (_3318 == 1)\n        {\n            _3330 = _3315.y;\n        }\n        else\n        {\n            float _3338;\n            if (_3318 == 2)\n            {\n                _3338 = _3315.z;\n            }\n            else\n            {\n                _3338 = _3315.w;\n            }\n            _3330 = _3338;\n        }\n        _3322 = _3330;\n    }\n    if (_3322 < 0.5)\n    {\n        return -1;\n    }\n    int _3357 = int(_3322 + 0.5);\n    int _3361 = (_3357 >> 14) & 15;\n    int _3363 = 32 >> _3361;\n    n = _3363;\n    float _3366 = float(_3363);\n    page = ivec2(clamp(floor(_3275 * _3366), vec2(0.0), vec2(float(_3363 - 1))));\n    int _3378 = (_3357 & 16383) - 1;\n    int _3383 = int(fa_shadows[44].w + 0.5);\n    float _3394 = ((2.0 * face.z) * q.z) / (_3366 * 128.0);\n    float _3399;\n    if (biases.y > 0.0)\n    {\n        _3399 = biases.y;\n    }\n    else\n    {\n        _3399 = 1.5 * _3394;\n    }\n    vec3 _3413 = q + (dq * _3399);\n    float _3421 = _3413.z;\n    int _3441 = _3378 / _3383;\n    vec2 _3451 = vec2(float(_3378 - (_3441 * _3383)), float(_3441)) * 136.0;\n    uv = ((_3451 + vec2(4.0)) + clamp(((((_3413.xy / vec2((2.0 * face.z) * max(_3421, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3451 + vec2(0.5)) / fa_shadows[46].xy, (_3451 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3481;\n    if (biases.x > 0.0)\n    {\n        _3481 = biases.x;\n    }\n    else\n    {\n        _3481 = 1.5 * _3394;\n    }\n    z = vec4(_3421 - (_3481 * (1.0 + (0.5 * biases.z))), _3394, (_3394 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3357 >> 18);\n    return _3361;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2461 = fa_shadow_depth(param, param_1);\n    float _2465;\n    if (conv.x < 0.5)\n    {\n        _2465 = _2461;\n    }\n    else\n    {\n        _2465 = (conv.y * conv.z) / (conv.z - (_2461 * (conv.z - conv.y)));\n    }\n    return _2465;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2363;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2363 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2363 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2363, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2511 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2517 = vec2(cos(_2511), sin(_2511));\n    vec2 dir = _2517;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2526;\n        if (k < 0.0)\n        {\n            _2526 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2526 = k;\n        }\n        float _2549 = clamp((_2526 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2567 = sqrt((float(i) + 0.5) * 0.0625) * _2549;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2567));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2581 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2581 < (zr - (_2567 * plane)))\n            {\n                sum += _2581;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2609 = sum / cnt;\n        float _2619;\n        if (k < 0.0)\n        {\n            _2619 = (-k) / max(_2609, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2619 = k;\n        }\n        fa_shadow_want = ((max(zr - _2609, 0.0) * unit) * _2619) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2517;\n    }\n    float lit = 0.0;\n    int _2653 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2653; i_1++)\n    {\n        float _2672 = sqrt((float(i_1) + 0.5) / float(_2653)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2672));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2672 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2653);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3515 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3522;\n    if (!_3515)\n    {\n        _3522 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3522 = _3515;\n    }\n    if (_3522)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3535 = fa_light_texel(param);\n    float _3536 = _3535.x;\n    if (_3536 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3545 = int(_3536 + 0.5);\n    int param_1 = _3545;\n    vec4 _3549 = fa_light_texel(param_1);\n    int param_2 = _3545 + 1;\n    vec4 _3554 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3557 = _3549.y;\n    if (_3557 > 0.0)\n    {\n        float _3574 = 1.0 - smoothstep(0.75 * _3557, _3557, length(world - fa_shadows[27].xyz));\n        fade = _3574;\n        if (_3574 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3582 = _3549.x;\n    bool _3583 = _3582 > 2.5;\n    int face = 0;\n    bool _3587 = _3582 > 3.5;\n    bool _3599;\n    if (!_3587)\n    {\n        bool _3592 = !_3583;\n        bool _3598;\n        if (_3592)\n        {\n            _3598 = _3582 > 1.5;\n        }\n        else\n        {\n            _3598 = _3592;\n        }\n        _3599 = _3598;\n    }\n    else\n    {\n        _3599 = _3587;\n    }\n    if (_3599)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3613 = clamp(dot(n, l), 0.0, 1.0);\n    float _3619 = sqrt(1.0 - (_3613 * _3613));\n    int _3624 = int(_3549.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3583)\n    {\n        int param_4 = _3545 + 2;\n        vec4 _3643 = fa_light_texel(param_4);\n        int param_5 = (_3545 + 3) + face;\n        vec4 _3650 = fa_light_texel(param_5);\n        if (_3650.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3661 = world - lpos;\n        vec3 axis;\n        if (_3587)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3661;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3619;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3545 + 4;\n            vec3 _3691 = fa_light_texel(param_12).xyz;\n            int param_13 = _3545 + 5;\n            vec3 _3697 = fa_light_texel(param_13).xyz;\n            int param_14 = _3545 + 6;\n            vec3 _3703 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3661, _3691), dot(_3661, _3697), dot(_3661, _3703));\n            vec3 _3723 = vec3(dot(n, _3691), dot(n, _3697), dot(n, _3703));\n            axis = _3723;\n            dq = _3723 * _3619;\n        }\n        planes = _3643.xy;\n        bool _3733 = q.z < _3643.x;\n        bool _3742;\n        if (!_3733)\n        {\n            _3742 = q.z > planes.y;\n        }\n        else\n        {\n            _3742 = _3733;\n        }\n        bool _3755;\n        if (!_3742)\n        {\n            _3755 = abs(q.x) > (_3643.w * q.z);\n        }\n        else\n        {\n            _3755 = _3742;\n        }\n        bool _3768;\n        if (!_3755)\n        {\n            _3768 = abs(q.y) > (_3643.w * q.z);\n        }\n        else\n        {\n            _3768 = _3755;\n        }\n        if (_3768)\n        {\n            return 1.0;\n        }\n        float _3775 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3554.xy, min(sqrt(1.0 - (_3775 * _3775)) / max(abs(dot(n, _3661)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3650.xy, _3643.w, 0.0);\n        int _3848 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3643.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3554.z)), int(_3650.z + 0.5), 5);\n        own = _3848;\n        bool _3853 = (_3624 == 2) && (_3848 < 5);\n        wide = _3853;\n        tries = _3853 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3862 = (_3545 + 2) + (face * 6);\n        int param_15 = _3862;\n        int param_16 = _3862 + 1;\n        int param_17 = _3862 + 3;\n        vec4 _3876 = fa_light_texel(param_17);\n        int param_18 = _3862 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3862 + 5;\n        vec4 _3885 = fa_light_texel(param_19);\n        float _3897 = _3885.x * max(dot(_3876, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3914 = clamp(dot(n, _3876.xyz), -1.0, 1.0);\n        float _3933 = min(sqrt(1.0 - (_3914 * _3914)) / max(abs(dot(n, world - lpos)) / max(dot(_3876, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3936 = _3554.y;\n        float _3938;\n        if (_3936 > 0.0)\n        {\n            _3938 = _3936;\n        }\n        else\n        {\n            _3938 = 1.5 * _3897;\n        }\n        vec4 _3958 = vec4(world + (n * (_3938 * _3619)), 1.0);\n        float _3962 = dot(_3876, _3958);\n        if (_3962 < _3885.y)\n        {\n            return 1.0;\n        }\n        vec2 _3979 = vec2(dot(fa_light_texel(param_15), _3958), dot(fa_light_texel(param_16), _3958)) / vec2(_3962);\n        uv = _3979;\n        bool _3984 = _3979.x < rect.x;\n        bool _3993;\n        if (!_3984)\n        {\n            _3993 = uv.x > rect.z;\n        }\n        else\n        {\n            _3993 = _3984;\n        }\n        bool _4002;\n        if (!_3993)\n        {\n            _4002 = uv.y < rect.y;\n        }\n        else\n        {\n            _4002 = _3993;\n        }\n        bool _4011;\n        if (!_4002)\n        {\n            _4011 = uv.y > rect.w;\n        }\n        else\n        {\n            _4011 = _4002;\n        }\n        if (_4011)\n        {\n            return 1.0;\n        }\n        float _4017 = _3554.x;\n        float _4019;\n        if (_4017 > 0.0)\n        {\n            _4019 = _4017;\n        }\n        else\n        {\n            _4019 = 1.5 * _3897;\n        }\n        z = vec4(_3962 - (_4019 * (1.0 + (0.5 * _3933))), _3897, (_3897 * min(_3933, 3.0)) * 0.5, 0.0);\n        planes = _3885.yz;\n    }\n    float s = -1.0;\n    int _4059;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4091;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3583)\n        {\n            if (wide)\n            {\n                _4059 = min((own + 2), 5);\n            }\n            else\n            {\n                _4059 = own;\n            }\n            int param_20 = _4059;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4080 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4080;\n            if (_4080 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4091 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4091 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3624;\n        float param_37 = _3549.w;\n        float param_38 = _4091;\n        float _4134 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4134 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4134;\n        if (_3583)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4154;\n    if (s < 0.0)\n    {\n        _4154 = 1.0;\n    }\n    else\n    {\n        _4154 = mix(1.0, s, fade);\n    }\n    return _4154;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5052 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5058;\n    if (_5052)\n    {\n        _5058 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5058 = _5052;\n    }\n    bool _5064;\n    if (_5058)\n    {\n        _5064 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5064 = _5058;\n    }\n    if (_5064)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5076 = fa_light_texel(param);\n        float _5077 = _5076.z;\n        if (_5077 > 0.5)\n        {\n            traced = true;\n            float _5090 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5096 = ((0.00200000009499490261077880859375 * _5090) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5102 = vec4(world, 1.0);\n            float _5107 = dot(fa_mesh_fs_params[28], _5102);\n            if (_5107 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5124 = vec2(dot(fa_mesh_fs_params[26], _5102), dot(fa_mesh_fs_params[27], _5102)) / vec2(_5107);\n                float _5129 = (_5124.x * 0.5) + 0.5;\n                float _5133;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5133 = (_5124.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5133 = 0.5 - (_5124.y * 0.5);\n                }\n                bool _5149 = _5129 >= 0.0;\n                bool _5155;\n                if (_5149)\n                {\n                    _5155 = _5129 < 1.0;\n                }\n                else\n                {\n                    _5155 = _5149;\n                }\n                bool _5161;\n                if (_5155)\n                {\n                    _5161 = _5133 >= 0.0;\n                }\n                else\n                {\n                    _5161 = _5155;\n                }\n                bool _5167;\n                if (_5161)\n                {\n                    _5167 = _5133 < 1.0;\n                }\n                else\n                {\n                    _5167 = _5161;\n                }\n                if (_5167)\n                {\n                    ivec2 _5174 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5185 = clamp(ivec2(vec2(_5129, _5133) * fa_mesh_fs_params[24].zw), ivec2(0), _5174 - ivec2(1));\n                    float _5189;\n                    if (_5077 < 1.5)\n                    {\n                        _5189 = 1.0;\n                    }\n                    else\n                    {\n                        _5189 = (_5077 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5204 = texelFetch(fa_screen_tex_fa_shadow_smp, _5185, 0);\n                    bool _5207 = _5204.w > 0.5;\n                    bool _5217;\n                    if (_5207)\n                    {\n                        _5217 = abs(_5090 - _5204.x) <= _5096;\n                    }\n                    else\n                    {\n                        _5217 = _5207;\n                    }\n                    if (_5217)\n                    {\n                        best = mod(floor(_5204.z / _5189), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5185 + ivec2(-1);\n                        ivec2 param_2 = _5174;\n                        float param_3 = _5090;\n                        float param_4 = _5096;\n                        float param_5 = _5189;\n                        float param_6 = best;\n                        float _5242 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5242;\n                        ivec2 param_7 = _5185 + ivec2(0, -1);\n                        ivec2 param_8 = _5174;\n                        float param_9 = _5090;\n                        float param_10 = _5096;\n                        float param_11 = _5189;\n                        float param_12 = _5242;\n                        float _5257 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5257;\n                        ivec2 param_13 = _5185 + ivec2(1, -1);\n                        ivec2 param_14 = _5174;\n                        float param_15 = _5090;\n                        float param_16 = _5096;\n                        float param_17 = _5189;\n                        float param_18 = _5257;\n                        float _5272 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5272;\n                        ivec2 param_19 = _5185 + ivec2(-1, 0);\n                        ivec2 param_20 = _5174;\n                        float param_21 = _5090;\n                        float param_22 = _5096;\n                        float param_23 = _5189;\n                        float param_24 = _5272;\n                        float _5287 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5287;\n                        ivec2 param_25 = _5185 + ivec2(1, 0);\n                        ivec2 param_26 = _5174;\n                        float param_27 = _5090;\n                        float param_28 = _5096;\n                        float param_29 = _5189;\n                        float param_30 = _5287;\n                        float _5302 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5302;\n                        ivec2 param_31 = _5185 + ivec2(-1, 1);\n                        ivec2 param_32 = _5174;\n                        float param_33 = _5090;\n                        float param_34 = _5096;\n                        float param_35 = _5189;\n                        float param_36 = _5302;\n                        float _5317 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5317;\n                        ivec2 param_37 = _5185 + ivec2(0, 1);\n                        ivec2 param_38 = _5174;\n                        float param_39 = _5090;\n                        float param_40 = _5096;\n                        float param_41 = _5189;\n                        float param_42 = _5317;\n                        float _5332 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5332;\n                        ivec2 param_43 = _5185 + ivec2(1);\n                        ivec2 param_44 = _5174;\n                        float param_45 = _5090;\n                        float param_46 = _5096;\n                        float param_47 = _5189;\n                        float param_48 = _5332;\n                        float _5347 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5347;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5350 = !traced;\n    bool _5357;\n    if (!_5350)\n    {\n        _5357 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5357 = _5350;\n    }\n    if (_5357)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5370 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5370;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2402;\n    if (i == 0)\n    {\n        _2402 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2420;\n        if (i == 1)\n        {\n            _2420 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2428;\n            if (i == 2)\n            {\n                _2428 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2428 = fa_shadows[24].w;\n            }\n            _2420 = _2428;\n        }\n        _2402 = _2420;\n    }\n    return _2402;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2718 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2723 = clamp(dot(n, l), 0.0, 1.0);\n    float _2729 = sqrt(1.0 - (_2723 * _2723));\n    float _2737 = min(_2729 / max(_2723, 0.20000000298023223876953125), 4.0);\n    float _2742;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2742 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2742 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2767 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2742 * _2729)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2767.xy;\n    z = vec4(0.0);\n    float _2775 = _2767.x;\n    bool _2778 = _2775 < rect.x;\n    bool _2787;\n    if (!_2778)\n    {\n        _2787 = _2775 > rect.z;\n    }\n    else\n    {\n        _2787 = _2778;\n    }\n    bool _2796;\n    if (!_2787)\n    {\n        _2796 = _2767.y < rect.y;\n    }\n    else\n    {\n        _2796 = _2787;\n    }\n    bool _2805;\n    if (!_2796)\n    {\n        _2805 = _2767.y > rect.w;\n    }\n    else\n    {\n        _2805 = _2796;\n    }\n    bool _2812;\n    if (!_2805)\n    {\n        _2812 = _2767.z > 1.0;\n    }\n    else\n    {\n        _2812 = _2805;\n    }\n    if (_2812)\n    {\n        return false;\n    }\n    float _2821;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2821 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2821 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2767.z - ((_2821 * (1.0 + (0.5 * _2737))) / _2718), fa_shadows[ci * 1 + 20].x, _2718, ((fa_shadows[ci * 1 + 20].x * min(_2737, 3.0)) * 0.5) / _2718);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2871 = fa_vsm_texel(param);\n    int _2874 = entry & 3;\n    float _2877;\n    if (_2874 == 0)\n    {\n        _2877 = _2871.x;\n    }\n    else\n    {\n        float _2885;\n        if (_2874 == 1)\n        {\n            _2885 = _2871.y;\n        }\n        else\n        {\n            float _2893;\n            if (_2874 == 2)\n            {\n                _2893 = _2871.z;\n            }\n            else\n            {\n                _2893 = _2871.w;\n            }\n            _2885 = _2893;\n        }\n        _2877 = _2885;\n    }\n    return _2877;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2920 = 0.125 * exp2(float(level));\n    float _2926 = exp2(float(got - level));\n    float _2949 = _2920 * _2926;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2920)) + vec2(0.5))) / vec2(_2926)) * _2949), _2949, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2968 = 0.125 * exp2(float(level));\n    vec2 _2977 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2968));\n    float _2979 = _2977.x;\n    bool _2980 = _2979 < 0.0;\n    bool _2987;\n    if (!_2980)\n    {\n        _2987 = _2977.y < 0.0;\n    }\n    else\n    {\n        _2987 = _2980;\n    }\n    bool _2994;\n    if (!_2987)\n    {\n        _2994 = _2979 >= 64.0;\n    }\n    else\n    {\n        _2994 = _2987;\n    }\n    bool _3001;\n    if (!_2994)\n    {\n        _3001 = _2977.y >= 64.0;\n    }\n    else\n    {\n        _3001 = _2994;\n    }\n    if (_3001)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3017 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2977)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3017.y * 64) + _3017.x;\n    float _3029 = fa_vsm_entry(param, param_1);\n    if (_3029 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3041 = (int(_3029 + 0.5) >> 14) & 15;\n    if (_3041 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3041;\n        vec2 param_4 = _2977;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3029);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2977 * _2968), _2968, _3029);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3078 = int(found.w + 0.5);\n    int _3086 = (_3078 & 16383) - 1;\n    int _3092 = int(fa_shadows[44].w + 0.5);\n    float _3096 = found.z * 0.0078125;\n    float _3101;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3101 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3101 = found.z * 0.01171875;\n    }\n    float _3114 = _3101 * b.z;\n    int _3140 = _3086 / _3092;\n    vec2 _3151 = vec2(float(_3086 - (_3140 * _3092)), float(_3140)) * 136.0;\n    uv = ((_3151 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3114)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3151 + vec2(0.5)) / fa_shadows[46].xy, (_3151 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3185 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3190;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3190 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3190 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3114)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3190 * (1.0 + (0.5 * b.w))) / _3185), _3096, _3185, ((_3096 * min(b.w, 3.0)) * 0.5) / _3185);\n    fa_vsm_fresh = float(_3078 >> 18);\n    return (_3078 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4174 = int(fa_shadows[25].x + 0.5);\n    if (_4174 < 1)\n    {\n        return 1.0;\n    }\n    bool _4183 = fa_shadows[29].y > 0.5;\n    float _4193 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4196;\n    if (_4183)\n    {\n        _4196 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4174 - 1;\n        _4196 = fa_shadow_split_at(param);\n    }\n    if (_4193 > _4196)\n    {\n        return 1.0;\n    }\n    int _4218 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4183)\n    {\n        int _4235 = int(fa_shadows[45].w + 0.5);\n        float _4250 = log2(max(((fa_shadows[45].x * _4193) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4255 = clamp(int(floor(_4250)), 0, _4235);\n        own = _4255;\n        if (((fa_shadows[25].y > 0.0) && (_4250 > 0.0)) && (_4255 < _4235))\n        {\n            t = clamp((fract(_4250) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4280 = (_4218 == 2) && (own < _4235);\n        wide = _4280;\n        int _4282;\n        if (_4280)\n        {\n            _4282 = min((own + 2), _4235);\n        }\n        else\n        {\n            _4282 = own;\n        }\n        m = _4282;\n        end = _4235 + 1;\n        tries = _4235 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4298 = _4174 > 1;\n        bool _4305;\n        if (_4298)\n        {\n            _4305 = _4193 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4305 = _4298;\n        }\n        if (_4305)\n        {\n            m = 1;\n        }\n        bool _4309 = _4174 > 2;\n        bool _4316;\n        if (_4309)\n        {\n            _4316 = _4193 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4316 = _4309;\n        }\n        if (_4316)\n        {\n            m = 2;\n        }\n        bool _4320 = _4174 > 3;\n        bool _4327;\n        if (_4320)\n        {\n            _4327 = _4193 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4327 = _4320;\n        }\n        if (_4327)\n        {\n            m = 3;\n        }\n        int _4331 = min(_4174, 4);\n        end = _4331;\n        tries = _4331;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4183)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4367 = clamp(dot(n, l), 0.0, 1.0);\n        float _4373 = sqrt(1.0 - (_4367 * _4367));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4373, min(_4373 / max(_4367, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4466;\n    int _4537;\n    float _4565;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4183)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4420 = fa_vsm_page_at(param_1, param_2);\n            float _4422 = _4420.w;\n            bool _4423 = _4422 >= 0.0;\n            has = _4423;\n            none = (_4422 > (-1.5)) && (!_4423);\n            if (_4423)\n            {\n                vec4 param_3 = _4420;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4443 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4443;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4459 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4459;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4466 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4466 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4218;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4466;\n            float _4508 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4508;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4537 = end;\n            }\n            else\n            {\n                _4537 = m + 1;\n            }\n            m = _4537;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4183)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4565 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4565 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4584 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4565, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4193 - (fa_shadow_split_at(param_29) - _4584)) / _4584, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4183)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4183)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4633 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4193 - (fa_shadows[24].x - _4633)) / _4633, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4654;\n        if ((found + 1) < _4174)\n        {\n            _4654 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4654 = 1.0;\n        }\n        s = mix(s, _4654, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4826 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4832;\n    if (_4826)\n    {\n        _4832 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4832 = _4826;\n    }\n    if (_4832)\n    {\n        float _4846 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4854 = vec4(fa_world_pos, 1.0);\n        float _4860 = dot(fa_mesh_fs_params[28], _4854);\n        if (_4860 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4879 = vec2(dot(fa_mesh_fs_params[26], _4854), dot(fa_mesh_fs_params[27], _4854)) / vec2(_4860);\n            float _4884 = (_4879.x * 0.5) + 0.5;\n            float _4888;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4888 = (_4879.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4888 = 0.5 - (_4879.y * 0.5);\n            }\n            bool _4904 = _4884 >= 0.0;\n            bool _4910;\n            if (_4904)\n            {\n                _4910 = _4884 < 1.0;\n            }\n            else\n            {\n                _4910 = _4904;\n            }\n            bool _4916;\n            if (_4910)\n            {\n                _4916 = _4888 >= 0.0;\n            }\n            else\n            {\n                _4916 = _4910;\n            }\n            bool _4922;\n            if (_4916)\n            {\n                _4922 = _4888 < 1.0;\n            }\n            else\n            {\n                _4922 = _4916;\n            }\n            if (_4922)\n            {\n                vec4 _4947 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4884, _4888) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4950 = _4947.w > 0.5;\n                bool _4966;\n                if (_4950)\n                {\n                    _4966 = abs(_4846 - _4947.x) <= (((0.00200000009499490261077880859375 * _4846) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4966 = _4950;\n                }\n                if (_4966)\n                {\n                    rt_hit = true;\n                    rt_vis = _4947.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4973 = !rt_hit;\n    bool _4980;\n    if (!_4973)\n    {\n        _4980 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4980 = _4973;\n    }\n    if (_4980)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4989 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4989;\n    }\n    if (rt_hit)\n    {\n        float _4996;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4996 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4996 = rt_vis;\n        }\n        return _4996;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7069 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7076;\n    if (!_7069)\n    {\n        _7076 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7076 = _7069;\n    }\n    if (_7076)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7089 = fa_light_texel(param);\n    float _7090 = _7089.y;\n    float len = _7090;\n    if (_7090 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7100 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7108;\n    if (_7100)\n    {\n        _7108 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7108 = _7100;\n    }\n    vec4 _7109;\n    if (_7108)\n    {\n        _7109 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7109 = fa_mesh_fs_params[0];\n    }\n    float _7120 = length(world - _7109.xyz);\n    float _7129 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7120);\n    if (_7129 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7135 = len;\n    float _7138 = min(_7135, 0.89999997615814208984375 * dist);\n    len = _7138;\n    float _7143 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7120);\n    float _7148 = _7143 + (0.5 * _7138);\n    vec3 _7154 = world + (gn * _7143);\n    float _7156 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7217;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7171 = (float(k) + _7156) * 0.083333335816860198974609375;\n        vec3 _7179 = _7154 + (l * (_7171 * len));\n        vec4 _7185 = vec4(_7179, 1.0);\n        float _7190 = dot(fa_mesh_fs_params[28], _7185);\n        if (_7190 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7208 = vec2(dot(fa_mesh_fs_params[26], _7185), dot(fa_mesh_fs_params[27], _7185)) / vec2(_7190);\n        float _7212 = _7208.x * 0.5;\n        float _7213 = _7212 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7217 = (_7208.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7217 = 0.5 - (_7208.y * 0.5);\n        }\n        bool _7233 = _7213 < 0.0;\n        bool _7240;\n        if (!_7233)\n        {\n            _7240 = _7213 >= 1.0;\n        }\n        else\n        {\n            _7240 = _7233;\n        }\n        bool _7247;\n        if (!_7240)\n        {\n            _7247 = _7217 < 0.0;\n        }\n        else\n        {\n            _7247 = _7240;\n        }\n        bool _7254;\n        if (!_7247)\n        {\n            _7254 = _7217 >= 1.0;\n        }\n        else\n        {\n            _7254 = _7247;\n        }\n        if (_7254)\n        {\n            break;\n        }\n        vec4 _7278 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7213, _7217) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7278.w < 0.5)\n        {\n            continue;\n        }\n        float _7296 = (dot(fa_mesh_fs_params[29].xyz, _7179) + fa_mesh_fs_params[29].w) - _7278.x;\n        if ((_7296 > _7143) && (_7296 < _7148))\n        {\n            occ = max(occ, (1.0 - (_7171 * _7171)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7213, 0.5 - _7212), min(_7217, 1.0 - _7217))));\n        }\n    }\n    return 1.0 - (occ * _7129);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7428 = fa_baked_keep(param);\n    if (_7428 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7454 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11819 = _7454.color;\n    float _11820 = _7454.attenuation;\n    float _11821 = _7454.shadow;\n    bool _7458 = shadow_always || fa_light_is_area;\n    bool _7465;\n    if (!_7458)\n    {\n        _7465 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7465 = _7458;\n    }\n    bool _7474;\n    if (!_7465)\n    {\n        _7474 = dot(seen, _7454.direction) > 0.0;\n    }\n    else\n    {\n        _7474 = _7465;\n    }\n    bool _7483;\n    if (!_7474)\n    {\n        _7483 = dot(coat, _7454.direction) > 0.0;\n    }\n    else\n    {\n        _7483 = _7474;\n    }\n    bool _7490;\n    if (_7483)\n    {\n        _7490 = _7454.type == 0;\n    }\n    else\n    {\n        _7490 = _7483;\n    }\n    if (_7490 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7454.direction;\n        float _7501 = fa_shadow_factor(param_5, param_6);\n        _11821 = _7501;\n        _11819 *= _7501;\n    }\n    else\n    {\n        bool _7516;\n        if (_7483)\n        {\n            _7516 = _7454.type != 0;\n        }\n        else\n        {\n            _7516 = _7483;\n        }\n        bool _7522;\n        if (_7516)\n        {\n            _7522 = _11820 > 0.0;\n        }\n        else\n        {\n            _7522 = _7516;\n        }\n        if (_7522)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7454.direction;\n            float _7541 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11821 = _7541;\n            _11819 *= _7541;\n        }\n    }\n    bool _7555;\n    if (_7483)\n    {\n        _7555 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7555 = _7483;\n    }\n    bool _7561;\n    if (_7555)\n    {\n        _7561 = _11820 > 0.0;\n    }\n    else\n    {\n        _7561 = _7555;\n    }\n    if (_7561)\n    {\n        float _7568;\n        if (_7454.type == 0)\n        {\n            _7568 = 1000000000.0;\n        }\n        else\n        {\n            _7568 = _7454._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7454.direction;\n        float param_18 = _7568;\n        float _7586 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11821 *= _7586;\n        _11819 *= _7586;\n    }\n    float _7599 = _11820;\n    float _7600 = _7599 * _7428;\n    _11820 = _7600;\n    vec3 _7604 = _11819;\n    vec3 _7605 = _7604 * _7428;\n    _11819 = _7605;\n    return LightSample(_7454.direction, _7605, _7600, _11821, _7454._distance, _7454.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4698 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4701;\n            if (_4698 == 0)\n            {\n                _4701 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4709;\n                if (_4698 == 1)\n                {\n                    _4709 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4717;\n                    if (_4698 == 2)\n                    {\n                        _4717 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4725;\n                        if (_4698 == 3)\n                        {\n                            _4725 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4735 = bvec3(_4698 == 4);\n                            _4725 = vec3(_4735.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4735.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4735.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4717 = _4725;\n                    }\n                    _4709 = _4717;\n                }\n                _4701 = _4709;\n            }\n            paint = mix(_4701, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4757 = int(fa_shadows[25].x + 0.5);\n    float _4767 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4770 = _4757 > 0;\n    bool _4779;\n    if (_4770)\n    {\n        int param = _4757 - 1;\n        _4779 = _4767 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4779 = _4770;\n    }\n    if (_4779)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4783 = _4757 > 1;\n        bool _4790;\n        if (_4783)\n        {\n            _4790 = _4767 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4790 = _4783;\n        }\n        if (_4790)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4794 = _4757 > 2;\n        bool _4801;\n        if (_4794)\n        {\n            _4801 = _4767 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4801 = _4794;\n        }\n        if (_4801)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4805 = _4757 > 3;\n        bool _4812;\n        if (_4805)\n        {\n            _4812 = _4767 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4812 = _4805;\n        }\n        if (_4812)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10624 = int(fa_pv_info.x + 0.5);\n    vec3 _10628;\n    if (_10624 == 0)\n    {\n        _10628 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10635;\n        if (_10624 == 1)\n        {\n            _10635 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10645 = bvec3(_10624 == 2);\n            _10635 = vec3(_10645.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10645.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10645.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10628 = _10635;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10628 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7687 = ivec2(frag) & ivec2(3);\n    int _7690 = _7687.x;\n    int _7693 = _7687.y;\n    int _7694 = _7693 & 1;\n    int _7707 = _7693 >> 1;\n    return (float((4 * ((2 * ((_7690 & 1) ^ _7694)) + _7694)) + ((2 * ((_7690 >> 1) ^ _7707)) + _7707)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7730 = fa_mesh_fs_params[54].z > 0.5;\n    if (_7730)\n    {\n        vec3 param = c;\n        vec3 _7735 = fa_linear_to_srgb(param);\n        c = _7735;\n    }\n    float _7740 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _7745;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _7755;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _7755 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _7755 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7755, 0.0);\n        _7745 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7745 = 0.5;\n    }\n    c = floor((c * _7740) + vec3(_7745)) / vec3(_7740);\n    if (_7730)\n    {\n        vec3 param_2 = c;\n        vec3 _7785 = fa_srgb_to_linear(param_2);\n        c = _7785;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11380 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11380 = -_11380;\n    }\n    vec2 param = fa_uv;\n    vec2 _10877 = fa_retro_uv(param);\n    bool _10884 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10892;\n    if (_10884)\n    {\n        _10892 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10892 = _10884;\n    }\n    vec4 _10893;\n    if (_10892)\n    {\n        _10893 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10893 = fa_mesh_fs_params[0];\n    }\n    vec3 _10905 = normalize(_10893.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11380, fa_world_tangent, _10877, fa_vertex_color, _10905, gl_FrontFacing);\n    Surface _10913 = fa_standard_surface(param_2);\n    vec3 _11419 = _10913.albedo;\n    float _11420 = _10913.alpha;\n    vec3 _11421 = _10913.normal;\n    float _11422 = _10913.metallic;\n    float _11423 = _10913.roughness;\n    float _11424 = _10913.occlusion;\n    vec3 _11425 = _10913.emission;\n    float _11426 = _10913.clearcoat;\n    float _11427 = _10913.clearcoat_roughness;\n    vec3 _11428 = _10913.sheen_color;\n    float _11429 = _10913.sheen_roughness;\n    float _11430 = _10913.anisotropy;\n    float _11431 = _10913.anisotropy_rotation;\n    float _11432 = _10913.specular;\n    float _11433 = _10913.ior;\n    vec3 _11434 = _10913.specular_color;\n    float _11435 = _10913.transmission;\n    float _11436 = _10913.thickness;\n    vec3 _11437 = _10913.attenuation_color;\n    float _11438 = _10913.attenuation_distance;\n    float _11439 = _10913.hair;\n    float _11440 = _10913.hair_shift;\n    float _11441 = _10913.hair_secondary_shift;\n    vec3 _11442 = _10913.hair_secondary_color;\n    float _11443 = _10913.hair_wrap;\n    vec2 _11444 = _10913.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11380, fa_world_tangent, _10877, fa_vertex_color, _10905, gl_FrontFacing);\n    Surface param_4 = _10913;\n    surface(param_3, param_4);\n    _11419 = param_4.albedo;\n    _11420 = param_4.alpha;\n    _11421 = param_4.normal;\n    _11422 = param_4.metallic;\n    _11423 = param_4.roughness;\n    _11424 = param_4.occlusion;\n    _11425 = param_4.emission;\n    _11426 = param_4.clearcoat;\n    _11427 = param_4.clearcoat_roughness;\n    _11428 = param_4.sheen_color;\n    _11429 = param_4.sheen_roughness;\n    _11430 = param_4.anisotropy;\n    _11431 = param_4.anisotropy_rotation;\n    _11432 = param_4.specular;\n    _11433 = param_4.ior;\n    _11434 = param_4.specular_color;\n    _11435 = param_4.transmission;\n    _11436 = param_4.thickness;\n    _11437 = param_4.attenuation_color;\n    _11438 = param_4.attenuation_distance;\n    _11439 = param_4.hair;\n    _11440 = param_4.hair_shift;\n    _11441 = param_4.hair_secondary_shift;\n    _11442 = param_4.hair_secondary_color;\n    _11443 = param_4.hair_wrap;\n    _11444 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11380;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11419 = param_7;\n    _11421 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11419, _11420, _11421, _11422, _11423, _11424, _11425, _11426, _11427, _11428, _11429, _11430, _11431, _11432, _11433, _11434, _11435, _11436, _11437, _11438, _11439, _11440, _11441, _11442, _11443, _11444);\n        vec3 param_10 = _11380;\n        fa_apply_weather(param_9, param_10);\n        _11419 = param_9.albedo;\n        _11420 = param_9.alpha;\n        _11421 = param_9.normal;\n        _11422 = param_9.metallic;\n        _11423 = param_9.roughness;\n        _11424 = param_9.occlusion;\n        _11425 = param_9.emission;\n        _11426 = param_9.clearcoat;\n        _11427 = param_9.clearcoat_roughness;\n        _11428 = param_9.sheen_color;\n        _11429 = param_9.sheen_roughness;\n        _11430 = param_9.anisotropy;\n        _11431 = param_9.anisotropy_rotation;\n        _11432 = param_9.specular;\n        _11433 = param_9.ior;\n        _11434 = param_9.specular_color;\n        _11435 = param_9.transmission;\n        _11436 = param_9.thickness;\n        _11437 = param_9.attenuation_color;\n        _11438 = param_9.attenuation_distance;\n        _11439 = param_9.hair;\n        _11440 = param_9.hair_shift;\n        _11441 = param_9.hair_secondary_shift;\n        _11442 = param_9.hair_secondary_color;\n        _11443 = param_9.hair_wrap;\n        _11444 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11419;\n    }\n    else\n    {\n        vec3 _10964 = _11421;\n        vec3 _10965 = normalize(_10964);\n        bool _10971 = fa_mesh_fs_params[53].z > 0.5;\n        bool _10977;\n        if (_10971)\n        {\n            _10977 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _10977 = _10971;\n        }\n        if (_10977)\n        {\n            vec3 param_11 = _10965;\n            vec3 param_12 = _10905;\n            fa_pv_apply(param_11, param_12);\n        }\n        _11421 = _10965;\n        vec3 param_13 = _10965;\n        SurfaceInput param_14 = SurfaceInput(fa_world_pos, _11380, fa_world_tangent, _10877, fa_vertex_color, _10905, gl_FrontFacing);\n        Surface param_15 = Surface(_11419, _11420, _11421, _11422, _11423, _11424, _11425, _11426, _11427, _11428, _11429, _11430, _11431, _11432, _11433, _11434, _11435, _11436, _11437, _11438, _11439, _11440, _11441, _11442, _11443, _11444);\n        vec3 param_16 = fa_indirect_diffuse(param_13);\n        vec3 lit = ambient(param_14, param_15, param_16);\n        int _11000 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11000; ln++)\n        {\n            int param_17 = ln;\n            int _11013 = fa_cl_light(param_17);\n            int param_18 = _11013;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _11013;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _11380;\n            vec3 param_22 = _11380;\n            vec3 param_23 = _11380;\n            bool param_24 = true;\n            LightSample _11034 = fa_light_shadowed(param_19, param_20, param_21, param_22, param_23, param_24);\n            SurfaceInput param_25 = SurfaceInput(fa_world_pos, _11380, fa_world_tangent, _10877, fa_vertex_color, _10905, gl_FrontFacing);\n            Surface param_26 = Surface(_11419, _11420, _11421, _11422, _11423, _11424, _11425, _11426, _11427, _11428, _11429, _11430, _11431, _11432, _11433, _11434, _11435, _11436, _11437, _11438, _11439, _11440, _11441, _11442, _11443, _11444);\n            LightSample param_27 = _11034;\n            lit += light(param_25, param_26, param_27);\n        }\n        result = lit;\n    }\n    vec3 _11049 = result;\n    vec3 _11050 = _11049 + _11425;\n    result = _11050;\n    vec3 param_28 = _11050;\n    vec3 param_29 = fa_world_pos;\n    vec3 _11056 = fa_shadow_debug(param_28, param_29);\n    result = _11056;\n    vec3 param_30 = _11056;\n    result = fa_pv_debug(param_30);\n    bool _11062 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11069;\n    if (!_11062)\n    {\n        _11069 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11069 = _11062;\n    }\n    if (_11069)\n    {\n        bool _11085;\n        if (_10884)\n        {\n            _11085 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11085 = _10884;\n        }\n        vec4 _11086;\n        if (_11085)\n        {\n            _11086 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11086 = fa_mesh_fs_params[0];\n        }\n        vec3 _11096 = fa_world_pos - _11086.xyz;\n        float _11102 = dot(_11096, fa_mesh_fs_params[9].xyz);\n        bool _11106 = fa_mesh_fs_params[9].w > 0.5;\n        float _11107;\n        if (_11106)\n        {\n            _11107 = _11102;\n        }\n        else\n        {\n            _11107 = length(_11096);\n        }\n        float _11119 = _11107 - fa_mesh_fs_params[8].x;\n        if (_11119 > 0.0)\n        {\n            float _11128 = fa_mesh_fs_params[7].w * _11119;\n            float tau = _11128 * _11128;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11144;\n                if (_11106)\n                {\n                    _11144 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11102);\n                }\n                else\n                {\n                    bool _11164;\n                    if (_10884)\n                    {\n                        _11164 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11164 = _10884;\n                    }\n                    vec4 _11165;\n                    if (_11164)\n                    {\n                        _11165 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11165 = fa_mesh_fs_params[0];\n                    }\n                    _11144 = _11165.y;\n                }\n                float _11184 = mix(_11144, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11107, 0.0, 1.0));\n                float _11188 = fa_world_pos.y - _11184;\n                float _11193 = _11184 - fa_mesh_fs_params[8].z;\n                float _11198 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11201 = _11193 <= 0.0;\n                bool _11202 = !_11201;\n                bool _11208;\n                if (_11202)\n                {\n                    _11208 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11208 = _11201;\n                }\n                float _11209;\n                if (_11208)\n                {\n                    _11209 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11209 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11193, 80.0));\n                }\n                bool _11236;\n                if (_11202)\n                {\n                    _11236 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11236 = _11201;\n                }\n                float _11237;\n                if (_11236)\n                {\n                    _11237 = fa_mesh_fs_params[8].y * _11193;\n                }\n                else\n                {\n                    _11237 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11193, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11262 = _11198 <= 0.0;\n                bool _11269;\n                if (!_11262)\n                {\n                    _11269 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11269 = _11262;\n                }\n                float _11270;\n                if (_11269)\n                {\n                    _11270 = fa_mesh_fs_params[8].y * _11198;\n                }\n                else\n                {\n                    _11270 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11198, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11297;\n                if (abs(_11188) < 0.001000000047497451305389404296875)\n                {\n                    _11297 = _11209;\n                }\n                else\n                {\n                    _11297 = (_11270 - _11237) / _11188;\n                }\n                tau += (_11119 * max(_11297, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11107 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_31 = result;\n        vec3 _11367 = fa_retro_depth(param_31);\n        result = _11367;\n    }\n    fa_frag_color = vec4(result, _11420);\n}\n\n",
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
            "inst_name": "_727",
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
            "inst_name": "_2414",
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
            "inst_name": "_727",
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
            "inst_name": "_2414",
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
            "inst_name": "_727",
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
            "inst_name": "_2414",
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
            "inst_name": "_727",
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
            "inst_name": "_2414",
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
