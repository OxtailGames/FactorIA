{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
  "slang": "glsl430",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6273;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _6273 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6273 = uv;\n    }\n    return _6273;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1595 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1602;\n    if (!_1595)\n    {\n        _1602 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1602 = _1595;\n    }\n    bool _1610;\n    if (!_1602)\n    {\n        _1610 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1610 = _1602;\n    }\n    bool _1617;\n    if (!_1610)\n    {\n        _1617 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1617 = _1610;\n    }\n    bool _1624;\n    if (!_1617)\n    {\n        _1624 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1624 = _1617;\n    }\n    if (_1624)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1634 = vec4(world_pos, 1.0);\n    float _1640 = dot(fa_mesh_fs_params[16], _1634);\n    if (!(_1640 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1662 = vec2(dot(fa_mesh_fs_params[14], _1634), dot(fa_mesh_fs_params[15], _1634)) / vec2(_1640);\n    int _1666 = int(fa_mesh_fs_params[18].x);\n    int _1670 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1670) + clamp(int(floor(((_1662.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1670 - 1)) * _1666)) + clamp(int(floor(((_1662.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1666 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1746 = fa_cluster_texel(param);\n    return ivec2(int(_1746.x), int(_1746.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5957 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5960 = fwidth(_5957);\n    bool _5963 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5970;\n    if (!_5963)\n    {\n        _5970 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5970 = _5963;\n    }\n    if (_5970)\n    {\n        fa_rt_slope = min(1.5 * _5960, 0.100000001490116119384765625 * _5957);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5985 = fa_cluster_lookup(param);\n    fa_cl_slot = _5985.x;\n    fa_cl_local = _5985.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6257 = fa_linear_to_srgb(param);\n        c = _6257;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6265 = fa_srgb_to_linear(param_1);\n            c = _6265;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _454;\n    if (i.front_facing)\n    {\n        _454 = i.world_normal;\n    }\n    else\n    {\n        _454 = -i.world_normal;\n    }\n    vec3 _478 = normalize(i.world_tangent.xyz - (_454 * dot(_454, i.world_tangent.xyz)));\n    vec3 _505 = normalize(((_478 * m.x) + ((cross(_454, _478) * i.world_tangent.w) * m.y)) + (_454 * m.z));\n    vec3 _508;\n    if (i.front_facing)\n    {\n        _508 = _505;\n    }\n    else\n    {\n        _508 = -_505;\n    }\n    return _508;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6419 = fa_tex_fix(param_2, param_3);\n    vec4 _10339 = base_t;\n    _10339.x = _6419.x;\n    _10339.y = _6419.y;\n    _10339.z = _6419.z;\n    base_t = _10339;\n    vec4 _6433 = (_10339 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10081 = i.world_normal;\n    vec2 _10104 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6468 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6468 * 2.0) - vec3(1.0);\n        bool _6475 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6482;\n        if (_6475)\n        {\n            _6482 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6482 = _6475;\n        }\n        if (_6482)\n        {\n            _10104 = m.xy;\n        }\n        else\n        {\n            vec3 _6491 = m;\n            vec2 _6493 = _6491.xy * fa_mesh_fs_params[6].x;\n            vec3 _10347 = _6491;\n            _10347.x = _6493.x;\n            _10347.y = _6493.y;\n            m = _10347;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10347;\n            _10081 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6523 = fa_tex_fix(param_12, param_13);\n    vec4 _10350 = mrt;\n    _10350.x = _6523.x;\n    _10350.y = _6523.y;\n    _10350.z = _6523.z;\n    mrt = _10350;\n    vec4 _6553 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6553.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6564 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6596 = fa_tex_fix(param_20, param_21);\n    float _10086 = fa_mesh_fs_params[20].x;\n    float _10087 = fa_mesh_fs_params[20].y;\n    float _10090 = fa_mesh_fs_params[20].z;\n    float _10089 = fa_mesh_fs_params[21].w;\n    float _10092 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10086 *= _6564.y;\n            _10087 *= _6564.z;\n            _10089 *= _6553.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10090 *= mrt.x;\n            _10092 *= mrt.w;\n        }\n    }\n    return Surface(_6433.xyz, _6433.w, _10081, clamp(fa_mesh_fs_params[5].x * _6523.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6523.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6564.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6596), _10086, _10087, fa_mesh_fs_params[21].xyz, _10089, _10090, fa_mesh_fs_params[20].w, _10092, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10104);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1826 = rect.zw - rect.xy;\n    vec2 _1830 = _1826 * atlas;\n    vec2 _1834 = ddx * _1830;\n    vec2 _1838 = ddy * _1830;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1826), clamp(0.5 * log2(max(max(dot(_1834, _1834), dot(_1838, _1838)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1871 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1878;\n    if (!_1871)\n    {\n        _1878 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1878 = _1871;\n    }\n    if (_1878)\n    {\n        return;\n    }\n    vec3 _1884 = dFdx(world_pos);\n    vec3 _1887 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1891 = fa_cluster_texel(param);\n    int _1895 = int(_1891.w);\n    if (_1895 < 1)\n    {\n        return;\n    }\n    int _1905 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1905;\n    vec4 _1909 = fa_light_texel(param_1);\n    vec2 _1912 = _1909.yz;\n    int _1916 = int(_1909.w);\n    int param_2 = _1905 + 1;\n    vec4 _1921 = fa_light_texel(param_2);\n    float _1922 = _1921.x;\n    int _1928 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1932 = int(_1891.z);\n    vec3 _2197;\n    for (int k = 0; k < _1895; k++)\n    {\n        int _1945 = _1932 + k;\n        int param_3 = _1916 + (_1945 >> 2);\n        int _1962 = (_1905 + 2) + (int(fa_light_texel(param_3)[_1945 & 3]) * 7);\n        int param_4 = _1962 + 6;\n        vec4 _1967 = fa_light_texel(param_4);\n        if (((int(_1967.w + 0.5) >> _1928) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1962;\n        vec4 _1982 = fa_light_texel(param_5);\n        int param_6 = _1962 + 1;\n        vec4 _1987 = fa_light_texel(param_6);\n        int param_7 = _1962 + 2;\n        vec4 _1992 = fa_light_texel(param_7);\n        vec3 _1995 = _1982.xyz;\n        float _2000 = dot(_1995, world_pos) + _1982.w;\n        vec3 _2002 = _1987.xyz;\n        float _2007 = dot(_2002, world_pos) + _1987.w;\n        vec3 _2009 = _1992.xyz;\n        float _2014 = dot(_2009, world_pos) + _1992.w;\n        bool _2019 = abs(_2000) > 0.5;\n        bool _2027;\n        if (!_2019)\n        {\n            _2027 = abs(_2007) > 0.5;\n        }\n        else\n        {\n            _2027 = _2019;\n        }\n        bool _2035;\n        if (!_2027)\n        {\n            _2035 = abs(_2014) > 0.5;\n        }\n        else\n        {\n            _2035 = _2027;\n        }\n        if (_2035)\n        {\n            continue;\n        }\n        float _2050 = clamp(dot(geo_normal, normalize(_2009)) * _1967.z, 0.0, 1.0);\n        if (_2050 <= 0.0)\n        {\n            continue;\n        }\n        float _2070 = (clamp((0.5 - abs(_2014)) * 10.0, 0.0, 1.0) * _2050) * _1967.x;\n        vec2 _2078 = vec2(_2000 + 0.5, 0.5 - _2007);\n        vec2 _2088 = vec2(dot(_1995, _1884), dot(_2002, _1884));\n        vec2 _2098 = vec2(dot(_1995, _1887), dot(_2002, _1887));\n        int param_8 = _1962 + 5;\n        vec4 _2103 = fa_light_texel(param_8);\n        int param_9 = _1962 + 3;\n        vec4 _2108 = fa_light_texel(param_9);\n        int param_10 = _1962 + 4;\n        vec4 _2113 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2103.xyz;\n        bool _2123 = _2108.z > _2108.x;\n        if (_2123)\n        {\n            vec4 param_11 = _2108;\n            vec2 param_12 = _2078;\n            vec2 param_13 = _1912;\n            vec2 param_14 = _2088;\n            vec2 param_15 = _2098;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1922 > 0.5) && (_1922 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2149 = fa_dc_to_linear(param_16);\n                vec4 _10182 = tx;\n                _10182.x = _2149.x;\n                _10182.y = _2149.y;\n                _10182.z = _2149.z;\n                tx = _10182;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2070 * tex_a) * _2103.w, 0.0, 1.0)));\n        if (_2113.z > _2113.x)\n        {\n            vec4 param_17 = _2113;\n            vec2 param_18 = _2078;\n            vec2 param_19 = _1912;\n            vec2 param_20 = _2088;\n            vec2 param_21 = _2098;\n            vec4 _2193 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1922 > 1.5)\n            {\n                vec3 param_22 = _2193.xyz;\n                vec3 _2203 = fa_dc_to_srgb(param_22);\n                _2197 = _2203;\n            }\n            else\n            {\n                _2197 = _2193.xyz;\n            }\n            vec3 _2212 = (_2197 * 2.0) - vec3(1.0);\n            vec2 _2217 = _2212.xy * _1967.y;\n            vec3 _2239 = (normalize(_1995) * _2217.x) + (normalize(_2002) * _2217.y);\n            vec3 _2242 = normalize(normal);\n            normal = normalize(mix(_2242, normalize((_2242 * max(_2212.z, 0.0500000007450580596923828125)) + (_2239 - (_2242 * dot(_2242, _2239)))), vec3(clamp(_2070 * (_2123 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _6931 = ix < org.x;\n    bool _6940;\n    if (!_6931)\n    {\n        _6940 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6940 = _6931;\n    }\n    bool _6948;\n    if (!_6940)\n    {\n        _6948 = iz < org.y;\n    }\n    else\n    {\n        _6948 = _6940;\n    }\n    bool _6957;\n    if (!_6948)\n    {\n        _6957 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6957 = _6948;\n    }\n    if (_6957)\n    {\n        return 0.0;\n    }\n    int _6967 = ((ix & 31) * 32) + (iz & 31);\n    int _6972 = base + (_6967 >> 2);\n    vec4 _6983 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_6972 & 1023, _6972 >> 10), 0);\n    int _6986 = _6967 & 3;\n    float _6990;\n    if (_6986 == 0)\n    {\n        _6990 = _6983.x;\n    }\n    else\n    {\n        float _6998;\n        if (_6986 == 1)\n        {\n            _6998 = _6983.y;\n        }\n        else\n        {\n            float _7006;\n            if (_6986 == 2)\n            {\n                _7006 = _6983.z;\n            }\n            else\n            {\n                _7006 = _6983.w;\n            }\n            _6998 = _7006;\n        }\n        _6990 = _6998;\n    }\n    return float(y < (_6990 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _7036 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _7041 = _7036.xz - vec2(0.5);\n    vec2 _7044 = floor(_7041);\n    vec2 _7048 = _7041 - _7044;\n    int _7052 = int(_7044.x);\n    int _7056 = int(_7044.y);\n    int _7060 = int(fa_mesh_fs_params[62].x);\n    ivec2 _7068 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _7052;\n    int param_1 = _7056;\n    float _7076 = _7036.y;\n    float param_2 = _7076;\n    int param_3 = _7060;\n    ivec2 param_4 = _7068;\n    int _7084 = _7052 + 1;\n    int param_5 = _7084;\n    int param_6 = _7056;\n    float param_7 = _7076;\n    int param_8 = _7060;\n    ivec2 param_9 = _7068;\n    int _7098 = _7056 + 1;\n    int param_10 = _7052;\n    int param_11 = _7098;\n    float param_12 = _7076;\n    int param_13 = _7060;\n    ivec2 param_14 = _7068;\n    int param_15 = _7084;\n    int param_16 = _7098;\n    float param_17 = _7076;\n    int param_18 = _7060;\n    ivec2 param_19 = _7068;\n    float _7128 = _7048.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7128), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7128), _7048.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _6718 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _6728 = _6718 + vec3(dot(_6718, _6718.yzx + vec3(33.3300018310546875)));\n    return fract((_6728.x + _6728.y) * _6728.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _6742 = floor(p);\n    vec2 _6745 = fract(p);\n    vec2 _6753 = (_6745 * _6745) * (vec2(3.0) - (_6745 * 2.0));\n    vec2 _6758 = mod(_6742, vec2(period));\n    vec2 _6765 = mod(_6742 + vec2(1.0), vec2(period));\n    vec2 param = _6758;\n    vec2 param_1 = vec2(_6765.x, _6758.y);\n    float _6777 = _6753.x;\n    vec2 param_2 = vec2(_6758.x, _6765.y);\n    vec2 param_3 = _6765;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6777), mix(fa_hash21(param_2), fa_hash21(param_3), _6777), _6753.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _6820 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6820 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _6828 = xz * 3.0;\n    vec2 _6834 = mod(floor(_6828), vec2(3840.0));\n    vec2 param = _6834 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _6852 = fract(_6828) - vec2(0.5);\n    vec2 param_1 = _6834 + vec2(3.0);\n    vec2 param_2 = _6834 + vec2(29.0);\n    vec2 _6870 = _6852 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _6834 + vec2(17.0);\n    float _6882 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _6885 = length(_6870);\n    float _6890 = _6885 - (_6882 * 0.3499999940395355224609375);\n    return (_6870 / vec2(max(_6885, 9.9999997473787516355514526367188e-05))) * ((sin(_6890 * 70.0) * (((1.0 - _6882) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6890)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_6852.x), abs(_6852.y))))) * _6820);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _7144 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _7144;\n    float _7148 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _7148;\n    float _7152 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _7152;\n    if (((_7144 <= 0.0) && (_7148 <= 0.0)) && (_7152 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _7170 = 1.0 - fa_shelter(param);\n    float _7172 = wet;\n    float _7173 = _7172 * _7170;\n    wet = _7173;\n    float _7175 = snow;\n    float _7176 = _7175 * _7170;\n    snow = _7176;\n    float _7178 = pud;\n    float _7179 = _7178 * _7170;\n    pud = _7179;\n    if (((_7173 <= 0.0) && (_7176 <= 0.0)) && (_7179 <= 0.0))\n    {\n        return;\n    }\n    vec3 _7194 = s.normal;\n    float _7198 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_7194).y);\n    float _7201 = s.metallic;\n    float _7203 = 1.0 - clamp(_7201, 0.0, 1.0);\n    float _7207 = 1.0 - _7198;\n    float _7208 = wet * _7207;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7208) * _7203));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _7208);\n    float _7231 = (0.300000011920928955078125 * _7208) * _7203;\n    if (_7231 > s.clearcoat)\n    {\n        s.clearcoat = _7231;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7244;\n    if (pud > 0.0)\n    {\n        _7244 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7244 = 0.0;\n    }\n    if (_7244 > 0.0)\n    {\n        vec2 _7262 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _7262 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_7262 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7296 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7244) * _7207;\n        if (_7296 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_7296));\n            float _7311 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_7311 > 0.0)\n            {\n                vec2 param_5 = _7262;\n                float param_6 = _7311;\n                float param_7 = fa_footprint;\n                vec2 _7323 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_7323.x, 0.0, _7323.y) * _7296);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7296));\n            s.metallic *= (1.0 - _7296);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7296);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7296);\n            s.clearcoat = max(s.clearcoat, _7296);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_7198 * 0.949999988079071044921875));\n    s.metallic *= _7207;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7198);\n    s.clearcoat *= _7207;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _8031 = float(3 << rootLevel);\n    float span = _8031;\n    vec3 _8037 = floor(rel / vec3(_8031));\n    bool _8040 = any(lessThan(_8037, vec3(0.0)));\n    bool _8048;\n    if (!_8040)\n    {\n        _8048 = any(greaterThanEqual(_8037, dims));\n    }\n    else\n    {\n        _8048 = _8040;\n    }\n    if (_8048)\n    {\n        return 0;\n    }\n    int _8068 = int((_8037.x + (dims.x * (_8037.y + (dims.y * _8037.z)))) + 0.5);\n    int param = base + (_8068 / 4);\n    int code = int(fa_light_texel(param)[_8068 & 3]);\n    vec3 org = _8037 * span;\n    int _8086 = rootLevel + 2;\n    for (int k = 0; (k < _8086) && (code > 0); k++)\n    {\n        float _8099 = span;\n        float _8100 = _8099 * 0.5;\n        span = _8100;\n        vec3 _8102 = org;\n        vec3 _8107 = step(_8102 + vec3(_8100), rel);\n        org = _8102 + (_8107 * _8100);\n        int _8125 = int(((_8107.x + (2.0 * _8107.y)) + (4.0 * _8107.z)) + 0.5);\n        int param_1 = (base + code) + (_8125 / 4);\n        code = int(fa_light_texel(param_1)[_8125 & 3]);\n    }\n    int _8142;\n    if (code < 0)\n    {\n        _8142 = -code;\n    }\n    else\n    {\n        _8142 = 0;\n    }\n    return _8142;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5415 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5418 = _5415.x;\n    float _5420 = _5415.z;\n    vec2 e = vec2(_5418, _5420);\n    if (_5415.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5420)) * ((_5418 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5418)) * ((_5420 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _8157 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _8165 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _8173 = fa_light_texel(param_2);\n    float _8177 = max(_8157.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8185 = (fa_world_pos - _8157.xyz) / vec3(_8177);\n    int _8192 = region + int(_8173.x + 0.5);\n    int param_3 = _8192;\n    vec3 param_4 = _8185;\n    vec3 param_5 = _8165.xyz;\n    int param_6 = int(_8165.w + 0.5);\n    int _8206 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8206 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _8220 = _8185 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8224 = _8192 + _8206;\n    int param_7 = _8224;\n    vec4 _8226 = fa_light_texel(param_7);\n    bool _8230 = _8226.x < 0.0;\n    int _8233;\n    if (_8230)\n    {\n        _8233 = min(int(_8226.y + 0.5), 8);\n    }\n    else\n    {\n        _8233 = 1;\n    }\n    float _8247 = 0.3257350027561187744140625 * n.y;\n    float _8251 = 0.3257350027561187744140625 * n.z;\n    float _8255 = 0.3257350027561187744140625 * n.x;\n    float _8262 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8269 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8278 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8285 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8298 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8308 = 8 + int(_8173.w);\n    int _8320;\n    float _8454;\n    float _8467;\n    float _8481;\n    for (int i = 0; i < _8233; i++)\n    {\n        if (_8230)\n        {\n            int param_8 = (_8224 + 1) + (i / 4);\n            _8320 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8320 = _8206;\n        }\n        int _8342 = _8192 + _8320;\n        int param_9 = _8342;\n        vec4 _8344 = fa_light_texel(param_9);\n        int _8349 = int(_8344.x + 0.5);\n        float _8353 = float(1 << _8349);\n        vec3 spot = _8185;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8230)\n        {\n            vec3 _8362 = spot;\n            vec3 _8364 = _8344.yzw;\n            vec3 _8371 = clamp(_8362, _8364, _8364 + vec3(3.0 * _8353));\n            float _8378 = 1.0 - (length(_8362 - _8371) / _8353);\n            within = _8378;\n            spot = _8371;\n            if (!(_8378 > 0.0))\n            {\n                continue;\n            }\n            float _8388 = 1.0 - within;\n            pull = within / max(_8388 * _8388, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8177 * _8353;\n            info.x = float(_8349);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _8411 = _8344.yzw;\n        vec3 _8415 = (spot - _8411) / vec3(_8353);\n        vec3 _8418 = floor(_8415);\n        vec3 _8419 = clamp(_8418, vec3(0.0), vec3(2.0));\n        vec3 _8424 = clamp(_8415 - _8419, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        for (int k = 0; k < _8308; k++)\n        {\n            float _8440 = float(k & 1);\n            float _8444 = float((k >> 1) & 1);\n            float _8448 = float((k >> 2) & 1);\n            if (_8440 > 0.5)\n            {\n                _8454 = _8424.x;\n            }\n            else\n            {\n                _8454 = 1.0 - _8424.x;\n            }\n            if (_8444 > 0.5)\n            {\n                _8467 = _8424.y;\n            }\n            else\n            {\n                _8467 = 1.0 - _8424.y;\n            }\n            if (_8448 > 0.5)\n            {\n                _8481 = _8424.z;\n            }\n            else\n            {\n                _8481 = 1.0 - _8424.z;\n            }\n            float w = (_8454 * _8467) * _8481;\n            vec3 _8495 = _8419 + vec3(_8440, _8444, _8448);\n            int _8508 = int(((_8495.x + (4.0 * _8495.y)) + (16.0 * _8495.z)) + 0.5);\n            int param_10 = (_8342 + 1) + (_8508 / 4);\n            int _8522 = int(fa_light_texel(param_10)[_8508 & 3]);\n            if (_8522 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_8522 < 0))\n            {\n                continue;\n            }\n            vec2 _8549 = vec2(float(_8522 % 102) * 10.0, 1024.0 + (float(_8522 / 102) * 11.0));\n            vec2 param_11 = _8549 + vec2(9.5, 10.5);\n            vec3 _8568 = ((_8220 - (_8411 + (_8495 * _8353))) * _8177) - fa_gi_fetch(param_11).xyz;\n            float _8571 = length(_8568);\n            if (_8571 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _8580 = _8568 / vec3(_8571);\n                float _8587 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_8580, n)) * 0.5);\n                w *= (_8587 * _8587);\n                vec3 param_12 = _8580;\n                vec2 param_13 = (_8549 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                vec4 _8604 = fa_gi_fetch(param_13);\n                float _8611 = min(_8571 / _8173.y, 1.0);\n                float _8614 = _8604.x;\n                if (_8611 > _8614)\n                {\n                    float _8627 = max(_8604.y - (_8614 * _8614), 0.0);\n                    float _8632 = _8611 - _8614;\n                    float _8641 = _8627 / max(_8627 + (_8632 * _8632), 9.9999999600419720025001879548654e-13);\n                    w *= ((_8641 * _8641) * _8641);\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _8549 + vec2(0.5, 10.5);\n            vec2 param_15 = _8549 + vec2(1.5, 10.5);\n            vec2 param_16 = _8549 + vec2(2.5, 10.5);\n            vec2 param_17 = _8549 + vec2(3.5, 10.5);\n            vec2 param_18 = _8549 + vec2(4.5, 10.5);\n            vec2 param_19 = _8549 + vec2(5.5, 10.5);\n            vec2 param_20 = _8549 + vec2(6.5, 10.5);\n            vec2 param_21 = _8549 + vec2(7.5, 10.5);\n            vec2 param_22 = _8549 + vec2(8.5, 10.5);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_15).xyz * _8247)) + (fa_gi_fetch(param_16).xyz * _8251)) + (fa_gi_fetch(param_17).xyz * _8255)) + (fa_gi_fetch(param_18).xyz * _8262)) + (fa_gi_fetch(param_19).xyz * _8269)) + (fa_gi_fetch(param_20).xyz * _8278)) + (fa_gi_fetch(param_21).xyz * _8285)) + (fa_gi_fetch(param_22).xyz * _8298)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _8749 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_8749 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_8749 / total));\n        weights += _8749;\n        if ((!_8230) || (_8749 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_8418, vec3(1.0)), 2.0);\n        }\n        if (_8230 && (_8749 > strongest))\n        {\n            strongest = _8749;\n            spacing = _8177 * _8353;\n            info.x = float(_8349);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _8173.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _8827 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _8832 = int(fa_mesh_fs_params[53].z + 0.5);\n    int used = 0;\n    float param_4;\n    vec3 param_5;\n    float spacings[8];\n    vec4 found[8];\n    for (int i = 0; (i < _8832) && (i < 8); i++)\n    {\n        int param = _8827;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _8859 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_8859.w > 0.0))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _8899 = j - 1;\n            found[j] = found[_8899];\n            spacings[j] = spacings[_8899];\n            at = _8899;\n        }\n        found[at] = _8859;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0;\n    vec3 acc = vec3(0.0);\n    for (int k = 0; k < used; k++)\n    {\n        float _8944 = left * found[k].w;\n        bool _8947 = !(left > 0.001000000047497451305389404296875);\n        bool _8954;\n        if (!_8947)\n        {\n            _8954 = !(_8944 > 0.0);\n        }\n        else\n        {\n            _8954 = _8947;\n        }\n        if (_8954)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _8944);\n        left -= _8944;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0 - left;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5395 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5395;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5511 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5516 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5511 > 0.0005000000237487256526947021484375)\n    {\n        if (_5516)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5511;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5511;\n        }\n    }\n    bool _5567 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5567)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5598 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5598)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5516 || _5567) || _5598)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _7412 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _7417 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _7422 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _7427 = fa_light_texel(param_3);\n    bool _7430 = _7427.z < 0.5;\n    bool _7438;\n    if (!_7430)\n    {\n        _7438 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _7438 = _7430;\n    }\n    if (_7438)\n    {\n        return vec3(0.0);\n    }\n    float _7445 = max(_7412.w, 9.9999997473787516355514526367188e-05);\n    vec3 _7448 = _7417.xyz;\n    vec3 _7452 = _7412.xyz;\n    vec3 _7456 = (fa_world_pos - _7452) / vec3(_7445);\n    vec3 _7465 = min(_7456 + vec3(0.5), (_7448 - vec3(0.5)) - _7456);\n    float _7474 = min(_7465.x, min(_7465.y, _7465.z));\n    if (!(_7474 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7489 = _7448 - vec3(1.0);\n    vec3 _7490 = clamp(_7456, vec3(0.0), _7489);\n    vec3 _7498 = min(floor(_7490), max(_7448 - vec3(2.0), vec3(0.0)));\n    vec3 _7502 = _7490 - _7498;\n    vec3 _7514 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7445));\n    int _7519 = int(_7422.y + 0.5);\n    float _7524 = 0.3257350027561187744140625 * n.y;\n    float _7528 = 0.3257350027561187744140625 * n.z;\n    float _7532 = 0.3257350027561187744140625 * n.x;\n    float _7539 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7546 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7555 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7562 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7575 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _7582 = 8 + int(_7427.w);\n    float _7609;\n    float _7622;\n    float _7636;\n    for (int k = 0; k < _7582; k++)\n    {\n        float _7595 = float(k & 1);\n        float _7599 = float((k >> 1) & 1);\n        float _7603 = float((k >> 2) & 1);\n        if (_7595 > 0.5)\n        {\n            _7609 = _7502.x;\n        }\n        else\n        {\n            _7609 = 1.0 - _7502.x;\n        }\n        if (_7599 > 0.5)\n        {\n            _7622 = _7502.y;\n        }\n        else\n        {\n            _7622 = 1.0 - _7502.y;\n        }\n        if (_7603 > 0.5)\n        {\n            _7636 = _7502.z;\n        }\n        else\n        {\n            _7636 = 1.0 - _7502.z;\n        }\n        float _7646 = (_7609 * _7622) * _7636;\n        if (!(_7646 > 0.0))\n        {\n            continue;\n        }\n        vec3 _7659 = min(_7498 + vec3(_7595, _7599, _7603), _7489);\n        int _7679 = int(((_7422.x + _7659.x) + (_7417.x * (_7659.y + (_7417.y * _7659.z)))) + 0.5);\n        vec2 _7693 = vec2(float(_7679 % _7519) * 10.0, 1024.0 + (float(_7679 / _7519) * 11.0));\n        vec2 param_4 = _7693 + vec2(9.5, 10.5);\n        vec4 _7701 = fa_gi_fetch(param_4);\n        bool _7704 = _7701.y < 0.5;\n        bool _7713;\n        if (!_7704)\n        {\n            _7713 = _7701.x > _7427.y;\n        }\n        else\n        {\n            _7713 = _7704;\n        }\n        if (_7713)\n        {\n            continue;\n        }\n        vec3 _7725 = _7514 - (_7452 + (_7659 * _7445));\n        float _7728 = length(_7725);\n        vec3 _7734 = _7725 / vec3(max(_7728, 9.9999997473787516355514526367188e-05));\n        float _7744 = max(9.9999997473787516355514526367188e-05, (dot(-_7734, n) + 1.0) * 0.5);\n        float w = _7646 * (_7744 * _7744);\n        vec3 param_5 = _7734;\n        vec2 param_6 = (_7693 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _7764 = fa_gi_fetch(param_6);\n        float _7771 = _7728 / max(_7422.z, 9.9999997473787516355514526367188e-05);\n        float _7774 = _7764.x;\n        if (_7771 > _7774)\n        {\n            float _7787 = max(_7764.y - (_7774 * _7774), 0.0);\n            float _7792 = _7771 - _7774;\n            float _7801 = _7787 / max(_7787 + (_7792 * _7792), 9.9999999600419720025001879548654e-13);\n            w *= ((_7801 * _7801) * _7801);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _7693 + vec2(0.5, 10.5);\n        vec2 param_8 = _7693 + vec2(1.5, 10.5);\n        vec2 param_9 = _7693 + vec2(2.5, 10.5);\n        vec2 param_10 = _7693 + vec2(3.5, 10.5);\n        vec2 param_11 = _7693 + vec2(4.5, 10.5);\n        vec2 param_12 = _7693 + vec2(5.5, 10.5);\n        vec2 param_13 = _7693 + vec2(6.5, 10.5);\n        vec2 param_14 = _7693 + vec2(7.5, 10.5);\n        vec2 param_15 = _7693 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _7524)) + (fa_gi_fetch(param_9).xyz * _7528)) + (fa_gi_fetch(param_10).xyz * _7532)) + (fa_gi_fetch(param_11).xyz * _7539)) + (fa_gi_fetch(param_12).xyz * _7546)) + (fa_gi_fetch(param_13).xyz * _7555)) + (fa_gi_fetch(param_14).xyz * _7562)) + (fa_gi_fetch(param_15).xyz * _7575)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_7474 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _7928;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _7928 = _7427.x;\n    }\n    else\n    {\n        _7928 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_7422.w * _7928);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _7948 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7956;\n    if (_7948)\n    {\n        _7956 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7956 = _7948;\n    }\n    vec4 _7957;\n    if (_7956)\n    {\n        _7957 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7957 = fa_mesh_fs_params[0];\n    }\n    vec3 _7969 = normalize(_7957.xyz - fa_world_pos);\n    int _7974 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _7979 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _7979) && (k < 8); k++)\n    {\n        int param = _7974 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _7969;\n        vec3 _8004 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8009 = param_3 * left;\n        acc += (_8004 * _8009);\n        left -= _8009;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _9045 = 1.0 - fa_pv_cover;\n    float left = _9045;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_9045 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _9060 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _9060;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9101 = vec4(fa_world_pos, 1.0);\n        vec2 _9120 = vec2(dot(fa_mesh_fs_params[26], _9101), dot(fa_mesh_fs_params[27], _9101)) / vec2(max(dot(fa_mesh_fs_params[28], _9101), 9.9999997473787516355514526367188e-05));\n        float _9129;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9129 = (_9120.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9129 = 0.5 - (_9120.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9120.x * 0.5) + 0.5, _9129) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5925;\n    if (fa_lm.z > 0.5)\n    {\n        _5925 = 0.0;\n    }\n    else\n    {\n        _5925 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _5938 = _5925 < 1.0;\n    bool _5944;\n    if (_5938)\n    {\n        int param = li;\n        _5944 = fa_light_baked(param);\n    }\n    else\n    {\n        _5944 = _5938;\n    }\n    return _5944 ? _5925 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _824 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _837 = (c - (ru * hx)) - p;\n        vec3 _843 = ru * (2.0 * hx);\n        float _849 = max(dot(_843, _843), 9.9999999392252902907785028219223e-09);\n        float _853 = dot(_837, _843);\n        float t = clamp((-_853) / _849, 0.0, 1.0);\n        if (_824)\n        {\n            float _868 = dot(r, _843);\n            float _874 = _849 - (_868 * _868);\n            if (abs(_874) > (9.9999997473787516355514526367188e-06 * _849))\n            {\n                t = clamp(((dot(r, _837) * _868) - _853) / _874, 0.0, 1.0);\n            }\n        }\n        return (p + _837) + (_843 * t);\n    }\n    vec3 q = p;\n    float _906 = dot(r, axis);\n    bool _914;\n    if (_824)\n    {\n        _914 = abs(_906) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _914 = _824;\n    }\n    if (_914)\n    {\n        float _924 = dot(c - p, axis) / _906;\n        if (_924 > 0.0)\n        {\n            q = p + (r * _924);\n        }\n    }\n    vec3 _937 = q - c;\n    vec2 xy = vec2(dot(_937, ru), dot(_937, uu));\n    if (shape > 0.5)\n    {\n        float _952 = length(xy);\n        if (_952 > hx)\n        {\n            xy *= (hx / _952);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _744 = dot(d, right);\n    float _748 = dot(d, up);\n    float _759;\n    if (((_744 * _744) + (_748 * _748)) > 1.0000000133514319600180897396058e-10)\n    {\n        _759 = atan(_748, _744) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _759 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_759 - floor(_759)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _520 = abs(d);\n    float _522 = _520.x;\n    float _524 = _520.y;\n    bool _525 = _522 >= _524;\n    bool _533;\n    if (_525)\n    {\n        _533 = _522 >= _520.z;\n    }\n    else\n    {\n        _533 = _525;\n    }\n    int _534;\n    if (_533)\n    {\n        _534 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _548;\n        if (_524 >= _520.z)\n        {\n            _548 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _548 = (d.z > 0.0) ? 4 : 5;\n        }\n        _534 = _548;\n    }\n    return _534;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _990 = fa_light_base(param);\n    bool _994 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _990;\n    vec4 _998 = fa_light_texel(param_1);\n    int param_2 = _990 + 1;\n    vec4 _1003 = fa_light_texel(param_2);\n    float _1006 = _1003.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1017 = _994 && (_1006 > 2.5);\n    fa_light_is_area = _1017;\n    bool _1019 = _1006 < 0.5;\n    vec3 l;\n    if (_1019)\n    {\n        l = normalize(_998.xyz);\n        if (_994)\n        {\n            int param_3 = _990 + 6;\n            vec4 _1033 = fa_light_texel(param_3);\n            if (_1033.z > 0.5)\n            {\n                int param_4 = _990 + 4;\n                vec4 _1043 = fa_light_texel(param_4);\n                int param_5 = _990 + 5;\n                vec4 _1048 = fa_light_texel(param_5);\n                vec2 param_6 = _1033.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1043.xyz) * _1043.w, (-dot(world_pos, _1048.xyz)) * _1048.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1078 = _998.xyz;\n        vec3 _1080 = _1078 - world_pos;\n        vec3 to_light = _1080;\n        float _1083 = length(_1080);\n        float reach = _1083;\n        bool front = true;\n        if (_1017)\n        {\n            int param_8 = _990 + 7;\n            reach = max(_1083 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _990 + 4;\n            vec4 _1107 = fa_light_texel(param_9);\n            int param_10 = _990 + 5;\n            vec4 _1112 = fa_light_texel(param_10);\n            int param_11 = _990 + 6;\n            vec4 _1117 = fa_light_texel(param_11);\n            float _1118 = _1117.w;\n            int param_12 = _990 + 2;\n            vec3 _1125 = normalize(fa_light_texel(param_12).xyz);\n            bool _1127 = _1118 > 1.5;\n            bool _1135;\n            if (!_1127)\n            {\n                _1135 = dot(_1125, to_light) < 0.0;\n            }\n            else\n            {\n                _1135 = _1127;\n            }\n            front = _1135;\n            vec3 r = vec3(0.0);\n            bool _1141 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1152;\n            if (_1141)\n            {\n                _1152 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1152 = _1141;\n            }\n            vec4 _1153;\n            if (_1152)\n            {\n                _1153 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1153 = fa_mesh_fs_params[0];\n            }\n            vec3 _1166 = _1153.xyz - world_pos;\n            bool _1170 = dot(n, n) > 0.5;\n            bool _1178;\n            if (_1170)\n            {\n                _1178 = dot(_1166, _1166) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1178 = _1170;\n            }\n            if (_1178)\n            {\n                r = reflect(-normalize(_1166), normalize(n));\n            }\n            vec3 param_13 = _1078;\n            vec3 param_14 = _1125;\n            vec3 param_15 = _1107.xyz;\n            vec3 param_16 = _1112.xyz;\n            float param_17 = _1107.w;\n            float param_18 = _1112.w;\n            float param_19 = _1118;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1214 = length(to_light);\n        dist = _1214;\n        l = to_light / vec3(max(_1214, 9.9999997473787516355514526367188e-05));\n        float _1228 = reach / max(_998.w, 0.001000000047497451305389404296875);\n        float _1234 = clamp(1.0 - (_1228 * _1228), 0.0, 1.0);\n        float _1236;\n        if (front)\n        {\n            _1236 = _1234 * _1234;\n        }\n        else\n        {\n            _1236 = 0.0;\n        }\n        atten = _1236;\n        bool _1247 = _1006 < 2.5;\n        if ((_1006 > 1.5) && _1247)\n        {\n            int param_22 = _990 + 2;\n            vec4 _1255 = fa_light_texel(param_22);\n            float _1265 = _1255.w;\n            int param_23 = _990 + 3;\n            vec4 _1270 = fa_light_texel(param_23);\n            float _1271 = _1270.x;\n            float cos_inner = _1271;\n            if (_1271 > 1.5)\n            {\n                cos_inner = mix(_1265, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1265, cos_inner, dot(-l, normalize(_1255.xyz)));\n        }\n        if (_994 && (_1006 < 1.5))\n        {\n            int param_24 = _990 + 6;\n            vec4 _1295 = fa_light_texel(param_24);\n            if (_1295.z > 0.5)\n            {\n                vec3 _1303 = -to_light;\n                int param_25 = _990 + 4;\n                int param_26 = _990 + 5;\n                vec3 _1317 = fa_light_texel(param_25).xyz;\n                vec3 _1321 = fa_light_texel(param_26).xyz;\n                vec3 _1330 = vec3(dot(_1303, _1317), dot(_1303, _1321), dot(_1303, cross(_1317, _1321)));\n                vec3 param_27 = _1330;\n                int _1334 = fa_cube_face(param_27);\n                int param_28 = _1334;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1361 = vec2(dot(_1330, cross(param_29, param_30)), dot(_1330, param_30)) / vec2(max(dot(_1330, param_29), 9.9999997473787516355514526367188e-05));\n                int _1365 = _1334 / 3;\n                vec2 param_31 = _1295.xy + (vec2(float(_1334 - (_1365 * 3)), float(_1365)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1361.x), 0.5 - (0.5 * _1361.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _990 + 7;\n            vec4 _1395 = fa_light_texel(param_33);\n            if (_1395.z > 0.5)\n            {\n                int param_34 = _990 + 2;\n                int param_35 = _990 + 4;\n                int param_36 = _990 + 5;\n                vec2 param_37 = _1395.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_994 && _1247)\n            {\n                int param_42 = _990 + 6;\n                vec4 _1442 = fa_light_texel(param_42);\n                int param_43 = _990 + 7;\n                vec4 _1447 = fa_light_texel(param_43);\n                bool _1450 = _1442.z > 0.5;\n                bool _1457;\n                if (!_1450)\n                {\n                    _1457 = _1447.z > 0.5;\n                }\n                else\n                {\n                    _1457 = _1450;\n                }\n                if (_1457)\n                {\n                    int param_44 = _990 + 2;\n                    vec4 _1464 = fa_light_texel(param_44);\n                    vec3 _1468 = normalize(_1464.xyz);\n                    int param_45 = _990 + 4;\n                    vec4 _1473 = fa_light_texel(param_45);\n                    int param_46 = _990 + 5;\n                    vec4 _1478 = fa_light_texel(param_46);\n                    if (_1450)\n                    {\n                        vec3 _1486 = -to_light;\n                        float _1493 = _1464.w;\n                        float _1509 = 0.5 / max(dot(_1486, _1468) * (sqrt(max(1.0 - (_1493 * _1493), 0.0)) / max(_1493, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1442.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1486, _1473.xyz) * _1509), 0.5 - (dot(_1486, _1478.xyz) * _1509));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1447.z > 0.5)\n                    {\n                        vec2 param_49 = _1447.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1468;\n                        vec3 param_52 = _1473.xyz;\n                        vec3 param_53 = _1478.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10035 = _1003.xyz * atten;\n    if (_994)\n    {\n        _10035 *= fa_light_tint;\n    }\n    int _1577;\n    if (_1019)\n    {\n        _1577 = 0;\n    }\n    else\n    {\n        _1577 = ((_1006 > 1.5) && (_1006 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10035, atten, 1.0, dist, _1577);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4938 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4941 = _4938.w > 0.5;\n    bool _4951;\n    if (_4941)\n    {\n        _4951 = abs(d - _4938.x) <= tol;\n    }\n    else\n    {\n        _4951 = _4941;\n    }\n    if (_4951)\n    {\n        best = min(best, mod(floor(_4938.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3168 = int(face.y + 0.5);\n    int _3179 = 32 >> _3168;\n    int _3182 = 32 >> ((want < _3168) ? _3168 : want);\n    int n = _3182;\n    vec2 _3194 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3206 = ivec2(clamp(floor(_3194 * float(_3182)), vec2(0.0), vec2(float(_3182 - 1))));\n    ivec2 page = _3206;\n    int _3224 = (((((_3179 * _3179) - (_3182 * _3182)) * 4) / 3) + (_3206.y * _3182)) + _3206.x;\n    int param = int(face.x + 0.5) + (_3224 >> 2);\n    vec4 _3234 = fa_light_texel(param);\n    int _3237 = _3224 & 3;\n    float _3241;\n    if (_3237 == 0)\n    {\n        _3241 = _3234.x;\n    }\n    else\n    {\n        float _3249;\n        if (_3237 == 1)\n        {\n            _3249 = _3234.y;\n        }\n        else\n        {\n            float _3257;\n            if (_3237 == 2)\n            {\n                _3257 = _3234.z;\n            }\n            else\n            {\n                _3257 = _3234.w;\n            }\n            _3249 = _3257;\n        }\n        _3241 = _3249;\n    }\n    if (_3241 < 0.5)\n    {\n        return -1;\n    }\n    int _3276 = int(_3241 + 0.5);\n    int _3280 = (_3276 >> 14) & 15;\n    int _3282 = 32 >> _3280;\n    n = _3282;\n    float _3285 = float(_3282);\n    page = ivec2(clamp(floor(_3194 * _3285), vec2(0.0), vec2(float(_3282 - 1))));\n    int _3297 = (_3276 & 16383) - 1;\n    int _3302 = int(fa_shadows[44].w + 0.5);\n    float _3313 = ((2.0 * face.z) * q.z) / (_3285 * 128.0);\n    float _3318;\n    if (biases.y > 0.0)\n    {\n        _3318 = biases.y;\n    }\n    else\n    {\n        _3318 = 1.5 * _3313;\n    }\n    vec3 _3332 = q + (dq * _3318);\n    float _3340 = _3332.z;\n    int _3360 = _3297 / _3302;\n    vec2 _3370 = vec2(float(_3297 - (_3360 * _3302)), float(_3360)) * 136.0;\n    uv = ((_3370 + vec2(4.0)) + clamp(((((_3332.xy / vec2((2.0 * face.z) * max(_3340, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3370 + vec2(0.5)) / fa_shadows[46].xy, (_3370 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3400;\n    if (biases.x > 0.0)\n    {\n        _3400 = biases.x;\n    }\n    else\n    {\n        _3400 = 1.5 * _3313;\n    }\n    z = vec4(_3340 - (_3400 * (1.0 + (0.5 * biases.z))), _3313, (_3313 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3276 >> 18);\n    return _3280;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2380 = fa_shadow_depth(param, param_1);\n    float _2384;\n    if (conv.x < 0.5)\n    {\n        _2384 = _2380;\n    }\n    else\n    {\n        _2384 = (conv.y * conv.z) / (conv.z - (_2380 * (conv.z - conv.y)));\n    }\n    return _2384;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2282;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2282 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2282 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2282, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2430 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2436 = vec2(cos(_2430), sin(_2430));\n    vec2 dir = _2436;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2445;\n        if (k < 0.0)\n        {\n            _2445 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2445 = k;\n        }\n        float _2468 = clamp((_2445 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2486 = sqrt((float(i) + 0.5) * 0.0625) * _2468;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2486));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2500 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2500 < (zr - (_2486 * plane)))\n            {\n                sum += _2500;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2528 = sum / cnt;\n        float _2538;\n        if (k < 0.0)\n        {\n            _2538 = (-k) / max(_2528, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2538 = k;\n        }\n        fa_shadow_want = ((max(zr - _2528, 0.0) * unit) * _2538) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2436;\n    }\n    float lit = 0.0;\n    int _2572 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2572; i_1++)\n    {\n        float _2591 = sqrt((float(i_1) + 0.5) / float(_2572)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2591));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2591 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2572);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3434 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3441;\n    if (!_3434)\n    {\n        _3441 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3441 = _3434;\n    }\n    if (_3441)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3454 = fa_light_texel(param);\n    float _3455 = _3454.x;\n    if (_3455 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3464 = int(_3455 + 0.5);\n    int param_1 = _3464;\n    vec4 _3468 = fa_light_texel(param_1);\n    int param_2 = _3464 + 1;\n    vec4 _3473 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3476 = _3468.y;\n    if (_3476 > 0.0)\n    {\n        float _3493 = 1.0 - smoothstep(0.75 * _3476, _3476, length(world - fa_shadows[27].xyz));\n        fade = _3493;\n        if (_3493 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3501 = _3468.x;\n    bool _3502 = _3501 > 2.5;\n    int face = 0;\n    bool _3506 = _3501 > 3.5;\n    bool _3518;\n    if (!_3506)\n    {\n        bool _3511 = !_3502;\n        bool _3517;\n        if (_3511)\n        {\n            _3517 = _3501 > 1.5;\n        }\n        else\n        {\n            _3517 = _3511;\n        }\n        _3518 = _3517;\n    }\n    else\n    {\n        _3518 = _3506;\n    }\n    if (_3518)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3532 = clamp(dot(n, l), 0.0, 1.0);\n    float _3538 = sqrt(1.0 - (_3532 * _3532));\n    int _3543 = int(_3468.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3502)\n    {\n        int param_4 = _3464 + 2;\n        vec4 _3562 = fa_light_texel(param_4);\n        int param_5 = (_3464 + 3) + face;\n        vec4 _3569 = fa_light_texel(param_5);\n        if (_3569.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3580 = world - lpos;\n        vec3 axis;\n        if (_3506)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3580;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3538;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3464 + 4;\n            vec3 _3610 = fa_light_texel(param_12).xyz;\n            int param_13 = _3464 + 5;\n            vec3 _3616 = fa_light_texel(param_13).xyz;\n            int param_14 = _3464 + 6;\n            vec3 _3622 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3580, _3610), dot(_3580, _3616), dot(_3580, _3622));\n            vec3 _3642 = vec3(dot(n, _3610), dot(n, _3616), dot(n, _3622));\n            axis = _3642;\n            dq = _3642 * _3538;\n        }\n        planes = _3562.xy;\n        bool _3652 = q.z < _3562.x;\n        bool _3661;\n        if (!_3652)\n        {\n            _3661 = q.z > planes.y;\n        }\n        else\n        {\n            _3661 = _3652;\n        }\n        bool _3674;\n        if (!_3661)\n        {\n            _3674 = abs(q.x) > (_3562.w * q.z);\n        }\n        else\n        {\n            _3674 = _3661;\n        }\n        bool _3687;\n        if (!_3674)\n        {\n            _3687 = abs(q.y) > (_3562.w * q.z);\n        }\n        else\n        {\n            _3687 = _3674;\n        }\n        if (_3687)\n        {\n            return 1.0;\n        }\n        float _3694 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3473.xy, min(sqrt(1.0 - (_3694 * _3694)) / max(abs(dot(n, _3580)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3569.xy, _3562.w, 0.0);\n        int _3767 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3562.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3473.z)), int(_3569.z + 0.5), 5);\n        own = _3767;\n        bool _3772 = (_3543 == 2) && (_3767 < 5);\n        wide = _3772;\n        tries = _3772 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3781 = (_3464 + 2) + (face * 6);\n        int param_15 = _3781;\n        int param_16 = _3781 + 1;\n        int param_17 = _3781 + 3;\n        vec4 _3795 = fa_light_texel(param_17);\n        int param_18 = _3781 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3781 + 5;\n        vec4 _3804 = fa_light_texel(param_19);\n        float _3816 = _3804.x * max(dot(_3795, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3833 = clamp(dot(n, _3795.xyz), -1.0, 1.0);\n        float _3852 = min(sqrt(1.0 - (_3833 * _3833)) / max(abs(dot(n, world - lpos)) / max(dot(_3795, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3855 = _3473.y;\n        float _3857;\n        if (_3855 > 0.0)\n        {\n            _3857 = _3855;\n        }\n        else\n        {\n            _3857 = 1.5 * _3816;\n        }\n        vec4 _3877 = vec4(world + (n * (_3857 * _3538)), 1.0);\n        float _3881 = dot(_3795, _3877);\n        if (_3881 < _3804.y)\n        {\n            return 1.0;\n        }\n        vec2 _3898 = vec2(dot(fa_light_texel(param_15), _3877), dot(fa_light_texel(param_16), _3877)) / vec2(_3881);\n        uv = _3898;\n        bool _3903 = _3898.x < rect.x;\n        bool _3912;\n        if (!_3903)\n        {\n            _3912 = uv.x > rect.z;\n        }\n        else\n        {\n            _3912 = _3903;\n        }\n        bool _3921;\n        if (!_3912)\n        {\n            _3921 = uv.y < rect.y;\n        }\n        else\n        {\n            _3921 = _3912;\n        }\n        bool _3930;\n        if (!_3921)\n        {\n            _3930 = uv.y > rect.w;\n        }\n        else\n        {\n            _3930 = _3921;\n        }\n        if (_3930)\n        {\n            return 1.0;\n        }\n        float _3936 = _3473.x;\n        float _3938;\n        if (_3936 > 0.0)\n        {\n            _3938 = _3936;\n        }\n        else\n        {\n            _3938 = 1.5 * _3816;\n        }\n        z = vec4(_3881 - (_3938 * (1.0 + (0.5 * _3852))), _3816, (_3816 * min(_3852, 3.0)) * 0.5, 0.0);\n        planes = _3804.yz;\n    }\n    float s = -1.0;\n    int _3978;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4010;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3502)\n        {\n            if (wide)\n            {\n                _3978 = min((own + 2), 5);\n            }\n            else\n            {\n                _3978 = own;\n            }\n            int param_20 = _3978;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _3999 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3999;\n            if (_3999 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4010 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4010 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3543;\n        float param_37 = _3468.w;\n        float param_38 = _4010;\n        float _4053 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4053 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4053;\n        if (_3502)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4073;\n    if (s < 0.0)\n    {\n        _4073 = 1.0;\n    }\n    else\n    {\n        _4073 = mix(1.0, s, fade);\n    }\n    return _4073;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4971 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4977;\n    if (_4971)\n    {\n        _4977 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4977 = _4971;\n    }\n    bool _4983;\n    if (_4977)\n    {\n        _4983 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4983 = _4977;\n    }\n    if (_4983)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4995 = fa_light_texel(param);\n        float _4996 = _4995.z;\n        if (_4996 > 0.5)\n        {\n            traced = true;\n            float _5009 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5015 = ((0.00200000009499490261077880859375 * _5009) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5021 = vec4(world, 1.0);\n            float _5026 = dot(fa_mesh_fs_params[28], _5021);\n            if (_5026 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5043 = vec2(dot(fa_mesh_fs_params[26], _5021), dot(fa_mesh_fs_params[27], _5021)) / vec2(_5026);\n                float _5048 = (_5043.x * 0.5) + 0.5;\n                float _5052;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5052 = (_5043.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5052 = 0.5 - (_5043.y * 0.5);\n                }\n                bool _5068 = _5048 >= 0.0;\n                bool _5074;\n                if (_5068)\n                {\n                    _5074 = _5048 < 1.0;\n                }\n                else\n                {\n                    _5074 = _5068;\n                }\n                bool _5080;\n                if (_5074)\n                {\n                    _5080 = _5052 >= 0.0;\n                }\n                else\n                {\n                    _5080 = _5074;\n                }\n                bool _5086;\n                if (_5080)\n                {\n                    _5086 = _5052 < 1.0;\n                }\n                else\n                {\n                    _5086 = _5080;\n                }\n                if (_5086)\n                {\n                    ivec2 _5093 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5104 = clamp(ivec2(vec2(_5048, _5052) * fa_mesh_fs_params[24].zw), ivec2(0), _5093 - ivec2(1));\n                    float _5108;\n                    if (_4996 < 1.5)\n                    {\n                        _5108 = 1.0;\n                    }\n                    else\n                    {\n                        _5108 = (_4996 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5123 = texelFetch(fa_screen_tex_fa_shadow_smp, _5104, 0);\n                    bool _5126 = _5123.w > 0.5;\n                    bool _5136;\n                    if (_5126)\n                    {\n                        _5136 = abs(_5009 - _5123.x) <= _5015;\n                    }\n                    else\n                    {\n                        _5136 = _5126;\n                    }\n                    if (_5136)\n                    {\n                        best = mod(floor(_5123.z / _5108), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5104 + ivec2(-1);\n                        ivec2 param_2 = _5093;\n                        float param_3 = _5009;\n                        float param_4 = _5015;\n                        float param_5 = _5108;\n                        float param_6 = best;\n                        float _5161 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5161;\n                        ivec2 param_7 = _5104 + ivec2(0, -1);\n                        ivec2 param_8 = _5093;\n                        float param_9 = _5009;\n                        float param_10 = _5015;\n                        float param_11 = _5108;\n                        float param_12 = _5161;\n                        float _5176 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5176;\n                        ivec2 param_13 = _5104 + ivec2(1, -1);\n                        ivec2 param_14 = _5093;\n                        float param_15 = _5009;\n                        float param_16 = _5015;\n                        float param_17 = _5108;\n                        float param_18 = _5176;\n                        float _5191 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5191;\n                        ivec2 param_19 = _5104 + ivec2(-1, 0);\n                        ivec2 param_20 = _5093;\n                        float param_21 = _5009;\n                        float param_22 = _5015;\n                        float param_23 = _5108;\n                        float param_24 = _5191;\n                        float _5206 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5206;\n                        ivec2 param_25 = _5104 + ivec2(1, 0);\n                        ivec2 param_26 = _5093;\n                        float param_27 = _5009;\n                        float param_28 = _5015;\n                        float param_29 = _5108;\n                        float param_30 = _5206;\n                        float _5221 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5221;\n                        ivec2 param_31 = _5104 + ivec2(-1, 1);\n                        ivec2 param_32 = _5093;\n                        float param_33 = _5009;\n                        float param_34 = _5015;\n                        float param_35 = _5108;\n                        float param_36 = _5221;\n                        float _5236 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5236;\n                        ivec2 param_37 = _5104 + ivec2(0, 1);\n                        ivec2 param_38 = _5093;\n                        float param_39 = _5009;\n                        float param_40 = _5015;\n                        float param_41 = _5108;\n                        float param_42 = _5236;\n                        float _5251 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5251;\n                        ivec2 param_43 = _5104 + ivec2(1);\n                        ivec2 param_44 = _5093;\n                        float param_45 = _5009;\n                        float param_46 = _5015;\n                        float param_47 = _5108;\n                        float param_48 = _5251;\n                        float _5266 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5266;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5269 = !traced;\n    bool _5276;\n    if (!_5269)\n    {\n        _5276 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5276 = _5269;\n    }\n    if (_5276)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5289 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5289;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2321;\n    if (i == 0)\n    {\n        _2321 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2339;\n        if (i == 1)\n        {\n            _2339 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2347;\n            if (i == 2)\n            {\n                _2347 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2347 = fa_shadows[24].w;\n            }\n            _2339 = _2347;\n        }\n        _2321 = _2339;\n    }\n    return _2321;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2637 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2642 = clamp(dot(n, l), 0.0, 1.0);\n    float _2648 = sqrt(1.0 - (_2642 * _2642));\n    float _2656 = min(_2648 / max(_2642, 0.20000000298023223876953125), 4.0);\n    float _2661;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2661 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2661 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2686 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2661 * _2648)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2686.xy;\n    z = vec4(0.0);\n    float _2694 = _2686.x;\n    bool _2697 = _2694 < rect.x;\n    bool _2706;\n    if (!_2697)\n    {\n        _2706 = _2694 > rect.z;\n    }\n    else\n    {\n        _2706 = _2697;\n    }\n    bool _2715;\n    if (!_2706)\n    {\n        _2715 = _2686.y < rect.y;\n    }\n    else\n    {\n        _2715 = _2706;\n    }\n    bool _2724;\n    if (!_2715)\n    {\n        _2724 = _2686.y > rect.w;\n    }\n    else\n    {\n        _2724 = _2715;\n    }\n    bool _2731;\n    if (!_2724)\n    {\n        _2731 = _2686.z > 1.0;\n    }\n    else\n    {\n        _2731 = _2724;\n    }\n    if (_2731)\n    {\n        return false;\n    }\n    float _2740;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2740 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2740 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2686.z - ((_2740 * (1.0 + (0.5 * _2656))) / _2637), fa_shadows[ci * 1 + 20].x, _2637, ((fa_shadows[ci * 1 + 20].x * min(_2656, 3.0)) * 0.5) / _2637);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2790 = fa_vsm_texel(param);\n    int _2793 = entry & 3;\n    float _2796;\n    if (_2793 == 0)\n    {\n        _2796 = _2790.x;\n    }\n    else\n    {\n        float _2804;\n        if (_2793 == 1)\n        {\n            _2804 = _2790.y;\n        }\n        else\n        {\n            float _2812;\n            if (_2793 == 2)\n            {\n                _2812 = _2790.z;\n            }\n            else\n            {\n                _2812 = _2790.w;\n            }\n            _2804 = _2812;\n        }\n        _2796 = _2804;\n    }\n    return _2796;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2839 = 0.125 * exp2(float(level));\n    float _2845 = exp2(float(got - level));\n    float _2868 = _2839 * _2845;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2839)) + vec2(0.5))) / vec2(_2845)) * _2868), _2868, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2887 = 0.125 * exp2(float(level));\n    vec2 _2896 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2887));\n    float _2898 = _2896.x;\n    bool _2899 = _2898 < 0.0;\n    bool _2906;\n    if (!_2899)\n    {\n        _2906 = _2896.y < 0.0;\n    }\n    else\n    {\n        _2906 = _2899;\n    }\n    bool _2913;\n    if (!_2906)\n    {\n        _2913 = _2898 >= 64.0;\n    }\n    else\n    {\n        _2913 = _2906;\n    }\n    bool _2920;\n    if (!_2913)\n    {\n        _2920 = _2896.y >= 64.0;\n    }\n    else\n    {\n        _2920 = _2913;\n    }\n    if (_2920)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2936 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2896)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2936.y * 64) + _2936.x;\n    float _2948 = fa_vsm_entry(param, param_1);\n    if (_2948 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2960 = (int(_2948 + 0.5) >> 14) & 15;\n    if (_2960 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2960;\n        vec2 param_4 = _2896;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2948);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2896 * _2887), _2887, _2948);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _2997 = int(found.w + 0.5);\n    int _3005 = (_2997 & 16383) - 1;\n    int _3011 = int(fa_shadows[44].w + 0.5);\n    float _3015 = found.z * 0.0078125;\n    float _3020;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3020 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3020 = found.z * 0.01171875;\n    }\n    float _3033 = _3020 * b.z;\n    int _3059 = _3005 / _3011;\n    vec2 _3070 = vec2(float(_3005 - (_3059 * _3011)), float(_3059)) * 136.0;\n    uv = ((_3070 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3033)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3070 + vec2(0.5)) / fa_shadows[46].xy, (_3070 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3104 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3109;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3109 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3109 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3033)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3109 * (1.0 + (0.5 * b.w))) / _3104), _3015, _3104, ((_3015 * min(b.w, 3.0)) * 0.5) / _3104);\n    fa_vsm_fresh = float(_2997 >> 18);\n    return (_2997 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4093 = int(fa_shadows[25].x + 0.5);\n    if (_4093 < 1)\n    {\n        return 1.0;\n    }\n    bool _4102 = fa_shadows[29].y > 0.5;\n    float _4112 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4115;\n    if (_4102)\n    {\n        _4115 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4093 - 1;\n        _4115 = fa_shadow_split_at(param);\n    }\n    if (_4112 > _4115)\n    {\n        return 1.0;\n    }\n    int _4137 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4102)\n    {\n        int _4154 = int(fa_shadows[45].w + 0.5);\n        float _4169 = log2(max(((fa_shadows[45].x * _4112) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4174 = clamp(int(floor(_4169)), 0, _4154);\n        own = _4174;\n        if (((fa_shadows[25].y > 0.0) && (_4169 > 0.0)) && (_4174 < _4154))\n        {\n            t = clamp((fract(_4169) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4199 = (_4137 == 2) && (own < _4154);\n        wide = _4199;\n        int _4201;\n        if (_4199)\n        {\n            _4201 = min((own + 2), _4154);\n        }\n        else\n        {\n            _4201 = own;\n        }\n        m = _4201;\n        end = _4154 + 1;\n        tries = _4154 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4217 = _4093 > 1;\n        bool _4224;\n        if (_4217)\n        {\n            _4224 = _4112 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4224 = _4217;\n        }\n        if (_4224)\n        {\n            m = 1;\n        }\n        bool _4228 = _4093 > 2;\n        bool _4235;\n        if (_4228)\n        {\n            _4235 = _4112 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4235 = _4228;\n        }\n        if (_4235)\n        {\n            m = 2;\n        }\n        bool _4239 = _4093 > 3;\n        bool _4246;\n        if (_4239)\n        {\n            _4246 = _4112 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4246 = _4239;\n        }\n        if (_4246)\n        {\n            m = 3;\n        }\n        int _4250 = min(_4093, 4);\n        end = _4250;\n        tries = _4250;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4102)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4286 = clamp(dot(n, l), 0.0, 1.0);\n        float _4292 = sqrt(1.0 - (_4286 * _4286));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4292, min(_4292 / max(_4286, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4385;\n    int _4456;\n    float _4484;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4102)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4339 = fa_vsm_page_at(param_1, param_2);\n            float _4341 = _4339.w;\n            bool _4342 = _4341 >= 0.0;\n            has = _4342;\n            none = (_4341 > (-1.5)) && (!_4342);\n            if (_4342)\n            {\n                vec4 param_3 = _4339;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4362 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4362;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4378 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4378;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4385 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4385 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4137;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4385;\n            float _4427 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4427;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4456 = end;\n            }\n            else\n            {\n                _4456 = m + 1;\n            }\n            m = _4456;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4102)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4484 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4484 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4503 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4484, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4112 - (fa_shadow_split_at(param_29) - _4503)) / _4503, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4102)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4102)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4552 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4112 - (fa_shadows[24].x - _4552)) / _4552, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4573;\n        if ((found + 1) < _4093)\n        {\n            _4573 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4573 = 1.0;\n        }\n        s = mix(s, _4573, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4745 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4751;\n    if (_4745)\n    {\n        _4751 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4751 = _4745;\n    }\n    if (_4751)\n    {\n        float _4765 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4773 = vec4(fa_world_pos, 1.0);\n        float _4779 = dot(fa_mesh_fs_params[28], _4773);\n        if (_4779 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4798 = vec2(dot(fa_mesh_fs_params[26], _4773), dot(fa_mesh_fs_params[27], _4773)) / vec2(_4779);\n            float _4803 = (_4798.x * 0.5) + 0.5;\n            float _4807;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4807 = (_4798.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4807 = 0.5 - (_4798.y * 0.5);\n            }\n            bool _4823 = _4803 >= 0.0;\n            bool _4829;\n            if (_4823)\n            {\n                _4829 = _4803 < 1.0;\n            }\n            else\n            {\n                _4829 = _4823;\n            }\n            bool _4835;\n            if (_4829)\n            {\n                _4835 = _4807 >= 0.0;\n            }\n            else\n            {\n                _4835 = _4829;\n            }\n            bool _4841;\n            if (_4835)\n            {\n                _4841 = _4807 < 1.0;\n            }\n            else\n            {\n                _4841 = _4835;\n            }\n            if (_4841)\n            {\n                vec4 _4866 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4803, _4807) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4869 = _4866.w > 0.5;\n                bool _4885;\n                if (_4869)\n                {\n                    _4885 = abs(_4765 - _4866.x) <= (((0.00200000009499490261077880859375 * _4765) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4885 = _4869;\n                }\n                if (_4885)\n                {\n                    rt_hit = true;\n                    rt_vis = _4866.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4892 = !rt_hit;\n    bool _4899;\n    if (!_4892)\n    {\n        _4899 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4899 = _4892;\n    }\n    if (_4899)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4908 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4908;\n    }\n    if (rt_hit)\n    {\n        float _4915;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4915 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4915 = rt_vis;\n        }\n        return _4915;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5651 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5658;\n    if (!_5651)\n    {\n        _5658 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5658 = _5651;\n    }\n    if (_5658)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5671 = fa_light_texel(param);\n    float _5672 = _5671.y;\n    float len = _5672;\n    if (_5672 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5682 = fa_mesh_fs_params[65].x > 0.0;\n    bool _5690;\n    if (_5682)\n    {\n        _5690 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _5690 = _5682;\n    }\n    vec4 _5691;\n    if (_5690)\n    {\n        _5691 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _5691 = fa_mesh_fs_params[0];\n    }\n    float _5702 = length(world - _5691.xyz);\n    float _5711 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5702);\n    if (_5711 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5717 = len;\n    float _5720 = min(_5717, 0.89999997615814208984375 * dist);\n    len = _5720;\n    float _5726 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5702);\n    float _5731 = _5726 + (0.5 * _5720);\n    vec3 _5737 = world + (gn * _5726);\n    float _5739 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5800;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5754 = (float(k) + _5739) * 0.083333335816860198974609375;\n        vec3 _5762 = _5737 + (l * (_5754 * len));\n        vec4 _5768 = vec4(_5762, 1.0);\n        float _5773 = dot(fa_mesh_fs_params[28], _5768);\n        if (_5773 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5791 = vec2(dot(fa_mesh_fs_params[26], _5768), dot(fa_mesh_fs_params[27], _5768)) / vec2(_5773);\n        float _5795 = _5791.x * 0.5;\n        float _5796 = _5795 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5800 = (_5791.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5800 = 0.5 - (_5791.y * 0.5);\n        }\n        bool _5816 = _5796 < 0.0;\n        bool _5823;\n        if (!_5816)\n        {\n            _5823 = _5796 >= 1.0;\n        }\n        else\n        {\n            _5823 = _5816;\n        }\n        bool _5830;\n        if (!_5823)\n        {\n            _5830 = _5800 < 0.0;\n        }\n        else\n        {\n            _5830 = _5823;\n        }\n        bool _5837;\n        if (!_5830)\n        {\n            _5837 = _5800 >= 1.0;\n        }\n        else\n        {\n            _5837 = _5830;\n        }\n        if (_5837)\n        {\n            break;\n        }\n        vec4 _5861 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5796, _5800) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5861.w < 0.5)\n        {\n            continue;\n        }\n        float _5879 = (dot(fa_mesh_fs_params[29].xyz, _5762) + fa_mesh_fs_params[29].w) - _5861.x;\n        if ((_5879 > _5726) && (_5879 < _5731))\n        {\n            occ = max(occ, (1.0 - (_5754 * _5754)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5796, 0.5 - _5795), min(_5800, 1.0 - _5800))));\n        }\n    }\n    return 1.0 - (occ * _5711);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6011 = fa_baked_keep(param);\n    if (_6011 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6037 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10061 = _6037.color;\n    float _10062 = _6037.attenuation;\n    float _10063 = _6037.shadow;\n    bool _6041 = shadow_always || fa_light_is_area;\n    bool _6048;\n    if (!_6041)\n    {\n        _6048 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6048 = _6041;\n    }\n    bool _6057;\n    if (!_6048)\n    {\n        _6057 = dot(seen, _6037.direction) > 0.0;\n    }\n    else\n    {\n        _6057 = _6048;\n    }\n    bool _6066;\n    if (!_6057)\n    {\n        _6066 = dot(coat, _6037.direction) > 0.0;\n    }\n    else\n    {\n        _6066 = _6057;\n    }\n    bool _6073;\n    if (_6066)\n    {\n        _6073 = _6037.type == 0;\n    }\n    else\n    {\n        _6073 = _6066;\n    }\n    if (_6073 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6037.direction;\n        float _6084 = fa_shadow_factor(param_5, param_6);\n        _10063 = _6084;\n        _10061 *= _6084;\n    }\n    else\n    {\n        bool _6099;\n        if (_6066)\n        {\n            _6099 = _6037.type != 0;\n        }\n        else\n        {\n            _6099 = _6066;\n        }\n        bool _6105;\n        if (_6099)\n        {\n            _6105 = _10062 > 0.0;\n        }\n        else\n        {\n            _6105 = _6099;\n        }\n        if (_6105)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6037.direction;\n            float _6124 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10063 = _6124;\n            _10061 *= _6124;\n        }\n    }\n    bool _6138;\n    if (_6066)\n    {\n        _6138 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6138 = _6066;\n    }\n    bool _6144;\n    if (_6138)\n    {\n        _6144 = _10062 > 0.0;\n    }\n    else\n    {\n        _6144 = _6138;\n    }\n    if (_6144)\n    {\n        float _6151;\n        if (_6037.type == 0)\n        {\n            _6151 = 1000000000.0;\n        }\n        else\n        {\n            _6151 = _6037._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6037.direction;\n        float param_18 = _6151;\n        float _6169 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10063 *= _6169;\n        _10061 *= _6169;\n    }\n    float _6182 = _10062;\n    float _6183 = _6182 * _6011;\n    _10062 = _6183;\n    vec3 _6187 = _10061;\n    vec3 _6188 = _6187 * _6011;\n    _10061 = _6188;\n    return LightSample(_6037.direction, _6188, _6183, _10063, _6037._distance, _6037.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6202;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _6202 = 1.0;\n    }\n    else\n    {\n        _6202 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _6202;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4617 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4620;\n            if (_4617 == 0)\n            {\n                _4620 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4628;\n                if (_4617 == 1)\n                {\n                    _4628 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4636;\n                    if (_4617 == 2)\n                    {\n                        _4636 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4644;\n                        if (_4617 == 3)\n                        {\n                            _4644 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4654 = bvec3(_4617 == 4);\n                            _4644 = vec3(_4654.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4654.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4654.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4636 = _4644;\n                    }\n                    _4628 = _4636;\n                }\n                _4620 = _4628;\n            }\n            paint = mix(_4620, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4676 = int(fa_shadows[25].x + 0.5);\n    float _4686 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4689 = _4676 > 0;\n    bool _4698;\n    if (_4689)\n    {\n        int param = _4676 - 1;\n        _4698 = _4686 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4698 = _4689;\n    }\n    if (_4698)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4702 = _4676 > 1;\n        bool _4709;\n        if (_4702)\n        {\n            _4709 = _4686 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4709 = _4702;\n        }\n        if (_4709)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4713 = _4676 > 2;\n        bool _4720;\n        if (_4713)\n        {\n            _4720 = _4686 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4720 = _4713;\n        }\n        if (_4720)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4724 = _4676 > 3;\n        bool _4731;\n        if (_4724)\n        {\n            _4731 = _4686 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4731 = _4724;\n        }\n        if (_4731)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _8993 = int(fa_pv_info.x + 0.5);\n    vec3 _8997;\n    if (_8993 == 0)\n    {\n        _8997 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _9004;\n        if (_8993 == 1)\n        {\n            _9004 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _9014 = bvec3(_8993 == 2);\n            _9004 = vec3(_9014.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _9014.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _9014.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _8997 = _9004;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _8997 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6289 = ivec2(frag) & ivec2(3);\n    int _6292 = _6289.x;\n    int _6295 = _6289.y;\n    int _6296 = _6295 & 1;\n    int _6309 = _6295 >> 1;\n    return (float((4 * ((2 * ((_6292 & 1) ^ _6296)) + _6296)) + ((2 * ((_6292 >> 1) ^ _6309)) + _6309)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6332 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6332)\n    {\n        vec3 param = c;\n        vec3 _6337 = fa_linear_to_srgb(param);\n        c = _6337;\n    }\n    float _6342 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6347;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _6357;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _6357 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _6357 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6357, 0.0);\n        _6347 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6347 = 0.5;\n    }\n    c = floor((c * _6342) + vec3(_6347)) / vec3(_6342);\n    if (_6332)\n    {\n        vec3 param_2 = c;\n        vec3 _6387 = fa_srgb_to_linear(param_2);\n        c = _6387;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _9799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9799 = -_9799;\n    }\n    vec2 param = fa_uv;\n    vec2 _9247 = fa_retro_uv(param);\n    bool _9254 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9262;\n    if (_9254)\n    {\n        _9262 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9262 = _9254;\n    }\n    vec4 _9263;\n    if (_9262)\n    {\n        _9263 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9263 = fa_mesh_fs_params[0];\n    }\n    vec3 _9275 = normalize(_9263.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9799, fa_world_tangent, _9247, fa_vertex_color, _9275, gl_FrontFacing);\n    Surface _9283 = fa_standard_surface(param_2);\n    vec3 _9830 = _9283.albedo;\n    float _9831 = _9283.alpha;\n    vec3 _9832 = _9283.normal;\n    float _9833 = _9283.metallic;\n    float _9834 = _9283.roughness;\n    float _9835 = _9283.occlusion;\n    vec3 _9836 = _9283.emission;\n    float _9837 = _9283.clearcoat;\n    float _9838 = _9283.clearcoat_roughness;\n    vec3 _9839 = _9283.sheen_color;\n    float _9840 = _9283.sheen_roughness;\n    float _9841 = _9283.anisotropy;\n    float _9842 = _9283.anisotropy_rotation;\n    float _9843 = _9283.specular;\n    float _9844 = _9283.ior;\n    vec3 _9845 = _9283.specular_color;\n    float _9846 = _9283.transmission;\n    float _9847 = _9283.thickness;\n    vec3 _9848 = _9283.attenuation_color;\n    float _9849 = _9283.attenuation_distance;\n    float _9850 = _9283.hair;\n    float _9851 = _9283.hair_shift;\n    float _9852 = _9283.hair_secondary_shift;\n    vec3 _9853 = _9283.hair_secondary_color;\n    float _9854 = _9283.hair_wrap;\n    vec2 _9855 = _9283.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _9799, fa_world_tangent, _9247, fa_vertex_color, _9275, gl_FrontFacing);\n    Surface param_4 = _9283;\n    surface(param_3, param_4);\n    _9830 = param_4.albedo;\n    _9831 = param_4.alpha;\n    _9832 = param_4.normal;\n    _9833 = param_4.metallic;\n    _9834 = param_4.roughness;\n    _9835 = param_4.occlusion;\n    _9836 = param_4.emission;\n    _9837 = param_4.clearcoat;\n    _9838 = param_4.clearcoat_roughness;\n    _9839 = param_4.sheen_color;\n    _9840 = param_4.sheen_roughness;\n    _9841 = param_4.anisotropy;\n    _9842 = param_4.anisotropy_rotation;\n    _9843 = param_4.specular;\n    _9844 = param_4.ior;\n    _9845 = param_4.specular_color;\n    _9846 = param_4.transmission;\n    _9847 = param_4.thickness;\n    _9848 = param_4.attenuation_color;\n    _9849 = param_4.attenuation_distance;\n    _9850 = param_4.hair;\n    _9851 = param_4.hair_shift;\n    _9852 = param_4.hair_secondary_shift;\n    _9853 = param_4.hair_secondary_color;\n    _9854 = param_4.hair_wrap;\n    _9855 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _9799;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9830 = param_7;\n    _9832 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_9830, _9831, _9832, _9833, _9834, _9835, _9836, _9837, _9838, _9839, _9840, _9841, _9842, _9843, _9844, _9845, _9846, _9847, _9848, _9849, _9850, _9851, _9852, _9853, _9854, _9855);\n        vec3 param_10 = _9799;\n        fa_apply_weather(param_9, param_10);\n        _9830 = param_9.albedo;\n        _9831 = param_9.alpha;\n        _9832 = param_9.normal;\n        _9833 = param_9.metallic;\n        _9834 = param_9.roughness;\n        _9835 = param_9.occlusion;\n        _9836 = param_9.emission;\n        _9837 = param_9.clearcoat;\n        _9838 = param_9.clearcoat_roughness;\n        _9839 = param_9.sheen_color;\n        _9840 = param_9.sheen_roughness;\n        _9841 = param_9.anisotropy;\n        _9842 = param_9.anisotropy_rotation;\n        _9843 = param_9.specular;\n        _9844 = param_9.ior;\n        _9845 = param_9.specular_color;\n        _9846 = param_9.transmission;\n        _9847 = param_9.thickness;\n        _9848 = param_9.attenuation_color;\n        _9849 = param_9.attenuation_distance;\n        _9850 = param_9.hair;\n        _9851 = param_9.hair_shift;\n        _9852 = param_9.hair_secondary_shift;\n        _9853 = param_9.hair_secondary_color;\n        _9854 = param_9.hair_wrap;\n        _9855 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9830;\n    }\n    else\n    {\n        vec3 _9334 = _9832;\n        vec3 _9335 = normalize(_9334);\n        bool _9341 = fa_mesh_fs_params[53].z > 0.5;\n        bool _9347;\n        if (_9341)\n        {\n            _9347 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _9347 = _9341;\n        }\n        if (_9347)\n        {\n            vec3 param_11 = _9335;\n            vec3 param_12 = _9275;\n            fa_pv_apply(param_11, param_12);\n        }\n        _9832 = _9335;\n        vec3 param_13 = _9335;\n        vec3 lit = (fa_indirect_diffuse(param_13) * _9830) * _9835;\n        int _9370 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9370; ln++)\n        {\n            int param_14 = ln;\n            int _9383 = fa_cl_light(param_14);\n            int param_15 = _9383;\n            if (fa_baked_keep(param_15) <= 0.0)\n            {\n                continue;\n            }\n            int param_16 = _9383;\n            vec3 param_17 = fa_world_pos;\n            vec3 param_18 = _9799;\n            vec3 param_19 = _9799;\n            vec3 param_20 = _9799;\n            bool param_21 = true;\n            LightSample _9404 = fa_light_shadowed(param_16, param_17, param_18, param_19, param_20, param_21);\n            SurfaceInput param_22 = SurfaceInput(fa_world_pos, _9799, fa_world_tangent, _9247, fa_vertex_color, _9275, gl_FrontFacing);\n            Surface param_23 = Surface(_9830, _9831, _9832, _9833, _9834, _9835, _9836, _9837, _9838, _9839, _9840, _9841, _9842, _9843, _9844, _9845, _9846, _9847, _9848, _9849, _9850, _9851, _9852, _9853, _9854, _9855);\n            LightSample param_24 = _9404;\n            lit += light(param_22, param_23, param_24);\n        }\n        result = lit;\n    }\n    vec3 _9419 = result;\n    vec3 _9420 = _9419 + _9836;\n    result = _9420;\n    vec3 param_25 = _9420;\n    vec3 param_26 = fa_world_pos;\n    vec3 _9426 = fa_shadow_debug(param_25, param_26);\n    result = _9426;\n    vec3 param_27 = _9426;\n    result = fa_pv_debug(param_27);\n    bool _9432 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9439;\n    if (!_9432)\n    {\n        _9439 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9439 = _9432;\n    }\n    if (_9439)\n    {\n        bool _9455;\n        if (_9254)\n        {\n            _9455 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9455 = _9254;\n        }\n        vec4 _9456;\n        if (_9455)\n        {\n            _9456 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _9456 = fa_mesh_fs_params[0];\n        }\n        vec3 _9466 = fa_world_pos - _9456.xyz;\n        float _9472 = dot(_9466, fa_mesh_fs_params[9].xyz);\n        bool _9476 = fa_mesh_fs_params[9].w > 0.5;\n        float _9477;\n        if (_9476)\n        {\n            _9477 = _9472;\n        }\n        else\n        {\n            _9477 = length(_9466);\n        }\n        float _9489 = _9477 - fa_mesh_fs_params[8].x;\n        if (_9489 > 0.0)\n        {\n            float _9498 = fa_mesh_fs_params[7].w * _9489;\n            float tau = _9498 * _9498;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9514;\n                if (_9476)\n                {\n                    _9514 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9472);\n                }\n                else\n                {\n                    bool _9534;\n                    if (_9254)\n                    {\n                        _9534 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _9534 = _9254;\n                    }\n                    vec4 _9535;\n                    if (_9534)\n                    {\n                        _9535 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _9535 = fa_mesh_fs_params[0];\n                    }\n                    _9514 = _9535.y;\n                }\n                float _9554 = mix(_9514, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9477, 0.0, 1.0));\n                float _9558 = fa_world_pos.y - _9554;\n                float _9563 = _9554 - fa_mesh_fs_params[8].z;\n                float _9568 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9571 = _9563 <= 0.0;\n                bool _9572 = !_9571;\n                bool _9578;\n                if (_9572)\n                {\n                    _9578 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9578 = _9571;\n                }\n                float _9579;\n                if (_9578)\n                {\n                    _9579 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9579 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9563, 80.0));\n                }\n                bool _9606;\n                if (_9572)\n                {\n                    _9606 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9606 = _9571;\n                }\n                float _9607;\n                if (_9606)\n                {\n                    _9607 = fa_mesh_fs_params[8].y * _9563;\n                }\n                else\n                {\n                    _9607 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9563, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9632 = _9568 <= 0.0;\n                bool _9639;\n                if (!_9632)\n                {\n                    _9639 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9639 = _9632;\n                }\n                float _9640;\n                if (_9639)\n                {\n                    _9640 = fa_mesh_fs_params[8].y * _9568;\n                }\n                else\n                {\n                    _9640 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9568, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9667;\n                if (abs(_9558) < 0.001000000047497451305389404296875)\n                {\n                    _9667 = _9579;\n                }\n                else\n                {\n                    _9667 = (_9640 - _9607) / _9558;\n                }\n                tau += (_9489 * max(_9667, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9477 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_28 = result;\n        vec3 _9737 = fa_retro_depth(param_28);\n        result = _9737;\n    }\n    fa_frag_color = vec4(result, _9831);\n}\n\n",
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
            "inst_name": "_646",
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
            "inst_name": "_2333",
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
            "inst_name": "_6208",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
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
            "inst_name": "_2333",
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
            "inst_name": "_6208",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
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
            "inst_name": "_2333",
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
            "inst_name": "_6208",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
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
            "inst_name": "_2333",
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
            "inst_name": "_6208",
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
