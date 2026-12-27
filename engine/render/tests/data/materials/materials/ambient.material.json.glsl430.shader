{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6258;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _6258 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6258 = uv;\n    }\n    return _6258;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1601 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1608;\n    if (!_1601)\n    {\n        _1608 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1608 = _1601;\n    }\n    bool _1616;\n    if (!_1608)\n    {\n        _1616 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1616 = _1608;\n    }\n    bool _1623;\n    if (!_1616)\n    {\n        _1623 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1623 = _1616;\n    }\n    bool _1630;\n    if (!_1623)\n    {\n        _1630 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1630 = _1623;\n    }\n    if (_1630)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1640 = vec4(world_pos, 1.0);\n    float _1646 = dot(fa_mesh_fs_params[16], _1640);\n    if (!(_1646 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1668 = vec2(dot(fa_mesh_fs_params[14], _1640), dot(fa_mesh_fs_params[15], _1640)) / vec2(_1646);\n    int _1672 = int(fa_mesh_fs_params[18].x);\n    int _1676 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1676) + clamp(int(floor(((_1668.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1676 - 1)) * _1672)) + clamp(int(floor(((_1668.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1672 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1752 = fa_cluster_texel(param);\n    return ivec2(int(_1752.x), int(_1752.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5963 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5966 = fwidth(_5963);\n    bool _5969 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5976;\n    if (!_5969)\n    {\n        _5976 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5976 = _5969;\n    }\n    if (_5976)\n    {\n        fa_rt_slope = min(1.5 * _5966, 0.100000001490116119384765625 * _5963);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5991 = fa_cluster_lookup(param);\n    fa_cl_slot = _5991.x;\n    fa_cl_local = _5991.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6242 = fa_linear_to_srgb(param);\n        c = _6242;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6250 = fa_srgb_to_linear(param_1);\n            c = _6250;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _460;\n    if (i.front_facing)\n    {\n        _460 = i.world_normal;\n    }\n    else\n    {\n        _460 = -i.world_normal;\n    }\n    vec3 _484 = normalize(i.world_tangent.xyz - (_460 * dot(_460, i.world_tangent.xyz)));\n    vec3 _511 = normalize(((_484 * m.x) + ((cross(_460, _484) * i.world_tangent.w) * m.y)) + (_460 * m.z));\n    vec3 _514;\n    if (i.front_facing)\n    {\n        _514 = _511;\n    }\n    else\n    {\n        _514 = -_511;\n    }\n    return _514;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6404 = fa_tex_fix(param_2, param_3);\n    vec4 _10359 = base_t;\n    _10359.x = _6404.x;\n    _10359.y = _6404.y;\n    _10359.z = _6404.z;\n    base_t = _10359;\n    vec4 _6418 = (_10359 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10101 = i.world_normal;\n    vec2 _10124 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6453 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6453 * 2.0) - vec3(1.0);\n        bool _6460 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6467;\n        if (_6460)\n        {\n            _6467 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6467 = _6460;\n        }\n        if (_6467)\n        {\n            _10124 = m.xy;\n        }\n        else\n        {\n            vec3 _6476 = m;\n            vec2 _6478 = _6476.xy * fa_mesh_fs_params[6].x;\n            vec3 _10367 = _6476;\n            _10367.x = _6478.x;\n            _10367.y = _6478.y;\n            m = _10367;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10367;\n            _10101 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6508 = fa_tex_fix(param_12, param_13);\n    vec4 _10370 = mrt;\n    _10370.x = _6508.x;\n    _10370.y = _6508.y;\n    _10370.z = _6508.z;\n    mrt = _10370;\n    vec4 _6538 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6538.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6549 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6581 = fa_tex_fix(param_20, param_21);\n    float _10106 = fa_mesh_fs_params[20].x;\n    float _10107 = fa_mesh_fs_params[20].y;\n    float _10110 = fa_mesh_fs_params[20].z;\n    float _10109 = fa_mesh_fs_params[21].w;\n    float _10112 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10106 *= _6549.y;\n            _10107 *= _6549.z;\n            _10109 *= _6538.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10110 *= mrt.x;\n            _10112 *= mrt.w;\n        }\n    }\n    return Surface(_6418.xyz, _6418.w, _10101, clamp(fa_mesh_fs_params[5].x * _6508.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6508.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6549.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6581), _10106, _10107, fa_mesh_fs_params[21].xyz, _10109, _10110, fa_mesh_fs_params[20].w, _10112, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10124);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1832 = rect.zw - rect.xy;\n    vec2 _1836 = _1832 * atlas;\n    vec2 _1840 = ddx * _1836;\n    vec2 _1844 = ddy * _1836;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1832), clamp(0.5 * log2(max(max(dot(_1840, _1840), dot(_1844, _1844)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1877 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1884;\n    if (!_1877)\n    {\n        _1884 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1884 = _1877;\n    }\n    if (_1884)\n    {\n        return;\n    }\n    vec3 _1890 = dFdx(world_pos);\n    vec3 _1893 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1897 = fa_cluster_texel(param);\n    int _1901 = int(_1897.w);\n    if (_1901 < 1)\n    {\n        return;\n    }\n    int _1911 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1911;\n    vec4 _1915 = fa_light_texel(param_1);\n    vec2 _1918 = _1915.yz;\n    int _1922 = int(_1915.w);\n    int param_2 = _1911 + 1;\n    vec4 _1927 = fa_light_texel(param_2);\n    float _1928 = _1927.x;\n    int _1934 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1938 = int(_1897.z);\n    vec3 _2203;\n    for (int k = 0; k < _1901; k++)\n    {\n        int _1951 = _1938 + k;\n        int param_3 = _1922 + (_1951 >> 2);\n        int _1968 = (_1911 + 2) + (int(fa_light_texel(param_3)[_1951 & 3]) * 7);\n        int param_4 = _1968 + 6;\n        vec4 _1973 = fa_light_texel(param_4);\n        if (((int(_1973.w + 0.5) >> _1934) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1968;\n        vec4 _1988 = fa_light_texel(param_5);\n        int param_6 = _1968 + 1;\n        vec4 _1993 = fa_light_texel(param_6);\n        int param_7 = _1968 + 2;\n        vec4 _1998 = fa_light_texel(param_7);\n        vec3 _2001 = _1988.xyz;\n        float _2006 = dot(_2001, world_pos) + _1988.w;\n        vec3 _2008 = _1993.xyz;\n        float _2013 = dot(_2008, world_pos) + _1993.w;\n        vec3 _2015 = _1998.xyz;\n        float _2020 = dot(_2015, world_pos) + _1998.w;\n        bool _2025 = abs(_2006) > 0.5;\n        bool _2033;\n        if (!_2025)\n        {\n            _2033 = abs(_2013) > 0.5;\n        }\n        else\n        {\n            _2033 = _2025;\n        }\n        bool _2041;\n        if (!_2033)\n        {\n            _2041 = abs(_2020) > 0.5;\n        }\n        else\n        {\n            _2041 = _2033;\n        }\n        if (_2041)\n        {\n            continue;\n        }\n        float _2056 = clamp(dot(geo_normal, normalize(_2015)) * _1973.z, 0.0, 1.0);\n        if (_2056 <= 0.0)\n        {\n            continue;\n        }\n        float _2076 = (clamp((0.5 - abs(_2020)) * 10.0, 0.0, 1.0) * _2056) * _1973.x;\n        vec2 _2084 = vec2(_2006 + 0.5, 0.5 - _2013);\n        vec2 _2094 = vec2(dot(_2001, _1890), dot(_2008, _1890));\n        vec2 _2104 = vec2(dot(_2001, _1893), dot(_2008, _1893));\n        int param_8 = _1968 + 5;\n        vec4 _2109 = fa_light_texel(param_8);\n        int param_9 = _1968 + 3;\n        vec4 _2114 = fa_light_texel(param_9);\n        int param_10 = _1968 + 4;\n        vec4 _2119 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2109.xyz;\n        bool _2129 = _2114.z > _2114.x;\n        if (_2129)\n        {\n            vec4 param_11 = _2114;\n            vec2 param_12 = _2084;\n            vec2 param_13 = _1918;\n            vec2 param_14 = _2094;\n            vec2 param_15 = _2104;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1928 > 0.5) && (_1928 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2155 = fa_dc_to_linear(param_16);\n                vec4 _10202 = tx;\n                _10202.x = _2155.x;\n                _10202.y = _2155.y;\n                _10202.z = _2155.z;\n                tx = _10202;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2076 * tex_a) * _2109.w, 0.0, 1.0)));\n        if (_2119.z > _2119.x)\n        {\n            vec4 param_17 = _2119;\n            vec2 param_18 = _2084;\n            vec2 param_19 = _1918;\n            vec2 param_20 = _2094;\n            vec2 param_21 = _2104;\n            vec4 _2199 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1928 > 1.5)\n            {\n                vec3 param_22 = _2199.xyz;\n                vec3 _2209 = fa_dc_to_srgb(param_22);\n                _2203 = _2209;\n            }\n            else\n            {\n                _2203 = _2199.xyz;\n            }\n            vec3 _2218 = (_2203 * 2.0) - vec3(1.0);\n            vec2 _2223 = _2218.xy * _1973.y;\n            vec3 _2245 = (normalize(_2001) * _2223.x) + (normalize(_2008) * _2223.y);\n            vec3 _2248 = normalize(normal);\n            normal = normalize(mix(_2248, normalize((_2248 * max(_2218.z, 0.0500000007450580596923828125)) + (_2245 - (_2248 * dot(_2248, _2245)))), vec3(clamp(_2076 * (_2129 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _6916 = ix < org.x;\n    bool _6925;\n    if (!_6916)\n    {\n        _6925 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6925 = _6916;\n    }\n    bool _6933;\n    if (!_6925)\n    {\n        _6933 = iz < org.y;\n    }\n    else\n    {\n        _6933 = _6925;\n    }\n    bool _6942;\n    if (!_6933)\n    {\n        _6942 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6942 = _6933;\n    }\n    if (_6942)\n    {\n        return 0.0;\n    }\n    int _6952 = ((ix & 31) * 32) + (iz & 31);\n    int _6957 = base + (_6952 >> 2);\n    vec4 _6968 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_6957 & 1023, _6957 >> 10), 0);\n    int _6971 = _6952 & 3;\n    float _6975;\n    if (_6971 == 0)\n    {\n        _6975 = _6968.x;\n    }\n    else\n    {\n        float _6983;\n        if (_6971 == 1)\n        {\n            _6983 = _6968.y;\n        }\n        else\n        {\n            float _6991;\n            if (_6971 == 2)\n            {\n                _6991 = _6968.z;\n            }\n            else\n            {\n                _6991 = _6968.w;\n            }\n            _6983 = _6991;\n        }\n        _6975 = _6983;\n    }\n    return float(y < (_6975 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _7021 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _7026 = _7021.xz - vec2(0.5);\n    vec2 _7029 = floor(_7026);\n    vec2 _7033 = _7026 - _7029;\n    int _7037 = int(_7029.x);\n    int _7041 = int(_7029.y);\n    int _7045 = int(fa_mesh_fs_params[62].x);\n    ivec2 _7053 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _7037;\n    int param_1 = _7041;\n    float _7061 = _7021.y;\n    float param_2 = _7061;\n    int param_3 = _7045;\n    ivec2 param_4 = _7053;\n    int _7069 = _7037 + 1;\n    int param_5 = _7069;\n    int param_6 = _7041;\n    float param_7 = _7061;\n    int param_8 = _7045;\n    ivec2 param_9 = _7053;\n    int _7083 = _7041 + 1;\n    int param_10 = _7037;\n    int param_11 = _7083;\n    float param_12 = _7061;\n    int param_13 = _7045;\n    ivec2 param_14 = _7053;\n    int param_15 = _7069;\n    int param_16 = _7083;\n    float param_17 = _7061;\n    int param_18 = _7045;\n    ivec2 param_19 = _7053;\n    float _7113 = _7033.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7113), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7113), _7033.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _6703 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _6713 = _6703 + vec3(dot(_6703, _6703.yzx + vec3(33.3300018310546875)));\n    return fract((_6713.x + _6713.y) * _6713.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _6727 = floor(p);\n    vec2 _6730 = fract(p);\n    vec2 _6738 = (_6730 * _6730) * (vec2(3.0) - (_6730 * 2.0));\n    vec2 _6743 = mod(_6727, vec2(period));\n    vec2 _6750 = mod(_6727 + vec2(1.0), vec2(period));\n    vec2 param = _6743;\n    vec2 param_1 = vec2(_6750.x, _6743.y);\n    float _6762 = _6738.x;\n    vec2 param_2 = vec2(_6743.x, _6750.y);\n    vec2 param_3 = _6750;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6762), mix(fa_hash21(param_2), fa_hash21(param_3), _6762), _6738.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _6805 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6805 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _6813 = xz * 3.0;\n    vec2 _6819 = mod(floor(_6813), vec2(3840.0));\n    vec2 param = _6819 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _6837 = fract(_6813) - vec2(0.5);\n    vec2 param_1 = _6819 + vec2(3.0);\n    vec2 param_2 = _6819 + vec2(29.0);\n    vec2 _6855 = _6837 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _6819 + vec2(17.0);\n    float _6867 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _6870 = length(_6855);\n    float _6875 = _6870 - (_6867 * 0.3499999940395355224609375);\n    return (_6855 / vec2(max(_6870, 9.9999997473787516355514526367188e-05))) * ((sin(_6875 * 70.0) * (((1.0 - _6867) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6875)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_6837.x), abs(_6837.y))))) * _6805);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _7129 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _7129;\n    float _7133 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _7133;\n    float _7137 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _7137;\n    if (((_7129 <= 0.0) && (_7133 <= 0.0)) && (_7137 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _7155 = 1.0 - fa_shelter(param);\n    float _7157 = wet;\n    float _7158 = _7157 * _7155;\n    wet = _7158;\n    float _7160 = snow;\n    float _7161 = _7160 * _7155;\n    snow = _7161;\n    float _7163 = pud;\n    float _7164 = _7163 * _7155;\n    pud = _7164;\n    if (((_7158 <= 0.0) && (_7161 <= 0.0)) && (_7164 <= 0.0))\n    {\n        return;\n    }\n    vec3 _7179 = s.normal;\n    float _7183 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_7179).y);\n    float _7186 = s.metallic;\n    float _7188 = 1.0 - clamp(_7186, 0.0, 1.0);\n    float _7192 = 1.0 - _7183;\n    float _7193 = wet * _7192;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7193) * _7188));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _7193);\n    float _7216 = (0.300000011920928955078125 * _7193) * _7188;\n    if (_7216 > s.clearcoat)\n    {\n        s.clearcoat = _7216;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7229;\n    if (pud > 0.0)\n    {\n        _7229 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7229 = 0.0;\n    }\n    if (_7229 > 0.0)\n    {\n        vec2 _7247 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _7247 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_7247 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7281 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7229) * _7192;\n        if (_7281 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_7281));\n            float _7296 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_7296 > 0.0)\n            {\n                vec2 param_5 = _7247;\n                float param_6 = _7296;\n                float param_7 = fa_footprint;\n                vec2 _7308 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_7308.x, 0.0, _7308.y) * _7281);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7281));\n            s.metallic *= (1.0 - _7281);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7281);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7281);\n            s.clearcoat = max(s.clearcoat, _7281);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_7183 * 0.949999988079071044921875));\n    s.metallic *= _7192;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7183);\n    s.clearcoat *= _7192;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _8016 = float(3 << rootLevel);\n    float span = _8016;\n    vec3 _8022 = floor(rel / vec3(_8016));\n    bool _8025 = any(lessThan(_8022, vec3(0.0)));\n    bool _8033;\n    if (!_8025)\n    {\n        _8033 = any(greaterThanEqual(_8022, dims));\n    }\n    else\n    {\n        _8033 = _8025;\n    }\n    if (_8033)\n    {\n        return 0;\n    }\n    int _8053 = int((_8022.x + (dims.x * (_8022.y + (dims.y * _8022.z)))) + 0.5);\n    int param = base + (_8053 / 4);\n    int code = int(fa_light_texel(param)[_8053 & 3]);\n    vec3 org = _8022 * span;\n    int _8071 = rootLevel + 2;\n    for (int k = 0; (k < _8071) && (code > 0); k++)\n    {\n        float _8084 = span;\n        float _8085 = _8084 * 0.5;\n        span = _8085;\n        vec3 _8087 = org;\n        vec3 _8092 = step(_8087 + vec3(_8085), rel);\n        org = _8087 + (_8092 * _8085);\n        int _8110 = int(((_8092.x + (2.0 * _8092.y)) + (4.0 * _8092.z)) + 0.5);\n        int param_1 = (base + code) + (_8110 / 4);\n        code = int(fa_light_texel(param_1)[_8110 & 3]);\n    }\n    int _8127;\n    if (code < 0)\n    {\n        _8127 = -code;\n    }\n    else\n    {\n        _8127 = 0;\n    }\n    return _8127;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5421 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5424 = _5421.x;\n    float _5426 = _5421.z;\n    vec2 e = vec2(_5424, _5426);\n    if (_5421.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5426)) * ((_5424 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5424)) * ((_5426 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _8142 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _8150 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _8158 = fa_light_texel(param_2);\n    float _8162 = max(_8142.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8170 = (fa_world_pos - _8142.xyz) / vec3(_8162);\n    int _8177 = region + int(_8158.x + 0.5);\n    int param_3 = _8177;\n    vec3 param_4 = _8170;\n    vec3 param_5 = _8150.xyz;\n    int param_6 = int(_8150.w + 0.5);\n    int _8191 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8191 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _8205 = _8170 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8209 = _8177 + _8191;\n    int param_7 = _8209;\n    vec4 _8211 = fa_light_texel(param_7);\n    bool _8215 = _8211.x < 0.0;\n    int _8218;\n    if (_8215)\n    {\n        _8218 = min(int(_8211.y + 0.5), 8);\n    }\n    else\n    {\n        _8218 = 1;\n    }\n    float _8232 = 0.3257350027561187744140625 * n.y;\n    float _8236 = 0.3257350027561187744140625 * n.z;\n    float _8240 = 0.3257350027561187744140625 * n.x;\n    float _8247 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8254 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8263 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8270 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8283 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8293 = 8 + int(_8158.w);\n    int _8305;\n    float _8439;\n    float _8452;\n    float _8466;\n    for (int i = 0; i < _8218; i++)\n    {\n        if (_8215)\n        {\n            int param_8 = (_8209 + 1) + (i / 4);\n            _8305 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8305 = _8191;\n        }\n        int _8327 = _8177 + _8305;\n        int param_9 = _8327;\n        vec4 _8329 = fa_light_texel(param_9);\n        int _8334 = int(_8329.x + 0.5);\n        float _8338 = float(1 << _8334);\n        vec3 spot = _8170;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8215)\n        {\n            vec3 _8347 = spot;\n            vec3 _8349 = _8329.yzw;\n            vec3 _8356 = clamp(_8347, _8349, _8349 + vec3(3.0 * _8338));\n            float _8363 = 1.0 - (length(_8347 - _8356) / _8338);\n            within = _8363;\n            spot = _8356;\n            if (!(_8363 > 0.0))\n            {\n                continue;\n            }\n            float _8373 = 1.0 - within;\n            pull = within / max(_8373 * _8373, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8162 * _8338;\n            info.x = float(_8334);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _8396 = _8329.yzw;\n        vec3 _8400 = (spot - _8396) / vec3(_8338);\n        vec3 _8403 = floor(_8400);\n        vec3 _8404 = clamp(_8403, vec3(0.0), vec3(2.0));\n        vec3 _8409 = clamp(_8400 - _8404, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        for (int k = 0; k < _8293; k++)\n        {\n            float _8425 = float(k & 1);\n            float _8429 = float((k >> 1) & 1);\n            float _8433 = float((k >> 2) & 1);\n            if (_8425 > 0.5)\n            {\n                _8439 = _8409.x;\n            }\n            else\n            {\n                _8439 = 1.0 - _8409.x;\n            }\n            if (_8429 > 0.5)\n            {\n                _8452 = _8409.y;\n            }\n            else\n            {\n                _8452 = 1.0 - _8409.y;\n            }\n            if (_8433 > 0.5)\n            {\n                _8466 = _8409.z;\n            }\n            else\n            {\n                _8466 = 1.0 - _8409.z;\n            }\n            float w = (_8439 * _8452) * _8466;\n            vec3 _8480 = _8404 + vec3(_8425, _8429, _8433);\n            int _8493 = int(((_8480.x + (4.0 * _8480.y)) + (16.0 * _8480.z)) + 0.5);\n            int param_10 = (_8327 + 1) + (_8493 / 4);\n            int _8507 = int(fa_light_texel(param_10)[_8493 & 3]);\n            if (_8507 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_8507 < 0))\n            {\n                continue;\n            }\n            vec2 _8534 = vec2(float(_8507 % 102) * 10.0, 1024.0 + (float(_8507 / 102) * 11.0));\n            vec2 param_11 = _8534 + vec2(9.5, 10.5);\n            vec3 _8553 = ((_8205 - (_8396 + (_8480 * _8338))) * _8162) - fa_gi_fetch(param_11).xyz;\n            float _8556 = length(_8553);\n            if (_8556 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _8565 = _8553 / vec3(_8556);\n                float _8572 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_8565, n)) * 0.5);\n                w *= (_8572 * _8572);\n                vec3 param_12 = _8565;\n                vec2 param_13 = (_8534 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                vec4 _8589 = fa_gi_fetch(param_13);\n                float _8596 = min(_8556 / _8158.y, 1.0);\n                float _8599 = _8589.x;\n                if (_8596 > _8599)\n                {\n                    float _8612 = max(_8589.y - (_8599 * _8599), 0.0);\n                    float _8617 = _8596 - _8599;\n                    float _8626 = _8612 / max(_8612 + (_8617 * _8617), 9.9999999600419720025001879548654e-13);\n                    w *= ((_8626 * _8626) * _8626);\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _8534 + vec2(0.5, 10.5);\n            vec2 param_15 = _8534 + vec2(1.5, 10.5);\n            vec2 param_16 = _8534 + vec2(2.5, 10.5);\n            vec2 param_17 = _8534 + vec2(3.5, 10.5);\n            vec2 param_18 = _8534 + vec2(4.5, 10.5);\n            vec2 param_19 = _8534 + vec2(5.5, 10.5);\n            vec2 param_20 = _8534 + vec2(6.5, 10.5);\n            vec2 param_21 = _8534 + vec2(7.5, 10.5);\n            vec2 param_22 = _8534 + vec2(8.5, 10.5);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_15).xyz * _8232)) + (fa_gi_fetch(param_16).xyz * _8236)) + (fa_gi_fetch(param_17).xyz * _8240)) + (fa_gi_fetch(param_18).xyz * _8247)) + (fa_gi_fetch(param_19).xyz * _8254)) + (fa_gi_fetch(param_20).xyz * _8263)) + (fa_gi_fetch(param_21).xyz * _8270)) + (fa_gi_fetch(param_22).xyz * _8283)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _8734 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_8734 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_8734 / total));\n        weights += _8734;\n        if ((!_8215) || (_8734 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_8403, vec3(1.0)), 2.0);\n        }\n        if (_8215 && (_8734 > strongest))\n        {\n            strongest = _8734;\n            spacing = _8162 * _8338;\n            info.x = float(_8334);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _8158.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _8812 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _8817 = int(fa_mesh_fs_params[53].z + 0.5);\n    int used = 0;\n    float param_4;\n    vec3 param_5;\n    float spacings[8];\n    vec4 found[8];\n    for (int i = 0; (i < _8817) && (i < 8); i++)\n    {\n        int param = _8812;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _8844 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_8844.w > 0.0))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _8884 = j - 1;\n            found[j] = found[_8884];\n            spacings[j] = spacings[_8884];\n            at = _8884;\n        }\n        found[at] = _8844;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0;\n    vec3 acc = vec3(0.0);\n    for (int k = 0; k < used; k++)\n    {\n        float _8929 = left * found[k].w;\n        bool _8932 = !(left > 0.001000000047497451305389404296875);\n        bool _8939;\n        if (!_8932)\n        {\n            _8939 = !(_8929 > 0.0);\n        }\n        else\n        {\n            _8939 = _8932;\n        }\n        if (_8939)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _8929);\n        left -= _8929;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0 - left;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5401 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5401;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5517 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5522 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5517 > 0.0005000000237487256526947021484375)\n    {\n        if (_5522)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5517;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5517;\n        }\n    }\n    bool _5573 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5573)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5604 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5604)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5522 || _5573) || _5604)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _7397 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _7402 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _7407 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _7412 = fa_light_texel(param_3);\n    bool _7415 = _7412.z < 0.5;\n    bool _7423;\n    if (!_7415)\n    {\n        _7423 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _7423 = _7415;\n    }\n    if (_7423)\n    {\n        return vec3(0.0);\n    }\n    float _7430 = max(_7397.w, 9.9999997473787516355514526367188e-05);\n    vec3 _7433 = _7402.xyz;\n    vec3 _7437 = _7397.xyz;\n    vec3 _7441 = (fa_world_pos - _7437) / vec3(_7430);\n    vec3 _7450 = min(_7441 + vec3(0.5), (_7433 - vec3(0.5)) - _7441);\n    float _7459 = min(_7450.x, min(_7450.y, _7450.z));\n    if (!(_7459 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7474 = _7433 - vec3(1.0);\n    vec3 _7475 = clamp(_7441, vec3(0.0), _7474);\n    vec3 _7483 = min(floor(_7475), max(_7433 - vec3(2.0), vec3(0.0)));\n    vec3 _7487 = _7475 - _7483;\n    vec3 _7499 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7430));\n    int _7504 = int(_7407.y + 0.5);\n    float _7509 = 0.3257350027561187744140625 * n.y;\n    float _7513 = 0.3257350027561187744140625 * n.z;\n    float _7517 = 0.3257350027561187744140625 * n.x;\n    float _7524 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7531 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7540 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7547 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7560 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _7567 = 8 + int(_7412.w);\n    float _7594;\n    float _7607;\n    float _7621;\n    for (int k = 0; k < _7567; k++)\n    {\n        float _7580 = float(k & 1);\n        float _7584 = float((k >> 1) & 1);\n        float _7588 = float((k >> 2) & 1);\n        if (_7580 > 0.5)\n        {\n            _7594 = _7487.x;\n        }\n        else\n        {\n            _7594 = 1.0 - _7487.x;\n        }\n        if (_7584 > 0.5)\n        {\n            _7607 = _7487.y;\n        }\n        else\n        {\n            _7607 = 1.0 - _7487.y;\n        }\n        if (_7588 > 0.5)\n        {\n            _7621 = _7487.z;\n        }\n        else\n        {\n            _7621 = 1.0 - _7487.z;\n        }\n        float _7631 = (_7594 * _7607) * _7621;\n        if (!(_7631 > 0.0))\n        {\n            continue;\n        }\n        vec3 _7644 = min(_7483 + vec3(_7580, _7584, _7588), _7474);\n        int _7664 = int(((_7407.x + _7644.x) + (_7402.x * (_7644.y + (_7402.y * _7644.z)))) + 0.5);\n        vec2 _7678 = vec2(float(_7664 % _7504) * 10.0, 1024.0 + (float(_7664 / _7504) * 11.0));\n        vec2 param_4 = _7678 + vec2(9.5, 10.5);\n        vec4 _7686 = fa_gi_fetch(param_4);\n        bool _7689 = _7686.y < 0.5;\n        bool _7698;\n        if (!_7689)\n        {\n            _7698 = _7686.x > _7412.y;\n        }\n        else\n        {\n            _7698 = _7689;\n        }\n        if (_7698)\n        {\n            continue;\n        }\n        vec3 _7710 = _7499 - (_7437 + (_7644 * _7430));\n        float _7713 = length(_7710);\n        vec3 _7719 = _7710 / vec3(max(_7713, 9.9999997473787516355514526367188e-05));\n        float _7729 = max(9.9999997473787516355514526367188e-05, (dot(-_7719, n) + 1.0) * 0.5);\n        float w = _7631 * (_7729 * _7729);\n        vec3 param_5 = _7719;\n        vec2 param_6 = (_7678 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _7749 = fa_gi_fetch(param_6);\n        float _7756 = _7713 / max(_7407.z, 9.9999997473787516355514526367188e-05);\n        float _7759 = _7749.x;\n        if (_7756 > _7759)\n        {\n            float _7772 = max(_7749.y - (_7759 * _7759), 0.0);\n            float _7777 = _7756 - _7759;\n            float _7786 = _7772 / max(_7772 + (_7777 * _7777), 9.9999999600419720025001879548654e-13);\n            w *= ((_7786 * _7786) * _7786);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _7678 + vec2(0.5, 10.5);\n        vec2 param_8 = _7678 + vec2(1.5, 10.5);\n        vec2 param_9 = _7678 + vec2(2.5, 10.5);\n        vec2 param_10 = _7678 + vec2(3.5, 10.5);\n        vec2 param_11 = _7678 + vec2(4.5, 10.5);\n        vec2 param_12 = _7678 + vec2(5.5, 10.5);\n        vec2 param_13 = _7678 + vec2(6.5, 10.5);\n        vec2 param_14 = _7678 + vec2(7.5, 10.5);\n        vec2 param_15 = _7678 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _7509)) + (fa_gi_fetch(param_9).xyz * _7513)) + (fa_gi_fetch(param_10).xyz * _7517)) + (fa_gi_fetch(param_11).xyz * _7524)) + (fa_gi_fetch(param_12).xyz * _7531)) + (fa_gi_fetch(param_13).xyz * _7540)) + (fa_gi_fetch(param_14).xyz * _7547)) + (fa_gi_fetch(param_15).xyz * _7560)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_7459 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _7913;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _7913 = _7412.x;\n    }\n    else\n    {\n        _7913 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_7407.w * _7913);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _7933 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7941;\n    if (_7933)\n    {\n        _7941 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7941 = _7933;\n    }\n    vec4 _7942;\n    if (_7941)\n    {\n        _7942 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7942 = fa_mesh_fs_params[0];\n    }\n    vec3 _7954 = normalize(_7942.xyz - fa_world_pos);\n    int _7959 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _7964 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _7964) && (k < 8); k++)\n    {\n        int param = _7959 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _7954;\n        vec3 _7989 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _7994 = param_3 * left;\n        acc += (_7989 * _7994);\n        left -= _7994;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _9030 = 1.0 - fa_pv_cover;\n    float left = _9030;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_9030 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _9045 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _9045;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9086 = vec4(fa_world_pos, 1.0);\n        vec2 _9105 = vec2(dot(fa_mesh_fs_params[26], _9086), dot(fa_mesh_fs_params[27], _9086)) / vec2(max(dot(fa_mesh_fs_params[28], _9086), 9.9999997473787516355514526367188e-05));\n        float _9114;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9114 = (_9105.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9114 = 0.5 - (_9105.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9105.x * 0.5) + 0.5, _9114) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    return vec3(0.0, ambientColor.y, 0.0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5931;\n    if (fa_lm.z > 0.5)\n    {\n        _5931 = 0.0;\n    }\n    else\n    {\n        _5931 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _5944 = _5931 < 1.0;\n    bool _5950;\n    if (_5944)\n    {\n        int param = li;\n        _5950 = fa_light_baked(param);\n    }\n    else\n    {\n        _5950 = _5944;\n    }\n    return _5950 ? _5931 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _830 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _843 = (c - (ru * hx)) - p;\n        vec3 _849 = ru * (2.0 * hx);\n        float _855 = max(dot(_849, _849), 9.9999999392252902907785028219223e-09);\n        float _859 = dot(_843, _849);\n        float t = clamp((-_859) / _855, 0.0, 1.0);\n        if (_830)\n        {\n            float _874 = dot(r, _849);\n            float _880 = _855 - (_874 * _874);\n            if (abs(_880) > (9.9999997473787516355514526367188e-06 * _855))\n            {\n                t = clamp(((dot(r, _843) * _874) - _859) / _880, 0.0, 1.0);\n            }\n        }\n        return (p + _843) + (_849 * t);\n    }\n    vec3 q = p;\n    float _912 = dot(r, axis);\n    bool _920;\n    if (_830)\n    {\n        _920 = abs(_912) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _920 = _830;\n    }\n    if (_920)\n    {\n        float _930 = dot(c - p, axis) / _912;\n        if (_930 > 0.0)\n        {\n            q = p + (r * _930);\n        }\n    }\n    vec3 _943 = q - c;\n    vec2 xy = vec2(dot(_943, ru), dot(_943, uu));\n    if (shape > 0.5)\n    {\n        float _958 = length(xy);\n        if (_958 > hx)\n        {\n            xy *= (hx / _958);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _750 = dot(d, right);\n    float _754 = dot(d, up);\n    float _765;\n    if (((_750 * _750) + (_754 * _754)) > 1.0000000133514319600180897396058e-10)\n    {\n        _765 = atan(_754, _750) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _765 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_765 - floor(_765)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _526 = abs(d);\n    float _528 = _526.x;\n    float _530 = _526.y;\n    bool _531 = _528 >= _530;\n    bool _539;\n    if (_531)\n    {\n        _539 = _528 >= _526.z;\n    }\n    else\n    {\n        _539 = _531;\n    }\n    int _540;\n    if (_539)\n    {\n        _540 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _554;\n        if (_530 >= _526.z)\n        {\n            _554 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _554 = (d.z > 0.0) ? 4 : 5;\n        }\n        _540 = _554;\n    }\n    return _540;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _996 = fa_light_base(param);\n    bool _1000 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _996;\n    vec4 _1004 = fa_light_texel(param_1);\n    int param_2 = _996 + 1;\n    vec4 _1009 = fa_light_texel(param_2);\n    float _1012 = _1009.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1023 = _1000 && (_1012 > 2.5);\n    fa_light_is_area = _1023;\n    bool _1025 = _1012 < 0.5;\n    vec3 l;\n    if (_1025)\n    {\n        l = normalize(_1004.xyz);\n        if (_1000)\n        {\n            int param_3 = _996 + 6;\n            vec4 _1039 = fa_light_texel(param_3);\n            if (_1039.z > 0.5)\n            {\n                int param_4 = _996 + 4;\n                vec4 _1049 = fa_light_texel(param_4);\n                int param_5 = _996 + 5;\n                vec4 _1054 = fa_light_texel(param_5);\n                vec2 param_6 = _1039.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1049.xyz) * _1049.w, (-dot(world_pos, _1054.xyz)) * _1054.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1084 = _1004.xyz;\n        vec3 _1086 = _1084 - world_pos;\n        vec3 to_light = _1086;\n        float _1089 = length(_1086);\n        float reach = _1089;\n        bool front = true;\n        if (_1023)\n        {\n            int param_8 = _996 + 7;\n            reach = max(_1089 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _996 + 4;\n            vec4 _1113 = fa_light_texel(param_9);\n            int param_10 = _996 + 5;\n            vec4 _1118 = fa_light_texel(param_10);\n            int param_11 = _996 + 6;\n            vec4 _1123 = fa_light_texel(param_11);\n            float _1124 = _1123.w;\n            int param_12 = _996 + 2;\n            vec3 _1131 = normalize(fa_light_texel(param_12).xyz);\n            bool _1133 = _1124 > 1.5;\n            bool _1141;\n            if (!_1133)\n            {\n                _1141 = dot(_1131, to_light) < 0.0;\n            }\n            else\n            {\n                _1141 = _1133;\n            }\n            front = _1141;\n            vec3 r = vec3(0.0);\n            bool _1147 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1158;\n            if (_1147)\n            {\n                _1158 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1158 = _1147;\n            }\n            vec4 _1159;\n            if (_1158)\n            {\n                _1159 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1159 = fa_mesh_fs_params[0];\n            }\n            vec3 _1172 = _1159.xyz - world_pos;\n            bool _1176 = dot(n, n) > 0.5;\n            bool _1184;\n            if (_1176)\n            {\n                _1184 = dot(_1172, _1172) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1184 = _1176;\n            }\n            if (_1184)\n            {\n                r = reflect(-normalize(_1172), normalize(n));\n            }\n            vec3 param_13 = _1084;\n            vec3 param_14 = _1131;\n            vec3 param_15 = _1113.xyz;\n            vec3 param_16 = _1118.xyz;\n            float param_17 = _1113.w;\n            float param_18 = _1118.w;\n            float param_19 = _1124;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1220 = length(to_light);\n        dist = _1220;\n        l = to_light / vec3(max(_1220, 9.9999997473787516355514526367188e-05));\n        float _1234 = reach / max(_1004.w, 0.001000000047497451305389404296875);\n        float _1240 = clamp(1.0 - (_1234 * _1234), 0.0, 1.0);\n        float _1242;\n        if (front)\n        {\n            _1242 = _1240 * _1240;\n        }\n        else\n        {\n            _1242 = 0.0;\n        }\n        atten = _1242;\n        bool _1253 = _1012 < 2.5;\n        if ((_1012 > 1.5) && _1253)\n        {\n            int param_22 = _996 + 2;\n            vec4 _1261 = fa_light_texel(param_22);\n            float _1271 = _1261.w;\n            int param_23 = _996 + 3;\n            vec4 _1276 = fa_light_texel(param_23);\n            float _1277 = _1276.x;\n            float cos_inner = _1277;\n            if (_1277 > 1.5)\n            {\n                cos_inner = mix(_1271, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1271, cos_inner, dot(-l, normalize(_1261.xyz)));\n        }\n        if (_1000 && (_1012 < 1.5))\n        {\n            int param_24 = _996 + 6;\n            vec4 _1301 = fa_light_texel(param_24);\n            if (_1301.z > 0.5)\n            {\n                vec3 _1309 = -to_light;\n                int param_25 = _996 + 4;\n                int param_26 = _996 + 5;\n                vec3 _1323 = fa_light_texel(param_25).xyz;\n                vec3 _1327 = fa_light_texel(param_26).xyz;\n                vec3 _1336 = vec3(dot(_1309, _1323), dot(_1309, _1327), dot(_1309, cross(_1323, _1327)));\n                vec3 param_27 = _1336;\n                int _1340 = fa_cube_face(param_27);\n                int param_28 = _1340;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1367 = vec2(dot(_1336, cross(param_29, param_30)), dot(_1336, param_30)) / vec2(max(dot(_1336, param_29), 9.9999997473787516355514526367188e-05));\n                int _1371 = _1340 / 3;\n                vec2 param_31 = _1301.xy + (vec2(float(_1340 - (_1371 * 3)), float(_1371)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1367.x), 0.5 - (0.5 * _1367.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _996 + 7;\n            vec4 _1401 = fa_light_texel(param_33);\n            if (_1401.z > 0.5)\n            {\n                int param_34 = _996 + 2;\n                int param_35 = _996 + 4;\n                int param_36 = _996 + 5;\n                vec2 param_37 = _1401.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1000 && _1253)\n            {\n                int param_42 = _996 + 6;\n                vec4 _1448 = fa_light_texel(param_42);\n                int param_43 = _996 + 7;\n                vec4 _1453 = fa_light_texel(param_43);\n                bool _1456 = _1448.z > 0.5;\n                bool _1463;\n                if (!_1456)\n                {\n                    _1463 = _1453.z > 0.5;\n                }\n                else\n                {\n                    _1463 = _1456;\n                }\n                if (_1463)\n                {\n                    int param_44 = _996 + 2;\n                    vec4 _1470 = fa_light_texel(param_44);\n                    vec3 _1474 = normalize(_1470.xyz);\n                    int param_45 = _996 + 4;\n                    vec4 _1479 = fa_light_texel(param_45);\n                    int param_46 = _996 + 5;\n                    vec4 _1484 = fa_light_texel(param_46);\n                    if (_1456)\n                    {\n                        vec3 _1492 = -to_light;\n                        float _1499 = _1470.w;\n                        float _1515 = 0.5 / max(dot(_1492, _1474) * (sqrt(max(1.0 - (_1499 * _1499), 0.0)) / max(_1499, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1448.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1492, _1479.xyz) * _1515), 0.5 - (dot(_1492, _1484.xyz) * _1515));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1453.z > 0.5)\n                    {\n                        vec2 param_49 = _1453.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1474;\n                        vec3 param_52 = _1479.xyz;\n                        vec3 param_53 = _1484.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10055 = _1009.xyz * atten;\n    if (_1000)\n    {\n        _10055 *= fa_light_tint;\n    }\n    int _1583;\n    if (_1025)\n    {\n        _1583 = 0;\n    }\n    else\n    {\n        _1583 = ((_1012 > 1.5) && (_1012 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10055, atten, 1.0, dist, _1583);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4944 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4947 = _4944.w > 0.5;\n    bool _4957;\n    if (_4947)\n    {\n        _4957 = abs(d - _4944.x) <= tol;\n    }\n    else\n    {\n        _4957 = _4947;\n    }\n    if (_4957)\n    {\n        best = min(best, mod(floor(_4944.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3174 = int(face.y + 0.5);\n    int _3185 = 32 >> _3174;\n    int _3188 = 32 >> ((want < _3174) ? _3174 : want);\n    int n = _3188;\n    vec2 _3200 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3212 = ivec2(clamp(floor(_3200 * float(_3188)), vec2(0.0), vec2(float(_3188 - 1))));\n    ivec2 page = _3212;\n    int _3230 = (((((_3185 * _3185) - (_3188 * _3188)) * 4) / 3) + (_3212.y * _3188)) + _3212.x;\n    int param = int(face.x + 0.5) + (_3230 >> 2);\n    vec4 _3240 = fa_light_texel(param);\n    int _3243 = _3230 & 3;\n    float _3247;\n    if (_3243 == 0)\n    {\n        _3247 = _3240.x;\n    }\n    else\n    {\n        float _3255;\n        if (_3243 == 1)\n        {\n            _3255 = _3240.y;\n        }\n        else\n        {\n            float _3263;\n            if (_3243 == 2)\n            {\n                _3263 = _3240.z;\n            }\n            else\n            {\n                _3263 = _3240.w;\n            }\n            _3255 = _3263;\n        }\n        _3247 = _3255;\n    }\n    if (_3247 < 0.5)\n    {\n        return -1;\n    }\n    int _3282 = int(_3247 + 0.5);\n    int _3286 = (_3282 >> 14) & 15;\n    int _3288 = 32 >> _3286;\n    n = _3288;\n    float _3291 = float(_3288);\n    page = ivec2(clamp(floor(_3200 * _3291), vec2(0.0), vec2(float(_3288 - 1))));\n    int _3303 = (_3282 & 16383) - 1;\n    int _3308 = int(fa_shadows[44].w + 0.5);\n    float _3319 = ((2.0 * face.z) * q.z) / (_3291 * 128.0);\n    float _3324;\n    if (biases.y > 0.0)\n    {\n        _3324 = biases.y;\n    }\n    else\n    {\n        _3324 = 1.5 * _3319;\n    }\n    vec3 _3338 = q + (dq * _3324);\n    float _3346 = _3338.z;\n    int _3366 = _3303 / _3308;\n    vec2 _3376 = vec2(float(_3303 - (_3366 * _3308)), float(_3366)) * 136.0;\n    uv = ((_3376 + vec2(4.0)) + clamp(((((_3338.xy / vec2((2.0 * face.z) * max(_3346, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3376 + vec2(0.5)) / fa_shadows[46].xy, (_3376 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3406;\n    if (biases.x > 0.0)\n    {\n        _3406 = biases.x;\n    }\n    else\n    {\n        _3406 = 1.5 * _3319;\n    }\n    z = vec4(_3346 - (_3406 * (1.0 + (0.5 * biases.z))), _3319, (_3319 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3282 >> 18);\n    return _3286;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2386 = fa_shadow_depth(param, param_1);\n    float _2390;\n    if (conv.x < 0.5)\n    {\n        _2390 = _2386;\n    }\n    else\n    {\n        _2390 = (conv.y * conv.z) / (conv.z - (_2386 * (conv.z - conv.y)));\n    }\n    return _2390;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2288;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2288 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2288 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2288, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2436 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2442 = vec2(cos(_2436), sin(_2436));\n    vec2 dir = _2442;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2451;\n        if (k < 0.0)\n        {\n            _2451 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2451 = k;\n        }\n        float _2474 = clamp((_2451 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2492 = sqrt((float(i) + 0.5) * 0.0625) * _2474;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2492));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2506 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2506 < (zr - (_2492 * plane)))\n            {\n                sum += _2506;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2534 = sum / cnt;\n        float _2544;\n        if (k < 0.0)\n        {\n            _2544 = (-k) / max(_2534, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2544 = k;\n        }\n        fa_shadow_want = ((max(zr - _2534, 0.0) * unit) * _2544) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2442;\n    }\n    float lit = 0.0;\n    int _2578 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2578; i_1++)\n    {\n        float _2597 = sqrt((float(i_1) + 0.5) / float(_2578)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2597));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2597 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2578);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3440 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3447;\n    if (!_3440)\n    {\n        _3447 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3447 = _3440;\n    }\n    if (_3447)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3460 = fa_light_texel(param);\n    float _3461 = _3460.x;\n    if (_3461 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3470 = int(_3461 + 0.5);\n    int param_1 = _3470;\n    vec4 _3474 = fa_light_texel(param_1);\n    int param_2 = _3470 + 1;\n    vec4 _3479 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3482 = _3474.y;\n    if (_3482 > 0.0)\n    {\n        float _3499 = 1.0 - smoothstep(0.75 * _3482, _3482, length(world - fa_shadows[27].xyz));\n        fade = _3499;\n        if (_3499 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3507 = _3474.x;\n    bool _3508 = _3507 > 2.5;\n    int face = 0;\n    bool _3512 = _3507 > 3.5;\n    bool _3524;\n    if (!_3512)\n    {\n        bool _3517 = !_3508;\n        bool _3523;\n        if (_3517)\n        {\n            _3523 = _3507 > 1.5;\n        }\n        else\n        {\n            _3523 = _3517;\n        }\n        _3524 = _3523;\n    }\n    else\n    {\n        _3524 = _3512;\n    }\n    if (_3524)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3538 = clamp(dot(n, l), 0.0, 1.0);\n    float _3544 = sqrt(1.0 - (_3538 * _3538));\n    int _3549 = int(_3474.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3508)\n    {\n        int param_4 = _3470 + 2;\n        vec4 _3568 = fa_light_texel(param_4);\n        int param_5 = (_3470 + 3) + face;\n        vec4 _3575 = fa_light_texel(param_5);\n        if (_3575.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3586 = world - lpos;\n        vec3 axis;\n        if (_3512)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3586;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3544;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3470 + 4;\n            vec3 _3616 = fa_light_texel(param_12).xyz;\n            int param_13 = _3470 + 5;\n            vec3 _3622 = fa_light_texel(param_13).xyz;\n            int param_14 = _3470 + 6;\n            vec3 _3628 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3586, _3616), dot(_3586, _3622), dot(_3586, _3628));\n            vec3 _3648 = vec3(dot(n, _3616), dot(n, _3622), dot(n, _3628));\n            axis = _3648;\n            dq = _3648 * _3544;\n        }\n        planes = _3568.xy;\n        bool _3658 = q.z < _3568.x;\n        bool _3667;\n        if (!_3658)\n        {\n            _3667 = q.z > planes.y;\n        }\n        else\n        {\n            _3667 = _3658;\n        }\n        bool _3680;\n        if (!_3667)\n        {\n            _3680 = abs(q.x) > (_3568.w * q.z);\n        }\n        else\n        {\n            _3680 = _3667;\n        }\n        bool _3693;\n        if (!_3680)\n        {\n            _3693 = abs(q.y) > (_3568.w * q.z);\n        }\n        else\n        {\n            _3693 = _3680;\n        }\n        if (_3693)\n        {\n            return 1.0;\n        }\n        float _3700 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3479.xy, min(sqrt(1.0 - (_3700 * _3700)) / max(abs(dot(n, _3586)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3575.xy, _3568.w, 0.0);\n        int _3773 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3568.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3479.z)), int(_3575.z + 0.5), 5);\n        own = _3773;\n        bool _3778 = (_3549 == 2) && (_3773 < 5);\n        wide = _3778;\n        tries = _3778 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3787 = (_3470 + 2) + (face * 6);\n        int param_15 = _3787;\n        int param_16 = _3787 + 1;\n        int param_17 = _3787 + 3;\n        vec4 _3801 = fa_light_texel(param_17);\n        int param_18 = _3787 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3787 + 5;\n        vec4 _3810 = fa_light_texel(param_19);\n        float _3822 = _3810.x * max(dot(_3801, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3839 = clamp(dot(n, _3801.xyz), -1.0, 1.0);\n        float _3858 = min(sqrt(1.0 - (_3839 * _3839)) / max(abs(dot(n, world - lpos)) / max(dot(_3801, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3861 = _3479.y;\n        float _3863;\n        if (_3861 > 0.0)\n        {\n            _3863 = _3861;\n        }\n        else\n        {\n            _3863 = 1.5 * _3822;\n        }\n        vec4 _3883 = vec4(world + (n * (_3863 * _3544)), 1.0);\n        float _3887 = dot(_3801, _3883);\n        if (_3887 < _3810.y)\n        {\n            return 1.0;\n        }\n        vec2 _3904 = vec2(dot(fa_light_texel(param_15), _3883), dot(fa_light_texel(param_16), _3883)) / vec2(_3887);\n        uv = _3904;\n        bool _3909 = _3904.x < rect.x;\n        bool _3918;\n        if (!_3909)\n        {\n            _3918 = uv.x > rect.z;\n        }\n        else\n        {\n            _3918 = _3909;\n        }\n        bool _3927;\n        if (!_3918)\n        {\n            _3927 = uv.y < rect.y;\n        }\n        else\n        {\n            _3927 = _3918;\n        }\n        bool _3936;\n        if (!_3927)\n        {\n            _3936 = uv.y > rect.w;\n        }\n        else\n        {\n            _3936 = _3927;\n        }\n        if (_3936)\n        {\n            return 1.0;\n        }\n        float _3942 = _3479.x;\n        float _3944;\n        if (_3942 > 0.0)\n        {\n            _3944 = _3942;\n        }\n        else\n        {\n            _3944 = 1.5 * _3822;\n        }\n        z = vec4(_3887 - (_3944 * (1.0 + (0.5 * _3858))), _3822, (_3822 * min(_3858, 3.0)) * 0.5, 0.0);\n        planes = _3810.yz;\n    }\n    float s = -1.0;\n    int _3984;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4016;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3508)\n        {\n            if (wide)\n            {\n                _3984 = min((own + 2), 5);\n            }\n            else\n            {\n                _3984 = own;\n            }\n            int param_20 = _3984;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4005 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4005;\n            if (_4005 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4016 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4016 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3549;\n        float param_37 = _3474.w;\n        float param_38 = _4016;\n        float _4059 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4059 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4059;\n        if (_3508)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4079;\n    if (s < 0.0)\n    {\n        _4079 = 1.0;\n    }\n    else\n    {\n        _4079 = mix(1.0, s, fade);\n    }\n    return _4079;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4977 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4983;\n    if (_4977)\n    {\n        _4983 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4983 = _4977;\n    }\n    bool _4989;\n    if (_4983)\n    {\n        _4989 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4989 = _4983;\n    }\n    if (_4989)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5001 = fa_light_texel(param);\n        float _5002 = _5001.z;\n        if (_5002 > 0.5)\n        {\n            traced = true;\n            float _5015 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5021 = ((0.00200000009499490261077880859375 * _5015) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5027 = vec4(world, 1.0);\n            float _5032 = dot(fa_mesh_fs_params[28], _5027);\n            if (_5032 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5049 = vec2(dot(fa_mesh_fs_params[26], _5027), dot(fa_mesh_fs_params[27], _5027)) / vec2(_5032);\n                float _5054 = (_5049.x * 0.5) + 0.5;\n                float _5058;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5058 = (_5049.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5058 = 0.5 - (_5049.y * 0.5);\n                }\n                bool _5074 = _5054 >= 0.0;\n                bool _5080;\n                if (_5074)\n                {\n                    _5080 = _5054 < 1.0;\n                }\n                else\n                {\n                    _5080 = _5074;\n                }\n                bool _5086;\n                if (_5080)\n                {\n                    _5086 = _5058 >= 0.0;\n                }\n                else\n                {\n                    _5086 = _5080;\n                }\n                bool _5092;\n                if (_5086)\n                {\n                    _5092 = _5058 < 1.0;\n                }\n                else\n                {\n                    _5092 = _5086;\n                }\n                if (_5092)\n                {\n                    ivec2 _5099 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5110 = clamp(ivec2(vec2(_5054, _5058) * fa_mesh_fs_params[24].zw), ivec2(0), _5099 - ivec2(1));\n                    float _5114;\n                    if (_5002 < 1.5)\n                    {\n                        _5114 = 1.0;\n                    }\n                    else\n                    {\n                        _5114 = (_5002 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5129 = texelFetch(fa_screen_tex_fa_shadow_smp, _5110, 0);\n                    bool _5132 = _5129.w > 0.5;\n                    bool _5142;\n                    if (_5132)\n                    {\n                        _5142 = abs(_5015 - _5129.x) <= _5021;\n                    }\n                    else\n                    {\n                        _5142 = _5132;\n                    }\n                    if (_5142)\n                    {\n                        best = mod(floor(_5129.z / _5114), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5110 + ivec2(-1);\n                        ivec2 param_2 = _5099;\n                        float param_3 = _5015;\n                        float param_4 = _5021;\n                        float param_5 = _5114;\n                        float param_6 = best;\n                        float _5167 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5167;\n                        ivec2 param_7 = _5110 + ivec2(0, -1);\n                        ivec2 param_8 = _5099;\n                        float param_9 = _5015;\n                        float param_10 = _5021;\n                        float param_11 = _5114;\n                        float param_12 = _5167;\n                        float _5182 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5182;\n                        ivec2 param_13 = _5110 + ivec2(1, -1);\n                        ivec2 param_14 = _5099;\n                        float param_15 = _5015;\n                        float param_16 = _5021;\n                        float param_17 = _5114;\n                        float param_18 = _5182;\n                        float _5197 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5197;\n                        ivec2 param_19 = _5110 + ivec2(-1, 0);\n                        ivec2 param_20 = _5099;\n                        float param_21 = _5015;\n                        float param_22 = _5021;\n                        float param_23 = _5114;\n                        float param_24 = _5197;\n                        float _5212 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5212;\n                        ivec2 param_25 = _5110 + ivec2(1, 0);\n                        ivec2 param_26 = _5099;\n                        float param_27 = _5015;\n                        float param_28 = _5021;\n                        float param_29 = _5114;\n                        float param_30 = _5212;\n                        float _5227 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5227;\n                        ivec2 param_31 = _5110 + ivec2(-1, 1);\n                        ivec2 param_32 = _5099;\n                        float param_33 = _5015;\n                        float param_34 = _5021;\n                        float param_35 = _5114;\n                        float param_36 = _5227;\n                        float _5242 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5242;\n                        ivec2 param_37 = _5110 + ivec2(0, 1);\n                        ivec2 param_38 = _5099;\n                        float param_39 = _5015;\n                        float param_40 = _5021;\n                        float param_41 = _5114;\n                        float param_42 = _5242;\n                        float _5257 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5257;\n                        ivec2 param_43 = _5110 + ivec2(1);\n                        ivec2 param_44 = _5099;\n                        float param_45 = _5015;\n                        float param_46 = _5021;\n                        float param_47 = _5114;\n                        float param_48 = _5257;\n                        float _5272 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5272;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5275 = !traced;\n    bool _5282;\n    if (!_5275)\n    {\n        _5282 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5282 = _5275;\n    }\n    if (_5282)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5295 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5295;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2327;\n    if (i == 0)\n    {\n        _2327 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2345;\n        if (i == 1)\n        {\n            _2345 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2353;\n            if (i == 2)\n            {\n                _2353 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2353 = fa_shadows[24].w;\n            }\n            _2345 = _2353;\n        }\n        _2327 = _2345;\n    }\n    return _2327;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2643 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2648 = clamp(dot(n, l), 0.0, 1.0);\n    float _2654 = sqrt(1.0 - (_2648 * _2648));\n    float _2662 = min(_2654 / max(_2648, 0.20000000298023223876953125), 4.0);\n    float _2667;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2667 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2667 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2692 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2667 * _2654)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2692.xy;\n    z = vec4(0.0);\n    float _2700 = _2692.x;\n    bool _2703 = _2700 < rect.x;\n    bool _2712;\n    if (!_2703)\n    {\n        _2712 = _2700 > rect.z;\n    }\n    else\n    {\n        _2712 = _2703;\n    }\n    bool _2721;\n    if (!_2712)\n    {\n        _2721 = _2692.y < rect.y;\n    }\n    else\n    {\n        _2721 = _2712;\n    }\n    bool _2730;\n    if (!_2721)\n    {\n        _2730 = _2692.y > rect.w;\n    }\n    else\n    {\n        _2730 = _2721;\n    }\n    bool _2737;\n    if (!_2730)\n    {\n        _2737 = _2692.z > 1.0;\n    }\n    else\n    {\n        _2737 = _2730;\n    }\n    if (_2737)\n    {\n        return false;\n    }\n    float _2746;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2746 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2746 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2692.z - ((_2746 * (1.0 + (0.5 * _2662))) / _2643), fa_shadows[ci * 1 + 20].x, _2643, ((fa_shadows[ci * 1 + 20].x * min(_2662, 3.0)) * 0.5) / _2643);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2796 = fa_vsm_texel(param);\n    int _2799 = entry & 3;\n    float _2802;\n    if (_2799 == 0)\n    {\n        _2802 = _2796.x;\n    }\n    else\n    {\n        float _2810;\n        if (_2799 == 1)\n        {\n            _2810 = _2796.y;\n        }\n        else\n        {\n            float _2818;\n            if (_2799 == 2)\n            {\n                _2818 = _2796.z;\n            }\n            else\n            {\n                _2818 = _2796.w;\n            }\n            _2810 = _2818;\n        }\n        _2802 = _2810;\n    }\n    return _2802;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2845 = 0.125 * exp2(float(level));\n    float _2851 = exp2(float(got - level));\n    float _2874 = _2845 * _2851;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2845)) + vec2(0.5))) / vec2(_2851)) * _2874), _2874, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2893 = 0.125 * exp2(float(level));\n    vec2 _2902 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2893));\n    float _2904 = _2902.x;\n    bool _2905 = _2904 < 0.0;\n    bool _2912;\n    if (!_2905)\n    {\n        _2912 = _2902.y < 0.0;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    bool _2919;\n    if (!_2912)\n    {\n        _2919 = _2904 >= 64.0;\n    }\n    else\n    {\n        _2919 = _2912;\n    }\n    bool _2926;\n    if (!_2919)\n    {\n        _2926 = _2902.y >= 64.0;\n    }\n    else\n    {\n        _2926 = _2919;\n    }\n    if (_2926)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2942 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2902)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2942.y * 64) + _2942.x;\n    float _2954 = fa_vsm_entry(param, param_1);\n    if (_2954 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2966 = (int(_2954 + 0.5) >> 14) & 15;\n    if (_2966 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2966;\n        vec2 param_4 = _2902;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2954);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2902 * _2893), _2893, _2954);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3003 = int(found.w + 0.5);\n    int _3011 = (_3003 & 16383) - 1;\n    int _3017 = int(fa_shadows[44].w + 0.5);\n    float _3021 = found.z * 0.0078125;\n    float _3026;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3026 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3026 = found.z * 0.01171875;\n    }\n    float _3039 = _3026 * b.z;\n    int _3065 = _3011 / _3017;\n    vec2 _3076 = vec2(float(_3011 - (_3065 * _3017)), float(_3065)) * 136.0;\n    uv = ((_3076 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3039)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3076 + vec2(0.5)) / fa_shadows[46].xy, (_3076 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3110 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3115;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3115 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3115 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3039)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3115 * (1.0 + (0.5 * b.w))) / _3110), _3021, _3110, ((_3021 * min(b.w, 3.0)) * 0.5) / _3110);\n    fa_vsm_fresh = float(_3003 >> 18);\n    return (_3003 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4099 = int(fa_shadows[25].x + 0.5);\n    if (_4099 < 1)\n    {\n        return 1.0;\n    }\n    bool _4108 = fa_shadows[29].y > 0.5;\n    float _4118 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4121;\n    if (_4108)\n    {\n        _4121 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4099 - 1;\n        _4121 = fa_shadow_split_at(param);\n    }\n    if (_4118 > _4121)\n    {\n        return 1.0;\n    }\n    int _4143 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4108)\n    {\n        int _4160 = int(fa_shadows[45].w + 0.5);\n        float _4175 = log2(max(((fa_shadows[45].x * _4118) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4180 = clamp(int(floor(_4175)), 0, _4160);\n        own = _4180;\n        if (((fa_shadows[25].y > 0.0) && (_4175 > 0.0)) && (_4180 < _4160))\n        {\n            t = clamp((fract(_4175) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4205 = (_4143 == 2) && (own < _4160);\n        wide = _4205;\n        int _4207;\n        if (_4205)\n        {\n            _4207 = min((own + 2), _4160);\n        }\n        else\n        {\n            _4207 = own;\n        }\n        m = _4207;\n        end = _4160 + 1;\n        tries = _4160 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4223 = _4099 > 1;\n        bool _4230;\n        if (_4223)\n        {\n            _4230 = _4118 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4230 = _4223;\n        }\n        if (_4230)\n        {\n            m = 1;\n        }\n        bool _4234 = _4099 > 2;\n        bool _4241;\n        if (_4234)\n        {\n            _4241 = _4118 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4241 = _4234;\n        }\n        if (_4241)\n        {\n            m = 2;\n        }\n        bool _4245 = _4099 > 3;\n        bool _4252;\n        if (_4245)\n        {\n            _4252 = _4118 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4252 = _4245;\n        }\n        if (_4252)\n        {\n            m = 3;\n        }\n        int _4256 = min(_4099, 4);\n        end = _4256;\n        tries = _4256;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4108)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4292 = clamp(dot(n, l), 0.0, 1.0);\n        float _4298 = sqrt(1.0 - (_4292 * _4292));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4298, min(_4298 / max(_4292, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4391;\n    int _4462;\n    float _4490;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4108)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4345 = fa_vsm_page_at(param_1, param_2);\n            float _4347 = _4345.w;\n            bool _4348 = _4347 >= 0.0;\n            has = _4348;\n            none = (_4347 > (-1.5)) && (!_4348);\n            if (_4348)\n            {\n                vec4 param_3 = _4345;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4368 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4368;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4384 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4384;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4391 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4391 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4143;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4391;\n            float _4433 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4433;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4462 = end;\n            }\n            else\n            {\n                _4462 = m + 1;\n            }\n            m = _4462;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4108)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4490 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4490 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4509 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4490, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4118 - (fa_shadow_split_at(param_29) - _4509)) / _4509, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4108)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4108)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4558 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4118 - (fa_shadows[24].x - _4558)) / _4558, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4579;\n        if ((found + 1) < _4099)\n        {\n            _4579 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4579 = 1.0;\n        }\n        s = mix(s, _4579, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4751 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4757;\n    if (_4751)\n    {\n        _4757 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4757 = _4751;\n    }\n    if (_4757)\n    {\n        float _4771 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4779 = vec4(fa_world_pos, 1.0);\n        float _4785 = dot(fa_mesh_fs_params[28], _4779);\n        if (_4785 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4804 = vec2(dot(fa_mesh_fs_params[26], _4779), dot(fa_mesh_fs_params[27], _4779)) / vec2(_4785);\n            float _4809 = (_4804.x * 0.5) + 0.5;\n            float _4813;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4813 = (_4804.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4813 = 0.5 - (_4804.y * 0.5);\n            }\n            bool _4829 = _4809 >= 0.0;\n            bool _4835;\n            if (_4829)\n            {\n                _4835 = _4809 < 1.0;\n            }\n            else\n            {\n                _4835 = _4829;\n            }\n            bool _4841;\n            if (_4835)\n            {\n                _4841 = _4813 >= 0.0;\n            }\n            else\n            {\n                _4841 = _4835;\n            }\n            bool _4847;\n            if (_4841)\n            {\n                _4847 = _4813 < 1.0;\n            }\n            else\n            {\n                _4847 = _4841;\n            }\n            if (_4847)\n            {\n                vec4 _4872 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4809, _4813) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4875 = _4872.w > 0.5;\n                bool _4891;\n                if (_4875)\n                {\n                    _4891 = abs(_4771 - _4872.x) <= (((0.00200000009499490261077880859375 * _4771) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4891 = _4875;\n                }\n                if (_4891)\n                {\n                    rt_hit = true;\n                    rt_vis = _4872.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4898 = !rt_hit;\n    bool _4905;\n    if (!_4898)\n    {\n        _4905 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4905 = _4898;\n    }\n    if (_4905)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4914 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4914;\n    }\n    if (rt_hit)\n    {\n        float _4921;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4921 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4921 = rt_vis;\n        }\n        return _4921;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5657 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5664;\n    if (!_5657)\n    {\n        _5664 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5664 = _5657;\n    }\n    if (_5664)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5677 = fa_light_texel(param);\n    float _5678 = _5677.y;\n    float len = _5678;\n    if (_5678 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5688 = fa_mesh_fs_params[65].x > 0.0;\n    bool _5696;\n    if (_5688)\n    {\n        _5696 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _5696 = _5688;\n    }\n    vec4 _5697;\n    if (_5696)\n    {\n        _5697 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _5697 = fa_mesh_fs_params[0];\n    }\n    float _5708 = length(world - _5697.xyz);\n    float _5717 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5708);\n    if (_5717 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5723 = len;\n    float _5726 = min(_5723, 0.89999997615814208984375 * dist);\n    len = _5726;\n    float _5732 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5708);\n    float _5737 = _5732 + (0.5 * _5726);\n    vec3 _5743 = world + (gn * _5732);\n    float _5745 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5806;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5760 = (float(k) + _5745) * 0.083333335816860198974609375;\n        vec3 _5768 = _5743 + (l * (_5760 * len));\n        vec4 _5774 = vec4(_5768, 1.0);\n        float _5779 = dot(fa_mesh_fs_params[28], _5774);\n        if (_5779 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5797 = vec2(dot(fa_mesh_fs_params[26], _5774), dot(fa_mesh_fs_params[27], _5774)) / vec2(_5779);\n        float _5801 = _5797.x * 0.5;\n        float _5802 = _5801 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5806 = (_5797.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5806 = 0.5 - (_5797.y * 0.5);\n        }\n        bool _5822 = _5802 < 0.0;\n        bool _5829;\n        if (!_5822)\n        {\n            _5829 = _5802 >= 1.0;\n        }\n        else\n        {\n            _5829 = _5822;\n        }\n        bool _5836;\n        if (!_5829)\n        {\n            _5836 = _5806 < 0.0;\n        }\n        else\n        {\n            _5836 = _5829;\n        }\n        bool _5843;\n        if (!_5836)\n        {\n            _5843 = _5806 >= 1.0;\n        }\n        else\n        {\n            _5843 = _5836;\n        }\n        if (_5843)\n        {\n            break;\n        }\n        vec4 _5867 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5802, _5806) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5867.w < 0.5)\n        {\n            continue;\n        }\n        float _5885 = (dot(fa_mesh_fs_params[29].xyz, _5768) + fa_mesh_fs_params[29].w) - _5867.x;\n        if ((_5885 > _5732) && (_5885 < _5737))\n        {\n            occ = max(occ, (1.0 - (_5760 * _5760)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5802, 0.5 - _5801), min(_5806, 1.0 - _5806))));\n        }\n    }\n    return 1.0 - (occ * _5717);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6017 = fa_baked_keep(param);\n    if (_6017 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6043 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10081 = _6043.color;\n    float _10082 = _6043.attenuation;\n    float _10083 = _6043.shadow;\n    bool _6047 = shadow_always || fa_light_is_area;\n    bool _6054;\n    if (!_6047)\n    {\n        _6054 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6054 = _6047;\n    }\n    bool _6063;\n    if (!_6054)\n    {\n        _6063 = dot(seen, _6043.direction) > 0.0;\n    }\n    else\n    {\n        _6063 = _6054;\n    }\n    bool _6072;\n    if (!_6063)\n    {\n        _6072 = dot(coat, _6043.direction) > 0.0;\n    }\n    else\n    {\n        _6072 = _6063;\n    }\n    bool _6079;\n    if (_6072)\n    {\n        _6079 = _6043.type == 0;\n    }\n    else\n    {\n        _6079 = _6072;\n    }\n    if (_6079 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6043.direction;\n        float _6090 = fa_shadow_factor(param_5, param_6);\n        _10083 = _6090;\n        _10081 *= _6090;\n    }\n    else\n    {\n        bool _6105;\n        if (_6072)\n        {\n            _6105 = _6043.type != 0;\n        }\n        else\n        {\n            _6105 = _6072;\n        }\n        bool _6111;\n        if (_6105)\n        {\n            _6111 = _10082 > 0.0;\n        }\n        else\n        {\n            _6111 = _6105;\n        }\n        if (_6111)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6043.direction;\n            float _6130 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10083 = _6130;\n            _10081 *= _6130;\n        }\n    }\n    bool _6144;\n    if (_6072)\n    {\n        _6144 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6144 = _6072;\n    }\n    bool _6150;\n    if (_6144)\n    {\n        _6150 = _10082 > 0.0;\n    }\n    else\n    {\n        _6150 = _6144;\n    }\n    if (_6150)\n    {\n        float _6157;\n        if (_6043.type == 0)\n        {\n            _6157 = 1000000000.0;\n        }\n        else\n        {\n            _6157 = _6043._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6043.direction;\n        float param_18 = _6157;\n        float _6175 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10083 *= _6175;\n        _10081 *= _6175;\n    }\n    float _6188 = _10082;\n    float _6189 = _6188 * _6017;\n    _10082 = _6189;\n    vec3 _6193 = _10081;\n    vec3 _6194 = _6193 * _6017;\n    _10081 = _6194;\n    return LightSample(_6043.direction, _6194, _6189, _10083, _6043._distance, _6043.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4623 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4626;\n            if (_4623 == 0)\n            {\n                _4626 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4634;\n                if (_4623 == 1)\n                {\n                    _4634 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4642;\n                    if (_4623 == 2)\n                    {\n                        _4642 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4650;\n                        if (_4623 == 3)\n                        {\n                            _4650 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4660 = bvec3(_4623 == 4);\n                            _4650 = vec3(_4660.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4660.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4660.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4642 = _4650;\n                    }\n                    _4634 = _4642;\n                }\n                _4626 = _4634;\n            }\n            paint = mix(_4626, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4682 = int(fa_shadows[25].x + 0.5);\n    float _4692 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4695 = _4682 > 0;\n    bool _4704;\n    if (_4695)\n    {\n        int param = _4682 - 1;\n        _4704 = _4692 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4704 = _4695;\n    }\n    if (_4704)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4708 = _4682 > 1;\n        bool _4715;\n        if (_4708)\n        {\n            _4715 = _4692 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4715 = _4708;\n        }\n        if (_4715)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4719 = _4682 > 2;\n        bool _4726;\n        if (_4719)\n        {\n            _4726 = _4692 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4726 = _4719;\n        }\n        if (_4726)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4730 = _4682 > 3;\n        bool _4737;\n        if (_4730)\n        {\n            _4737 = _4692 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4737 = _4730;\n        }\n        if (_4737)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _8978 = int(fa_pv_info.x + 0.5);\n    vec3 _8982;\n    if (_8978 == 0)\n    {\n        _8982 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _8989;\n        if (_8978 == 1)\n        {\n            _8989 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _8999 = bvec3(_8978 == 2);\n            _8989 = vec3(_8999.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _8999.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _8999.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _8982 = _8989;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _8982 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6274 = ivec2(frag) & ivec2(3);\n    int _6277 = _6274.x;\n    int _6280 = _6274.y;\n    int _6281 = _6280 & 1;\n    int _6294 = _6280 >> 1;\n    return (float((4 * ((2 * ((_6277 & 1) ^ _6281)) + _6281)) + ((2 * ((_6277 >> 1) ^ _6294)) + _6294)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6317 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6317)\n    {\n        vec3 param = c;\n        vec3 _6322 = fa_linear_to_srgb(param);\n        c = _6322;\n    }\n    float _6327 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6332;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _6342;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _6342 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _6342 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6342, 0.0);\n        _6332 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6332 = 0.5;\n    }\n    c = floor((c * _6327) + vec3(_6332)) / vec3(_6327);\n    if (_6317)\n    {\n        vec3 param_2 = c;\n        vec3 _6372 = fa_srgb_to_linear(param_2);\n        c = _6372;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _9784 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9784 = -_9784;\n    }\n    vec2 param = fa_uv;\n    vec2 _9232 = fa_retro_uv(param);\n    bool _9239 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9247;\n    if (_9239)\n    {\n        _9247 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9247 = _9239;\n    }\n    vec4 _9248;\n    if (_9247)\n    {\n        _9248 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9248 = fa_mesh_fs_params[0];\n    }\n    vec3 _9260 = normalize(_9248.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9784, fa_world_tangent, _9232, fa_vertex_color, _9260, gl_FrontFacing);\n    Surface _9268 = fa_standard_surface(param_2);\n    vec3 _9823 = _9268.albedo;\n    float _9824 = _9268.alpha;\n    vec3 _9825 = _9268.normal;\n    float _9826 = _9268.metallic;\n    float _9827 = _9268.roughness;\n    float _9828 = _9268.occlusion;\n    vec3 _9829 = _9268.emission;\n    float _9830 = _9268.clearcoat;\n    float _9831 = _9268.clearcoat_roughness;\n    vec3 _9832 = _9268.sheen_color;\n    float _9833 = _9268.sheen_roughness;\n    float _9834 = _9268.anisotropy;\n    float _9835 = _9268.anisotropy_rotation;\n    float _9836 = _9268.specular;\n    float _9837 = _9268.ior;\n    vec3 _9838 = _9268.specular_color;\n    float _9839 = _9268.transmission;\n    float _9840 = _9268.thickness;\n    vec3 _9841 = _9268.attenuation_color;\n    float _9842 = _9268.attenuation_distance;\n    float _9843 = _9268.hair;\n    float _9844 = _9268.hair_shift;\n    float _9845 = _9268.hair_secondary_shift;\n    vec3 _9846 = _9268.hair_secondary_color;\n    float _9847 = _9268.hair_wrap;\n    vec2 _9848 = _9268.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _9784, fa_world_tangent, _9232, fa_vertex_color, _9260, gl_FrontFacing);\n    Surface param_4 = _9268;\n    surface(param_3, param_4);\n    _9823 = param_4.albedo;\n    _9824 = param_4.alpha;\n    _9825 = param_4.normal;\n    _9826 = param_4.metallic;\n    _9827 = param_4.roughness;\n    _9828 = param_4.occlusion;\n    _9829 = param_4.emission;\n    _9830 = param_4.clearcoat;\n    _9831 = param_4.clearcoat_roughness;\n    _9832 = param_4.sheen_color;\n    _9833 = param_4.sheen_roughness;\n    _9834 = param_4.anisotropy;\n    _9835 = param_4.anisotropy_rotation;\n    _9836 = param_4.specular;\n    _9837 = param_4.ior;\n    _9838 = param_4.specular_color;\n    _9839 = param_4.transmission;\n    _9840 = param_4.thickness;\n    _9841 = param_4.attenuation_color;\n    _9842 = param_4.attenuation_distance;\n    _9843 = param_4.hair;\n    _9844 = param_4.hair_shift;\n    _9845 = param_4.hair_secondary_shift;\n    _9846 = param_4.hair_secondary_color;\n    _9847 = param_4.hair_wrap;\n    _9848 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _9784;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9823 = param_7;\n    _9825 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_9823, _9824, _9825, _9826, _9827, _9828, _9829, _9830, _9831, _9832, _9833, _9834, _9835, _9836, _9837, _9838, _9839, _9840, _9841, _9842, _9843, _9844, _9845, _9846, _9847, _9848);\n        vec3 param_10 = _9784;\n        fa_apply_weather(param_9, param_10);\n        _9823 = param_9.albedo;\n        _9824 = param_9.alpha;\n        _9825 = param_9.normal;\n        _9826 = param_9.metallic;\n        _9827 = param_9.roughness;\n        _9828 = param_9.occlusion;\n        _9829 = param_9.emission;\n        _9830 = param_9.clearcoat;\n        _9831 = param_9.clearcoat_roughness;\n        _9832 = param_9.sheen_color;\n        _9833 = param_9.sheen_roughness;\n        _9834 = param_9.anisotropy;\n        _9835 = param_9.anisotropy_rotation;\n        _9836 = param_9.specular;\n        _9837 = param_9.ior;\n        _9838 = param_9.specular_color;\n        _9839 = param_9.transmission;\n        _9840 = param_9.thickness;\n        _9841 = param_9.attenuation_color;\n        _9842 = param_9.attenuation_distance;\n        _9843 = param_9.hair;\n        _9844 = param_9.hair_shift;\n        _9845 = param_9.hair_secondary_shift;\n        _9846 = param_9.hair_secondary_color;\n        _9847 = param_9.hair_wrap;\n        _9848 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9823;\n    }\n    else\n    {\n        vec3 _9319 = _9825;\n        vec3 _9320 = normalize(_9319);\n        bool _9326 = fa_mesh_fs_params[53].z > 0.5;\n        bool _9332;\n        if (_9326)\n        {\n            _9332 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _9332 = _9326;\n        }\n        if (_9332)\n        {\n            vec3 param_11 = _9320;\n            vec3 param_12 = _9260;\n            fa_pv_apply(param_11, param_12);\n        }\n        _9825 = _9320;\n        vec3 param_13 = _9320;\n        SurfaceInput param_14 = SurfaceInput(fa_world_pos, _9784, fa_world_tangent, _9232, fa_vertex_color, _9260, gl_FrontFacing);\n        Surface param_15 = Surface(_9823, _9824, _9825, _9826, _9827, _9828, _9829, _9830, _9831, _9832, _9833, _9834, _9835, _9836, _9837, _9838, _9839, _9840, _9841, _9842, _9843, _9844, _9845, _9846, _9847, _9848);\n        vec3 param_16 = fa_indirect_diffuse(param_13);\n        vec3 lit = ambient(param_14, param_15, param_16);\n        int _9355 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9355; ln++)\n        {\n            int param_17 = ln;\n            int _9368 = fa_cl_light(param_17);\n            int param_18 = _9368;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9368;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _9784;\n            vec3 param_22 = _9784;\n            vec3 param_23 = _9784;\n            bool param_24 = true;\n            LightSample _9389 = fa_light_shadowed(param_19, param_20, param_21, param_22, param_23, param_24);\n            SurfaceInput param_25 = SurfaceInput(fa_world_pos, _9784, fa_world_tangent, _9232, fa_vertex_color, _9260, gl_FrontFacing);\n            Surface param_26 = Surface(_9823, _9824, _9825, _9826, _9827, _9828, _9829, _9830, _9831, _9832, _9833, _9834, _9835, _9836, _9837, _9838, _9839, _9840, _9841, _9842, _9843, _9844, _9845, _9846, _9847, _9848);\n            LightSample param_27 = _9389;\n            lit += light(param_25, param_26, param_27);\n        }\n        result = lit;\n    }\n    vec3 _9404 = result;\n    vec3 _9405 = _9404 + _9829;\n    result = _9405;\n    vec3 param_28 = _9405;\n    vec3 param_29 = fa_world_pos;\n    vec3 _9411 = fa_shadow_debug(param_28, param_29);\n    result = _9411;\n    vec3 param_30 = _9411;\n    result = fa_pv_debug(param_30);\n    bool _9417 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9424;\n    if (!_9417)\n    {\n        _9424 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9424 = _9417;\n    }\n    if (_9424)\n    {\n        bool _9440;\n        if (_9239)\n        {\n            _9440 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9440 = _9239;\n        }\n        vec4 _9441;\n        if (_9440)\n        {\n            _9441 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _9441 = fa_mesh_fs_params[0];\n        }\n        vec3 _9451 = fa_world_pos - _9441.xyz;\n        float _9457 = dot(_9451, fa_mesh_fs_params[9].xyz);\n        bool _9461 = fa_mesh_fs_params[9].w > 0.5;\n        float _9462;\n        if (_9461)\n        {\n            _9462 = _9457;\n        }\n        else\n        {\n            _9462 = length(_9451);\n        }\n        float _9474 = _9462 - fa_mesh_fs_params[8].x;\n        if (_9474 > 0.0)\n        {\n            float _9483 = fa_mesh_fs_params[7].w * _9474;\n            float tau = _9483 * _9483;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9499;\n                if (_9461)\n                {\n                    _9499 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9457);\n                }\n                else\n                {\n                    bool _9519;\n                    if (_9239)\n                    {\n                        _9519 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _9519 = _9239;\n                    }\n                    vec4 _9520;\n                    if (_9519)\n                    {\n                        _9520 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _9520 = fa_mesh_fs_params[0];\n                    }\n                    _9499 = _9520.y;\n                }\n                float _9539 = mix(_9499, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9462, 0.0, 1.0));\n                float _9543 = fa_world_pos.y - _9539;\n                float _9548 = _9539 - fa_mesh_fs_params[8].z;\n                float _9553 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9556 = _9548 <= 0.0;\n                bool _9557 = !_9556;\n                bool _9563;\n                if (_9557)\n                {\n                    _9563 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9563 = _9556;\n                }\n                float _9564;\n                if (_9563)\n                {\n                    _9564 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9564 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9548, 80.0));\n                }\n                bool _9591;\n                if (_9557)\n                {\n                    _9591 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9591 = _9556;\n                }\n                float _9592;\n                if (_9591)\n                {\n                    _9592 = fa_mesh_fs_params[8].y * _9548;\n                }\n                else\n                {\n                    _9592 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9548, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9617 = _9553 <= 0.0;\n                bool _9624;\n                if (!_9617)\n                {\n                    _9624 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9624 = _9617;\n                }\n                float _9625;\n                if (_9624)\n                {\n                    _9625 = fa_mesh_fs_params[8].y * _9553;\n                }\n                else\n                {\n                    _9625 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9553, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9652;\n                if (abs(_9543) < 0.001000000047497451305389404296875)\n                {\n                    _9652 = _9564;\n                }\n                else\n                {\n                    _9652 = (_9625 - _9592) / _9543;\n                }\n                tau += (_9474 * max(_9652, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9462 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_31 = result;\n        vec3 _9722 = fa_retro_depth(param_31);\n        result = _9722;\n    }\n    fa_frag_color = vec4(result, _9824);\n}\n\n",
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
            "inst_name": "_652",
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
            "inst_name": "_2339",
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
            "inst_name": "_652",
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
            "inst_name": "_2339",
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
            "inst_name": "_652",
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
            "inst_name": "_2339",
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
            "inst_name": "_652",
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
            "inst_name": "_2339",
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
