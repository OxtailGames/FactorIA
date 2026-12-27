{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[67];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6400;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _6400 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6400 = uv;\n    }\n    return _6400;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1613 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1620;\n    if (!_1613)\n    {\n        _1620 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1620 = _1613;\n    }\n    bool _1628;\n    if (!_1620)\n    {\n        _1628 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1628 = _1620;\n    }\n    bool _1635;\n    if (!_1628)\n    {\n        _1635 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1635 = _1628;\n    }\n    bool _1642;\n    if (!_1635)\n    {\n        _1642 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1642 = _1635;\n    }\n    if (_1642)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1652 = vec4(world_pos, 1.0);\n    float _1658 = dot(fa_mesh_fs_params[16], _1652);\n    if (!(_1658 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1680 = vec2(dot(fa_mesh_fs_params[14], _1652), dot(fa_mesh_fs_params[15], _1652)) / vec2(_1658);\n    int _1684 = int(fa_mesh_fs_params[18].x);\n    int _1688 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1688) + clamp(int(floor(((_1680.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1688 - 1)) * _1684)) + clamp(int(floor(((_1680.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1684 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1764 = fa_cluster_texel(param);\n    return ivec2(int(_1764.x), int(_1764.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6100 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6103 = fwidth(_6100);\n    bool _6106 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6113;\n    if (!_6106)\n    {\n        _6113 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6113 = _6106;\n    }\n    if (_6113)\n    {\n        fa_rt_slope = min(1.5 * _6103, 0.100000001490116119384765625 * _6100);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6128 = fa_cluster_lookup(param);\n    fa_cl_slot = _6128.x;\n    fa_cl_local = _6128.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6384 = fa_linear_to_srgb(param);\n        c = _6384;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6392 = fa_srgb_to_linear(param_1);\n            c = _6392;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _485;\n    if (i.front_facing)\n    {\n        _485 = i.world_normal;\n    }\n    else\n    {\n        _485 = -i.world_normal;\n    }\n    vec3 _509 = normalize(i.world_tangent.xyz - (_485 * dot(_485, i.world_tangent.xyz)));\n    vec3 _536 = normalize(((_509 * m.x) + ((cross(_485, _509) * i.world_tangent.w) * m.y)) + (_485 * m.z));\n    vec3 _539;\n    if (i.front_facing)\n    {\n        _539 = _536;\n    }\n    else\n    {\n        _539 = -_536;\n    }\n    return _539;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6546 = fa_tex_fix(param_2, param_3);\n    vec4 _10749 = base_t;\n    _10749.x = _6546.x;\n    _10749.y = _6546.y;\n    _10749.z = _6546.z;\n    base_t = _10749;\n    vec4 _6560 = (_10749 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10485 = i.world_normal;\n    vec2 _10508 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6595 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6595 * 2.0) - vec3(1.0);\n        bool _6602 = fa_mesh_fs_params[58].w > 0.5;\n        bool _6609;\n        if (_6602)\n        {\n            _6609 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _6609 = _6602;\n        }\n        if (_6609)\n        {\n            _10508 = m.xy;\n        }\n        else\n        {\n            vec3 _6618 = m;\n            vec2 _6620 = _6618.xy * fa_mesh_fs_params[6].x;\n            vec3 _10757 = _6618;\n            _10757.x = _6620.x;\n            _10757.y = _6620.y;\n            m = _10757;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10757;\n            _10485 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6650 = fa_tex_fix(param_12, param_13);\n    vec4 _10760 = mrt;\n    _10760.x = _6650.x;\n    _10760.y = _6650.y;\n    _10760.z = _6650.z;\n    mrt = _10760;\n    vec4 _6680 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6680.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6691 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6723 = fa_tex_fix(param_20, param_21);\n    float _10490 = fa_mesh_fs_params[20].x;\n    float _10491 = fa_mesh_fs_params[20].y;\n    float _10494 = fa_mesh_fs_params[20].z;\n    float _10493 = fa_mesh_fs_params[21].w;\n    float _10496 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10490 *= _6691.y;\n            _10491 *= _6691.z;\n            _10493 *= _6680.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10494 *= mrt.x;\n            _10496 *= mrt.w;\n        }\n    }\n    return Surface(_6560.xyz, _6560.w, _10485, clamp(fa_mesh_fs_params[5].x * _6650.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6650.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6691.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6723), _10490, _10491, fa_mesh_fs_params[21].xyz, _10493, _10494, fa_mesh_fs_params[20].w, _10496, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _10508);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1844 = rect.zw - rect.xy;\n    vec2 _1848 = _1844 * atlas;\n    vec2 _1852 = ddx * _1848;\n    vec2 _1856 = ddy * _1848;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1844), clamp(0.5 * log2(max(max(dot(_1852, _1852), dot(_1856, _1856)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1889 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1896;\n    if (!_1889)\n    {\n        _1896 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1896 = _1889;\n    }\n    if (_1896)\n    {\n        return;\n    }\n    vec3 _1902 = dFdx(world_pos);\n    vec3 _1905 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1909 = fa_cluster_texel(param);\n    int _1913 = int(_1909.w);\n    if (_1913 < 1)\n    {\n        return;\n    }\n    int _1923 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1923;\n    vec4 _1927 = fa_light_texel(param_1);\n    vec2 _1930 = _1927.yz;\n    int _1934 = int(_1927.w);\n    int param_2 = _1923 + 1;\n    vec4 _1939 = fa_light_texel(param_2);\n    float _1940 = _1939.x;\n    int _1946 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1950 = int(_1909.z);\n    vec3 _2215;\n    for (int k = 0; k < _1913; k++)\n    {\n        int _1963 = _1950 + k;\n        int param_3 = _1934 + (_1963 >> 2);\n        int _1980 = (_1923 + 2) + (int(fa_light_texel(param_3)[_1963 & 3]) * 7);\n        int param_4 = _1980 + 6;\n        vec4 _1985 = fa_light_texel(param_4);\n        if (((int(_1985.w + 0.5) >> _1946) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1980;\n        vec4 _2000 = fa_light_texel(param_5);\n        int param_6 = _1980 + 1;\n        vec4 _2005 = fa_light_texel(param_6);\n        int param_7 = _1980 + 2;\n        vec4 _2010 = fa_light_texel(param_7);\n        vec3 _2013 = _2000.xyz;\n        float _2018 = dot(_2013, world_pos) + _2000.w;\n        vec3 _2020 = _2005.xyz;\n        float _2025 = dot(_2020, world_pos) + _2005.w;\n        vec3 _2027 = _2010.xyz;\n        float _2032 = dot(_2027, world_pos) + _2010.w;\n        bool _2037 = abs(_2018) > 0.5;\n        bool _2045;\n        if (!_2037)\n        {\n            _2045 = abs(_2025) > 0.5;\n        }\n        else\n        {\n            _2045 = _2037;\n        }\n        bool _2053;\n        if (!_2045)\n        {\n            _2053 = abs(_2032) > 0.5;\n        }\n        else\n        {\n            _2053 = _2045;\n        }\n        if (_2053)\n        {\n            continue;\n        }\n        float _2068 = clamp(dot(geo_normal, normalize(_2027)) * _1985.z, 0.0, 1.0);\n        if (_2068 <= 0.0)\n        {\n            continue;\n        }\n        float _2088 = (clamp((0.5 - abs(_2032)) * 10.0, 0.0, 1.0) * _2068) * _1985.x;\n        vec2 _2096 = vec2(_2018 + 0.5, 0.5 - _2025);\n        vec2 _2106 = vec2(dot(_2013, _1902), dot(_2020, _1902));\n        vec2 _2116 = vec2(dot(_2013, _1905), dot(_2020, _1905));\n        int param_8 = _1980 + 5;\n        vec4 _2121 = fa_light_texel(param_8);\n        int param_9 = _1980 + 3;\n        vec4 _2126 = fa_light_texel(param_9);\n        int param_10 = _1980 + 4;\n        vec4 _2131 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2121.xyz;\n        bool _2141 = _2126.z > _2126.x;\n        if (_2141)\n        {\n            vec4 param_11 = _2126;\n            vec2 param_12 = _2096;\n            vec2 param_13 = _1930;\n            vec2 param_14 = _2106;\n            vec2 param_15 = _2116;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1940 > 0.5) && (_1940 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2167 = fa_dc_to_linear(param_16);\n                vec4 _10586 = tx;\n                _10586.x = _2167.x;\n                _10586.y = _2167.y;\n                _10586.z = _2167.z;\n                tx = _10586;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2088 * tex_a) * _2121.w, 0.0, 1.0)));\n        if (_2131.z > _2131.x)\n        {\n            vec4 param_17 = _2131;\n            vec2 param_18 = _2096;\n            vec2 param_19 = _1930;\n            vec2 param_20 = _2106;\n            vec2 param_21 = _2116;\n            vec4 _2211 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1940 > 1.5)\n            {\n                vec3 param_22 = _2211.xyz;\n                vec3 _2221 = fa_dc_to_srgb(param_22);\n                _2215 = _2221;\n            }\n            else\n            {\n                _2215 = _2211.xyz;\n            }\n            vec3 _2230 = (_2215 * 2.0) - vec3(1.0);\n            vec2 _2235 = _2230.xy * _1985.y;\n            vec3 _2257 = (normalize(_2013) * _2235.x) + (normalize(_2020) * _2235.y);\n            vec3 _2260 = normalize(normal);\n            normal = normalize(mix(_2260, normalize((_2260 * max(_2230.z, 0.0500000007450580596923828125)) + (_2257 - (_2260 * dot(_2260, _2257)))), vec3(clamp(_2088 * (_2141 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _7058 = ix < org.x;\n    bool _7067;\n    if (!_7058)\n    {\n        _7067 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7067 = _7058;\n    }\n    bool _7075;\n    if (!_7067)\n    {\n        _7075 = iz < org.y;\n    }\n    else\n    {\n        _7075 = _7067;\n    }\n    bool _7084;\n    if (!_7075)\n    {\n        _7084 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7084 = _7075;\n    }\n    if (_7084)\n    {\n        return 0.0;\n    }\n    int _7094 = ((ix & 31) * 32) + (iz & 31);\n    int _7099 = base + (_7094 >> 2);\n    vec4 _7110 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_7099 & 1023, _7099 >> 10), 0);\n    int _7113 = _7094 & 3;\n    float _7117;\n    if (_7113 == 0)\n    {\n        _7117 = _7110.x;\n    }\n    else\n    {\n        float _7125;\n        if (_7113 == 1)\n        {\n            _7125 = _7110.y;\n        }\n        else\n        {\n            float _7133;\n            if (_7113 == 2)\n            {\n                _7133 = _7110.z;\n            }\n            else\n            {\n                _7133 = _7110.w;\n            }\n            _7125 = _7133;\n        }\n        _7117 = _7125;\n    }\n    return float(y < (_7117 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[63].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _7163 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _7168 = _7163.xz - vec2(0.5);\n    vec2 _7171 = floor(_7168);\n    vec2 _7175 = _7168 - _7171;\n    int _7179 = int(_7171.x);\n    int _7183 = int(_7171.y);\n    int _7187 = int(fa_mesh_fs_params[63].x);\n    ivec2 _7195 = ivec2(int(fa_mesh_fs_params[63].y), int(fa_mesh_fs_params[63].z));\n    int param = _7179;\n    int param_1 = _7183;\n    float _7203 = _7163.y;\n    float param_2 = _7203;\n    int param_3 = _7187;\n    ivec2 param_4 = _7195;\n    int _7211 = _7179 + 1;\n    int param_5 = _7211;\n    int param_6 = _7183;\n    float param_7 = _7203;\n    int param_8 = _7187;\n    ivec2 param_9 = _7195;\n    int _7225 = _7183 + 1;\n    int param_10 = _7179;\n    int param_11 = _7225;\n    float param_12 = _7203;\n    int param_13 = _7187;\n    ivec2 param_14 = _7195;\n    int param_15 = _7211;\n    int param_16 = _7225;\n    float param_17 = _7203;\n    int param_18 = _7187;\n    ivec2 param_19 = _7195;\n    float _7255 = _7175.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7255), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7255), _7175.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[64].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _6845 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _6855 = _6845 + vec3(dot(_6845, _6845.yzx + vec3(33.3300018310546875)));\n    return fract((_6855.x + _6855.y) * _6855.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _6869 = floor(p);\n    vec2 _6872 = fract(p);\n    vec2 _6880 = (_6872 * _6872) * (vec2(3.0) - (_6872 * 2.0));\n    vec2 _6885 = mod(_6869, vec2(period));\n    vec2 _6892 = mod(_6869 + vec2(1.0), vec2(period));\n    vec2 param = _6885;\n    vec2 param_1 = vec2(_6892.x, _6885.y);\n    float _6904 = _6880.x;\n    vec2 param_2 = vec2(_6885.x, _6892.y);\n    vec2 param_3 = _6892;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6904), mix(fa_hash21(param_2), fa_hash21(param_3), _6904), _6880.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _6947 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6947 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _6955 = xz * 3.0;\n    vec2 _6961 = mod(floor(_6955), vec2(3840.0));\n    vec2 param = _6961 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _6979 = fract(_6955) - vec2(0.5);\n    vec2 param_1 = _6961 + vec2(3.0);\n    vec2 param_2 = _6961 + vec2(29.0);\n    vec2 _6997 = _6979 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _6961 + vec2(17.0);\n    float _7009 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _7012 = length(_6997);\n    float _7017 = _7012 - (_7009 * 0.3499999940395355224609375);\n    return (_6997 / vec2(max(_7012, 9.9999997473787516355514526367188e-05))) * ((sin(_7017 * 70.0) * (((1.0 - _7009) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7017)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_6979.x), abs(_6979.y))))) * _6947);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _7271 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _7271;\n    float _7275 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _7275;\n    float _7279 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _7279;\n    if (((_7271 <= 0.0) && (_7275 <= 0.0)) && (_7279 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _7297 = 1.0 - fa_shelter(param);\n    float _7299 = wet;\n    float _7300 = _7299 * _7297;\n    wet = _7300;\n    float _7302 = snow;\n    float _7303 = _7302 * _7297;\n    snow = _7303;\n    float _7305 = pud;\n    float _7306 = _7305 * _7297;\n    pud = _7306;\n    if (((_7300 <= 0.0) && (_7303 <= 0.0)) && (_7306 <= 0.0))\n    {\n        return;\n    }\n    vec3 _7321 = s.normal;\n    float _7325 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_7321).y);\n    float _7328 = s.metallic;\n    float _7330 = 1.0 - clamp(_7328, 0.0, 1.0);\n    float _7334 = 1.0 - _7325;\n    float _7335 = wet * _7334;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7335) * _7330));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _7335);\n    float _7358 = (0.300000011920928955078125 * _7335) * _7330;\n    if (_7358 > s.clearcoat)\n    {\n        s.clearcoat = _7358;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7371;\n    if (pud > 0.0)\n    {\n        _7371 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7371 = 0.0;\n    }\n    if (_7371 > 0.0)\n    {\n        vec2 _7389 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _7389 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_7389 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7423 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7371) * _7334;\n        if (_7423 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_7423));\n            float _7438 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_7438 > 0.0)\n            {\n                vec2 param_5 = _7389;\n                float param_6 = _7438;\n                float param_7 = fa_footprint;\n                vec2 _7450 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_7450.x, 0.0, _7450.y) * _7423);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7423));\n            s.metallic *= (1.0 - _7423);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7423);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7423);\n            s.clearcoat = max(s.clearcoat, _7423);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_7325 * 0.949999988079071044921875));\n    s.metallic *= _7334;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7325);\n    s.clearcoat *= _7334;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _8158 = float(3 << rootLevel);\n    float span = _8158;\n    vec3 _8164 = floor(rel / vec3(_8158));\n    bool _8167 = any(lessThan(_8164, vec3(0.0)));\n    bool _8175;\n    if (!_8167)\n    {\n        _8175 = any(greaterThanEqual(_8164, dims));\n    }\n    else\n    {\n        _8175 = _8167;\n    }\n    if (_8175)\n    {\n        return 0;\n    }\n    int _8195 = int((_8164.x + (dims.x * (_8164.y + (dims.y * _8164.z)))) + 0.5);\n    int param = base + (_8195 / 4);\n    int code = int(fa_light_texel(param)[_8195 & 3]);\n    vec3 org = _8164 * span;\n    int _8213 = rootLevel + 2;\n    for (int k = 0; (k < _8213) && (code > 0); k++)\n    {\n        float _8226 = span;\n        float _8227 = _8226 * 0.5;\n        span = _8227;\n        vec3 _8229 = org;\n        vec3 _8234 = step(_8229 + vec3(_8227), rel);\n        org = _8229 + (_8234 * _8227);\n        int _8252 = int(((_8234.x + (2.0 * _8234.y)) + (4.0 * _8234.z)) + 0.5);\n        int param_1 = (base + code) + (_8252 / 4);\n        code = int(fa_light_texel(param_1)[_8252 & 3]);\n    }\n    int _8269;\n    if (code < 0)\n    {\n        _8269 = -code;\n    }\n    else\n    {\n        _8269 = 0;\n    }\n    return _8269;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5520 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5523 = _5520.x;\n    float _5525 = _5520.z;\n    vec2 e = vec2(_5523, _5525);\n    if (_5520.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5525)) * ((_5523 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5523)) * ((_5525 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _8284 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _8292 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _8300 = fa_light_texel(param_2);\n    float _8304 = max(_8284.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8312 = (fa_world_pos - _8284.xyz) / vec3(_8304);\n    int _8319 = region + int(_8300.x + 0.5);\n    int param_3 = _8319;\n    vec3 param_4 = _8312;\n    vec3 param_5 = _8292.xyz;\n    int param_6 = int(_8292.w + 0.5);\n    int _8333 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8333 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _8347 = _8312 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8351 = _8319 + _8333;\n    int param_7 = _8351;\n    vec4 _8353 = fa_light_texel(param_7);\n    bool _8357 = _8353.x < 0.0;\n    int _8360;\n    if (_8357)\n    {\n        _8360 = min(int(_8353.y + 0.5), 8);\n    }\n    else\n    {\n        _8360 = 1;\n    }\n    float _8374 = 0.3257350027561187744140625 * n.y;\n    float _8378 = 0.3257350027561187744140625 * n.z;\n    float _8382 = 0.3257350027561187744140625 * n.x;\n    float _8389 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8396 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8405 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8412 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8425 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8435 = 8 + int(_8300.w);\n    int _8447;\n    float _8603;\n    float _8616;\n    float _8630;\n    for (int i = 0; i < _8360; i++)\n    {\n        if (_8357)\n        {\n            int param_8 = (_8351 + 1) + (i / 4);\n            _8447 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8447 = _8333;\n        }\n        vec4 brick = _8353;\n        if (_8357)\n        {\n            int param_9 = _8319 + _8447;\n            brick = fa_light_texel(param_9);\n        }\n        int _8480 = int(brick.x + 0.5);\n        int _8483 = _8480 & 15;\n        float _8487 = float(1 << _8483);\n        bool _8490 = !_8357;\n        bool _8496;\n        if (_8490)\n        {\n            _8496 = (_8480 & 16) != 0;\n        }\n        else\n        {\n            _8496 = _8490;\n        }\n        bool _8500 = (_8480 & 32) != 0;\n        vec3 spot = _8312;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8357)\n        {\n            vec3 _8509 = spot;\n            vec3 _8518 = clamp(_8509, brick.yzw, brick.yzw + vec3(3.0 * _8487));\n            float _8525 = 1.0 - (length(_8509 - _8518) / _8487);\n            within = _8525;\n            spot = _8518;\n            if (!(_8525 > 0.0))\n            {\n                continue;\n            }\n            float _8535 = 1.0 - within;\n            pull = within / max(_8535 * _8535, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8304 * _8487;\n            info.x = float(_8483);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _8562 = (spot - brick.yzw) / vec3(_8487);\n        vec3 _8565 = floor(_8562);\n        vec3 _8566 = clamp(_8565, vec3(0.0), vec3(2.0));\n        vec3 _8571 = clamp(_8562 - _8566, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _8435; k++)\n        {\n            float _8589 = float(k & 1);\n            float _8593 = float((k >> 1) & 1);\n            float _8597 = float((k >> 2) & 1);\n            if (_8589 > 0.5)\n            {\n                _8603 = _8571.x;\n            }\n            else\n            {\n                _8603 = 1.0 - _8571.x;\n            }\n            if (_8593 > 0.5)\n            {\n                _8616 = _8571.y;\n            }\n            else\n            {\n                _8616 = 1.0 - _8571.y;\n            }\n            if (_8597 > 0.5)\n            {\n                _8630 = _8571.z;\n            }\n            else\n            {\n                _8630 = 1.0 - _8571.z;\n            }\n            float w = (_8603 * _8616) * _8630;\n            vec3 _8644 = _8566 + vec3(_8589, _8593, _8597);\n            int _8657 = int(((_8644.x + (4.0 * _8644.y)) + (16.0 * _8644.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8319 + _8447) + 1) + (_8657 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _8677 = int(blocks[_8657 & 3]);\n            if (_8677 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_8677 < 0))\n            {\n                continue;\n            }\n            vec2 _8704 = vec2(float(_8677 % 102) * 10.0, 1024.0 + (float(_8677 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_8500)\n            {\n                vec2 param_11 = _8704 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _8727 = ((_8347 - (brick.yzw + (_8644 * _8487))) * _8304) - moved;\n            float _8730 = length(_8727);\n            if (_8730 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _8739 = _8727 / vec3(_8730);\n                float _8746 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_8739, n)) * 0.5);\n                w *= (_8746 * _8746);\n                if (!_8496)\n                {\n                    vec3 param_12 = _8739;\n                    vec2 param_13 = (_8704 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _8767 = fa_gi_fetch(param_13);\n                    float _8774 = min(_8730 / _8300.y, 1.0);\n                    float _8777 = _8767.x;\n                    if (_8774 > _8777)\n                    {\n                        float _8790 = max(_8767.y - (_8777 * _8777), 0.0);\n                        float _8795 = _8774 - _8777;\n                        float _8804 = _8790 / max(_8790 + (_8795 * _8795), 9.9999999600419720025001879548654e-13);\n                        w *= ((_8804 * _8804) * _8804);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _8704 + vec2(0.5, 10.5);\n            vec4 _8824 = fa_gi_fetch(param_14);\n            vec2 param_15 = _8704 + vec2(1.5, 10.5);\n            vec4 _8829 = fa_gi_fetch(param_15);\n            vec2 param_16 = _8704 + vec2(2.5, 10.5);\n            vec4 _8834 = fa_gi_fetch(param_16);\n            vec2 param_17 = _8704 + vec2(3.5, 10.5);\n            vec4 _8839 = fa_gi_fetch(param_17);\n            vec2 param_18 = _8704 + vec2(4.5, 10.5);\n            vec4 _8844 = fa_gi_fetch(param_18);\n            vec2 param_19 = _8704 + vec2(5.5, 10.5);\n            vec4 _8849 = fa_gi_fetch(param_19);\n            vec2 param_20 = _8704 + vec2(6.5, 10.5);\n            here += ((((((((((_8824.xyz * 0.2820948064327239990234375) + (vec3(_8824.w, _8829.xy) * _8374)) + (vec3(_8829.zw, _8834.x) * _8378)) + (_8834.yzw * _8382)) + (_8839.xyz * _8389)) + (vec3(_8839.w, _8844.xy) * _8396)) + (vec3(_8844.zw, _8849.x) * _8405)) + (_8849.yzw * _8412)) + (fa_gi_fetch(param_20).xyz * _8425)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _8940 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_8940 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_8940 / total));\n        weights += _8940;\n        if (_8490 || (_8940 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_8565, vec3(1.0)), 2.0);\n        }\n        if (_8357 && (_8940 > strongest))\n        {\n            strongest = _8940;\n            spacing = _8304 * _8487;\n            info.x = float(_8483);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _8300.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9014 = !moving;\n    bool _9021;\n    if (_9014)\n    {\n        _9021 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9021 = _9014;\n    }\n    if (_9021)\n    {\n        return;\n    }\n    vec4 _9026 = slot;\n    float _9028 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9026;\n    spacing = _9028;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _9037 = left * layer.w;\n    bool _9040 = !(left > 0.001000000047497451305389404296875);\n    bool _9047;\n    if (!_9040)\n    {\n        _9047 = !(_9037 > 0.0);\n    }\n    else\n    {\n        _9047 = _9040;\n    }\n    if (_9047)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9037);\n    left -= _9037;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _9065 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _9070 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _9070) && (i < 8); i++)\n    {\n        int param = _9065;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _9113 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _9113;\n        if (!(_9113.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9070 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5500 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5500;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5616 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5621 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5616 > 0.0005000000237487256526947021484375)\n    {\n        if (_5621)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5616;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5616;\n        }\n    }\n    bool _5672 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5672)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5703 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5703)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5621 || _5672) || _5703)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _7539 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _7544 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _7549 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _7554 = fa_light_texel(param_3);\n    bool _7557 = _7554.z < 0.5;\n    bool _7565;\n    if (!_7557)\n    {\n        _7565 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _7565 = _7557;\n    }\n    if (_7565)\n    {\n        return vec3(0.0);\n    }\n    float _7572 = max(_7539.w, 9.9999997473787516355514526367188e-05);\n    vec3 _7575 = _7544.xyz;\n    vec3 _7579 = _7539.xyz;\n    vec3 _7583 = (fa_world_pos - _7579) / vec3(_7572);\n    vec3 _7592 = min(_7583 + vec3(0.5), (_7575 - vec3(0.5)) - _7583);\n    float _7601 = min(_7592.x, min(_7592.y, _7592.z));\n    if (!(_7601 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7616 = _7575 - vec3(1.0);\n    vec3 _7617 = clamp(_7583, vec3(0.0), _7616);\n    vec3 _7625 = min(floor(_7617), max(_7575 - vec3(2.0), vec3(0.0)));\n    vec3 _7629 = _7617 - _7625;\n    vec3 _7641 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7572));\n    int _7646 = int(_7549.y + 0.5);\n    float _7651 = 0.3257350027561187744140625 * n.y;\n    float _7655 = 0.3257350027561187744140625 * n.z;\n    float _7659 = 0.3257350027561187744140625 * n.x;\n    float _7666 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7673 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7682 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7689 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7702 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _7709 = 8 + int(_7554.w);\n    float _7736;\n    float _7749;\n    float _7763;\n    for (int k = 0; k < _7709; k++)\n    {\n        float _7722 = float(k & 1);\n        float _7726 = float((k >> 1) & 1);\n        float _7730 = float((k >> 2) & 1);\n        if (_7722 > 0.5)\n        {\n            _7736 = _7629.x;\n        }\n        else\n        {\n            _7736 = 1.0 - _7629.x;\n        }\n        if (_7726 > 0.5)\n        {\n            _7749 = _7629.y;\n        }\n        else\n        {\n            _7749 = 1.0 - _7629.y;\n        }\n        if (_7730 > 0.5)\n        {\n            _7763 = _7629.z;\n        }\n        else\n        {\n            _7763 = 1.0 - _7629.z;\n        }\n        float _7773 = (_7736 * _7749) * _7763;\n        if (!(_7773 > 0.0))\n        {\n            continue;\n        }\n        vec3 _7786 = min(_7625 + vec3(_7722, _7726, _7730), _7616);\n        int _7806 = int(((_7549.x + _7786.x) + (_7544.x * (_7786.y + (_7544.y * _7786.z)))) + 0.5);\n        vec2 _7820 = vec2(float(_7806 % _7646) * 10.0, 1024.0 + (float(_7806 / _7646) * 11.0));\n        vec2 param_4 = _7820 + vec2(9.5, 10.5);\n        vec4 _7828 = fa_gi_fetch(param_4);\n        bool _7831 = _7828.y < 0.5;\n        bool _7840;\n        if (!_7831)\n        {\n            _7840 = _7828.x > _7554.y;\n        }\n        else\n        {\n            _7840 = _7831;\n        }\n        if (_7840)\n        {\n            continue;\n        }\n        vec3 _7852 = _7641 - (_7579 + (_7786 * _7572));\n        float _7855 = length(_7852);\n        vec3 _7861 = _7852 / vec3(max(_7855, 9.9999997473787516355514526367188e-05));\n        float _7871 = max(9.9999997473787516355514526367188e-05, (dot(-_7861, n) + 1.0) * 0.5);\n        float w = _7773 * (_7871 * _7871);\n        vec3 param_5 = _7861;\n        vec2 param_6 = (_7820 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _7891 = fa_gi_fetch(param_6);\n        float _7898 = _7855 / max(_7549.z, 9.9999997473787516355514526367188e-05);\n        float _7901 = _7891.x;\n        if (_7898 > _7901)\n        {\n            float _7914 = max(_7891.y - (_7901 * _7901), 0.0);\n            float _7919 = _7898 - _7901;\n            float _7928 = _7914 / max(_7914 + (_7919 * _7919), 9.9999999600419720025001879548654e-13);\n            w *= ((_7928 * _7928) * _7928);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _7820 + vec2(0.5, 10.5);\n        vec2 param_8 = _7820 + vec2(1.5, 10.5);\n        vec2 param_9 = _7820 + vec2(2.5, 10.5);\n        vec2 param_10 = _7820 + vec2(3.5, 10.5);\n        vec2 param_11 = _7820 + vec2(4.5, 10.5);\n        vec2 param_12 = _7820 + vec2(5.5, 10.5);\n        vec2 param_13 = _7820 + vec2(6.5, 10.5);\n        vec2 param_14 = _7820 + vec2(7.5, 10.5);\n        vec2 param_15 = _7820 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _7651)) + (fa_gi_fetch(param_9).xyz * _7655)) + (fa_gi_fetch(param_10).xyz * _7659)) + (fa_gi_fetch(param_11).xyz * _7666)) + (fa_gi_fetch(param_12).xyz * _7673)) + (fa_gi_fetch(param_13).xyz * _7682)) + (fa_gi_fetch(param_14).xyz * _7689)) + (fa_gi_fetch(param_15).xyz * _7702)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_7601 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8055;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8055 = _7554.x;\n    }\n    else\n    {\n        _8055 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_7549.w * _8055);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _8075 = fa_mesh_fs_params[66].x > 0.0;\n    bool _8083;\n    if (_8075)\n    {\n        _8083 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _8083 = _8075;\n    }\n    vec4 _8084;\n    if (_8083)\n    {\n        _8084 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _8084 = fa_mesh_fs_params[0];\n    }\n    vec3 _8096 = normalize(_8084.xyz - fa_world_pos);\n    int _8101 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8106 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8106) && (k < 8); k++)\n    {\n        int param = _8101 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8096;\n        vec3 _8131 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8136 = param_3 * left;\n        acc += (_8131 * _8136);\n        left -= _8136;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _9414 = 1.0 - fa_pv_cover;\n    float left = _9414;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_9414 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _9429 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _9429;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9470 = vec4(fa_world_pos, 1.0);\n        vec2 _9489 = vec2(dot(fa_mesh_fs_params[26], _9470), dot(fa_mesh_fs_params[27], _9470)) / vec2(max(dot(fa_mesh_fs_params[28], _9470), 9.9999997473787516355514526367188e-05));\n        float _9498;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9498 = (_9489.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9498 = 0.5 - (_9489.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9489.x * 0.5) + 0.5, _9498) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    return ambientColor;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6030;\n    if (fa_lm.z > 0.5)\n    {\n        _6030 = 0.0;\n    }\n    else\n    {\n        _6030 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6046 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6030 >= 1.0) && (!_6046))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6061 = fa_light_texel(param_1);\n    bool _6076;\n    if (_6046)\n    {\n        _6076 = (int(_6061.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6076 = _6046;\n    }\n    if (_6076)\n    {\n        return 0.0;\n    }\n    bool _6081 = _6030 < 1.0;\n    bool _6087;\n    if (_6081)\n    {\n        _6087 = _6061.w > 0.5;\n    }\n    else\n    {\n        _6087 = _6081;\n    }\n    return _6087 ? _6030 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _843 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _856 = (c - (ru * hx)) - p;\n        vec3 _862 = ru * (2.0 * hx);\n        float _868 = max(dot(_862, _862), 9.9999999392252902907785028219223e-09);\n        float _872 = dot(_856, _862);\n        float t = clamp((-_872) / _868, 0.0, 1.0);\n        if (_843)\n        {\n            float _887 = dot(r, _862);\n            float _893 = _868 - (_887 * _887);\n            if (abs(_893) > (9.9999997473787516355514526367188e-06 * _868))\n            {\n                t = clamp(((dot(r, _856) * _887) - _872) / _893, 0.0, 1.0);\n            }\n        }\n        return (p + _856) + (_862 * t);\n    }\n    vec3 q = p;\n    float _925 = dot(r, axis);\n    bool _933;\n    if (_843)\n    {\n        _933 = abs(_925) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _933 = _843;\n    }\n    if (_933)\n    {\n        float _943 = dot(c - p, axis) / _925;\n        if (_943 > 0.0)\n        {\n            q = p + (r * _943);\n        }\n    }\n    vec3 _956 = q - c;\n    vec2 xy = vec2(dot(_956, ru), dot(_956, uu));\n    if (shape > 0.5)\n    {\n        float _971 = length(xy);\n        if (_971 > hx)\n        {\n            xy *= (hx / _971);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _762 = dot(d, right);\n    float _766 = dot(d, up);\n    float _777;\n    if (((_762 * _762) + (_766 * _766)) > 1.0000000133514319600180897396058e-10)\n    {\n        _777 = atan(_766, _762) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _777 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_777 - floor(_777)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _551 = abs(d);\n    float _553 = _551.x;\n    float _555 = _551.y;\n    bool _556 = _553 >= _555;\n    bool _564;\n    if (_556)\n    {\n        _564 = _553 >= _551.z;\n    }\n    else\n    {\n        _564 = _556;\n    }\n    int _565;\n    if (_564)\n    {\n        _565 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _578;\n        if (_555 >= _551.z)\n        {\n            _578 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _578 = (d.z > 0.0) ? 4 : 5;\n        }\n        _565 = _578;\n    }\n    return _565;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1009 = fa_light_base(param);\n    bool _1013 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1009;\n    vec4 _1017 = fa_light_texel(param_1);\n    int param_2 = _1009 + 1;\n    vec4 _1022 = fa_light_texel(param_2);\n    float _1025 = _1022.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1035 = _1013 && (_1025 > 2.5);\n    fa_light_is_area = _1035;\n    bool _1037 = _1025 < 0.5;\n    vec3 l;\n    if (_1037)\n    {\n        l = normalize(_1017.xyz);\n        if (_1013)\n        {\n            int param_3 = _1009 + 6;\n            vec4 _1051 = fa_light_texel(param_3);\n            if (_1051.z > 0.5)\n            {\n                int param_4 = _1009 + 4;\n                vec4 _1061 = fa_light_texel(param_4);\n                int param_5 = _1009 + 5;\n                vec4 _1066 = fa_light_texel(param_5);\n                vec2 param_6 = _1051.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1061.xyz) * _1061.w, (-dot(world_pos, _1066.xyz)) * _1066.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1096 = _1017.xyz;\n        vec3 _1098 = _1096 - world_pos;\n        vec3 to_light = _1098;\n        float _1101 = length(_1098);\n        float reach = _1101;\n        bool front = true;\n        if (_1035)\n        {\n            int param_8 = _1009 + 7;\n            reach = max(_1101 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1009 + 4;\n            vec4 _1125 = fa_light_texel(param_9);\n            int param_10 = _1009 + 5;\n            vec4 _1130 = fa_light_texel(param_10);\n            int param_11 = _1009 + 6;\n            vec4 _1135 = fa_light_texel(param_11);\n            float _1136 = _1135.w;\n            int param_12 = _1009 + 2;\n            vec3 _1143 = normalize(fa_light_texel(param_12).xyz);\n            bool _1145 = _1136 > 1.5;\n            bool _1153;\n            if (!_1145)\n            {\n                _1153 = dot(_1143, to_light) < 0.0;\n            }\n            else\n            {\n                _1153 = _1145;\n            }\n            front = _1153;\n            vec3 r = vec3(0.0);\n            bool _1159 = fa_mesh_fs_params[66].x > 0.0;\n            bool _1170;\n            if (_1159)\n            {\n                _1170 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n            }\n            else\n            {\n                _1170 = _1159;\n            }\n            vec4 _1171;\n            if (_1170)\n            {\n                _1171 = fa_mesh_fs_params[65];\n            }\n            else\n            {\n                _1171 = fa_mesh_fs_params[0];\n            }\n            vec3 _1184 = _1171.xyz - world_pos;\n            bool _1188 = dot(n, n) > 0.5;\n            bool _1196;\n            if (_1188)\n            {\n                _1196 = dot(_1184, _1184) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1196 = _1188;\n            }\n            if (_1196)\n            {\n                r = reflect(-normalize(_1184), normalize(n));\n            }\n            vec3 param_13 = _1096;\n            vec3 param_14 = _1143;\n            vec3 param_15 = _1125.xyz;\n            vec3 param_16 = _1130.xyz;\n            float param_17 = _1125.w;\n            float param_18 = _1130.w;\n            float param_19 = _1136;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1232 = length(to_light);\n        dist = _1232;\n        l = to_light / vec3(max(_1232, 9.9999997473787516355514526367188e-05));\n        float _1246 = reach / max(_1017.w, 0.001000000047497451305389404296875);\n        float _1252 = clamp(1.0 - (_1246 * _1246), 0.0, 1.0);\n        float _1254;\n        if (front)\n        {\n            _1254 = _1252 * _1252;\n        }\n        else\n        {\n            _1254 = 0.0;\n        }\n        atten = _1254;\n        bool _1265 = _1025 < 2.5;\n        if ((_1025 > 1.5) && _1265)\n        {\n            int param_22 = _1009 + 2;\n            vec4 _1273 = fa_light_texel(param_22);\n            float _1283 = _1273.w;\n            int param_23 = _1009 + 3;\n            vec4 _1288 = fa_light_texel(param_23);\n            float _1289 = _1288.x;\n            float cos_inner = _1289;\n            if (_1289 > 1.5)\n            {\n                cos_inner = mix(_1283, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1283, cos_inner, dot(-l, normalize(_1273.xyz)));\n        }\n        if (_1013 && (_1025 < 1.5))\n        {\n            int param_24 = _1009 + 6;\n            vec4 _1313 = fa_light_texel(param_24);\n            if (_1313.z > 0.5)\n            {\n                vec3 _1321 = -to_light;\n                int param_25 = _1009 + 4;\n                int param_26 = _1009 + 5;\n                vec3 _1335 = fa_light_texel(param_25).xyz;\n                vec3 _1339 = fa_light_texel(param_26).xyz;\n                vec3 _1348 = vec3(dot(_1321, _1335), dot(_1321, _1339), dot(_1321, cross(_1335, _1339)));\n                vec3 param_27 = _1348;\n                int _1352 = fa_cube_face(param_27);\n                int param_28 = _1352;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1379 = vec2(dot(_1348, cross(param_29, param_30)), dot(_1348, param_30)) / vec2(max(dot(_1348, param_29), 9.9999997473787516355514526367188e-05));\n                int _1383 = _1352 / 3;\n                vec2 param_31 = _1313.xy + (vec2(float(_1352 - (_1383 * 3)), float(_1383)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1379.x), 0.5 - (0.5 * _1379.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1009 + 7;\n            vec4 _1413 = fa_light_texel(param_33);\n            if (_1413.z > 0.5)\n            {\n                int param_34 = _1009 + 2;\n                int param_35 = _1009 + 4;\n                int param_36 = _1009 + 5;\n                vec2 param_37 = _1413.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1013 && _1265)\n            {\n                int param_42 = _1009 + 6;\n                vec4 _1460 = fa_light_texel(param_42);\n                int param_43 = _1009 + 7;\n                vec4 _1465 = fa_light_texel(param_43);\n                bool _1468 = _1460.z > 0.5;\n                bool _1475;\n                if (!_1468)\n                {\n                    _1475 = _1465.z > 0.5;\n                }\n                else\n                {\n                    _1475 = _1468;\n                }\n                if (_1475)\n                {\n                    int param_44 = _1009 + 2;\n                    vec4 _1482 = fa_light_texel(param_44);\n                    vec3 _1486 = normalize(_1482.xyz);\n                    int param_45 = _1009 + 4;\n                    vec4 _1491 = fa_light_texel(param_45);\n                    int param_46 = _1009 + 5;\n                    vec4 _1496 = fa_light_texel(param_46);\n                    if (_1468)\n                    {\n                        vec3 _1504 = -to_light;\n                        float _1511 = _1482.w;\n                        float _1527 = 0.5 / max(dot(_1504, _1486) * (sqrt(max(1.0 - (_1511 * _1511), 0.0)) / max(_1511, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1460.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1504, _1491.xyz) * _1527), 0.5 - (dot(_1504, _1496.xyz) * _1527));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1465.z > 0.5)\n                    {\n                        vec2 param_49 = _1465.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1486;\n                        vec3 param_52 = _1491.xyz;\n                        vec3 param_53 = _1496.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10439 = _1022.xyz * atten;\n    if (_1013)\n    {\n        _10439 *= fa_light_tint;\n    }\n    int _1595;\n    if (_1037)\n    {\n        _1595 = 0;\n    }\n    else\n    {\n        _1595 = ((_1025 > 1.5) && (_1025 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10439, atten, 1.0, dist, _1595);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _4990 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _4997 = texelFetch(fa_screen_tex_fa_shadow_smp, _4990, 0);\n    bool _5000 = _4997.w > 0.5;\n    bool _5010;\n    if (_5000)\n    {\n        _5010 = abs(d - _4997.x) <= tol;\n    }\n    else\n    {\n        _5010 = _5000;\n    }\n    if (_5010)\n    {\n        best = min(best, mod(floor(_4997.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _4990;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3186 = int(face.y + 0.5);\n    int _3197 = 32 >> _3186;\n    int _3200 = 32 >> ((want < _3186) ? _3186 : want);\n    int n = _3200;\n    vec2 _3212 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3224 = ivec2(clamp(floor(_3212 * float(_3200)), vec2(0.0), vec2(float(_3200 - 1))));\n    ivec2 page = _3224;\n    int _3242 = (((((_3197 * _3197) - (_3200 * _3200)) * 4) / 3) + (_3224.y * _3200)) + _3224.x;\n    int param = int(face.x + 0.5) + (_3242 >> 2);\n    vec4 _3252 = fa_light_texel(param);\n    int _3255 = _3242 & 3;\n    float _3259;\n    if (_3255 == 0)\n    {\n        _3259 = _3252.x;\n    }\n    else\n    {\n        float _3267;\n        if (_3255 == 1)\n        {\n            _3267 = _3252.y;\n        }\n        else\n        {\n            float _3275;\n            if (_3255 == 2)\n            {\n                _3275 = _3252.z;\n            }\n            else\n            {\n                _3275 = _3252.w;\n            }\n            _3267 = _3275;\n        }\n        _3259 = _3267;\n    }\n    if (_3259 < 0.5)\n    {\n        return -1;\n    }\n    int _3294 = int(_3259 + 0.5);\n    int _3298 = (_3294 >> 14) & 15;\n    int _3300 = 32 >> _3298;\n    n = _3300;\n    float _3303 = float(_3300);\n    page = ivec2(clamp(floor(_3212 * _3303), vec2(0.0), vec2(float(_3300 - 1))));\n    int _3315 = (_3294 & 16383) - 1;\n    int _3320 = int(fa_shadows[44].w + 0.5);\n    float _3331 = ((2.0 * face.z) * q.z) / (_3303 * 128.0);\n    float _3336;\n    if (biases.y > 0.0)\n    {\n        _3336 = biases.y;\n    }\n    else\n    {\n        _3336 = 1.5 * _3331;\n    }\n    vec3 _3350 = q + (dq * _3336);\n    float _3358 = _3350.z;\n    int _3378 = _3315 / _3320;\n    vec2 _3388 = vec2(float(_3315 - (_3378 * _3320)), float(_3378)) * 136.0;\n    uv = ((_3388 + vec2(4.0)) + clamp(((((_3350.xy / vec2((2.0 * face.z) * max(_3358, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3388 + vec2(0.5)) / fa_shadows[46].xy, (_3388 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3418;\n    if (biases.x > 0.0)\n    {\n        _3418 = biases.x;\n    }\n    else\n    {\n        _3418 = 1.5 * _3331;\n    }\n    z = vec4(_3358 - (_3418 * (1.0 + (0.5 * biases.z))), _3331, (_3331 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3294 >> 18);\n    return _3298;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2398 = fa_shadow_depth(param, param_1);\n    float _2402;\n    if (conv.x < 0.5)\n    {\n        _2402 = _2398;\n    }\n    else\n    {\n        _2402 = (conv.y * conv.z) / (conv.z - (_2398 * (conv.z - conv.y)));\n    }\n    return _2402;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2300;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n    {\n        _2300 = fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _2300 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2300, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2448 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2454 = vec2(cos(_2448), sin(_2448));\n    vec2 dir = _2454;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2463;\n        if (k < 0.0)\n        {\n            _2463 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2463 = k;\n        }\n        float _2486 = clamp((_2463 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2504 = sqrt((float(i) + 0.5) * 0.0625) * _2486;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2504));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2518 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2518 < (zr - (_2504 * plane)))\n            {\n                sum += _2518;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2546 = sum / cnt;\n        float _2556;\n        if (k < 0.0)\n        {\n            _2556 = (-k) / max(_2546, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2556 = k;\n        }\n        fa_shadow_want = ((max(zr - _2546, 0.0) * unit) * _2556) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2454;\n    }\n    float lit = 0.0;\n    int _2590 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2590; i_1++)\n    {\n        float _2609 = sqrt((float(i_1) + 0.5) / float(_2590)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2609));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2609 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2590);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3452 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3459;\n    if (!_3452)\n    {\n        _3459 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3459 = _3452;\n    }\n    if (_3459)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3472 = fa_light_texel(param);\n    float _3473 = _3472.x;\n    if (_3473 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3482 = int(_3473 + 0.5);\n    int param_1 = _3482;\n    vec4 _3486 = fa_light_texel(param_1);\n    int param_2 = _3482 + 1;\n    vec4 _3491 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3494 = _3486.y;\n    if (_3494 > 0.0)\n    {\n        float _3511 = 1.0 - smoothstep(0.75 * _3494, _3494, length(world - fa_shadows[27].xyz));\n        fade = _3511;\n        if (_3511 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3519 = _3486.x;\n    bool _3520 = _3519 > 2.5;\n    int face = 0;\n    bool _3524 = _3519 > 3.5;\n    bool _3536;\n    if (!_3524)\n    {\n        bool _3529 = !_3520;\n        bool _3535;\n        if (_3529)\n        {\n            _3535 = _3519 > 1.5;\n        }\n        else\n        {\n            _3535 = _3529;\n        }\n        _3536 = _3535;\n    }\n    else\n    {\n        _3536 = _3524;\n    }\n    if (_3536)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3550 = clamp(dot(n, l), 0.0, 1.0);\n    float _3556 = sqrt(1.0 - (_3550 * _3550));\n    int _3561 = int(_3486.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3520)\n    {\n        int param_4 = _3482 + 2;\n        vec4 _3580 = fa_light_texel(param_4);\n        int param_5 = (_3482 + 3) + face;\n        vec4 _3587 = fa_light_texel(param_5);\n        if (_3587.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3598 = world - lpos;\n        vec3 axis;\n        if (_3524)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3598;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3556;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3482 + 4;\n            vec3 _3628 = fa_light_texel(param_12).xyz;\n            int param_13 = _3482 + 5;\n            vec3 _3634 = fa_light_texel(param_13).xyz;\n            int param_14 = _3482 + 6;\n            vec3 _3640 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3598, _3628), dot(_3598, _3634), dot(_3598, _3640));\n            vec3 _3660 = vec3(dot(n, _3628), dot(n, _3634), dot(n, _3640));\n            axis = _3660;\n            dq = _3660 * _3556;\n        }\n        planes = _3580.xy;\n        bool _3670 = q.z < _3580.x;\n        bool _3679;\n        if (!_3670)\n        {\n            _3679 = q.z > planes.y;\n        }\n        else\n        {\n            _3679 = _3670;\n        }\n        bool _3692;\n        if (!_3679)\n        {\n            _3692 = abs(q.x) > (_3580.w * q.z);\n        }\n        else\n        {\n            _3692 = _3679;\n        }\n        bool _3705;\n        if (!_3692)\n        {\n            _3705 = abs(q.y) > (_3580.w * q.z);\n        }\n        else\n        {\n            _3705 = _3692;\n        }\n        if (_3705)\n        {\n            return 1.0;\n        }\n        float _3712 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3491.xy, min(sqrt(1.0 - (_3712 * _3712)) / max(abs(dot(n, _3598)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3587.xy, _3580.w, 0.0);\n        int _3785 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3580.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3491.z)), int(_3587.z + 0.5), 5);\n        own = _3785;\n        bool _3790 = (_3561 == 2) && (_3785 < 5);\n        wide = _3790;\n        tries = _3790 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3799 = (_3482 + 2) + (face * 6);\n        int param_15 = _3799;\n        int param_16 = _3799 + 1;\n        int param_17 = _3799 + 3;\n        vec4 _3813 = fa_light_texel(param_17);\n        int param_18 = _3799 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3799 + 5;\n        vec4 _3822 = fa_light_texel(param_19);\n        float _3834 = _3822.x * max(dot(_3813, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3851 = clamp(dot(n, _3813.xyz), -1.0, 1.0);\n        float _3870 = min(sqrt(1.0 - (_3851 * _3851)) / max(abs(dot(n, world - lpos)) / max(dot(_3813, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3873 = _3491.y;\n        float _3875;\n        if (_3873 > 0.0)\n        {\n            _3875 = _3873;\n        }\n        else\n        {\n            _3875 = 1.5 * _3834;\n        }\n        vec4 _3895 = vec4(world + (n * (_3875 * _3556)), 1.0);\n        float _3899 = dot(_3813, _3895);\n        if (_3899 < _3822.y)\n        {\n            return 1.0;\n        }\n        vec2 _3916 = vec2(dot(fa_light_texel(param_15), _3895), dot(fa_light_texel(param_16), _3895)) / vec2(_3899);\n        uv = _3916;\n        bool _3921 = _3916.x < rect.x;\n        bool _3930;\n        if (!_3921)\n        {\n            _3930 = uv.x > rect.z;\n        }\n        else\n        {\n            _3930 = _3921;\n        }\n        bool _3939;\n        if (!_3930)\n        {\n            _3939 = uv.y < rect.y;\n        }\n        else\n        {\n            _3939 = _3930;\n        }\n        bool _3948;\n        if (!_3939)\n        {\n            _3948 = uv.y > rect.w;\n        }\n        else\n        {\n            _3948 = _3939;\n        }\n        if (_3948)\n        {\n            return 1.0;\n        }\n        float _3954 = _3491.x;\n        float _3956;\n        if (_3954 > 0.0)\n        {\n            _3956 = _3954;\n        }\n        else\n        {\n            _3956 = 1.5 * _3834;\n        }\n        z = vec4(_3899 - (_3956 * (1.0 + (0.5 * _3870))), _3834, (_3834 * min(_3870, 3.0)) * 0.5, 0.0);\n        planes = _3822.yz;\n    }\n    float s = -1.0;\n    int _3996;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4028;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3520)\n        {\n            if (wide)\n            {\n                _3996 = min((own + 2), 5);\n            }\n            else\n            {\n                _3996 = own;\n            }\n            int param_20 = _3996;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4017 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4017;\n            if (_4017 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4028 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4028 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3561;\n        float param_37 = _3486.w;\n        float param_38 = _4028;\n        float _4071 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4071 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4071;\n        if (_3520)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4091;\n    if (s < 0.0)\n    {\n        _4091 = 1.0;\n    }\n    else\n    {\n        _4091 = mix(1.0, s, fade);\n    }\n    return _4091;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5030 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5036;\n    if (_5030)\n    {\n        _5036 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5036 = _5030;\n    }\n    bool _5042;\n    if (_5036)\n    {\n        _5042 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5042 = _5036;\n    }\n    if (_5042)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5054 = fa_light_texel(param);\n        float _5055 = _5054.z;\n        if (_5055 > 0.5)\n        {\n            traced = true;\n            float _5068 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5073 = fa_rt_slope;\n            float _5074 = ((0.00200000009499490261077880859375 * _5068) + 0.00999999977648258209228515625) + _5073;\n            vec4 _5080 = vec4(world, 1.0);\n            float _5085 = dot(fa_mesh_fs_params[28], _5080);\n            if (_5085 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5102 = vec2(dot(fa_mesh_fs_params[26], _5080), dot(fa_mesh_fs_params[27], _5080)) / vec2(_5085);\n                float _5107 = (_5102.x * 0.5) + 0.5;\n                float _5111;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5111 = (_5102.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5111 = 0.5 - (_5102.y * 0.5);\n                }\n                bool _5127 = _5107 >= 0.0;\n                bool _5133;\n                if (_5127)\n                {\n                    _5133 = _5107 < 1.0;\n                }\n                else\n                {\n                    _5133 = _5127;\n                }\n                bool _5139;\n                if (_5133)\n                {\n                    _5139 = _5111 >= 0.0;\n                }\n                else\n                {\n                    _5139 = _5133;\n                }\n                bool _5145;\n                if (_5139)\n                {\n                    _5145 = _5111 < 1.0;\n                }\n                else\n                {\n                    _5145 = _5139;\n                }\n                if (_5145)\n                {\n                    ivec2 _5152 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5163 = clamp(ivec2(vec2(_5107, _5111) * fa_mesh_fs_params[24].zw), ivec2(0), _5152 - ivec2(1));\n                    bool _5166 = _5055 < 1.5;\n                    float _5167;\n                    if (_5166)\n                    {\n                        _5167 = 1.0;\n                    }\n                    else\n                    {\n                        _5167 = (_5055 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5181 = texelFetch(fa_screen_tex_fa_shadow_smp, _5163, 0);\n                    bool _5184 = _5181.w > 0.5;\n                    bool _5194;\n                    if (_5184)\n                    {\n                        _5194 = abs(_5068 - _5181.x) <= _5074;\n                    }\n                    else\n                    {\n                        _5194 = _5184;\n                    }\n                    if (_5194)\n                    {\n                        best = mod(floor(_5181.z / _5167), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5163;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5163 + ivec2(-1);\n                        ivec2 param_2 = _5152;\n                        float param_3 = _5068;\n                        float param_4 = _5074;\n                        float param_5 = _5167;\n                        float param_6 = best;\n                        float _5219 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5219;\n                        ivec2 param_7 = _5163 + ivec2(0, -1);\n                        ivec2 param_8 = _5152;\n                        float param_9 = _5068;\n                        float param_10 = _5074;\n                        float param_11 = _5167;\n                        float param_12 = _5219;\n                        float _5234 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5234;\n                        ivec2 param_13 = _5163 + ivec2(1, -1);\n                        ivec2 param_14 = _5152;\n                        float param_15 = _5068;\n                        float param_16 = _5074;\n                        float param_17 = _5167;\n                        float param_18 = _5234;\n                        float _5249 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5249;\n                        ivec2 param_19 = _5163 + ivec2(-1, 0);\n                        ivec2 param_20 = _5152;\n                        float param_21 = _5068;\n                        float param_22 = _5074;\n                        float param_23 = _5167;\n                        float param_24 = _5249;\n                        float _5264 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5264;\n                        ivec2 param_25 = _5163 + ivec2(1, 0);\n                        ivec2 param_26 = _5152;\n                        float param_27 = _5068;\n                        float param_28 = _5074;\n                        float param_29 = _5167;\n                        float param_30 = _5264;\n                        float _5279 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5279;\n                        ivec2 param_31 = _5163 + ivec2(-1, 1);\n                        ivec2 param_32 = _5152;\n                        float param_33 = _5068;\n                        float param_34 = _5074;\n                        float param_35 = _5167;\n                        float param_36 = _5279;\n                        float _5294 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5294;\n                        ivec2 param_37 = _5163 + ivec2(0, 1);\n                        ivec2 param_38 = _5152;\n                        float param_39 = _5068;\n                        float param_40 = _5074;\n                        float param_41 = _5167;\n                        float param_42 = _5294;\n                        float _5309 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5309;\n                        ivec2 param_43 = _5163 + ivec2(1);\n                        ivec2 param_44 = _5152;\n                        float param_45 = _5068;\n                        float param_46 = _5074;\n                        float param_47 = _5167;\n                        float param_48 = _5309;\n                        float _5324 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5324;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5343 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5152.x, 0), 0);\n                        float _5347;\n                        if (_5166)\n                        {\n                            _5347 = _5343.y;\n                        }\n                        else\n                        {\n                            float _5355;\n                            if (_5055 < 2.5)\n                            {\n                                _5355 = _5343.z;\n                            }\n                            else\n                            {\n                                _5355 = _5343.w;\n                            }\n                            _5347 = _5355;\n                        }\n                        if (_5347 < 16777214.0)\n                        {\n                            float param_49 = _5347;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5374 = !traced;\n    bool _5381;\n    if (!_5374)\n    {\n        _5381 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5381 = _5374;\n    }\n    if (_5381)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5394 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5394;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2339;\n    if (i == 0)\n    {\n        _2339 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2357;\n        if (i == 1)\n        {\n            _2357 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2365;\n            if (i == 2)\n            {\n                _2365 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2365 = fa_shadows[24].w;\n            }\n            _2357 = _2365;\n        }\n        _2339 = _2357;\n    }\n    return _2339;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2655 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2660 = clamp(dot(n, l), 0.0, 1.0);\n    float _2666 = sqrt(1.0 - (_2660 * _2660));\n    float _2674 = min(_2666 / max(_2660, 0.20000000298023223876953125), 4.0);\n    float _2679;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2679 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2679 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2704 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2679 * _2666)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2704.xy;\n    z = vec4(0.0);\n    float _2712 = _2704.x;\n    bool _2715 = _2712 < rect.x;\n    bool _2724;\n    if (!_2715)\n    {\n        _2724 = _2712 > rect.z;\n    }\n    else\n    {\n        _2724 = _2715;\n    }\n    bool _2733;\n    if (!_2724)\n    {\n        _2733 = _2704.y < rect.y;\n    }\n    else\n    {\n        _2733 = _2724;\n    }\n    bool _2742;\n    if (!_2733)\n    {\n        _2742 = _2704.y > rect.w;\n    }\n    else\n    {\n        _2742 = _2733;\n    }\n    bool _2749;\n    if (!_2742)\n    {\n        _2749 = _2704.z > 1.0;\n    }\n    else\n    {\n        _2749 = _2742;\n    }\n    if (_2749)\n    {\n        return false;\n    }\n    float _2758;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2758 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2758 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2704.z - ((_2758 * (1.0 + (0.5 * _2674))) / _2655), fa_shadows[ci * 1 + 20].x, _2655, ((fa_shadows[ci * 1 + 20].x * min(_2674, 3.0)) * 0.5) / _2655);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2808 = fa_vsm_texel(param);\n    int _2811 = entry & 3;\n    float _2814;\n    if (_2811 == 0)\n    {\n        _2814 = _2808.x;\n    }\n    else\n    {\n        float _2822;\n        if (_2811 == 1)\n        {\n            _2822 = _2808.y;\n        }\n        else\n        {\n            float _2830;\n            if (_2811 == 2)\n            {\n                _2830 = _2808.z;\n            }\n            else\n            {\n                _2830 = _2808.w;\n            }\n            _2822 = _2830;\n        }\n        _2814 = _2822;\n    }\n    return _2814;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2857 = 0.125 * exp2(float(level));\n    float _2863 = exp2(float(got - level));\n    float _2886 = _2857 * _2863;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2857)) + vec2(0.5))) / vec2(_2863)) * _2886), _2886, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2905 = 0.125 * exp2(float(level));\n    vec2 _2914 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2905));\n    float _2916 = _2914.x;\n    bool _2917 = _2916 < 0.0;\n    bool _2924;\n    if (!_2917)\n    {\n        _2924 = _2914.y < 0.0;\n    }\n    else\n    {\n        _2924 = _2917;\n    }\n    bool _2931;\n    if (!_2924)\n    {\n        _2931 = _2916 >= 64.0;\n    }\n    else\n    {\n        _2931 = _2924;\n    }\n    bool _2938;\n    if (!_2931)\n    {\n        _2938 = _2914.y >= 64.0;\n    }\n    else\n    {\n        _2938 = _2931;\n    }\n    if (_2938)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2954 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2914)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2954.y * 64) + _2954.x;\n    float _2966 = fa_vsm_entry(param, param_1);\n    if (_2966 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2978 = (int(_2966 + 0.5) >> 14) & 15;\n    if (_2978 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2978;\n        vec2 param_4 = _2914;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2966);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2914 * _2905), _2905, _2966);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3015 = int(found.w + 0.5);\n    int _3023 = (_3015 & 16383) - 1;\n    int _3029 = int(fa_shadows[44].w + 0.5);\n    float _3033 = found.z * 0.0078125;\n    float _3038;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3038 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3038 = found.z * 0.01171875;\n    }\n    float _3051 = _3038 * b.z;\n    int _3077 = _3023 / _3029;\n    vec2 _3088 = vec2(float(_3023 - (_3077 * _3029)), float(_3077)) * 136.0;\n    uv = ((_3088 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3051)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3088 + vec2(0.5)) / fa_shadows[46].xy, (_3088 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3122 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3127;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3127 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3127 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3051)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3127 * (1.0 + (0.5 * b.w))) / _3122), _3033, _3122, ((_3033 * min(b.w, 3.0)) * 0.5) / _3122);\n    fa_vsm_fresh = float(_3015 >> 18);\n    return (_3015 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4111 = int(fa_shadows[25].x + 0.5);\n    if (_4111 < 1)\n    {\n        return 1.0;\n    }\n    bool _4120 = fa_shadows[29].y > 0.5;\n    float _4130 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4133;\n    if (_4120)\n    {\n        _4133 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4111 - 1;\n        _4133 = fa_shadow_split_at(param);\n    }\n    if (_4130 > _4133)\n    {\n        return 1.0;\n    }\n    int _4155 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4120)\n    {\n        int _4172 = int(fa_shadows[45].w + 0.5);\n        float _4187 = log2(max(((fa_shadows[45].x * _4130) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4192 = clamp(int(floor(_4187)), 0, _4172);\n        own = _4192;\n        if (((fa_shadows[25].y > 0.0) && (_4187 > 0.0)) && (_4192 < _4172))\n        {\n            t = clamp((fract(_4187) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4217 = (_4155 == 2) && (own < _4172);\n        wide = _4217;\n        int _4219;\n        if (_4217)\n        {\n            _4219 = min((own + 2), _4172);\n        }\n        else\n        {\n            _4219 = own;\n        }\n        m = _4219;\n        end = _4172 + 1;\n        tries = _4172 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4235 = _4111 > 1;\n        bool _4242;\n        if (_4235)\n        {\n            _4242 = _4130 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4242 = _4235;\n        }\n        if (_4242)\n        {\n            m = 1;\n        }\n        bool _4246 = _4111 > 2;\n        bool _4253;\n        if (_4246)\n        {\n            _4253 = _4130 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4253 = _4246;\n        }\n        if (_4253)\n        {\n            m = 2;\n        }\n        bool _4257 = _4111 > 3;\n        bool _4264;\n        if (_4257)\n        {\n            _4264 = _4130 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4264 = _4257;\n        }\n        if (_4264)\n        {\n            m = 3;\n        }\n        int _4268 = min(_4111, 4);\n        end = _4268;\n        tries = _4268;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4120)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4304 = clamp(dot(n, l), 0.0, 1.0);\n        float _4310 = sqrt(1.0 - (_4304 * _4304));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4310, min(_4310 / max(_4304, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4403;\n    int _4474;\n    float _4502;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4120)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4357 = fa_vsm_page_at(param_1, param_2);\n            float _4359 = _4357.w;\n            bool _4360 = _4359 >= 0.0;\n            has = _4360;\n            none = (_4359 > (-1.5)) && (!_4360);\n            if (_4360)\n            {\n                vec4 param_3 = _4357;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4380 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4380;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4396 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4396;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4403 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4403 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4155;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4403;\n            float _4445 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4445;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4474 = end;\n            }\n            else\n            {\n                _4474 = m + 1;\n            }\n            m = _4474;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4120)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4502 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4502 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4521 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4502, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4130 - (fa_shadow_split_at(param_29) - _4521)) / _4521, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4120)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4120)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4570 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4130 - (fa_shadows[24].x - _4570)) / _4570, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4591;\n        if ((found + 1) < _4111)\n        {\n            _4591 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4591 = 1.0;\n        }\n        s = mix(s, _4591, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4781 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4787;\n    if (_4781)\n    {\n        _4787 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4787 = _4781;\n    }\n    if (_4787)\n    {\n        float _4801 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4809 = vec4(fa_world_pos, 1.0);\n        float _4815 = dot(fa_mesh_fs_params[28], _4809);\n        if (_4815 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4834 = vec2(dot(fa_mesh_fs_params[26], _4809), dot(fa_mesh_fs_params[27], _4809)) / vec2(_4815);\n            float _4839 = (_4834.x * 0.5) + 0.5;\n            float _4843;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4843 = (_4834.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4843 = 0.5 - (_4834.y * 0.5);\n            }\n            bool _4859 = _4839 >= 0.0;\n            bool _4865;\n            if (_4859)\n            {\n                _4865 = _4839 < 1.0;\n            }\n            else\n            {\n                _4865 = _4859;\n            }\n            bool _4871;\n            if (_4865)\n            {\n                _4871 = _4843 >= 0.0;\n            }\n            else\n            {\n                _4871 = _4865;\n            }\n            bool _4877;\n            if (_4871)\n            {\n                _4877 = _4843 < 1.0;\n            }\n            else\n            {\n                _4877 = _4871;\n            }\n            if (_4877)\n            {\n                ivec2 _4893 = clamp(ivec2(vec2(_4839, _4843) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4901 = texelFetch(fa_screen_tex_fa_shadow_smp, _4893, 0);\n                bool _4904 = _4901.w > 0.5;\n                bool _4920;\n                if (_4904)\n                {\n                    _4920 = abs(_4801 - _4901.x) <= (((0.00200000009499490261077880859375 * _4801) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4920 = _4904;\n                }\n                if (_4920)\n                {\n                    rt_hit = true;\n                    rt_vis = _4901.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _4940 = texelFetch(fa_screen_tex_fa_shadow_smp, _4893 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _4941 = _4940.x;\n                        if (_4941 < 16777214.0)\n                        {\n                            float param = _4941;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4954 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _4954)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _4967 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _4967;\n    }\n    if (rt_hit)\n    {\n        float _4972;\n        if (_4954)\n        {\n            _4972 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4972 = rt_vis;\n        }\n        return _4972;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5756 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5763;\n    if (!_5756)\n    {\n        _5763 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5763 = _5756;\n    }\n    if (_5763)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5776 = fa_light_texel(param);\n    float _5777 = _5776.y;\n    float len = _5777;\n    if (_5777 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5787 = fa_mesh_fs_params[66].x > 0.0;\n    bool _5795;\n    if (_5787)\n    {\n        _5795 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _5795 = _5787;\n    }\n    vec4 _5796;\n    if (_5795)\n    {\n        _5796 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _5796 = fa_mesh_fs_params[0];\n    }\n    float _5807 = length(world - _5796.xyz);\n    float _5816 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5807);\n    if (_5816 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5822 = len;\n    float _5825 = min(_5822, 0.89999997615814208984375 * dist);\n    len = _5825;\n    float _5831 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5807);\n    float _5836 = _5831 + (0.5 * _5825);\n    vec3 _5842 = world + (gn * _5831);\n    float _5844 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5905;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5859 = (float(k) + _5844) * 0.083333335816860198974609375;\n        vec3 _5867 = _5842 + (l * (_5859 * len));\n        vec4 _5873 = vec4(_5867, 1.0);\n        float _5878 = dot(fa_mesh_fs_params[28], _5873);\n        if (_5878 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5896 = vec2(dot(fa_mesh_fs_params[26], _5873), dot(fa_mesh_fs_params[27], _5873)) / vec2(_5878);\n        float _5900 = _5896.x * 0.5;\n        float _5901 = _5900 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5905 = (_5896.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5905 = 0.5 - (_5896.y * 0.5);\n        }\n        bool _5921 = _5901 < 0.0;\n        bool _5928;\n        if (!_5921)\n        {\n            _5928 = _5901 >= 1.0;\n        }\n        else\n        {\n            _5928 = _5921;\n        }\n        bool _5935;\n        if (!_5928)\n        {\n            _5935 = _5905 < 0.0;\n        }\n        else\n        {\n            _5935 = _5928;\n        }\n        bool _5942;\n        if (!_5935)\n        {\n            _5942 = _5905 >= 1.0;\n        }\n        else\n        {\n            _5942 = _5935;\n        }\n        if (_5942)\n        {\n            break;\n        }\n        vec4 _5966 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5901, _5905) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5966.w < 0.5)\n        {\n            continue;\n        }\n        float _5984 = (dot(fa_mesh_fs_params[29].xyz, _5867) + fa_mesh_fs_params[29].w) - _5966.x;\n        if ((_5984 > _5831) && (_5984 < _5836))\n        {\n            occ = max(occ, (1.0 - (_5859 * _5859)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5901, 0.5 - _5900), min(_5905, 1.0 - _5905))));\n        }\n    }\n    return 1.0 - (occ * _5816);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6154 = fa_baked_keep(param);\n    if (_6154 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6180 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10465 = _6180.color;\n    float _10466 = _6180.attenuation;\n    float _10467 = _6180.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _6184 = shadow_always || fa_light_is_area;\n    bool _6191;\n    if (!_6184)\n    {\n        _6191 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6191 = _6184;\n    }\n    bool _6200;\n    if (!_6191)\n    {\n        _6200 = dot(seen, _6180.direction) > 0.0;\n    }\n    else\n    {\n        _6200 = _6191;\n    }\n    bool _6209;\n    if (!_6200)\n    {\n        _6209 = dot(coat, _6180.direction) > 0.0;\n    }\n    else\n    {\n        _6209 = _6200;\n    }\n    bool _6216;\n    if (_6209)\n    {\n        _6216 = _6180.type == 0;\n    }\n    else\n    {\n        _6216 = _6209;\n    }\n    if (_6216 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6180.direction;\n        float _6227 = fa_shadow_factor(param_5, param_6);\n        _10467 = _6227;\n        _10465 = (_10465 * _6227) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6244;\n        if (_6209)\n        {\n            _6244 = _6180.type != 0;\n        }\n        else\n        {\n            _6244 = _6209;\n        }\n        bool _6250;\n        if (_6244)\n        {\n            _6250 = _10466 > 0.0;\n        }\n        else\n        {\n            _6250 = _6244;\n        }\n        if (_6250)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6180.direction;\n            float _6269 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10467 = _6269;\n            _10465 = (_10465 * _6269) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6288;\n    if (_6209)\n    {\n        _6288 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6288 = _6209;\n    }\n    bool _6294;\n    if (_6288)\n    {\n        _6294 = _10466 > 0.0;\n    }\n    else\n    {\n        _6294 = _6288;\n    }\n    if (_6294)\n    {\n        float _6301;\n        if (_6180.type == 0)\n        {\n            _6301 = 1000000000.0;\n        }\n        else\n        {\n            _6301 = _6180._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6180.direction;\n        float param_18 = _6301;\n        float _6319 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10467 *= _6319;\n        _10465 *= _6319;\n    }\n    float _6332 = _10466;\n    float _6333 = _6332 * _6154;\n    _10466 = _6333;\n    vec3 _6337 = _10465;\n    vec3 _6338 = _6337 * _6154;\n    _10465 = _6338;\n    return LightSample(_6180.direction, _6338, _6333, _10467, _6180._distance, _6180.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4635 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4638;\n            if (_4635 == 0)\n            {\n                _4638 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4646;\n                if (_4635 == 1)\n                {\n                    _4646 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4654;\n                    if (_4635 == 2)\n                    {\n                        _4654 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4662;\n                        if (_4635 == 3)\n                        {\n                            _4662 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4672 = bvec3(_4635 == 4);\n                            _4662 = vec3(_4672.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4672.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4672.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4654 = _4662;\n                    }\n                    _4646 = _4654;\n                }\n                _4638 = _4646;\n            }\n            paint = mix(_4638, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4694 = int(fa_shadows[25].x + 0.5);\n    float _4704 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4707 = _4694 > 0;\n    bool _4716;\n    if (_4707)\n    {\n        int param = _4694 - 1;\n        _4716 = _4704 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4716 = _4707;\n    }\n    if (_4716)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4720 = _4694 > 1;\n        bool _4727;\n        if (_4720)\n        {\n            _4727 = _4704 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4727 = _4720;\n        }\n        if (_4727)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4731 = _4694 > 2;\n        bool _4738;\n        if (_4731)\n        {\n            _4738 = _4704 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4738 = _4731;\n        }\n        if (_4738)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4742 = _4694 > 3;\n        bool _4749;\n        if (_4742)\n        {\n            _4749 = _4704 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4749 = _4742;\n        }\n        if (_4749)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _9362 = int(fa_pv_info.x + 0.5);\n    vec3 _9366;\n    if (_9362 == 0)\n    {\n        _9366 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _9373;\n        if (_9362 == 1)\n        {\n            _9373 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _9383 = bvec3(_9362 == 2);\n            _9373 = vec3(_9383.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _9383.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _9383.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _9366 = _9373;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _9366 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6416 = ivec2(frag) & ivec2(3);\n    int _6419 = _6416.x;\n    int _6422 = _6416.y;\n    int _6423 = _6422 & 1;\n    int _6436 = _6422 >> 1;\n    return (float((4 * ((2 * ((_6419 & 1) ^ _6423)) + _6423)) + ((2 * ((_6419 >> 1) ^ _6436)) + _6436)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6459 = fa_mesh_fs_params[55].z > 0.5;\n    if (_6459)\n    {\n        vec3 param = c;\n        vec3 _6464 = fa_linear_to_srgb(param);\n        c = _6464;\n    }\n    float _6469 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _6474;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _6484;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n        {\n            _6484 = fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _6484 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6484, 0.0);\n        _6474 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6474 = 0.5;\n    }\n    c = floor((c * _6469) + vec3(_6474)) / vec3(_6469);\n    if (_6459)\n    {\n        vec3 param_2 = c;\n        vec3 _6514 = fa_srgb_to_linear(param_2);\n        c = _6514;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _10168 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10168 = -_10168;\n    }\n    vec2 param = fa_uv;\n    vec2 _9616 = fa_retro_uv(param);\n    bool _9623 = fa_mesh_fs_params[66].x > 0.0;\n    bool _9631;\n    if (_9623)\n    {\n        _9631 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _9631 = _9623;\n    }\n    vec4 _9632;\n    if (_9631)\n    {\n        _9632 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _9632 = fa_mesh_fs_params[0];\n    }\n    vec3 _9644 = normalize(_9632.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10168, fa_world_tangent, _9616, fa_vertex_color, _9644, gl_FrontFacing);\n    Surface _9652 = fa_standard_surface(param_2);\n    vec3 _10207 = _9652.albedo;\n    float _10208 = _9652.alpha;\n    vec3 _10209 = _9652.normal;\n    float _10210 = _9652.metallic;\n    float _10211 = _9652.roughness;\n    float _10212 = _9652.occlusion;\n    vec3 _10213 = _9652.emission;\n    float _10214 = _9652.clearcoat;\n    float _10215 = _9652.clearcoat_roughness;\n    vec3 _10216 = _9652.sheen_color;\n    float _10217 = _9652.sheen_roughness;\n    float _10218 = _9652.anisotropy;\n    float _10219 = _9652.anisotropy_rotation;\n    float _10220 = _9652.specular;\n    float _10221 = _9652.ior;\n    vec3 _10222 = _9652.specular_color;\n    float _10223 = _9652.transmission;\n    float _10224 = _9652.thickness;\n    vec3 _10225 = _9652.attenuation_color;\n    float _10226 = _9652.attenuation_distance;\n    float _10227 = _9652.hair;\n    float _10228 = _9652.hair_shift;\n    float _10229 = _9652.hair_secondary_shift;\n    vec3 _10230 = _9652.hair_secondary_color;\n    float _10231 = _9652.hair_wrap;\n    vec2 _10232 = _9652.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10168, fa_world_tangent, _9616, fa_vertex_color, _9644, gl_FrontFacing);\n    Surface param_4 = _9652;\n    surface(param_3, param_4);\n    _10207 = param_4.albedo;\n    _10208 = param_4.alpha;\n    _10209 = param_4.normal;\n    _10210 = param_4.metallic;\n    _10211 = param_4.roughness;\n    _10212 = param_4.occlusion;\n    _10213 = param_4.emission;\n    _10214 = param_4.clearcoat;\n    _10215 = param_4.clearcoat_roughness;\n    _10216 = param_4.sheen_color;\n    _10217 = param_4.sheen_roughness;\n    _10218 = param_4.anisotropy;\n    _10219 = param_4.anisotropy_rotation;\n    _10220 = param_4.specular;\n    _10221 = param_4.ior;\n    _10222 = param_4.specular_color;\n    _10223 = param_4.transmission;\n    _10224 = param_4.thickness;\n    _10225 = param_4.attenuation_color;\n    _10226 = param_4.attenuation_distance;\n    _10227 = param_4.hair;\n    _10228 = param_4.hair_shift;\n    _10229 = param_4.hair_secondary_shift;\n    _10230 = param_4.hair_secondary_color;\n    _10231 = param_4.hair_wrap;\n    _10232 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10168;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10207 = param_7;\n    _10209 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10207, _10208, _10209, _10210, _10211, _10212, _10213, _10214, _10215, _10216, _10217, _10218, _10219, _10220, _10221, _10222, _10223, _10224, _10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232);\n        vec3 param_10 = _10168;\n        fa_apply_weather(param_9, param_10);\n        _10207 = param_9.albedo;\n        _10208 = param_9.alpha;\n        _10209 = param_9.normal;\n        _10210 = param_9.metallic;\n        _10211 = param_9.roughness;\n        _10212 = param_9.occlusion;\n        _10213 = param_9.emission;\n        _10214 = param_9.clearcoat;\n        _10215 = param_9.clearcoat_roughness;\n        _10216 = param_9.sheen_color;\n        _10217 = param_9.sheen_roughness;\n        _10218 = param_9.anisotropy;\n        _10219 = param_9.anisotropy_rotation;\n        _10220 = param_9.specular;\n        _10221 = param_9.ior;\n        _10222 = param_9.specular_color;\n        _10223 = param_9.transmission;\n        _10224 = param_9.thickness;\n        _10225 = param_9.attenuation_color;\n        _10226 = param_9.attenuation_distance;\n        _10227 = param_9.hair;\n        _10228 = param_9.hair_shift;\n        _10229 = param_9.hair_secondary_shift;\n        _10230 = param_9.hair_secondary_color;\n        _10231 = param_9.hair_wrap;\n        _10232 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10207;\n    }\n    else\n    {\n        vec3 _9703 = _10209;\n        vec3 _9704 = normalize(_9703);\n        bool _9710 = fa_mesh_fs_params[54].y > 0.5;\n        bool _9716;\n        if (_9710)\n        {\n            _9716 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _9716 = _9710;\n        }\n        if (_9716)\n        {\n            vec3 param_11 = _9704;\n            vec3 param_12 = _9644;\n            fa_pv_apply(param_11, param_12);\n        }\n        _10209 = _9704;\n        vec3 param_13 = _9704;\n        SurfaceInput param_14 = SurfaceInput(fa_world_pos, _10168, fa_world_tangent, _9616, fa_vertex_color, _9644, gl_FrontFacing);\n        Surface param_15 = Surface(_10207, _10208, _10209, _10210, _10211, _10212, _10213, _10214, _10215, _10216, _10217, _10218, _10219, _10220, _10221, _10222, _10223, _10224, _10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232);\n        vec3 param_16 = fa_indirect_diffuse(param_13);\n        vec3 lit = ambient(param_14, param_15, param_16);\n        int _9739 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9739; ln++)\n        {\n            int param_17 = ln;\n            int _9752 = fa_cl_light(param_17);\n            int param_18 = _9752;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9752;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10168;\n            vec3 param_22 = _10168;\n            vec3 param_23 = _10168;\n            bool param_24 = true;\n            LightSample _9773 = fa_light_shadowed(param_19, param_20, param_21, param_22, param_23, param_24);\n            SurfaceInput param_25 = SurfaceInput(fa_world_pos, _10168, fa_world_tangent, _9616, fa_vertex_color, _9644, gl_FrontFacing);\n            Surface param_26 = Surface(_10207, _10208, _10209, _10210, _10211, _10212, _10213, _10214, _10215, _10216, _10217, _10218, _10219, _10220, _10221, _10222, _10223, _10224, _10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232);\n            LightSample param_27 = _9773;\n            lit += light(param_25, param_26, param_27);\n        }\n        result = lit;\n    }\n    vec3 _9788 = result;\n    vec3 _9789 = _9788 + _10213;\n    result = _9789;\n    vec3 param_28 = _9789;\n    vec3 param_29 = fa_world_pos;\n    vec3 _9795 = fa_shadow_debug(param_28, param_29);\n    result = _9795;\n    vec3 param_30 = _9795;\n    result = fa_pv_debug(param_30);\n    bool _9801 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9808;\n    if (!_9801)\n    {\n        _9808 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9808 = _9801;\n    }\n    if (_9808)\n    {\n        bool _9824;\n        if (_9623)\n        {\n            _9824 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _9824 = _9623;\n        }\n        vec4 _9825;\n        if (_9824)\n        {\n            _9825 = fa_mesh_fs_params[65];\n        }\n        else\n        {\n            _9825 = fa_mesh_fs_params[0];\n        }\n        vec3 _9835 = fa_world_pos - _9825.xyz;\n        float _9841 = dot(_9835, fa_mesh_fs_params[9].xyz);\n        bool _9845 = fa_mesh_fs_params[9].w > 0.5;\n        float _9846;\n        if (_9845)\n        {\n            _9846 = _9841;\n        }\n        else\n        {\n            _9846 = length(_9835);\n        }\n        float _9858 = _9846 - fa_mesh_fs_params[8].x;\n        if (_9858 > 0.0)\n        {\n            float _9867 = fa_mesh_fs_params[7].w * _9858;\n            float tau = _9867 * _9867;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9883;\n                if (_9845)\n                {\n                    _9883 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9841);\n                }\n                else\n                {\n                    bool _9903;\n                    if (_9623)\n                    {\n                        _9903 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n                    }\n                    else\n                    {\n                        _9903 = _9623;\n                    }\n                    vec4 _9904;\n                    if (_9903)\n                    {\n                        _9904 = fa_mesh_fs_params[65];\n                    }\n                    else\n                    {\n                        _9904 = fa_mesh_fs_params[0];\n                    }\n                    _9883 = _9904.y;\n                }\n                float _9923 = mix(_9883, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9846, 0.0, 1.0));\n                float _9927 = fa_world_pos.y - _9923;\n                float _9932 = _9923 - fa_mesh_fs_params[8].z;\n                float _9937 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9940 = _9932 <= 0.0;\n                bool _9941 = !_9940;\n                bool _9947;\n                if (_9941)\n                {\n                    _9947 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9947 = _9940;\n                }\n                float _9948;\n                if (_9947)\n                {\n                    _9948 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9948 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9932, 80.0));\n                }\n                bool _9975;\n                if (_9941)\n                {\n                    _9975 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9975 = _9940;\n                }\n                float _9976;\n                if (_9975)\n                {\n                    _9976 = fa_mesh_fs_params[8].y * _9932;\n                }\n                else\n                {\n                    _9976 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9932, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10001 = _9937 <= 0.0;\n                bool _10008;\n                if (!_10001)\n                {\n                    _10008 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10008 = _10001;\n                }\n                float _10009;\n                if (_10008)\n                {\n                    _10009 = fa_mesh_fs_params[8].y * _9937;\n                }\n                else\n                {\n                    _10009 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9937, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10036;\n                if (abs(_9927) < 0.001000000047497451305389404296875)\n                {\n                    _10036 = _9948;\n                }\n                else\n                {\n                    _10036 = (_10009 - _9976) / _9927;\n                }\n                tau += (_9858 * max(_10036, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_9846 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_31 = result;\n        vec3 _10106 = fa_retro_depth(param_31);\n        result = _10106;\n    }\n    fa_frag_color = vec4(result, _10208);\n}\n\n",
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
            "inst_name": "_676",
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
            "inst_name": "_2351",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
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
            "inst_name": "_2351",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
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
            "inst_name": "_2351",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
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
            "inst_name": "_2351",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[67];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _209;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    vec3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    vec3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    vec3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _262 = fa_tex_fix(param_2, param_3);\n    vec4 _1024 = base_t;\n    _1024.x = _262.x;\n    _1024.y = _262.y;\n    _1024.z = _262.z;\n    base_t = _1024;\n    vec4 _278 = (_1024 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _967 = i.world_normal;\n    vec2 _990 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _317 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_317 * 2.0) - vec3(1.0);\n        bool _325 = fa_mesh_fs_params[58].w > 0.5;\n        bool _332;\n        if (_325)\n        {\n            _332 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _990 = m.xy;\n        }\n        else\n        {\n            vec3 _341 = m;\n            vec2 _343 = _341.xy * fa_mesh_fs_params[6].x;\n            vec3 _1032 = _341;\n            _1032.x = _343.x;\n            _1032.y = _343.y;\n            m = _1032;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1032;\n            _967 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _374 = fa_tex_fix(param_12, param_13);\n    vec4 _1035 = mrt;\n    _1035.x = _374.x;\n    _1035.y = _374.y;\n    _1035.z = _374.z;\n    mrt = _1035;\n    vec4 _406 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _450 = fa_tex_fix(param_20, param_21);\n    float _972 = fa_mesh_fs_params[20].x;\n    float _973 = fa_mesh_fs_params[20].y;\n    float _976 = fa_mesh_fs_params[20].z;\n    float _975 = fa_mesh_fs_params[21].w;\n    float _978 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _972 *= _418.y;\n            _973 *= _418.z;\n            _975 *= _406.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _976 *= mrt.x;\n            _978 *= mrt.w;\n        }\n    }\n    return Surface(_278.xyz, _278.w, _967, clamp(fa_mesh_fs_params[5].x * _374.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _374.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_418.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _450), _972, _973, fa_mesh_fs_params[21].xyz, _975, _976, fa_mesh_fs_params[20].w, _978, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _990);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _838 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _838 = -_838;\n    }\n    vec2 param = fa_uv;\n    vec2 _620 = fa_retro_uv(param);\n    bool _628 = fa_mesh_fs_params[66].x > 0.0;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    vec4 _637;\n    if (_636)\n    {\n        _637 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _637 = fa_mesh_fs_params[0];\n    }\n    vec3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _838, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _838, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _665 = normalize(param_3.normal);\n    vec3 _680 = normalize(vec3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    vec2 e = _680.xy / vec2((abs(_680.x) + abs(_680.y)) + abs(_692));\n    if (_692 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
