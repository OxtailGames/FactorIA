{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
  "slang": "glsl430",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[67];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6417;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _6417 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6417 = uv;\n    }\n    return _6417;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1607 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1614;\n    if (!_1607)\n    {\n        _1614 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1614 = _1607;\n    }\n    bool _1622;\n    if (!_1614)\n    {\n        _1622 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1622 = _1614;\n    }\n    bool _1629;\n    if (!_1622)\n    {\n        _1629 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1629 = _1622;\n    }\n    bool _1636;\n    if (!_1629)\n    {\n        _1636 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1636 = _1629;\n    }\n    if (_1636)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1646 = vec4(world_pos, 1.0);\n    float _1652 = dot(fa_mesh_fs_params[16], _1646);\n    if (!(_1652 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1674 = vec2(dot(fa_mesh_fs_params[14], _1646), dot(fa_mesh_fs_params[15], _1646)) / vec2(_1652);\n    int _1678 = int(fa_mesh_fs_params[18].x);\n    int _1682 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1682) + clamp(int(floor(((_1674.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1682 - 1)) * _1678)) + clamp(int(floor(((_1674.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1678 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1758 = fa_cluster_texel(param);\n    return ivec2(int(_1758.x), int(_1758.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6094 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6097 = fwidth(_6094);\n    bool _6100 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6107;\n    if (!_6100)\n    {\n        _6107 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6107 = _6100;\n    }\n    if (_6107)\n    {\n        fa_rt_slope = min(1.5 * _6097, 0.100000001490116119384765625 * _6094);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6122 = fa_cluster_lookup(param);\n    fa_cl_slot = _6122.x;\n    fa_cl_local = _6122.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6401 = fa_linear_to_srgb(param);\n        c = _6401;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6409 = fa_srgb_to_linear(param_1);\n            c = _6409;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _479;\n    if (i.front_facing)\n    {\n        _479 = i.world_normal;\n    }\n    else\n    {\n        _479 = -i.world_normal;\n    }\n    vec3 _503 = normalize(i.world_tangent.xyz - (_479 * dot(_479, i.world_tangent.xyz)));\n    vec3 _530 = normalize(((_503 * m.x) + ((cross(_479, _503) * i.world_tangent.w) * m.y)) + (_479 * m.z));\n    vec3 _533;\n    if (i.front_facing)\n    {\n        _533 = _530;\n    }\n    else\n    {\n        _533 = -_530;\n    }\n    return _533;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6563 = fa_tex_fix(param_2, param_3);\n    vec4 _10731 = base_t;\n    _10731.x = _6563.x;\n    _10731.y = _6563.y;\n    _10731.z = _6563.z;\n    base_t = _10731;\n    vec4 _6577 = (_10731 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10467 = i.world_normal;\n    vec2 _10490 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6612 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6612 * 2.0) - vec3(1.0);\n        bool _6619 = fa_mesh_fs_params[58].w > 0.5;\n        bool _6626;\n        if (_6619)\n        {\n            _6626 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _6626 = _6619;\n        }\n        if (_6626)\n        {\n            _10490 = m.xy;\n        }\n        else\n        {\n            vec3 _6635 = m;\n            vec2 _6637 = _6635.xy * fa_mesh_fs_params[6].x;\n            vec3 _10739 = _6635;\n            _10739.x = _6637.x;\n            _10739.y = _6637.y;\n            m = _10739;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10739;\n            _10467 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6667 = fa_tex_fix(param_12, param_13);\n    vec4 _10742 = mrt;\n    _10742.x = _6667.x;\n    _10742.y = _6667.y;\n    _10742.z = _6667.z;\n    mrt = _10742;\n    vec4 _6697 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6697.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6708 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6740 = fa_tex_fix(param_20, param_21);\n    float _10472 = fa_mesh_fs_params[20].x;\n    float _10473 = fa_mesh_fs_params[20].y;\n    float _10476 = fa_mesh_fs_params[20].z;\n    float _10475 = fa_mesh_fs_params[21].w;\n    float _10478 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10472 *= _6708.y;\n            _10473 *= _6708.z;\n            _10475 *= _6697.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10476 *= mrt.x;\n            _10478 *= mrt.w;\n        }\n    }\n    return Surface(_6577.xyz, _6577.w, _10467, clamp(fa_mesh_fs_params[5].x * _6667.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6667.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6708.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6740), _10472, _10473, fa_mesh_fs_params[21].xyz, _10475, _10476, fa_mesh_fs_params[20].w, _10478, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _10490);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1838 = rect.zw - rect.xy;\n    vec2 _1842 = _1838 * atlas;\n    vec2 _1846 = ddx * _1842;\n    vec2 _1850 = ddy * _1842;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1838), clamp(0.5 * log2(max(max(dot(_1846, _1846), dot(_1850, _1850)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1883 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1890;\n    if (!_1883)\n    {\n        _1890 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1890 = _1883;\n    }\n    if (_1890)\n    {\n        return;\n    }\n    vec3 _1896 = dFdx(world_pos);\n    vec3 _1899 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1903 = fa_cluster_texel(param);\n    int _1907 = int(_1903.w);\n    if (_1907 < 1)\n    {\n        return;\n    }\n    int _1917 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1917;\n    vec4 _1921 = fa_light_texel(param_1);\n    vec2 _1924 = _1921.yz;\n    int _1928 = int(_1921.w);\n    int param_2 = _1917 + 1;\n    vec4 _1933 = fa_light_texel(param_2);\n    float _1934 = _1933.x;\n    int _1940 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1944 = int(_1903.z);\n    vec3 _2209;\n    for (int k = 0; k < _1907; k++)\n    {\n        int _1957 = _1944 + k;\n        int param_3 = _1928 + (_1957 >> 2);\n        int _1974 = (_1917 + 2) + (int(fa_light_texel(param_3)[_1957 & 3]) * 7);\n        int param_4 = _1974 + 6;\n        vec4 _1979 = fa_light_texel(param_4);\n        if (((int(_1979.w + 0.5) >> _1940) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1974;\n        vec4 _1994 = fa_light_texel(param_5);\n        int param_6 = _1974 + 1;\n        vec4 _1999 = fa_light_texel(param_6);\n        int param_7 = _1974 + 2;\n        vec4 _2004 = fa_light_texel(param_7);\n        vec3 _2007 = _1994.xyz;\n        float _2012 = dot(_2007, world_pos) + _1994.w;\n        vec3 _2014 = _1999.xyz;\n        float _2019 = dot(_2014, world_pos) + _1999.w;\n        vec3 _2021 = _2004.xyz;\n        float _2026 = dot(_2021, world_pos) + _2004.w;\n        bool _2031 = abs(_2012) > 0.5;\n        bool _2039;\n        if (!_2031)\n        {\n            _2039 = abs(_2019) > 0.5;\n        }\n        else\n        {\n            _2039 = _2031;\n        }\n        bool _2047;\n        if (!_2039)\n        {\n            _2047 = abs(_2026) > 0.5;\n        }\n        else\n        {\n            _2047 = _2039;\n        }\n        if (_2047)\n        {\n            continue;\n        }\n        float _2062 = clamp(dot(geo_normal, normalize(_2021)) * _1979.z, 0.0, 1.0);\n        if (_2062 <= 0.0)\n        {\n            continue;\n        }\n        float _2082 = (clamp((0.5 - abs(_2026)) * 10.0, 0.0, 1.0) * _2062) * _1979.x;\n        vec2 _2090 = vec2(_2012 + 0.5, 0.5 - _2019);\n        vec2 _2100 = vec2(dot(_2007, _1896), dot(_2014, _1896));\n        vec2 _2110 = vec2(dot(_2007, _1899), dot(_2014, _1899));\n        int param_8 = _1974 + 5;\n        vec4 _2115 = fa_light_texel(param_8);\n        int param_9 = _1974 + 3;\n        vec4 _2120 = fa_light_texel(param_9);\n        int param_10 = _1974 + 4;\n        vec4 _2125 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2115.xyz;\n        bool _2135 = _2120.z > _2120.x;\n        if (_2135)\n        {\n            vec4 param_11 = _2120;\n            vec2 param_12 = _2090;\n            vec2 param_13 = _1924;\n            vec2 param_14 = _2100;\n            vec2 param_15 = _2110;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1934 > 0.5) && (_1934 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2161 = fa_dc_to_linear(param_16);\n                vec4 _10568 = tx;\n                _10568.x = _2161.x;\n                _10568.y = _2161.y;\n                _10568.z = _2161.z;\n                tx = _10568;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2082 * tex_a) * _2115.w, 0.0, 1.0)));\n        if (_2125.z > _2125.x)\n        {\n            vec4 param_17 = _2125;\n            vec2 param_18 = _2090;\n            vec2 param_19 = _1924;\n            vec2 param_20 = _2100;\n            vec2 param_21 = _2110;\n            vec4 _2205 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1934 > 1.5)\n            {\n                vec3 param_22 = _2205.xyz;\n                vec3 _2215 = fa_dc_to_srgb(param_22);\n                _2209 = _2215;\n            }\n            else\n            {\n                _2209 = _2205.xyz;\n            }\n            vec3 _2224 = (_2209 * 2.0) - vec3(1.0);\n            vec2 _2229 = _2224.xy * _1979.y;\n            vec3 _2251 = (normalize(_2007) * _2229.x) + (normalize(_2014) * _2229.y);\n            vec3 _2254 = normalize(normal);\n            normal = normalize(mix(_2254, normalize((_2254 * max(_2224.z, 0.0500000007450580596923828125)) + (_2251 - (_2254 * dot(_2254, _2251)))), vec3(clamp(_2082 * (_2135 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _7075 = ix < org.x;\n    bool _7084;\n    if (!_7075)\n    {\n        _7084 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7084 = _7075;\n    }\n    bool _7092;\n    if (!_7084)\n    {\n        _7092 = iz < org.y;\n    }\n    else\n    {\n        _7092 = _7084;\n    }\n    bool _7101;\n    if (!_7092)\n    {\n        _7101 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7101 = _7092;\n    }\n    if (_7101)\n    {\n        return 0.0;\n    }\n    int _7111 = ((ix & 31) * 32) + (iz & 31);\n    int _7116 = base + (_7111 >> 2);\n    vec4 _7127 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_7116 & 1023, _7116 >> 10), 0);\n    int _7130 = _7111 & 3;\n    float _7134;\n    if (_7130 == 0)\n    {\n        _7134 = _7127.x;\n    }\n    else\n    {\n        float _7142;\n        if (_7130 == 1)\n        {\n            _7142 = _7127.y;\n        }\n        else\n        {\n            float _7150;\n            if (_7130 == 2)\n            {\n                _7150 = _7127.z;\n            }\n            else\n            {\n                _7150 = _7127.w;\n            }\n            _7142 = _7150;\n        }\n        _7134 = _7142;\n    }\n    return float(y < (_7134 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[63].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _7180 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _7185 = _7180.xz - vec2(0.5);\n    vec2 _7188 = floor(_7185);\n    vec2 _7192 = _7185 - _7188;\n    int _7196 = int(_7188.x);\n    int _7200 = int(_7188.y);\n    int _7204 = int(fa_mesh_fs_params[63].x);\n    ivec2 _7212 = ivec2(int(fa_mesh_fs_params[63].y), int(fa_mesh_fs_params[63].z));\n    int param = _7196;\n    int param_1 = _7200;\n    float _7220 = _7180.y;\n    float param_2 = _7220;\n    int param_3 = _7204;\n    ivec2 param_4 = _7212;\n    int _7228 = _7196 + 1;\n    int param_5 = _7228;\n    int param_6 = _7200;\n    float param_7 = _7220;\n    int param_8 = _7204;\n    ivec2 param_9 = _7212;\n    int _7242 = _7200 + 1;\n    int param_10 = _7196;\n    int param_11 = _7242;\n    float param_12 = _7220;\n    int param_13 = _7204;\n    ivec2 param_14 = _7212;\n    int param_15 = _7228;\n    int param_16 = _7242;\n    float param_17 = _7220;\n    int param_18 = _7204;\n    ivec2 param_19 = _7212;\n    float _7272 = _7192.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7272), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7272), _7192.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[64].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _6862 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _6872 = _6862 + vec3(dot(_6862, _6862.yzx + vec3(33.3300018310546875)));\n    return fract((_6872.x + _6872.y) * _6872.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _6886 = floor(p);\n    vec2 _6889 = fract(p);\n    vec2 _6897 = (_6889 * _6889) * (vec2(3.0) - (_6889 * 2.0));\n    vec2 _6902 = mod(_6886, vec2(period));\n    vec2 _6909 = mod(_6886 + vec2(1.0), vec2(period));\n    vec2 param = _6902;\n    vec2 param_1 = vec2(_6909.x, _6902.y);\n    float _6921 = _6897.x;\n    vec2 param_2 = vec2(_6902.x, _6909.y);\n    vec2 param_3 = _6909;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6921), mix(fa_hash21(param_2), fa_hash21(param_3), _6921), _6897.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _6964 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6964 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _6972 = xz * 3.0;\n    vec2 _6978 = mod(floor(_6972), vec2(3840.0));\n    vec2 param = _6978 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _6996 = fract(_6972) - vec2(0.5);\n    vec2 param_1 = _6978 + vec2(3.0);\n    vec2 param_2 = _6978 + vec2(29.0);\n    vec2 _7014 = _6996 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _6978 + vec2(17.0);\n    float _7026 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _7029 = length(_7014);\n    float _7034 = _7029 - (_7026 * 0.3499999940395355224609375);\n    return (_7014 / vec2(max(_7029, 9.9999997473787516355514526367188e-05))) * ((sin(_7034 * 70.0) * (((1.0 - _7026) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7034)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_6996.x), abs(_6996.y))))) * _6964);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _7288 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _7288;\n    float _7292 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _7292;\n    float _7296 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _7296;\n    if (((_7288 <= 0.0) && (_7292 <= 0.0)) && (_7296 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _7314 = 1.0 - fa_shelter(param);\n    float _7316 = wet;\n    float _7317 = _7316 * _7314;\n    wet = _7317;\n    float _7319 = snow;\n    float _7320 = _7319 * _7314;\n    snow = _7320;\n    float _7322 = pud;\n    float _7323 = _7322 * _7314;\n    pud = _7323;\n    if (((_7317 <= 0.0) && (_7320 <= 0.0)) && (_7323 <= 0.0))\n    {\n        return;\n    }\n    vec3 _7338 = s.normal;\n    float _7342 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_7338).y);\n    float _7345 = s.metallic;\n    float _7347 = 1.0 - clamp(_7345, 0.0, 1.0);\n    float _7351 = 1.0 - _7342;\n    float _7352 = wet * _7351;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7352) * _7347));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _7352);\n    float _7375 = (0.300000011920928955078125 * _7352) * _7347;\n    if (_7375 > s.clearcoat)\n    {\n        s.clearcoat = _7375;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7388;\n    if (pud > 0.0)\n    {\n        _7388 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7388 = 0.0;\n    }\n    if (_7388 > 0.0)\n    {\n        vec2 _7406 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _7406 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_7406 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7440 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7388) * _7351;\n        if (_7440 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_7440));\n            float _7455 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_7455 > 0.0)\n            {\n                vec2 param_5 = _7406;\n                float param_6 = _7455;\n                float param_7 = fa_footprint;\n                vec2 _7467 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_7467.x, 0.0, _7467.y) * _7440);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7440));\n            s.metallic *= (1.0 - _7440);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7440);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7440);\n            s.clearcoat = max(s.clearcoat, _7440);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_7342 * 0.949999988079071044921875));\n    s.metallic *= _7351;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7342);\n    s.clearcoat *= _7351;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _8175 = float(3 << rootLevel);\n    float span = _8175;\n    vec3 _8181 = floor(rel / vec3(_8175));\n    bool _8184 = any(lessThan(_8181, vec3(0.0)));\n    bool _8192;\n    if (!_8184)\n    {\n        _8192 = any(greaterThanEqual(_8181, dims));\n    }\n    else\n    {\n        _8192 = _8184;\n    }\n    if (_8192)\n    {\n        return 0;\n    }\n    int _8212 = int((_8181.x + (dims.x * (_8181.y + (dims.y * _8181.z)))) + 0.5);\n    int param = base + (_8212 / 4);\n    int code = int(fa_light_texel(param)[_8212 & 3]);\n    vec3 org = _8181 * span;\n    int _8230 = rootLevel + 2;\n    for (int k = 0; (k < _8230) && (code > 0); k++)\n    {\n        float _8243 = span;\n        float _8244 = _8243 * 0.5;\n        span = _8244;\n        vec3 _8246 = org;\n        vec3 _8251 = step(_8246 + vec3(_8244), rel);\n        org = _8246 + (_8251 * _8244);\n        int _8269 = int(((_8251.x + (2.0 * _8251.y)) + (4.0 * _8251.z)) + 0.5);\n        int param_1 = (base + code) + (_8269 / 4);\n        code = int(fa_light_texel(param_1)[_8269 & 3]);\n    }\n    int _8286;\n    if (code < 0)\n    {\n        _8286 = -code;\n    }\n    else\n    {\n        _8286 = 0;\n    }\n    return _8286;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5514 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5517 = _5514.x;\n    float _5519 = _5514.z;\n    vec2 e = vec2(_5517, _5519);\n    if (_5514.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5519)) * ((_5517 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5517)) * ((_5519 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _8301 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _8309 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _8317 = fa_light_texel(param_2);\n    float _8321 = max(_8301.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8329 = (fa_world_pos - _8301.xyz) / vec3(_8321);\n    int _8336 = region + int(_8317.x + 0.5);\n    int param_3 = _8336;\n    vec3 param_4 = _8329;\n    vec3 param_5 = _8309.xyz;\n    int param_6 = int(_8309.w + 0.5);\n    int _8350 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8350 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _8364 = _8329 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8368 = _8336 + _8350;\n    int param_7 = _8368;\n    vec4 _8370 = fa_light_texel(param_7);\n    bool _8374 = _8370.x < 0.0;\n    int _8377;\n    if (_8374)\n    {\n        _8377 = min(int(_8370.y + 0.5), 8);\n    }\n    else\n    {\n        _8377 = 1;\n    }\n    float _8391 = 0.3257350027561187744140625 * n.y;\n    float _8395 = 0.3257350027561187744140625 * n.z;\n    float _8399 = 0.3257350027561187744140625 * n.x;\n    float _8406 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8413 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8422 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8429 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8442 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8452 = 8 + int(_8317.w);\n    int _8464;\n    float _8620;\n    float _8633;\n    float _8647;\n    for (int i = 0; i < _8377; i++)\n    {\n        if (_8374)\n        {\n            int param_8 = (_8368 + 1) + (i / 4);\n            _8464 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8464 = _8350;\n        }\n        vec4 brick = _8370;\n        if (_8374)\n        {\n            int param_9 = _8336 + _8464;\n            brick = fa_light_texel(param_9);\n        }\n        int _8497 = int(brick.x + 0.5);\n        int _8500 = _8497 & 15;\n        float _8504 = float(1 << _8500);\n        bool _8507 = !_8374;\n        bool _8513;\n        if (_8507)\n        {\n            _8513 = (_8497 & 16) != 0;\n        }\n        else\n        {\n            _8513 = _8507;\n        }\n        bool _8517 = (_8497 & 32) != 0;\n        vec3 spot = _8329;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8374)\n        {\n            vec3 _8526 = spot;\n            vec3 _8535 = clamp(_8526, brick.yzw, brick.yzw + vec3(3.0 * _8504));\n            float _8542 = 1.0 - (length(_8526 - _8535) / _8504);\n            within = _8542;\n            spot = _8535;\n            if (!(_8542 > 0.0))\n            {\n                continue;\n            }\n            float _8552 = 1.0 - within;\n            pull = within / max(_8552 * _8552, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8321 * _8504;\n            info.x = float(_8500);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _8579 = (spot - brick.yzw) / vec3(_8504);\n        vec3 _8582 = floor(_8579);\n        vec3 _8583 = clamp(_8582, vec3(0.0), vec3(2.0));\n        vec3 _8588 = clamp(_8579 - _8583, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _8452; k++)\n        {\n            float _8606 = float(k & 1);\n            float _8610 = float((k >> 1) & 1);\n            float _8614 = float((k >> 2) & 1);\n            if (_8606 > 0.5)\n            {\n                _8620 = _8588.x;\n            }\n            else\n            {\n                _8620 = 1.0 - _8588.x;\n            }\n            if (_8610 > 0.5)\n            {\n                _8633 = _8588.y;\n            }\n            else\n            {\n                _8633 = 1.0 - _8588.y;\n            }\n            if (_8614 > 0.5)\n            {\n                _8647 = _8588.z;\n            }\n            else\n            {\n                _8647 = 1.0 - _8588.z;\n            }\n            float w = (_8620 * _8633) * _8647;\n            vec3 _8661 = _8583 + vec3(_8606, _8610, _8614);\n            int _8674 = int(((_8661.x + (4.0 * _8661.y)) + (16.0 * _8661.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8336 + _8464) + 1) + (_8674 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _8694 = int(blocks[_8674 & 3]);\n            if (_8694 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_8694 < 0))\n            {\n                continue;\n            }\n            vec2 _8721 = vec2(float(_8694 % 102) * 10.0, 1024.0 + (float(_8694 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_8517)\n            {\n                vec2 param_11 = _8721 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _8744 = ((_8364 - (brick.yzw + (_8661 * _8504))) * _8321) - moved;\n            float _8747 = length(_8744);\n            if (_8747 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _8756 = _8744 / vec3(_8747);\n                float _8763 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_8756, n)) * 0.5);\n                w *= (_8763 * _8763);\n                if (!_8513)\n                {\n                    vec3 param_12 = _8756;\n                    vec2 param_13 = (_8721 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _8784 = fa_gi_fetch(param_13);\n                    float _8791 = min(_8747 / _8317.y, 1.0);\n                    float _8794 = _8784.x;\n                    if (_8791 > _8794)\n                    {\n                        float _8807 = max(_8784.y - (_8794 * _8794), 0.0);\n                        float _8812 = _8791 - _8794;\n                        float _8821 = _8807 / max(_8807 + (_8812 * _8812), 9.9999999600419720025001879548654e-13);\n                        w *= ((_8821 * _8821) * _8821);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _8721 + vec2(0.5, 10.5);\n            vec4 _8841 = fa_gi_fetch(param_14);\n            vec2 param_15 = _8721 + vec2(1.5, 10.5);\n            vec4 _8846 = fa_gi_fetch(param_15);\n            vec2 param_16 = _8721 + vec2(2.5, 10.5);\n            vec4 _8851 = fa_gi_fetch(param_16);\n            vec2 param_17 = _8721 + vec2(3.5, 10.5);\n            vec4 _8856 = fa_gi_fetch(param_17);\n            vec2 param_18 = _8721 + vec2(4.5, 10.5);\n            vec4 _8861 = fa_gi_fetch(param_18);\n            vec2 param_19 = _8721 + vec2(5.5, 10.5);\n            vec4 _8866 = fa_gi_fetch(param_19);\n            vec2 param_20 = _8721 + vec2(6.5, 10.5);\n            here += ((((((((((_8841.xyz * 0.2820948064327239990234375) + (vec3(_8841.w, _8846.xy) * _8391)) + (vec3(_8846.zw, _8851.x) * _8395)) + (_8851.yzw * _8399)) + (_8856.xyz * _8406)) + (vec3(_8856.w, _8861.xy) * _8413)) + (vec3(_8861.zw, _8866.x) * _8422)) + (_8866.yzw * _8429)) + (fa_gi_fetch(param_20).xyz * _8442)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _8957 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_8957 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_8957 / total));\n        weights += _8957;\n        if (_8507 || (_8957 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_8582, vec3(1.0)), 2.0);\n        }\n        if (_8374 && (_8957 > strongest))\n        {\n            strongest = _8957;\n            spacing = _8321 * _8504;\n            info.x = float(_8500);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _8317.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9031 = !moving;\n    bool _9038;\n    if (_9031)\n    {\n        _9038 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9038 = _9031;\n    }\n    if (_9038)\n    {\n        return;\n    }\n    vec4 _9043 = slot;\n    float _9045 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9043;\n    spacing = _9045;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _9054 = left * layer.w;\n    bool _9057 = !(left > 0.001000000047497451305389404296875);\n    bool _9064;\n    if (!_9057)\n    {\n        _9064 = !(_9054 > 0.0);\n    }\n    else\n    {\n        _9064 = _9057;\n    }\n    if (_9064)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9054);\n    left -= _9054;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _9082 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _9087 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _9087) && (i < 8); i++)\n    {\n        int param = _9082;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _9130 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _9130;\n        if (!(_9130.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9087 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5494 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5494;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5610 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5615 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5610 > 0.0005000000237487256526947021484375)\n    {\n        if (_5615)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5610;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5610;\n        }\n    }\n    bool _5666 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5666)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5697 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5697)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5615 || _5666) || _5697)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _7556 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _7561 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _7566 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _7571 = fa_light_texel(param_3);\n    bool _7574 = _7571.z < 0.5;\n    bool _7582;\n    if (!_7574)\n    {\n        _7582 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _7582 = _7574;\n    }\n    if (_7582)\n    {\n        return vec3(0.0);\n    }\n    float _7589 = max(_7556.w, 9.9999997473787516355514526367188e-05);\n    vec3 _7592 = _7561.xyz;\n    vec3 _7596 = _7556.xyz;\n    vec3 _7600 = (fa_world_pos - _7596) / vec3(_7589);\n    vec3 _7609 = min(_7600 + vec3(0.5), (_7592 - vec3(0.5)) - _7600);\n    float _7618 = min(_7609.x, min(_7609.y, _7609.z));\n    if (!(_7618 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7633 = _7592 - vec3(1.0);\n    vec3 _7634 = clamp(_7600, vec3(0.0), _7633);\n    vec3 _7642 = min(floor(_7634), max(_7592 - vec3(2.0), vec3(0.0)));\n    vec3 _7646 = _7634 - _7642;\n    vec3 _7658 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7589));\n    int _7663 = int(_7566.y + 0.5);\n    float _7668 = 0.3257350027561187744140625 * n.y;\n    float _7672 = 0.3257350027561187744140625 * n.z;\n    float _7676 = 0.3257350027561187744140625 * n.x;\n    float _7683 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7690 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7699 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7706 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7719 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _7726 = 8 + int(_7571.w);\n    float _7753;\n    float _7766;\n    float _7780;\n    for (int k = 0; k < _7726; k++)\n    {\n        float _7739 = float(k & 1);\n        float _7743 = float((k >> 1) & 1);\n        float _7747 = float((k >> 2) & 1);\n        if (_7739 > 0.5)\n        {\n            _7753 = _7646.x;\n        }\n        else\n        {\n            _7753 = 1.0 - _7646.x;\n        }\n        if (_7743 > 0.5)\n        {\n            _7766 = _7646.y;\n        }\n        else\n        {\n            _7766 = 1.0 - _7646.y;\n        }\n        if (_7747 > 0.5)\n        {\n            _7780 = _7646.z;\n        }\n        else\n        {\n            _7780 = 1.0 - _7646.z;\n        }\n        float _7790 = (_7753 * _7766) * _7780;\n        if (!(_7790 > 0.0))\n        {\n            continue;\n        }\n        vec3 _7803 = min(_7642 + vec3(_7739, _7743, _7747), _7633);\n        int _7823 = int(((_7566.x + _7803.x) + (_7561.x * (_7803.y + (_7561.y * _7803.z)))) + 0.5);\n        vec2 _7837 = vec2(float(_7823 % _7663) * 10.0, 1024.0 + (float(_7823 / _7663) * 11.0));\n        vec2 param_4 = _7837 + vec2(9.5, 10.5);\n        vec4 _7845 = fa_gi_fetch(param_4);\n        bool _7848 = _7845.y < 0.5;\n        bool _7857;\n        if (!_7848)\n        {\n            _7857 = _7845.x > _7571.y;\n        }\n        else\n        {\n            _7857 = _7848;\n        }\n        if (_7857)\n        {\n            continue;\n        }\n        vec3 _7869 = _7658 - (_7596 + (_7803 * _7589));\n        float _7872 = length(_7869);\n        vec3 _7878 = _7869 / vec3(max(_7872, 9.9999997473787516355514526367188e-05));\n        float _7888 = max(9.9999997473787516355514526367188e-05, (dot(-_7878, n) + 1.0) * 0.5);\n        float w = _7790 * (_7888 * _7888);\n        vec3 param_5 = _7878;\n        vec2 param_6 = (_7837 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _7908 = fa_gi_fetch(param_6);\n        float _7915 = _7872 / max(_7566.z, 9.9999997473787516355514526367188e-05);\n        float _7918 = _7908.x;\n        if (_7915 > _7918)\n        {\n            float _7931 = max(_7908.y - (_7918 * _7918), 0.0);\n            float _7936 = _7915 - _7918;\n            float _7945 = _7931 / max(_7931 + (_7936 * _7936), 9.9999999600419720025001879548654e-13);\n            w *= ((_7945 * _7945) * _7945);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _7837 + vec2(0.5, 10.5);\n        vec2 param_8 = _7837 + vec2(1.5, 10.5);\n        vec2 param_9 = _7837 + vec2(2.5, 10.5);\n        vec2 param_10 = _7837 + vec2(3.5, 10.5);\n        vec2 param_11 = _7837 + vec2(4.5, 10.5);\n        vec2 param_12 = _7837 + vec2(5.5, 10.5);\n        vec2 param_13 = _7837 + vec2(6.5, 10.5);\n        vec2 param_14 = _7837 + vec2(7.5, 10.5);\n        vec2 param_15 = _7837 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _7668)) + (fa_gi_fetch(param_9).xyz * _7672)) + (fa_gi_fetch(param_10).xyz * _7676)) + (fa_gi_fetch(param_11).xyz * _7683)) + (fa_gi_fetch(param_12).xyz * _7690)) + (fa_gi_fetch(param_13).xyz * _7699)) + (fa_gi_fetch(param_14).xyz * _7706)) + (fa_gi_fetch(param_15).xyz * _7719)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_7618 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8072;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8072 = _7571.x;\n    }\n    else\n    {\n        _8072 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_7566.w * _8072);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _8092 = fa_mesh_fs_params[66].x > 0.0;\n    bool _8100;\n    if (_8092)\n    {\n        _8100 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _8100 = _8092;\n    }\n    vec4 _8101;\n    if (_8100)\n    {\n        _8101 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _8101 = fa_mesh_fs_params[0];\n    }\n    vec3 _8113 = normalize(_8101.xyz - fa_world_pos);\n    int _8118 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8123 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8123) && (k < 8); k++)\n    {\n        int param = _8118 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8113;\n        vec3 _8148 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8153 = param_3 * left;\n        acc += (_8148 * _8153);\n        left -= _8153;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _9431 = 1.0 - fa_pv_cover;\n    float left = _9431;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_9431 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _9446 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _9446;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9487 = vec4(fa_world_pos, 1.0);\n        vec2 _9506 = vec2(dot(fa_mesh_fs_params[26], _9487), dot(fa_mesh_fs_params[27], _9487)) / vec2(max(dot(fa_mesh_fs_params[28], _9487), 9.9999997473787516355514526367188e-05));\n        float _9515;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9515 = (_9506.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9515 = 0.5 - (_9506.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9506.x * 0.5) + 0.5, _9515) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6024;\n    if (fa_lm.z > 0.5)\n    {\n        _6024 = 0.0;\n    }\n    else\n    {\n        _6024 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6040 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6024 >= 1.0) && (!_6040))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6055 = fa_light_texel(param_1);\n    bool _6070;\n    if (_6040)\n    {\n        _6070 = (int(_6055.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6070 = _6040;\n    }\n    if (_6070)\n    {\n        return 0.0;\n    }\n    bool _6075 = _6024 < 1.0;\n    bool _6081;\n    if (_6075)\n    {\n        _6081 = _6055.w > 0.5;\n    }\n    else\n    {\n        _6081 = _6075;\n    }\n    return _6081 ? _6024 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _837 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _850 = (c - (ru * hx)) - p;\n        vec3 _856 = ru * (2.0 * hx);\n        float _862 = max(dot(_856, _856), 9.9999999392252902907785028219223e-09);\n        float _866 = dot(_850, _856);\n        float t = clamp((-_866) / _862, 0.0, 1.0);\n        if (_837)\n        {\n            float _881 = dot(r, _856);\n            float _887 = _862 - (_881 * _881);\n            if (abs(_887) > (9.9999997473787516355514526367188e-06 * _862))\n            {\n                t = clamp(((dot(r, _850) * _881) - _866) / _887, 0.0, 1.0);\n            }\n        }\n        return (p + _850) + (_856 * t);\n    }\n    vec3 q = p;\n    float _919 = dot(r, axis);\n    bool _927;\n    if (_837)\n    {\n        _927 = abs(_919) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _927 = _837;\n    }\n    if (_927)\n    {\n        float _937 = dot(c - p, axis) / _919;\n        if (_937 > 0.0)\n        {\n            q = p + (r * _937);\n        }\n    }\n    vec3 _950 = q - c;\n    vec2 xy = vec2(dot(_950, ru), dot(_950, uu));\n    if (shape > 0.5)\n    {\n        float _965 = length(xy);\n        if (_965 > hx)\n        {\n            xy *= (hx / _965);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _756 = dot(d, right);\n    float _760 = dot(d, up);\n    float _771;\n    if (((_756 * _756) + (_760 * _760)) > 1.0000000133514319600180897396058e-10)\n    {\n        _771 = atan(_760, _756) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _771 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_771 - floor(_771)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _545 = abs(d);\n    float _547 = _545.x;\n    float _549 = _545.y;\n    bool _550 = _547 >= _549;\n    bool _558;\n    if (_550)\n    {\n        _558 = _547 >= _545.z;\n    }\n    else\n    {\n        _558 = _550;\n    }\n    int _559;\n    if (_558)\n    {\n        _559 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _572;\n        if (_549 >= _545.z)\n        {\n            _572 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _572 = (d.z > 0.0) ? 4 : 5;\n        }\n        _559 = _572;\n    }\n    return _559;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1003 = fa_light_base(param);\n    bool _1007 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1003;\n    vec4 _1011 = fa_light_texel(param_1);\n    int param_2 = _1003 + 1;\n    vec4 _1016 = fa_light_texel(param_2);\n    float _1019 = _1016.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1029 = _1007 && (_1019 > 2.5);\n    fa_light_is_area = _1029;\n    bool _1031 = _1019 < 0.5;\n    vec3 l;\n    if (_1031)\n    {\n        l = normalize(_1011.xyz);\n        if (_1007)\n        {\n            int param_3 = _1003 + 6;\n            vec4 _1045 = fa_light_texel(param_3);\n            if (_1045.z > 0.5)\n            {\n                int param_4 = _1003 + 4;\n                vec4 _1055 = fa_light_texel(param_4);\n                int param_5 = _1003 + 5;\n                vec4 _1060 = fa_light_texel(param_5);\n                vec2 param_6 = _1045.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1055.xyz) * _1055.w, (-dot(world_pos, _1060.xyz)) * _1060.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1090 = _1011.xyz;\n        vec3 _1092 = _1090 - world_pos;\n        vec3 to_light = _1092;\n        float _1095 = length(_1092);\n        float reach = _1095;\n        bool front = true;\n        if (_1029)\n        {\n            int param_8 = _1003 + 7;\n            reach = max(_1095 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1003 + 4;\n            vec4 _1119 = fa_light_texel(param_9);\n            int param_10 = _1003 + 5;\n            vec4 _1124 = fa_light_texel(param_10);\n            int param_11 = _1003 + 6;\n            vec4 _1129 = fa_light_texel(param_11);\n            float _1130 = _1129.w;\n            int param_12 = _1003 + 2;\n            vec3 _1137 = normalize(fa_light_texel(param_12).xyz);\n            bool _1139 = _1130 > 1.5;\n            bool _1147;\n            if (!_1139)\n            {\n                _1147 = dot(_1137, to_light) < 0.0;\n            }\n            else\n            {\n                _1147 = _1139;\n            }\n            front = _1147;\n            vec3 r = vec3(0.0);\n            bool _1153 = fa_mesh_fs_params[66].x > 0.0;\n            bool _1164;\n            if (_1153)\n            {\n                _1164 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n            }\n            else\n            {\n                _1164 = _1153;\n            }\n            vec4 _1165;\n            if (_1164)\n            {\n                _1165 = fa_mesh_fs_params[65];\n            }\n            else\n            {\n                _1165 = fa_mesh_fs_params[0];\n            }\n            vec3 _1178 = _1165.xyz - world_pos;\n            bool _1182 = dot(n, n) > 0.5;\n            bool _1190;\n            if (_1182)\n            {\n                _1190 = dot(_1178, _1178) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1190 = _1182;\n            }\n            if (_1190)\n            {\n                r = reflect(-normalize(_1178), normalize(n));\n            }\n            vec3 param_13 = _1090;\n            vec3 param_14 = _1137;\n            vec3 param_15 = _1119.xyz;\n            vec3 param_16 = _1124.xyz;\n            float param_17 = _1119.w;\n            float param_18 = _1124.w;\n            float param_19 = _1130;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1226 = length(to_light);\n        dist = _1226;\n        l = to_light / vec3(max(_1226, 9.9999997473787516355514526367188e-05));\n        float _1240 = reach / max(_1011.w, 0.001000000047497451305389404296875);\n        float _1246 = clamp(1.0 - (_1240 * _1240), 0.0, 1.0);\n        float _1248;\n        if (front)\n        {\n            _1248 = _1246 * _1246;\n        }\n        else\n        {\n            _1248 = 0.0;\n        }\n        atten = _1248;\n        bool _1259 = _1019 < 2.5;\n        if ((_1019 > 1.5) && _1259)\n        {\n            int param_22 = _1003 + 2;\n            vec4 _1267 = fa_light_texel(param_22);\n            float _1277 = _1267.w;\n            int param_23 = _1003 + 3;\n            vec4 _1282 = fa_light_texel(param_23);\n            float _1283 = _1282.x;\n            float cos_inner = _1283;\n            if (_1283 > 1.5)\n            {\n                cos_inner = mix(_1277, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1277, cos_inner, dot(-l, normalize(_1267.xyz)));\n        }\n        if (_1007 && (_1019 < 1.5))\n        {\n            int param_24 = _1003 + 6;\n            vec4 _1307 = fa_light_texel(param_24);\n            if (_1307.z > 0.5)\n            {\n                vec3 _1315 = -to_light;\n                int param_25 = _1003 + 4;\n                int param_26 = _1003 + 5;\n                vec3 _1329 = fa_light_texel(param_25).xyz;\n                vec3 _1333 = fa_light_texel(param_26).xyz;\n                vec3 _1342 = vec3(dot(_1315, _1329), dot(_1315, _1333), dot(_1315, cross(_1329, _1333)));\n                vec3 param_27 = _1342;\n                int _1346 = fa_cube_face(param_27);\n                int param_28 = _1346;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1373 = vec2(dot(_1342, cross(param_29, param_30)), dot(_1342, param_30)) / vec2(max(dot(_1342, param_29), 9.9999997473787516355514526367188e-05));\n                int _1377 = _1346 / 3;\n                vec2 param_31 = _1307.xy + (vec2(float(_1346 - (_1377 * 3)), float(_1377)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1373.x), 0.5 - (0.5 * _1373.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1003 + 7;\n            vec4 _1407 = fa_light_texel(param_33);\n            if (_1407.z > 0.5)\n            {\n                int param_34 = _1003 + 2;\n                int param_35 = _1003 + 4;\n                int param_36 = _1003 + 5;\n                vec2 param_37 = _1407.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1007 && _1259)\n            {\n                int param_42 = _1003 + 6;\n                vec4 _1454 = fa_light_texel(param_42);\n                int param_43 = _1003 + 7;\n                vec4 _1459 = fa_light_texel(param_43);\n                bool _1462 = _1454.z > 0.5;\n                bool _1469;\n                if (!_1462)\n                {\n                    _1469 = _1459.z > 0.5;\n                }\n                else\n                {\n                    _1469 = _1462;\n                }\n                if (_1469)\n                {\n                    int param_44 = _1003 + 2;\n                    vec4 _1476 = fa_light_texel(param_44);\n                    vec3 _1480 = normalize(_1476.xyz);\n                    int param_45 = _1003 + 4;\n                    vec4 _1485 = fa_light_texel(param_45);\n                    int param_46 = _1003 + 5;\n                    vec4 _1490 = fa_light_texel(param_46);\n                    if (_1462)\n                    {\n                        vec3 _1498 = -to_light;\n                        float _1505 = _1476.w;\n                        float _1521 = 0.5 / max(dot(_1498, _1480) * (sqrt(max(1.0 - (_1505 * _1505), 0.0)) / max(_1505, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1454.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1498, _1485.xyz) * _1521), 0.5 - (dot(_1498, _1490.xyz) * _1521));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1459.z > 0.5)\n                    {\n                        vec2 param_49 = _1459.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1480;\n                        vec3 param_52 = _1485.xyz;\n                        vec3 param_53 = _1490.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10421 = _1016.xyz * atten;\n    if (_1007)\n    {\n        _10421 *= fa_light_tint;\n    }\n    int _1589;\n    if (_1031)\n    {\n        _1589 = 0;\n    }\n    else\n    {\n        _1589 = ((_1019 > 1.5) && (_1019 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10421, atten, 1.0, dist, _1589);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _4984 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _4991 = texelFetch(fa_screen_tex_fa_shadow_smp, _4984, 0);\n    bool _4994 = _4991.w > 0.5;\n    bool _5004;\n    if (_4994)\n    {\n        _5004 = abs(d - _4991.x) <= tol;\n    }\n    else\n    {\n        _5004 = _4994;\n    }\n    if (_5004)\n    {\n        best = min(best, mod(floor(_4991.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _4984;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3180 = int(face.y + 0.5);\n    int _3191 = 32 >> _3180;\n    int _3194 = 32 >> ((want < _3180) ? _3180 : want);\n    int n = _3194;\n    vec2 _3206 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3218 = ivec2(clamp(floor(_3206 * float(_3194)), vec2(0.0), vec2(float(_3194 - 1))));\n    ivec2 page = _3218;\n    int _3236 = (((((_3191 * _3191) - (_3194 * _3194)) * 4) / 3) + (_3218.y * _3194)) + _3218.x;\n    int param = int(face.x + 0.5) + (_3236 >> 2);\n    vec4 _3246 = fa_light_texel(param);\n    int _3249 = _3236 & 3;\n    float _3253;\n    if (_3249 == 0)\n    {\n        _3253 = _3246.x;\n    }\n    else\n    {\n        float _3261;\n        if (_3249 == 1)\n        {\n            _3261 = _3246.y;\n        }\n        else\n        {\n            float _3269;\n            if (_3249 == 2)\n            {\n                _3269 = _3246.z;\n            }\n            else\n            {\n                _3269 = _3246.w;\n            }\n            _3261 = _3269;\n        }\n        _3253 = _3261;\n    }\n    if (_3253 < 0.5)\n    {\n        return -1;\n    }\n    int _3288 = int(_3253 + 0.5);\n    int _3292 = (_3288 >> 14) & 15;\n    int _3294 = 32 >> _3292;\n    n = _3294;\n    float _3297 = float(_3294);\n    page = ivec2(clamp(floor(_3206 * _3297), vec2(0.0), vec2(float(_3294 - 1))));\n    int _3309 = (_3288 & 16383) - 1;\n    int _3314 = int(fa_shadows[44].w + 0.5);\n    float _3325 = ((2.0 * face.z) * q.z) / (_3297 * 128.0);\n    float _3330;\n    if (biases.y > 0.0)\n    {\n        _3330 = biases.y;\n    }\n    else\n    {\n        _3330 = 1.5 * _3325;\n    }\n    vec3 _3344 = q + (dq * _3330);\n    float _3352 = _3344.z;\n    int _3372 = _3309 / _3314;\n    vec2 _3382 = vec2(float(_3309 - (_3372 * _3314)), float(_3372)) * 136.0;\n    uv = ((_3382 + vec2(4.0)) + clamp(((((_3344.xy / vec2((2.0 * face.z) * max(_3352, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3382 + vec2(0.5)) / fa_shadows[46].xy, (_3382 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3412;\n    if (biases.x > 0.0)\n    {\n        _3412 = biases.x;\n    }\n    else\n    {\n        _3412 = 1.5 * _3325;\n    }\n    z = vec4(_3352 - (_3412 * (1.0 + (0.5 * biases.z))), _3325, (_3325 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3288 >> 18);\n    return _3292;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2392 = fa_shadow_depth(param, param_1);\n    float _2396;\n    if (conv.x < 0.5)\n    {\n        _2396 = _2392;\n    }\n    else\n    {\n        _2396 = (conv.y * conv.z) / (conv.z - (_2392 * (conv.z - conv.y)));\n    }\n    return _2396;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2294;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n    {\n        _2294 = fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _2294 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2294, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2442 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2448 = vec2(cos(_2442), sin(_2442));\n    vec2 dir = _2448;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2457;\n        if (k < 0.0)\n        {\n            _2457 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2457 = k;\n        }\n        float _2480 = clamp((_2457 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2498 = sqrt((float(i) + 0.5) * 0.0625) * _2480;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2498));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2512 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2512 < (zr - (_2498 * plane)))\n            {\n                sum += _2512;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2540 = sum / cnt;\n        float _2550;\n        if (k < 0.0)\n        {\n            _2550 = (-k) / max(_2540, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2550 = k;\n        }\n        fa_shadow_want = ((max(zr - _2540, 0.0) * unit) * _2550) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2448;\n    }\n    float lit = 0.0;\n    int _2584 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2584; i_1++)\n    {\n        float _2603 = sqrt((float(i_1) + 0.5) / float(_2584)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2603));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2603 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2584);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3446 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3453;\n    if (!_3446)\n    {\n        _3453 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3453 = _3446;\n    }\n    if (_3453)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3466 = fa_light_texel(param);\n    float _3467 = _3466.x;\n    if (_3467 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3476 = int(_3467 + 0.5);\n    int param_1 = _3476;\n    vec4 _3480 = fa_light_texel(param_1);\n    int param_2 = _3476 + 1;\n    vec4 _3485 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3488 = _3480.y;\n    if (_3488 > 0.0)\n    {\n        float _3505 = 1.0 - smoothstep(0.75 * _3488, _3488, length(world - fa_shadows[27].xyz));\n        fade = _3505;\n        if (_3505 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3513 = _3480.x;\n    bool _3514 = _3513 > 2.5;\n    int face = 0;\n    bool _3518 = _3513 > 3.5;\n    bool _3530;\n    if (!_3518)\n    {\n        bool _3523 = !_3514;\n        bool _3529;\n        if (_3523)\n        {\n            _3529 = _3513 > 1.5;\n        }\n        else\n        {\n            _3529 = _3523;\n        }\n        _3530 = _3529;\n    }\n    else\n    {\n        _3530 = _3518;\n    }\n    if (_3530)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3544 = clamp(dot(n, l), 0.0, 1.0);\n    float _3550 = sqrt(1.0 - (_3544 * _3544));\n    int _3555 = int(_3480.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3514)\n    {\n        int param_4 = _3476 + 2;\n        vec4 _3574 = fa_light_texel(param_4);\n        int param_5 = (_3476 + 3) + face;\n        vec4 _3581 = fa_light_texel(param_5);\n        if (_3581.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3592 = world - lpos;\n        vec3 axis;\n        if (_3518)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3592;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3550;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3476 + 4;\n            vec3 _3622 = fa_light_texel(param_12).xyz;\n            int param_13 = _3476 + 5;\n            vec3 _3628 = fa_light_texel(param_13).xyz;\n            int param_14 = _3476 + 6;\n            vec3 _3634 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3592, _3622), dot(_3592, _3628), dot(_3592, _3634));\n            vec3 _3654 = vec3(dot(n, _3622), dot(n, _3628), dot(n, _3634));\n            axis = _3654;\n            dq = _3654 * _3550;\n        }\n        planes = _3574.xy;\n        bool _3664 = q.z < _3574.x;\n        bool _3673;\n        if (!_3664)\n        {\n            _3673 = q.z > planes.y;\n        }\n        else\n        {\n            _3673 = _3664;\n        }\n        bool _3686;\n        if (!_3673)\n        {\n            _3686 = abs(q.x) > (_3574.w * q.z);\n        }\n        else\n        {\n            _3686 = _3673;\n        }\n        bool _3699;\n        if (!_3686)\n        {\n            _3699 = abs(q.y) > (_3574.w * q.z);\n        }\n        else\n        {\n            _3699 = _3686;\n        }\n        if (_3699)\n        {\n            return 1.0;\n        }\n        float _3706 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3485.xy, min(sqrt(1.0 - (_3706 * _3706)) / max(abs(dot(n, _3592)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3581.xy, _3574.w, 0.0);\n        int _3779 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3574.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3485.z)), int(_3581.z + 0.5), 5);\n        own = _3779;\n        bool _3784 = (_3555 == 2) && (_3779 < 5);\n        wide = _3784;\n        tries = _3784 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3793 = (_3476 + 2) + (face * 6);\n        int param_15 = _3793;\n        int param_16 = _3793 + 1;\n        int param_17 = _3793 + 3;\n        vec4 _3807 = fa_light_texel(param_17);\n        int param_18 = _3793 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3793 + 5;\n        vec4 _3816 = fa_light_texel(param_19);\n        float _3828 = _3816.x * max(dot(_3807, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3845 = clamp(dot(n, _3807.xyz), -1.0, 1.0);\n        float _3864 = min(sqrt(1.0 - (_3845 * _3845)) / max(abs(dot(n, world - lpos)) / max(dot(_3807, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3867 = _3485.y;\n        float _3869;\n        if (_3867 > 0.0)\n        {\n            _3869 = _3867;\n        }\n        else\n        {\n            _3869 = 1.5 * _3828;\n        }\n        vec4 _3889 = vec4(world + (n * (_3869 * _3550)), 1.0);\n        float _3893 = dot(_3807, _3889);\n        if (_3893 < _3816.y)\n        {\n            return 1.0;\n        }\n        vec2 _3910 = vec2(dot(fa_light_texel(param_15), _3889), dot(fa_light_texel(param_16), _3889)) / vec2(_3893);\n        uv = _3910;\n        bool _3915 = _3910.x < rect.x;\n        bool _3924;\n        if (!_3915)\n        {\n            _3924 = uv.x > rect.z;\n        }\n        else\n        {\n            _3924 = _3915;\n        }\n        bool _3933;\n        if (!_3924)\n        {\n            _3933 = uv.y < rect.y;\n        }\n        else\n        {\n            _3933 = _3924;\n        }\n        bool _3942;\n        if (!_3933)\n        {\n            _3942 = uv.y > rect.w;\n        }\n        else\n        {\n            _3942 = _3933;\n        }\n        if (_3942)\n        {\n            return 1.0;\n        }\n        float _3948 = _3485.x;\n        float _3950;\n        if (_3948 > 0.0)\n        {\n            _3950 = _3948;\n        }\n        else\n        {\n            _3950 = 1.5 * _3828;\n        }\n        z = vec4(_3893 - (_3950 * (1.0 + (0.5 * _3864))), _3828, (_3828 * min(_3864, 3.0)) * 0.5, 0.0);\n        planes = _3816.yz;\n    }\n    float s = -1.0;\n    int _3990;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4022;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3514)\n        {\n            if (wide)\n            {\n                _3990 = min((own + 2), 5);\n            }\n            else\n            {\n                _3990 = own;\n            }\n            int param_20 = _3990;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4011 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4011;\n            if (_4011 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4022 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4022 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3555;\n        float param_37 = _3480.w;\n        float param_38 = _4022;\n        float _4065 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4065 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4065;\n        if (_3514)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4085;\n    if (s < 0.0)\n    {\n        _4085 = 1.0;\n    }\n    else\n    {\n        _4085 = mix(1.0, s, fade);\n    }\n    return _4085;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5024 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5030;\n    if (_5024)\n    {\n        _5030 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5030 = _5024;\n    }\n    bool _5036;\n    if (_5030)\n    {\n        _5036 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5036 = _5030;\n    }\n    if (_5036)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5048 = fa_light_texel(param);\n        float _5049 = _5048.z;\n        if (_5049 > 0.5)\n        {\n            traced = true;\n            float _5062 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5067 = fa_rt_slope;\n            float _5068 = ((0.00200000009499490261077880859375 * _5062) + 0.00999999977648258209228515625) + _5067;\n            vec4 _5074 = vec4(world, 1.0);\n            float _5079 = dot(fa_mesh_fs_params[28], _5074);\n            if (_5079 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5096 = vec2(dot(fa_mesh_fs_params[26], _5074), dot(fa_mesh_fs_params[27], _5074)) / vec2(_5079);\n                float _5101 = (_5096.x * 0.5) + 0.5;\n                float _5105;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5105 = (_5096.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5105 = 0.5 - (_5096.y * 0.5);\n                }\n                bool _5121 = _5101 >= 0.0;\n                bool _5127;\n                if (_5121)\n                {\n                    _5127 = _5101 < 1.0;\n                }\n                else\n                {\n                    _5127 = _5121;\n                }\n                bool _5133;\n                if (_5127)\n                {\n                    _5133 = _5105 >= 0.0;\n                }\n                else\n                {\n                    _5133 = _5127;\n                }\n                bool _5139;\n                if (_5133)\n                {\n                    _5139 = _5105 < 1.0;\n                }\n                else\n                {\n                    _5139 = _5133;\n                }\n                if (_5139)\n                {\n                    ivec2 _5146 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5157 = clamp(ivec2(vec2(_5101, _5105) * fa_mesh_fs_params[24].zw), ivec2(0), _5146 - ivec2(1));\n                    bool _5160 = _5049 < 1.5;\n                    float _5161;\n                    if (_5160)\n                    {\n                        _5161 = 1.0;\n                    }\n                    else\n                    {\n                        _5161 = (_5049 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5175 = texelFetch(fa_screen_tex_fa_shadow_smp, _5157, 0);\n                    bool _5178 = _5175.w > 0.5;\n                    bool _5188;\n                    if (_5178)\n                    {\n                        _5188 = abs(_5062 - _5175.x) <= _5068;\n                    }\n                    else\n                    {\n                        _5188 = _5178;\n                    }\n                    if (_5188)\n                    {\n                        best = mod(floor(_5175.z / _5161), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5157;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5157 + ivec2(-1);\n                        ivec2 param_2 = _5146;\n                        float param_3 = _5062;\n                        float param_4 = _5068;\n                        float param_5 = _5161;\n                        float param_6 = best;\n                        float _5213 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5213;\n                        ivec2 param_7 = _5157 + ivec2(0, -1);\n                        ivec2 param_8 = _5146;\n                        float param_9 = _5062;\n                        float param_10 = _5068;\n                        float param_11 = _5161;\n                        float param_12 = _5213;\n                        float _5228 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5228;\n                        ivec2 param_13 = _5157 + ivec2(1, -1);\n                        ivec2 param_14 = _5146;\n                        float param_15 = _5062;\n                        float param_16 = _5068;\n                        float param_17 = _5161;\n                        float param_18 = _5228;\n                        float _5243 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5243;\n                        ivec2 param_19 = _5157 + ivec2(-1, 0);\n                        ivec2 param_20 = _5146;\n                        float param_21 = _5062;\n                        float param_22 = _5068;\n                        float param_23 = _5161;\n                        float param_24 = _5243;\n                        float _5258 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5258;\n                        ivec2 param_25 = _5157 + ivec2(1, 0);\n                        ivec2 param_26 = _5146;\n                        float param_27 = _5062;\n                        float param_28 = _5068;\n                        float param_29 = _5161;\n                        float param_30 = _5258;\n                        float _5273 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5273;\n                        ivec2 param_31 = _5157 + ivec2(-1, 1);\n                        ivec2 param_32 = _5146;\n                        float param_33 = _5062;\n                        float param_34 = _5068;\n                        float param_35 = _5161;\n                        float param_36 = _5273;\n                        float _5288 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5288;\n                        ivec2 param_37 = _5157 + ivec2(0, 1);\n                        ivec2 param_38 = _5146;\n                        float param_39 = _5062;\n                        float param_40 = _5068;\n                        float param_41 = _5161;\n                        float param_42 = _5288;\n                        float _5303 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5303;\n                        ivec2 param_43 = _5157 + ivec2(1);\n                        ivec2 param_44 = _5146;\n                        float param_45 = _5062;\n                        float param_46 = _5068;\n                        float param_47 = _5161;\n                        float param_48 = _5303;\n                        float _5318 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5318;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5337 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5146.x, 0), 0);\n                        float _5341;\n                        if (_5160)\n                        {\n                            _5341 = _5337.y;\n                        }\n                        else\n                        {\n                            float _5349;\n                            if (_5049 < 2.5)\n                            {\n                                _5349 = _5337.z;\n                            }\n                            else\n                            {\n                                _5349 = _5337.w;\n                            }\n                            _5341 = _5349;\n                        }\n                        if (_5341 < 16777214.0)\n                        {\n                            float param_49 = _5341;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5368 = !traced;\n    bool _5375;\n    if (!_5368)\n    {\n        _5375 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5375 = _5368;\n    }\n    if (_5375)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5388 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5388;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2333;\n    if (i == 0)\n    {\n        _2333 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2351;\n        if (i == 1)\n        {\n            _2351 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2359;\n            if (i == 2)\n            {\n                _2359 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2359 = fa_shadows[24].w;\n            }\n            _2351 = _2359;\n        }\n        _2333 = _2351;\n    }\n    return _2333;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2649 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2654 = clamp(dot(n, l), 0.0, 1.0);\n    float _2660 = sqrt(1.0 - (_2654 * _2654));\n    float _2668 = min(_2660 / max(_2654, 0.20000000298023223876953125), 4.0);\n    float _2673;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2673 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2673 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2698 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2673 * _2660)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2698.xy;\n    z = vec4(0.0);\n    float _2706 = _2698.x;\n    bool _2709 = _2706 < rect.x;\n    bool _2718;\n    if (!_2709)\n    {\n        _2718 = _2706 > rect.z;\n    }\n    else\n    {\n        _2718 = _2709;\n    }\n    bool _2727;\n    if (!_2718)\n    {\n        _2727 = _2698.y < rect.y;\n    }\n    else\n    {\n        _2727 = _2718;\n    }\n    bool _2736;\n    if (!_2727)\n    {\n        _2736 = _2698.y > rect.w;\n    }\n    else\n    {\n        _2736 = _2727;\n    }\n    bool _2743;\n    if (!_2736)\n    {\n        _2743 = _2698.z > 1.0;\n    }\n    else\n    {\n        _2743 = _2736;\n    }\n    if (_2743)\n    {\n        return false;\n    }\n    float _2752;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2752 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2752 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2698.z - ((_2752 * (1.0 + (0.5 * _2668))) / _2649), fa_shadows[ci * 1 + 20].x, _2649, ((fa_shadows[ci * 1 + 20].x * min(_2668, 3.0)) * 0.5) / _2649);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2802 = fa_vsm_texel(param);\n    int _2805 = entry & 3;\n    float _2808;\n    if (_2805 == 0)\n    {\n        _2808 = _2802.x;\n    }\n    else\n    {\n        float _2816;\n        if (_2805 == 1)\n        {\n            _2816 = _2802.y;\n        }\n        else\n        {\n            float _2824;\n            if (_2805 == 2)\n            {\n                _2824 = _2802.z;\n            }\n            else\n            {\n                _2824 = _2802.w;\n            }\n            _2816 = _2824;\n        }\n        _2808 = _2816;\n    }\n    return _2808;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2851 = 0.125 * exp2(float(level));\n    float _2857 = exp2(float(got - level));\n    float _2880 = _2851 * _2857;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2851)) + vec2(0.5))) / vec2(_2857)) * _2880), _2880, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2899 = 0.125 * exp2(float(level));\n    vec2 _2908 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2899));\n    float _2910 = _2908.x;\n    bool _2911 = _2910 < 0.0;\n    bool _2918;\n    if (!_2911)\n    {\n        _2918 = _2908.y < 0.0;\n    }\n    else\n    {\n        _2918 = _2911;\n    }\n    bool _2925;\n    if (!_2918)\n    {\n        _2925 = _2910 >= 64.0;\n    }\n    else\n    {\n        _2925 = _2918;\n    }\n    bool _2932;\n    if (!_2925)\n    {\n        _2932 = _2908.y >= 64.0;\n    }\n    else\n    {\n        _2932 = _2925;\n    }\n    if (_2932)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2948 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2908)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2948.y * 64) + _2948.x;\n    float _2960 = fa_vsm_entry(param, param_1);\n    if (_2960 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2972 = (int(_2960 + 0.5) >> 14) & 15;\n    if (_2972 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2972;\n        vec2 param_4 = _2908;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2960);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2908 * _2899), _2899, _2960);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3009 = int(found.w + 0.5);\n    int _3017 = (_3009 & 16383) - 1;\n    int _3023 = int(fa_shadows[44].w + 0.5);\n    float _3027 = found.z * 0.0078125;\n    float _3032;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3032 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3032 = found.z * 0.01171875;\n    }\n    float _3045 = _3032 * b.z;\n    int _3071 = _3017 / _3023;\n    vec2 _3082 = vec2(float(_3017 - (_3071 * _3023)), float(_3071)) * 136.0;\n    uv = ((_3082 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3045)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3082 + vec2(0.5)) / fa_shadows[46].xy, (_3082 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3116 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3121;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3121 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3121 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3045)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3121 * (1.0 + (0.5 * b.w))) / _3116), _3027, _3116, ((_3027 * min(b.w, 3.0)) * 0.5) / _3116);\n    fa_vsm_fresh = float(_3009 >> 18);\n    return (_3009 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4105 = int(fa_shadows[25].x + 0.5);\n    if (_4105 < 1)\n    {\n        return 1.0;\n    }\n    bool _4114 = fa_shadows[29].y > 0.5;\n    float _4124 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4127;\n    if (_4114)\n    {\n        _4127 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4105 - 1;\n        _4127 = fa_shadow_split_at(param);\n    }\n    if (_4124 > _4127)\n    {\n        return 1.0;\n    }\n    int _4149 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4114)\n    {\n        int _4166 = int(fa_shadows[45].w + 0.5);\n        float _4181 = log2(max(((fa_shadows[45].x * _4124) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4186 = clamp(int(floor(_4181)), 0, _4166);\n        own = _4186;\n        if (((fa_shadows[25].y > 0.0) && (_4181 > 0.0)) && (_4186 < _4166))\n        {\n            t = clamp((fract(_4181) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4211 = (_4149 == 2) && (own < _4166);\n        wide = _4211;\n        int _4213;\n        if (_4211)\n        {\n            _4213 = min((own + 2), _4166);\n        }\n        else\n        {\n            _4213 = own;\n        }\n        m = _4213;\n        end = _4166 + 1;\n        tries = _4166 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4229 = _4105 > 1;\n        bool _4236;\n        if (_4229)\n        {\n            _4236 = _4124 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4236 = _4229;\n        }\n        if (_4236)\n        {\n            m = 1;\n        }\n        bool _4240 = _4105 > 2;\n        bool _4247;\n        if (_4240)\n        {\n            _4247 = _4124 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4247 = _4240;\n        }\n        if (_4247)\n        {\n            m = 2;\n        }\n        bool _4251 = _4105 > 3;\n        bool _4258;\n        if (_4251)\n        {\n            _4258 = _4124 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4258 = _4251;\n        }\n        if (_4258)\n        {\n            m = 3;\n        }\n        int _4262 = min(_4105, 4);\n        end = _4262;\n        tries = _4262;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4114)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4298 = clamp(dot(n, l), 0.0, 1.0);\n        float _4304 = sqrt(1.0 - (_4298 * _4298));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4304, min(_4304 / max(_4298, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4397;\n    int _4468;\n    float _4496;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4114)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4351 = fa_vsm_page_at(param_1, param_2);\n            float _4353 = _4351.w;\n            bool _4354 = _4353 >= 0.0;\n            has = _4354;\n            none = (_4353 > (-1.5)) && (!_4354);\n            if (_4354)\n            {\n                vec4 param_3 = _4351;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4374 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4374;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4390 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4390;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4397 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4397 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4149;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4397;\n            float _4439 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4439;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4468 = end;\n            }\n            else\n            {\n                _4468 = m + 1;\n            }\n            m = _4468;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4114)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4496 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4496 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4515 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4496, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4124 - (fa_shadow_split_at(param_29) - _4515)) / _4515, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4114)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4114)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4564 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4124 - (fa_shadows[24].x - _4564)) / _4564, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4585;\n        if ((found + 1) < _4105)\n        {\n            _4585 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4585 = 1.0;\n        }\n        s = mix(s, _4585, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4775 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4781;\n    if (_4775)\n    {\n        _4781 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4781 = _4775;\n    }\n    if (_4781)\n    {\n        float _4795 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4803 = vec4(fa_world_pos, 1.0);\n        float _4809 = dot(fa_mesh_fs_params[28], _4803);\n        if (_4809 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4828 = vec2(dot(fa_mesh_fs_params[26], _4803), dot(fa_mesh_fs_params[27], _4803)) / vec2(_4809);\n            float _4833 = (_4828.x * 0.5) + 0.5;\n            float _4837;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4837 = (_4828.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4837 = 0.5 - (_4828.y * 0.5);\n            }\n            bool _4853 = _4833 >= 0.0;\n            bool _4859;\n            if (_4853)\n            {\n                _4859 = _4833 < 1.0;\n            }\n            else\n            {\n                _4859 = _4853;\n            }\n            bool _4865;\n            if (_4859)\n            {\n                _4865 = _4837 >= 0.0;\n            }\n            else\n            {\n                _4865 = _4859;\n            }\n            bool _4871;\n            if (_4865)\n            {\n                _4871 = _4837 < 1.0;\n            }\n            else\n            {\n                _4871 = _4865;\n            }\n            if (_4871)\n            {\n                ivec2 _4887 = clamp(ivec2(vec2(_4833, _4837) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4895 = texelFetch(fa_screen_tex_fa_shadow_smp, _4887, 0);\n                bool _4898 = _4895.w > 0.5;\n                bool _4914;\n                if (_4898)\n                {\n                    _4914 = abs(_4795 - _4895.x) <= (((0.00200000009499490261077880859375 * _4795) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4914 = _4898;\n                }\n                if (_4914)\n                {\n                    rt_hit = true;\n                    rt_vis = _4895.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _4934 = texelFetch(fa_screen_tex_fa_shadow_smp, _4887 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _4935 = _4934.x;\n                        if (_4935 < 16777214.0)\n                        {\n                            float param = _4935;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4948 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _4948)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _4961 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _4961;\n    }\n    if (rt_hit)\n    {\n        float _4966;\n        if (_4948)\n        {\n            _4966 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4966 = rt_vis;\n        }\n        return _4966;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5750 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5757;\n    if (!_5750)\n    {\n        _5757 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5757 = _5750;\n    }\n    if (_5757)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5770 = fa_light_texel(param);\n    float _5771 = _5770.y;\n    float len = _5771;\n    if (_5771 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5781 = fa_mesh_fs_params[66].x > 0.0;\n    bool _5789;\n    if (_5781)\n    {\n        _5789 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _5789 = _5781;\n    }\n    vec4 _5790;\n    if (_5789)\n    {\n        _5790 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _5790 = fa_mesh_fs_params[0];\n    }\n    float _5801 = length(world - _5790.xyz);\n    float _5810 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5801);\n    if (_5810 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5816 = len;\n    float _5819 = min(_5816, 0.89999997615814208984375 * dist);\n    len = _5819;\n    float _5825 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5801);\n    float _5830 = _5825 + (0.5 * _5819);\n    vec3 _5836 = world + (gn * _5825);\n    float _5838 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5899;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5853 = (float(k) + _5838) * 0.083333335816860198974609375;\n        vec3 _5861 = _5836 + (l * (_5853 * len));\n        vec4 _5867 = vec4(_5861, 1.0);\n        float _5872 = dot(fa_mesh_fs_params[28], _5867);\n        if (_5872 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5890 = vec2(dot(fa_mesh_fs_params[26], _5867), dot(fa_mesh_fs_params[27], _5867)) / vec2(_5872);\n        float _5894 = _5890.x * 0.5;\n        float _5895 = _5894 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5899 = (_5890.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5899 = 0.5 - (_5890.y * 0.5);\n        }\n        bool _5915 = _5895 < 0.0;\n        bool _5922;\n        if (!_5915)\n        {\n            _5922 = _5895 >= 1.0;\n        }\n        else\n        {\n            _5922 = _5915;\n        }\n        bool _5929;\n        if (!_5922)\n        {\n            _5929 = _5899 < 0.0;\n        }\n        else\n        {\n            _5929 = _5922;\n        }\n        bool _5936;\n        if (!_5929)\n        {\n            _5936 = _5899 >= 1.0;\n        }\n        else\n        {\n            _5936 = _5929;\n        }\n        if (_5936)\n        {\n            break;\n        }\n        vec4 _5960 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5895, _5899) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5960.w < 0.5)\n        {\n            continue;\n        }\n        float _5978 = (dot(fa_mesh_fs_params[29].xyz, _5861) + fa_mesh_fs_params[29].w) - _5960.x;\n        if ((_5978 > _5825) && (_5978 < _5830))\n        {\n            occ = max(occ, (1.0 - (_5853 * _5853)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5895, 0.5 - _5894), min(_5899, 1.0 - _5899))));\n        }\n    }\n    return 1.0 - (occ * _5810);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6148 = fa_baked_keep(param);\n    if (_6148 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6174 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10447 = _6174.color;\n    float _10448 = _6174.attenuation;\n    float _10449 = _6174.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _6178 = shadow_always || fa_light_is_area;\n    bool _6185;\n    if (!_6178)\n    {\n        _6185 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6185 = _6178;\n    }\n    bool _6194;\n    if (!_6185)\n    {\n        _6194 = dot(seen, _6174.direction) > 0.0;\n    }\n    else\n    {\n        _6194 = _6185;\n    }\n    bool _6203;\n    if (!_6194)\n    {\n        _6203 = dot(coat, _6174.direction) > 0.0;\n    }\n    else\n    {\n        _6203 = _6194;\n    }\n    bool _6210;\n    if (_6203)\n    {\n        _6210 = _6174.type == 0;\n    }\n    else\n    {\n        _6210 = _6203;\n    }\n    if (_6210 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6174.direction;\n        float _6221 = fa_shadow_factor(param_5, param_6);\n        _10449 = _6221;\n        _10447 = (_10447 * _6221) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6238;\n        if (_6203)\n        {\n            _6238 = _6174.type != 0;\n        }\n        else\n        {\n            _6238 = _6203;\n        }\n        bool _6244;\n        if (_6238)\n        {\n            _6244 = _10448 > 0.0;\n        }\n        else\n        {\n            _6244 = _6238;\n        }\n        if (_6244)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6174.direction;\n            float _6263 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10449 = _6263;\n            _10447 = (_10447 * _6263) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6282;\n    if (_6203)\n    {\n        _6282 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6282 = _6203;\n    }\n    bool _6288;\n    if (_6282)\n    {\n        _6288 = _10448 > 0.0;\n    }\n    else\n    {\n        _6288 = _6282;\n    }\n    if (_6288)\n    {\n        float _6295;\n        if (_6174.type == 0)\n        {\n            _6295 = 1000000000.0;\n        }\n        else\n        {\n            _6295 = _6174._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6174.direction;\n        float param_18 = _6295;\n        float _6313 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10449 *= _6313;\n        _10447 *= _6313;\n    }\n    float _6326 = _10448;\n    float _6327 = _6326 * _6148;\n    _10448 = _6327;\n    vec3 _6331 = _10447;\n    vec3 _6332 = _6331 * _6148;\n    _10447 = _6332;\n    return LightSample(_6174.direction, _6332, _6327, _10449, _6174._distance, _6174.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6346;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _6346 = 1.0;\n    }\n    else\n    {\n        _6346 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _6346;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4629 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4632;\n            if (_4629 == 0)\n            {\n                _4632 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4640;\n                if (_4629 == 1)\n                {\n                    _4640 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4648;\n                    if (_4629 == 2)\n                    {\n                        _4648 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4656;\n                        if (_4629 == 3)\n                        {\n                            _4656 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4666 = bvec3(_4629 == 4);\n                            _4656 = vec3(_4666.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4666.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4666.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4648 = _4656;\n                    }\n                    _4640 = _4648;\n                }\n                _4632 = _4640;\n            }\n            paint = mix(_4632, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4688 = int(fa_shadows[25].x + 0.5);\n    float _4698 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4701 = _4688 > 0;\n    bool _4710;\n    if (_4701)\n    {\n        int param = _4688 - 1;\n        _4710 = _4698 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4710 = _4701;\n    }\n    if (_4710)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4714 = _4688 > 1;\n        bool _4721;\n        if (_4714)\n        {\n            _4721 = _4698 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4721 = _4714;\n        }\n        if (_4721)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4725 = _4688 > 2;\n        bool _4732;\n        if (_4725)\n        {\n            _4732 = _4698 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4732 = _4725;\n        }\n        if (_4732)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4736 = _4688 > 3;\n        bool _4743;\n        if (_4736)\n        {\n            _4743 = _4698 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4743 = _4736;\n        }\n        if (_4743)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _9379 = int(fa_pv_info.x + 0.5);\n    vec3 _9383;\n    if (_9379 == 0)\n    {\n        _9383 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _9390;\n        if (_9379 == 1)\n        {\n            _9390 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _9400 = bvec3(_9379 == 2);\n            _9390 = vec3(_9400.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _9400.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _9400.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _9383 = _9390;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _9383 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6433 = ivec2(frag) & ivec2(3);\n    int _6436 = _6433.x;\n    int _6439 = _6433.y;\n    int _6440 = _6439 & 1;\n    int _6453 = _6439 >> 1;\n    return (float((4 * ((2 * ((_6436 & 1) ^ _6440)) + _6440)) + ((2 * ((_6436 >> 1) ^ _6453)) + _6453)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6476 = fa_mesh_fs_params[55].z > 0.5;\n    if (_6476)\n    {\n        vec3 param = c;\n        vec3 _6481 = fa_linear_to_srgb(param);\n        c = _6481;\n    }\n    float _6486 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _6491;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _6501;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n        {\n            _6501 = fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _6501 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6501, 0.0);\n        _6491 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6491 = 0.5;\n    }\n    c = floor((c * _6486) + vec3(_6491)) / vec3(_6486);\n    if (_6476)\n    {\n        vec3 param_2 = c;\n        vec3 _6531 = fa_srgb_to_linear(param_2);\n        c = _6531;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _10185 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10185 = -_10185;\n    }\n    vec2 param = fa_uv;\n    vec2 _9633 = fa_retro_uv(param);\n    bool _9640 = fa_mesh_fs_params[66].x > 0.0;\n    bool _9648;\n    if (_9640)\n    {\n        _9648 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _9648 = _9640;\n    }\n    vec4 _9649;\n    if (_9648)\n    {\n        _9649 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _9649 = fa_mesh_fs_params[0];\n    }\n    vec3 _9661 = normalize(_9649.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10185, fa_world_tangent, _9633, fa_vertex_color, _9661, gl_FrontFacing);\n    Surface _9669 = fa_standard_surface(param_2);\n    vec3 _10216 = _9669.albedo;\n    float _10217 = _9669.alpha;\n    vec3 _10218 = _9669.normal;\n    float _10219 = _9669.metallic;\n    float _10220 = _9669.roughness;\n    float _10221 = _9669.occlusion;\n    vec3 _10222 = _9669.emission;\n    float _10223 = _9669.clearcoat;\n    float _10224 = _9669.clearcoat_roughness;\n    vec3 _10225 = _9669.sheen_color;\n    float _10226 = _9669.sheen_roughness;\n    float _10227 = _9669.anisotropy;\n    float _10228 = _9669.anisotropy_rotation;\n    float _10229 = _9669.specular;\n    float _10230 = _9669.ior;\n    vec3 _10231 = _9669.specular_color;\n    float _10232 = _9669.transmission;\n    float _10233 = _9669.thickness;\n    vec3 _10234 = _9669.attenuation_color;\n    float _10235 = _9669.attenuation_distance;\n    float _10236 = _9669.hair;\n    float _10237 = _9669.hair_shift;\n    float _10238 = _9669.hair_secondary_shift;\n    vec3 _10239 = _9669.hair_secondary_color;\n    float _10240 = _9669.hair_wrap;\n    vec2 _10241 = _9669.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10185, fa_world_tangent, _9633, fa_vertex_color, _9661, gl_FrontFacing);\n    Surface param_4 = _9669;\n    surface(param_3, param_4);\n    _10216 = param_4.albedo;\n    _10217 = param_4.alpha;\n    _10218 = param_4.normal;\n    _10219 = param_4.metallic;\n    _10220 = param_4.roughness;\n    _10221 = param_4.occlusion;\n    _10222 = param_4.emission;\n    _10223 = param_4.clearcoat;\n    _10224 = param_4.clearcoat_roughness;\n    _10225 = param_4.sheen_color;\n    _10226 = param_4.sheen_roughness;\n    _10227 = param_4.anisotropy;\n    _10228 = param_4.anisotropy_rotation;\n    _10229 = param_4.specular;\n    _10230 = param_4.ior;\n    _10231 = param_4.specular_color;\n    _10232 = param_4.transmission;\n    _10233 = param_4.thickness;\n    _10234 = param_4.attenuation_color;\n    _10235 = param_4.attenuation_distance;\n    _10236 = param_4.hair;\n    _10237 = param_4.hair_shift;\n    _10238 = param_4.hair_secondary_shift;\n    _10239 = param_4.hair_secondary_color;\n    _10240 = param_4.hair_wrap;\n    _10241 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10185;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10216 = param_7;\n    _10218 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10216, _10217, _10218, _10219, _10220, _10221, _10222, _10223, _10224, _10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232, _10233, _10234, _10235, _10236, _10237, _10238, _10239, _10240, _10241);\n        vec3 param_10 = _10185;\n        fa_apply_weather(param_9, param_10);\n        _10216 = param_9.albedo;\n        _10217 = param_9.alpha;\n        _10218 = param_9.normal;\n        _10219 = param_9.metallic;\n        _10220 = param_9.roughness;\n        _10221 = param_9.occlusion;\n        _10222 = param_9.emission;\n        _10223 = param_9.clearcoat;\n        _10224 = param_9.clearcoat_roughness;\n        _10225 = param_9.sheen_color;\n        _10226 = param_9.sheen_roughness;\n        _10227 = param_9.anisotropy;\n        _10228 = param_9.anisotropy_rotation;\n        _10229 = param_9.specular;\n        _10230 = param_9.ior;\n        _10231 = param_9.specular_color;\n        _10232 = param_9.transmission;\n        _10233 = param_9.thickness;\n        _10234 = param_9.attenuation_color;\n        _10235 = param_9.attenuation_distance;\n        _10236 = param_9.hair;\n        _10237 = param_9.hair_shift;\n        _10238 = param_9.hair_secondary_shift;\n        _10239 = param_9.hair_secondary_color;\n        _10240 = param_9.hair_wrap;\n        _10241 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10216;\n    }\n    else\n    {\n        vec3 _9720 = _10218;\n        vec3 _9721 = normalize(_9720);\n        bool _9727 = fa_mesh_fs_params[54].y > 0.5;\n        bool _9733;\n        if (_9727)\n        {\n            _9733 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _9733 = _9727;\n        }\n        if (_9733)\n        {\n            vec3 param_11 = _9721;\n            vec3 param_12 = _9661;\n            fa_pv_apply(param_11, param_12);\n        }\n        _10218 = _9721;\n        vec3 param_13 = _9721;\n        vec3 lit = (fa_indirect_diffuse(param_13) * _10216) * _10221;\n        int _9756 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9756; ln++)\n        {\n            int param_14 = ln;\n            int _9769 = fa_cl_light(param_14);\n            int param_15 = _9769;\n            if (fa_baked_keep(param_15) <= 0.0)\n            {\n                continue;\n            }\n            int param_16 = _9769;\n            vec3 param_17 = fa_world_pos;\n            vec3 param_18 = _10185;\n            vec3 param_19 = _10185;\n            vec3 param_20 = _10185;\n            bool param_21 = true;\n            LightSample _9790 = fa_light_shadowed(param_16, param_17, param_18, param_19, param_20, param_21);\n            SurfaceInput param_22 = SurfaceInput(fa_world_pos, _10185, fa_world_tangent, _9633, fa_vertex_color, _9661, gl_FrontFacing);\n            Surface param_23 = Surface(_10216, _10217, _10218, _10219, _10220, _10221, _10222, _10223, _10224, _10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232, _10233, _10234, _10235, _10236, _10237, _10238, _10239, _10240, _10241);\n            LightSample param_24 = _9790;\n            lit += light(param_22, param_23, param_24);\n        }\n        result = lit;\n    }\n    vec3 _9805 = result;\n    vec3 _9806 = _9805 + _10222;\n    result = _9806;\n    vec3 param_25 = _9806;\n    vec3 param_26 = fa_world_pos;\n    vec3 _9812 = fa_shadow_debug(param_25, param_26);\n    result = _9812;\n    vec3 param_27 = _9812;\n    result = fa_pv_debug(param_27);\n    bool _9818 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9825;\n    if (!_9818)\n    {\n        _9825 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9825 = _9818;\n    }\n    if (_9825)\n    {\n        bool _9841;\n        if (_9640)\n        {\n            _9841 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _9841 = _9640;\n        }\n        vec4 _9842;\n        if (_9841)\n        {\n            _9842 = fa_mesh_fs_params[65];\n        }\n        else\n        {\n            _9842 = fa_mesh_fs_params[0];\n        }\n        vec3 _9852 = fa_world_pos - _9842.xyz;\n        float _9858 = dot(_9852, fa_mesh_fs_params[9].xyz);\n        bool _9862 = fa_mesh_fs_params[9].w > 0.5;\n        float _9863;\n        if (_9862)\n        {\n            _9863 = _9858;\n        }\n        else\n        {\n            _9863 = length(_9852);\n        }\n        float _9875 = _9863 - fa_mesh_fs_params[8].x;\n        if (_9875 > 0.0)\n        {\n            float _9884 = fa_mesh_fs_params[7].w * _9875;\n            float tau = _9884 * _9884;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9900;\n                if (_9862)\n                {\n                    _9900 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9858);\n                }\n                else\n                {\n                    bool _9920;\n                    if (_9640)\n                    {\n                        _9920 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n                    }\n                    else\n                    {\n                        _9920 = _9640;\n                    }\n                    vec4 _9921;\n                    if (_9920)\n                    {\n                        _9921 = fa_mesh_fs_params[65];\n                    }\n                    else\n                    {\n                        _9921 = fa_mesh_fs_params[0];\n                    }\n                    _9900 = _9921.y;\n                }\n                float _9940 = mix(_9900, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9863, 0.0, 1.0));\n                float _9944 = fa_world_pos.y - _9940;\n                float _9949 = _9940 - fa_mesh_fs_params[8].z;\n                float _9954 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9957 = _9949 <= 0.0;\n                bool _9958 = !_9957;\n                bool _9964;\n                if (_9958)\n                {\n                    _9964 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9964 = _9957;\n                }\n                float _9965;\n                if (_9964)\n                {\n                    _9965 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9965 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9949, 80.0));\n                }\n                bool _9992;\n                if (_9958)\n                {\n                    _9992 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9992 = _9957;\n                }\n                float _9993;\n                if (_9992)\n                {\n                    _9993 = fa_mesh_fs_params[8].y * _9949;\n                }\n                else\n                {\n                    _9993 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9949, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10018 = _9954 <= 0.0;\n                bool _10025;\n                if (!_10018)\n                {\n                    _10025 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10025 = _10018;\n                }\n                float _10026;\n                if (_10025)\n                {\n                    _10026 = fa_mesh_fs_params[8].y * _9954;\n                }\n                else\n                {\n                    _10026 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9954, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10053;\n                if (abs(_9944) < 0.001000000047497451305389404296875)\n                {\n                    _10053 = _9965;\n                }\n                else\n                {\n                    _10053 = (_10026 - _9993) / _9944;\n                }\n                tau += (_9875 * max(_10053, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_9863 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_28 = result;\n        vec3 _10123 = fa_retro_depth(param_28);\n        result = _10123;\n    }\n    fa_frag_color = vec4(result, _10217);\n}\n\n",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
            "inst_name": "_2345",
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
            "inst_name": "_6352",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
            "inst_name": "_2345",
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
            "inst_name": "_6352",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
            "inst_name": "_2345",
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
            "inst_name": "_6352",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
            "inst_name": "_2345",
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
            "inst_name": "_6352",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[67];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _209;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    vec3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    vec3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    vec3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _262 = fa_tex_fix(param_2, param_3);\n    vec4 _1027 = base_t;\n    _1027.x = _262.x;\n    _1027.y = _262.y;\n    _1027.z = _262.z;\n    base_t = _1027;\n    vec4 _278 = (_1027 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _970 = i.world_normal;\n    vec2 _993 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _317 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_317 * 2.0) - vec3(1.0);\n        bool _325 = fa_mesh_fs_params[58].w > 0.5;\n        bool _332;\n        if (_325)\n        {\n            _332 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _993 = m.xy;\n        }\n        else\n        {\n            vec3 _341 = m;\n            vec2 _343 = _341.xy * fa_mesh_fs_params[6].x;\n            vec3 _1035 = _341;\n            _1035.x = _343.x;\n            _1035.y = _343.y;\n            m = _1035;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1035;\n            _970 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _374 = fa_tex_fix(param_12, param_13);\n    vec4 _1038 = mrt;\n    _1038.x = _374.x;\n    _1038.y = _374.y;\n    _1038.z = _374.z;\n    mrt = _1038;\n    vec4 _406 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _450 = fa_tex_fix(param_20, param_21);\n    float _975 = fa_mesh_fs_params[20].x;\n    float _976 = fa_mesh_fs_params[20].y;\n    float _979 = fa_mesh_fs_params[20].z;\n    float _978 = fa_mesh_fs_params[21].w;\n    float _981 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _975 *= _418.y;\n            _976 *= _418.z;\n            _978 *= _406.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _979 *= mrt.x;\n            _981 *= mrt.w;\n        }\n    }\n    return Surface(_278.xyz, _278.w, _970, clamp(fa_mesh_fs_params[5].x * _374.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _374.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_418.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _450), _975, _976, fa_mesh_fs_params[21].xyz, _978, _979, fa_mesh_fs_params[20].w, _981, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _993);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _841 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _841 = -_841;\n    }\n    vec2 param = fa_uv;\n    vec2 _620 = fa_retro_uv(param);\n    bool _628 = fa_mesh_fs_params[66].x > 0.0;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    vec4 _637;\n    if (_636)\n    {\n        _637 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _637 = fa_mesh_fs_params[0];\n    }\n    vec3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _665 = normalize(param_3.normal);\n    vec3 _680 = normalize(vec3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    vec2 e = _680.xy / vec2((abs(_680.x) + abs(_680.y)) + abs(_692));\n    if (_692 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
    }
  }
}
