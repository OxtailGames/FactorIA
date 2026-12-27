{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
  "slang": "glsl430",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6075[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7536;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _7536 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7536 = uv;\n    }\n    return _7536;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1634 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1641;\n    if (!_1634)\n    {\n        _1641 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1641 = _1634;\n    }\n    bool _1649;\n    if (!_1641)\n    {\n        _1649 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1649 = _1641;\n    }\n    bool _1656;\n    if (!_1649)\n    {\n        _1656 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1656 = _1649;\n    }\n    bool _1663;\n    if (!_1656)\n    {\n        _1663 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1663 = _1656;\n    }\n    if (_1663)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1673 = vec4(world_pos, 1.0);\n    float _1679 = dot(fa_mesh_fs_params[16], _1673);\n    if (!(_1679 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1701 = vec2(dot(fa_mesh_fs_params[14], _1673), dot(fa_mesh_fs_params[15], _1673)) / vec2(_1679);\n    int _1705 = int(fa_mesh_fs_params[18].x);\n    int _1709 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1709) + clamp(int(floor(((_1701.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1709 - 1)) * _1705)) + clamp(int(floor(((_1701.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1705 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1785 = fa_cluster_texel(param);\n    return ivec2(int(_1785.x), int(_1785.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7068 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7071 = fwidth(_7068);\n    bool _7074 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7081;\n    if (!_7074)\n    {\n        _7081 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7081 = _7074;\n    }\n    if (_7081)\n    {\n        fa_rt_slope = min(1.5 * _7071, 0.100000001490116119384765625 * _7068);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7096 = fa_cluster_lookup(param);\n    fa_cl_slot = _7096.x;\n    fa_cl_local = _7096.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7520 = fa_linear_to_srgb(param);\n        c = _7520;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7528 = fa_srgb_to_linear(param_1);\n            c = _7528;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _490;\n    if (i.front_facing)\n    {\n        _490 = i.world_normal;\n    }\n    else\n    {\n        _490 = -i.world_normal;\n    }\n    vec3 _514 = normalize(i.world_tangent.xyz - (_490 * dot(_490, i.world_tangent.xyz)));\n    vec3 _542 = normalize(((_514 * m.x) + ((cross(_490, _514) * i.world_tangent.w) * m.y)) + (_490 * m.z));\n    vec3 _545;\n    if (i.front_facing)\n    {\n        _545 = _542;\n    }\n    else\n    {\n        _545 = -_542;\n    }\n    return _545;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7682 = fa_tex_fix(param_2, param_3);\n    vec4 _10918 = base_t;\n    _10918.x = _7682.x;\n    _10918.y = _7682.y;\n    _10918.z = _7682.z;\n    base_t = _10918;\n    vec4 _7696 = (_10918 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10626 = i.world_normal;\n    vec2 _10649 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7731 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_7731 * 2.0) - vec3(1.0);\n        bool _7738 = fa_mesh_fs_params[57].w > 0.5;\n        bool _7745;\n        if (_7738)\n        {\n            _7745 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _7745 = _7738;\n        }\n        if (_7745)\n        {\n            _10649 = m.xy;\n        }\n        else\n        {\n            vec3 _7754 = m;\n            vec2 _7756 = _7754.xy * fa_mesh_fs_params[6].x;\n            vec3 _10926 = _7754;\n            _10926.x = _7756.x;\n            _10926.y = _7756.y;\n            m = _10926;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10926;\n            _10626 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _7786 = fa_tex_fix(param_12, param_13);\n    vec4 _10929 = mrt;\n    _10929.x = _7786.x;\n    _10929.y = _7786.y;\n    _10929.z = _7786.z;\n    mrt = _10929;\n    vec4 _7816 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _7816.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _7827 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _7859 = fa_tex_fix(param_20, param_21);\n    float _10631 = fa_mesh_fs_params[20].x;\n    float _10632 = fa_mesh_fs_params[20].y;\n    float _10635 = fa_mesh_fs_params[20].z;\n    float _10634 = fa_mesh_fs_params[21].w;\n    float _10637 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10631 *= _7827.y;\n            _10632 *= _7827.z;\n            _10634 *= _7816.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10635 *= mrt.x;\n            _10637 *= mrt.w;\n        }\n    }\n    return Surface(_7696.xyz, _7696.w, _10626, clamp(fa_mesh_fs_params[5].x * _7786.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7786.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7827.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7859), _10631, _10632, fa_mesh_fs_params[21].xyz, _10634, _10635, fa_mesh_fs_params[20].w, _10637, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10649);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1865 = rect.zw - rect.xy;\n    vec2 _1869 = _1865 * atlas;\n    vec2 _1873 = ddx * _1869;\n    vec2 _1877 = ddy * _1869;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1865), clamp(0.5 * log2(max(max(dot(_1873, _1873), dot(_1877, _1877)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1910 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1917;\n    if (!_1910)\n    {\n        _1917 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1917 = _1910;\n    }\n    if (_1917)\n    {\n        return;\n    }\n    vec3 _1923 = dFdx(world_pos);\n    vec3 _1926 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1930 = fa_cluster_texel(param);\n    int _1934 = int(_1930.w);\n    if (_1934 < 1)\n    {\n        return;\n    }\n    int _1944 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1944;\n    vec4 _1948 = fa_light_texel(param_1);\n    vec2 _1951 = _1948.yz;\n    int _1955 = int(_1948.w);\n    int param_2 = _1944 + 1;\n    vec4 _1960 = fa_light_texel(param_2);\n    float _1961 = _1960.x;\n    int _1967 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1971 = int(_1930.z);\n    vec3 _2236;\n    for (int k = 0; k < _1934; k++)\n    {\n        int _1984 = _1971 + k;\n        int param_3 = _1955 + (_1984 >> 2);\n        int _2001 = (_1944 + 2) + (int(fa_light_texel(param_3)[_1984 & 3]) * 7);\n        int param_4 = _2001 + 6;\n        vec4 _2006 = fa_light_texel(param_4);\n        if (((int(_2006.w + 0.5) >> _1967) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2001;\n        vec4 _2021 = fa_light_texel(param_5);\n        int param_6 = _2001 + 1;\n        vec4 _2026 = fa_light_texel(param_6);\n        int param_7 = _2001 + 2;\n        vec4 _2031 = fa_light_texel(param_7);\n        vec3 _2034 = _2021.xyz;\n        float _2039 = dot(_2034, world_pos) + _2021.w;\n        vec3 _2041 = _2026.xyz;\n        float _2046 = dot(_2041, world_pos) + _2026.w;\n        vec3 _2048 = _2031.xyz;\n        float _2053 = dot(_2048, world_pos) + _2031.w;\n        bool _2058 = abs(_2039) > 0.5;\n        bool _2066;\n        if (!_2058)\n        {\n            _2066 = abs(_2046) > 0.5;\n        }\n        else\n        {\n            _2066 = _2058;\n        }\n        bool _2074;\n        if (!_2066)\n        {\n            _2074 = abs(_2053) > 0.5;\n        }\n        else\n        {\n            _2074 = _2066;\n        }\n        if (_2074)\n        {\n            continue;\n        }\n        float _2089 = clamp(dot(geo_normal, normalize(_2048)) * _2006.z, 0.0, 1.0);\n        if (_2089 <= 0.0)\n        {\n            continue;\n        }\n        float _2109 = (clamp((0.5 - abs(_2053)) * 10.0, 0.0, 1.0) * _2089) * _2006.x;\n        vec2 _2117 = vec2(_2039 + 0.5, 0.5 - _2046);\n        vec2 _2127 = vec2(dot(_2034, _1923), dot(_2041, _1923));\n        vec2 _2137 = vec2(dot(_2034, _1926), dot(_2041, _1926));\n        int param_8 = _2001 + 5;\n        vec4 _2142 = fa_light_texel(param_8);\n        int param_9 = _2001 + 3;\n        vec4 _2147 = fa_light_texel(param_9);\n        int param_10 = _2001 + 4;\n        vec4 _2152 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2142.xyz;\n        bool _2162 = _2147.z > _2147.x;\n        if (_2162)\n        {\n            vec4 param_11 = _2147;\n            vec2 param_12 = _2117;\n            vec2 param_13 = _1951;\n            vec2 param_14 = _2127;\n            vec2 param_15 = _2137;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1961 > 0.5) && (_1961 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2188 = fa_dc_to_linear(param_16);\n                vec4 _10727 = tx;\n                _10727.x = _2188.x;\n                _10727.y = _2188.y;\n                _10727.z = _2188.z;\n                tx = _10727;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2109 * tex_a) * _2142.w, 0.0, 1.0)));\n        if (_2152.z > _2152.x)\n        {\n            vec4 param_17 = _2152;\n            vec2 param_18 = _2117;\n            vec2 param_19 = _1951;\n            vec2 param_20 = _2127;\n            vec2 param_21 = _2137;\n            vec4 _2232 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1961 > 1.5)\n            {\n                vec3 param_22 = _2232.xyz;\n                vec3 _2242 = fa_dc_to_srgb(param_22);\n                _2236 = _2242;\n            }\n            else\n            {\n                _2236 = _2232.xyz;\n            }\n            vec3 _2251 = (_2236 * 2.0) - vec3(1.0);\n            vec2 _2256 = _2251.xy * _2006.y;\n            vec3 _2278 = (normalize(_2034) * _2256.x) + (normalize(_2041) * _2256.y);\n            vec3 _2281 = normalize(normal);\n            normal = normalize(mix(_2281, normalize((_2281 * max(_2251.z, 0.0500000007450580596923828125)) + (_2278 - (_2281 * dot(_2281, _2278)))), vec3(clamp(_2109 * (_2162 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8190 = ix < org.x;\n    bool _8199;\n    if (!_8190)\n    {\n        _8199 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8199 = _8190;\n    }\n    bool _8207;\n    if (!_8199)\n    {\n        _8207 = iz < org.y;\n    }\n    else\n    {\n        _8207 = _8199;\n    }\n    bool _8216;\n    if (!_8207)\n    {\n        _8216 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8216 = _8207;\n    }\n    if (_8216)\n    {\n        return 0.0;\n    }\n    int _8226 = ((ix & 31) * 32) + (iz & 31);\n    int _8231 = base + (_8226 >> 2);\n    vec4 _8242 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8231 & 1023, _8231 >> 10), 0);\n    int _8245 = _8226 & 3;\n    float _8249;\n    if (_8245 == 0)\n    {\n        _8249 = _8242.x;\n    }\n    else\n    {\n        float _8257;\n        if (_8245 == 1)\n        {\n            _8257 = _8242.y;\n        }\n        else\n        {\n            float _8265;\n            if (_8245 == 2)\n            {\n                _8265 = _8242.z;\n            }\n            else\n            {\n                _8265 = _8242.w;\n            }\n            _8257 = _8265;\n        }\n        _8249 = _8257;\n    }\n    return float(y < (_8249 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8295 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8300 = _8295.xz - vec2(0.5);\n    vec2 _8303 = floor(_8300);\n    vec2 _8307 = _8300 - _8303;\n    int _8311 = int(_8303.x);\n    int _8315 = int(_8303.y);\n    int _8319 = int(fa_mesh_fs_params[62].x);\n    ivec2 _8327 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _8311;\n    int param_1 = _8315;\n    float _8335 = _8295.y;\n    float param_2 = _8335;\n    int param_3 = _8319;\n    ivec2 param_4 = _8327;\n    int _8343 = _8311 + 1;\n    int param_5 = _8343;\n    int param_6 = _8315;\n    float param_7 = _8335;\n    int param_8 = _8319;\n    ivec2 param_9 = _8327;\n    int _8357 = _8315 + 1;\n    int param_10 = _8311;\n    int param_11 = _8357;\n    float param_12 = _8335;\n    int param_13 = _8319;\n    ivec2 param_14 = _8327;\n    int param_15 = _8343;\n    int param_16 = _8357;\n    float param_17 = _8335;\n    int param_18 = _8319;\n    ivec2 param_19 = _8327;\n    float _8387 = _8307.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8387), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8387), _8307.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7977 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _7987 = _7977 + vec3(dot(_7977, _7977.yzx + vec3(33.3300018310546875)));\n    return fract((_7987.x + _7987.y) * _7987.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8001 = floor(p);\n    vec2 _8004 = fract(p);\n    vec2 _8012 = (_8004 * _8004) * (vec2(3.0) - (_8004 * 2.0));\n    vec2 _8017 = mod(_8001, vec2(period));\n    vec2 _8024 = mod(_8001 + vec2(1.0), vec2(period));\n    vec2 param = _8017;\n    vec2 param_1 = vec2(_8024.x, _8017.y);\n    float _8036 = _8012.x;\n    vec2 param_2 = vec2(_8017.x, _8024.y);\n    vec2 param_3 = _8024;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8036), mix(fa_hash21(param_2), fa_hash21(param_3), _8036), _8012.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8079 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8079 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8087 = xz * 3.0;\n    vec2 _8093 = mod(floor(_8087), vec2(3840.0));\n    vec2 param = _8093 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8111 = fract(_8087) - vec2(0.5);\n    vec2 param_1 = _8093 + vec2(3.0);\n    vec2 param_2 = _8093 + vec2(29.0);\n    vec2 _8129 = _8111 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8093 + vec2(17.0);\n    float _8141 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8144 = length(_8129);\n    float _8149 = _8144 - (_8141 * 0.3499999940395355224609375);\n    return (_8129 / vec2(max(_8144, 9.9999997473787516355514526367188e-05))) * ((sin(_8149 * 70.0) * (((1.0 - _8141) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8149)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8111.x), abs(_8111.y))))) * _8079);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8403 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _8403;\n    float _8407 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _8407;\n    float _8411 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _8411;\n    if (((_8403 <= 0.0) && (_8407 <= 0.0)) && (_8411 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8429 = 1.0 - fa_shelter(param);\n    float _8431 = wet;\n    float _8432 = _8431 * _8429;\n    wet = _8432;\n    float _8434 = snow;\n    float _8435 = _8434 * _8429;\n    snow = _8435;\n    float _8437 = pud;\n    float _8438 = _8437 * _8429;\n    pud = _8438;\n    if (((_8432 <= 0.0) && (_8435 <= 0.0)) && (_8438 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8453 = s.normal;\n    float _8457 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8453).y);\n    float _8460 = s.metallic;\n    float _8462 = 1.0 - clamp(_8460, 0.0, 1.0);\n    float _8466 = 1.0 - _8457;\n    float _8467 = wet * _8466;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8467) * _8462));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8467);\n    float _8490 = (0.300000011920928955078125 * _8467) * _8462;\n    if (_8490 > s.clearcoat)\n    {\n        s.clearcoat = _8490;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8503;\n    if (pud > 0.0)\n    {\n        _8503 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8503 = 0.0;\n    }\n    if (_8503 > 0.0)\n    {\n        vec2 _8521 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8521 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8521 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8555 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8503) * _8466;\n        if (_8555 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8555));\n            float _8570 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_8570 > 0.0)\n            {\n                vec2 param_5 = _8521;\n                float param_6 = _8570;\n                float param_7 = fa_footprint;\n                vec2 _8582 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8582.x, 0.0, _8582.y) * _8555);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8555));\n            s.metallic *= (1.0 - _8555);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8555);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8555);\n            s.clearcoat = max(s.clearcoat, _8555);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8457 * 0.949999988079071044921875));\n    s.metallic *= _8466;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8457);\n    s.clearcoat *= _8466;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _8671 = float(3 << rootLevel);\n    float span = _8671;\n    vec3 _8677 = floor(rel / vec3(_8671));\n    bool _8680 = any(lessThan(_8677, vec3(0.0)));\n    bool _8688;\n    if (!_8680)\n    {\n        _8688 = any(greaterThanEqual(_8677, dims));\n    }\n    else\n    {\n        _8688 = _8680;\n    }\n    if (_8688)\n    {\n        return 0;\n    }\n    int _8708 = int((_8677.x + (dims.x * (_8677.y + (dims.y * _8677.z)))) + 0.5);\n    int param = base + (_8708 / 4);\n    int code = int(fa_light_texel(param)[_8708 & 3]);\n    vec3 org = _8677 * span;\n    int _8726 = rootLevel + 2;\n    for (int k = 0; (k < _8726) && (code > 0); k++)\n    {\n        float _8739 = span;\n        float _8740 = _8739 * 0.5;\n        span = _8740;\n        vec3 _8742 = org;\n        vec3 _8747 = step(_8742 + vec3(_8740), rel);\n        org = _8742 + (_8747 * _8740);\n        int _8765 = int(((_8747.x + (2.0 * _8747.y)) + (4.0 * _8747.z)) + 0.5);\n        int param_1 = (base + code) + (_8765 / 4);\n        code = int(fa_light_texel(param_1)[_8765 & 3]);\n    }\n    int _8782;\n    if (code < 0)\n    {\n        _8782 = -code;\n    }\n    else\n    {\n        _8782 = 0;\n    }\n    return _8782;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5359 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5362 = _5359.x;\n    float _5364 = _5359.z;\n    vec2 e = vec2(_5362, _5364);\n    if (_5359.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5364)) * ((_5362 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5362)) * ((_5364 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _8797 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _8805 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _8813 = fa_light_texel(param_2);\n    float _8817 = max(_8797.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8825 = (fa_world_pos - _8797.xyz) / vec3(_8817);\n    int _8832 = region + int(_8813.x + 0.5);\n    int param_3 = _8832;\n    vec3 param_4 = _8825;\n    vec3 param_5 = _8805.xyz;\n    int param_6 = int(_8805.w + 0.5);\n    int _8846 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8846 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _8860 = _8825 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8864 = _8832 + _8846;\n    int param_7 = _8864;\n    vec4 _8866 = fa_light_texel(param_7);\n    bool _8870 = _8866.x < 0.0;\n    int _8873;\n    if (_8870)\n    {\n        _8873 = min(int(_8866.y + 0.5), 8);\n    }\n    else\n    {\n        _8873 = 1;\n    }\n    float _8889 = 0.3257350027561187744140625 * n.y;\n    float _8893 = 0.3257350027561187744140625 * n.z;\n    float _8897 = 0.3257350027561187744140625 * n.x;\n    float _8905 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8912 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8922 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8929 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8943 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8953 = 8 + int(_8813.w);\n    int _8965;\n    float _9100;\n    float _9113;\n    float _9127;\n    for (int i = 0; i < _8873; i++)\n    {\n        if (_8870)\n        {\n            int param_8 = (_8864 + 1) + (i / 4);\n            _8965 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8965 = _8846;\n        }\n        int _8987 = _8832 + _8965;\n        int param_9 = _8987;\n        vec4 _8989 = fa_light_texel(param_9);\n        int _8994 = int(_8989.x + 0.5);\n        float _8998 = float(1 << _8994);\n        vec3 spot = _8825;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8870)\n        {\n            vec3 _9007 = spot;\n            vec3 _9009 = _8989.yzw;\n            vec3 _9016 = clamp(_9007, _9009, _9009 + vec3(3.0 * _8998));\n            float _9023 = 1.0 - (length(_9007 - _9016) / _8998);\n            within = _9023;\n            spot = _9016;\n            if (!(_9023 > 0.0))\n            {\n                continue;\n            }\n            float _9033 = 1.0 - within;\n            pull = within / max(_9033 * _9033, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8817 * _8998;\n            info.x = float(_8994);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9056 = _8989.yzw;\n        vec3 _9060 = (spot - _9056) / vec3(_8998);\n        vec3 _9063 = floor(_9060);\n        vec3 _9065 = clamp(_9063, vec3(0.0), vec3(2.0));\n        vec3 _9070 = clamp(_9060 - _9065, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        for (int k = 0; k < _8953; k++)\n        {\n            float _9086 = float(k & 1);\n            float _9090 = float((k >> 1) & 1);\n            float _9094 = float((k >> 2) & 1);\n            if (_9086 > 0.5)\n            {\n                _9100 = _9070.x;\n            }\n            else\n            {\n                _9100 = 1.0 - _9070.x;\n            }\n            if (_9090 > 0.5)\n            {\n                _9113 = _9070.y;\n            }\n            else\n            {\n                _9113 = 1.0 - _9070.y;\n            }\n            if (_9094 > 0.5)\n            {\n                _9127 = _9070.z;\n            }\n            else\n            {\n                _9127 = 1.0 - _9070.z;\n            }\n            float w = (_9100 * _9113) * _9127;\n            vec3 _9141 = _9065 + vec3(_9086, _9090, _9094);\n            int _9154 = int(((_9141.x + (4.0 * _9141.y)) + (16.0 * _9141.z)) + 0.5);\n            int param_10 = (_8987 + 1) + (_9154 / 4);\n            int _9168 = int(fa_light_texel(param_10)[_9154 & 3]);\n            if (_9168 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9168 < 0))\n            {\n                continue;\n            }\n            vec2 _9196 = vec2(float(_9168 % 102) * 10.0, 1024.0 + (float(_9168 / 102) * 11.0));\n            vec2 param_11 = _9196 + vec2(9.5, 10.5);\n            vec3 _9218 = ((_8860 - (_9056 + (_9141 * _8998))) * _8817) - fa_gi_fetch(param_11).xyz;\n            float _9221 = length(_9218);\n            if (_9221 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9230 = _9218 / vec3(_9221);\n                float _9237 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9230, n)) * 0.5);\n                w *= (_9237 * _9237);\n                vec3 param_12 = _9230;\n                vec2 param_13 = (_9196 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                vec4 _9254 = fa_gi_fetch(param_13);\n                float _9261 = min(_9221 / _8813.y, 1.0);\n                float _9264 = _9254.x;\n                if (_9261 > _9264)\n                {\n                    float _9277 = max(_9254.y - (_9264 * _9264), 0.0);\n                    float _9282 = _9261 - _9264;\n                    float _9291 = _9277 / max(_9277 + (_9282 * _9282), 9.9999999600419720025001879548654e-13);\n                    w *= ((_9291 * _9291) * _9291);\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9196 + vec2(0.5, 10.5);\n            vec2 param_15 = _9196 + vec2(1.5, 10.5);\n            vec2 param_16 = _9196 + vec2(2.5, 10.5);\n            vec2 param_17 = _9196 + vec2(3.5, 10.5);\n            vec2 param_18 = _9196 + vec2(4.5, 10.5);\n            vec2 param_19 = _9196 + vec2(5.5, 10.5);\n            vec2 param_20 = _9196 + vec2(6.5, 10.5);\n            vec2 param_21 = _9196 + vec2(7.5, 10.5);\n            vec2 param_22 = _9196 + vec2(8.5, 10.5);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_15).xyz * _8889)) + (fa_gi_fetch(param_16).xyz * _8893)) + (fa_gi_fetch(param_17).xyz * _8897)) + (fa_gi_fetch(param_18).xyz * _8905)) + (fa_gi_fetch(param_19).xyz * _8912)) + (fa_gi_fetch(param_20).xyz * _8922)) + (fa_gi_fetch(param_21).xyz * _8929)) + (fa_gi_fetch(param_22).xyz * _8943)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9409 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9409 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9409 / total));\n        weights += _9409;\n        if ((!_8870) || (_9409 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9063, vec3(1.0)), 2.0);\n        }\n        if (_8870 && (_9409 > strongest))\n        {\n            strongest = _9409;\n            spacing = _8817 * _8998;\n            info.x = float(_8994);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _8813.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _9487 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _9492 = int(fa_mesh_fs_params[53].z + 0.5);\n    int used = 0;\n    float param_4;\n    vec3 param_5;\n    float spacings[8];\n    vec4 found[8];\n    for (int i = 0; (i < _9492) && (i < 8); i++)\n    {\n        int param = _9487;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _9519 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_9519.w > 0.0))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _9559 = j - 1;\n            found[j] = found[_9559];\n            spacings[j] = spacings[_9559];\n            at = _9559;\n        }\n        found[at] = _9519;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0;\n    vec3 acc = vec3(0.0);\n    for (int k = 0; k < used; k++)\n    {\n        float _9604 = left * found[k].w;\n        bool _9607 = !(left > 0.001000000047497451305389404296875);\n        bool _9614;\n        if (!_9607)\n        {\n            _9614 = !(_9604 > 0.0);\n        }\n        else\n        {\n            _9614 = _9607;\n        }\n        if (_9614)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _9604);\n        left -= _9604;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0 - left;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7036;\n    if (fa_lm.z > 0.5)\n    {\n        _7036 = 0.0;\n    }\n    else\n    {\n        _7036 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7049 = _7036 < 1.0;\n    bool _7055;\n    if (_7049)\n    {\n        int param = li;\n        _7055 = fa_light_baked(param);\n    }\n    else\n    {\n        _7055 = _7049;\n    }\n    return _7055 ? _7036 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _862 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _875 = (c - (ru * hx)) - p;\n        vec3 _881 = ru * (2.0 * hx);\n        float _887 = max(dot(_881, _881), 9.9999999392252902907785028219223e-09);\n        float _891 = dot(_875, _881);\n        float t = clamp((-_891) / _887, 0.0, 1.0);\n        if (_862)\n        {\n            float _906 = dot(r, _881);\n            float _912 = _887 - (_906 * _906);\n            if (abs(_912) > (9.9999997473787516355514526367188e-06 * _887))\n            {\n                t = clamp(((dot(r, _875) * _906) - _891) / _912, 0.0, 1.0);\n            }\n        }\n        return (p + _875) + (_881 * t);\n    }\n    vec3 q = p;\n    float _944 = dot(r, axis);\n    bool _952;\n    if (_862)\n    {\n        _952 = abs(_944) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _952 = _862;\n    }\n    if (_952)\n    {\n        float _962 = dot(c - p, axis) / _944;\n        if (_962 > 0.0)\n        {\n            q = p + (r * _962);\n        }\n    }\n    vec3 _975 = q - c;\n    vec2 xy = vec2(dot(_975, ru), dot(_975, uu));\n    if (shape > 0.5)\n    {\n        float _990 = length(xy);\n        if (_990 > hx)\n        {\n            xy *= (hx / _990);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _782 = dot(d, right);\n    float _786 = dot(d, up);\n    float _797;\n    if (((_782 * _782) + (_786 * _786)) > 1.0000000133514319600180897396058e-10)\n    {\n        _797 = atan(_786, _782) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _797 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_797 - floor(_797)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _557 = abs(d);\n    float _559 = _557.x;\n    float _561 = _557.y;\n    bool _562 = _559 >= _561;\n    bool _570;\n    if (_562)\n    {\n        _570 = _559 >= _557.z;\n    }\n    else\n    {\n        _570 = _562;\n    }\n    int _571;\n    if (_570)\n    {\n        _571 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _585;\n        if (_561 >= _557.z)\n        {\n            _585 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _585 = (d.z > 0.0) ? 4 : 5;\n        }\n        _571 = _585;\n    }\n    return _571;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1028 = fa_light_base(param);\n    bool _1032 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1028;\n    vec4 _1036 = fa_light_texel(param_1);\n    int param_2 = _1028 + 1;\n    vec4 _1041 = fa_light_texel(param_2);\n    float _1044 = _1041.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1055 = _1032 && (_1044 > 2.5);\n    fa_light_is_area = _1055;\n    bool _1057 = _1044 < 0.5;\n    vec3 l;\n    if (_1057)\n    {\n        l = normalize(_1036.xyz);\n        if (_1032)\n        {\n            int param_3 = _1028 + 6;\n            vec4 _1071 = fa_light_texel(param_3);\n            if (_1071.z > 0.5)\n            {\n                int param_4 = _1028 + 4;\n                vec4 _1081 = fa_light_texel(param_4);\n                int param_5 = _1028 + 5;\n                vec4 _1086 = fa_light_texel(param_5);\n                vec2 param_6 = _1071.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1081.xyz) * _1081.w, (-dot(world_pos, _1086.xyz)) * _1086.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1116 = _1036.xyz;\n        vec3 _1118 = _1116 - world_pos;\n        vec3 to_light = _1118;\n        float _1121 = length(_1118);\n        float reach = _1121;\n        bool front = true;\n        if (_1055)\n        {\n            int param_8 = _1028 + 7;\n            reach = max(_1121 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1028 + 4;\n            vec4 _1145 = fa_light_texel(param_9);\n            int param_10 = _1028 + 5;\n            vec4 _1150 = fa_light_texel(param_10);\n            int param_11 = _1028 + 6;\n            vec4 _1155 = fa_light_texel(param_11);\n            float _1156 = _1155.w;\n            int param_12 = _1028 + 2;\n            vec3 _1163 = normalize(fa_light_texel(param_12).xyz);\n            bool _1165 = _1156 > 1.5;\n            bool _1173;\n            if (!_1165)\n            {\n                _1173 = dot(_1163, to_light) < 0.0;\n            }\n            else\n            {\n                _1173 = _1165;\n            }\n            front = _1173;\n            vec3 r = vec3(0.0);\n            bool _1179 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1190;\n            if (_1179)\n            {\n                _1190 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1190 = _1179;\n            }\n            vec4 _1191;\n            if (_1190)\n            {\n                _1191 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1191 = fa_mesh_fs_params[0];\n            }\n            vec3 _1204 = _1191.xyz - world_pos;\n            bool _1208 = dot(n, n) > 0.5;\n            bool _1216;\n            if (_1208)\n            {\n                _1216 = dot(_1204, _1204) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1216 = _1208;\n            }\n            if (_1216)\n            {\n                r = reflect(-normalize(_1204), normalize(n));\n            }\n            vec3 param_13 = _1116;\n            vec3 param_14 = _1163;\n            vec3 param_15 = _1145.xyz;\n            vec3 param_16 = _1150.xyz;\n            float param_17 = _1145.w;\n            float param_18 = _1150.w;\n            float param_19 = _1156;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1252 = length(to_light);\n        dist = _1252;\n        l = to_light / vec3(max(_1252, 9.9999997473787516355514526367188e-05));\n        float _1266 = reach / max(_1036.w, 0.001000000047497451305389404296875);\n        float _1272 = clamp(1.0 - (_1266 * _1266), 0.0, 1.0);\n        float _1274;\n        if (front)\n        {\n            _1274 = _1272 * _1272;\n        }\n        else\n        {\n            _1274 = 0.0;\n        }\n        atten = _1274;\n        bool _1285 = _1044 < 2.5;\n        if ((_1044 > 1.5) && _1285)\n        {\n            int param_22 = _1028 + 2;\n            vec4 _1293 = fa_light_texel(param_22);\n            float _1303 = _1293.w;\n            int param_23 = _1028 + 3;\n            vec4 _1308 = fa_light_texel(param_23);\n            float _1309 = _1308.x;\n            float cos_inner = _1309;\n            if (_1309 > 1.5)\n            {\n                cos_inner = mix(_1303, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1303, cos_inner, dot(-l, normalize(_1293.xyz)));\n        }\n        if (_1032 && (_1044 < 1.5))\n        {\n            int param_24 = _1028 + 6;\n            vec4 _1333 = fa_light_texel(param_24);\n            if (_1333.z > 0.5)\n            {\n                vec3 _1341 = -to_light;\n                int param_25 = _1028 + 4;\n                int param_26 = _1028 + 5;\n                vec3 _1355 = fa_light_texel(param_25).xyz;\n                vec3 _1359 = fa_light_texel(param_26).xyz;\n                vec3 _1368 = vec3(dot(_1341, _1355), dot(_1341, _1359), dot(_1341, cross(_1355, _1359)));\n                vec3 param_27 = _1368;\n                int _1372 = fa_cube_face(param_27);\n                int param_28 = _1372;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1399 = vec2(dot(_1368, cross(param_29, param_30)), dot(_1368, param_30)) / vec2(max(dot(_1368, param_29), 9.9999997473787516355514526367188e-05));\n                int _1403 = _1372 / 3;\n                vec2 param_31 = _1333.xy + (vec2(float(_1372 - (_1403 * 3)), float(_1403)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1399.x), 0.5 - (0.5 * _1399.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1028 + 7;\n            vec4 _1433 = fa_light_texel(param_33);\n            if (_1433.z > 0.5)\n            {\n                int param_34 = _1028 + 2;\n                int param_35 = _1028 + 4;\n                int param_36 = _1028 + 5;\n                vec2 param_37 = _1433.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1032 && _1285)\n            {\n                int param_42 = _1028 + 6;\n                vec4 _1480 = fa_light_texel(param_42);\n                int param_43 = _1028 + 7;\n                vec4 _1485 = fa_light_texel(param_43);\n                bool _1488 = _1480.z > 0.5;\n                bool _1495;\n                if (!_1488)\n                {\n                    _1495 = _1485.z > 0.5;\n                }\n                else\n                {\n                    _1495 = _1488;\n                }\n                if (_1495)\n                {\n                    int param_44 = _1028 + 2;\n                    vec4 _1502 = fa_light_texel(param_44);\n                    vec3 _1506 = normalize(_1502.xyz);\n                    int param_45 = _1028 + 4;\n                    vec4 _1511 = fa_light_texel(param_45);\n                    int param_46 = _1028 + 5;\n                    vec4 _1516 = fa_light_texel(param_46);\n                    if (_1488)\n                    {\n                        vec3 _1524 = -to_light;\n                        float _1531 = _1502.w;\n                        float _1547 = 0.5 / max(dot(_1524, _1506) * (sqrt(max(1.0 - (_1531 * _1531), 0.0)) / max(_1531, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1480.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1524, _1511.xyz) * _1547), 0.5 - (dot(_1524, _1516.xyz) * _1547));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1485.z > 0.5)\n                    {\n                        vec2 param_49 = _1485.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1506;\n                        vec3 param_52 = _1511.xyz;\n                        vec3 param_53 = _1516.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10397 = _1041.xyz * atten;\n    if (_1032)\n    {\n        _10397 *= fa_light_tint;\n    }\n    int _1616;\n    if (_1057)\n    {\n        _1616 = 0;\n    }\n    else\n    {\n        _1616 = ((_1044 > 1.5) && (_1044 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10397, atten, 1.0, dist, _1616);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7343 = n < 0;\n    bool _7350;\n    if (!_7343)\n    {\n        _7350 = n >= fa_light_count();\n    }\n    else\n    {\n        _7350 = _7343;\n    }\n    if (_7350)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7358 = fa_cl_light(param);\n    int param_1 = _7358;\n    float _7362 = fa_baked_keep(param_1);\n    if (_7362 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7358;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _7378 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_7378.direction, _7378.color * _7362, _7378.attenuation * _7362, _7378.shadow, _7378._distance, _7378.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4977 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4980 = _4977.w > 0.5;\n    bool _4990;\n    if (_4980)\n    {\n        _4990 = abs(d - _4977.x) <= tol;\n    }\n    else\n    {\n        _4990 = _4980;\n    }\n    if (_4990)\n    {\n        best = min(best, mod(floor(_4977.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3207 = int(face.y + 0.5);\n    int _3218 = 32 >> _3207;\n    int _3221 = 32 >> ((want < _3207) ? _3207 : want);\n    int n = _3221;\n    vec2 _3233 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3245 = ivec2(clamp(floor(_3233 * float(_3221)), vec2(0.0), vec2(float(_3221 - 1))));\n    ivec2 page = _3245;\n    int _3263 = (((((_3218 * _3218) - (_3221 * _3221)) * 4) / 3) + (_3245.y * _3221)) + _3245.x;\n    int param = int(face.x + 0.5) + (_3263 >> 2);\n    vec4 _3273 = fa_light_texel(param);\n    int _3276 = _3263 & 3;\n    float _3280;\n    if (_3276 == 0)\n    {\n        _3280 = _3273.x;\n    }\n    else\n    {\n        float _3288;\n        if (_3276 == 1)\n        {\n            _3288 = _3273.y;\n        }\n        else\n        {\n            float _3296;\n            if (_3276 == 2)\n            {\n                _3296 = _3273.z;\n            }\n            else\n            {\n                _3296 = _3273.w;\n            }\n            _3288 = _3296;\n        }\n        _3280 = _3288;\n    }\n    if (_3280 < 0.5)\n    {\n        return -1;\n    }\n    int _3315 = int(_3280 + 0.5);\n    int _3319 = (_3315 >> 14) & 15;\n    int _3321 = 32 >> _3319;\n    n = _3321;\n    float _3324 = float(_3321);\n    page = ivec2(clamp(floor(_3233 * _3324), vec2(0.0), vec2(float(_3321 - 1))));\n    int _3336 = (_3315 & 16383) - 1;\n    int _3341 = int(fa_shadows[44].w + 0.5);\n    float _3352 = ((2.0 * face.z) * q.z) / (_3324 * 128.0);\n    float _3357;\n    if (biases.y > 0.0)\n    {\n        _3357 = biases.y;\n    }\n    else\n    {\n        _3357 = 1.5 * _3352;\n    }\n    vec3 _3371 = q + (dq * _3357);\n    float _3379 = _3371.z;\n    int _3399 = _3336 / _3341;\n    vec2 _3409 = vec2(float(_3336 - (_3399 * _3341)), float(_3399)) * 136.0;\n    uv = ((_3409 + vec2(4.0)) + clamp(((((_3371.xy / vec2((2.0 * face.z) * max(_3379, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3409 + vec2(0.5)) / fa_shadows[46].xy, (_3409 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3439;\n    if (biases.x > 0.0)\n    {\n        _3439 = biases.x;\n    }\n    else\n    {\n        _3439 = 1.5 * _3352;\n    }\n    z = vec4(_3379 - (_3439 * (1.0 + (0.5 * biases.z))), _3352, (_3352 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3315 >> 18);\n    return _3319;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2419 = fa_shadow_depth(param, param_1);\n    float _2423;\n    if (conv.x < 0.5)\n    {\n        _2423 = _2419;\n    }\n    else\n    {\n        _2423 = (conv.y * conv.z) / (conv.z - (_2419 * (conv.z - conv.y)));\n    }\n    return _2423;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2321;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2321 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2321 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2321, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2469 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2475 = vec2(cos(_2469), sin(_2469));\n    vec2 dir = _2475;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2484;\n        if (k < 0.0)\n        {\n            _2484 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2484 = k;\n        }\n        float _2507 = clamp((_2484 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2525 = sqrt((float(i) + 0.5) * 0.0625) * _2507;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2525));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2539 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2539 < (zr - (_2525 * plane)))\n            {\n                sum += _2539;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2567 = sum / cnt;\n        float _2577;\n        if (k < 0.0)\n        {\n            _2577 = (-k) / max(_2567, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2577 = k;\n        }\n        fa_shadow_want = ((max(zr - _2567, 0.0) * unit) * _2577) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2475;\n    }\n    float lit = 0.0;\n    int _2611 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2611; i_1++)\n    {\n        float _2630 = sqrt((float(i_1) + 0.5) / float(_2611)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2630));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2630 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2611);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3473 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3480;\n    if (!_3473)\n    {\n        _3480 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3480 = _3473;\n    }\n    if (_3480)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3493 = fa_light_texel(param);\n    float _3494 = _3493.x;\n    if (_3494 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3503 = int(_3494 + 0.5);\n    int param_1 = _3503;\n    vec4 _3507 = fa_light_texel(param_1);\n    int param_2 = _3503 + 1;\n    vec4 _3512 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3515 = _3507.y;\n    if (_3515 > 0.0)\n    {\n        float _3532 = 1.0 - smoothstep(0.75 * _3515, _3515, length(world - fa_shadows[27].xyz));\n        fade = _3532;\n        if (_3532 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3540 = _3507.x;\n    bool _3541 = _3540 > 2.5;\n    int face = 0;\n    bool _3545 = _3540 > 3.5;\n    bool _3557;\n    if (!_3545)\n    {\n        bool _3550 = !_3541;\n        bool _3556;\n        if (_3550)\n        {\n            _3556 = _3540 > 1.5;\n        }\n        else\n        {\n            _3556 = _3550;\n        }\n        _3557 = _3556;\n    }\n    else\n    {\n        _3557 = _3545;\n    }\n    if (_3557)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3571 = clamp(dot(n, l), 0.0, 1.0);\n    float _3577 = sqrt(1.0 - (_3571 * _3571));\n    int _3582 = int(_3507.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3541)\n    {\n        int param_4 = _3503 + 2;\n        vec4 _3601 = fa_light_texel(param_4);\n        int param_5 = (_3503 + 3) + face;\n        vec4 _3608 = fa_light_texel(param_5);\n        if (_3608.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3619 = world - lpos;\n        vec3 axis;\n        if (_3545)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3619;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3577;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3503 + 4;\n            vec3 _3649 = fa_light_texel(param_12).xyz;\n            int param_13 = _3503 + 5;\n            vec3 _3655 = fa_light_texel(param_13).xyz;\n            int param_14 = _3503 + 6;\n            vec3 _3661 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3619, _3649), dot(_3619, _3655), dot(_3619, _3661));\n            vec3 _3681 = vec3(dot(n, _3649), dot(n, _3655), dot(n, _3661));\n            axis = _3681;\n            dq = _3681 * _3577;\n        }\n        planes = _3601.xy;\n        bool _3691 = q.z < _3601.x;\n        bool _3700;\n        if (!_3691)\n        {\n            _3700 = q.z > planes.y;\n        }\n        else\n        {\n            _3700 = _3691;\n        }\n        bool _3713;\n        if (!_3700)\n        {\n            _3713 = abs(q.x) > (_3601.w * q.z);\n        }\n        else\n        {\n            _3713 = _3700;\n        }\n        bool _3726;\n        if (!_3713)\n        {\n            _3726 = abs(q.y) > (_3601.w * q.z);\n        }\n        else\n        {\n            _3726 = _3713;\n        }\n        if (_3726)\n        {\n            return 1.0;\n        }\n        float _3733 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3512.xy, min(sqrt(1.0 - (_3733 * _3733)) / max(abs(dot(n, _3619)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3608.xy, _3601.w, 0.0);\n        int _3806 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3601.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3512.z)), int(_3608.z + 0.5), 5);\n        own = _3806;\n        bool _3811 = (_3582 == 2) && (_3806 < 5);\n        wide = _3811;\n        tries = _3811 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3820 = (_3503 + 2) + (face * 6);\n        int param_15 = _3820;\n        int param_16 = _3820 + 1;\n        int param_17 = _3820 + 3;\n        vec4 _3834 = fa_light_texel(param_17);\n        int param_18 = _3820 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3820 + 5;\n        vec4 _3843 = fa_light_texel(param_19);\n        float _3855 = _3843.x * max(dot(_3834, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3872 = clamp(dot(n, _3834.xyz), -1.0, 1.0);\n        float _3891 = min(sqrt(1.0 - (_3872 * _3872)) / max(abs(dot(n, world - lpos)) / max(dot(_3834, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3894 = _3512.y;\n        float _3896;\n        if (_3894 > 0.0)\n        {\n            _3896 = _3894;\n        }\n        else\n        {\n            _3896 = 1.5 * _3855;\n        }\n        vec4 _3916 = vec4(world + (n * (_3896 * _3577)), 1.0);\n        float _3920 = dot(_3834, _3916);\n        if (_3920 < _3843.y)\n        {\n            return 1.0;\n        }\n        vec2 _3937 = vec2(dot(fa_light_texel(param_15), _3916), dot(fa_light_texel(param_16), _3916)) / vec2(_3920);\n        uv = _3937;\n        bool _3942 = _3937.x < rect.x;\n        bool _3951;\n        if (!_3942)\n        {\n            _3951 = uv.x > rect.z;\n        }\n        else\n        {\n            _3951 = _3942;\n        }\n        bool _3960;\n        if (!_3951)\n        {\n            _3960 = uv.y < rect.y;\n        }\n        else\n        {\n            _3960 = _3951;\n        }\n        bool _3969;\n        if (!_3960)\n        {\n            _3969 = uv.y > rect.w;\n        }\n        else\n        {\n            _3969 = _3960;\n        }\n        if (_3969)\n        {\n            return 1.0;\n        }\n        float _3975 = _3512.x;\n        float _3977;\n        if (_3975 > 0.0)\n        {\n            _3977 = _3975;\n        }\n        else\n        {\n            _3977 = 1.5 * _3855;\n        }\n        z = vec4(_3920 - (_3977 * (1.0 + (0.5 * _3891))), _3855, (_3855 * min(_3891, 3.0)) * 0.5, 0.0);\n        planes = _3843.yz;\n    }\n    float s = -1.0;\n    int _4017;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4049;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3541)\n        {\n            if (wide)\n            {\n                _4017 = min((own + 2), 5);\n            }\n            else\n            {\n                _4017 = own;\n            }\n            int param_20 = _4017;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4038 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4038;\n            if (_4038 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4049 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4049 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3582;\n        float param_37 = _3507.w;\n        float param_38 = _4049;\n        float _4092 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4092 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4092;\n        if (_3541)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4112;\n    if (s < 0.0)\n    {\n        _4112 = 1.0;\n    }\n    else\n    {\n        _4112 = mix(1.0, s, fade);\n    }\n    return _4112;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5010 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5016;\n    if (_5010)\n    {\n        _5016 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5016 = _5010;\n    }\n    bool _5022;\n    if (_5016)\n    {\n        _5022 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5022 = _5016;\n    }\n    if (_5022)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5034 = fa_light_texel(param);\n        float _5035 = _5034.z;\n        if (_5035 > 0.5)\n        {\n            traced = true;\n            float _5048 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5054 = ((0.00200000009499490261077880859375 * _5048) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5060 = vec4(world, 1.0);\n            float _5065 = dot(fa_mesh_fs_params[28], _5060);\n            if (_5065 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5082 = vec2(dot(fa_mesh_fs_params[26], _5060), dot(fa_mesh_fs_params[27], _5060)) / vec2(_5065);\n                float _5087 = (_5082.x * 0.5) + 0.5;\n                float _5091;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5091 = (_5082.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5091 = 0.5 - (_5082.y * 0.5);\n                }\n                bool _5107 = _5087 >= 0.0;\n                bool _5113;\n                if (_5107)\n                {\n                    _5113 = _5087 < 1.0;\n                }\n                else\n                {\n                    _5113 = _5107;\n                }\n                bool _5119;\n                if (_5113)\n                {\n                    _5119 = _5091 >= 0.0;\n                }\n                else\n                {\n                    _5119 = _5113;\n                }\n                bool _5125;\n                if (_5119)\n                {\n                    _5125 = _5091 < 1.0;\n                }\n                else\n                {\n                    _5125 = _5119;\n                }\n                if (_5125)\n                {\n                    ivec2 _5132 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5143 = clamp(ivec2(vec2(_5087, _5091) * fa_mesh_fs_params[24].zw), ivec2(0), _5132 - ivec2(1));\n                    float _5147;\n                    if (_5035 < 1.5)\n                    {\n                        _5147 = 1.0;\n                    }\n                    else\n                    {\n                        _5147 = (_5035 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5162 = texelFetch(fa_screen_tex_fa_shadow_smp, _5143, 0);\n                    bool _5165 = _5162.w > 0.5;\n                    bool _5175;\n                    if (_5165)\n                    {\n                        _5175 = abs(_5048 - _5162.x) <= _5054;\n                    }\n                    else\n                    {\n                        _5175 = _5165;\n                    }\n                    if (_5175)\n                    {\n                        best = mod(floor(_5162.z / _5147), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5143 + ivec2(-1);\n                        ivec2 param_2 = _5132;\n                        float param_3 = _5048;\n                        float param_4 = _5054;\n                        float param_5 = _5147;\n                        float param_6 = best;\n                        float _5200 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5200;\n                        ivec2 param_7 = _5143 + ivec2(0, -1);\n                        ivec2 param_8 = _5132;\n                        float param_9 = _5048;\n                        float param_10 = _5054;\n                        float param_11 = _5147;\n                        float param_12 = _5200;\n                        float _5215 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5215;\n                        ivec2 param_13 = _5143 + ivec2(1, -1);\n                        ivec2 param_14 = _5132;\n                        float param_15 = _5048;\n                        float param_16 = _5054;\n                        float param_17 = _5147;\n                        float param_18 = _5215;\n                        float _5230 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5230;\n                        ivec2 param_19 = _5143 + ivec2(-1, 0);\n                        ivec2 param_20 = _5132;\n                        float param_21 = _5048;\n                        float param_22 = _5054;\n                        float param_23 = _5147;\n                        float param_24 = _5230;\n                        float _5245 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5245;\n                        ivec2 param_25 = _5143 + ivec2(1, 0);\n                        ivec2 param_26 = _5132;\n                        float param_27 = _5048;\n                        float param_28 = _5054;\n                        float param_29 = _5147;\n                        float param_30 = _5245;\n                        float _5260 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5260;\n                        ivec2 param_31 = _5143 + ivec2(-1, 1);\n                        ivec2 param_32 = _5132;\n                        float param_33 = _5048;\n                        float param_34 = _5054;\n                        float param_35 = _5147;\n                        float param_36 = _5260;\n                        float _5275 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5275;\n                        ivec2 param_37 = _5143 + ivec2(0, 1);\n                        ivec2 param_38 = _5132;\n                        float param_39 = _5048;\n                        float param_40 = _5054;\n                        float param_41 = _5147;\n                        float param_42 = _5275;\n                        float _5290 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5290;\n                        ivec2 param_43 = _5143 + ivec2(1);\n                        ivec2 param_44 = _5132;\n                        float param_45 = _5048;\n                        float param_46 = _5054;\n                        float param_47 = _5147;\n                        float param_48 = _5290;\n                        float _5305 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5305;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5308 = !traced;\n    bool _5315;\n    if (!_5308)\n    {\n        _5315 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5315 = _5308;\n    }\n    if (_5315)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5328 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5328;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2360;\n    if (i == 0)\n    {\n        _2360 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2378;\n        if (i == 1)\n        {\n            _2378 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2386;\n            if (i == 2)\n            {\n                _2386 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2386 = fa_shadows[24].w;\n            }\n            _2378 = _2386;\n        }\n        _2360 = _2378;\n    }\n    return _2360;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2676 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2681 = clamp(dot(n, l), 0.0, 1.0);\n    float _2687 = sqrt(1.0 - (_2681 * _2681));\n    float _2695 = min(_2687 / max(_2681, 0.20000000298023223876953125), 4.0);\n    float _2700;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2700 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2700 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2725 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2700 * _2687)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2725.xy;\n    z = vec4(0.0);\n    float _2733 = _2725.x;\n    bool _2736 = _2733 < rect.x;\n    bool _2745;\n    if (!_2736)\n    {\n        _2745 = _2733 > rect.z;\n    }\n    else\n    {\n        _2745 = _2736;\n    }\n    bool _2754;\n    if (!_2745)\n    {\n        _2754 = _2725.y < rect.y;\n    }\n    else\n    {\n        _2754 = _2745;\n    }\n    bool _2763;\n    if (!_2754)\n    {\n        _2763 = _2725.y > rect.w;\n    }\n    else\n    {\n        _2763 = _2754;\n    }\n    bool _2770;\n    if (!_2763)\n    {\n        _2770 = _2725.z > 1.0;\n    }\n    else\n    {\n        _2770 = _2763;\n    }\n    if (_2770)\n    {\n        return false;\n    }\n    float _2779;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2779 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2779 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2725.z - ((_2779 * (1.0 + (0.5 * _2695))) / _2676), fa_shadows[ci * 1 + 20].x, _2676, ((fa_shadows[ci * 1 + 20].x * min(_2695, 3.0)) * 0.5) / _2676);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2829 = fa_vsm_texel(param);\n    int _2832 = entry & 3;\n    float _2835;\n    if (_2832 == 0)\n    {\n        _2835 = _2829.x;\n    }\n    else\n    {\n        float _2843;\n        if (_2832 == 1)\n        {\n            _2843 = _2829.y;\n        }\n        else\n        {\n            float _2851;\n            if (_2832 == 2)\n            {\n                _2851 = _2829.z;\n            }\n            else\n            {\n                _2851 = _2829.w;\n            }\n            _2843 = _2851;\n        }\n        _2835 = _2843;\n    }\n    return _2835;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2878 = 0.125 * exp2(float(level));\n    float _2884 = exp2(float(got - level));\n    float _2907 = _2878 * _2884;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2878)) + vec2(0.5))) / vec2(_2884)) * _2907), _2907, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2926 = 0.125 * exp2(float(level));\n    vec2 _2935 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2926));\n    float _2937 = _2935.x;\n    bool _2938 = _2937 < 0.0;\n    bool _2945;\n    if (!_2938)\n    {\n        _2945 = _2935.y < 0.0;\n    }\n    else\n    {\n        _2945 = _2938;\n    }\n    bool _2952;\n    if (!_2945)\n    {\n        _2952 = _2937 >= 64.0;\n    }\n    else\n    {\n        _2952 = _2945;\n    }\n    bool _2959;\n    if (!_2952)\n    {\n        _2959 = _2935.y >= 64.0;\n    }\n    else\n    {\n        _2959 = _2952;\n    }\n    if (_2959)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2975 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2935)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2975.y * 64) + _2975.x;\n    float _2987 = fa_vsm_entry(param, param_1);\n    if (_2987 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2999 = (int(_2987 + 0.5) >> 14) & 15;\n    if (_2999 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2999;\n        vec2 param_4 = _2935;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2987);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2935 * _2926), _2926, _2987);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3036 = int(found.w + 0.5);\n    int _3044 = (_3036 & 16383) - 1;\n    int _3050 = int(fa_shadows[44].w + 0.5);\n    float _3054 = found.z * 0.0078125;\n    float _3059;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3059 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3059 = found.z * 0.01171875;\n    }\n    float _3072 = _3059 * b.z;\n    int _3098 = _3044 / _3050;\n    vec2 _3109 = vec2(float(_3044 - (_3098 * _3050)), float(_3098)) * 136.0;\n    uv = ((_3109 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3072)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3109 + vec2(0.5)) / fa_shadows[46].xy, (_3109 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3143 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3148;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3148 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3148 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3072)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3148 * (1.0 + (0.5 * b.w))) / _3143), _3054, _3143, ((_3054 * min(b.w, 3.0)) * 0.5) / _3143);\n    fa_vsm_fresh = float(_3036 >> 18);\n    return (_3036 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4132 = int(fa_shadows[25].x + 0.5);\n    if (_4132 < 1)\n    {\n        return 1.0;\n    }\n    bool _4141 = fa_shadows[29].y > 0.5;\n    float _4151 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4154;\n    if (_4141)\n    {\n        _4154 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4132 - 1;\n        _4154 = fa_shadow_split_at(param);\n    }\n    if (_4151 > _4154)\n    {\n        return 1.0;\n    }\n    int _4176 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4141)\n    {\n        int _4193 = int(fa_shadows[45].w + 0.5);\n        float _4208 = log2(max(((fa_shadows[45].x * _4151) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4213 = clamp(int(floor(_4208)), 0, _4193);\n        own = _4213;\n        if (((fa_shadows[25].y > 0.0) && (_4208 > 0.0)) && (_4213 < _4193))\n        {\n            t = clamp((fract(_4208) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4238 = (_4176 == 2) && (own < _4193);\n        wide = _4238;\n        int _4240;\n        if (_4238)\n        {\n            _4240 = min((own + 2), _4193);\n        }\n        else\n        {\n            _4240 = own;\n        }\n        m = _4240;\n        end = _4193 + 1;\n        tries = _4193 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4256 = _4132 > 1;\n        bool _4263;\n        if (_4256)\n        {\n            _4263 = _4151 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4263 = _4256;\n        }\n        if (_4263)\n        {\n            m = 1;\n        }\n        bool _4267 = _4132 > 2;\n        bool _4274;\n        if (_4267)\n        {\n            _4274 = _4151 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4274 = _4267;\n        }\n        if (_4274)\n        {\n            m = 2;\n        }\n        bool _4278 = _4132 > 3;\n        bool _4285;\n        if (_4278)\n        {\n            _4285 = _4151 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4285 = _4278;\n        }\n        if (_4285)\n        {\n            m = 3;\n        }\n        int _4289 = min(_4132, 4);\n        end = _4289;\n        tries = _4289;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4141)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4325 = clamp(dot(n, l), 0.0, 1.0);\n        float _4331 = sqrt(1.0 - (_4325 * _4325));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4331, min(_4331 / max(_4325, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4424;\n    int _4495;\n    float _4523;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4141)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4378 = fa_vsm_page_at(param_1, param_2);\n            float _4380 = _4378.w;\n            bool _4381 = _4380 >= 0.0;\n            has = _4381;\n            none = (_4380 > (-1.5)) && (!_4381);\n            if (_4381)\n            {\n                vec4 param_3 = _4378;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4401 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4401;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4417 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4417;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4424 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4424 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4176;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4424;\n            float _4466 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4466;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4495 = end;\n            }\n            else\n            {\n                _4495 = m + 1;\n            }\n            m = _4495;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4141)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4523 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4523 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4542 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4523, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4151 - (fa_shadow_split_at(param_29) - _4542)) / _4542, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4141)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4141)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4591 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4151 - (fa_shadows[24].x - _4591)) / _4591, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4612;\n        if ((found + 1) < _4132)\n        {\n            _4612 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4612 = 1.0;\n        }\n        s = mix(s, _4612, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4784 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4790;\n    if (_4784)\n    {\n        _4790 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4790 = _4784;\n    }\n    if (_4790)\n    {\n        float _4804 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4812 = vec4(fa_world_pos, 1.0);\n        float _4818 = dot(fa_mesh_fs_params[28], _4812);\n        if (_4818 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4837 = vec2(dot(fa_mesh_fs_params[26], _4812), dot(fa_mesh_fs_params[27], _4812)) / vec2(_4818);\n            float _4842 = (_4837.x * 0.5) + 0.5;\n            float _4846;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4846 = (_4837.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4846 = 0.5 - (_4837.y * 0.5);\n            }\n            bool _4862 = _4842 >= 0.0;\n            bool _4868;\n            if (_4862)\n            {\n                _4868 = _4842 < 1.0;\n            }\n            else\n            {\n                _4868 = _4862;\n            }\n            bool _4874;\n            if (_4868)\n            {\n                _4874 = _4846 >= 0.0;\n            }\n            else\n            {\n                _4874 = _4868;\n            }\n            bool _4880;\n            if (_4874)\n            {\n                _4880 = _4846 < 1.0;\n            }\n            else\n            {\n                _4880 = _4874;\n            }\n            if (_4880)\n            {\n                vec4 _4905 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4842, _4846) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4908 = _4905.w > 0.5;\n                bool _4924;\n                if (_4908)\n                {\n                    _4924 = abs(_4804 - _4905.x) <= (((0.00200000009499490261077880859375 * _4804) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4924 = _4908;\n                }\n                if (_4924)\n                {\n                    rt_hit = true;\n                    rt_vis = _4905.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4931 = !rt_hit;\n    bool _4938;\n    if (!_4931)\n    {\n        _4938 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4938 = _4931;\n    }\n    if (_4938)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4947 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4947;\n    }\n    if (rt_hit)\n    {\n        float _4954;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4954 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4954 = rt_vis;\n        }\n        return _4954;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6763 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6770;\n    if (!_6763)\n    {\n        _6770 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6770 = _6763;\n    }\n    if (_6770)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6783 = fa_light_texel(param);\n    float _6784 = _6783.y;\n    float len = _6784;\n    if (_6784 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6794 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6802;\n    if (_6794)\n    {\n        _6802 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6802 = _6794;\n    }\n    vec4 _6803;\n    if (_6802)\n    {\n        _6803 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6803 = fa_mesh_fs_params[0];\n    }\n    float _6814 = length(world - _6803.xyz);\n    float _6823 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6814);\n    if (_6823 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6829 = len;\n    float _6832 = min(_6829, 0.89999997615814208984375 * dist);\n    len = _6832;\n    float _6837 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6814);\n    float _6842 = _6837 + (0.5 * _6832);\n    vec3 _6848 = world + (gn * _6837);\n    float _6850 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6911;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6865 = (float(k) + _6850) * 0.083333335816860198974609375;\n        vec3 _6873 = _6848 + (l * (_6865 * len));\n        vec4 _6879 = vec4(_6873, 1.0);\n        float _6884 = dot(fa_mesh_fs_params[28], _6879);\n        if (_6884 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6902 = vec2(dot(fa_mesh_fs_params[26], _6879), dot(fa_mesh_fs_params[27], _6879)) / vec2(_6884);\n        float _6906 = _6902.x * 0.5;\n        float _6907 = _6906 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6911 = (_6902.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6911 = 0.5 - (_6902.y * 0.5);\n        }\n        bool _6927 = _6907 < 0.0;\n        bool _6934;\n        if (!_6927)\n        {\n            _6934 = _6907 >= 1.0;\n        }\n        else\n        {\n            _6934 = _6927;\n        }\n        bool _6941;\n        if (!_6934)\n        {\n            _6941 = _6911 < 0.0;\n        }\n        else\n        {\n            _6941 = _6934;\n        }\n        bool _6948;\n        if (!_6941)\n        {\n            _6948 = _6911 >= 1.0;\n        }\n        else\n        {\n            _6948 = _6941;\n        }\n        if (_6948)\n        {\n            break;\n        }\n        vec4 _6972 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6907, _6911) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6972.w < 0.5)\n        {\n            continue;\n        }\n        float _6990 = (dot(fa_mesh_fs_params[29].xyz, _6873) + fa_mesh_fs_params[29].w) - _6972.x;\n        if ((_6990 > _6837) && (_6990 < _6842))\n        {\n            occ = max(occ, (1.0 - (_6865 * _6865)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6907, 0.5 - _6906), min(_6911, 1.0 - _6911))));\n        }\n    }\n    return 1.0 - (occ * _6823);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7122 = fa_baked_keep(param);\n    if (_7122 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7148 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10578 = _7148.color;\n    float _10579 = _7148.attenuation;\n    float _10580 = _7148.shadow;\n    bool _7152 = shadow_always || fa_light_is_area;\n    bool _7159;\n    if (!_7152)\n    {\n        _7159 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7159 = _7152;\n    }\n    bool _7168;\n    if (!_7159)\n    {\n        _7168 = dot(seen, _7148.direction) > 0.0;\n    }\n    else\n    {\n        _7168 = _7159;\n    }\n    bool _7177;\n    if (!_7168)\n    {\n        _7177 = dot(coat, _7148.direction) > 0.0;\n    }\n    else\n    {\n        _7177 = _7168;\n    }\n    bool _7184;\n    if (_7177)\n    {\n        _7184 = _7148.type == 0;\n    }\n    else\n    {\n        _7184 = _7177;\n    }\n    if (_7184 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7148.direction;\n        float _7195 = fa_shadow_factor(param_5, param_6);\n        _10580 = _7195;\n        _10578 *= _7195;\n    }\n    else\n    {\n        bool _7210;\n        if (_7177)\n        {\n            _7210 = _7148.type != 0;\n        }\n        else\n        {\n            _7210 = _7177;\n        }\n        bool _7216;\n        if (_7210)\n        {\n            _7216 = _10579 > 0.0;\n        }\n        else\n        {\n            _7216 = _7210;\n        }\n        if (_7216)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7148.direction;\n            float _7235 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10580 = _7235;\n            _10578 *= _7235;\n        }\n    }\n    bool _7249;\n    if (_7177)\n    {\n        _7249 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7249 = _7177;\n    }\n    bool _7255;\n    if (_7249)\n    {\n        _7255 = _10579 > 0.0;\n    }\n    else\n    {\n        _7255 = _7249;\n    }\n    if (_7255)\n    {\n        float _7262;\n        if (_7148.type == 0)\n        {\n            _7262 = 1000000000.0;\n        }\n        else\n        {\n            _7262 = _7148._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7148.direction;\n        float param_18 = _7262;\n        float _7280 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10580 *= _7280;\n        _10578 *= _7280;\n    }\n    float _7293 = _10579;\n    float _7294 = _7293 * _7122;\n    _10579 = _7294;\n    vec3 _7298 = _10578;\n    vec3 _7299 = _7298 * _7122;\n    _10578 = _7299;\n    return LightSample(_7148.direction, _7299, _7294, _10580, _7148._distance, _7148.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7310 = n < 0;\n    bool _7317;\n    if (!_7310)\n    {\n        _7317 = n >= fa_light_count();\n    }\n    else\n    {\n        _7317 = _7310;\n    }\n    if (_7317)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    vec3 param_4 = i.world_normal;\n    vec3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7339 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7339;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6000 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6008 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6011 = int(_6000);\n    int _6014 = int(_6008);\n    float _6024 = _6008 - float(_6014);\n    int _6079 = (_6011 * 9) + _6014;\n    int _6099 = ((_6011 + 1) * 9) + _6014;\n    return mix(mix(_6075[_6079], _6075[_6079 + 1], _6024), mix(_6075[_6099], _6075[_6099 + 1], _6024), _6000 - float(_6011));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10409 = false;\n    float _10410 = 1.0;\n    float _10411 = 1.0;\n    float _10412 = 1.0;\n    float _10413 = 0.0;\n    float _10414 = 0.0;\n    float _10415 = 0.0;\n    float _10416 = 0.0;\n    float _10418 = 1.0;\n    bool _10419 = false;\n    vec3 _10420 = vec3(0.0);\n    float _10421 = 1.0;\n    float _10422 = 1.0;\n    float _10423 = 1.0;\n    float _10424 = 0.0;\n    float _10425 = 0.0;\n    vec3 _10426 = vec3(1.0, 0.0, 0.0);\n    vec3 _10427 = vec3(0.0, 0.0, 1.0);\n    float _10428 = 1.0;\n    float _10429 = 1.0;\n    bool _10430 = false;\n    float _10431 = 0.0;\n    vec3 _10432 = vec3(1.0, 0.0, 0.0);\n    float _10433 = 0.0;\n    float _10434 = 0.0;\n    vec3 _10435 = vec3(1.0);\n    float _10436 = 0.0;\n    float _6158 = clamp(s.specular, 0.0, 1.0);\n    float _6162 = clamp(s.ior, 1.0, 3.0);\n    bool _6167 = (_6158 != 1.0) || (_6162 != 1.5);\n    bool _6175;\n    if (!_6167)\n    {\n        _6175 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6175 = _6167;\n    }\n    if (_6175)\n    {\n        float _6183 = (_6162 - 1.0) / (_6162 + 1.0);\n        f0 = mix(min(vec3(_6183 * _6183) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6158, s.albedo, vec3(metallic));\n        _10410 = mix(_6158, 1.0, metallic);\n        _10409 = true;\n    }\n    float _6210 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6210 > 0.0)\n    {\n        float _6218 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10413 = _6210;\n        _10414 = _6218;\n        float _6225 = _6218 * _6218;\n        _10415 = _6225;\n        _10416 = _6225 * _6225;\n        float _6237 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10418 = _6237;\n        _10411 = 1.0 - (_6210 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6237, 0.0, 1.0), 5.0))));\n        _10409 = true;\n    }\n    vec3 _6256 = max(s.sheen_color, vec3(0.0));\n    float _6265 = max(_6256.x, max(_6256.y, _6256.z));\n    if (_6265 > 0.0)\n    {\n        float _6273 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10419 = true;\n        _10420 = _6256;\n        _10421 = _6273;\n        _10422 = _6273 * _6273;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6273;\n        float _6290 = fa_sheen_albedo(param, param_1);\n        _10424 = _6290;\n        _10423 = 1.0 - min(_6265 * _6290, 1.0);\n        _10409 = true;\n    }\n    _10412 = _10411 * _10423;\n    float _6309 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6309 != 0.0)\n    {\n        vec3 _6324 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6324;\n        if (dot(_6324, _6324) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6336 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6336.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6336.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6336.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6340 = t;\n        vec3 _6341 = normalize(_6340);\n        t = _6341;\n        vec3 _6366 = normalize((_6341 * cos(s.anisotropy_rotation)) + ((cross(n, _6341) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10426 = _6366;\n        _10427 = cross(n, _6366);\n        float _6376 = roughness * roughness;\n        float _6382 = mix(_6376, 1.0, _6309 * _6309);\n        bool _6384 = _6309 > 0.0;\n        _10428 = _6384 ? _6382 : _6376;\n        _10429 = _6384 ? _6376 : _6382;\n        _10425 = _6309;\n        _10409 = true;\n    }\n    float _6401 = clamp(s.hair, 0.0, 1.0);\n    if (_6401 > 0.0)\n    {\n        vec3 _6416 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6416;\n        if (dot(_6416, _6416) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6427 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6427.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6427.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6427.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6431 = t_1;\n        vec3 _6432 = normalize(_6431);\n        t_1 = _6432;\n        vec3 _6441 = cross(n, _6432) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10432 = normalize((t_1 * s.hair_flow.x) + (_6441 * s.hair_flow.y));\n        }\n        else\n        {\n            _10432 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6441 * sin(s.anisotropy_rotation)));\n        }\n        _10430 = true;\n        _10431 = _6401;\n        _10433 = clamp(s.hair_shift, -1.0, 1.0);\n        _10434 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10435 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10436 = clamp(s.hair_wrap, 0.0, 1.0) * _6401;\n        _10409 = true;\n    }\n    return FaLayers(_10409, _10410, _10411, _10412, _10413, _10414, _10415, _10416, i.world_normal, _10418, _10419, _10420, _10421, _10422, _10423, _10424, _10425, _10426, _10427, _10428, _10429, _10430, _10431, _10432, _10433, _10434, _10435, _10436);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5964 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5967 = _5964.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5967 * _5967, exp2((-9.27999973297119140625) * ndv)) * _5967) + _5964.y)) + _5964.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5545 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5552 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5559 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5565 = dot(bx.xyz, d);\n    float _5569 = dot(by.xyz, d);\n    float _5573 = dot(bz.xyz, d);\n    float _5579;\n    if (_5565 > 9.9999999747524270787835121154785e-07)\n    {\n        _5579 = (1.0 - _5545) / _5565;\n    }\n    else\n    {\n        float _5593;\n        if (_5565 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5593 = ((-1.0) - _5545) / _5565;\n        }\n        else\n        {\n            _5593 = 1000000015047466219876688855040.0;\n        }\n        _5579 = _5593;\n    }\n    float tx = _5579;\n    float _5610;\n    if (_5569 > 9.9999999747524270787835121154785e-07)\n    {\n        _5610 = (1.0 - _5552) / _5569;\n    }\n    else\n    {\n        float _5623;\n        if (_5569 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5623 = ((-1.0) - _5552) / _5569;\n        }\n        else\n        {\n            _5623 = 1000000015047466219876688855040.0;\n        }\n        _5610 = _5623;\n    }\n    float ty = _5610;\n    float _5639;\n    if (_5573 > 9.9999999747524270787835121154785e-07)\n    {\n        _5639 = (1.0 - _5559) / _5573;\n    }\n    else\n    {\n        float _5652;\n        if (_5573 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5652 = ((-1.0) - _5559) / _5573;\n        }\n        else\n        {\n            _5652 = 1000000015047466219876688855040.0;\n        }\n        _5639 = _5652;\n    }\n    float _5664 = tx;\n    float _5667 = (_5664 > 0.0) ? _5664 : 1000000015047466219876688855040.0;\n    tx = _5667;\n    float _5668 = ty;\n    float _5671 = (_5668 > 0.0) ? _5668 : 1000000015047466219876688855040.0;\n    ty = _5671;\n    float _5681 = min(_5667, min(_5671, (_5639 > 0.0) ? _5639 : 1000000015047466219876688855040.0));\n    if (_5681 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5697 = (fa_world_pos + (d * _5681)) - posw.xyz;\n    vec3 _5702;\n    if (dot(_5697, _5697) > 1.0000000133514319600180897396058e-10)\n    {\n        _5702 = normalize(_5697);\n    }\n    else\n    {\n        _5702 = d;\n    }\n    return _5702;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5411;\n    if (lv == 0)\n    {\n        _5411 = 0.0;\n    }\n    else\n    {\n        _5411 = res + 2.0;\n    }\n    float _5421;\n    if (lv == 0)\n    {\n        _5421 = 0.0;\n    }\n    else\n    {\n        _5421 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5411, _5421)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5467;\n    if (res > 64.5)\n    {\n        _5467 = 5.0;\n    }\n    else\n    {\n        _5467 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5482 = clamp(rough, 0.0, 1.0) * (_5467 - 1.0);\n    int _5489 = int(min(floor(_5482), _5467 - 2.0));\n    float _5494 = _5482 - float(_5489);\n    vec3 param = d;\n    vec2 _5498 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5489;\n    vec2 param_4 = _5498;\n    vec3 _5508 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5494 < 0.00200000009499490261077880859375)\n    {\n        return _5508;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5489 + 1;\n    vec2 param_8 = _5498;\n    return mix(_5508, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5494));\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5728 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5732 = _5728 > 0.0005000000237487256526947021484375;\n    bool _5738;\n    if (_5732)\n    {\n        _5738 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5738 = _5732;\n    }\n    if (_5738)\n    {\n        float _5744 = rough * rough;\n        float _5773 = 0.60000002384185791015625 * _5744;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5744)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5773, 0.0500000007450580596923828125 + _5773, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5744 * 0.60000002384185791015625)) * _5728;\n    }\n    vec4 _5838;\n    vec4 _5859;\n    vec4 _5873;\n    vec4 _5887;\n    vec4 _5901;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5728;\n        bool _5828;\n        if (_5732)\n        {\n            _5828 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5828 = _5732;\n        }\n        bool run = _5828;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5838 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5838 = fa_mesh_fs_params[47];\n            }\n            origin = _5838.xy;\n            res = _5838.z;\n            wgt = _5838.w;\n            run = _5838.w > 0.0;\n            if (t == 1)\n            {\n                _5859 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5859 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5873 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5873 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5887 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5887 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5901 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5901 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5859;\n                vec4 param_2 = _5873;\n                vec4 param_3 = _5887;\n                vec4 param_4 = _5901;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6520 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6520, _6520) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6520), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6548;\n            if (L.aniso >= 0.0)\n            {\n                _6548 = L.b;\n            }\n            else\n            {\n                _6548 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6548, v), _6548), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6579 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6579.x) + (vec3(L.f90) * _6579.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6649 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6649.x) + _6649.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6710 = clamp(s.metallic, 0.0, 1.0);\n    float _6714 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _6725 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _6725;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _6710;\n    float param_5 = _6714;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_6710));\n    FaLayers _6742 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6742;\n    vec3 param_8 = _6725;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _6714;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7408 = fa_light_unshadowed(param, param_1);\n        float _7416 = dot(_7408.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_7416 > bestPower)\n        {\n            bestPower = _7416;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7445 = fa_light(param_2, param_3);\n        float _7453;\n        if (dot(s.normal, _7445.direction) > 0.5)\n        {\n            _7453 = 1.0;\n        }\n        else\n        {\n            _7453 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _7445.color) * _7453);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4656 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4659;\n            if (_4656 == 0)\n            {\n                _4659 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4667;\n                if (_4656 == 1)\n                {\n                    _4667 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4675;\n                    if (_4656 == 2)\n                    {\n                        _4675 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4683;\n                        if (_4656 == 3)\n                        {\n                            _4683 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4693 = bvec3(_4656 == 4);\n                            _4683 = vec3(_4693.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4693.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4693.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4675 = _4683;\n                    }\n                    _4667 = _4675;\n                }\n                _4659 = _4667;\n            }\n            paint = mix(_4659, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4715 = int(fa_shadows[25].x + 0.5);\n    float _4725 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4728 = _4715 > 0;\n    bool _4737;\n    if (_4728)\n    {\n        int param = _4715 - 1;\n        _4737 = _4725 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4737 = _4728;\n    }\n    if (_4737)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4741 = _4715 > 1;\n        bool _4748;\n        if (_4741)\n        {\n            _4748 = _4725 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4748 = _4741;\n        }\n        if (_4748)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4752 = _4715 > 2;\n        bool _4759;\n        if (_4752)\n        {\n            _4759 = _4725 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4759 = _4752;\n        }\n        if (_4759)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4763 = _4715 > 3;\n        bool _4770;\n        if (_4763)\n        {\n            _4770 = _4725 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4770 = _4763;\n        }\n        if (_4770)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _9653 = int(fa_pv_info.x + 0.5);\n    vec3 _9657;\n    if (_9653 == 0)\n    {\n        _9657 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _9664;\n        if (_9653 == 1)\n        {\n            _9664 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _9674 = bvec3(_9653 == 2);\n            _9664 = vec3(_9674.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _9674.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _9674.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _9657 = _9664;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _9657 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7552 = ivec2(frag) & ivec2(3);\n    int _7555 = _7552.x;\n    int _7558 = _7552.y;\n    int _7559 = _7558 & 1;\n    int _7572 = _7558 >> 1;\n    return (float((4 * ((2 * ((_7555 & 1) ^ _7559)) + _7559)) + ((2 * ((_7555 >> 1) ^ _7572)) + _7572)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7595 = fa_mesh_fs_params[54].z > 0.5;\n    if (_7595)\n    {\n        vec3 param = c;\n        vec3 _7600 = fa_linear_to_srgb(param);\n        c = _7600;\n    }\n    float _7605 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _7610;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _7620;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _7620 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _7620 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7620, 0.0);\n        _7610 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7610 = 0.5;\n    }\n    c = floor((c * _7605) + vec3(_7610)) / vec3(_7605);\n    if (_7595)\n    {\n        vec3 param_2 = c;\n        vec3 _7650 = fa_srgb_to_linear(param_2);\n        c = _7650;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _10180 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10180 = -_10180;\n    }\n    vec2 param = fa_uv;\n    vec2 _9729 = fa_retro_uv(param);\n    bool _9736 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9744;\n    if (_9736)\n    {\n        _9744 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9744 = _9736;\n    }\n    vec4 _9745;\n    if (_9744)\n    {\n        _9745 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9745 = fa_mesh_fs_params[0];\n    }\n    vec3 _9757 = normalize(_9745.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10180, fa_world_tangent, _9729, fa_vertex_color, _9757, gl_FrontFacing);\n    Surface _9765 = fa_standard_surface(param_2);\n    vec3 _10211 = _9765.albedo;\n    float _10212 = _9765.alpha;\n    vec3 _10213 = _9765.normal;\n    float _10214 = _9765.metallic;\n    float _10215 = _9765.roughness;\n    float _10216 = _9765.occlusion;\n    vec3 _10217 = _9765.emission;\n    float _10218 = _9765.clearcoat;\n    float _10219 = _9765.clearcoat_roughness;\n    vec3 _10220 = _9765.sheen_color;\n    float _10221 = _9765.sheen_roughness;\n    float _10222 = _9765.anisotropy;\n    float _10223 = _9765.anisotropy_rotation;\n    float _10224 = _9765.specular;\n    float _10225 = _9765.ior;\n    vec3 _10226 = _9765.specular_color;\n    float _10227 = _9765.transmission;\n    float _10228 = _9765.thickness;\n    vec3 _10229 = _9765.attenuation_color;\n    float _10230 = _9765.attenuation_distance;\n    float _10231 = _9765.hair;\n    float _10232 = _9765.hair_shift;\n    float _10233 = _9765.hair_secondary_shift;\n    vec3 _10234 = _9765.hair_secondary_color;\n    float _10235 = _9765.hair_wrap;\n    vec2 _10236 = _9765.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10180, fa_world_tangent, _9729, fa_vertex_color, _9757, gl_FrontFacing);\n    Surface param_4 = _9765;\n    surface(param_3, param_4);\n    _10211 = param_4.albedo;\n    _10212 = param_4.alpha;\n    _10213 = param_4.normal;\n    _10214 = param_4.metallic;\n    _10215 = param_4.roughness;\n    _10216 = param_4.occlusion;\n    _10217 = param_4.emission;\n    _10218 = param_4.clearcoat;\n    _10219 = param_4.clearcoat_roughness;\n    _10220 = param_4.sheen_color;\n    _10221 = param_4.sheen_roughness;\n    _10222 = param_4.anisotropy;\n    _10223 = param_4.anisotropy_rotation;\n    _10224 = param_4.specular;\n    _10225 = param_4.ior;\n    _10226 = param_4.specular_color;\n    _10227 = param_4.transmission;\n    _10228 = param_4.thickness;\n    _10229 = param_4.attenuation_color;\n    _10230 = param_4.attenuation_distance;\n    _10231 = param_4.hair;\n    _10232 = param_4.hair_shift;\n    _10233 = param_4.hair_secondary_shift;\n    _10234 = param_4.hair_secondary_color;\n    _10235 = param_4.hair_wrap;\n    _10236 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10180;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10211 = param_7;\n    _10213 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10211, _10212, _10213, _10214, _10215, _10216, _10217, _10218, _10219, _10220, _10221, _10222, _10223, _10224, _10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232, _10233, _10234, _10235, _10236);\n        vec3 param_10 = _10180;\n        fa_apply_weather(param_9, param_10);\n        _10211 = param_9.albedo;\n        _10212 = param_9.alpha;\n        _10213 = param_9.normal;\n        _10214 = param_9.metallic;\n        _10215 = param_9.roughness;\n        _10216 = param_9.occlusion;\n        _10217 = param_9.emission;\n        _10218 = param_9.clearcoat;\n        _10219 = param_9.clearcoat_roughness;\n        _10220 = param_9.sheen_color;\n        _10221 = param_9.sheen_roughness;\n        _10222 = param_9.anisotropy;\n        _10223 = param_9.anisotropy_rotation;\n        _10224 = param_9.specular;\n        _10225 = param_9.ior;\n        _10226 = param_9.specular_color;\n        _10227 = param_9.transmission;\n        _10228 = param_9.thickness;\n        _10229 = param_9.attenuation_color;\n        _10230 = param_9.attenuation_distance;\n        _10231 = param_9.hair;\n        _10232 = param_9.hair_shift;\n        _10233 = param_9.hair_secondary_shift;\n        _10234 = param_9.hair_secondary_color;\n        _10235 = param_9.hair_wrap;\n        _10236 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10211;\n    }\n    else\n    {\n        vec3 _9816 = _10213;\n        vec3 _9817 = normalize(_9816);\n        bool _9823 = fa_mesh_fs_params[53].z > 0.5;\n        bool _9829;\n        if (_9823)\n        {\n            _9829 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _9829 = _9823;\n        }\n        if (_9829)\n        {\n            vec3 param_11 = _9817;\n            vec3 param_12 = _9757;\n            fa_pv_apply(param_11, param_12);\n        }\n        _10213 = _9817;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _10180, fa_world_tangent, _9729, fa_vertex_color, _9757, gl_FrontFacing);\n        Surface param_14 = Surface(_10211, _10212, _9817, _10214, _10215, _10216, _10217, _10218, _10219, _10220, _10221, _10222, _10223, _10224, _10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232, _10233, _10234, _10235, _10236);\n        vec3 _9844 = lighting(param_13, param_14);\n        result = _9844;\n    }\n    vec3 _9848 = result;\n    vec3 _9849 = _9848 + _10217;\n    result = _9849;\n    vec3 param_15 = _9849;\n    vec3 param_16 = fa_world_pos;\n    vec3 _9855 = fa_shadow_debug(param_15, param_16);\n    result = _9855;\n    vec3 param_17 = _9855;\n    result = fa_pv_debug(param_17);\n    bool _9861 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9868;\n    if (!_9861)\n    {\n        _9868 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9868 = _9861;\n    }\n    if (_9868)\n    {\n        bool _9884;\n        if (_9736)\n        {\n            _9884 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9884 = _9736;\n        }\n        vec4 _9885;\n        if (_9884)\n        {\n            _9885 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _9885 = fa_mesh_fs_params[0];\n        }\n        vec3 _9895 = fa_world_pos - _9885.xyz;\n        float _9901 = dot(_9895, fa_mesh_fs_params[9].xyz);\n        bool _9905 = fa_mesh_fs_params[9].w > 0.5;\n        float _9906;\n        if (_9905)\n        {\n            _9906 = _9901;\n        }\n        else\n        {\n            _9906 = length(_9895);\n        }\n        float _9918 = _9906 - fa_mesh_fs_params[8].x;\n        if (_9918 > 0.0)\n        {\n            float _9927 = fa_mesh_fs_params[7].w * _9918;\n            float tau = _9927 * _9927;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9943;\n                if (_9905)\n                {\n                    _9943 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9901);\n                }\n                else\n                {\n                    bool _9963;\n                    if (_9736)\n                    {\n                        _9963 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _9963 = _9736;\n                    }\n                    vec4 _9964;\n                    if (_9963)\n                    {\n                        _9964 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _9964 = fa_mesh_fs_params[0];\n                    }\n                    _9943 = _9964.y;\n                }\n                float _9983 = mix(_9943, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9906, 0.0, 1.0));\n                float _9987 = fa_world_pos.y - _9983;\n                float _9992 = _9983 - fa_mesh_fs_params[8].z;\n                float _9997 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10000 = _9992 <= 0.0;\n                bool _10001 = !_10000;\n                bool _10007;\n                if (_10001)\n                {\n                    _10007 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10007 = _10000;\n                }\n                float _10008;\n                if (_10007)\n                {\n                    _10008 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10008 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9992, 80.0));\n                }\n                bool _10035;\n                if (_10001)\n                {\n                    _10035 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10035 = _10000;\n                }\n                float _10036;\n                if (_10035)\n                {\n                    _10036 = fa_mesh_fs_params[8].y * _9992;\n                }\n                else\n                {\n                    _10036 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9992, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10061 = _9997 <= 0.0;\n                bool _10068;\n                if (!_10061)\n                {\n                    _10068 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10068 = _10061;\n                }\n                float _10069;\n                if (_10068)\n                {\n                    _10069 = fa_mesh_fs_params[8].y * _9997;\n                }\n                else\n                {\n                    _10069 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9997, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10096;\n                if (abs(_9987) < 0.001000000047497451305389404296875)\n                {\n                    _10096 = _10008;\n                }\n                else\n                {\n                    _10096 = (_10069 - _10036) / _9987;\n                }\n                tau += (_9918 * max(_10096, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9906 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_18 = result;\n        vec3 _10166 = fa_retro_depth(param_18);\n        result = _10166;\n    }\n    fa_frag_color = vec4(result, _10212);\n}\n\n",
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
            "inst_name": "_684",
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
            "inst_name": "_2372",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7459",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 10,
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
            "inst_name": "_684",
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
            "inst_name": "_2372",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7459",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_684",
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
            "inst_name": "_2372",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7459",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_684",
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
            "inst_name": "_2372",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7459",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _209;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    vec3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    vec3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    vec3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _262 = fa_tex_fix(param_2, param_3);\n    vec4 _1027 = base_t;\n    _1027.x = _262.x;\n    _1027.y = _262.y;\n    _1027.z = _262.z;\n    base_t = _1027;\n    vec4 _278 = (_1027 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _970 = i.world_normal;\n    vec2 _993 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _317 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_317 * 2.0) - vec3(1.0);\n        bool _325 = fa_mesh_fs_params[57].w > 0.5;\n        bool _332;\n        if (_325)\n        {\n            _332 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _993 = m.xy;\n        }\n        else\n        {\n            vec3 _341 = m;\n            vec2 _343 = _341.xy * fa_mesh_fs_params[6].x;\n            vec3 _1035 = _341;\n            _1035.x = _343.x;\n            _1035.y = _343.y;\n            m = _1035;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1035;\n            _970 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _374 = fa_tex_fix(param_12, param_13);\n    vec4 _1038 = mrt;\n    _1038.x = _374.x;\n    _1038.y = _374.y;\n    _1038.z = _374.z;\n    mrt = _1038;\n    vec4 _406 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _450 = fa_tex_fix(param_20, param_21);\n    float _975 = fa_mesh_fs_params[20].x;\n    float _976 = fa_mesh_fs_params[20].y;\n    float _979 = fa_mesh_fs_params[20].z;\n    float _978 = fa_mesh_fs_params[21].w;\n    float _981 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _975 *= _418.y;\n            _976 *= _418.z;\n            _978 *= _406.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _979 *= mrt.x;\n            _981 *= mrt.w;\n        }\n    }\n    return Surface(_278.xyz, _278.w, _970, clamp(fa_mesh_fs_params[5].x * _374.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _374.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_418.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _450), _975, _976, fa_mesh_fs_params[21].xyz, _978, _979, fa_mesh_fs_params[20].w, _981, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _993);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _841 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _841 = -_841;\n    }\n    vec2 param = fa_uv;\n    vec2 _620 = fa_retro_uv(param);\n    bool _628 = fa_mesh_fs_params[65].x > 0.0;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    vec4 _637;\n    if (_636)\n    {\n        _637 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _637 = fa_mesh_fs_params[0];\n    }\n    vec3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _665 = normalize(param_3.normal);\n    vec3 _680 = normalize(vec3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    vec2 e = _680.xy / vec2((abs(_680.x) + abs(_680.y)) + abs(_692));\n    if (_692 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
