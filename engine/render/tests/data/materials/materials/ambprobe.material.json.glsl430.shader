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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6270;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _6270 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6270 = uv;\n    }\n    return _6270;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1615 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1622;\n    if (!_1615)\n    {\n        _1622 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1622 = _1615;\n    }\n    bool _1630;\n    if (!_1622)\n    {\n        _1630 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1630 = _1622;\n    }\n    bool _1637;\n    if (!_1630)\n    {\n        _1637 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1637 = _1630;\n    }\n    bool _1644;\n    if (!_1637)\n    {\n        _1644 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1644 = _1637;\n    }\n    if (_1644)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1654 = vec4(world_pos, 1.0);\n    float _1660 = dot(fa_mesh_fs_params[16], _1654);\n    if (!(_1660 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1682 = vec2(dot(fa_mesh_fs_params[14], _1654), dot(fa_mesh_fs_params[15], _1654)) / vec2(_1660);\n    int _1686 = int(fa_mesh_fs_params[18].x);\n    int _1690 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1690) + clamp(int(floor(((_1682.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1690 - 1)) * _1686)) + clamp(int(floor(((_1682.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1686 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1766 = fa_cluster_texel(param);\n    return ivec2(int(_1766.x), int(_1766.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5977 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5980 = fwidth(_5977);\n    bool _5983 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5990;\n    if (!_5983)\n    {\n        _5990 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5990 = _5983;\n    }\n    if (_5990)\n    {\n        fa_rt_slope = min(1.5 * _5980, 0.100000001490116119384765625 * _5977);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6005 = fa_cluster_lookup(param);\n    fa_cl_slot = _6005.x;\n    fa_cl_local = _6005.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6254 = fa_linear_to_srgb(param);\n        c = _6254;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6262 = fa_srgb_to_linear(param_1);\n            c = _6262;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _474;\n    if (i.front_facing)\n    {\n        _474 = i.world_normal;\n    }\n    else\n    {\n        _474 = -i.world_normal;\n    }\n    vec3 _498 = normalize(i.world_tangent.xyz - (_474 * dot(_474, i.world_tangent.xyz)));\n    vec3 _525 = normalize(((_498 * m.x) + ((cross(_474, _498) * i.world_tangent.w) * m.y)) + (_474 * m.z));\n    vec3 _528;\n    if (i.front_facing)\n    {\n        _528 = _525;\n    }\n    else\n    {\n        _528 = -_525;\n    }\n    return _528;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6416 = fa_tex_fix(param_2, param_3);\n    vec4 _10613 = base_t;\n    _10613.x = _6416.x;\n    _10613.y = _6416.y;\n    _10613.z = _6416.z;\n    base_t = _10613;\n    vec4 _6430 = (_10613 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10355 = i.world_normal;\n    vec2 _10378 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6465 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6465 * 2.0) - vec3(1.0);\n        bool _6472 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6479;\n        if (_6472)\n        {\n            _6479 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6479 = _6472;\n        }\n        if (_6479)\n        {\n            _10378 = m.xy;\n        }\n        else\n        {\n            vec3 _6488 = m;\n            vec2 _6490 = _6488.xy * fa_mesh_fs_params[6].x;\n            vec3 _10621 = _6488;\n            _10621.x = _6490.x;\n            _10621.y = _6490.y;\n            m = _10621;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10621;\n            _10355 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6520 = fa_tex_fix(param_12, param_13);\n    vec4 _10624 = mrt;\n    _10624.x = _6520.x;\n    _10624.y = _6520.y;\n    _10624.z = _6520.z;\n    mrt = _10624;\n    vec4 _6550 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6550.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6561 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6593 = fa_tex_fix(param_20, param_21);\n    float _10360 = fa_mesh_fs_params[20].x;\n    float _10361 = fa_mesh_fs_params[20].y;\n    float _10364 = fa_mesh_fs_params[20].z;\n    float _10363 = fa_mesh_fs_params[21].w;\n    float _10366 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10360 *= _6561.y;\n            _10361 *= _6561.z;\n            _10363 *= _6550.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10364 *= mrt.x;\n            _10366 *= mrt.w;\n        }\n    }\n    return Surface(_6430.xyz, _6430.w, _10355, clamp(fa_mesh_fs_params[5].x * _6520.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6520.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6561.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6593), _10360, _10361, fa_mesh_fs_params[21].xyz, _10363, _10364, fa_mesh_fs_params[20].w, _10366, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10378);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1846 = rect.zw - rect.xy;\n    vec2 _1850 = _1846 * atlas;\n    vec2 _1854 = ddx * _1850;\n    vec2 _1858 = ddy * _1850;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1846), clamp(0.5 * log2(max(max(dot(_1854, _1854), dot(_1858, _1858)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1891 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1898;\n    if (!_1891)\n    {\n        _1898 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1898 = _1891;\n    }\n    if (_1898)\n    {\n        return;\n    }\n    vec3 _1904 = dFdx(world_pos);\n    vec3 _1907 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1911 = fa_cluster_texel(param);\n    int _1915 = int(_1911.w);\n    if (_1915 < 1)\n    {\n        return;\n    }\n    int _1925 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1925;\n    vec4 _1929 = fa_light_texel(param_1);\n    vec2 _1932 = _1929.yz;\n    int _1936 = int(_1929.w);\n    int param_2 = _1925 + 1;\n    vec4 _1941 = fa_light_texel(param_2);\n    float _1942 = _1941.x;\n    int _1948 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1952 = int(_1911.z);\n    vec3 _2217;\n    for (int k = 0; k < _1915; k++)\n    {\n        int _1965 = _1952 + k;\n        int param_3 = _1936 + (_1965 >> 2);\n        int _1982 = (_1925 + 2) + (int(fa_light_texel(param_3)[_1965 & 3]) * 7);\n        int param_4 = _1982 + 6;\n        vec4 _1987 = fa_light_texel(param_4);\n        if (((int(_1987.w + 0.5) >> _1948) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1982;\n        vec4 _2002 = fa_light_texel(param_5);\n        int param_6 = _1982 + 1;\n        vec4 _2007 = fa_light_texel(param_6);\n        int param_7 = _1982 + 2;\n        vec4 _2012 = fa_light_texel(param_7);\n        vec3 _2015 = _2002.xyz;\n        float _2020 = dot(_2015, world_pos) + _2002.w;\n        vec3 _2022 = _2007.xyz;\n        float _2027 = dot(_2022, world_pos) + _2007.w;\n        vec3 _2029 = _2012.xyz;\n        float _2034 = dot(_2029, world_pos) + _2012.w;\n        bool _2039 = abs(_2020) > 0.5;\n        bool _2047;\n        if (!_2039)\n        {\n            _2047 = abs(_2027) > 0.5;\n        }\n        else\n        {\n            _2047 = _2039;\n        }\n        bool _2055;\n        if (!_2047)\n        {\n            _2055 = abs(_2034) > 0.5;\n        }\n        else\n        {\n            _2055 = _2047;\n        }\n        if (_2055)\n        {\n            continue;\n        }\n        float _2070 = clamp(dot(geo_normal, normalize(_2029)) * _1987.z, 0.0, 1.0);\n        if (_2070 <= 0.0)\n        {\n            continue;\n        }\n        float _2090 = (clamp((0.5 - abs(_2034)) * 10.0, 0.0, 1.0) * _2070) * _1987.x;\n        vec2 _2098 = vec2(_2020 + 0.5, 0.5 - _2027);\n        vec2 _2108 = vec2(dot(_2015, _1904), dot(_2022, _1904));\n        vec2 _2118 = vec2(dot(_2015, _1907), dot(_2022, _1907));\n        int param_8 = _1982 + 5;\n        vec4 _2123 = fa_light_texel(param_8);\n        int param_9 = _1982 + 3;\n        vec4 _2128 = fa_light_texel(param_9);\n        int param_10 = _1982 + 4;\n        vec4 _2133 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2123.xyz;\n        bool _2143 = _2128.z > _2128.x;\n        if (_2143)\n        {\n            vec4 param_11 = _2128;\n            vec2 param_12 = _2098;\n            vec2 param_13 = _1932;\n            vec2 param_14 = _2108;\n            vec2 param_15 = _2118;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1942 > 0.5) && (_1942 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2169 = fa_dc_to_linear(param_16);\n                vec4 _10456 = tx;\n                _10456.x = _2169.x;\n                _10456.y = _2169.y;\n                _10456.z = _2169.z;\n                tx = _10456;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2090 * tex_a) * _2123.w, 0.0, 1.0)));\n        if (_2133.z > _2133.x)\n        {\n            vec4 param_17 = _2133;\n            vec2 param_18 = _2098;\n            vec2 param_19 = _1932;\n            vec2 param_20 = _2108;\n            vec2 param_21 = _2118;\n            vec4 _2213 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1942 > 1.5)\n            {\n                vec3 param_22 = _2213.xyz;\n                vec3 _2223 = fa_dc_to_srgb(param_22);\n                _2217 = _2223;\n            }\n            else\n            {\n                _2217 = _2213.xyz;\n            }\n            vec3 _2232 = (_2217 * 2.0) - vec3(1.0);\n            vec2 _2237 = _2232.xy * _1987.y;\n            vec3 _2259 = (normalize(_2015) * _2237.x) + (normalize(_2022) * _2237.y);\n            vec3 _2262 = normalize(normal);\n            normal = normalize(mix(_2262, normalize((_2262 * max(_2232.z, 0.0500000007450580596923828125)) + (_2259 - (_2262 * dot(_2262, _2259)))), vec3(clamp(_2090 * (_2143 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _6928 = ix < org.x;\n    bool _6937;\n    if (!_6928)\n    {\n        _6937 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6937 = _6928;\n    }\n    bool _6945;\n    if (!_6937)\n    {\n        _6945 = iz < org.y;\n    }\n    else\n    {\n        _6945 = _6937;\n    }\n    bool _6954;\n    if (!_6945)\n    {\n        _6954 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6954 = _6945;\n    }\n    if (_6954)\n    {\n        return 0.0;\n    }\n    int _6964 = ((ix & 31) * 32) + (iz & 31);\n    int _6969 = base + (_6964 >> 2);\n    vec4 _6980 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_6969 & 1023, _6969 >> 10), 0);\n    int _6983 = _6964 & 3;\n    float _6987;\n    if (_6983 == 0)\n    {\n        _6987 = _6980.x;\n    }\n    else\n    {\n        float _6995;\n        if (_6983 == 1)\n        {\n            _6995 = _6980.y;\n        }\n        else\n        {\n            float _7003;\n            if (_6983 == 2)\n            {\n                _7003 = _6980.z;\n            }\n            else\n            {\n                _7003 = _6980.w;\n            }\n            _6995 = _7003;\n        }\n        _6987 = _6995;\n    }\n    return float(y < (_6987 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _7033 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _7038 = _7033.xz - vec2(0.5);\n    vec2 _7041 = floor(_7038);\n    vec2 _7045 = _7038 - _7041;\n    int _7049 = int(_7041.x);\n    int _7053 = int(_7041.y);\n    int _7057 = int(fa_mesh_fs_params[62].x);\n    ivec2 _7065 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _7049;\n    int param_1 = _7053;\n    float _7073 = _7033.y;\n    float param_2 = _7073;\n    int param_3 = _7057;\n    ivec2 param_4 = _7065;\n    int _7081 = _7049 + 1;\n    int param_5 = _7081;\n    int param_6 = _7053;\n    float param_7 = _7073;\n    int param_8 = _7057;\n    ivec2 param_9 = _7065;\n    int _7095 = _7053 + 1;\n    int param_10 = _7049;\n    int param_11 = _7095;\n    float param_12 = _7073;\n    int param_13 = _7057;\n    ivec2 param_14 = _7065;\n    int param_15 = _7081;\n    int param_16 = _7095;\n    float param_17 = _7073;\n    int param_18 = _7057;\n    ivec2 param_19 = _7065;\n    float _7125 = _7045.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7125), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7125), _7045.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _6715 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _6725 = _6715 + vec3(dot(_6715, _6715.yzx + vec3(33.3300018310546875)));\n    return fract((_6725.x + _6725.y) * _6725.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _6739 = floor(p);\n    vec2 _6742 = fract(p);\n    vec2 _6750 = (_6742 * _6742) * (vec2(3.0) - (_6742 * 2.0));\n    vec2 _6755 = mod(_6739, vec2(period));\n    vec2 _6762 = mod(_6739 + vec2(1.0), vec2(period));\n    vec2 param = _6755;\n    vec2 param_1 = vec2(_6762.x, _6755.y);\n    float _6774 = _6750.x;\n    vec2 param_2 = vec2(_6755.x, _6762.y);\n    vec2 param_3 = _6762;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6774), mix(fa_hash21(param_2), fa_hash21(param_3), _6774), _6750.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _6817 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6817 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _6825 = xz * 3.0;\n    vec2 _6831 = mod(floor(_6825), vec2(3840.0));\n    vec2 param = _6831 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _6849 = fract(_6825) - vec2(0.5);\n    vec2 param_1 = _6831 + vec2(3.0);\n    vec2 param_2 = _6831 + vec2(29.0);\n    vec2 _6867 = _6849 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _6831 + vec2(17.0);\n    float _6879 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _6882 = length(_6867);\n    float _6887 = _6882 - (_6879 * 0.3499999940395355224609375);\n    return (_6867 / vec2(max(_6882, 9.9999997473787516355514526367188e-05))) * ((sin(_6887 * 70.0) * (((1.0 - _6879) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6887)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_6849.x), abs(_6849.y))))) * _6817);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _7141 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _7141;\n    float _7145 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _7145;\n    float _7149 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _7149;\n    if (((_7141 <= 0.0) && (_7145 <= 0.0)) && (_7149 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _7167 = 1.0 - fa_shelter(param);\n    float _7169 = wet;\n    float _7170 = _7169 * _7167;\n    wet = _7170;\n    float _7172 = snow;\n    float _7173 = _7172 * _7167;\n    snow = _7173;\n    float _7175 = pud;\n    float _7176 = _7175 * _7167;\n    pud = _7176;\n    if (((_7170 <= 0.0) && (_7173 <= 0.0)) && (_7176 <= 0.0))\n    {\n        return;\n    }\n    vec3 _7191 = s.normal;\n    float _7195 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_7191).y);\n    float _7198 = s.metallic;\n    float _7200 = 1.0 - clamp(_7198, 0.0, 1.0);\n    float _7204 = 1.0 - _7195;\n    float _7205 = wet * _7204;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7205) * _7200));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _7205);\n    float _7228 = (0.300000011920928955078125 * _7205) * _7200;\n    if (_7228 > s.clearcoat)\n    {\n        s.clearcoat = _7228;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7241;\n    if (pud > 0.0)\n    {\n        _7241 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7241 = 0.0;\n    }\n    if (_7241 > 0.0)\n    {\n        vec2 _7259 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _7259 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_7259 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7293 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7241) * _7204;\n        if (_7293 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_7293));\n            float _7308 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_7308 > 0.0)\n            {\n                vec2 param_5 = _7259;\n                float param_6 = _7308;\n                float param_7 = fa_footprint;\n                vec2 _7320 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_7320.x, 0.0, _7320.y) * _7293);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7293));\n            s.metallic *= (1.0 - _7293);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7293);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7293);\n            s.clearcoat = max(s.clearcoat, _7293);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_7195 * 0.949999988079071044921875));\n    s.metallic *= _7204;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7195);\n    s.clearcoat *= _7204;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _8028 = float(3 << rootLevel);\n    float span = _8028;\n    vec3 _8034 = floor(rel / vec3(_8028));\n    bool _8037 = any(lessThan(_8034, vec3(0.0)));\n    bool _8045;\n    if (!_8037)\n    {\n        _8045 = any(greaterThanEqual(_8034, dims));\n    }\n    else\n    {\n        _8045 = _8037;\n    }\n    if (_8045)\n    {\n        return 0;\n    }\n    int _8065 = int((_8034.x + (dims.x * (_8034.y + (dims.y * _8034.z)))) + 0.5);\n    int param = base + (_8065 / 4);\n    int code = int(fa_light_texel(param)[_8065 & 3]);\n    vec3 org = _8034 * span;\n    int _8083 = rootLevel + 2;\n    for (int k = 0; (k < _8083) && (code > 0); k++)\n    {\n        float _8096 = span;\n        float _8097 = _8096 * 0.5;\n        span = _8097;\n        vec3 _8099 = org;\n        vec3 _8104 = step(_8099 + vec3(_8097), rel);\n        org = _8099 + (_8104 * _8097);\n        int _8122 = int(((_8104.x + (2.0 * _8104.y)) + (4.0 * _8104.z)) + 0.5);\n        int param_1 = (base + code) + (_8122 / 4);\n        code = int(fa_light_texel(param_1)[_8122 & 3]);\n    }\n    int _8139;\n    if (code < 0)\n    {\n        _8139 = -code;\n    }\n    else\n    {\n        _8139 = 0;\n    }\n    return _8139;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5435 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5438 = _5435.x;\n    float _5440 = _5435.z;\n    vec2 e = vec2(_5438, _5440);\n    if (_5435.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5440)) * ((_5438 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5438)) * ((_5440 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _8154 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _8162 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _8170 = fa_light_texel(param_2);\n    float _8174 = max(_8154.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8182 = (fa_world_pos - _8154.xyz) / vec3(_8174);\n    int _8189 = region + int(_8170.x + 0.5);\n    int param_3 = _8189;\n    vec3 param_4 = _8182;\n    vec3 param_5 = _8162.xyz;\n    int param_6 = int(_8162.w + 0.5);\n    int _8203 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8203 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _8217 = _8182 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8221 = _8189 + _8203;\n    int param_7 = _8221;\n    vec4 _8223 = fa_light_texel(param_7);\n    bool _8227 = _8223.x < 0.0;\n    int _8230;\n    if (_8227)\n    {\n        _8230 = min(int(_8223.y + 0.5), 8);\n    }\n    else\n    {\n        _8230 = 1;\n    }\n    float _8244 = 0.3257350027561187744140625 * n.y;\n    float _8248 = 0.3257350027561187744140625 * n.z;\n    float _8252 = 0.3257350027561187744140625 * n.x;\n    float _8259 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8266 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8275 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8282 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8295 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8305 = 8 + int(_8170.w);\n    int _8317;\n    float _8473;\n    float _8486;\n    float _8500;\n    for (int i = 0; i < _8230; i++)\n    {\n        if (_8227)\n        {\n            int param_8 = (_8221 + 1) + (i / 4);\n            _8317 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8317 = _8203;\n        }\n        vec4 brick = _8223;\n        if (_8227)\n        {\n            int param_9 = _8189 + _8317;\n            brick = fa_light_texel(param_9);\n        }\n        int _8350 = int(brick.x + 0.5);\n        int _8353 = _8350 & 15;\n        float _8357 = float(1 << _8353);\n        bool _8360 = !_8227;\n        bool _8366;\n        if (_8360)\n        {\n            _8366 = (_8350 & 16) != 0;\n        }\n        else\n        {\n            _8366 = _8360;\n        }\n        bool _8370 = (_8350 & 32) != 0;\n        vec3 spot = _8182;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8227)\n        {\n            vec3 _8379 = spot;\n            vec3 _8388 = clamp(_8379, brick.yzw, brick.yzw + vec3(3.0 * _8357));\n            float _8395 = 1.0 - (length(_8379 - _8388) / _8357);\n            within = _8395;\n            spot = _8388;\n            if (!(_8395 > 0.0))\n            {\n                continue;\n            }\n            float _8405 = 1.0 - within;\n            pull = within / max(_8405 * _8405, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8174 * _8357;\n            info.x = float(_8353);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _8432 = (spot - brick.yzw) / vec3(_8357);\n        vec3 _8435 = floor(_8432);\n        vec3 _8436 = clamp(_8435, vec3(0.0), vec3(2.0));\n        vec3 _8441 = clamp(_8432 - _8436, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _8305; k++)\n        {\n            float _8459 = float(k & 1);\n            float _8463 = float((k >> 1) & 1);\n            float _8467 = float((k >> 2) & 1);\n            if (_8459 > 0.5)\n            {\n                _8473 = _8441.x;\n            }\n            else\n            {\n                _8473 = 1.0 - _8441.x;\n            }\n            if (_8463 > 0.5)\n            {\n                _8486 = _8441.y;\n            }\n            else\n            {\n                _8486 = 1.0 - _8441.y;\n            }\n            if (_8467 > 0.5)\n            {\n                _8500 = _8441.z;\n            }\n            else\n            {\n                _8500 = 1.0 - _8441.z;\n            }\n            float w = (_8473 * _8486) * _8500;\n            vec3 _8514 = _8436 + vec3(_8459, _8463, _8467);\n            int _8527 = int(((_8514.x + (4.0 * _8514.y)) + (16.0 * _8514.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8189 + _8317) + 1) + (_8527 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _8547 = int(blocks[_8527 & 3]);\n            if (_8547 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_8547 < 0))\n            {\n                continue;\n            }\n            vec2 _8574 = vec2(float(_8547 % 102) * 10.0, 1024.0 + (float(_8547 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_8370)\n            {\n                vec2 param_11 = _8574 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _8597 = ((_8217 - (brick.yzw + (_8514 * _8357))) * _8174) - moved;\n            float _8600 = length(_8597);\n            if (_8600 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _8609 = _8597 / vec3(_8600);\n                float _8616 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_8609, n)) * 0.5);\n                w *= (_8616 * _8616);\n                if (!_8366)\n                {\n                    vec3 param_12 = _8609;\n                    vec2 param_13 = (_8574 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _8637 = fa_gi_fetch(param_13);\n                    float _8644 = min(_8600 / _8170.y, 1.0);\n                    float _8647 = _8637.x;\n                    if (_8644 > _8647)\n                    {\n                        float _8660 = max(_8637.y - (_8647 * _8647), 0.0);\n                        float _8665 = _8644 - _8647;\n                        float _8674 = _8660 / max(_8660 + (_8665 * _8665), 9.9999999600419720025001879548654e-13);\n                        w *= ((_8674 * _8674) * _8674);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _8574 + vec2(0.5, 10.5);\n            vec4 _8694 = fa_gi_fetch(param_14);\n            vec2 param_15 = _8574 + vec2(1.5, 10.5);\n            vec4 _8699 = fa_gi_fetch(param_15);\n            vec2 param_16 = _8574 + vec2(2.5, 10.5);\n            vec4 _8704 = fa_gi_fetch(param_16);\n            vec2 param_17 = _8574 + vec2(3.5, 10.5);\n            vec4 _8709 = fa_gi_fetch(param_17);\n            vec2 param_18 = _8574 + vec2(4.5, 10.5);\n            vec4 _8714 = fa_gi_fetch(param_18);\n            vec2 param_19 = _8574 + vec2(5.5, 10.5);\n            vec4 _8719 = fa_gi_fetch(param_19);\n            vec2 param_20 = _8574 + vec2(6.5, 10.5);\n            here += ((((((((((_8694.xyz * 0.2820948064327239990234375) + (vec3(_8694.w, _8699.xy) * _8244)) + (vec3(_8699.zw, _8704.x) * _8248)) + (_8704.yzw * _8252)) + (_8709.xyz * _8259)) + (vec3(_8709.w, _8714.xy) * _8266)) + (vec3(_8714.zw, _8719.x) * _8275)) + (_8719.yzw * _8282)) + (fa_gi_fetch(param_20).xyz * _8295)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _8810 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_8810 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_8810 / total));\n        weights += _8810;\n        if (_8360 || (_8810 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_8435, vec3(1.0)), 2.0);\n        }\n        if (_8227 && (_8810 > strongest))\n        {\n            strongest = _8810;\n            spacing = _8174 * _8357;\n            info.x = float(_8353);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _8170.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _8884 = !moving;\n    bool _8891;\n    if (_8884)\n    {\n        _8891 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _8891 = _8884;\n    }\n    if (_8891)\n    {\n        return;\n    }\n    vec4 _8896 = slot;\n    float _8898 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _8896;\n    spacing = _8898;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _8907 = left * layer.w;\n    bool _8910 = !(left > 0.001000000047497451305389404296875);\n    bool _8917;\n    if (!_8910)\n    {\n        _8917 = !(_8907 > 0.0);\n    }\n    else\n    {\n        _8917 = _8910;\n    }\n    if (_8917)\n    {\n        return;\n    }\n    acc += (layer.xyz * _8907);\n    left -= _8907;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _8935 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _8940 = int(fa_mesh_fs_params[53].z + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _8940) && (i < 8); i++)\n    {\n        int param = _8935;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _8983 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _8983;\n        if (!(_8983.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_8940 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5415 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5415;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5531 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5536 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5531 > 0.0005000000237487256526947021484375)\n    {\n        if (_5536)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5531;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5531;\n        }\n    }\n    bool _5587 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5587)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5618 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5618)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5536 || _5587) || _5618)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _7409 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _7414 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _7419 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _7424 = fa_light_texel(param_3);\n    bool _7427 = _7424.z < 0.5;\n    bool _7435;\n    if (!_7427)\n    {\n        _7435 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _7435 = _7427;\n    }\n    if (_7435)\n    {\n        return vec3(0.0);\n    }\n    float _7442 = max(_7409.w, 9.9999997473787516355514526367188e-05);\n    vec3 _7445 = _7414.xyz;\n    vec3 _7449 = _7409.xyz;\n    vec3 _7453 = (fa_world_pos - _7449) / vec3(_7442);\n    vec3 _7462 = min(_7453 + vec3(0.5), (_7445 - vec3(0.5)) - _7453);\n    float _7471 = min(_7462.x, min(_7462.y, _7462.z));\n    if (!(_7471 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7486 = _7445 - vec3(1.0);\n    vec3 _7487 = clamp(_7453, vec3(0.0), _7486);\n    vec3 _7495 = min(floor(_7487), max(_7445 - vec3(2.0), vec3(0.0)));\n    vec3 _7499 = _7487 - _7495;\n    vec3 _7511 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7442));\n    int _7516 = int(_7419.y + 0.5);\n    float _7521 = 0.3257350027561187744140625 * n.y;\n    float _7525 = 0.3257350027561187744140625 * n.z;\n    float _7529 = 0.3257350027561187744140625 * n.x;\n    float _7536 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7543 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7552 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7559 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7572 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _7579 = 8 + int(_7424.w);\n    float _7606;\n    float _7619;\n    float _7633;\n    for (int k = 0; k < _7579; k++)\n    {\n        float _7592 = float(k & 1);\n        float _7596 = float((k >> 1) & 1);\n        float _7600 = float((k >> 2) & 1);\n        if (_7592 > 0.5)\n        {\n            _7606 = _7499.x;\n        }\n        else\n        {\n            _7606 = 1.0 - _7499.x;\n        }\n        if (_7596 > 0.5)\n        {\n            _7619 = _7499.y;\n        }\n        else\n        {\n            _7619 = 1.0 - _7499.y;\n        }\n        if (_7600 > 0.5)\n        {\n            _7633 = _7499.z;\n        }\n        else\n        {\n            _7633 = 1.0 - _7499.z;\n        }\n        float _7643 = (_7606 * _7619) * _7633;\n        if (!(_7643 > 0.0))\n        {\n            continue;\n        }\n        vec3 _7656 = min(_7495 + vec3(_7592, _7596, _7600), _7486);\n        int _7676 = int(((_7419.x + _7656.x) + (_7414.x * (_7656.y + (_7414.y * _7656.z)))) + 0.5);\n        vec2 _7690 = vec2(float(_7676 % _7516) * 10.0, 1024.0 + (float(_7676 / _7516) * 11.0));\n        vec2 param_4 = _7690 + vec2(9.5, 10.5);\n        vec4 _7698 = fa_gi_fetch(param_4);\n        bool _7701 = _7698.y < 0.5;\n        bool _7710;\n        if (!_7701)\n        {\n            _7710 = _7698.x > _7424.y;\n        }\n        else\n        {\n            _7710 = _7701;\n        }\n        if (_7710)\n        {\n            continue;\n        }\n        vec3 _7722 = _7511 - (_7449 + (_7656 * _7442));\n        float _7725 = length(_7722);\n        vec3 _7731 = _7722 / vec3(max(_7725, 9.9999997473787516355514526367188e-05));\n        float _7741 = max(9.9999997473787516355514526367188e-05, (dot(-_7731, n) + 1.0) * 0.5);\n        float w = _7643 * (_7741 * _7741);\n        vec3 param_5 = _7731;\n        vec2 param_6 = (_7690 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _7761 = fa_gi_fetch(param_6);\n        float _7768 = _7725 / max(_7419.z, 9.9999997473787516355514526367188e-05);\n        float _7771 = _7761.x;\n        if (_7768 > _7771)\n        {\n            float _7784 = max(_7761.y - (_7771 * _7771), 0.0);\n            float _7789 = _7768 - _7771;\n            float _7798 = _7784 / max(_7784 + (_7789 * _7789), 9.9999999600419720025001879548654e-13);\n            w *= ((_7798 * _7798) * _7798);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _7690 + vec2(0.5, 10.5);\n        vec2 param_8 = _7690 + vec2(1.5, 10.5);\n        vec2 param_9 = _7690 + vec2(2.5, 10.5);\n        vec2 param_10 = _7690 + vec2(3.5, 10.5);\n        vec2 param_11 = _7690 + vec2(4.5, 10.5);\n        vec2 param_12 = _7690 + vec2(5.5, 10.5);\n        vec2 param_13 = _7690 + vec2(6.5, 10.5);\n        vec2 param_14 = _7690 + vec2(7.5, 10.5);\n        vec2 param_15 = _7690 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _7521)) + (fa_gi_fetch(param_9).xyz * _7525)) + (fa_gi_fetch(param_10).xyz * _7529)) + (fa_gi_fetch(param_11).xyz * _7536)) + (fa_gi_fetch(param_12).xyz * _7543)) + (fa_gi_fetch(param_13).xyz * _7552)) + (fa_gi_fetch(param_14).xyz * _7559)) + (fa_gi_fetch(param_15).xyz * _7572)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_7471 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _7925;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _7925 = _7424.x;\n    }\n    else\n    {\n        _7925 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_7419.w * _7925);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _7945 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7953;\n    if (_7945)\n    {\n        _7953 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7953 = _7945;\n    }\n    vec4 _7954;\n    if (_7953)\n    {\n        _7954 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7954 = fa_mesh_fs_params[0];\n    }\n    vec3 _7966 = normalize(_7954.xyz - fa_world_pos);\n    int _7971 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _7976 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _7976) && (k < 8); k++)\n    {\n        int param = _7971 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _7966;\n        vec3 _8001 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8006 = param_3 * left;\n        acc += (_8001 * _8006);\n        left -= _8006;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _9284 = 1.0 - fa_pv_cover;\n    float left = _9284;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_9284 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _9299 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _9299;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9340 = vec4(fa_world_pos, 1.0);\n        vec2 _9359 = vec2(dot(fa_mesh_fs_params[26], _9340), dot(fa_mesh_fs_params[27], _9340)) / vec2(max(dot(fa_mesh_fs_params[28], _9340), 9.9999997473787516355514526367188e-05));\n        float _9368;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9368 = (_9359.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9368 = 0.5 - (_9359.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9359.x * 0.5) + 0.5, _9368) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    return ambientColor;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5945;\n    if (fa_lm.z > 0.5)\n    {\n        _5945 = 0.0;\n    }\n    else\n    {\n        _5945 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _5958 = _5945 < 1.0;\n    bool _5964;\n    if (_5958)\n    {\n        int param = li;\n        _5964 = fa_light_baked(param);\n    }\n    else\n    {\n        _5964 = _5958;\n    }\n    return _5964 ? _5945 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _844 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _857 = (c - (ru * hx)) - p;\n        vec3 _863 = ru * (2.0 * hx);\n        float _869 = max(dot(_863, _863), 9.9999999392252902907785028219223e-09);\n        float _873 = dot(_857, _863);\n        float t = clamp((-_873) / _869, 0.0, 1.0);\n        if (_844)\n        {\n            float _888 = dot(r, _863);\n            float _894 = _869 - (_888 * _888);\n            if (abs(_894) > (9.9999997473787516355514526367188e-06 * _869))\n            {\n                t = clamp(((dot(r, _857) * _888) - _873) / _894, 0.0, 1.0);\n            }\n        }\n        return (p + _857) + (_863 * t);\n    }\n    vec3 q = p;\n    float _926 = dot(r, axis);\n    bool _934;\n    if (_844)\n    {\n        _934 = abs(_926) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _934 = _844;\n    }\n    if (_934)\n    {\n        float _944 = dot(c - p, axis) / _926;\n        if (_944 > 0.0)\n        {\n            q = p + (r * _944);\n        }\n    }\n    vec3 _957 = q - c;\n    vec2 xy = vec2(dot(_957, ru), dot(_957, uu));\n    if (shape > 0.5)\n    {\n        float _972 = length(xy);\n        if (_972 > hx)\n        {\n            xy *= (hx / _972);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _764 = dot(d, right);\n    float _768 = dot(d, up);\n    float _779;\n    if (((_764 * _764) + (_768 * _768)) > 1.0000000133514319600180897396058e-10)\n    {\n        _779 = atan(_768, _764) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _779 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_779 - floor(_779)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _540 = abs(d);\n    float _542 = _540.x;\n    float _544 = _540.y;\n    bool _545 = _542 >= _544;\n    bool _553;\n    if (_545)\n    {\n        _553 = _542 >= _540.z;\n    }\n    else\n    {\n        _553 = _545;\n    }\n    int _554;\n    if (_553)\n    {\n        _554 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _568;\n        if (_544 >= _540.z)\n        {\n            _568 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _568 = (d.z > 0.0) ? 4 : 5;\n        }\n        _554 = _568;\n    }\n    return _554;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1010 = fa_light_base(param);\n    bool _1014 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1010;\n    vec4 _1018 = fa_light_texel(param_1);\n    int param_2 = _1010 + 1;\n    vec4 _1023 = fa_light_texel(param_2);\n    float _1026 = _1023.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1037 = _1014 && (_1026 > 2.5);\n    fa_light_is_area = _1037;\n    bool _1039 = _1026 < 0.5;\n    vec3 l;\n    if (_1039)\n    {\n        l = normalize(_1018.xyz);\n        if (_1014)\n        {\n            int param_3 = _1010 + 6;\n            vec4 _1053 = fa_light_texel(param_3);\n            if (_1053.z > 0.5)\n            {\n                int param_4 = _1010 + 4;\n                vec4 _1063 = fa_light_texel(param_4);\n                int param_5 = _1010 + 5;\n                vec4 _1068 = fa_light_texel(param_5);\n                vec2 param_6 = _1053.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1063.xyz) * _1063.w, (-dot(world_pos, _1068.xyz)) * _1068.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1098 = _1018.xyz;\n        vec3 _1100 = _1098 - world_pos;\n        vec3 to_light = _1100;\n        float _1103 = length(_1100);\n        float reach = _1103;\n        bool front = true;\n        if (_1037)\n        {\n            int param_8 = _1010 + 7;\n            reach = max(_1103 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1010 + 4;\n            vec4 _1127 = fa_light_texel(param_9);\n            int param_10 = _1010 + 5;\n            vec4 _1132 = fa_light_texel(param_10);\n            int param_11 = _1010 + 6;\n            vec4 _1137 = fa_light_texel(param_11);\n            float _1138 = _1137.w;\n            int param_12 = _1010 + 2;\n            vec3 _1145 = normalize(fa_light_texel(param_12).xyz);\n            bool _1147 = _1138 > 1.5;\n            bool _1155;\n            if (!_1147)\n            {\n                _1155 = dot(_1145, to_light) < 0.0;\n            }\n            else\n            {\n                _1155 = _1147;\n            }\n            front = _1155;\n            vec3 r = vec3(0.0);\n            bool _1161 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1172;\n            if (_1161)\n            {\n                _1172 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1172 = _1161;\n            }\n            vec4 _1173;\n            if (_1172)\n            {\n                _1173 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1173 = fa_mesh_fs_params[0];\n            }\n            vec3 _1186 = _1173.xyz - world_pos;\n            bool _1190 = dot(n, n) > 0.5;\n            bool _1198;\n            if (_1190)\n            {\n                _1198 = dot(_1186, _1186) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1198 = _1190;\n            }\n            if (_1198)\n            {\n                r = reflect(-normalize(_1186), normalize(n));\n            }\n            vec3 param_13 = _1098;\n            vec3 param_14 = _1145;\n            vec3 param_15 = _1127.xyz;\n            vec3 param_16 = _1132.xyz;\n            float param_17 = _1127.w;\n            float param_18 = _1132.w;\n            float param_19 = _1138;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1234 = length(to_light);\n        dist = _1234;\n        l = to_light / vec3(max(_1234, 9.9999997473787516355514526367188e-05));\n        float _1248 = reach / max(_1018.w, 0.001000000047497451305389404296875);\n        float _1254 = clamp(1.0 - (_1248 * _1248), 0.0, 1.0);\n        float _1256;\n        if (front)\n        {\n            _1256 = _1254 * _1254;\n        }\n        else\n        {\n            _1256 = 0.0;\n        }\n        atten = _1256;\n        bool _1267 = _1026 < 2.5;\n        if ((_1026 > 1.5) && _1267)\n        {\n            int param_22 = _1010 + 2;\n            vec4 _1275 = fa_light_texel(param_22);\n            float _1285 = _1275.w;\n            int param_23 = _1010 + 3;\n            vec4 _1290 = fa_light_texel(param_23);\n            float _1291 = _1290.x;\n            float cos_inner = _1291;\n            if (_1291 > 1.5)\n            {\n                cos_inner = mix(_1285, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1285, cos_inner, dot(-l, normalize(_1275.xyz)));\n        }\n        if (_1014 && (_1026 < 1.5))\n        {\n            int param_24 = _1010 + 6;\n            vec4 _1315 = fa_light_texel(param_24);\n            if (_1315.z > 0.5)\n            {\n                vec3 _1323 = -to_light;\n                int param_25 = _1010 + 4;\n                int param_26 = _1010 + 5;\n                vec3 _1337 = fa_light_texel(param_25).xyz;\n                vec3 _1341 = fa_light_texel(param_26).xyz;\n                vec3 _1350 = vec3(dot(_1323, _1337), dot(_1323, _1341), dot(_1323, cross(_1337, _1341)));\n                vec3 param_27 = _1350;\n                int _1354 = fa_cube_face(param_27);\n                int param_28 = _1354;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1381 = vec2(dot(_1350, cross(param_29, param_30)), dot(_1350, param_30)) / vec2(max(dot(_1350, param_29), 9.9999997473787516355514526367188e-05));\n                int _1385 = _1354 / 3;\n                vec2 param_31 = _1315.xy + (vec2(float(_1354 - (_1385 * 3)), float(_1385)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1381.x), 0.5 - (0.5 * _1381.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1010 + 7;\n            vec4 _1415 = fa_light_texel(param_33);\n            if (_1415.z > 0.5)\n            {\n                int param_34 = _1010 + 2;\n                int param_35 = _1010 + 4;\n                int param_36 = _1010 + 5;\n                vec2 param_37 = _1415.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1014 && _1267)\n            {\n                int param_42 = _1010 + 6;\n                vec4 _1462 = fa_light_texel(param_42);\n                int param_43 = _1010 + 7;\n                vec4 _1467 = fa_light_texel(param_43);\n                bool _1470 = _1462.z > 0.5;\n                bool _1477;\n                if (!_1470)\n                {\n                    _1477 = _1467.z > 0.5;\n                }\n                else\n                {\n                    _1477 = _1470;\n                }\n                if (_1477)\n                {\n                    int param_44 = _1010 + 2;\n                    vec4 _1484 = fa_light_texel(param_44);\n                    vec3 _1488 = normalize(_1484.xyz);\n                    int param_45 = _1010 + 4;\n                    vec4 _1493 = fa_light_texel(param_45);\n                    int param_46 = _1010 + 5;\n                    vec4 _1498 = fa_light_texel(param_46);\n                    if (_1470)\n                    {\n                        vec3 _1506 = -to_light;\n                        float _1513 = _1484.w;\n                        float _1529 = 0.5 / max(dot(_1506, _1488) * (sqrt(max(1.0 - (_1513 * _1513), 0.0)) / max(_1513, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1462.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1506, _1493.xyz) * _1529), 0.5 - (dot(_1506, _1498.xyz) * _1529));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1467.z > 0.5)\n                    {\n                        vec2 param_49 = _1467.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1488;\n                        vec3 param_52 = _1493.xyz;\n                        vec3 param_53 = _1498.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10309 = _1023.xyz * atten;\n    if (_1014)\n    {\n        _10309 *= fa_light_tint;\n    }\n    int _1597;\n    if (_1039)\n    {\n        _1597 = 0;\n    }\n    else\n    {\n        _1597 = ((_1026 > 1.5) && (_1026 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10309, atten, 1.0, dist, _1597);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4958 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4961 = _4958.w > 0.5;\n    bool _4971;\n    if (_4961)\n    {\n        _4971 = abs(d - _4958.x) <= tol;\n    }\n    else\n    {\n        _4971 = _4961;\n    }\n    if (_4971)\n    {\n        best = min(best, mod(floor(_4958.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3188 = int(face.y + 0.5);\n    int _3199 = 32 >> _3188;\n    int _3202 = 32 >> ((want < _3188) ? _3188 : want);\n    int n = _3202;\n    vec2 _3214 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3226 = ivec2(clamp(floor(_3214 * float(_3202)), vec2(0.0), vec2(float(_3202 - 1))));\n    ivec2 page = _3226;\n    int _3244 = (((((_3199 * _3199) - (_3202 * _3202)) * 4) / 3) + (_3226.y * _3202)) + _3226.x;\n    int param = int(face.x + 0.5) + (_3244 >> 2);\n    vec4 _3254 = fa_light_texel(param);\n    int _3257 = _3244 & 3;\n    float _3261;\n    if (_3257 == 0)\n    {\n        _3261 = _3254.x;\n    }\n    else\n    {\n        float _3269;\n        if (_3257 == 1)\n        {\n            _3269 = _3254.y;\n        }\n        else\n        {\n            float _3277;\n            if (_3257 == 2)\n            {\n                _3277 = _3254.z;\n            }\n            else\n            {\n                _3277 = _3254.w;\n            }\n            _3269 = _3277;\n        }\n        _3261 = _3269;\n    }\n    if (_3261 < 0.5)\n    {\n        return -1;\n    }\n    int _3296 = int(_3261 + 0.5);\n    int _3300 = (_3296 >> 14) & 15;\n    int _3302 = 32 >> _3300;\n    n = _3302;\n    float _3305 = float(_3302);\n    page = ivec2(clamp(floor(_3214 * _3305), vec2(0.0), vec2(float(_3302 - 1))));\n    int _3317 = (_3296 & 16383) - 1;\n    int _3322 = int(fa_shadows[44].w + 0.5);\n    float _3333 = ((2.0 * face.z) * q.z) / (_3305 * 128.0);\n    float _3338;\n    if (biases.y > 0.0)\n    {\n        _3338 = biases.y;\n    }\n    else\n    {\n        _3338 = 1.5 * _3333;\n    }\n    vec3 _3352 = q + (dq * _3338);\n    float _3360 = _3352.z;\n    int _3380 = _3317 / _3322;\n    vec2 _3390 = vec2(float(_3317 - (_3380 * _3322)), float(_3380)) * 136.0;\n    uv = ((_3390 + vec2(4.0)) + clamp(((((_3352.xy / vec2((2.0 * face.z) * max(_3360, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3390 + vec2(0.5)) / fa_shadows[46].xy, (_3390 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3420;\n    if (biases.x > 0.0)\n    {\n        _3420 = biases.x;\n    }\n    else\n    {\n        _3420 = 1.5 * _3333;\n    }\n    z = vec4(_3360 - (_3420 * (1.0 + (0.5 * biases.z))), _3333, (_3333 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3296 >> 18);\n    return _3300;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2400 = fa_shadow_depth(param, param_1);\n    float _2404;\n    if (conv.x < 0.5)\n    {\n        _2404 = _2400;\n    }\n    else\n    {\n        _2404 = (conv.y * conv.z) / (conv.z - (_2400 * (conv.z - conv.y)));\n    }\n    return _2404;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2302;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2302 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2302 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2302, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2450 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2456 = vec2(cos(_2450), sin(_2450));\n    vec2 dir = _2456;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2465;\n        if (k < 0.0)\n        {\n            _2465 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2465 = k;\n        }\n        float _2488 = clamp((_2465 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2506 = sqrt((float(i) + 0.5) * 0.0625) * _2488;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2506));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2520 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2520 < (zr - (_2506 * plane)))\n            {\n                sum += _2520;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2548 = sum / cnt;\n        float _2558;\n        if (k < 0.0)\n        {\n            _2558 = (-k) / max(_2548, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2558 = k;\n        }\n        fa_shadow_want = ((max(zr - _2548, 0.0) * unit) * _2558) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2456;\n    }\n    float lit = 0.0;\n    int _2592 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2592; i_1++)\n    {\n        float _2611 = sqrt((float(i_1) + 0.5) / float(_2592)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2611));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2611 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2592);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3454 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3461;\n    if (!_3454)\n    {\n        _3461 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3461 = _3454;\n    }\n    if (_3461)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3474 = fa_light_texel(param);\n    float _3475 = _3474.x;\n    if (_3475 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3484 = int(_3475 + 0.5);\n    int param_1 = _3484;\n    vec4 _3488 = fa_light_texel(param_1);\n    int param_2 = _3484 + 1;\n    vec4 _3493 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3496 = _3488.y;\n    if (_3496 > 0.0)\n    {\n        float _3513 = 1.0 - smoothstep(0.75 * _3496, _3496, length(world - fa_shadows[27].xyz));\n        fade = _3513;\n        if (_3513 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3521 = _3488.x;\n    bool _3522 = _3521 > 2.5;\n    int face = 0;\n    bool _3526 = _3521 > 3.5;\n    bool _3538;\n    if (!_3526)\n    {\n        bool _3531 = !_3522;\n        bool _3537;\n        if (_3531)\n        {\n            _3537 = _3521 > 1.5;\n        }\n        else\n        {\n            _3537 = _3531;\n        }\n        _3538 = _3537;\n    }\n    else\n    {\n        _3538 = _3526;\n    }\n    if (_3538)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3552 = clamp(dot(n, l), 0.0, 1.0);\n    float _3558 = sqrt(1.0 - (_3552 * _3552));\n    int _3563 = int(_3488.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3522)\n    {\n        int param_4 = _3484 + 2;\n        vec4 _3582 = fa_light_texel(param_4);\n        int param_5 = (_3484 + 3) + face;\n        vec4 _3589 = fa_light_texel(param_5);\n        if (_3589.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3600 = world - lpos;\n        vec3 axis;\n        if (_3526)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3600;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3558;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3484 + 4;\n            vec3 _3630 = fa_light_texel(param_12).xyz;\n            int param_13 = _3484 + 5;\n            vec3 _3636 = fa_light_texel(param_13).xyz;\n            int param_14 = _3484 + 6;\n            vec3 _3642 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3600, _3630), dot(_3600, _3636), dot(_3600, _3642));\n            vec3 _3662 = vec3(dot(n, _3630), dot(n, _3636), dot(n, _3642));\n            axis = _3662;\n            dq = _3662 * _3558;\n        }\n        planes = _3582.xy;\n        bool _3672 = q.z < _3582.x;\n        bool _3681;\n        if (!_3672)\n        {\n            _3681 = q.z > planes.y;\n        }\n        else\n        {\n            _3681 = _3672;\n        }\n        bool _3694;\n        if (!_3681)\n        {\n            _3694 = abs(q.x) > (_3582.w * q.z);\n        }\n        else\n        {\n            _3694 = _3681;\n        }\n        bool _3707;\n        if (!_3694)\n        {\n            _3707 = abs(q.y) > (_3582.w * q.z);\n        }\n        else\n        {\n            _3707 = _3694;\n        }\n        if (_3707)\n        {\n            return 1.0;\n        }\n        float _3714 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3493.xy, min(sqrt(1.0 - (_3714 * _3714)) / max(abs(dot(n, _3600)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3589.xy, _3582.w, 0.0);\n        int _3787 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3582.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3493.z)), int(_3589.z + 0.5), 5);\n        own = _3787;\n        bool _3792 = (_3563 == 2) && (_3787 < 5);\n        wide = _3792;\n        tries = _3792 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3801 = (_3484 + 2) + (face * 6);\n        int param_15 = _3801;\n        int param_16 = _3801 + 1;\n        int param_17 = _3801 + 3;\n        vec4 _3815 = fa_light_texel(param_17);\n        int param_18 = _3801 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3801 + 5;\n        vec4 _3824 = fa_light_texel(param_19);\n        float _3836 = _3824.x * max(dot(_3815, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3853 = clamp(dot(n, _3815.xyz), -1.0, 1.0);\n        float _3872 = min(sqrt(1.0 - (_3853 * _3853)) / max(abs(dot(n, world - lpos)) / max(dot(_3815, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3875 = _3493.y;\n        float _3877;\n        if (_3875 > 0.0)\n        {\n            _3877 = _3875;\n        }\n        else\n        {\n            _3877 = 1.5 * _3836;\n        }\n        vec4 _3897 = vec4(world + (n * (_3877 * _3558)), 1.0);\n        float _3901 = dot(_3815, _3897);\n        if (_3901 < _3824.y)\n        {\n            return 1.0;\n        }\n        vec2 _3918 = vec2(dot(fa_light_texel(param_15), _3897), dot(fa_light_texel(param_16), _3897)) / vec2(_3901);\n        uv = _3918;\n        bool _3923 = _3918.x < rect.x;\n        bool _3932;\n        if (!_3923)\n        {\n            _3932 = uv.x > rect.z;\n        }\n        else\n        {\n            _3932 = _3923;\n        }\n        bool _3941;\n        if (!_3932)\n        {\n            _3941 = uv.y < rect.y;\n        }\n        else\n        {\n            _3941 = _3932;\n        }\n        bool _3950;\n        if (!_3941)\n        {\n            _3950 = uv.y > rect.w;\n        }\n        else\n        {\n            _3950 = _3941;\n        }\n        if (_3950)\n        {\n            return 1.0;\n        }\n        float _3956 = _3493.x;\n        float _3958;\n        if (_3956 > 0.0)\n        {\n            _3958 = _3956;\n        }\n        else\n        {\n            _3958 = 1.5 * _3836;\n        }\n        z = vec4(_3901 - (_3958 * (1.0 + (0.5 * _3872))), _3836, (_3836 * min(_3872, 3.0)) * 0.5, 0.0);\n        planes = _3824.yz;\n    }\n    float s = -1.0;\n    int _3998;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4030;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3522)\n        {\n            if (wide)\n            {\n                _3998 = min((own + 2), 5);\n            }\n            else\n            {\n                _3998 = own;\n            }\n            int param_20 = _3998;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4019 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4019;\n            if (_4019 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4030 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4030 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3563;\n        float param_37 = _3488.w;\n        float param_38 = _4030;\n        float _4073 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4073 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4073;\n        if (_3522)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4093;\n    if (s < 0.0)\n    {\n        _4093 = 1.0;\n    }\n    else\n    {\n        _4093 = mix(1.0, s, fade);\n    }\n    return _4093;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4991 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4997;\n    if (_4991)\n    {\n        _4997 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4997 = _4991;\n    }\n    bool _5003;\n    if (_4997)\n    {\n        _5003 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5003 = _4997;\n    }\n    if (_5003)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5015 = fa_light_texel(param);\n        float _5016 = _5015.z;\n        if (_5016 > 0.5)\n        {\n            traced = true;\n            float _5029 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5035 = ((0.00200000009499490261077880859375 * _5029) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5041 = vec4(world, 1.0);\n            float _5046 = dot(fa_mesh_fs_params[28], _5041);\n            if (_5046 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5063 = vec2(dot(fa_mesh_fs_params[26], _5041), dot(fa_mesh_fs_params[27], _5041)) / vec2(_5046);\n                float _5068 = (_5063.x * 0.5) + 0.5;\n                float _5072;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5072 = (_5063.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5072 = 0.5 - (_5063.y * 0.5);\n                }\n                bool _5088 = _5068 >= 0.0;\n                bool _5094;\n                if (_5088)\n                {\n                    _5094 = _5068 < 1.0;\n                }\n                else\n                {\n                    _5094 = _5088;\n                }\n                bool _5100;\n                if (_5094)\n                {\n                    _5100 = _5072 >= 0.0;\n                }\n                else\n                {\n                    _5100 = _5094;\n                }\n                bool _5106;\n                if (_5100)\n                {\n                    _5106 = _5072 < 1.0;\n                }\n                else\n                {\n                    _5106 = _5100;\n                }\n                if (_5106)\n                {\n                    ivec2 _5113 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5124 = clamp(ivec2(vec2(_5068, _5072) * fa_mesh_fs_params[24].zw), ivec2(0), _5113 - ivec2(1));\n                    float _5128;\n                    if (_5016 < 1.5)\n                    {\n                        _5128 = 1.0;\n                    }\n                    else\n                    {\n                        _5128 = (_5016 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5143 = texelFetch(fa_screen_tex_fa_shadow_smp, _5124, 0);\n                    bool _5146 = _5143.w > 0.5;\n                    bool _5156;\n                    if (_5146)\n                    {\n                        _5156 = abs(_5029 - _5143.x) <= _5035;\n                    }\n                    else\n                    {\n                        _5156 = _5146;\n                    }\n                    if (_5156)\n                    {\n                        best = mod(floor(_5143.z / _5128), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5124 + ivec2(-1);\n                        ivec2 param_2 = _5113;\n                        float param_3 = _5029;\n                        float param_4 = _5035;\n                        float param_5 = _5128;\n                        float param_6 = best;\n                        float _5181 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5181;\n                        ivec2 param_7 = _5124 + ivec2(0, -1);\n                        ivec2 param_8 = _5113;\n                        float param_9 = _5029;\n                        float param_10 = _5035;\n                        float param_11 = _5128;\n                        float param_12 = _5181;\n                        float _5196 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5196;\n                        ivec2 param_13 = _5124 + ivec2(1, -1);\n                        ivec2 param_14 = _5113;\n                        float param_15 = _5029;\n                        float param_16 = _5035;\n                        float param_17 = _5128;\n                        float param_18 = _5196;\n                        float _5211 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5211;\n                        ivec2 param_19 = _5124 + ivec2(-1, 0);\n                        ivec2 param_20 = _5113;\n                        float param_21 = _5029;\n                        float param_22 = _5035;\n                        float param_23 = _5128;\n                        float param_24 = _5211;\n                        float _5226 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5226;\n                        ivec2 param_25 = _5124 + ivec2(1, 0);\n                        ivec2 param_26 = _5113;\n                        float param_27 = _5029;\n                        float param_28 = _5035;\n                        float param_29 = _5128;\n                        float param_30 = _5226;\n                        float _5241 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5241;\n                        ivec2 param_31 = _5124 + ivec2(-1, 1);\n                        ivec2 param_32 = _5113;\n                        float param_33 = _5029;\n                        float param_34 = _5035;\n                        float param_35 = _5128;\n                        float param_36 = _5241;\n                        float _5256 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5256;\n                        ivec2 param_37 = _5124 + ivec2(0, 1);\n                        ivec2 param_38 = _5113;\n                        float param_39 = _5029;\n                        float param_40 = _5035;\n                        float param_41 = _5128;\n                        float param_42 = _5256;\n                        float _5271 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5271;\n                        ivec2 param_43 = _5124 + ivec2(1);\n                        ivec2 param_44 = _5113;\n                        float param_45 = _5029;\n                        float param_46 = _5035;\n                        float param_47 = _5128;\n                        float param_48 = _5271;\n                        float _5286 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5286;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5289 = !traced;\n    bool _5296;\n    if (!_5289)\n    {\n        _5296 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5296 = _5289;\n    }\n    if (_5296)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5309 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5309;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2341;\n    if (i == 0)\n    {\n        _2341 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2359;\n        if (i == 1)\n        {\n            _2359 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2367;\n            if (i == 2)\n            {\n                _2367 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2367 = fa_shadows[24].w;\n            }\n            _2359 = _2367;\n        }\n        _2341 = _2359;\n    }\n    return _2341;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2657 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2662 = clamp(dot(n, l), 0.0, 1.0);\n    float _2668 = sqrt(1.0 - (_2662 * _2662));\n    float _2676 = min(_2668 / max(_2662, 0.20000000298023223876953125), 4.0);\n    float _2681;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2681 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2681 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2706 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2681 * _2668)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2706.xy;\n    z = vec4(0.0);\n    float _2714 = _2706.x;\n    bool _2717 = _2714 < rect.x;\n    bool _2726;\n    if (!_2717)\n    {\n        _2726 = _2714 > rect.z;\n    }\n    else\n    {\n        _2726 = _2717;\n    }\n    bool _2735;\n    if (!_2726)\n    {\n        _2735 = _2706.y < rect.y;\n    }\n    else\n    {\n        _2735 = _2726;\n    }\n    bool _2744;\n    if (!_2735)\n    {\n        _2744 = _2706.y > rect.w;\n    }\n    else\n    {\n        _2744 = _2735;\n    }\n    bool _2751;\n    if (!_2744)\n    {\n        _2751 = _2706.z > 1.0;\n    }\n    else\n    {\n        _2751 = _2744;\n    }\n    if (_2751)\n    {\n        return false;\n    }\n    float _2760;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2760 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2760 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2706.z - ((_2760 * (1.0 + (0.5 * _2676))) / _2657), fa_shadows[ci * 1 + 20].x, _2657, ((fa_shadows[ci * 1 + 20].x * min(_2676, 3.0)) * 0.5) / _2657);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2810 = fa_vsm_texel(param);\n    int _2813 = entry & 3;\n    float _2816;\n    if (_2813 == 0)\n    {\n        _2816 = _2810.x;\n    }\n    else\n    {\n        float _2824;\n        if (_2813 == 1)\n        {\n            _2824 = _2810.y;\n        }\n        else\n        {\n            float _2832;\n            if (_2813 == 2)\n            {\n                _2832 = _2810.z;\n            }\n            else\n            {\n                _2832 = _2810.w;\n            }\n            _2824 = _2832;\n        }\n        _2816 = _2824;\n    }\n    return _2816;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2859 = 0.125 * exp2(float(level));\n    float _2865 = exp2(float(got - level));\n    float _2888 = _2859 * _2865;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2859)) + vec2(0.5))) / vec2(_2865)) * _2888), _2888, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2907 = 0.125 * exp2(float(level));\n    vec2 _2916 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2907));\n    float _2918 = _2916.x;\n    bool _2919 = _2918 < 0.0;\n    bool _2926;\n    if (!_2919)\n    {\n        _2926 = _2916.y < 0.0;\n    }\n    else\n    {\n        _2926 = _2919;\n    }\n    bool _2933;\n    if (!_2926)\n    {\n        _2933 = _2918 >= 64.0;\n    }\n    else\n    {\n        _2933 = _2926;\n    }\n    bool _2940;\n    if (!_2933)\n    {\n        _2940 = _2916.y >= 64.0;\n    }\n    else\n    {\n        _2940 = _2933;\n    }\n    if (_2940)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2956 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2916)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2956.y * 64) + _2956.x;\n    float _2968 = fa_vsm_entry(param, param_1);\n    if (_2968 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2980 = (int(_2968 + 0.5) >> 14) & 15;\n    if (_2980 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2980;\n        vec2 param_4 = _2916;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2968);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2916 * _2907), _2907, _2968);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3017 = int(found.w + 0.5);\n    int _3025 = (_3017 & 16383) - 1;\n    int _3031 = int(fa_shadows[44].w + 0.5);\n    float _3035 = found.z * 0.0078125;\n    float _3040;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3040 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3040 = found.z * 0.01171875;\n    }\n    float _3053 = _3040 * b.z;\n    int _3079 = _3025 / _3031;\n    vec2 _3090 = vec2(float(_3025 - (_3079 * _3031)), float(_3079)) * 136.0;\n    uv = ((_3090 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3053)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3090 + vec2(0.5)) / fa_shadows[46].xy, (_3090 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3124 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3129;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3129 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3129 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3053)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3129 * (1.0 + (0.5 * b.w))) / _3124), _3035, _3124, ((_3035 * min(b.w, 3.0)) * 0.5) / _3124);\n    fa_vsm_fresh = float(_3017 >> 18);\n    return (_3017 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4113 = int(fa_shadows[25].x + 0.5);\n    if (_4113 < 1)\n    {\n        return 1.0;\n    }\n    bool _4122 = fa_shadows[29].y > 0.5;\n    float _4132 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4135;\n    if (_4122)\n    {\n        _4135 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4113 - 1;\n        _4135 = fa_shadow_split_at(param);\n    }\n    if (_4132 > _4135)\n    {\n        return 1.0;\n    }\n    int _4157 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4122)\n    {\n        int _4174 = int(fa_shadows[45].w + 0.5);\n        float _4189 = log2(max(((fa_shadows[45].x * _4132) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4194 = clamp(int(floor(_4189)), 0, _4174);\n        own = _4194;\n        if (((fa_shadows[25].y > 0.0) && (_4189 > 0.0)) && (_4194 < _4174))\n        {\n            t = clamp((fract(_4189) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4219 = (_4157 == 2) && (own < _4174);\n        wide = _4219;\n        int _4221;\n        if (_4219)\n        {\n            _4221 = min((own + 2), _4174);\n        }\n        else\n        {\n            _4221 = own;\n        }\n        m = _4221;\n        end = _4174 + 1;\n        tries = _4174 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4237 = _4113 > 1;\n        bool _4244;\n        if (_4237)\n        {\n            _4244 = _4132 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4244 = _4237;\n        }\n        if (_4244)\n        {\n            m = 1;\n        }\n        bool _4248 = _4113 > 2;\n        bool _4255;\n        if (_4248)\n        {\n            _4255 = _4132 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4255 = _4248;\n        }\n        if (_4255)\n        {\n            m = 2;\n        }\n        bool _4259 = _4113 > 3;\n        bool _4266;\n        if (_4259)\n        {\n            _4266 = _4132 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4266 = _4259;\n        }\n        if (_4266)\n        {\n            m = 3;\n        }\n        int _4270 = min(_4113, 4);\n        end = _4270;\n        tries = _4270;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4122)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4306 = clamp(dot(n, l), 0.0, 1.0);\n        float _4312 = sqrt(1.0 - (_4306 * _4306));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4312, min(_4312 / max(_4306, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4405;\n    int _4476;\n    float _4504;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4122)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4359 = fa_vsm_page_at(param_1, param_2);\n            float _4361 = _4359.w;\n            bool _4362 = _4361 >= 0.0;\n            has = _4362;\n            none = (_4361 > (-1.5)) && (!_4362);\n            if (_4362)\n            {\n                vec4 param_3 = _4359;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4382 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4382;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4398 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4398;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4405 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4405 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4157;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4405;\n            float _4447 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4447;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4476 = end;\n            }\n            else\n            {\n                _4476 = m + 1;\n            }\n            m = _4476;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4122)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4504 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4504 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4523 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4504, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4132 - (fa_shadow_split_at(param_29) - _4523)) / _4523, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4122)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4122)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4572 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4132 - (fa_shadows[24].x - _4572)) / _4572, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4593;\n        if ((found + 1) < _4113)\n        {\n            _4593 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4593 = 1.0;\n        }\n        s = mix(s, _4593, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4765 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4771;\n    if (_4765)\n    {\n        _4771 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4771 = _4765;\n    }\n    if (_4771)\n    {\n        float _4785 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4793 = vec4(fa_world_pos, 1.0);\n        float _4799 = dot(fa_mesh_fs_params[28], _4793);\n        if (_4799 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4818 = vec2(dot(fa_mesh_fs_params[26], _4793), dot(fa_mesh_fs_params[27], _4793)) / vec2(_4799);\n            float _4823 = (_4818.x * 0.5) + 0.5;\n            float _4827;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4827 = (_4818.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4827 = 0.5 - (_4818.y * 0.5);\n            }\n            bool _4843 = _4823 >= 0.0;\n            bool _4849;\n            if (_4843)\n            {\n                _4849 = _4823 < 1.0;\n            }\n            else\n            {\n                _4849 = _4843;\n            }\n            bool _4855;\n            if (_4849)\n            {\n                _4855 = _4827 >= 0.0;\n            }\n            else\n            {\n                _4855 = _4849;\n            }\n            bool _4861;\n            if (_4855)\n            {\n                _4861 = _4827 < 1.0;\n            }\n            else\n            {\n                _4861 = _4855;\n            }\n            if (_4861)\n            {\n                vec4 _4886 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4823, _4827) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4889 = _4886.w > 0.5;\n                bool _4905;\n                if (_4889)\n                {\n                    _4905 = abs(_4785 - _4886.x) <= (((0.00200000009499490261077880859375 * _4785) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4905 = _4889;\n                }\n                if (_4905)\n                {\n                    rt_hit = true;\n                    rt_vis = _4886.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4912 = !rt_hit;\n    bool _4919;\n    if (!_4912)\n    {\n        _4919 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4919 = _4912;\n    }\n    if (_4919)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4928 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4928;\n    }\n    if (rt_hit)\n    {\n        float _4935;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4935 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4935 = rt_vis;\n        }\n        return _4935;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5671 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5678;\n    if (!_5671)\n    {\n        _5678 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5678 = _5671;\n    }\n    if (_5678)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5691 = fa_light_texel(param);\n    float _5692 = _5691.y;\n    float len = _5692;\n    if (_5692 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5702 = fa_mesh_fs_params[65].x > 0.0;\n    bool _5710;\n    if (_5702)\n    {\n        _5710 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _5710 = _5702;\n    }\n    vec4 _5711;\n    if (_5710)\n    {\n        _5711 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _5711 = fa_mesh_fs_params[0];\n    }\n    float _5722 = length(world - _5711.xyz);\n    float _5731 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5722);\n    if (_5731 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5737 = len;\n    float _5740 = min(_5737, 0.89999997615814208984375 * dist);\n    len = _5740;\n    float _5746 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5722);\n    float _5751 = _5746 + (0.5 * _5740);\n    vec3 _5757 = world + (gn * _5746);\n    float _5759 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5820;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5774 = (float(k) + _5759) * 0.083333335816860198974609375;\n        vec3 _5782 = _5757 + (l * (_5774 * len));\n        vec4 _5788 = vec4(_5782, 1.0);\n        float _5793 = dot(fa_mesh_fs_params[28], _5788);\n        if (_5793 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5811 = vec2(dot(fa_mesh_fs_params[26], _5788), dot(fa_mesh_fs_params[27], _5788)) / vec2(_5793);\n        float _5815 = _5811.x * 0.5;\n        float _5816 = _5815 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5820 = (_5811.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5820 = 0.5 - (_5811.y * 0.5);\n        }\n        bool _5836 = _5816 < 0.0;\n        bool _5843;\n        if (!_5836)\n        {\n            _5843 = _5816 >= 1.0;\n        }\n        else\n        {\n            _5843 = _5836;\n        }\n        bool _5850;\n        if (!_5843)\n        {\n            _5850 = _5820 < 0.0;\n        }\n        else\n        {\n            _5850 = _5843;\n        }\n        bool _5857;\n        if (!_5850)\n        {\n            _5857 = _5820 >= 1.0;\n        }\n        else\n        {\n            _5857 = _5850;\n        }\n        if (_5857)\n        {\n            break;\n        }\n        vec4 _5881 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5816, _5820) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5881.w < 0.5)\n        {\n            continue;\n        }\n        float _5899 = (dot(fa_mesh_fs_params[29].xyz, _5782) + fa_mesh_fs_params[29].w) - _5881.x;\n        if ((_5899 > _5746) && (_5899 < _5751))\n        {\n            occ = max(occ, (1.0 - (_5774 * _5774)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5816, 0.5 - _5815), min(_5820, 1.0 - _5820))));\n        }\n    }\n    return 1.0 - (occ * _5731);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6031 = fa_baked_keep(param);\n    if (_6031 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6057 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10335 = _6057.color;\n    float _10336 = _6057.attenuation;\n    float _10337 = _6057.shadow;\n    bool _6061 = shadow_always || fa_light_is_area;\n    bool _6068;\n    if (!_6061)\n    {\n        _6068 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6068 = _6061;\n    }\n    bool _6077;\n    if (!_6068)\n    {\n        _6077 = dot(seen, _6057.direction) > 0.0;\n    }\n    else\n    {\n        _6077 = _6068;\n    }\n    bool _6086;\n    if (!_6077)\n    {\n        _6086 = dot(coat, _6057.direction) > 0.0;\n    }\n    else\n    {\n        _6086 = _6077;\n    }\n    bool _6093;\n    if (_6086)\n    {\n        _6093 = _6057.type == 0;\n    }\n    else\n    {\n        _6093 = _6086;\n    }\n    if (_6093 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6057.direction;\n        float _6104 = fa_shadow_factor(param_5, param_6);\n        _10337 = _6104;\n        _10335 *= _6104;\n    }\n    else\n    {\n        bool _6119;\n        if (_6086)\n        {\n            _6119 = _6057.type != 0;\n        }\n        else\n        {\n            _6119 = _6086;\n        }\n        bool _6125;\n        if (_6119)\n        {\n            _6125 = _10336 > 0.0;\n        }\n        else\n        {\n            _6125 = _6119;\n        }\n        if (_6125)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6057.direction;\n            float _6144 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10337 = _6144;\n            _10335 *= _6144;\n        }\n    }\n    bool _6158;\n    if (_6086)\n    {\n        _6158 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6158 = _6086;\n    }\n    bool _6164;\n    if (_6158)\n    {\n        _6164 = _10336 > 0.0;\n    }\n    else\n    {\n        _6164 = _6158;\n    }\n    if (_6164)\n    {\n        float _6171;\n        if (_6057.type == 0)\n        {\n            _6171 = 1000000000.0;\n        }\n        else\n        {\n            _6171 = _6057._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6057.direction;\n        float param_18 = _6171;\n        float _6189 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10337 *= _6189;\n        _10335 *= _6189;\n    }\n    float _6202 = _10336;\n    float _6203 = _6202 * _6031;\n    _10336 = _6203;\n    vec3 _6207 = _10335;\n    vec3 _6208 = _6207 * _6031;\n    _10335 = _6208;\n    return LightSample(_6057.direction, _6208, _6203, _10337, _6057._distance, _6057.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4637 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4640;\n            if (_4637 == 0)\n            {\n                _4640 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4648;\n                if (_4637 == 1)\n                {\n                    _4648 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4656;\n                    if (_4637 == 2)\n                    {\n                        _4656 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4664;\n                        if (_4637 == 3)\n                        {\n                            _4664 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4674 = bvec3(_4637 == 4);\n                            _4664 = vec3(_4674.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4674.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4674.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4656 = _4664;\n                    }\n                    _4648 = _4656;\n                }\n                _4640 = _4648;\n            }\n            paint = mix(_4640, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4696 = int(fa_shadows[25].x + 0.5);\n    float _4706 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4709 = _4696 > 0;\n    bool _4718;\n    if (_4709)\n    {\n        int param = _4696 - 1;\n        _4718 = _4706 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4718 = _4709;\n    }\n    if (_4718)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4722 = _4696 > 1;\n        bool _4729;\n        if (_4722)\n        {\n            _4729 = _4706 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4729 = _4722;\n        }\n        if (_4729)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4733 = _4696 > 2;\n        bool _4740;\n        if (_4733)\n        {\n            _4740 = _4706 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4740 = _4733;\n        }\n        if (_4740)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4744 = _4696 > 3;\n        bool _4751;\n        if (_4744)\n        {\n            _4751 = _4706 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4751 = _4744;\n        }\n        if (_4751)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _9232 = int(fa_pv_info.x + 0.5);\n    vec3 _9236;\n    if (_9232 == 0)\n    {\n        _9236 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _9243;\n        if (_9232 == 1)\n        {\n            _9243 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _9253 = bvec3(_9232 == 2);\n            _9243 = vec3(_9253.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _9253.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _9253.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _9236 = _9243;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _9236 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6286 = ivec2(frag) & ivec2(3);\n    int _6289 = _6286.x;\n    int _6292 = _6286.y;\n    int _6293 = _6292 & 1;\n    int _6306 = _6292 >> 1;\n    return (float((4 * ((2 * ((_6289 & 1) ^ _6293)) + _6293)) + ((2 * ((_6289 >> 1) ^ _6306)) + _6306)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6329 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6329)\n    {\n        vec3 param = c;\n        vec3 _6334 = fa_linear_to_srgb(param);\n        c = _6334;\n    }\n    float _6339 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6344;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _6354;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _6354 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _6354 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6354, 0.0);\n        _6344 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6344 = 0.5;\n    }\n    c = floor((c * _6339) + vec3(_6344)) / vec3(_6339);\n    if (_6329)\n    {\n        vec3 param_2 = c;\n        vec3 _6384 = fa_srgb_to_linear(param_2);\n        c = _6384;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _10038 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10038 = -_10038;\n    }\n    vec2 param = fa_uv;\n    vec2 _9486 = fa_retro_uv(param);\n    bool _9493 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9501;\n    if (_9493)\n    {\n        _9501 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9501 = _9493;\n    }\n    vec4 _9502;\n    if (_9501)\n    {\n        _9502 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9502 = fa_mesh_fs_params[0];\n    }\n    vec3 _9514 = normalize(_9502.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10038, fa_world_tangent, _9486, fa_vertex_color, _9514, gl_FrontFacing);\n    Surface _9522 = fa_standard_surface(param_2);\n    vec3 _10077 = _9522.albedo;\n    float _10078 = _9522.alpha;\n    vec3 _10079 = _9522.normal;\n    float _10080 = _9522.metallic;\n    float _10081 = _9522.roughness;\n    float _10082 = _9522.occlusion;\n    vec3 _10083 = _9522.emission;\n    float _10084 = _9522.clearcoat;\n    float _10085 = _9522.clearcoat_roughness;\n    vec3 _10086 = _9522.sheen_color;\n    float _10087 = _9522.sheen_roughness;\n    float _10088 = _9522.anisotropy;\n    float _10089 = _9522.anisotropy_rotation;\n    float _10090 = _9522.specular;\n    float _10091 = _9522.ior;\n    vec3 _10092 = _9522.specular_color;\n    float _10093 = _9522.transmission;\n    float _10094 = _9522.thickness;\n    vec3 _10095 = _9522.attenuation_color;\n    float _10096 = _9522.attenuation_distance;\n    float _10097 = _9522.hair;\n    float _10098 = _9522.hair_shift;\n    float _10099 = _9522.hair_secondary_shift;\n    vec3 _10100 = _9522.hair_secondary_color;\n    float _10101 = _9522.hair_wrap;\n    vec2 _10102 = _9522.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10038, fa_world_tangent, _9486, fa_vertex_color, _9514, gl_FrontFacing);\n    Surface param_4 = _9522;\n    surface(param_3, param_4);\n    _10077 = param_4.albedo;\n    _10078 = param_4.alpha;\n    _10079 = param_4.normal;\n    _10080 = param_4.metallic;\n    _10081 = param_4.roughness;\n    _10082 = param_4.occlusion;\n    _10083 = param_4.emission;\n    _10084 = param_4.clearcoat;\n    _10085 = param_4.clearcoat_roughness;\n    _10086 = param_4.sheen_color;\n    _10087 = param_4.sheen_roughness;\n    _10088 = param_4.anisotropy;\n    _10089 = param_4.anisotropy_rotation;\n    _10090 = param_4.specular;\n    _10091 = param_4.ior;\n    _10092 = param_4.specular_color;\n    _10093 = param_4.transmission;\n    _10094 = param_4.thickness;\n    _10095 = param_4.attenuation_color;\n    _10096 = param_4.attenuation_distance;\n    _10097 = param_4.hair;\n    _10098 = param_4.hair_shift;\n    _10099 = param_4.hair_secondary_shift;\n    _10100 = param_4.hair_secondary_color;\n    _10101 = param_4.hair_wrap;\n    _10102 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10038;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10077 = param_7;\n    _10079 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10077, _10078, _10079, _10080, _10081, _10082, _10083, _10084, _10085, _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102);\n        vec3 param_10 = _10038;\n        fa_apply_weather(param_9, param_10);\n        _10077 = param_9.albedo;\n        _10078 = param_9.alpha;\n        _10079 = param_9.normal;\n        _10080 = param_9.metallic;\n        _10081 = param_9.roughness;\n        _10082 = param_9.occlusion;\n        _10083 = param_9.emission;\n        _10084 = param_9.clearcoat;\n        _10085 = param_9.clearcoat_roughness;\n        _10086 = param_9.sheen_color;\n        _10087 = param_9.sheen_roughness;\n        _10088 = param_9.anisotropy;\n        _10089 = param_9.anisotropy_rotation;\n        _10090 = param_9.specular;\n        _10091 = param_9.ior;\n        _10092 = param_9.specular_color;\n        _10093 = param_9.transmission;\n        _10094 = param_9.thickness;\n        _10095 = param_9.attenuation_color;\n        _10096 = param_9.attenuation_distance;\n        _10097 = param_9.hair;\n        _10098 = param_9.hair_shift;\n        _10099 = param_9.hair_secondary_shift;\n        _10100 = param_9.hair_secondary_color;\n        _10101 = param_9.hair_wrap;\n        _10102 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10077;\n    }\n    else\n    {\n        vec3 _9573 = _10079;\n        vec3 _9574 = normalize(_9573);\n        bool _9580 = fa_mesh_fs_params[53].z > 0.5;\n        bool _9586;\n        if (_9580)\n        {\n            _9586 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _9586 = _9580;\n        }\n        if (_9586)\n        {\n            vec3 param_11 = _9574;\n            vec3 param_12 = _9514;\n            fa_pv_apply(param_11, param_12);\n        }\n        _10079 = _9574;\n        vec3 param_13 = _9574;\n        SurfaceInput param_14 = SurfaceInput(fa_world_pos, _10038, fa_world_tangent, _9486, fa_vertex_color, _9514, gl_FrontFacing);\n        Surface param_15 = Surface(_10077, _10078, _10079, _10080, _10081, _10082, _10083, _10084, _10085, _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102);\n        vec3 param_16 = fa_indirect_diffuse(param_13);\n        vec3 lit = ambient(param_14, param_15, param_16);\n        int _9609 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9609; ln++)\n        {\n            int param_17 = ln;\n            int _9622 = fa_cl_light(param_17);\n            int param_18 = _9622;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9622;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10038;\n            vec3 param_22 = _10038;\n            vec3 param_23 = _10038;\n            bool param_24 = true;\n            LightSample _9643 = fa_light_shadowed(param_19, param_20, param_21, param_22, param_23, param_24);\n            SurfaceInput param_25 = SurfaceInput(fa_world_pos, _10038, fa_world_tangent, _9486, fa_vertex_color, _9514, gl_FrontFacing);\n            Surface param_26 = Surface(_10077, _10078, _10079, _10080, _10081, _10082, _10083, _10084, _10085, _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102);\n            LightSample param_27 = _9643;\n            lit += light(param_25, param_26, param_27);\n        }\n        result = lit;\n    }\n    vec3 _9658 = result;\n    vec3 _9659 = _9658 + _10083;\n    result = _9659;\n    vec3 param_28 = _9659;\n    vec3 param_29 = fa_world_pos;\n    vec3 _9665 = fa_shadow_debug(param_28, param_29);\n    result = _9665;\n    vec3 param_30 = _9665;\n    result = fa_pv_debug(param_30);\n    bool _9671 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9678;\n    if (!_9671)\n    {\n        _9678 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9678 = _9671;\n    }\n    if (_9678)\n    {\n        bool _9694;\n        if (_9493)\n        {\n            _9694 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9694 = _9493;\n        }\n        vec4 _9695;\n        if (_9694)\n        {\n            _9695 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _9695 = fa_mesh_fs_params[0];\n        }\n        vec3 _9705 = fa_world_pos - _9695.xyz;\n        float _9711 = dot(_9705, fa_mesh_fs_params[9].xyz);\n        bool _9715 = fa_mesh_fs_params[9].w > 0.5;\n        float _9716;\n        if (_9715)\n        {\n            _9716 = _9711;\n        }\n        else\n        {\n            _9716 = length(_9705);\n        }\n        float _9728 = _9716 - fa_mesh_fs_params[8].x;\n        if (_9728 > 0.0)\n        {\n            float _9737 = fa_mesh_fs_params[7].w * _9728;\n            float tau = _9737 * _9737;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9753;\n                if (_9715)\n                {\n                    _9753 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9711);\n                }\n                else\n                {\n                    bool _9773;\n                    if (_9493)\n                    {\n                        _9773 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _9773 = _9493;\n                    }\n                    vec4 _9774;\n                    if (_9773)\n                    {\n                        _9774 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _9774 = fa_mesh_fs_params[0];\n                    }\n                    _9753 = _9774.y;\n                }\n                float _9793 = mix(_9753, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9716, 0.0, 1.0));\n                float _9797 = fa_world_pos.y - _9793;\n                float _9802 = _9793 - fa_mesh_fs_params[8].z;\n                float _9807 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9810 = _9802 <= 0.0;\n                bool _9811 = !_9810;\n                bool _9817;\n                if (_9811)\n                {\n                    _9817 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9817 = _9810;\n                }\n                float _9818;\n                if (_9817)\n                {\n                    _9818 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9818 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9802, 80.0));\n                }\n                bool _9845;\n                if (_9811)\n                {\n                    _9845 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9845 = _9810;\n                }\n                float _9846;\n                if (_9845)\n                {\n                    _9846 = fa_mesh_fs_params[8].y * _9802;\n                }\n                else\n                {\n                    _9846 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9802, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9871 = _9807 <= 0.0;\n                bool _9878;\n                if (!_9871)\n                {\n                    _9878 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9878 = _9871;\n                }\n                float _9879;\n                if (_9878)\n                {\n                    _9879 = fa_mesh_fs_params[8].y * _9807;\n                }\n                else\n                {\n                    _9879 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9807, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9906;\n                if (abs(_9797) < 0.001000000047497451305389404296875)\n                {\n                    _9906 = _9818;\n                }\n                else\n                {\n                    _9906 = (_9879 - _9846) / _9797;\n                }\n                tau += (_9728 * max(_9906, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9716 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_31 = result;\n        vec3 _9976 = fa_retro_depth(param_31);\n        result = _9976;\n    }\n    fa_frag_color = vec4(result, _10078);\n}\n\n",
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
            "inst_name": "_666",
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
            "inst_name": "_2353",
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
            "inst_name": "_666",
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
            "inst_name": "_2353",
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
            "inst_name": "_666",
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
            "inst_name": "_2353",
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
            "inst_name": "_666",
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
            "inst_name": "_2353",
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
