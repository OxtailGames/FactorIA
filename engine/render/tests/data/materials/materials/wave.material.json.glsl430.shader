{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "fff3c1a404939e4bd2f8a7eb979b0b865a7db7fc20790ec4b25e88771ec9579e",
  "slang": "glsl430",
  "params": [
    "speed"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _206 = cross(model[1].xyz, model[2].xyz);\n    float _210 = (dot(model[0].xyz, _206) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_206 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _210, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _210), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _436 = _294.uv;\n    VertexData param_6 = _294;\n    vertex(param_6);\n    _436 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _325 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _325;\n    vec4 param_7 = _325;\n    vec4 _328 = fa_retro_snap(param_7);\n    clip = _328;\n    vec2 param_8 = _436;\n    vec4 param_9 = _328;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5814[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8997;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8997 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8997 = uv;\n    }\n    return _8997;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1713 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1720;\n    if (!_1713)\n    {\n        _1720 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1720 = _1713;\n    }\n    bool _1728;\n    if (!_1720)\n    {\n        _1728 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1728 = _1720;\n    }\n    bool _1735;\n    if (!_1728)\n    {\n        _1735 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1735 = _1728;\n    }\n    bool _1742;\n    if (!_1735)\n    {\n        _1742 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1742 = _1735;\n    }\n    if (_1742)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1752 = vec4(world_pos, 1.0);\n    float _1758 = dot(fa_mesh_fs_params[16], _1752);\n    if (!(_1758 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1780 = vec2(dot(fa_mesh_fs_params[14], _1752), dot(fa_mesh_fs_params[15], _1752)) / vec2(_1758);\n    int _1784 = int(fa_mesh_fs_params[18].x);\n    int _1788 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1788) + clamp(int(floor(((_1780.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1788 - 1)) * _1784)) + clamp(int(floor(((_1780.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1784 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1864 = fa_cluster_texel(param);\n    return ivec2(int(_1864.x), int(_1864.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7757 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7760 = fwidth(_7757);\n    bool _7763 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7770;\n    if (!_7763)\n    {\n        _7770 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7770 = _7763;\n    }\n    if (_7770)\n    {\n        fa_rt_slope = min(1.5 * _7760, 0.100000001490116119384765625 * _7757);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7785 = fa_cluster_lookup(param);\n    fa_cl_slot = _7785.x;\n    fa_cl_local = _7785.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8981 = fa_linear_to_srgb(param);\n        c = _8981;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8989 = fa_srgb_to_linear(param_1);\n            c = _8989;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _635;\n    if (i.front_facing)\n    {\n        _635 = i.world_normal;\n    }\n    else\n    {\n        _635 = -i.world_normal;\n    }\n    vec3 _659 = normalize(i.world_tangent.xyz - (_635 * dot(_635, i.world_tangent.xyz)));\n    vec3 _686 = normalize(((_659 * m.x) + ((cross(_635, _659) * i.world_tangent.w) * m.y)) + (_635 * m.z));\n    vec3 _689;\n    if (i.front_facing)\n    {\n        _689 = _686;\n    }\n    else\n    {\n        _689 = -_686;\n    }\n    return _689;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9143 = fa_tex_fix(param_2, param_3);\n    vec4 _12577 = base_t;\n    _12577.x = _9143.x;\n    _12577.y = _9143.y;\n    _12577.z = _9143.z;\n    base_t = _12577;\n    vec4 _9157 = (_12577 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12286 = i.world_normal;\n    vec2 _12309 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9192 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9192 * 2.0) - vec3(1.0);\n        bool _9199 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9206;\n        if (_9199)\n        {\n            _9206 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9206 = _9199;\n        }\n        if (_9206)\n        {\n            _12309 = m.xy;\n        }\n        else\n        {\n            vec3 _9215 = m;\n            vec2 _9217 = _9215.xy * fa_mesh_fs_params[6].x;\n            vec3 _12585 = _9215;\n            _12585.x = _9217.x;\n            _12585.y = _9217.y;\n            m = _12585;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12585;\n            _12286 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _9247 = fa_tex_fix(param_12, param_13);\n    vec4 _12588 = mrt;\n    _12588.x = _9247.x;\n    _12588.y = _9247.y;\n    _12588.z = _9247.z;\n    mrt = _12588;\n    vec4 _9277 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _9277.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _9288 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _9320 = fa_tex_fix(param_20, param_21);\n    float _12291 = fa_mesh_fs_params[20].x;\n    float _12292 = fa_mesh_fs_params[20].y;\n    float _12295 = fa_mesh_fs_params[20].z;\n    float _12294 = fa_mesh_fs_params[21].w;\n    float _12297 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12291 *= _9288.y;\n            _12292 *= _9288.z;\n            _12294 *= _9277.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12295 *= mrt.x;\n            _12297 *= mrt.w;\n        }\n    }\n    return Surface(_9157.xyz, _9157.w, _12286, clamp(fa_mesh_fs_params[5].x * _9247.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9247.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_9288.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9320), _12291, _12292, fa_mesh_fs_params[21].xyz, _12294, _12295, fa_mesh_fs_params[20].w, _12297, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _12309);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1944 = rect.zw - rect.xy;\n    vec2 _1948 = _1944 * atlas;\n    vec2 _1952 = ddx * _1948;\n    vec2 _1956 = ddy * _1948;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1944), clamp(0.5 * log2(max(max(dot(_1952, _1952), dot(_1956, _1956)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1989 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1996;\n    if (!_1989)\n    {\n        _1996 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1996 = _1989;\n    }\n    if (_1996)\n    {\n        return;\n    }\n    vec3 _2002 = dFdx(world_pos);\n    vec3 _2005 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2009 = fa_cluster_texel(param);\n    int _2013 = int(_2009.w);\n    if (_2013 < 1)\n    {\n        return;\n    }\n    int _2023 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2023;\n    vec4 _2027 = fa_light_texel(param_1);\n    vec2 _2030 = _2027.yz;\n    int _2034 = int(_2027.w);\n    int param_2 = _2023 + 1;\n    vec4 _2039 = fa_light_texel(param_2);\n    float _2040 = _2039.x;\n    int _2046 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2050 = int(_2009.z);\n    vec3 _2315;\n    for (int k = 0; k < _2013; k++)\n    {\n        int _2063 = _2050 + k;\n        int param_3 = _2034 + (_2063 >> 2);\n        int _2080 = (_2023 + 2) + (int(fa_light_texel(param_3)[_2063 & 3]) * 7);\n        int param_4 = _2080 + 6;\n        vec4 _2085 = fa_light_texel(param_4);\n        if (((int(_2085.w + 0.5) >> _2046) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2080;\n        vec4 _2100 = fa_light_texel(param_5);\n        int param_6 = _2080 + 1;\n        vec4 _2105 = fa_light_texel(param_6);\n        int param_7 = _2080 + 2;\n        vec4 _2110 = fa_light_texel(param_7);\n        vec3 _2113 = _2100.xyz;\n        float _2118 = dot(_2113, world_pos) + _2100.w;\n        vec3 _2120 = _2105.xyz;\n        float _2125 = dot(_2120, world_pos) + _2105.w;\n        vec3 _2127 = _2110.xyz;\n        float _2132 = dot(_2127, world_pos) + _2110.w;\n        bool _2137 = abs(_2118) > 0.5;\n        bool _2145;\n        if (!_2137)\n        {\n            _2145 = abs(_2125) > 0.5;\n        }\n        else\n        {\n            _2145 = _2137;\n        }\n        bool _2153;\n        if (!_2145)\n        {\n            _2153 = abs(_2132) > 0.5;\n        }\n        else\n        {\n            _2153 = _2145;\n        }\n        if (_2153)\n        {\n            continue;\n        }\n        float _2168 = clamp(dot(geo_normal, normalize(_2127)) * _2085.z, 0.0, 1.0);\n        if (_2168 <= 0.0)\n        {\n            continue;\n        }\n        float _2188 = (clamp((0.5 - abs(_2132)) * 10.0, 0.0, 1.0) * _2168) * _2085.x;\n        vec2 _2196 = vec2(_2118 + 0.5, 0.5 - _2125);\n        vec2 _2206 = vec2(dot(_2113, _2002), dot(_2120, _2002));\n        vec2 _2216 = vec2(dot(_2113, _2005), dot(_2120, _2005));\n        int param_8 = _2080 + 5;\n        vec4 _2221 = fa_light_texel(param_8);\n        int param_9 = _2080 + 3;\n        vec4 _2226 = fa_light_texel(param_9);\n        int param_10 = _2080 + 4;\n        vec4 _2231 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2221.xyz;\n        bool _2241 = _2226.z > _2226.x;\n        if (_2241)\n        {\n            vec4 param_11 = _2226;\n            vec2 param_12 = _2196;\n            vec2 param_13 = _2030;\n            vec2 param_14 = _2206;\n            vec2 param_15 = _2216;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2040 > 0.5) && (_2040 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2267 = fa_dc_to_linear(param_16);\n                vec4 _12387 = tx;\n                _12387.x = _2267.x;\n                _12387.y = _2267.y;\n                _12387.z = _2267.z;\n                tx = _12387;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2188 * tex_a) * _2221.w, 0.0, 1.0)));\n        if (_2231.z > _2231.x)\n        {\n            vec4 param_17 = _2231;\n            vec2 param_18 = _2196;\n            vec2 param_19 = _2030;\n            vec2 param_20 = _2206;\n            vec2 param_21 = _2216;\n            vec4 _2311 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2040 > 1.5)\n            {\n                vec3 param_22 = _2311.xyz;\n                vec3 _2321 = fa_dc_to_srgb(param_22);\n                _2315 = _2321;\n            }\n            else\n            {\n                _2315 = _2311.xyz;\n            }\n            vec3 _2330 = (_2315 * 2.0) - vec3(1.0);\n            vec2 _2335 = _2330.xy * _2085.y;\n            vec3 _2357 = (normalize(_2113) * _2335.x) + (normalize(_2120) * _2335.y);\n            vec3 _2360 = normalize(normal);\n            normal = normalize(mix(_2360, normalize((_2360 * max(_2330.z, 0.0500000007450580596923828125)) + (_2357 - (_2360 * dot(_2360, _2357)))), vec3(clamp(_2188 * (_2241 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9649 = ix < org.x;\n    bool _9658;\n    if (!_9649)\n    {\n        _9658 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9658 = _9649;\n    }\n    bool _9666;\n    if (!_9658)\n    {\n        _9666 = iz < org.y;\n    }\n    else\n    {\n        _9666 = _9658;\n    }\n    bool _9675;\n    if (!_9666)\n    {\n        _9675 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9675 = _9666;\n    }\n    if (_9675)\n    {\n        return 0.0;\n    }\n    int _9685 = ((ix & 31) * 32) + (iz & 31);\n    int _9690 = base + (_9685 >> 2);\n    vec4 _9701 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9690 & 1023, _9690 >> 10), 0);\n    int _9704 = _9685 & 3;\n    float _9708;\n    if (_9704 == 0)\n    {\n        _9708 = _9701.x;\n    }\n    else\n    {\n        float _9716;\n        if (_9704 == 1)\n        {\n            _9716 = _9701.y;\n        }\n        else\n        {\n            float _9724;\n            if (_9704 == 2)\n            {\n                _9724 = _9701.z;\n            }\n            else\n            {\n                _9724 = _9701.w;\n            }\n            _9716 = _9724;\n        }\n        _9708 = _9716;\n    }\n    return float(y < (_9708 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9754 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9759 = _9754.xz - vec2(0.5);\n    vec2 _9762 = floor(_9759);\n    vec2 _9766 = _9759 - _9762;\n    int _9770 = int(_9762.x);\n    int _9774 = int(_9762.y);\n    int _9778 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9786 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9770;\n    int param_1 = _9774;\n    float _9794 = _9754.y;\n    float param_2 = _9794;\n    int param_3 = _9778;\n    ivec2 param_4 = _9786;\n    int _9802 = _9770 + 1;\n    int param_5 = _9802;\n    int param_6 = _9774;\n    float param_7 = _9794;\n    int param_8 = _9778;\n    ivec2 param_9 = _9786;\n    int _9816 = _9774 + 1;\n    int param_10 = _9770;\n    int param_11 = _9816;\n    float param_12 = _9794;\n    int param_13 = _9778;\n    ivec2 param_14 = _9786;\n    int param_15 = _9802;\n    int param_16 = _9816;\n    float param_17 = _9794;\n    int param_18 = _9778;\n    ivec2 param_19 = _9786;\n    float _9846 = _9766.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9846), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9846), _9766.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9436 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9446 = _9436 + vec3(dot(_9436, _9436.yzx + vec3(33.3300018310546875)));\n    return fract((_9446.x + _9446.y) * _9446.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9460 = floor(p);\n    vec2 _9463 = fract(p);\n    vec2 _9471 = (_9463 * _9463) * (vec2(3.0) - (_9463 * 2.0));\n    vec2 _9476 = mod(_9460, vec2(period));\n    vec2 _9483 = mod(_9460 + vec2(1.0), vec2(period));\n    vec2 param = _9476;\n    vec2 param_1 = vec2(_9483.x, _9476.y);\n    float _9495 = _9471.x;\n    vec2 param_2 = vec2(_9476.x, _9483.y);\n    vec2 param_3 = _9483;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9495), mix(fa_hash21(param_2), fa_hash21(param_3), _9495), _9471.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9538 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9538 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9546 = xz * 3.0;\n    vec2 _9552 = mod(floor(_9546), vec2(3840.0));\n    vec2 param = _9552 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9570 = fract(_9546) - vec2(0.5);\n    vec2 param_1 = _9552 + vec2(3.0);\n    vec2 param_2 = _9552 + vec2(29.0);\n    vec2 _9588 = _9570 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9552 + vec2(17.0);\n    float _9600 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9603 = length(_9588);\n    float _9608 = _9603 - (_9600 * 0.3499999940395355224609375);\n    return (_9588 / vec2(max(_9603, 9.9999997473787516355514526367188e-05))) * ((sin(_9608 * 70.0) * (((1.0 - _9600) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9608)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9570.x), abs(_9570.y))))) * _9538);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9862 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9862;\n    float _9866 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9866;\n    float _9870 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9870;\n    if (((_9862 <= 0.0) && (_9866 <= 0.0)) && (_9870 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9888 = 1.0 - fa_shelter(param);\n    float _9890 = wet;\n    float _9891 = _9890 * _9888;\n    wet = _9891;\n    float _9893 = snow;\n    float _9894 = _9893 * _9888;\n    snow = _9894;\n    float _9896 = pud;\n    float _9897 = _9896 * _9888;\n    pud = _9897;\n    if (((_9891 <= 0.0) && (_9894 <= 0.0)) && (_9897 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9912 = s.normal;\n    float _9916 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9912).y);\n    float _9919 = s.metallic;\n    float _9921 = 1.0 - clamp(_9919, 0.0, 1.0);\n    float _9925 = 1.0 - _9916;\n    float _9926 = wet * _9925;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9926) * _9921));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9926);\n    float _9949 = (0.300000011920928955078125 * _9926) * _9921;\n    if (_9949 > s.clearcoat)\n    {\n        s.clearcoat = _9949;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9962;\n    if (pud > 0.0)\n    {\n        _9962 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9962 = 0.0;\n    }\n    if (_9962 > 0.0)\n    {\n        vec2 _9980 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9980 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9980 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10013 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9962) * _9925;\n        if (_10013 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10013));\n            float _10028 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10028 > 0.0)\n            {\n                vec2 param_5 = _9980;\n                float param_6 = _10028;\n                float param_7 = fa_footprint;\n                vec2 _10040 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10040.x, 0.0, _10040.y) * _10013);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10013));\n            s.metallic *= (1.0 - _10013);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10013);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10013);\n            s.clearcoat = max(s.clearcoat, _10013);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9916 * 0.949999988079071044921875));\n    s.metallic *= _9925;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9916);\n    s.clearcoat *= _9925;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5739 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5747 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5750 = int(_5739);\n    int _5753 = int(_5747);\n    float _5763 = _5747 - float(_5753);\n    int _5818 = (_5750 * 9) + _5753;\n    int _5838 = ((_5750 + 1) * 9) + _5753;\n    return mix(mix(_5814[_5818], _5814[_5818 + 1], _5763), mix(_5814[_5838], _5814[_5838 + 1], _5763), _5739 - float(_5750));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12195 = false;\n    float _12196 = 1.0;\n    float _12197 = 1.0;\n    float _12198 = 1.0;\n    float _12199 = 0.0;\n    float _12200 = 0.0;\n    float _12201 = 0.0;\n    float _12202 = 0.0;\n    float _12204 = 1.0;\n    bool _12205 = false;\n    vec3 _12206 = vec3(0.0);\n    float _12207 = 1.0;\n    float _12208 = 1.0;\n    float _12209 = 1.0;\n    float _12210 = 0.0;\n    float _12211 = 0.0;\n    vec3 _12212 = vec3(1.0, 0.0, 0.0);\n    vec3 _12213 = vec3(0.0, 0.0, 1.0);\n    float _12214 = 1.0;\n    float _12215 = 1.0;\n    bool _12216 = false;\n    float _12217 = 0.0;\n    vec3 _12218 = vec3(1.0, 0.0, 0.0);\n    float _12219 = 0.0;\n    float _12220 = 0.0;\n    vec3 _12221 = vec3(1.0);\n    float _12222 = 0.0;\n    float _5897 = clamp(s.specular, 0.0, 1.0);\n    float _5901 = clamp(s.ior, 1.0, 3.0);\n    bool _5906 = (_5897 != 1.0) || (_5901 != 1.5);\n    bool _5914;\n    if (!_5906)\n    {\n        _5914 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5914 = _5906;\n    }\n    if (_5914)\n    {\n        float _5922 = (_5901 - 1.0) / (_5901 + 1.0);\n        f0 = mix(min(vec3(_5922 * _5922) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5897, s.albedo, vec3(metallic));\n        _12196 = mix(_5897, 1.0, metallic);\n        _12195 = true;\n    }\n    float _5949 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5949 > 0.0)\n    {\n        float _5957 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12199 = _5949;\n        _12200 = _5957;\n        float _5964 = _5957 * _5957;\n        _12201 = _5964;\n        _12202 = _5964 * _5964;\n        float _5976 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12204 = _5976;\n        _12197 = 1.0 - (_5949 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5976, 0.0, 1.0), 5.0))));\n        _12195 = true;\n    }\n    vec3 _5995 = max(s.sheen_color, vec3(0.0));\n    float _6004 = max(_5995.x, max(_5995.y, _5995.z));\n    if (_6004 > 0.0)\n    {\n        float _6012 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12205 = true;\n        _12206 = _5995;\n        _12207 = _6012;\n        _12208 = _6012 * _6012;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6012;\n        float _6029 = fa_sheen_albedo(param, param_1);\n        _12210 = _6029;\n        _12209 = 1.0 - min(_6004 * _6029, 1.0);\n        _12195 = true;\n    }\n    _12198 = _12197 * _12209;\n    float _6048 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6048 != 0.0)\n    {\n        vec3 _6063 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6063;\n        if (dot(_6063, _6063) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6075 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6075.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6075.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6075.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6079 = t;\n        vec3 _6080 = normalize(_6079);\n        t = _6080;\n        vec3 _6105 = normalize((_6080 * cos(s.anisotropy_rotation)) + ((cross(n, _6080) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12212 = _6105;\n        _12213 = cross(n, _6105);\n        float _6115 = roughness * roughness;\n        float _6121 = mix(_6115, 1.0, _6048 * _6048);\n        bool _6123 = _6048 > 0.0;\n        _12214 = _6123 ? _6121 : _6115;\n        _12215 = _6123 ? _6115 : _6121;\n        _12211 = _6048;\n        _12195 = true;\n    }\n    float _6140 = clamp(s.hair, 0.0, 1.0);\n    if (_6140 > 0.0)\n    {\n        vec3 _6155 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6155;\n        if (dot(_6155, _6155) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6166 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6166.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6166.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6166.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6170 = t_1;\n        vec3 _6171 = normalize(_6170);\n        t_1 = _6171;\n        vec3 _6180 = cross(n, _6171) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12218 = normalize((t_1 * s.hair_flow.x) + (_6180 * s.hair_flow.y));\n        }\n        else\n        {\n            _12218 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6180 * sin(s.anisotropy_rotation)));\n        }\n        _12216 = true;\n        _12217 = _6140;\n        _12219 = clamp(s.hair_shift, -1.0, 1.0);\n        _12220 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12221 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12222 = clamp(s.hair_wrap, 0.0, 1.0) * _6140;\n        _12195 = true;\n    }\n    return FaLayers(_12195, _12196, _12197, _12198, _12199, _12200, _12201, _12202, i.world_normal, _12204, _12205, _12206, _12207, _12208, _12209, _12210, _12211, _12212, _12213, _12214, _12215, _12216, _12217, _12218, _12219, _12220, _12221, _12222);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4899 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4899;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5551 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5556 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5551 > 0.0005000000237487256526947021484375)\n    {\n        if (_5556)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5551;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5551;\n        }\n    }\n    bool _5606 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5606)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5637 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5637)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5556 || _5606) || _5637)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4919 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4922 = _4919.x;\n    float _4924 = _4919.z;\n    vec2 e = vec2(_4922, _4924);\n    if (_4919.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4924)) * ((_4922 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4922)) * ((_4924 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10128 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10133 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10138 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10143 = fa_light_texel(param_3);\n    bool _10146 = _10143.z < 0.5;\n    bool _10154;\n    if (!_10146)\n    {\n        _10154 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10154 = _10146;\n    }\n    if (_10154)\n    {\n        return vec3(0.0);\n    }\n    float _10161 = max(_10128.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10164 = _10133.xyz;\n    vec3 _10168 = _10128.xyz;\n    vec3 _10172 = (fa_world_pos - _10168) / vec3(_10161);\n    vec3 _10181 = min(_10172 + vec3(0.5), (_10164 - vec3(0.5)) - _10172);\n    float _10190 = min(_10181.x, min(_10181.y, _10181.z));\n    if (!(_10190 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10205 = _10164 - vec3(1.0);\n    vec3 _10206 = clamp(_10172, vec3(0.0), _10205);\n    vec3 _10214 = min(floor(_10206), max(_10164 - vec3(2.0), vec3(0.0)));\n    vec3 _10218 = _10206 - _10214;\n    vec3 _10229 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10161));\n    int _10234 = int(_10138.y + 0.5);\n    float _10239 = 0.3257350027561187744140625 * n.y;\n    float _10243 = 0.3257350027561187744140625 * n.z;\n    float _10247 = 0.3257350027561187744140625 * n.x;\n    float _10254 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10261 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10270 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10277 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10290 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _10297 = 8 + int(_10143.w);\n    float _10324;\n    float _10337;\n    float _10351;\n    for (int k = 0; k < _10297; k++)\n    {\n        float _10310 = float(k & 1);\n        float _10314 = float((k >> 1) & 1);\n        float _10318 = float((k >> 2) & 1);\n        if (_10310 > 0.5)\n        {\n            _10324 = _10218.x;\n        }\n        else\n        {\n            _10324 = 1.0 - _10218.x;\n        }\n        if (_10314 > 0.5)\n        {\n            _10337 = _10218.y;\n        }\n        else\n        {\n            _10337 = 1.0 - _10218.y;\n        }\n        if (_10318 > 0.5)\n        {\n            _10351 = _10218.z;\n        }\n        else\n        {\n            _10351 = 1.0 - _10218.z;\n        }\n        float _10361 = (_10324 * _10337) * _10351;\n        if (!(_10361 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10374 = min(_10214 + vec3(_10310, _10314, _10318), _10205);\n        int _10394 = int(((_10138.x + _10374.x) + (_10133.x * (_10374.y + (_10133.y * _10374.z)))) + 0.5);\n        vec2 _10408 = vec2(float(_10394 % _10234) * 10.0, 1024.0 + (float(_10394 / _10234) * 11.0));\n        vec2 param_4 = _10408 + vec2(9.5, 10.5);\n        vec4 _10416 = fa_gi_fetch(param_4);\n        bool _10419 = _10416.y < 0.5;\n        bool _10428;\n        if (!_10419)\n        {\n            _10428 = _10416.x > _10143.y;\n        }\n        else\n        {\n            _10428 = _10419;\n        }\n        if (_10428)\n        {\n            continue;\n        }\n        vec3 _10440 = _10229 - (_10168 + (_10374 * _10161));\n        float _10443 = length(_10440);\n        vec3 _10449 = _10440 / vec3(max(_10443, 9.9999997473787516355514526367188e-05));\n        float _10459 = max(9.9999997473787516355514526367188e-05, (dot(-_10449, n) + 1.0) * 0.5);\n        float w = _10361 * (_10459 * _10459);\n        vec3 param_5 = _10449;\n        vec2 param_6 = (_10408 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10478 = fa_gi_fetch(param_6);\n        float _10485 = _10443 / max(_10138.z, 9.9999997473787516355514526367188e-05);\n        float _10488 = _10478.x;\n        if (_10485 > _10488)\n        {\n            float _10501 = max(_10478.y - (_10488 * _10488), 0.0);\n            float _10506 = _10485 - _10488;\n            float _10515 = _10501 / max(_10501 + (_10506 * _10506), 9.9999999600419720025001879548654e-13);\n            w *= ((_10515 * _10515) * _10515);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10408 + vec2(0.5, 10.5);\n        vec2 param_8 = _10408 + vec2(1.5, 10.5);\n        vec2 param_9 = _10408 + vec2(2.5, 10.5);\n        vec2 param_10 = _10408 + vec2(3.5, 10.5);\n        vec2 param_11 = _10408 + vec2(4.5, 10.5);\n        vec2 param_12 = _10408 + vec2(5.5, 10.5);\n        vec2 param_13 = _10408 + vec2(6.5, 10.5);\n        vec2 param_14 = _10408 + vec2(7.5, 10.5);\n        vec2 param_15 = _10408 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _10239)) + (fa_gi_fetch(param_9).xyz * _10243)) + (fa_gi_fetch(param_10).xyz * _10247)) + (fa_gi_fetch(param_11).xyz * _10254)) + (fa_gi_fetch(param_12).xyz * _10261)) + (fa_gi_fetch(param_13).xyz * _10270)) + (fa_gi_fetch(param_14).xyz * _10277)) + (fa_gi_fetch(param_15).xyz * _10290)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10190 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10639;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10639 = _10143.x;\n    }\n    else\n    {\n        _10639 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10138.w * _10639);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10660 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10668;\n    if (_10660)\n    {\n        _10668 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10668 = _10660;\n    }\n    vec4 _10669;\n    if (_10668)\n    {\n        _10669 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10669 = fa_mesh_fs_params[0];\n    }\n    vec3 _10681 = normalize(_10669.xyz - fa_world_pos);\n    int _10686 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10691 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10691) && (k < 8); k++)\n    {\n        int param = _10686 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10681;\n        vec3 _10716 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10721 = param_3 * left;\n        acc += (_10716 * _10721);\n        left -= _10721;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10750 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10750;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10792 = vec4(fa_world_pos, 1.0);\n        vec2 _10811 = vec2(dot(fa_mesh_fs_params[26], _10792), dot(fa_mesh_fs_params[27], _10792)) / vec2(max(dot(fa_mesh_fs_params[28], _10792), 9.9999997473787516355514526367188e-05));\n        float _10820;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10820 = (_10811.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10820 = 0.5 - (_10811.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10811.x * 0.5) + 0.5, _10820) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7727;\n    if (fa_lm.z > 0.5)\n    {\n        _7727 = 0.0;\n    }\n    else\n    {\n        _7727 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7738 = _7727 < 1.0;\n    bool _7744;\n    if (_7738)\n    {\n        int param = li;\n        _7744 = fa_light_baked(param);\n    }\n    else\n    {\n        _7744 = _7738;\n    }\n    return _7744 ? _7727 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7958 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7964;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7964 = normalize(_7958);\n    }\n    else\n    {\n        _7964 = normalize(_7958 - world_pos);\n    }\n    vec3 _7979;\n    if (dot(gn, _7964) < 0.0)\n    {\n        _7979 = -gn;\n    }\n    else\n    {\n        _7979 = gn;\n    }\n    return _7979;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _939 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _952 = (c - (ru * hx)) - p;\n        vec3 _958 = ru * (2.0 * hx);\n        float _964 = max(dot(_958, _958), 9.9999999392252902907785028219223e-09);\n        float _968 = dot(_952, _958);\n        float t = clamp((-_968) / _964, 0.0, 1.0);\n        if (_939)\n        {\n            float _983 = dot(r, _958);\n            float _989 = _964 - (_983 * _983);\n            if (abs(_989) > (9.9999997473787516355514526367188e-06 * _964))\n            {\n                t = clamp(((dot(r, _952) * _983) - _968) / _989, 0.0, 1.0);\n            }\n        }\n        return (p + _952) + (_958 * t);\n    }\n    vec3 q = p;\n    float _1021 = dot(r, axis);\n    bool _1029;\n    if (_939)\n    {\n        _1029 = abs(_1021) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1029 = _939;\n    }\n    if (_1029)\n    {\n        float _1039 = dot(c - p, axis) / _1021;\n        if (_1039 > 0.0)\n        {\n            q = p + (r * _1039);\n        }\n    }\n    vec3 _1052 = q - c;\n    vec2 xy = vec2(dot(_1052, ru), dot(_1052, uu));\n    if (shape > 0.5)\n    {\n        float _1067 = length(xy);\n        if (_1067 > hx)\n        {\n            xy *= (hx / _1067);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _701 = abs(d);\n    float _703 = _701.x;\n    float _705 = _701.y;\n    bool _706 = _703 >= _705;\n    bool _714;\n    if (_706)\n    {\n        _714 = _703 >= _701.z;\n    }\n    else\n    {\n        _714 = _706;\n    }\n    int _715;\n    if (_714)\n    {\n        _715 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _729;\n        if (_705 >= _701.z)\n        {\n            _729 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _729 = (d.z > 0.0) ? 4 : 5;\n        }\n        _715 = _729;\n    }\n    return _715;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _859 = dot(d, right);\n    float _863 = dot(d, up);\n    float _874;\n    if (((_859 * _859) + (_863 * _863)) > 1.0000000133514319600180897396058e-10)\n    {\n        _874 = atan(_863, _859) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _874 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_874 - floor(_874)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1105 = fa_light_base(param);\n    bool _1109 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1105;\n    vec4 _1113 = fa_light_texel(param_1);\n    int param_2 = _1105 + 1;\n    vec4 _1118 = fa_light_texel(param_2);\n    float _1121 = _1118.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1133 = _1109 && (_1121 > 2.5);\n    fa_light_is_area = _1133;\n    bool _1135 = _1121 < 0.5;\n    vec3 l;\n    if (_1135)\n    {\n        l = normalize(_1113.xyz);\n        if (_1109)\n        {\n            int param_3 = _1105 + 6;\n            vec4 _1149 = fa_light_texel(param_3);\n            if (_1149.z > 0.5)\n            {\n                int param_4 = _1105 + 4;\n                vec4 _1159 = fa_light_texel(param_4);\n                int param_5 = _1105 + 5;\n                vec4 _1164 = fa_light_texel(param_5);\n                vec2 param_6 = _1149.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1159.xyz) * _1159.w, (-dot(world_pos, _1164.xyz)) * _1164.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1194 = _1113.xyz;\n        vec3 _1196 = _1194 - world_pos;\n        vec3 to_light = _1196;\n        float _1199 = length(_1196);\n        float reach = _1199;\n        bool front = true;\n        if (_1133)\n        {\n            int param_8 = _1105 + 7;\n            reach = max(_1199 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1105 + 4;\n            vec4 _1223 = fa_light_texel(param_9);\n            int param_10 = _1105 + 5;\n            vec4 _1228 = fa_light_texel(param_10);\n            int param_11 = _1105 + 6;\n            vec4 _1233 = fa_light_texel(param_11);\n            float _1234 = _1233.w;\n            int param_12 = _1105 + 2;\n            vec3 _1241 = normalize(fa_light_texel(param_12).xyz);\n            bool _1243 = _1234 > 1.5;\n            bool _1251;\n            if (!_1243)\n            {\n                _1251 = dot(_1241, to_light) < 0.0;\n            }\n            else\n            {\n                _1251 = _1243;\n            }\n            front = _1251;\n            vec3 r = vec3(0.0);\n            bool _1258 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1269;\n            if (_1258)\n            {\n                _1269 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1269 = _1258;\n            }\n            vec4 _1270;\n            if (_1269)\n            {\n                _1270 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1270 = fa_mesh_fs_params[0];\n            }\n            vec3 _1283 = _1270.xyz - world_pos;\n            bool _1287 = dot(n, n) > 0.5;\n            bool _1295;\n            if (_1287)\n            {\n                _1295 = dot(_1283, _1283) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1295 = _1287;\n            }\n            if (_1295)\n            {\n                r = reflect(-normalize(_1283), normalize(n));\n            }\n            vec3 param_13 = _1194;\n            vec3 param_14 = _1241;\n            vec3 param_15 = _1223.xyz;\n            vec3 param_16 = _1228.xyz;\n            float param_17 = _1223.w;\n            float param_18 = _1228.w;\n            float param_19 = _1234;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1331 = length(to_light);\n        dist = _1331;\n        l = to_light / vec3(max(_1331, 9.9999997473787516355514526367188e-05));\n        float _1345 = reach / max(_1113.w, 0.001000000047497451305389404296875);\n        float _1351 = clamp(1.0 - (_1345 * _1345), 0.0, 1.0);\n        float _1353;\n        if (front)\n        {\n            _1353 = _1351 * _1351;\n        }\n        else\n        {\n            _1353 = 0.0;\n        }\n        atten = _1353;\n        bool _1364 = _1121 < 2.5;\n        if ((_1121 > 1.5) && _1364)\n        {\n            int param_22 = _1105 + 2;\n            vec4 _1372 = fa_light_texel(param_22);\n            float _1382 = _1372.w;\n            int param_23 = _1105 + 3;\n            vec4 _1387 = fa_light_texel(param_23);\n            float _1388 = _1387.x;\n            float cos_inner = _1388;\n            if (_1388 > 1.5)\n            {\n                cos_inner = mix(_1382, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1382, cos_inner, dot(-l, normalize(_1372.xyz)));\n        }\n        if (_1109 && (_1121 < 1.5))\n        {\n            int param_24 = _1105 + 6;\n            vec4 _1412 = fa_light_texel(param_24);\n            if (_1412.z > 0.5)\n            {\n                vec3 _1420 = -to_light;\n                int param_25 = _1105 + 4;\n                int param_26 = _1105 + 5;\n                vec3 _1434 = fa_light_texel(param_25).xyz;\n                vec3 _1438 = fa_light_texel(param_26).xyz;\n                vec3 _1447 = vec3(dot(_1420, _1434), dot(_1420, _1438), dot(_1420, cross(_1434, _1438)));\n                vec3 param_27 = _1447;\n                int _1451 = fa_cube_face(param_27);\n                int param_28 = _1451;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1478 = vec2(dot(_1447, cross(param_29, param_30)), dot(_1447, param_30)) / vec2(max(dot(_1447, param_29), 9.9999997473787516355514526367188e-05));\n                int _1482 = _1451 / 3;\n                vec2 param_31 = _1412.xy + (vec2(float(_1451 - (_1482 * 3)), float(_1482)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1478.x), 0.5 - (0.5 * _1478.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1105 + 7;\n            vec4 _1512 = fa_light_texel(param_33);\n            if (_1512.z > 0.5)\n            {\n                int param_34 = _1105 + 2;\n                int param_35 = _1105 + 4;\n                int param_36 = _1105 + 5;\n                vec2 param_37 = _1512.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1109 && _1364)\n            {\n                int param_42 = _1105 + 6;\n                vec4 _1559 = fa_light_texel(param_42);\n                int param_43 = _1105 + 7;\n                vec4 _1564 = fa_light_texel(param_43);\n                bool _1567 = _1559.z > 0.5;\n                bool _1574;\n                if (!_1567)\n                {\n                    _1574 = _1564.z > 0.5;\n                }\n                else\n                {\n                    _1574 = _1567;\n                }\n                if (_1574)\n                {\n                    int param_44 = _1105 + 2;\n                    vec4 _1581 = fa_light_texel(param_44);\n                    vec3 _1585 = normalize(_1581.xyz);\n                    int param_45 = _1105 + 4;\n                    vec4 _1590 = fa_light_texel(param_45);\n                    int param_46 = _1105 + 5;\n                    vec4 _1595 = fa_light_texel(param_46);\n                    if (_1567)\n                    {\n                        vec3 _1603 = -to_light;\n                        float _1610 = _1581.w;\n                        float _1626 = 0.5 / max(dot(_1603, _1585) * (sqrt(max(1.0 - (_1610 * _1610), 0.0)) / max(_1610, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1559.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1603, _1590.xyz) * _1626), 0.5 - (dot(_1603, _1595.xyz) * _1626));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1564.z > 0.5)\n                    {\n                        vec2 param_49 = _1564.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1585;\n                        vec3 param_52 = _1590.xyz;\n                        vec3 param_53 = _1595.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12183 = _1118.xyz * atten;\n    if (_1109)\n    {\n        _12183 *= fa_light_tint;\n    }\n    int _1695;\n    if (_1135)\n    {\n        _1695 = 0;\n    }\n    else\n    {\n        _1695 = ((_1121 > 1.5) && (_1121 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12183, atten, 1.0, dist, _1695);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2439;\n    if (i == 0)\n    {\n        _2439 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2457;\n        if (i == 1)\n        {\n            _2457 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2465;\n            if (i == 2)\n            {\n                _2465 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2465 = fa_shadows[24].w;\n            }\n            _2457 = _2465;\n        }\n        _2439 = _2457;\n    }\n    return _2439;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2902 = fa_vsm_texel(param);\n    int _2905 = entry & 3;\n    float _2908;\n    if (_2905 == 0)\n    {\n        _2908 = _2902.x;\n    }\n    else\n    {\n        float _2916;\n        if (_2905 == 1)\n        {\n            _2916 = _2902.y;\n        }\n        else\n        {\n            float _2924;\n            if (_2905 == 2)\n            {\n                _2924 = _2902.z;\n            }\n            else\n            {\n                _2924 = _2902.w;\n            }\n            _2916 = _2924;\n        }\n        _2908 = _2916;\n    }\n    return _2908;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2951 = 0.125 * exp2(float(level));\n    float _2957 = exp2(float(got - level));\n    float _2980 = _2951 * _2957;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2951)) + vec2(0.5))) / vec2(_2957)) * _2980), _2980, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2999 = 0.125 * exp2(float(level));\n    vec2 _3008 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2999));\n    float _3010 = _3008.x;\n    bool _3011 = _3010 < 0.0;\n    bool _3018;\n    if (!_3011)\n    {\n        _3018 = _3008.y < 0.0;\n    }\n    else\n    {\n        _3018 = _3011;\n    }\n    bool _3025;\n    if (!_3018)\n    {\n        _3025 = _3010 >= 64.0;\n    }\n    else\n    {\n        _3025 = _3018;\n    }\n    bool _3032;\n    if (!_3025)\n    {\n        _3032 = _3008.y >= 64.0;\n    }\n    else\n    {\n        _3032 = _3025;\n    }\n    if (_3032)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3048 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3008)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3048.y * 64) + _3048.x;\n    float _3060 = fa_vsm_entry(param, param_1);\n    if (_3060 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3072 = (int(_3060 + 0.5) >> 14) & 15;\n    if (_3072 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3072;\n        vec2 param_4 = _3008;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3060);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3008 * _2999), _2999, _3060);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3109 = int(found.w + 0.5);\n    int _3117 = (_3109 & 16383) - 1;\n    int _3123 = int(fa_shadows[44].w + 0.5);\n    float _3127 = found.z * 0.0078125;\n    float _3132;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3132 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3132 = found.z * 0.01171875;\n    }\n    float _3145 = _3132 * b.z;\n    int _3171 = _3117 / _3123;\n    vec2 _3187 = (vec2(float(_3117 - (_3171 * _3123)), float(_3171)) * 136.0) + vec2(4.0, 4.0 + fa_shadows[46].w);\n    uv = (_3187 + clamp((((a.xy + (a.zw * _3145)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3187 - vec2(3.5)) / fa_shadows[46].xy, (_3187 + vec2(131.5)) / fa_shadows[46].xy);\n    float _3219 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3224;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3224 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3224 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3145)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3224 * (1.0 + (0.5 * b.w))) / _3219), _3127, _3219, ((_3127 * min(b.w, 3.0)) * 0.5) / _3219);\n    fa_vsm_fresh = float(_3109 >> 18);\n    return (_3109 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2749 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2754 = clamp(dot(n, l), 0.0, 1.0);\n    float _2760 = sqrt(1.0 - (_2754 * _2754));\n    float _2768 = min(_2760 / max(_2754, 0.20000000298023223876953125), 4.0);\n    float _2773;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2773 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2773 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2798 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2773 * _2760)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2798.xy;\n    z = vec4(0.0);\n    float _2806 = _2798.x;\n    bool _2809 = _2806 < rect.x;\n    bool _2818;\n    if (!_2809)\n    {\n        _2818 = _2806 > rect.z;\n    }\n    else\n    {\n        _2818 = _2809;\n    }\n    bool _2827;\n    if (!_2818)\n    {\n        _2827 = _2798.y < rect.y;\n    }\n    else\n    {\n        _2827 = _2818;\n    }\n    bool _2836;\n    if (!_2827)\n    {\n        _2836 = _2798.y > rect.w;\n    }\n    else\n    {\n        _2836 = _2827;\n    }\n    bool _2843;\n    if (!_2836)\n    {\n        _2843 = _2798.z > 1.0;\n    }\n    else\n    {\n        _2843 = _2836;\n    }\n    if (_2843)\n    {\n        return false;\n    }\n    float _2852;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2852 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2852 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2798.z - ((_2852 * (1.0 + (0.5 * _2768))) / _2749), fa_shadows[ci * 1 + 20].x, _2749, ((fa_shadows[ci * 1 + 20].x * min(_2768, 3.0)) * 0.5) / _2749);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2498 = fa_shadow_depth(param, param_1);\n    float _2502;\n    if (conv.x < 0.5)\n    {\n        _2502 = _2498;\n    }\n    else\n    {\n        _2502 = (conv.y * conv.z) / (conv.z - (_2498 * (conv.z - conv.y)));\n    }\n    return _2502;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2400;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2400 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2400 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2400, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2548 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2554 = vec2(cos(_2548), sin(_2548));\n    vec2 dir = _2554;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2563;\n        if (k < 0.0)\n        {\n            _2563 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2563 = k;\n        }\n        float _2586 = clamp((_2563 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2604 = sqrt((float(i) + 0.5) * 0.0625) * _2586;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2604));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2618 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2618 < (zr - (_2604 * plane)))\n            {\n                sum += _2618;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2646 = sum / cnt;\n        float _2656;\n        if (k < 0.0)\n        {\n            _2656 = (-k) / max(_2646, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2656 = k;\n        }\n        fa_shadow_want = ((max(zr - _2646, 0.0) * unit) * _2656) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2554;\n    }\n    float lit = 0.0;\n    int _2684 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2684; i_1++)\n    {\n        float _2703 = sqrt((float(i_1) + 0.5) / float(_2684)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2703));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2703 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2684);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3600 = int(fa_shadows[25].x + 0.5);\n    if (_3600 < 1)\n    {\n        return 1.0;\n    }\n    bool _3609 = fa_shadows[29].y > 0.5;\n    float _3619 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _3622;\n    if (_3609)\n    {\n        _3622 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _3600 - 1;\n        _3622 = fa_shadow_split_at(param);\n    }\n    if (_3619 > _3622)\n    {\n        return 1.0;\n    }\n    int _3644 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3609)\n    {\n        int _3662 = int(fa_shadows[45].w + 0.5);\n        float _3677 = log2(max(((fa_shadows[45].x * _3619) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _3682 = clamp(int(floor(_3677)), 0, _3662);\n        own = _3682;\n        if (((fa_shadows[25].y > 0.0) && (_3677 > 0.0)) && (_3682 < _3662))\n        {\n            t = clamp((fract(_3677) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _3707 = (_3644 == 2) && (own < _3662);\n        wide = _3707;\n        int _3709;\n        if (_3707)\n        {\n            _3709 = min((own + 2), _3662);\n        }\n        else\n        {\n            _3709 = own;\n        }\n        m = _3709;\n        end = _3662 + 1;\n        tries = _3662 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3725 = _3600 > 1;\n        bool _3732;\n        if (_3725)\n        {\n            _3732 = _3619 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3732 = _3725;\n        }\n        if (_3732)\n        {\n            m = 1;\n        }\n        bool _3736 = _3600 > 2;\n        bool _3743;\n        if (_3736)\n        {\n            _3743 = _3619 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3743 = _3736;\n        }\n        if (_3743)\n        {\n            m = 2;\n        }\n        bool _3747 = _3600 > 3;\n        bool _3754;\n        if (_3747)\n        {\n            _3754 = _3619 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3754 = _3747;\n        }\n        if (_3754)\n        {\n            m = 3;\n        }\n        int _3758 = min(_3600, 4);\n        end = _3758;\n        tries = _3758;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_3609)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _3794 = clamp(dot(n, l), 0.0, 1.0);\n        float _3800 = sqrt(1.0 - (_3794 * _3794));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _3800, min(_3800 / max(_3794, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    int _3963;\n    float _3991;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_3609)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _3848 = fa_vsm_page_at(param_1, param_2);\n            float _3850 = _3848.w;\n            bool _3851 = _3850 >= 0.0;\n            has = _3851;\n            none = (_3850 > (-1.5)) && (!_3851);\n            if (_3851)\n            {\n                vec4 param_3 = _3848;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _3871 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3871;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _3887 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3887;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _3644;\n            float param_25 = fa_shadows[25].w;\n            float _3921 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _3921;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3930 = (v >= 0.0) && (v < 1.0);\n            bool _3941;\n            if (_3930)\n            {\n                _3941 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _3941 = _3930;\n            }\n            if (!_3941)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _3963 = end;\n            }\n            else\n            {\n                _3963 = m + 1;\n            }\n            m = _3963;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3609)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3991 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _3991 = fa_shadows[28].w;\n                }\n                int param_27 = m;\n                float _4010 = fa_shadows[25].y * max(fa_shadow_split_at(param_27) - _3991, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = clamp((_3619 - (fa_shadow_split_at(param_28) - _4010)) / _4010, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3609)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3609)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4059 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_3619 - (fa_shadows[24].x - _4059)) / _4059, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4080;\n        if ((found + 1) < _3600)\n        {\n            _4080 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4080 = 1.0;\n        }\n        s = mix(s, _4080, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4249 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4255;\n    if (_4249)\n    {\n        _4255 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4255 = _4249;\n    }\n    if (_4255)\n    {\n        float _4269 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4277 = vec4(fa_world_pos, 1.0);\n        float _4283 = dot(fa_mesh_fs_params[28], _4277);\n        if (_4283 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4302 = vec2(dot(fa_mesh_fs_params[26], _4277), dot(fa_mesh_fs_params[27], _4277)) / vec2(_4283);\n            float _4307 = (_4302.x * 0.5) + 0.5;\n            float _4311;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4311 = (_4302.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4311 = 0.5 - (_4302.y * 0.5);\n            }\n            bool _4327 = _4307 >= 0.0;\n            bool _4333;\n            if (_4327)\n            {\n                _4333 = _4307 < 1.0;\n            }\n            else\n            {\n                _4333 = _4327;\n            }\n            bool _4339;\n            if (_4333)\n            {\n                _4339 = _4311 >= 0.0;\n            }\n            else\n            {\n                _4339 = _4333;\n            }\n            bool _4345;\n            if (_4339)\n            {\n                _4345 = _4311 < 1.0;\n            }\n            else\n            {\n                _4345 = _4339;\n            }\n            if (_4345)\n            {\n                vec4 _4370 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4307, _4311) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4373 = _4370.w > 0.5;\n                bool _4389;\n                if (_4373)\n                {\n                    _4389 = abs(_4269 - _4370.x) <= (((0.00200000009499490261077880859375 * _4269) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4389 = _4373;\n                }\n                if (_4389)\n                {\n                    rt_hit = true;\n                    rt_vis = _4370.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4396 = !rt_hit;\n    bool _4403;\n    if (!_4396)\n    {\n        _4403 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4403 = _4396;\n    }\n    if (_4403)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4412 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4412;\n    }\n    if (rt_hit)\n    {\n        float _4419;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4419 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4419 = rt_vis;\n        }\n        return _4419;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4442 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4445 = _4442.w > 0.5;\n    bool _4455;\n    if (_4445)\n    {\n        _4455 = abs(d - _4442.x) <= tol;\n    }\n    else\n    {\n        _4455 = _4445;\n    }\n    if (_4455)\n    {\n        best = min(best, mod(floor(_4442.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3280 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3287;\n    if (!_3280)\n    {\n        _3287 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3287 = _3280;\n    }\n    if (_3287)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3300 = fa_light_texel(param);\n    float _3301 = _3300.x;\n    if (_3301 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3310 = int(_3301 + 0.5);\n    int param_1 = _3310;\n    vec4 _3314 = fa_light_texel(param_1);\n    int param_2 = _3310 + 1;\n    vec4 _3319 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3322 = _3314.y;\n    if (_3322 > 0.0)\n    {\n        float _3339 = 1.0 - smoothstep(0.75 * _3322, _3322, length(world - fa_shadows[27].xyz));\n        fade = _3339;\n        if (_3339 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_3314.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3363 = (_3310 + 2) + (face * 6);\n    int param_4 = _3363;\n    int param_5 = _3363 + 1;\n    int param_6 = _3363 + 3;\n    vec4 _3377 = fa_light_texel(param_6);\n    int param_7 = _3363 + 4;\n    vec4 _3382 = fa_light_texel(param_7);\n    int param_8 = _3363 + 5;\n    vec4 _3387 = fa_light_texel(param_8);\n    float _3399 = _3387.x * max(dot(_3377, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3404 = clamp(dot(n, l), 0.0, 1.0);\n    float _3427 = clamp(dot(n, _3377.xyz), -1.0, 1.0);\n    float _3446 = min(sqrt(1.0 - (_3427 * _3427)) / max(abs(dot(n, world - lpos)) / max(dot(_3377, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3449 = _3319.y;\n    float _3451;\n    if (_3449 > 0.0)\n    {\n        _3451 = _3449;\n    }\n    else\n    {\n        _3451 = 1.5 * _3399;\n    }\n    vec4 _3471 = vec4(world + (n * (_3451 * sqrt(1.0 - (_3404 * _3404)))), 1.0);\n    float _3475 = dot(_3377, _3471);\n    float _3478 = _3387.y;\n    if (_3475 < _3478)\n    {\n        return 1.0;\n    }\n    vec2 _3493 = vec2(dot(fa_light_texel(param_4), _3471), dot(fa_light_texel(param_5), _3471)) / vec2(_3475);\n    float _3495 = _3493.x;\n    bool _3498 = _3495 < _3382.x;\n    bool _3507;\n    if (!_3498)\n    {\n        _3507 = _3495 > _3382.z;\n    }\n    else\n    {\n        _3507 = _3498;\n    }\n    bool _3516;\n    if (!_3507)\n    {\n        _3516 = _3493.y < _3382.y;\n    }\n    else\n    {\n        _3516 = _3507;\n    }\n    bool _3525;\n    if (!_3516)\n    {\n        _3525 = _3493.y > _3382.w;\n    }\n    else\n    {\n        _3525 = _3516;\n    }\n    if (_3525)\n    {\n        return 1.0;\n    }\n    float _3531 = _3319.x;\n    float _3533;\n    if (_3531 > 0.0)\n    {\n        _3533 = _3531;\n    }\n    else\n    {\n        _3533 = 1.5 * _3399;\n    }\n    vec2 param_9 = _3493;\n    vec4 param_10 = _3382;\n    float param_11 = _3475 - (_3533 * (1.0 + (0.5 * _3446)));\n    float param_12 = _3399;\n    float param_13 = 1.0;\n    float param_14 = _3387.z * 0.25;\n    float param_15 = (_3399 * min(_3446, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3478, _3387.z);\n    int param_17 = int(_3314.z + 0.5);\n    float param_18 = _3314.w;\n    float _3584 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return mix(1.0, _3584, fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4475 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4481;\n    if (_4475)\n    {\n        _4481 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4481 = _4475;\n    }\n    bool _4487;\n    if (_4481)\n    {\n        _4487 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4487 = _4481;\n    }\n    if (_4487)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4499 = fa_light_texel(param);\n        float _4500 = _4499.z;\n        if (_4500 > 0.5)\n        {\n            traced = true;\n            float _4513 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4519 = ((0.00200000009499490261077880859375 * _4513) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _4525 = vec4(world, 1.0);\n            float _4530 = dot(fa_mesh_fs_params[28], _4525);\n            if (_4530 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4547 = vec2(dot(fa_mesh_fs_params[26], _4525), dot(fa_mesh_fs_params[27], _4525)) / vec2(_4530);\n                float _4552 = (_4547.x * 0.5) + 0.5;\n                float _4556;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4556 = (_4547.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4556 = 0.5 - (_4547.y * 0.5);\n                }\n                bool _4572 = _4552 >= 0.0;\n                bool _4578;\n                if (_4572)\n                {\n                    _4578 = _4552 < 1.0;\n                }\n                else\n                {\n                    _4578 = _4572;\n                }\n                bool _4584;\n                if (_4578)\n                {\n                    _4584 = _4556 >= 0.0;\n                }\n                else\n                {\n                    _4584 = _4578;\n                }\n                bool _4590;\n                if (_4584)\n                {\n                    _4590 = _4556 < 1.0;\n                }\n                else\n                {\n                    _4590 = _4584;\n                }\n                if (_4590)\n                {\n                    ivec2 _4597 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4608 = clamp(ivec2(vec2(_4552, _4556) * fa_mesh_fs_params[24].zw), ivec2(0), _4597 - ivec2(1));\n                    float _4612;\n                    if (_4500 < 1.5)\n                    {\n                        _4612 = 1.0;\n                    }\n                    else\n                    {\n                        _4612 = (_4500 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4627 = texelFetch(fa_screen_tex_fa_shadow_smp, _4608, 0);\n                    bool _4630 = _4627.w > 0.5;\n                    bool _4640;\n                    if (_4630)\n                    {\n                        _4640 = abs(_4513 - _4627.x) <= _4519;\n                    }\n                    else\n                    {\n                        _4640 = _4630;\n                    }\n                    if (_4640)\n                    {\n                        best = mod(floor(_4627.z / _4612), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4608 + ivec2(-1);\n                        ivec2 param_2 = _4597;\n                        float param_3 = _4513;\n                        float param_4 = _4519;\n                        float param_5 = _4612;\n                        float param_6 = best;\n                        float _4665 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4665;\n                        ivec2 param_7 = _4608 + ivec2(0, -1);\n                        ivec2 param_8 = _4597;\n                        float param_9 = _4513;\n                        float param_10 = _4519;\n                        float param_11 = _4612;\n                        float param_12 = _4665;\n                        float _4680 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4680;\n                        ivec2 param_13 = _4608 + ivec2(1, -1);\n                        ivec2 param_14 = _4597;\n                        float param_15 = _4513;\n                        float param_16 = _4519;\n                        float param_17 = _4612;\n                        float param_18 = _4680;\n                        float _4695 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4695;\n                        ivec2 param_19 = _4608 + ivec2(-1, 0);\n                        ivec2 param_20 = _4597;\n                        float param_21 = _4513;\n                        float param_22 = _4519;\n                        float param_23 = _4612;\n                        float param_24 = _4695;\n                        float _4710 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4710;\n                        ivec2 param_25 = _4608 + ivec2(1, 0);\n                        ivec2 param_26 = _4597;\n                        float param_27 = _4513;\n                        float param_28 = _4519;\n                        float param_29 = _4612;\n                        float param_30 = _4710;\n                        float _4725 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4725;\n                        ivec2 param_31 = _4608 + ivec2(-1, 1);\n                        ivec2 param_32 = _4597;\n                        float param_33 = _4513;\n                        float param_34 = _4519;\n                        float param_35 = _4612;\n                        float param_36 = _4725;\n                        float _4740 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4740;\n                        ivec2 param_37 = _4608 + ivec2(0, 1);\n                        ivec2 param_38 = _4597;\n                        float param_39 = _4513;\n                        float param_40 = _4519;\n                        float param_41 = _4612;\n                        float param_42 = _4740;\n                        float _4755 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4755;\n                        ivec2 param_43 = _4608 + ivec2(1);\n                        ivec2 param_44 = _4597;\n                        float param_45 = _4513;\n                        float param_46 = _4519;\n                        float param_47 = _4612;\n                        float param_48 = _4755;\n                        float _4770 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4770;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4773 = !traced;\n    bool _4780;\n    if (!_4773)\n    {\n        _4780 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4780 = _4773;\n    }\n    if (_4780)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _4793 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4793;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6925 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6932;\n    if (!_6925)\n    {\n        _6932 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6932 = _6925;\n    }\n    if (_6932)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6945 = fa_light_texel(param);\n    float _6946 = _6945.y;\n    float len = _6946;\n    if (_6946 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6956 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6964;\n    if (_6956)\n    {\n        _6964 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6964 = _6956;\n    }\n    vec4 _6965;\n    if (_6964)\n    {\n        _6965 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6965 = fa_mesh_fs_params[0];\n    }\n    float _6976 = length(world - _6965.xyz);\n    float _6985 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6976);\n    if (_6985 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6991 = len;\n    float _6994 = min(_6991, 0.89999997615814208984375 * dist);\n    len = _6994;\n    float _6999 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6976);\n    float _7004 = _6999 + (0.5 * _6994);\n    vec3 _7010 = world + (gn * _6999);\n    float _7012 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7073;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7027 = (float(k) + _7012) * 0.083333335816860198974609375;\n        vec3 _7035 = _7010 + (l * (_7027 * len));\n        vec4 _7041 = vec4(_7035, 1.0);\n        float _7046 = dot(fa_mesh_fs_params[28], _7041);\n        if (_7046 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7064 = vec2(dot(fa_mesh_fs_params[26], _7041), dot(fa_mesh_fs_params[27], _7041)) / vec2(_7046);\n        float _7068 = _7064.x * 0.5;\n        float _7069 = _7068 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7073 = (_7064.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7073 = 0.5 - (_7064.y * 0.5);\n        }\n        bool _7089 = _7069 < 0.0;\n        bool _7096;\n        if (!_7089)\n        {\n            _7096 = _7069 >= 1.0;\n        }\n        else\n        {\n            _7096 = _7089;\n        }\n        bool _7103;\n        if (!_7096)\n        {\n            _7103 = _7073 < 0.0;\n        }\n        else\n        {\n            _7103 = _7096;\n        }\n        bool _7110;\n        if (!_7103)\n        {\n            _7110 = _7073 >= 1.0;\n        }\n        else\n        {\n            _7110 = _7103;\n        }\n        if (_7110)\n        {\n            break;\n        }\n        vec4 _7134 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7069, _7073) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7134.w < 0.5)\n        {\n            continue;\n        }\n        float _7152 = (dot(fa_mesh_fs_params[29].xyz, _7035) + fa_mesh_fs_params[29].w) - _7134.x;\n        if ((_7152 > _6999) && (_7152 < _7004))\n        {\n            occ = max(occ, (1.0 - (_7027 * _7027)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7069, 0.5 - _7068), min(_7073, 1.0 - _7073))));\n        }\n    }\n    return 1.0 - (occ * _6985);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7811 = fa_baked_keep(param);\n    if (_7811 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7837 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12266 = _7837.color;\n    float _12267 = _7837.attenuation;\n    float _12268 = _7837.shadow;\n    bool _7840 = _7837.type == 0;\n    if (_7840 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7837.direction;\n        float _7851 = fa_shadow_factor(param_5, param_6);\n        _12268 = _7851;\n        _12266 *= _7851;\n    }\n    else\n    {\n        bool _7862 = _7837.type != 0;\n        bool _7868;\n        if (_7862)\n        {\n            _7868 = _12267 > 0.0;\n        }\n        else\n        {\n            _7868 = _7862;\n        }\n        if (_7868)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7837.direction;\n            float _7887 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12268 = _7887;\n            _12266 *= _7887;\n        }\n    }\n    bool _7897 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7903;\n    if (_7897)\n    {\n        _7903 = _12267 > 0.0;\n    }\n    else\n    {\n        _7903 = _7897;\n    }\n    if (_7903)\n    {\n        float _7910;\n        if (_7840)\n        {\n            _7910 = 1000000000.0;\n        }\n        else\n        {\n            _7910 = _7837._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7837.direction;\n        float param_18 = _7910;\n        float _7928 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12268 *= _7928;\n        _12266 *= _7928;\n    }\n    float _7941 = _12267;\n    float _7942 = _7941 * _7811;\n    _12267 = _7942;\n    vec3 _7946 = _12266;\n    vec3 _7947 = _7946 * _7811;\n    _12266 = _7947;\n    return LightSample(_7837.direction, _7947, _7942, _12268, _7837._distance, _7837.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8018 = v - (n * dot(v, n));\n    vec3 t = _8018;\n    float _8022 = dot(_8018, _8018);\n    float l2 = _8022;\n    if (_8022 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8032;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8032 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8032 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8032;\n        l2 = dot(_8032, _8032);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _8419;\n    if ((j == 0) || (j == 7))\n    {\n        _8419 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8429;\n        if ((j == 3) || (j == 4))\n        {\n            _8429 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8429 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8419 = _8429;\n    }\n    float _8450;\n    if ((j == 1) || (j == 2))\n    {\n        _8450 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8459;\n        if ((j == 5) || (j == 6))\n        {\n            _8459 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8459 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8450 = _8459;\n    }\n    return (pc + (ex * _8419)) + (ey * _8450);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8067 = dot(a, a);\n    float _8071 = dot(b, b);\n    if ((_8067 < 1.0000000195414813782625560981111e-24) || (_8071 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8085 = a * inversesqrt(_8067);\n    vec3 _8090 = b * inversesqrt(_8071);\n    float _8094 = dot(_8085, _8090);\n    float _8097 = abs(_8094);\n    float g = (((((((((((0.0416471660137176513671875 * _8097) - 0.1924748718738555908203125) * _8097) + 0.4179156124591827392578125) * _8097) - 0.616057217121124267578125) * _8097) + 0.777722418308258056640625) * _8097) - 0.999542415142059326171875) * _8097) + 1.570791721343994140625;\n    if (_8094 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8094 * _8094), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8085, _8090) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8154 = a.z > 0.0;\n    bool _8158 = b.z > 0.0;\n    if (_8154 && _8158)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8154 != _8158)\n        {\n            vec3 _8193 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8193.z = 0.0;\n            if (_8154)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8193;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8193;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8193;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8193;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _8242 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _8268 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _8294 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _8320 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _8242;\n    vec3 param_1 = _8268;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _8268;\n    vec3 param_7 = _8294;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _8294;\n    vec3 param_13 = _8320;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _8320;\n    vec3 param_19 = _8242;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _8488 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _8506;\n    for (int k = 0; k < (2 * _8488); k++)\n    {\n        bool _8503 = k >= _8488;\n        if (_8503)\n        {\n            _8506 = k - _8488;\n        }\n        else\n        {\n            _8506 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_8488 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8552 = 2 * _8506;\n            int param_4 = _8552 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8552 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8552 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _8589 = bvec4(_8503);\n        vec4 param_16 = vec4(_8589.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _8589.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _8589.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _8589.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _8600 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8503)\n        {\n            vec2 _12554 = sum;\n            _12554.y = _12554.y + _8600;\n            sum = _12554;\n        }\n        else\n        {\n            vec2 _12557 = sum;\n            _12557.x = _12557.x + _8600;\n            sum = _12557;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8624 = fa_light_base(param);\n    int param_1 = _8624;\n    int param_2 = _8624 + 1;\n    int param_3 = _8624 + 2;\n    int param_4 = _8624 + 4;\n    vec4 _8646 = fa_light_texel(param_4);\n    int param_5 = _8624 + 5;\n    vec4 _8651 = fa_light_texel(param_5);\n    int param_6 = _8624 + 6;\n    vec4 _8656 = fa_light_texel(param_6);\n    float _8657 = _8656.w;\n    vec3 _8662 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8664 = _8657 < 1.5;\n    bool _8671;\n    if (_8664)\n    {\n        _8671 = dot(normalize(fa_light_texel(param_3).xyz), _8662) >= 0.0;\n    }\n    else\n    {\n        _8671 = _8664;\n    }\n    if (_8671)\n    {\n        return vec3(0.0);\n    }\n    bool _8680 = (_8657 > 0.5) && _8664;\n    float _8684 = _8680 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8687 = _8646.xyz;\n    float _8689 = _8646.w;\n    vec3 _8695 = _8651.xyz;\n    float _8697 = _8651.w;\n    vec3 up = _8695 * (_8697 * _8684);\n    float _8703;\n    if (_8680)\n    {\n        _8703 = (3.1415927410125732421875 * _8689) * _8689;\n    }\n    else\n    {\n        _8703 = (4.0 * _8689) * _8697;\n    }\n    if (_8657 > 1.5)\n    {\n        vec3 _8729 = cross(_8687, -_8662);\n        vec3 perp = _8729;\n        float _8733 = dot(_8729, _8729);\n        vec3 _8736;\n        if (_8733 > 1.0000000133514319600180897396058e-10)\n        {\n            _8736 = perp * inversesqrt(_8733);\n        }\n        else\n        {\n            _8736 = _8695;\n        }\n        perp = _8736;\n        up = _8736 * _8697;\n    }\n    float _8757 = max(_8703, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8767 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8767;\n    vec3 param_10 = n;\n    vec3 param_11 = _8662;\n    vec3 param_12 = _8767;\n    vec3 param_13 = n;\n    vec3 param_14 = _8687 * (_8689 * _8684);\n    vec3 param_15 = _8767;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8798 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8798;\n    vec2 param_21 = _8798 + vec2(64.0, 0.0);\n    vec4 _8808 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8657;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8820 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8820.x) + (((f0 * _8808.x) + ((vec3(f90) - f0) * _8808.y)) * _8820.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_8662, _8662)) + _8757) / _8757) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6536 = 1.0 / alpha;\n    return ((2.0 + _6536) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6536)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _6571 = max(dot(L.nc, l), 0.0);\n    float _6577 = max(dot(L.nc, h), 0.0);\n    float _6586 = ((_6577 * _6577) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6586) * _6586)) * (0.5 / max(mix((2.0 * _6571) * L.coat_ndv, _6571 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6571)) * _6571;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8857;\n    if (L.sheen_on)\n    {\n        _8857 = L.sheen_scale;\n    }\n    else\n    {\n        _8857 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8857);\n    vec3 _8870 = normalize(l + v);\n    int param = li;\n    vec3 _8881 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8890 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8870), 0.0);\n        float param_3 = _8890;\n        float param_4 = ndv;\n        result += ((L.sheen * _8881) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8890)) * _8890) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8870;\n        float param_8 = max(dot(v, _8870), 0.0);\n        result += (_8881 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6439 = tdh / at;\n    float _6443 = bdh / ab;\n    float _6455 = ((_6439 * _6439) + (_6443 * _6443)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6455) * _6455);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _6639 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6643 = max(_6639 * 0.25, 1.0);\n    float _6665 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6669 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6665) * pow(sqrt(max(1.0 - (_6665 * _6665), 0.0)), _6639)) * (_6639 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6669) * pow(sqrt(max(1.0 - (_6669 * _6669), 0.0)), _6643)) * (_6643 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6716 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6729 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6795 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6795) * _6795);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6729 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6716);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6729;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6729 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6716, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6716));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5703 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5706 = _5703.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5706 * _5706, exp2((-9.27999973297119140625) * ndv)) * _5706) + _5703.y)) + _5703.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5138 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5145 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5152 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5158 = dot(bx.xyz, d);\n    float _5162 = dot(by.xyz, d);\n    float _5166 = dot(bz.xyz, d);\n    float _5172;\n    if (_5158 > 9.9999999747524270787835121154785e-07)\n    {\n        _5172 = (1.0 - _5138) / _5158;\n    }\n    else\n    {\n        float _5186;\n        if (_5158 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5186 = ((-1.0) - _5138) / _5158;\n        }\n        else\n        {\n            _5186 = 1000000015047466219876688855040.0;\n        }\n        _5172 = _5186;\n    }\n    float tx = _5172;\n    float _5203;\n    if (_5162 > 9.9999999747524270787835121154785e-07)\n    {\n        _5203 = (1.0 - _5145) / _5162;\n    }\n    else\n    {\n        float _5216;\n        if (_5162 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5216 = ((-1.0) - _5145) / _5162;\n        }\n        else\n        {\n            _5216 = 1000000015047466219876688855040.0;\n        }\n        _5203 = _5216;\n    }\n    float ty = _5203;\n    float _5232;\n    if (_5166 > 9.9999999747524270787835121154785e-07)\n    {\n        _5232 = (1.0 - _5152) / _5166;\n    }\n    else\n    {\n        float _5245;\n        if (_5166 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5245 = ((-1.0) - _5152) / _5166;\n        }\n        else\n        {\n            _5245 = 1000000015047466219876688855040.0;\n        }\n        _5232 = _5245;\n    }\n    float _5257 = tx;\n    float _5260 = (_5257 > 0.0) ? _5257 : 1000000015047466219876688855040.0;\n    tx = _5260;\n    float _5261 = ty;\n    float _5264 = (_5261 > 0.0) ? _5261 : 1000000015047466219876688855040.0;\n    ty = _5264;\n    float _5274 = min(_5260, min(_5264, (_5232 > 0.0) ? _5232 : 1000000015047466219876688855040.0));\n    if (_5274 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5290 = (fa_world_pos + (d * _5274)) - posw.xyz;\n    vec3 _5295;\n    if (dot(_5290, _5290) > 1.0000000133514319600180897396058e-10)\n    {\n        _5295 = normalize(_5290);\n    }\n    else\n    {\n        _5295 = d;\n    }\n    return _5295;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4971;\n    if (lv == 0)\n    {\n        _4971 = 0.0;\n    }\n    else\n    {\n        _4971 = res + 2.0;\n    }\n    float _4981;\n    if (lv == 0)\n    {\n        _4981 = 0.0;\n    }\n    else\n    {\n        _4981 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4971, _4981)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5027;\n    if (res > 64.5)\n    {\n        _5027 = 5.0;\n    }\n    else\n    {\n        _5027 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5042 = clamp(rough, 0.0, 1.0) * (_5027 - 1.0);\n    int _5049 = int(min(floor(_5042), _5027 - 2.0));\n    float _5054 = _5042 - float(_5049);\n    vec3 param = d;\n    vec2 _5058 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5049;\n    vec2 param_4 = _5058;\n    vec3 _5068 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5054 < 0.00200000009499490261077880859375)\n    {\n        return _5068;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5049 + 1;\n    vec2 param_8 = _5058;\n    return mix(_5068, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5054));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5321 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5325 = _5321 > 0.0005000000237487256526947021484375;\n    bool _5331;\n    if (_5325)\n    {\n        _5331 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5331 = _5325;\n    }\n    if (_5331)\n    {\n        float _5337 = rough * rough;\n        float _5366 = 0.60000002384185791015625 * _5337;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5337)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5366, 0.0500000007450580596923828125 + _5366, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5337 * 0.60000002384185791015625)) * _5321;\n    }\n    vec4 _5430;\n    vec4 _5451;\n    vec4 _5465;\n    vec4 _5479;\n    vec4 _5493;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5321;\n        bool _5420;\n        if (_5325)\n        {\n            _5420 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5420 = _5325;\n        }\n        bool run = _5420;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5430 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5430 = fa_mesh_fs_params[47];\n            }\n            origin = _5430.xy;\n            res = _5430.z;\n            wgt = _5430.w;\n            run = _5430.w > 0.0;\n            if (t == 1)\n            {\n                _5451 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5451 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5465 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5465 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5479 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5479 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5493 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5493 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5451;\n                vec4 param_2 = _5465;\n                vec4 param_3 = _5479;\n                vec4 param_4 = _5493;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6259 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6259, _6259) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6259), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6287;\n            if (L.aniso >= 0.0)\n            {\n                _6287 = L.b;\n            }\n            else\n            {\n                _6287 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6287, v), _6287), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6318 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6318.x) + (vec3(L.f90) * _6318.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6388 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6388.x) + _6388.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7255 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7259 = fa_xm_origin(param_1);\n    vec2 _7265 = (uv * _7255) - vec2(0.5);\n    vec2 _7268 = fract(_7265);\n    vec2 _7271 = floor(_7265);\n    vec2 param_2 = _7255;\n    vec2 param_3 = _7259;\n    vec2 param_4 = _7271;\n    vec2 param_5 = _7255;\n    vec2 param_6 = _7259;\n    vec2 param_7 = _7271 + vec2(1.0, 0.0);\n    vec2 param_8 = _7255;\n    vec2 param_9 = _7259;\n    vec2 param_10 = _7271 + vec2(0.0, 1.0);\n    vec2 param_11 = _7255;\n    vec2 param_12 = _7259;\n    vec2 param_13 = _7271 + vec2(1.0);\n    vec3 _7313 = vec3(_7268.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _7313), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _7313), vec3(_7268.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _7332 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _7336 = clamp(lod, 0.0, _7332);\n    int _7340 = int(floor(_7336));\n    int param = _7340;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _7350 = float(_7340);\n    float _7351 = _7336 - _7350;\n    bool _7353 = _7351 > 0.001000000047497451305389404296875;\n    bool _7360;\n    if (_7353)\n    {\n        _7360 = _7350 < _7332;\n    }\n    else\n    {\n        _7360 = _7353;\n    }\n    if (_7360)\n    {\n        int param_2 = _7340 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_7351));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7386 = fa_env_brdf(param, param_1);\n    vec3 _7410 = ((vec3(1.0) - clamp((f0 * _7386.x) + (vec3(f90) * _7386.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _7410;\n    float _7416 = max(s.thickness, 0.0);\n    bool _7421 = _7416 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7421)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _7416);\n    }\n    bool _7446 = fa_mesh_fs_params[30].w > 1.5;\n    bool _7452;\n    if (_7446)\n    {\n        _7452 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _7452 = _7446;\n    }\n    bool _7459;\n    if (!_7452)\n    {\n        _7459 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _7459 = _7452;\n    }\n    if (_7459)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _7474 = vec4(fa_world_pos, 1.0);\n    float _7479 = dot(fa_mesh_fs_params[28], _7474);\n    vec2 uv0 = vec2(0.5);\n    if (_7479 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _7497 = vec2(dot(fa_mesh_fs_params[26], _7474), dot(fa_mesh_fs_params[27], _7474)) / vec2(_7479);\n        float _7505;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7505 = (_7497.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7505 = 0.5 - (_7497.y * 0.5);\n        }\n        uv0 = vec2((_7497.x * 0.5) + 0.5, _7505);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _7526 = fa_xm_size(param_2);\n        vec2 _7534 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _7526);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_7534), 0).w > 0.5)\n        {\n            int _7554 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7577 = abs(dx) > _7554;\n                    bool _7585;\n                    if (!_7577)\n                    {\n                        _7585 = abs(dy) > _7554;\n                    }\n                    else\n                    {\n                        _7585 = _7577;\n                    }\n                    if (_7585)\n                    {\n                        continue;\n                    }\n                    vec4 _7606 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_7534 + vec2(float(dx), float(dy)), vec2(0.0), _7526 - vec2(1.0))), 0);\n                    if (_7606.w > 0.5)\n                    {\n                        acc += _7606.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7410 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_7421)\n    {\n        vec4 _7654 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _7416), 1.0);\n        float _7659 = dot(fa_mesh_fs_params[28], _7654);\n        uv = vec2(0.5);\n        if (_7659 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _7676 = vec2(dot(fa_mesh_fs_params[26], _7654), dot(fa_mesh_fs_params[27], _7654)) / vec2(_7659);\n            float _7684;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _7684 = (_7676.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7684 = 0.5 - (_7676.y * 0.5);\n            }\n            uv = vec2((_7676.x * 0.5) + 0.5, _7684);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4121 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4124;\n            if (_4121 == 0)\n            {\n                _4124 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4132;\n                if (_4121 == 1)\n                {\n                    _4132 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4140;\n                    if (_4121 == 2)\n                    {\n                        _4140 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4148;\n                        if (_4121 == 3)\n                        {\n                            _4148 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4158 = bvec3(_4121 == 4);\n                            _4148 = vec3(_4158.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4158.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4158.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4140 = _4148;\n                    }\n                    _4132 = _4140;\n                }\n                _4124 = _4132;\n            }\n            paint = mix(_4124, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4180 = int(fa_shadows[25].x + 0.5);\n    float _4190 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4193 = _4180 > 0;\n    bool _4202;\n    if (_4193)\n    {\n        int param = _4180 - 1;\n        _4202 = _4190 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4202 = _4193;\n    }\n    if (_4202)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4206 = _4180 > 1;\n        bool _4213;\n        if (_4206)\n        {\n            _4213 = _4190 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4213 = _4206;\n        }\n        if (_4213)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4217 = _4180 > 2;\n        bool _4224;\n        if (_4217)\n        {\n            _4224 = _4190 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4224 = _4217;\n        }\n        if (_4224)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4228 = _4180 > 3;\n        bool _4235;\n        if (_4228)\n        {\n            _4235 = _4190 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4235 = _4228;\n        }\n        if (_4235)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9013 = ivec2(frag) & ivec2(3);\n    int _9016 = _9013.x;\n    int _9019 = _9013.y;\n    int _9020 = _9019 & 1;\n    int _9033 = _9019 >> 1;\n    return (float((4 * ((2 * ((_9016 & 1) ^ _9020)) + _9020)) + ((2 * ((_9016 >> 1) ^ _9033)) + _9033)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9056 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9056)\n    {\n        vec3 param = c;\n        vec3 _9061 = fa_linear_to_srgb(param);\n        c = _9061;\n    }\n    float _9066 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9071;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9081;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9081 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9081 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9081, 0.0);\n        _9071 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9071 = 0.5;\n    }\n    c = floor((c * _9066) + vec3(_9071)) / vec3(_9066);\n    if (_9056)\n    {\n        vec3 param_2 = c;\n        vec3 _9111 = fa_srgb_to_linear(param_2);\n        c = _9111;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11787 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11787 = -_11787;\n    }\n    vec2 param = fa_uv;\n    vec2 _10926 = fa_retro_uv(param);\n    bool _10933 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10941;\n    if (_10933)\n    {\n        _10941 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10941 = _10933;\n    }\n    vec4 _10942;\n    if (_10941)\n    {\n        _10942 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10942 = fa_mesh_fs_params[0];\n    }\n    vec3 _10954 = normalize(_10942.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11787, fa_world_tangent, _10926, fa_vertex_color, _10954, gl_FrontFacing);\n    Surface _10962 = fa_standard_surface(param_2);\n    vec3 _11818 = _10962.albedo;\n    float _11819 = _10962.alpha;\n    vec3 _11820 = _10962.normal;\n    float _11821 = _10962.metallic;\n    float _11822 = _10962.roughness;\n    float _11823 = _10962.occlusion;\n    vec3 _11824 = _10962.emission;\n    float _11825 = _10962.clearcoat;\n    float _11826 = _10962.clearcoat_roughness;\n    vec3 _11827 = _10962.sheen_color;\n    float _11828 = _10962.sheen_roughness;\n    float _11829 = _10962.anisotropy;\n    float _11830 = _10962.anisotropy_rotation;\n    float _11831 = _10962.specular;\n    float _11832 = _10962.ior;\n    vec3 _11833 = _10962.specular_color;\n    float _11834 = _10962.transmission;\n    float _11835 = _10962.thickness;\n    vec3 _11836 = _10962.attenuation_color;\n    float _11837 = _10962.attenuation_distance;\n    float _11838 = _10962.hair;\n    float _11839 = _10962.hair_shift;\n    float _11840 = _10962.hair_secondary_shift;\n    vec3 _11841 = _10962.hair_secondary_color;\n    float _11842 = _10962.hair_wrap;\n    vec2 _11843 = _10962.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11787, fa_world_tangent, _10926, fa_vertex_color, _10954, gl_FrontFacing);\n    Surface param_4 = _10962;\n    surface(param_3, param_4);\n    _11818 = param_4.albedo;\n    _11819 = param_4.alpha;\n    _11820 = param_4.normal;\n    _11821 = param_4.metallic;\n    _11822 = param_4.roughness;\n    _11823 = param_4.occlusion;\n    _11824 = param_4.emission;\n    _11825 = param_4.clearcoat;\n    _11826 = param_4.clearcoat_roughness;\n    _11827 = param_4.sheen_color;\n    _11828 = param_4.sheen_roughness;\n    _11829 = param_4.anisotropy;\n    _11830 = param_4.anisotropy_rotation;\n    _11831 = param_4.specular;\n    _11832 = param_4.ior;\n    _11833 = param_4.specular_color;\n    _11834 = param_4.transmission;\n    _11835 = param_4.thickness;\n    _11836 = param_4.attenuation_color;\n    _11837 = param_4.attenuation_distance;\n    _11838 = param_4.hair;\n    _11839 = param_4.hair_shift;\n    _11840 = param_4.hair_secondary_shift;\n    _11841 = param_4.hair_secondary_color;\n    _11842 = param_4.hair_wrap;\n    _11843 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11787;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11818 = param_7;\n    _11820 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843);\n        vec3 param_10 = _11787;\n        fa_apply_weather(param_9, param_10);\n        _11818 = param_9.albedo;\n        _11819 = param_9.alpha;\n        _11820 = param_9.normal;\n        _11821 = param_9.metallic;\n        _11822 = param_9.roughness;\n        _11823 = param_9.occlusion;\n        _11824 = param_9.emission;\n        _11825 = param_9.clearcoat;\n        _11826 = param_9.clearcoat_roughness;\n        _11827 = param_9.sheen_color;\n        _11828 = param_9.sheen_roughness;\n        _11829 = param_9.anisotropy;\n        _11830 = param_9.anisotropy_rotation;\n        _11831 = param_9.specular;\n        _11832 = param_9.ior;\n        _11833 = param_9.specular_color;\n        _11834 = param_9.transmission;\n        _11835 = param_9.thickness;\n        _11836 = param_9.attenuation_color;\n        _11837 = param_9.attenuation_distance;\n        _11838 = param_9.hair;\n        _11839 = param_9.hair_shift;\n        _11840 = param_9.hair_secondary_shift;\n        _11841 = param_9.hair_secondary_color;\n        _11842 = param_9.hair_wrap;\n        _11843 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11818;\n    }\n    else\n    {\n        vec3 _11014 = normalize(_11820);\n        float _11021 = clamp(_11821, 0.0, 1.0);\n        float _11025 = clamp(_11822, 0.0500000007450580596923828125, 1.0);\n        float _11029 = _11025 * _11025;\n        float _11033 = _11029 * _11029;\n        float _11038 = max(dot(_11014, _10954), 9.9999997473787516355514526367188e-05);\n        float _11044 = 1.0 - _11021;\n        float _11045 = clamp(_11834, 0.0, 1.0) * _11044;\n        vec3 _11054 = (_11818 * _11044) * (1.0 - _11045);\n        vec3 _11061 = mix(vec3(0.039999999105930328369140625), _11818, vec3(_11021));\n        vec3 f0 = _11061;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _11787, fa_world_tangent, _10926, fa_vertex_color, _10954, gl_FrontFacing);\n        Surface param_12 = Surface(_11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843);\n        vec3 param_13 = _11014;\n        vec3 param_14 = _10954;\n        float param_15 = _11021;\n        float param_16 = _11025;\n        vec3 param_17 = _11061;\n        FaLayers _11077 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _11014;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _11054) * _11823;\n        if (_11077.on)\n        {\n            lit *= _11077.base_scale;\n        }\n        int _11099 = fa_cl_ndir + fa_cl_local;\n        float _11187;\n        for (int ln = 0; ln < _11099; ln++)\n        {\n            int param_19 = ln;\n            int _11112 = fa_cl_light(param_19);\n            int param_20 = _11112;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _11787;\n            bool _11125 = fa_mesh_fs_params[58].x > 0.0;\n            bool _11132;\n            if (_11125)\n            {\n                int param_21 = _11112;\n                _11132 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _11132 = _11125;\n            }\n            if (_11132)\n            {\n                int param_22 = _11112;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _11787;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _11112;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _11151 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11158 = dot(_11014, _11151.direction);\n            float _11159 = max(_11158, 0.0);\n            float _11165 = _11151.attenuation * _11151.shadow;\n            vec3 _11170 = normalize(_11151.direction + _10954);\n            float _11175 = max(dot(_11014, _11170), 0.0);\n            float _11180 = max(dot(_10954, _11170), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11077.on)\n                {\n                    _11187 = _11077.f90;\n                }\n                else\n                {\n                    _11187 = 1.0;\n                }\n                int param_28 = _11112;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _11014;\n                vec3 param_31 = _10954;\n                vec3 param_32 = _11054;\n                vec3 param_33 = f0;\n                float param_34 = _11187;\n                float param_35 = _11025;\n                float param_36 = _11038;\n                float param_37 = _11165;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_11077.on)\n                {\n                    FaLayers param_38 = _11077;\n                    vec3 param_39 = area;\n                    int param_40 = _11112;\n                    vec3 param_41 = _11014;\n                    vec3 param_42 = _10954;\n                    vec3 param_43 = _11151.direction;\n                    float param_44 = _11038;\n                    float param_45 = _11165;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11077.on)\n                {\n                    FaLayers param_46 = _11077;\n                    vec3 param_47 = _11054;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _11014;\n                    vec3 param_50 = _10954;\n                    vec3 param_51 = _11151.direction;\n                    vec3 param_52 = _11170;\n                    float param_53 = _11159;\n                    float param_54 = _11038;\n                    float param_55 = _11175;\n                    float param_56 = _11180;\n                    float param_57 = _11029;\n                    float param_58 = _11033;\n                    int param_59 = _11112;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11165));\n                }\n                else\n                {\n                    float _11289 = ((_11175 * _11175) * (_11033 - 1.0)) + 1.0;\n                    int param_60 = _11112;\n                    lit += (((_11054 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _11180, 5.0))) * (((_11033 / ((3.1415927410125732421875 * _11289) * _11289)) * (0.5 / max(mix((2.0 * _11159) * _11038, _11159 + _11038, _11029), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11159))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11159 * _11165));\n                }\n            }\n            if (_11125 && (!fa_light_is_area))\n            {\n                float _11357 = clamp(-_11158, 0.0, 1.0);\n                if (_11357 > 0.0)\n                {\n                    int param_61 = _11112;\n                    lit += (((_11054 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11165 * _11357) * pow(clamp(dot(_10954, -_11151.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _11077;\n        vec3 param_63 = _11014;\n        vec3 param_64 = _10954;\n        vec3 param_65 = f0;\n        float param_66 = _11025;\n        float param_67 = _11823;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_11045 > 0.0)\n        {\n            float _11418;\n            if (_11077.on)\n            {\n                _11418 = _11077.f90;\n            }\n            else\n            {\n                _11418 = 1.0;\n            }\n            float _11426;\n            if (_11077.on)\n            {\n                _11426 = _11077.base_scale;\n            }\n            else\n            {\n                _11426 = 1.0;\n            }\n            Surface param_68 = Surface(_11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843);\n            vec3 param_69 = _11014;\n            vec3 param_70 = _10954;\n            float param_71 = _11025;\n            vec3 param_72 = f0;\n            float param_73 = _11418;\n            float param_74 = _11426;\n            float param_75 = _11045;\n            float param_76 = fa_tr_blend;\n            vec3 _11450 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _11450;\n        }\n        result = lit;\n    }\n    vec3 _11457 = result;\n    vec3 _11458 = _11457 + _11824;\n    result = _11458;\n    vec3 param_77 = _11458;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _11467 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11474;\n    if (!_11467)\n    {\n        _11474 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11474 = _11467;\n    }\n    if (_11474)\n    {\n        bool _11490;\n        if (_10933)\n        {\n            _11490 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11490 = _10933;\n        }\n        vec4 _11491;\n        if (_11490)\n        {\n            _11491 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11491 = fa_mesh_fs_params[0];\n        }\n        vec3 _11501 = fa_world_pos - _11491.xyz;\n        float _11507 = dot(_11501, fa_mesh_fs_params[9].xyz);\n        bool _11511 = fa_mesh_fs_params[9].w > 0.5;\n        float _11512;\n        if (_11511)\n        {\n            _11512 = _11507;\n        }\n        else\n        {\n            _11512 = length(_11501);\n        }\n        float _11524 = _11512 - fa_mesh_fs_params[8].x;\n        if (_11524 > 0.0)\n        {\n            float _11533 = fa_mesh_fs_params[7].w * _11524;\n            float tau = _11533 * _11533;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11549;\n                if (_11511)\n                {\n                    _11549 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11507);\n                }\n                else\n                {\n                    bool _11569;\n                    if (_10933)\n                    {\n                        _11569 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11569 = _10933;\n                    }\n                    vec4 _11570;\n                    if (_11569)\n                    {\n                        _11570 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11570 = fa_mesh_fs_params[0];\n                    }\n                    _11549 = _11570.y;\n                }\n                float _11589 = mix(_11549, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11512, 0.0, 1.0));\n                float _11593 = fa_world_pos.y - _11589;\n                float _11598 = _11589 - fa_mesh_fs_params[8].z;\n                float _11603 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11606 = _11598 <= 0.0;\n                bool _11607 = !_11606;\n                bool _11613;\n                if (_11607)\n                {\n                    _11613 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11613 = _11606;\n                }\n                float _11614;\n                if (_11613)\n                {\n                    _11614 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11614 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11598, 80.0));\n                }\n                bool _11641;\n                if (_11607)\n                {\n                    _11641 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11641 = _11606;\n                }\n                float _11642;\n                if (_11641)\n                {\n                    _11642 = fa_mesh_fs_params[8].y * _11598;\n                }\n                else\n                {\n                    _11642 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11598, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11667 = _11603 <= 0.0;\n                bool _11674;\n                if (!_11667)\n                {\n                    _11674 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11674 = _11667;\n                }\n                float _11675;\n                if (_11674)\n                {\n                    _11675 = fa_mesh_fs_params[8].y * _11603;\n                }\n                else\n                {\n                    _11675 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11603, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11702;\n                if (abs(_11593) < 0.001000000047497451305389404296875)\n                {\n                    _11702 = _11614;\n                }\n                else\n                {\n                    _11702 = (_11675 - _11642) / _11593;\n                }\n                tau += (_11524 * max(_11702, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11512 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11755 = 1.0 - fa_tr_blend;\n        result /= vec3(_11755);\n        _11819 *= _11755;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _11772 = fa_retro_depth(param_79);\n        result = _11772;\n    }\n    fa_frag_color = vec4(result, _11819);\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_752",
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
            "inst_name": "_2451",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_752",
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
            "inst_name": "_2451",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_752",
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
            "inst_name": "_2451",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_752",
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
            "inst_name": "_2451",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _229) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _364;\n    if (has_prev)\n    {\n        _364 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _364 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _379 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _635 = _379.uv;\n    VertexData param_6 = _379;\n    vertex(param_6);\n    _635 = param_6.uv;\n    mat4 _387 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _394 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _413 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _394;\n    vec4 clip = _413;\n    vec4 param_7 = _413;\n    vec4 _419 = fa_retro_snap(param_7);\n    clip = _419;\n    vec2 param_8 = _635;\n    vec4 param_9 = _419;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_387 * _394).z;\n    fa_pre_r0 = vec3(_387[0].x, _387[1].x, _387[2].x);\n    fa_pre_r1 = vec3(_387[0].y, _387[1].y, _387[2].y);\n    fa_pre_r2 = vec3(_387[0].z, _387[1].z, _387[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_364)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _394).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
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
