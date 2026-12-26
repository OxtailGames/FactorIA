{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "fff3c1a404939e4bd2f8a7eb979b0b865a7db7fc20790ec4b25e88771ec9579e",
  "slang": "glsl430",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _5491;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _5491 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5491 = uv;\n    }\n    return _5491;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1470 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1477;\n    if (!_1470)\n    {\n        _1477 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1477 = _1470;\n    }\n    bool _1485;\n    if (!_1477)\n    {\n        _1485 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1485 = _1477;\n    }\n    bool _1492;\n    if (!_1485)\n    {\n        _1492 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1492 = _1485;\n    }\n    bool _1499;\n    if (!_1492)\n    {\n        _1499 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1499 = _1492;\n    }\n    if (_1499)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1509 = vec4(world_pos, 1.0);\n    float _1515 = dot(fa_mesh_fs_params[16], _1509);\n    if (!(_1515 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1537 = vec2(dot(fa_mesh_fs_params[14], _1509), dot(fa_mesh_fs_params[15], _1509)) / vec2(_1515);\n    int _1541 = int(fa_mesh_fs_params[18].x);\n    int _1545 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1545) + clamp(int(floor(((_1537.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1545 - 1)) * _1541)) + clamp(int(floor(((_1537.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1541 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1621 = fa_cluster_texel(param);\n    return ivec2(int(_1621.x), int(_1621.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5216 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5219 = fwidth(_5216);\n    bool _5222 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5229;\n    if (!_5222)\n    {\n        _5229 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5229 = _5222;\n    }\n    if (_5229)\n    {\n        fa_rt_slope = min(1.5 * _5219, 0.100000001490116119384765625 * _5216);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5244 = fa_cluster_lookup(param);\n    fa_cl_slot = _5244.x;\n    fa_cl_local = _5244.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5475 = fa_linear_to_srgb(param);\n        c = _5475;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5483 = fa_srgb_to_linear(param_1);\n            c = _5483;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _402;\n    if (i.front_facing)\n    {\n        _402 = i.world_normal;\n    }\n    else\n    {\n        _402 = -i.world_normal;\n    }\n    vec3 _426 = normalize(i.world_tangent.xyz - (_402 * dot(_402, i.world_tangent.xyz)));\n    vec3 _453 = normalize(((_426 * m.x) + ((cross(_402, _426) * i.world_tangent.w) * m.y)) + (_402 * m.z));\n    vec3 _456;\n    if (i.front_facing)\n    {\n        _456 = _453;\n    }\n    else\n    {\n        _456 = -_453;\n    }\n    return _456;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _5637 = fa_tex_fix(param_2, param_3);\n    vec4 _8465 = base_t;\n    _8465.x = _5637.x;\n    _8465.y = _5637.y;\n    _8465.z = _5637.z;\n    base_t = _8465;\n    vec4 _5651 = (_8465 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _8243 = i.world_normal;\n    vec2 _8266 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _5686 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_5686 * 2.0) - vec3(1.0);\n        bool _5693 = fa_mesh_fs_params[57].w > 0.5;\n        bool _5700;\n        if (_5693)\n        {\n            _5700 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _5700 = _5693;\n        }\n        if (_5700)\n        {\n            _8266 = m.xy;\n        }\n        else\n        {\n            vec3 _5709 = m;\n            vec2 _5711 = _5709.xy * fa_mesh_fs_params[6].x;\n            vec3 _8473 = _5709;\n            _8473.x = _5711.x;\n            _8473.y = _5711.y;\n            m = _8473;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _8473;\n            _8243 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _5741 = fa_tex_fix(param_12, param_13);\n    vec4 _8476 = mrt;\n    _8476.x = _5741.x;\n    _8476.y = _5741.y;\n    _8476.z = _5741.z;\n    mrt = _8476;\n    vec4 _5771 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _5771.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _5782 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _5814 = fa_tex_fix(param_20, param_21);\n    float _8248 = fa_mesh_fs_params[20].x;\n    float _8249 = fa_mesh_fs_params[20].y;\n    float _8252 = fa_mesh_fs_params[20].z;\n    float _8251 = fa_mesh_fs_params[21].w;\n    float _8254 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _8248 *= _5782.y;\n            _8249 *= _5782.z;\n            _8251 *= _5771.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _8252 *= mrt.x;\n            _8254 *= mrt.w;\n        }\n    }\n    return Surface(_5651.xyz, _5651.w, _8243, clamp(fa_mesh_fs_params[5].x * _5741.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _5741.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_5782.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _5814), _8248, _8249, fa_mesh_fs_params[21].xyz, _8251, _8252, fa_mesh_fs_params[20].w, _8254, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _8266);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1701 = rect.zw - rect.xy;\n    vec2 _1705 = _1701 * atlas;\n    vec2 _1709 = ddx * _1705;\n    vec2 _1713 = ddy * _1705;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1701), clamp(0.5 * log2(max(max(dot(_1709, _1709), dot(_1713, _1713)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1746 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1753;\n    if (!_1746)\n    {\n        _1753 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1753 = _1746;\n    }\n    if (_1753)\n    {\n        return;\n    }\n    vec3 _1759 = dFdx(world_pos);\n    vec3 _1762 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1766 = fa_cluster_texel(param);\n    int _1770 = int(_1766.w);\n    if (_1770 < 1)\n    {\n        return;\n    }\n    int _1780 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1780;\n    vec4 _1784 = fa_light_texel(param_1);\n    vec2 _1787 = _1784.yz;\n    int _1791 = int(_1784.w);\n    int param_2 = _1780 + 1;\n    vec4 _1796 = fa_light_texel(param_2);\n    float _1797 = _1796.x;\n    int _1803 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1807 = int(_1766.z);\n    vec3 _2072;\n    for (int k = 0; k < _1770; k++)\n    {\n        int _1820 = _1807 + k;\n        int param_3 = _1791 + (_1820 >> 2);\n        int _1837 = (_1780 + 2) + (int(fa_light_texel(param_3)[_1820 & 3]) * 7);\n        int param_4 = _1837 + 6;\n        vec4 _1842 = fa_light_texel(param_4);\n        if (((int(_1842.w + 0.5) >> _1803) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1837;\n        vec4 _1857 = fa_light_texel(param_5);\n        int param_6 = _1837 + 1;\n        vec4 _1862 = fa_light_texel(param_6);\n        int param_7 = _1837 + 2;\n        vec4 _1867 = fa_light_texel(param_7);\n        vec3 _1870 = _1857.xyz;\n        float _1875 = dot(_1870, world_pos) + _1857.w;\n        vec3 _1877 = _1862.xyz;\n        float _1882 = dot(_1877, world_pos) + _1862.w;\n        vec3 _1884 = _1867.xyz;\n        float _1889 = dot(_1884, world_pos) + _1867.w;\n        bool _1894 = abs(_1875) > 0.5;\n        bool _1902;\n        if (!_1894)\n        {\n            _1902 = abs(_1882) > 0.5;\n        }\n        else\n        {\n            _1902 = _1894;\n        }\n        bool _1910;\n        if (!_1902)\n        {\n            _1910 = abs(_1889) > 0.5;\n        }\n        else\n        {\n            _1910 = _1902;\n        }\n        if (_1910)\n        {\n            continue;\n        }\n        float _1925 = clamp(dot(geo_normal, normalize(_1884)) * _1842.z, 0.0, 1.0);\n        if (_1925 <= 0.0)\n        {\n            continue;\n        }\n        float _1945 = (clamp((0.5 - abs(_1889)) * 10.0, 0.0, 1.0) * _1925) * _1842.x;\n        vec2 _1953 = vec2(_1875 + 0.5, 0.5 - _1882);\n        vec2 _1963 = vec2(dot(_1870, _1759), dot(_1877, _1759));\n        vec2 _1973 = vec2(dot(_1870, _1762), dot(_1877, _1762));\n        int param_8 = _1837 + 5;\n        vec4 _1978 = fa_light_texel(param_8);\n        int param_9 = _1837 + 3;\n        vec4 _1983 = fa_light_texel(param_9);\n        int param_10 = _1837 + 4;\n        vec4 _1988 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1978.xyz;\n        bool _1998 = _1983.z > _1983.x;\n        if (_1998)\n        {\n            vec4 param_11 = _1983;\n            vec2 param_12 = _1953;\n            vec2 param_13 = _1787;\n            vec2 param_14 = _1963;\n            vec2 param_15 = _1973;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1797 > 0.5) && (_1797 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2024 = fa_dc_to_linear(param_16);\n                vec4 _8344 = tx;\n                _8344.x = _2024.x;\n                _8344.y = _2024.y;\n                _8344.z = _2024.z;\n                tx = _8344;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1945 * tex_a) * _1978.w, 0.0, 1.0)));\n        if (_1988.z > _1988.x)\n        {\n            vec4 param_17 = _1988;\n            vec2 param_18 = _1953;\n            vec2 param_19 = _1787;\n            vec2 param_20 = _1963;\n            vec2 param_21 = _1973;\n            vec4 _2068 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1797 > 1.5)\n            {\n                vec3 param_22 = _2068.xyz;\n                vec3 _2078 = fa_dc_to_srgb(param_22);\n                _2072 = _2078;\n            }\n            else\n            {\n                _2072 = _2068.xyz;\n            }\n            vec3 _2087 = (_2072 * 2.0) - vec3(1.0);\n            vec2 _2092 = _2087.xy * _1842.y;\n            vec3 _2114 = (normalize(_1870) * _2092.x) + (normalize(_1877) * _2092.y);\n            vec3 _2117 = normalize(normal);\n            normal = normalize(mix(_2117, normalize((_2117 * max(_2087.z, 0.0500000007450580596923828125)) + (_2114 - (_2117 * dot(_2117, _2114)))), vec3(clamp(_1945 * (_1998 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _6149 = ix < org.x;\n    bool _6158;\n    if (!_6149)\n    {\n        _6158 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6158 = _6149;\n    }\n    bool _6166;\n    if (!_6158)\n    {\n        _6166 = iz < org.y;\n    }\n    else\n    {\n        _6166 = _6158;\n    }\n    bool _6175;\n    if (!_6166)\n    {\n        _6175 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6175 = _6166;\n    }\n    if (_6175)\n    {\n        return 0.0;\n    }\n    int _6185 = ((ix & 31) * 32) + (iz & 31);\n    int _6190 = base + (_6185 >> 2);\n    vec4 _6201 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_6190 & 1023, _6190 >> 10), 0);\n    int _6204 = _6185 & 3;\n    float _6208;\n    if (_6204 == 0)\n    {\n        _6208 = _6201.x;\n    }\n    else\n    {\n        float _6216;\n        if (_6204 == 1)\n        {\n            _6216 = _6201.y;\n        }\n        else\n        {\n            float _6224;\n            if (_6204 == 2)\n            {\n                _6224 = _6201.z;\n            }\n            else\n            {\n                _6224 = _6201.w;\n            }\n            _6216 = _6224;\n        }\n        _6208 = _6216;\n    }\n    return float(y < (_6208 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _6254 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _6259 = _6254.xz - vec2(0.5);\n    vec2 _6262 = floor(_6259);\n    vec2 _6266 = _6259 - _6262;\n    int _6270 = int(_6262.x);\n    int _6274 = int(_6262.y);\n    int _6278 = int(fa_mesh_fs_params[62].x);\n    ivec2 _6286 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _6270;\n    int param_1 = _6274;\n    float _6294 = _6254.y;\n    float param_2 = _6294;\n    int param_3 = _6278;\n    ivec2 param_4 = _6286;\n    int _6302 = _6270 + 1;\n    int param_5 = _6302;\n    int param_6 = _6274;\n    float param_7 = _6294;\n    int param_8 = _6278;\n    ivec2 param_9 = _6286;\n    int _6316 = _6274 + 1;\n    int param_10 = _6270;\n    int param_11 = _6316;\n    float param_12 = _6294;\n    int param_13 = _6278;\n    ivec2 param_14 = _6286;\n    int param_15 = _6302;\n    int param_16 = _6316;\n    float param_17 = _6294;\n    int param_18 = _6278;\n    ivec2 param_19 = _6286;\n    float _6346 = _6266.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _6346), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _6346), _6266.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _5936 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _5946 = _5936 + vec3(dot(_5936, _5936.yzx + vec3(33.3300018310546875)));\n    return fract((_5946.x + _5946.y) * _5946.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _5960 = floor(p);\n    vec2 _5963 = fract(p);\n    vec2 _5971 = (_5963 * _5963) * (vec2(3.0) - (_5963 * 2.0));\n    vec2 _5976 = mod(_5960, vec2(period));\n    vec2 _5983 = mod(_5960 + vec2(1.0), vec2(period));\n    vec2 param = _5976;\n    vec2 param_1 = vec2(_5983.x, _5976.y);\n    float _5995 = _5971.x;\n    vec2 param_2 = vec2(_5976.x, _5983.y);\n    vec2 param_3 = _5983;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _5995), mix(fa_hash21(param_2), fa_hash21(param_3), _5995), _5971.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _6038 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6038 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _6046 = xz * 3.0;\n    vec2 _6052 = mod(floor(_6046), vec2(3840.0));\n    vec2 param = _6052 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _6070 = fract(_6046) - vec2(0.5);\n    vec2 param_1 = _6052 + vec2(3.0);\n    vec2 param_2 = _6052 + vec2(29.0);\n    vec2 _6088 = _6070 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _6052 + vec2(17.0);\n    float _6100 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _6103 = length(_6088);\n    float _6108 = _6103 - (_6100 * 0.3499999940395355224609375);\n    return (_6088 / vec2(max(_6103, 9.9999997473787516355514526367188e-05))) * ((sin(_6108 * 70.0) * (((1.0 - _6100) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6108)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_6070.x), abs(_6070.y))))) * _6038);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _6362 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _6362;\n    float _6366 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _6366;\n    float _6370 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _6370;\n    if (((_6362 <= 0.0) && (_6366 <= 0.0)) && (_6370 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _6388 = 1.0 - fa_shelter(param);\n    float _6390 = wet;\n    float _6391 = _6390 * _6388;\n    wet = _6391;\n    float _6393 = snow;\n    float _6394 = _6393 * _6388;\n    snow = _6394;\n    float _6396 = pud;\n    float _6397 = _6396 * _6388;\n    pud = _6397;\n    if (((_6391 <= 0.0) && (_6394 <= 0.0)) && (_6397 <= 0.0))\n    {\n        return;\n    }\n    vec3 _6412 = s.normal;\n    float _6416 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_6412).y);\n    float _6419 = s.metallic;\n    float _6421 = 1.0 - clamp(_6419, 0.0, 1.0);\n    float _6425 = 1.0 - _6416;\n    float _6426 = wet * _6425;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _6426) * _6421));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _6426);\n    float _6449 = (0.300000011920928955078125 * _6426) * _6421;\n    if (_6449 > s.clearcoat)\n    {\n        s.clearcoat = _6449;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _6462;\n    if (pud > 0.0)\n    {\n        _6462 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _6462 = 0.0;\n    }\n    if (_6462 > 0.0)\n    {\n        vec2 _6480 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _6480 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_6480 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _6514 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _6462) * _6425;\n        if (_6514 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_6514));\n            float _6529 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_6529 > 0.0)\n            {\n                vec2 param_5 = _6480;\n                float param_6 = _6529;\n                float param_7 = fa_footprint;\n                vec2 _6541 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_6541.x, 0.0, _6541.y) * _6514);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _6514));\n            s.metallic *= (1.0 - _6514);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _6514);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _6514);\n            s.clearcoat = max(s.clearcoat, _6514);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_6416 * 0.949999988079071044921875));\n    s.metallic *= _6425;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _6416);\n    s.clearcoat *= _6425;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4656 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4656;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4772 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4777 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4772 > 0.0005000000237487256526947021484375)\n    {\n        if (_4777)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4772;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4772;\n        }\n    }\n    bool _4828 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4828)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4859 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4859)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4777 || _4828) || _4859)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4676 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4679 = _4676.x;\n    float _4681 = _4676.z;\n    vec2 e = vec2(_4679, _4681);\n    if (_4676.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4681)) * ((_4679 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4679)) * ((_4681 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _6630 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _6635 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _6640 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _6645 = fa_light_texel(param_3);\n    bool _6648 = _6645.z < 0.5;\n    bool _6656;\n    if (!_6648)\n    {\n        _6656 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _6656 = _6648;\n    }\n    if (_6656)\n    {\n        return vec3(0.0);\n    }\n    float _6663 = max(_6630.w, 9.9999997473787516355514526367188e-05);\n    vec3 _6666 = _6635.xyz;\n    vec3 _6670 = _6630.xyz;\n    vec3 _6674 = (fa_world_pos - _6670) / vec3(_6663);\n    vec3 _6683 = min(_6674 + vec3(0.5), (_6666 - vec3(0.5)) - _6674);\n    float _6692 = min(_6683.x, min(_6683.y, _6683.z));\n    if (!(_6692 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6707 = _6666 - vec3(1.0);\n    vec3 _6708 = clamp(_6674, vec3(0.0), _6707);\n    vec3 _6716 = min(floor(_6708), max(_6666 - vec3(2.0), vec3(0.0)));\n    vec3 _6720 = _6708 - _6716;\n    vec3 _6732 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _6663));\n    int _6737 = int(_6640.y + 0.5);\n    float _6742 = 0.3257350027561187744140625 * n.y;\n    float _6746 = 0.3257350027561187744140625 * n.z;\n    float _6750 = 0.3257350027561187744140625 * n.x;\n    float _6757 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _6764 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _6773 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _6780 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _6793 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _6800 = 8 + int(_6645.w);\n    float _6827;\n    float _6840;\n    float _6854;\n    for (int k = 0; k < _6800; k++)\n    {\n        float _6813 = float(k & 1);\n        float _6817 = float((k >> 1) & 1);\n        float _6821 = float((k >> 2) & 1);\n        if (_6813 > 0.5)\n        {\n            _6827 = _6720.x;\n        }\n        else\n        {\n            _6827 = 1.0 - _6720.x;\n        }\n        if (_6817 > 0.5)\n        {\n            _6840 = _6720.y;\n        }\n        else\n        {\n            _6840 = 1.0 - _6720.y;\n        }\n        if (_6821 > 0.5)\n        {\n            _6854 = _6720.z;\n        }\n        else\n        {\n            _6854 = 1.0 - _6720.z;\n        }\n        float _6864 = (_6827 * _6840) * _6854;\n        if (!(_6864 > 0.0))\n        {\n            continue;\n        }\n        vec3 _6877 = min(_6716 + vec3(_6813, _6817, _6821), _6707);\n        int _6897 = int(((_6640.x + _6877.x) + (_6635.x * (_6877.y + (_6635.y * _6877.z)))) + 0.5);\n        vec2 _6911 = vec2(float(_6897 % _6737) * 10.0, 1024.0 + (float(_6897 / _6737) * 11.0));\n        vec2 param_4 = _6911 + vec2(9.5, 10.5);\n        vec4 _6919 = fa_gi_fetch(param_4);\n        bool _6922 = _6919.y < 0.5;\n        bool _6931;\n        if (!_6922)\n        {\n            _6931 = _6919.x > _6645.y;\n        }\n        else\n        {\n            _6931 = _6922;\n        }\n        if (_6931)\n        {\n            continue;\n        }\n        vec3 _6943 = _6732 - (_6670 + (_6877 * _6663));\n        float _6946 = length(_6943);\n        vec3 _6952 = _6943 / vec3(max(_6946, 9.9999997473787516355514526367188e-05));\n        float _6962 = max(9.9999997473787516355514526367188e-05, (dot(-_6952, n) + 1.0) * 0.5);\n        float w = _6864 * (_6962 * _6962);\n        vec3 param_5 = _6952;\n        vec2 param_6 = (_6911 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _6982 = fa_gi_fetch(param_6);\n        float _6989 = _6946 / max(_6640.z, 9.9999997473787516355514526367188e-05);\n        float _6992 = _6982.x;\n        if (_6989 > _6992)\n        {\n            float _7005 = max(_6982.y - (_6992 * _6992), 0.0);\n            float _7010 = _6989 - _6992;\n            float _7019 = _7005 / max(_7005 + (_7010 * _7010), 9.9999999600419720025001879548654e-13);\n            w *= ((_7019 * _7019) * _7019);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _6911 + vec2(0.5, 10.5);\n        vec2 param_8 = _6911 + vec2(1.5, 10.5);\n        vec2 param_9 = _6911 + vec2(2.5, 10.5);\n        vec2 param_10 = _6911 + vec2(3.5, 10.5);\n        vec2 param_11 = _6911 + vec2(4.5, 10.5);\n        vec2 param_12 = _6911 + vec2(5.5, 10.5);\n        vec2 param_13 = _6911 + vec2(6.5, 10.5);\n        vec2 param_14 = _6911 + vec2(7.5, 10.5);\n        vec2 param_15 = _6911 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _6742)) + (fa_gi_fetch(param_9).xyz * _6746)) + (fa_gi_fetch(param_10).xyz * _6750)) + (fa_gi_fetch(param_11).xyz * _6757)) + (fa_gi_fetch(param_12).xyz * _6764)) + (fa_gi_fetch(param_13).xyz * _6773)) + (fa_gi_fetch(param_14).xyz * _6780)) + (fa_gi_fetch(param_15).xyz * _6793)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_6692 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _7146;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _7146 = _6645.x;\n    }\n    else\n    {\n        _7146 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_6640.w * _7146);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _7167 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7175;\n    if (_7167)\n    {\n        _7175 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7175 = _7167;\n    }\n    vec4 _7176;\n    if (_7175)\n    {\n        _7176 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7176 = fa_mesh_fs_params[0];\n    }\n    vec3 _7188 = normalize(_7176.xyz - fa_world_pos);\n    int _7193 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _7198 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _7198) && (k < 8); k++)\n    {\n        int param = _7193 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _7188;\n        vec3 _7223 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _7228 = param_3 * left;\n        acc += (_7223 * _7228);\n        left -= _7228;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _7257 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _7257;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _7299 = vec4(fa_world_pos, 1.0);\n        vec2 _7318 = vec2(dot(fa_mesh_fs_params[26], _7299), dot(fa_mesh_fs_params[27], _7299)) / vec2(max(dot(fa_mesh_fs_params[28], _7299), 9.9999997473787516355514526367188e-05));\n        float _7327;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7327 = (_7318.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7327 = 0.5 - (_7318.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_7318.x * 0.5) + 0.5, _7327) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5186;\n    if (fa_lm.z > 0.5)\n    {\n        _5186 = 0.0;\n    }\n    else\n    {\n        _5186 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5197 = _5186 < 1.0;\n    bool _5203;\n    if (_5197)\n    {\n        int param = li;\n        _5203 = fa_light_baked(param);\n    }\n    else\n    {\n        _5203 = _5197;\n    }\n    return _5203 ? _5186 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _697 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _710 = (c - (ru * hx)) - p;\n        vec3 _716 = ru * (2.0 * hx);\n        float _722 = max(dot(_716, _716), 9.9999999392252902907785028219223e-09);\n        float _726 = dot(_710, _716);\n        float t = clamp((-_726) / _722, 0.0, 1.0);\n        if (_697)\n        {\n            float _741 = dot(r, _716);\n            float _747 = _722 - (_741 * _741);\n            if (abs(_747) > (9.9999997473787516355514526367188e-06 * _722))\n            {\n                t = clamp(((dot(r, _710) * _741) - _726) / _747, 0.0, 1.0);\n            }\n        }\n        return (p + _710) + (_716 * t);\n    }\n    vec3 q = p;\n    float _779 = dot(r, axis);\n    bool _787;\n    if (_697)\n    {\n        _787 = abs(_779) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _787 = _697;\n    }\n    if (_787)\n    {\n        float _797 = dot(c - p, axis) / _779;\n        if (_797 > 0.0)\n        {\n            q = p + (r * _797);\n        }\n    }\n    vec3 _810 = q - c;\n    vec2 xy = vec2(dot(_810, ru), dot(_810, uu));\n    if (shape > 0.5)\n    {\n        float _825 = length(xy);\n        if (_825 > hx)\n        {\n            xy *= (hx / _825);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _617 = dot(d, right);\n    float _621 = dot(d, up);\n    float _632;\n    if (((_617 * _617) + (_621 * _621)) > 1.0000000133514319600180897396058e-10)\n    {\n        _632 = atan(_621, _617) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _632 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_632 - floor(_632)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _468 = abs(d);\n    float _470 = _468.x;\n    float _472 = _468.y;\n    bool _473 = _470 >= _472;\n    bool _481;\n    if (_473)\n    {\n        _481 = _470 >= _468.z;\n    }\n    else\n    {\n        _481 = _473;\n    }\n    int _482;\n    if (_481)\n    {\n        _482 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _496;\n        if (_472 >= _468.z)\n        {\n            _496 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _496 = (d.z > 0.0) ? 4 : 5;\n        }\n        _482 = _496;\n    }\n    return _482;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _863 = fa_light_base(param);\n    bool _867 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _863;\n    vec4 _871 = fa_light_texel(param_1);\n    int param_2 = _863 + 1;\n    vec4 _876 = fa_light_texel(param_2);\n    float _879 = _876.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _891 = _867 && (_879 > 2.5);\n    fa_light_is_area = _891;\n    bool _893 = _879 < 0.5;\n    vec3 l;\n    if (_893)\n    {\n        l = normalize(_871.xyz);\n        if (_867)\n        {\n            int param_3 = _863 + 6;\n            vec4 _907 = fa_light_texel(param_3);\n            if (_907.z > 0.5)\n            {\n                int param_4 = _863 + 4;\n                vec4 _917 = fa_light_texel(param_4);\n                int param_5 = _863 + 5;\n                vec4 _922 = fa_light_texel(param_5);\n                vec2 param_6 = _907.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _917.xyz) * _917.w, (-dot(world_pos, _922.xyz)) * _922.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _952 = _871.xyz;\n        vec3 _954 = _952 - world_pos;\n        vec3 to_light = _954;\n        float _957 = length(_954);\n        float reach = _957;\n        bool front = true;\n        if (_891)\n        {\n            int param_8 = _863 + 7;\n            reach = max(_957 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _863 + 4;\n            vec4 _981 = fa_light_texel(param_9);\n            int param_10 = _863 + 5;\n            vec4 _986 = fa_light_texel(param_10);\n            int param_11 = _863 + 6;\n            vec4 _991 = fa_light_texel(param_11);\n            float _992 = _991.w;\n            int param_12 = _863 + 2;\n            vec3 _999 = normalize(fa_light_texel(param_12).xyz);\n            bool _1001 = _992 > 1.5;\n            bool _1009;\n            if (!_1001)\n            {\n                _1009 = dot(_999, to_light) < 0.0;\n            }\n            else\n            {\n                _1009 = _1001;\n            }\n            front = _1009;\n            vec3 r = vec3(0.0);\n            bool _1016 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1027;\n            if (_1016)\n            {\n                _1027 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1027 = _1016;\n            }\n            vec4 _1028;\n            if (_1027)\n            {\n                _1028 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1028 = fa_mesh_fs_params[0];\n            }\n            vec3 _1041 = _1028.xyz - world_pos;\n            bool _1045 = dot(n, n) > 0.5;\n            bool _1053;\n            if (_1045)\n            {\n                _1053 = dot(_1041, _1041) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1053 = _1045;\n            }\n            if (_1053)\n            {\n                r = reflect(-normalize(_1041), normalize(n));\n            }\n            vec3 param_13 = _952;\n            vec3 param_14 = _999;\n            vec3 param_15 = _981.xyz;\n            vec3 param_16 = _986.xyz;\n            float param_17 = _981.w;\n            float param_18 = _986.w;\n            float param_19 = _992;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1089 = length(to_light);\n        dist = _1089;\n        l = to_light / vec3(max(_1089, 9.9999997473787516355514526367188e-05));\n        float _1103 = reach / max(_871.w, 0.001000000047497451305389404296875);\n        float _1109 = clamp(1.0 - (_1103 * _1103), 0.0, 1.0);\n        float _1111;\n        if (front)\n        {\n            _1111 = _1109 * _1109;\n        }\n        else\n        {\n            _1111 = 0.0;\n        }\n        atten = _1111;\n        bool _1122 = _879 < 2.5;\n        if ((_879 > 1.5) && _1122)\n        {\n            int param_22 = _863 + 2;\n            vec4 _1130 = fa_light_texel(param_22);\n            float _1140 = _1130.w;\n            int param_23 = _863 + 3;\n            vec4 _1145 = fa_light_texel(param_23);\n            float _1146 = _1145.x;\n            float cos_inner = _1146;\n            if (_1146 > 1.5)\n            {\n                cos_inner = mix(_1140, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1140, cos_inner, dot(-l, normalize(_1130.xyz)));\n        }\n        if (_867 && (_879 < 1.5))\n        {\n            int param_24 = _863 + 6;\n            vec4 _1170 = fa_light_texel(param_24);\n            if (_1170.z > 0.5)\n            {\n                vec3 _1178 = -to_light;\n                int param_25 = _863 + 4;\n                int param_26 = _863 + 5;\n                vec3 _1192 = fa_light_texel(param_25).xyz;\n                vec3 _1196 = fa_light_texel(param_26).xyz;\n                vec3 _1205 = vec3(dot(_1178, _1192), dot(_1178, _1196), dot(_1178, cross(_1192, _1196)));\n                vec3 param_27 = _1205;\n                int _1209 = fa_cube_face(param_27);\n                int param_28 = _1209;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1236 = vec2(dot(_1205, cross(param_29, param_30)), dot(_1205, param_30)) / vec2(max(dot(_1205, param_29), 9.9999997473787516355514526367188e-05));\n                int _1240 = _1209 / 3;\n                vec2 param_31 = _1170.xy + (vec2(float(_1209 - (_1240 * 3)), float(_1240)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1236.x), 0.5 - (0.5 * _1236.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _863 + 7;\n            vec4 _1270 = fa_light_texel(param_33);\n            if (_1270.z > 0.5)\n            {\n                int param_34 = _863 + 2;\n                int param_35 = _863 + 4;\n                int param_36 = _863 + 5;\n                vec2 param_37 = _1270.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_867 && _1122)\n            {\n                int param_42 = _863 + 6;\n                vec4 _1317 = fa_light_texel(param_42);\n                int param_43 = _863 + 7;\n                vec4 _1322 = fa_light_texel(param_43);\n                bool _1325 = _1317.z > 0.5;\n                bool _1332;\n                if (!_1325)\n                {\n                    _1332 = _1322.z > 0.5;\n                }\n                else\n                {\n                    _1332 = _1325;\n                }\n                if (_1332)\n                {\n                    int param_44 = _863 + 2;\n                    vec4 _1339 = fa_light_texel(param_44);\n                    vec3 _1343 = normalize(_1339.xyz);\n                    int param_45 = _863 + 4;\n                    vec4 _1348 = fa_light_texel(param_45);\n                    int param_46 = _863 + 5;\n                    vec4 _1353 = fa_light_texel(param_46);\n                    if (_1325)\n                    {\n                        vec3 _1361 = -to_light;\n                        float _1368 = _1339.w;\n                        float _1384 = 0.5 / max(dot(_1361, _1343) * (sqrt(max(1.0 - (_1368 * _1368), 0.0)) / max(_1368, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1317.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1361, _1348.xyz) * _1384), 0.5 - (dot(_1361, _1353.xyz) * _1384));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1322.z > 0.5)\n                    {\n                        vec2 param_49 = _1322.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1343;\n                        vec3 param_52 = _1348.xyz;\n                        vec3 param_53 = _1353.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _8197 = _876.xyz * atten;\n    if (_867)\n    {\n        _8197 *= fa_light_tint;\n    }\n    int _1452;\n    if (_893)\n    {\n        _1452 = 0;\n    }\n    else\n    {\n        _1452 = ((_879 > 1.5) && (_879 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _8197, atten, 1.0, dist, _1452);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4199 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4202 = _4199.w > 0.5;\n    bool _4212;\n    if (_4202)\n    {\n        _4212 = abs(d - _4199.x) <= tol;\n    }\n    else\n    {\n        _4212 = _4202;\n    }\n    if (_4212)\n    {\n        best = min(best, mod(floor(_4199.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2255 = fa_shadow_depth(param, param_1);\n    float _2259;\n    if (conv.x < 0.5)\n    {\n        _2259 = _2255;\n    }\n    else\n    {\n        _2259 = (conv.y * conv.z) / (conv.z - (_2255 * (conv.z - conv.y)));\n    }\n    return _2259;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2157;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2157 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2157 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2157, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2305 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2311 = vec2(cos(_2305), sin(_2305));\n    vec2 dir = _2311;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2320;\n        if (k < 0.0)\n        {\n            _2320 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2320 = k;\n        }\n        float _2343 = clamp((_2320 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2361 = sqrt((float(i) + 0.5) * 0.0625) * _2343;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2361));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2375 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2375 < (zr - (_2361 * plane)))\n            {\n                sum += _2375;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2403 = sum / cnt;\n        float _2413;\n        if (k < 0.0)\n        {\n            _2413 = (-k) / max(_2403, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2413 = k;\n        }\n        fa_shadow_want = ((max(zr - _2403, 0.0) * unit) * _2413) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2311;\n    }\n    float lit = 0.0;\n    int _2441 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2441; i_1++)\n    {\n        float _2460 = sqrt((float(i_1) + 0.5) / float(_2441)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2460));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2460 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2441);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3037 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3044;\n    if (!_3037)\n    {\n        _3044 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3044 = _3037;\n    }\n    if (_3044)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3057 = fa_light_texel(param);\n    float _3058 = _3057.x;\n    if (_3058 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3067 = int(_3058 + 0.5);\n    int param_1 = _3067;\n    vec4 _3071 = fa_light_texel(param_1);\n    int param_2 = _3067 + 1;\n    vec4 _3076 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3079 = _3071.y;\n    if (_3079 > 0.0)\n    {\n        float _3096 = 1.0 - smoothstep(0.75 * _3079, _3079, length(world - fa_shadows[27].xyz));\n        fade = _3096;\n        if (_3096 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_3071.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3120 = (_3067 + 2) + (face * 6);\n    int param_4 = _3120;\n    int param_5 = _3120 + 1;\n    int param_6 = _3120 + 3;\n    vec4 _3134 = fa_light_texel(param_6);\n    int param_7 = _3120 + 4;\n    vec4 _3139 = fa_light_texel(param_7);\n    int param_8 = _3120 + 5;\n    vec4 _3144 = fa_light_texel(param_8);\n    float _3156 = _3144.x * max(dot(_3134, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3161 = clamp(dot(n, l), 0.0, 1.0);\n    float _3184 = clamp(dot(n, _3134.xyz), -1.0, 1.0);\n    float _3203 = min(sqrt(1.0 - (_3184 * _3184)) / max(abs(dot(n, world - lpos)) / max(dot(_3134, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3206 = _3076.y;\n    float _3208;\n    if (_3206 > 0.0)\n    {\n        _3208 = _3206;\n    }\n    else\n    {\n        _3208 = 1.5 * _3156;\n    }\n    vec4 _3228 = vec4(world + (n * (_3208 * sqrt(1.0 - (_3161 * _3161)))), 1.0);\n    float _3232 = dot(_3134, _3228);\n    float _3235 = _3144.y;\n    if (_3232 < _3235)\n    {\n        return 1.0;\n    }\n    vec2 _3250 = vec2(dot(fa_light_texel(param_4), _3228), dot(fa_light_texel(param_5), _3228)) / vec2(_3232);\n    float _3252 = _3250.x;\n    bool _3255 = _3252 < _3139.x;\n    bool _3264;\n    if (!_3255)\n    {\n        _3264 = _3252 > _3139.z;\n    }\n    else\n    {\n        _3264 = _3255;\n    }\n    bool _3273;\n    if (!_3264)\n    {\n        _3273 = _3250.y < _3139.y;\n    }\n    else\n    {\n        _3273 = _3264;\n    }\n    bool _3282;\n    if (!_3273)\n    {\n        _3282 = _3250.y > _3139.w;\n    }\n    else\n    {\n        _3282 = _3273;\n    }\n    if (_3282)\n    {\n        return 1.0;\n    }\n    float _3288 = _3076.x;\n    float _3290;\n    if (_3288 > 0.0)\n    {\n        _3290 = _3288;\n    }\n    else\n    {\n        _3290 = 1.5 * _3156;\n    }\n    vec2 param_9 = _3250;\n    vec4 param_10 = _3139;\n    float param_11 = _3232 - (_3290 * (1.0 + (0.5 * _3203)));\n    float param_12 = _3156;\n    float param_13 = 1.0;\n    float param_14 = _3144.z * 0.25;\n    float param_15 = (_3156 * min(_3203, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3235, _3144.z);\n    int param_17 = int(_3071.z + 0.5);\n    float param_18 = _3071.w;\n    float _3341 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return mix(1.0, _3341, fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4232 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4238;\n    if (_4232)\n    {\n        _4238 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4238 = _4232;\n    }\n    bool _4244;\n    if (_4238)\n    {\n        _4244 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4244 = _4238;\n    }\n    if (_4244)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4256 = fa_light_texel(param);\n        float _4257 = _4256.z;\n        if (_4257 > 0.5)\n        {\n            traced = true;\n            float _4270 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4276 = ((0.00200000009499490261077880859375 * _4270) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _4282 = vec4(world, 1.0);\n            float _4287 = dot(fa_mesh_fs_params[28], _4282);\n            if (_4287 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4304 = vec2(dot(fa_mesh_fs_params[26], _4282), dot(fa_mesh_fs_params[27], _4282)) / vec2(_4287);\n                float _4309 = (_4304.x * 0.5) + 0.5;\n                float _4313;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4313 = (_4304.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4313 = 0.5 - (_4304.y * 0.5);\n                }\n                bool _4329 = _4309 >= 0.0;\n                bool _4335;\n                if (_4329)\n                {\n                    _4335 = _4309 < 1.0;\n                }\n                else\n                {\n                    _4335 = _4329;\n                }\n                bool _4341;\n                if (_4335)\n                {\n                    _4341 = _4313 >= 0.0;\n                }\n                else\n                {\n                    _4341 = _4335;\n                }\n                bool _4347;\n                if (_4341)\n                {\n                    _4347 = _4313 < 1.0;\n                }\n                else\n                {\n                    _4347 = _4341;\n                }\n                if (_4347)\n                {\n                    ivec2 _4354 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4365 = clamp(ivec2(vec2(_4309, _4313) * fa_mesh_fs_params[24].zw), ivec2(0), _4354 - ivec2(1));\n                    float _4369;\n                    if (_4257 < 1.5)\n                    {\n                        _4369 = 1.0;\n                    }\n                    else\n                    {\n                        _4369 = (_4257 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4384 = texelFetch(fa_screen_tex_fa_shadow_smp, _4365, 0);\n                    bool _4387 = _4384.w > 0.5;\n                    bool _4397;\n                    if (_4387)\n                    {\n                        _4397 = abs(_4270 - _4384.x) <= _4276;\n                    }\n                    else\n                    {\n                        _4397 = _4387;\n                    }\n                    if (_4397)\n                    {\n                        best = mod(floor(_4384.z / _4369), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4365 + ivec2(-1);\n                        ivec2 param_2 = _4354;\n                        float param_3 = _4270;\n                        float param_4 = _4276;\n                        float param_5 = _4369;\n                        float param_6 = best;\n                        float _4422 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4422;\n                        ivec2 param_7 = _4365 + ivec2(0, -1);\n                        ivec2 param_8 = _4354;\n                        float param_9 = _4270;\n                        float param_10 = _4276;\n                        float param_11 = _4369;\n                        float param_12 = _4422;\n                        float _4437 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4437;\n                        ivec2 param_13 = _4365 + ivec2(1, -1);\n                        ivec2 param_14 = _4354;\n                        float param_15 = _4270;\n                        float param_16 = _4276;\n                        float param_17 = _4369;\n                        float param_18 = _4437;\n                        float _4452 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4452;\n                        ivec2 param_19 = _4365 + ivec2(-1, 0);\n                        ivec2 param_20 = _4354;\n                        float param_21 = _4270;\n                        float param_22 = _4276;\n                        float param_23 = _4369;\n                        float param_24 = _4452;\n                        float _4467 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4467;\n                        ivec2 param_25 = _4365 + ivec2(1, 0);\n                        ivec2 param_26 = _4354;\n                        float param_27 = _4270;\n                        float param_28 = _4276;\n                        float param_29 = _4369;\n                        float param_30 = _4467;\n                        float _4482 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4482;\n                        ivec2 param_31 = _4365 + ivec2(-1, 1);\n                        ivec2 param_32 = _4354;\n                        float param_33 = _4270;\n                        float param_34 = _4276;\n                        float param_35 = _4369;\n                        float param_36 = _4482;\n                        float _4497 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4497;\n                        ivec2 param_37 = _4365 + ivec2(0, 1);\n                        ivec2 param_38 = _4354;\n                        float param_39 = _4270;\n                        float param_40 = _4276;\n                        float param_41 = _4369;\n                        float param_42 = _4497;\n                        float _4512 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4512;\n                        ivec2 param_43 = _4365 + ivec2(1);\n                        ivec2 param_44 = _4354;\n                        float param_45 = _4270;\n                        float param_46 = _4276;\n                        float param_47 = _4369;\n                        float param_48 = _4512;\n                        float _4527 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4527;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4530 = !traced;\n    bool _4537;\n    if (!_4530)\n    {\n        _4537 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4537 = _4530;\n    }\n    if (_4537)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _4550 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4550;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2196;\n    if (i == 0)\n    {\n        _2196 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2214;\n        if (i == 1)\n        {\n            _2214 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2222;\n            if (i == 2)\n            {\n                _2222 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2222 = fa_shadows[24].w;\n            }\n            _2214 = _2222;\n        }\n        _2196 = _2214;\n    }\n    return _2196;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2506 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2511 = clamp(dot(n, l), 0.0, 1.0);\n    float _2517 = sqrt(1.0 - (_2511 * _2511));\n    float _2525 = min(_2517 / max(_2511, 0.20000000298023223876953125), 4.0);\n    float _2530;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2530 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2530 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2555 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2530 * _2517)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2555.xy;\n    z = vec4(0.0);\n    float _2563 = _2555.x;\n    bool _2566 = _2563 < rect.x;\n    bool _2575;\n    if (!_2566)\n    {\n        _2575 = _2563 > rect.z;\n    }\n    else\n    {\n        _2575 = _2566;\n    }\n    bool _2584;\n    if (!_2575)\n    {\n        _2584 = _2555.y < rect.y;\n    }\n    else\n    {\n        _2584 = _2575;\n    }\n    bool _2593;\n    if (!_2584)\n    {\n        _2593 = _2555.y > rect.w;\n    }\n    else\n    {\n        _2593 = _2584;\n    }\n    bool _2600;\n    if (!_2593)\n    {\n        _2600 = _2555.z > 1.0;\n    }\n    else\n    {\n        _2600 = _2593;\n    }\n    if (_2600)\n    {\n        return false;\n    }\n    float _2609;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2609 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2609 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2555.z - ((_2609 * (1.0 + (0.5 * _2525))) / _2506), fa_shadows[ci * 1 + 20].x, _2506, ((fa_shadows[ci * 1 + 20].x * min(_2525, 3.0)) * 0.5) / _2506);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2659 = fa_vsm_texel(param);\n    int _2662 = entry & 3;\n    float _2665;\n    if (_2662 == 0)\n    {\n        _2665 = _2659.x;\n    }\n    else\n    {\n        float _2673;\n        if (_2662 == 1)\n        {\n            _2673 = _2659.y;\n        }\n        else\n        {\n            float _2681;\n            if (_2662 == 2)\n            {\n                _2681 = _2659.z;\n            }\n            else\n            {\n                _2681 = _2659.w;\n            }\n            _2673 = _2681;\n        }\n        _2665 = _2673;\n    }\n    return _2665;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2708 = 0.125 * exp2(float(level));\n    float _2714 = exp2(float(got - level));\n    float _2737 = _2708 * _2714;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2708)) + vec2(0.5))) / vec2(_2714)) * _2737), _2737, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2756 = 0.125 * exp2(float(level));\n    vec2 _2765 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2756));\n    float _2767 = _2765.x;\n    bool _2768 = _2767 < 0.0;\n    bool _2775;\n    if (!_2768)\n    {\n        _2775 = _2765.y < 0.0;\n    }\n    else\n    {\n        _2775 = _2768;\n    }\n    bool _2782;\n    if (!_2775)\n    {\n        _2782 = _2767 >= 64.0;\n    }\n    else\n    {\n        _2782 = _2775;\n    }\n    bool _2789;\n    if (!_2782)\n    {\n        _2789 = _2765.y >= 64.0;\n    }\n    else\n    {\n        _2789 = _2782;\n    }\n    if (_2789)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2805 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2765)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2805.y * 64) + _2805.x;\n    float _2817 = fa_vsm_entry(param, param_1);\n    if (_2817 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2829 = (int(_2817 + 0.5) >> 14) & 15;\n    if (_2829 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2829;\n        vec2 param_4 = _2765;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2817);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2765 * _2756), _2756, _2817);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _2866 = int(found.w + 0.5);\n    int _2874 = (_2866 & 16383) - 1;\n    int _2880 = int(fa_shadows[44].w + 0.5);\n    float _2884 = found.z * 0.0078125;\n    float _2889;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2889 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2889 = found.z * 0.01171875;\n    }\n    float _2902 = _2889 * b.z;\n    int _2928 = _2874 / _2880;\n    vec2 _2944 = (vec2(float(_2874 - (_2928 * _2880)), float(_2928)) * 136.0) + vec2(4.0, 4.0 + fa_shadows[46].w);\n    uv = (_2944 + clamp((((a.xy + (a.zw * _2902)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_2944 - vec2(3.5)) / fa_shadows[46].xy, (_2944 + vec2(131.5)) / fa_shadows[46].xy);\n    float _2976 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _2981;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2981 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2981 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _2902)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_2981 * (1.0 + (0.5 * b.w))) / _2976), _2884, _2976, ((_2884 * min(b.w, 3.0)) * 0.5) / _2976);\n    fa_vsm_fresh = float(_2866 >> 18);\n    return (_2866 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3357 = int(fa_shadows[25].x + 0.5);\n    if (_3357 < 1)\n    {\n        return 1.0;\n    }\n    bool _3366 = fa_shadows[29].y > 0.5;\n    float _3376 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _3379;\n    if (_3366)\n    {\n        _3379 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _3357 - 1;\n        _3379 = fa_shadow_split_at(param);\n    }\n    if (_3376 > _3379)\n    {\n        return 1.0;\n    }\n    int _3401 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3366)\n    {\n        int _3419 = int(fa_shadows[45].w + 0.5);\n        float _3434 = log2(max(((fa_shadows[45].x * _3376) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _3439 = clamp(int(floor(_3434)), 0, _3419);\n        own = _3439;\n        if (((fa_shadows[25].y > 0.0) && (_3434 > 0.0)) && (_3439 < _3419))\n        {\n            t = clamp((fract(_3434) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _3464 = (_3401 == 2) && (own < _3419);\n        wide = _3464;\n        int _3466;\n        if (_3464)\n        {\n            _3466 = min((own + 2), _3419);\n        }\n        else\n        {\n            _3466 = own;\n        }\n        m = _3466;\n        end = _3419 + 1;\n        tries = _3419 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3482 = _3357 > 1;\n        bool _3489;\n        if (_3482)\n        {\n            _3489 = _3376 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3489 = _3482;\n        }\n        if (_3489)\n        {\n            m = 1;\n        }\n        bool _3493 = _3357 > 2;\n        bool _3500;\n        if (_3493)\n        {\n            _3500 = _3376 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3500 = _3493;\n        }\n        if (_3500)\n        {\n            m = 2;\n        }\n        bool _3504 = _3357 > 3;\n        bool _3511;\n        if (_3504)\n        {\n            _3511 = _3376 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3511 = _3504;\n        }\n        if (_3511)\n        {\n            m = 3;\n        }\n        int _3515 = min(_3357, 4);\n        end = _3515;\n        tries = _3515;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_3366)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _3551 = clamp(dot(n, l), 0.0, 1.0);\n        float _3557 = sqrt(1.0 - (_3551 * _3551));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _3557, min(_3557 / max(_3551, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    int _3720;\n    float _3748;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_3366)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _3605 = fa_vsm_page_at(param_1, param_2);\n            float _3607 = _3605.w;\n            bool _3608 = _3607 >= 0.0;\n            has = _3608;\n            none = (_3607 > (-1.5)) && (!_3608);\n            if (_3608)\n            {\n                vec4 param_3 = _3605;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _3628 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3628;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _3644 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3644;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _3401;\n            float param_25 = fa_shadows[25].w;\n            float _3678 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _3678;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3687 = (v >= 0.0) && (v < 1.0);\n            bool _3698;\n            if (_3687)\n            {\n                _3698 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _3698 = _3687;\n            }\n            if (!_3698)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _3720 = end;\n            }\n            else\n            {\n                _3720 = m + 1;\n            }\n            m = _3720;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3366)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3748 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _3748 = fa_shadows[28].w;\n                }\n                int param_27 = m;\n                float _3767 = fa_shadows[25].y * max(fa_shadow_split_at(param_27) - _3748, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = clamp((_3376 - (fa_shadow_split_at(param_28) - _3767)) / _3767, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3366)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3366)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _3816 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_3376 - (fa_shadows[24].x - _3816)) / _3816, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _3837;\n        if ((found + 1) < _3357)\n        {\n            _3837 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3837 = 1.0;\n        }\n        s = mix(s, _3837, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4006 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4012;\n    if (_4006)\n    {\n        _4012 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4012 = _4006;\n    }\n    if (_4012)\n    {\n        float _4026 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4034 = vec4(fa_world_pos, 1.0);\n        float _4040 = dot(fa_mesh_fs_params[28], _4034);\n        if (_4040 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4059 = vec2(dot(fa_mesh_fs_params[26], _4034), dot(fa_mesh_fs_params[27], _4034)) / vec2(_4040);\n            float _4064 = (_4059.x * 0.5) + 0.5;\n            float _4068;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4068 = (_4059.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4068 = 0.5 - (_4059.y * 0.5);\n            }\n            bool _4084 = _4064 >= 0.0;\n            bool _4090;\n            if (_4084)\n            {\n                _4090 = _4064 < 1.0;\n            }\n            else\n            {\n                _4090 = _4084;\n            }\n            bool _4096;\n            if (_4090)\n            {\n                _4096 = _4068 >= 0.0;\n            }\n            else\n            {\n                _4096 = _4090;\n            }\n            bool _4102;\n            if (_4096)\n            {\n                _4102 = _4068 < 1.0;\n            }\n            else\n            {\n                _4102 = _4096;\n            }\n            if (_4102)\n            {\n                vec4 _4127 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4064, _4068) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4130 = _4127.w > 0.5;\n                bool _4146;\n                if (_4130)\n                {\n                    _4146 = abs(_4026 - _4127.x) <= (((0.00200000009499490261077880859375 * _4026) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4146 = _4130;\n                }\n                if (_4146)\n                {\n                    rt_hit = true;\n                    rt_vis = _4127.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4153 = !rt_hit;\n    bool _4160;\n    if (!_4153)\n    {\n        _4160 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4160 = _4153;\n    }\n    if (_4160)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4169 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4169;\n    }\n    if (rt_hit)\n    {\n        float _4176;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4176 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4176 = rt_vis;\n        }\n        return _4176;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4912 = fa_mesh_fs_params[24].x < 0.5;\n    bool _4919;\n    if (!_4912)\n    {\n        _4919 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4919 = _4912;\n    }\n    if (_4919)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4932 = fa_light_texel(param);\n    float _4933 = _4932.y;\n    float len = _4933;\n    if (_4933 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _4943 = fa_mesh_fs_params[65].x > 0.0;\n    bool _4951;\n    if (_4943)\n    {\n        _4951 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _4951 = _4943;\n    }\n    vec4 _4952;\n    if (_4951)\n    {\n        _4952 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _4952 = fa_mesh_fs_params[0];\n    }\n    float _4963 = length(world - _4952.xyz);\n    float _4972 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _4963);\n    if (_4972 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4978 = len;\n    float _4981 = min(_4978, 0.89999997615814208984375 * dist);\n    len = _4981;\n    float _4987 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4963);\n    float _4992 = _4987 + (0.5 * _4981);\n    vec3 _4998 = world + (gn * _4987);\n    float _5000 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5061;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5015 = (float(k) + _5000) * 0.083333335816860198974609375;\n        vec3 _5023 = _4998 + (l * (_5015 * len));\n        vec4 _5029 = vec4(_5023, 1.0);\n        float _5034 = dot(fa_mesh_fs_params[28], _5029);\n        if (_5034 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5052 = vec2(dot(fa_mesh_fs_params[26], _5029), dot(fa_mesh_fs_params[27], _5029)) / vec2(_5034);\n        float _5056 = _5052.x * 0.5;\n        float _5057 = _5056 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5061 = (_5052.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5061 = 0.5 - (_5052.y * 0.5);\n        }\n        bool _5077 = _5057 < 0.0;\n        bool _5084;\n        if (!_5077)\n        {\n            _5084 = _5057 >= 1.0;\n        }\n        else\n        {\n            _5084 = _5077;\n        }\n        bool _5091;\n        if (!_5084)\n        {\n            _5091 = _5061 < 0.0;\n        }\n        else\n        {\n            _5091 = _5084;\n        }\n        bool _5098;\n        if (!_5091)\n        {\n            _5098 = _5061 >= 1.0;\n        }\n        else\n        {\n            _5098 = _5091;\n        }\n        if (_5098)\n        {\n            break;\n        }\n        vec4 _5122 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5057, _5061) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5122.w < 0.5)\n        {\n            continue;\n        }\n        float _5140 = (dot(fa_mesh_fs_params[29].xyz, _5023) + fa_mesh_fs_params[29].w) - _5122.x;\n        if ((_5140 > _4987) && (_5140 < _4992))\n        {\n            occ = max(occ, (1.0 - (_5015 * _5015)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5057, 0.5 - _5056), min(_5061, 1.0 - _5061))));\n        }\n    }\n    return 1.0 - (occ * _4972);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5270 = fa_baked_keep(param);\n    if (_5270 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5296 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _8223 = _5296.color;\n    float _8224 = _5296.attenuation;\n    float _8225 = _5296.shadow;\n    bool _5299 = _5296.type == 0;\n    if (_5299 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5296.direction;\n        float _5310 = fa_shadow_factor(param_5, param_6);\n        _8225 = _5310;\n        _8223 *= _5310;\n    }\n    else\n    {\n        bool _5321 = _5296.type != 0;\n        bool _5327;\n        if (_5321)\n        {\n            _5327 = _8224 > 0.0;\n        }\n        else\n        {\n            _5327 = _5321;\n        }\n        if (_5327)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5296.direction;\n            float _5346 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _8225 = _5346;\n            _8223 *= _5346;\n        }\n    }\n    bool _5356 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5362;\n    if (_5356)\n    {\n        _5362 = _8224 > 0.0;\n    }\n    else\n    {\n        _5362 = _5356;\n    }\n    if (_5362)\n    {\n        float _5369;\n        if (_5299)\n        {\n            _5369 = 1000000000.0;\n        }\n        else\n        {\n            _5369 = _5296._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5296.direction;\n        float param_18 = _5369;\n        float _5387 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _8225 *= _5387;\n        _8223 *= _5387;\n    }\n    float _5400 = _8224;\n    float _5401 = _5400 * _5270;\n    _8224 = _5401;\n    vec3 _5405 = _8223;\n    vec3 _5406 = _5405 * _5270;\n    _8223 = _5406;\n    return LightSample(_5296.direction, _5406, _5401, _8225, _5296._distance, _5296.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _5420;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _5420 = 1.0;\n    }\n    else\n    {\n        _5420 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _5420;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _3878 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _3881;\n            if (_3878 == 0)\n            {\n                _3881 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _3889;\n                if (_3878 == 1)\n                {\n                    _3889 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _3897;\n                    if (_3878 == 2)\n                    {\n                        _3897 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _3905;\n                        if (_3878 == 3)\n                        {\n                            _3905 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _3915 = bvec3(_3878 == 4);\n                            _3905 = vec3(_3915.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _3915.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _3915.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _3897 = _3905;\n                    }\n                    _3889 = _3897;\n                }\n                _3881 = _3889;\n            }\n            paint = mix(_3881, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _3937 = int(fa_shadows[25].x + 0.5);\n    float _3947 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3950 = _3937 > 0;\n    bool _3959;\n    if (_3950)\n    {\n        int param = _3937 - 1;\n        _3959 = _3947 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3959 = _3950;\n    }\n    if (_3959)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3963 = _3937 > 1;\n        bool _3970;\n        if (_3963)\n        {\n            _3970 = _3947 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3970 = _3963;\n        }\n        if (_3970)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3974 = _3937 > 2;\n        bool _3981;\n        if (_3974)\n        {\n            _3981 = _3947 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3981 = _3974;\n        }\n        if (_3981)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3985 = _3937 > 3;\n        bool _3992;\n        if (_3985)\n        {\n            _3992 = _3947 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3992 = _3985;\n        }\n        if (_3992)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _5507 = ivec2(frag) & ivec2(3);\n    int _5510 = _5507.x;\n    int _5513 = _5507.y;\n    int _5514 = _5513 & 1;\n    int _5527 = _5513 >> 1;\n    return (float((4 * ((2 * ((_5510 & 1) ^ _5514)) + _5514)) + ((2 * ((_5510 >> 1) ^ _5527)) + _5527)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _5550 = fa_mesh_fs_params[54].z > 0.5;\n    if (_5550)\n    {\n        vec3 param = c;\n        vec3 _5555 = fa_linear_to_srgb(param);\n        c = _5555;\n    }\n    float _5560 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _5565;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _5575;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _5575 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _5575 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_5575, 0.0);\n        _5565 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _5565 = 0.5;\n    }\n    c = floor((c * _5560) + vec3(_5565)) / vec3(_5560);\n    if (_5550)\n    {\n        vec3 param_2 = c;\n        vec3 _5605 = fa_srgb_to_linear(param_2);\n        c = _5605;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _7961 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7961 = -_7961;\n    }\n    vec2 param = fa_uv;\n    vec2 _7433 = fa_retro_uv(param);\n    bool _7440 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7448;\n    if (_7440)\n    {\n        _7448 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7448 = _7440;\n    }\n    vec4 _7449;\n    if (_7448)\n    {\n        _7449 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7449 = fa_mesh_fs_params[0];\n    }\n    vec3 _7461 = normalize(_7449.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _7961, fa_world_tangent, _7433, fa_vertex_color, _7461, gl_FrontFacing);\n    Surface _7469 = fa_standard_surface(param_2);\n    vec3 _7992 = _7469.albedo;\n    float _7993 = _7469.alpha;\n    vec3 _7994 = _7469.normal;\n    float _7995 = _7469.metallic;\n    float _7996 = _7469.roughness;\n    float _7997 = _7469.occlusion;\n    vec3 _7998 = _7469.emission;\n    float _7999 = _7469.clearcoat;\n    float _8000 = _7469.clearcoat_roughness;\n    vec3 _8001 = _7469.sheen_color;\n    float _8002 = _7469.sheen_roughness;\n    float _8003 = _7469.anisotropy;\n    float _8004 = _7469.anisotropy_rotation;\n    float _8005 = _7469.specular;\n    float _8006 = _7469.ior;\n    vec3 _8007 = _7469.specular_color;\n    float _8008 = _7469.transmission;\n    float _8009 = _7469.thickness;\n    vec3 _8010 = _7469.attenuation_color;\n    float _8011 = _7469.attenuation_distance;\n    float _8012 = _7469.hair;\n    float _8013 = _7469.hair_shift;\n    float _8014 = _7469.hair_secondary_shift;\n    vec3 _8015 = _7469.hair_secondary_color;\n    float _8016 = _7469.hair_wrap;\n    vec2 _8017 = _7469.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _7961, fa_world_tangent, _7433, fa_vertex_color, _7461, gl_FrontFacing);\n    Surface param_4 = _7469;\n    surface(param_3, param_4);\n    _7992 = param_4.albedo;\n    _7993 = param_4.alpha;\n    _7994 = param_4.normal;\n    _7995 = param_4.metallic;\n    _7996 = param_4.roughness;\n    _7997 = param_4.occlusion;\n    _7998 = param_4.emission;\n    _7999 = param_4.clearcoat;\n    _8000 = param_4.clearcoat_roughness;\n    _8001 = param_4.sheen_color;\n    _8002 = param_4.sheen_roughness;\n    _8003 = param_4.anisotropy;\n    _8004 = param_4.anisotropy_rotation;\n    _8005 = param_4.specular;\n    _8006 = param_4.ior;\n    _8007 = param_4.specular_color;\n    _8008 = param_4.transmission;\n    _8009 = param_4.thickness;\n    _8010 = param_4.attenuation_color;\n    _8011 = param_4.attenuation_distance;\n    _8012 = param_4.hair;\n    _8013 = param_4.hair_shift;\n    _8014 = param_4.hair_secondary_shift;\n    _8015 = param_4.hair_secondary_color;\n    _8016 = param_4.hair_wrap;\n    _8017 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _7961;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _7992 = param_7;\n    _7994 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_7992, _7993, _7994, _7995, _7996, _7997, _7998, _7999, _8000, _8001, _8002, _8003, _8004, _8005, _8006, _8007, _8008, _8009, _8010, _8011, _8012, _8013, _8014, _8015, _8016, _8017);\n        vec3 param_10 = _7961;\n        fa_apply_weather(param_9, param_10);\n        _7992 = param_9.albedo;\n        _7993 = param_9.alpha;\n        _7994 = param_9.normal;\n        _7995 = param_9.metallic;\n        _7996 = param_9.roughness;\n        _7997 = param_9.occlusion;\n        _7998 = param_9.emission;\n        _7999 = param_9.clearcoat;\n        _8000 = param_9.clearcoat_roughness;\n        _8001 = param_9.sheen_color;\n        _8002 = param_9.sheen_roughness;\n        _8003 = param_9.anisotropy;\n        _8004 = param_9.anisotropy_rotation;\n        _8005 = param_9.specular;\n        _8006 = param_9.ior;\n        _8007 = param_9.specular_color;\n        _8008 = param_9.transmission;\n        _8009 = param_9.thickness;\n        _8010 = param_9.attenuation_color;\n        _8011 = param_9.attenuation_distance;\n        _8012 = param_9.hair;\n        _8013 = param_9.hair_shift;\n        _8014 = param_9.hair_secondary_shift;\n        _8015 = param_9.hair_secondary_color;\n        _8016 = param_9.hair_wrap;\n        _8017 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _7992;\n    }\n    else\n    {\n        vec3 _7520 = _7994;\n        vec3 _7521 = normalize(_7520);\n        _7994 = _7521;\n        vec3 param_11 = _7521;\n        vec3 lit = (fa_indirect_diffuse(param_11) * _7992) * _7997;\n        int _7540 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _7540; ln++)\n        {\n            int param_12 = ln;\n            int _7553 = fa_cl_light(param_12);\n            int param_13 = _7553;\n            if (fa_baked_keep(param_13) <= 0.0)\n            {\n                continue;\n            }\n            int param_14 = _7553;\n            vec3 param_15 = fa_world_pos;\n            vec3 param_16 = _7961;\n            LightSample _7569 = fa_light_shadowed(param_14, param_15, param_16);\n            SurfaceInput param_17 = SurfaceInput(fa_world_pos, _7961, fa_world_tangent, _7433, fa_vertex_color, _7461, gl_FrontFacing);\n            Surface param_18 = Surface(_7992, _7993, _7994, _7995, _7996, _7997, _7998, _7999, _8000, _8001, _8002, _8003, _8004, _8005, _8006, _8007, _8008, _8009, _8010, _8011, _8012, _8013, _8014, _8015, _8016, _8017);\n            LightSample param_19 = _7569;\n            lit += light(param_17, param_18, param_19);\n        }\n        result = lit;\n    }\n    vec3 _7584 = result;\n    vec3 _7585 = _7584 + _7998;\n    result = _7585;\n    vec3 param_20 = _7585;\n    vec3 param_21 = fa_world_pos;\n    result = fa_shadow_debug(param_20, param_21);\n    bool _7594 = fa_mesh_fs_params[7].w > 0.0;\n    bool _7601;\n    if (!_7594)\n    {\n        _7601 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _7601 = _7594;\n    }\n    if (_7601)\n    {\n        bool _7617;\n        if (_7440)\n        {\n            _7617 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _7617 = _7440;\n        }\n        vec4 _7618;\n        if (_7617)\n        {\n            _7618 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _7618 = fa_mesh_fs_params[0];\n        }\n        vec3 _7628 = fa_world_pos - _7618.xyz;\n        float _7634 = dot(_7628, fa_mesh_fs_params[9].xyz);\n        bool _7638 = fa_mesh_fs_params[9].w > 0.5;\n        float _7639;\n        if (_7638)\n        {\n            _7639 = _7634;\n        }\n        else\n        {\n            _7639 = length(_7628);\n        }\n        float _7651 = _7639 - fa_mesh_fs_params[8].x;\n        if (_7651 > 0.0)\n        {\n            float _7660 = fa_mesh_fs_params[7].w * _7651;\n            float tau = _7660 * _7660;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _7676;\n                if (_7638)\n                {\n                    _7676 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _7634);\n                }\n                else\n                {\n                    bool _7696;\n                    if (_7440)\n                    {\n                        _7696 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _7696 = _7440;\n                    }\n                    vec4 _7697;\n                    if (_7696)\n                    {\n                        _7697 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _7697 = fa_mesh_fs_params[0];\n                    }\n                    _7676 = _7697.y;\n                }\n                float _7716 = mix(_7676, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _7639, 0.0, 1.0));\n                float _7720 = fa_world_pos.y - _7716;\n                float _7725 = _7716 - fa_mesh_fs_params[8].z;\n                float _7730 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _7733 = _7725 <= 0.0;\n                bool _7734 = !_7733;\n                bool _7740;\n                if (_7734)\n                {\n                    _7740 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7740 = _7733;\n                }\n                float _7741;\n                if (_7740)\n                {\n                    _7741 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _7741 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _7725, 80.0));\n                }\n                bool _7768;\n                if (_7734)\n                {\n                    _7768 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7768 = _7733;\n                }\n                float _7769;\n                if (_7768)\n                {\n                    _7769 = fa_mesh_fs_params[8].y * _7725;\n                }\n                else\n                {\n                    _7769 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7725, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _7794 = _7730 <= 0.0;\n                bool _7801;\n                if (!_7794)\n                {\n                    _7801 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7801 = _7794;\n                }\n                float _7802;\n                if (_7801)\n                {\n                    _7802 = fa_mesh_fs_params[8].y * _7730;\n                }\n                else\n                {\n                    _7802 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7730, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _7829;\n                if (abs(_7720) < 0.001000000047497451305389404296875)\n                {\n                    _7829 = _7741;\n                }\n                else\n                {\n                    _7829 = (_7802 - _7769) / _7720;\n                }\n                tau += (_7651 * max(_7829, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_7639 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_22 = result;\n        vec3 _7899 = fa_retro_depth(param_22);\n        result = _7899;\n    }\n    fa_frag_color = vec4(result, _7993);\n}\n\n",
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
            "inst_name": "_519",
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
            "inst_name": "_2208",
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
            "inst_name": "_5426",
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
            "inst_name": "_519",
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
            "inst_name": "_2208",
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
            "inst_name": "_5426",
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
            "inst_name": "_519",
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
            "inst_name": "_2208",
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
            "inst_name": "_5426",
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
            "inst_name": "_519",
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
            "inst_name": "_2208",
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
            "inst_name": "_5426",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _205;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _258 = fa_tex_fix(param_2, param_3);\n    vec4 _1023 = base_t;\n    _1023.x = _258.x;\n    _1023.y = _258.y;\n    _1023.z = _258.z;\n    base_t = _1023;\n    vec4 _274 = (_1023 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _966 = i.world_normal;\n    vec2 _989 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_313 * 2.0) - vec3(1.0);\n        bool _321 = fa_mesh_fs_params[57].w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _989 = m.xy;\n        }\n        else\n        {\n            vec3 _337 = m;\n            vec2 _339 = _337.xy * fa_mesh_fs_params[6].x;\n            vec3 _1031 = _337;\n            _1031.x = _339.x;\n            _1031.y = _339.y;\n            m = _1031;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1031;\n            _966 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _370 = fa_tex_fix(param_12, param_13);\n    vec4 _1034 = mrt;\n    _1034.x = _370.x;\n    _1034.y = _370.y;\n    _1034.z = _370.z;\n    mrt = _1034;\n    vec4 _402 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _446 = fa_tex_fix(param_20, param_21);\n    float _971 = fa_mesh_fs_params[20].x;\n    float _972 = fa_mesh_fs_params[20].y;\n    float _975 = fa_mesh_fs_params[20].z;\n    float _974 = fa_mesh_fs_params[21].w;\n    float _977 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _971 *= _414.y;\n            _972 *= _414.z;\n            _974 *= _402.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _975 *= mrt.x;\n            _977 *= mrt.w;\n        }\n    }\n    return Surface(_274.xyz, _274.w, _966, clamp(fa_mesh_fs_params[5].x * _370.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_414.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _446), _971, _972, fa_mesh_fs_params[21].xyz, _974, _975, fa_mesh_fs_params[20].w, _977, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _989);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _837 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _837 = -_837;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    bool _624 = fa_mesh_fs_params[65].x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    vec4 _633;\n    if (_632)\n    {\n        _633 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _633 = fa_mesh_fs_params[0];\n    }\n    vec3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _837, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _837, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _661 = normalize(param_3.normal);\n    vec3 _676 = normalize(vec3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    vec2 e = _676.xy / vec2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
    }
  }
}
