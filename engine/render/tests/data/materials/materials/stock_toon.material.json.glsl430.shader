{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "960053890b56f28079771aa7899e13dbaa378394e4a1287cc883eda2dca290db",
  "slang": "glsl430",
  "params": [
    "ambientFlat",
    "matcapColor",
    "outlineColor",
    "outlineWidth",
    "rimColor",
    "rimLift",
    "rimLighting",
    "rimPower",
    "shadeColor",
    "shadeFromBase",
    "shadingShift",
    "shadingToony"
  ],
  "textures": [
    "matcapTex",
    "rimTex",
    "shadeTex"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _198 = cross(model[1].xyz, model[2].xyz);\n    float _202 = (dot(model[0].xyz, _198) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_198 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _202, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _202), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _281 = max(fa_material_vs[3].x, 0.0);\n    float _285 = length(v.world_normal);\n    if ((_281 <= 0.0) || (_285 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_285)) * _281);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _76 = fa_mesh_vs_params[11].x > 0.0;\n    bool _83;\n    if (_76)\n    {\n        _83 = p.w > 0.0;\n    }\n    else\n    {\n        _83 = _76;\n    }\n    if (_83)\n    {\n        vec2 _97 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _98 = p;\n        float _101 = p.w;\n        float _112 = p.w;\n        vec2 _113 = (floor(((_98.xy / vec2(_101)) * _97) + vec2(0.5)) / _97) * _112;\n        p.x = _113.x;\n        p.y = _113.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _125;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _125 = uv * p.w;\n    }\n    else\n    {\n        _125 = uv;\n    }\n    return _125;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _332 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _506 = _332.world_pos;\n    fa_world_pos = _506;\n    fa_world_normal = _332.world_normal;\n    fa_world_tangent = _332.world_tangent;\n    fa_vertex_color = _332.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_506, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _332;\n        vec4 param_7 = clip;\n        vec3 param_8 = _506;\n        vec4 _374 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _374;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _385 = fa_retro_snap(param_9);\n    clip = _385;\n    vec2 param_10 = _332.uv;\n    vec4 param_11 = _385;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[12];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 7) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 8) uniform sampler2D rimTex_rimTex_smp;\nlayout(binding = 9) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\nlayout(binding = 13) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6379;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _6379 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6379 = uv;\n    }\n    return _6379;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1575 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1582;\n    if (!_1575)\n    {\n        _1582 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1582 = _1575;\n    }\n    bool _1590;\n    if (!_1582)\n    {\n        _1590 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1590 = _1582;\n    }\n    bool _1597;\n    if (!_1590)\n    {\n        _1597 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1597 = _1590;\n    }\n    bool _1604;\n    if (!_1597)\n    {\n        _1604 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1604 = _1597;\n    }\n    if (_1604)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1614 = vec4(world_pos, 1.0);\n    float _1620 = dot(fa_mesh_fs_params[16], _1614);\n    if (!(_1620 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1642 = vec2(dot(fa_mesh_fs_params[14], _1614), dot(fa_mesh_fs_params[15], _1614)) / vec2(_1620);\n    int _1646 = int(fa_mesh_fs_params[18].x);\n    int _1650 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1650) + clamp(int(floor(((_1642.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1650 - 1)) * _1646)) + clamp(int(floor(((_1642.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1646 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1726 = fa_cluster_texel(param);\n    return ivec2(int(_1726.x), int(_1726.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5873 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5876 = fwidth(_5873);\n    bool _5879 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5886;\n    if (!_5879)\n    {\n        _5886 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5886 = _5879;\n    }\n    if (_5886)\n    {\n        fa_rt_slope = min(1.5 * _5876, 0.100000001490116119384765625 * _5873);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5901 = fa_cluster_lookup(param);\n    fa_cl_slot = _5901.x;\n    fa_cl_local = _5901.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6363 = fa_linear_to_srgb(param);\n        c = _6363;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6371 = fa_srgb_to_linear(param_1);\n            c = _6371;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _409;\n    if (i.front_facing)\n    {\n        _409 = i.world_normal;\n    }\n    else\n    {\n        _409 = -i.world_normal;\n    }\n    vec3 _433 = normalize(i.world_tangent.xyz - (_409 * dot(_409, i.world_tangent.xyz)));\n    vec3 _460 = normalize(((_433 * m.x) + ((cross(_409, _433) * i.world_tangent.w) * m.y)) + (_409 * m.z));\n    vec3 _463;\n    if (i.front_facing)\n    {\n        _463 = _460;\n    }\n    else\n    {\n        _463 = -_460;\n    }\n    return _463;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6524 = fa_tex_fix(param_2, param_3);\n    vec4 _8568 = base_t;\n    _8568.x = _6524.x;\n    _8568.y = _6524.y;\n    _8568.z = _6524.z;\n    base_t = _8568;\n    vec4 _6538 = (_8568 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _8315 = i.world_normal;\n    vec2 _8338 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6573 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6573 * 2.0) - vec3(1.0);\n        bool _6580 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6587;\n        if (_6580)\n        {\n            _6587 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6587 = _6580;\n        }\n        if (_6587)\n        {\n            _8338 = m.xy;\n        }\n        else\n        {\n            vec3 _6596 = m;\n            vec2 _6598 = _6596.xy * fa_mesh_fs_params[6].x;\n            vec3 _8576 = _6596;\n            _8576.x = _6598.x;\n            _8576.y = _6598.y;\n            m = _8576;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _8576;\n            _8315 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6628 = fa_tex_fix(param_12, param_13);\n    vec4 _8579 = mrt;\n    _8579.x = _6628.x;\n    _8579.y = _6628.y;\n    _8579.z = _6628.z;\n    mrt = _8579;\n    vec4 _6658 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6658.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6669 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6701 = fa_tex_fix(param_20, param_21);\n    float _8320 = fa_mesh_fs_params[20].x;\n    float _8321 = fa_mesh_fs_params[20].y;\n    float _8324 = fa_mesh_fs_params[20].z;\n    float _8323 = fa_mesh_fs_params[21].w;\n    float _8326 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _8320 *= _6669.y;\n            _8321 *= _6669.z;\n            _8323 *= _6658.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _8324 *= mrt.x;\n            _8326 *= mrt.w;\n        }\n    }\n    return Surface(_6538.xyz, _6538.w, _8315, clamp(fa_mesh_fs_params[5].x * _6628.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6628.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6669.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6701), _8320, _8321, fa_mesh_fs_params[21].xyz, _8323, _8324, fa_mesh_fs_params[20].w, _8326, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _8338);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _6088 = normalize(s.normal);\n    vec3 _6101 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_6101, _6088), -dot(cross(i.view_dir, _6101), _6088)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1799 = rect.zw - rect.xy;\n    vec2 _1803 = _1799 * atlas;\n    vec2 _1807 = ddx * _1803;\n    vec2 _1811 = ddy * _1803;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1799), clamp(0.5 * log2(max(max(dot(_1807, _1807), dot(_1811, _1811)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1844 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1851;\n    if (!_1844)\n    {\n        _1851 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1851 = _1844;\n    }\n    if (_1851)\n    {\n        return;\n    }\n    vec3 _1857 = dFdx(world_pos);\n    vec3 _1860 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1864 = fa_cluster_texel(param);\n    int _1868 = int(_1864.w);\n    if (_1868 < 1)\n    {\n        return;\n    }\n    int _1878 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1878;\n    vec4 _1882 = fa_light_texel(param_1);\n    vec2 _1885 = _1882.yz;\n    int _1889 = int(_1882.w);\n    int param_2 = _1878 + 1;\n    vec4 _1894 = fa_light_texel(param_2);\n    float _1895 = _1894.x;\n    int _1901 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1905 = int(_1864.z);\n    vec3 _2170;\n    for (int k = 0; k < _1868; k++)\n    {\n        int _1918 = _1905 + k;\n        int param_3 = _1889 + (_1918 >> 2);\n        int _1935 = (_1878 + 2) + (int(fa_light_texel(param_3)[_1918 & 3]) * 7);\n        int param_4 = _1935 + 6;\n        vec4 _1940 = fa_light_texel(param_4);\n        if (((int(_1940.w + 0.5) >> _1901) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1935;\n        vec4 _1955 = fa_light_texel(param_5);\n        int param_6 = _1935 + 1;\n        vec4 _1960 = fa_light_texel(param_6);\n        int param_7 = _1935 + 2;\n        vec4 _1965 = fa_light_texel(param_7);\n        vec3 _1968 = _1955.xyz;\n        float _1973 = dot(_1968, world_pos) + _1955.w;\n        vec3 _1975 = _1960.xyz;\n        float _1980 = dot(_1975, world_pos) + _1960.w;\n        vec3 _1982 = _1965.xyz;\n        float _1987 = dot(_1982, world_pos) + _1965.w;\n        bool _1992 = abs(_1973) > 0.5;\n        bool _2000;\n        if (!_1992)\n        {\n            _2000 = abs(_1980) > 0.5;\n        }\n        else\n        {\n            _2000 = _1992;\n        }\n        bool _2008;\n        if (!_2000)\n        {\n            _2008 = abs(_1987) > 0.5;\n        }\n        else\n        {\n            _2008 = _2000;\n        }\n        if (_2008)\n        {\n            continue;\n        }\n        float _2023 = clamp(dot(geo_normal, normalize(_1982)) * _1940.z, 0.0, 1.0);\n        if (_2023 <= 0.0)\n        {\n            continue;\n        }\n        float _2043 = (clamp((0.5 - abs(_1987)) * 10.0, 0.0, 1.0) * _2023) * _1940.x;\n        vec2 _2051 = vec2(_1973 + 0.5, 0.5 - _1980);\n        vec2 _2061 = vec2(dot(_1968, _1857), dot(_1975, _1857));\n        vec2 _2071 = vec2(dot(_1968, _1860), dot(_1975, _1860));\n        int param_8 = _1935 + 5;\n        vec4 _2076 = fa_light_texel(param_8);\n        int param_9 = _1935 + 3;\n        vec4 _2081 = fa_light_texel(param_9);\n        int param_10 = _1935 + 4;\n        vec4 _2086 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2076.xyz;\n        bool _2096 = _2081.z > _2081.x;\n        if (_2096)\n        {\n            vec4 param_11 = _2081;\n            vec2 param_12 = _2051;\n            vec2 param_13 = _1885;\n            vec2 param_14 = _2061;\n            vec2 param_15 = _2071;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1895 > 0.5) && (_1895 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2122 = fa_dc_to_linear(param_16);\n                vec4 _8416 = tx;\n                _8416.x = _2122.x;\n                _8416.y = _2122.y;\n                _8416.z = _2122.z;\n                tx = _8416;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2043 * tex_a) * _2076.w, 0.0, 1.0)));\n        if (_2086.z > _2086.x)\n        {\n            vec4 param_17 = _2086;\n            vec2 param_18 = _2051;\n            vec2 param_19 = _1885;\n            vec2 param_20 = _2061;\n            vec2 param_21 = _2071;\n            vec4 _2166 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1895 > 1.5)\n            {\n                vec3 param_22 = _2166.xyz;\n                vec3 _2176 = fa_dc_to_srgb(param_22);\n                _2170 = _2176;\n            }\n            else\n            {\n                _2170 = _2166.xyz;\n            }\n            vec3 _2185 = (_2170 * 2.0) - vec3(1.0);\n            vec2 _2190 = _2185.xy * _1940.y;\n            vec3 _2212 = (normalize(_1968) * _2190.x) + (normalize(_1975) * _2190.y);\n            vec3 _2215 = normalize(normal);\n            normal = normalize(mix(_2215, normalize((_2215 * max(_2185.z, 0.0500000007450580596923828125)) + (_2212 - (_2215 * dot(_2215, _2212)))), vec3(clamp(_2043 * (_2096 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _7035 = ix < org.x;\n    bool _7044;\n    if (!_7035)\n    {\n        _7044 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7044 = _7035;\n    }\n    bool _7052;\n    if (!_7044)\n    {\n        _7052 = iz < org.y;\n    }\n    else\n    {\n        _7052 = _7044;\n    }\n    bool _7061;\n    if (!_7052)\n    {\n        _7061 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7061 = _7052;\n    }\n    if (_7061)\n    {\n        return 0.0;\n    }\n    int _7071 = ((ix & 31) * 32) + (iz & 31);\n    int _7076 = base + (_7071 >> 2);\n    vec4 _7087 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_7076 & 1023, _7076 >> 10), 0);\n    int _7090 = _7071 & 3;\n    float _7094;\n    if (_7090 == 0)\n    {\n        _7094 = _7087.x;\n    }\n    else\n    {\n        float _7102;\n        if (_7090 == 1)\n        {\n            _7102 = _7087.y;\n        }\n        else\n        {\n            float _7110;\n            if (_7090 == 2)\n            {\n                _7110 = _7087.z;\n            }\n            else\n            {\n                _7110 = _7087.w;\n            }\n            _7102 = _7110;\n        }\n        _7094 = _7102;\n    }\n    return float(y < (_7094 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _7140 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _7145 = _7140.xz - vec2(0.5);\n    vec2 _7148 = floor(_7145);\n    vec2 _7152 = _7145 - _7148;\n    int _7156 = int(_7148.x);\n    int _7160 = int(_7148.y);\n    int _7164 = int(fa_mesh_fs_params[62].x);\n    ivec2 _7172 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _7156;\n    int param_1 = _7160;\n    float _7180 = _7140.y;\n    float param_2 = _7180;\n    int param_3 = _7164;\n    ivec2 param_4 = _7172;\n    int _7188 = _7156 + 1;\n    int param_5 = _7188;\n    int param_6 = _7160;\n    float param_7 = _7180;\n    int param_8 = _7164;\n    ivec2 param_9 = _7172;\n    int _7202 = _7160 + 1;\n    int param_10 = _7156;\n    int param_11 = _7202;\n    float param_12 = _7180;\n    int param_13 = _7164;\n    ivec2 param_14 = _7172;\n    int param_15 = _7188;\n    int param_16 = _7202;\n    float param_17 = _7180;\n    int param_18 = _7164;\n    ivec2 param_19 = _7172;\n    float _7232 = _7152.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7232), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7232), _7152.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _6822 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _6832 = _6822 + vec3(dot(_6822, _6822.yzx + vec3(33.3300018310546875)));\n    return fract((_6832.x + _6832.y) * _6832.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _6846 = floor(p);\n    vec2 _6849 = fract(p);\n    vec2 _6857 = (_6849 * _6849) * (vec2(3.0) - (_6849 * 2.0));\n    vec2 _6862 = mod(_6846, vec2(period));\n    vec2 _6869 = mod(_6846 + vec2(1.0), vec2(period));\n    vec2 param = _6862;\n    vec2 param_1 = vec2(_6869.x, _6862.y);\n    float _6881 = _6857.x;\n    vec2 param_2 = vec2(_6862.x, _6869.y);\n    vec2 param_3 = _6869;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6881), mix(fa_hash21(param_2), fa_hash21(param_3), _6881), _6857.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _6924 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6924 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _6932 = xz * 3.0;\n    vec2 _6938 = mod(floor(_6932), vec2(3840.0));\n    vec2 param = _6938 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _6956 = fract(_6932) - vec2(0.5);\n    vec2 param_1 = _6938 + vec2(3.0);\n    vec2 param_2 = _6938 + vec2(29.0);\n    vec2 _6974 = _6956 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _6938 + vec2(17.0);\n    float _6986 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _6989 = length(_6974);\n    float _6994 = _6989 - (_6986 * 0.3499999940395355224609375);\n    return (_6974 / vec2(max(_6989, 9.9999997473787516355514526367188e-05))) * ((sin(_6994 * 70.0) * (((1.0 - _6986) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6994)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_6956.x), abs(_6956.y))))) * _6924);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _7248 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _7248;\n    float _7252 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _7252;\n    float _7256 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _7256;\n    if (((_7248 <= 0.0) && (_7252 <= 0.0)) && (_7256 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _7274 = 1.0 - fa_shelter(param);\n    float _7276 = wet;\n    float _7277 = _7276 * _7274;\n    wet = _7277;\n    float _7279 = snow;\n    float _7280 = _7279 * _7274;\n    snow = _7280;\n    float _7282 = pud;\n    float _7283 = _7282 * _7274;\n    pud = _7283;\n    if (((_7277 <= 0.0) && (_7280 <= 0.0)) && (_7283 <= 0.0))\n    {\n        return;\n    }\n    vec3 _7298 = s.normal;\n    float _7302 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_7298).y);\n    float _7305 = s.metallic;\n    float _7307 = 1.0 - clamp(_7305, 0.0, 1.0);\n    float _7311 = 1.0 - _7302;\n    float _7312 = wet * _7311;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7312) * _7307));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _7312);\n    float _7335 = (0.300000011920928955078125 * _7312) * _7307;\n    if (_7335 > s.clearcoat)\n    {\n        s.clearcoat = _7335;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7348;\n    if (pud > 0.0)\n    {\n        _7348 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7348 = 0.0;\n    }\n    if (_7348 > 0.0)\n    {\n        vec2 _7366 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _7366 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_7366 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7400 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7348) * _7311;\n        if (_7400 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_7400));\n            float _7415 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_7415 > 0.0)\n            {\n                vec2 param_5 = _7366;\n                float param_6 = _7415;\n                float param_7 = fa_footprint;\n                vec2 _7427 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_7427.x, 0.0, _7427.y) * _7400);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7400));\n            s.metallic *= (1.0 - _7400);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7400);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7400);\n            s.clearcoat = max(s.clearcoat, _7400);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_7302 * 0.949999988079071044921875));\n    s.metallic *= _7311;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7302);\n    s.clearcoat *= _7311;\n}\n\nvec3 fa_param_color(vec3 c)\n{\n    vec3 _476 = max(c, vec3(0.0));\n    vec3 _496 = mix(pow((_476 + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), _476 * vec3(0.077399380505084991455078125), step(_476, vec3(0.040449999272823333740234375)));\n    bvec3 _510 = bvec3(fa_mesh_fs_params[54].z > 0.5);\n    return vec3(_510.x ? _496.x : c.x, _510.y ? _496.y : c.y, _510.z ? _496.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5844;\n    if (fa_lm.z > 0.5)\n    {\n        _5844 = 0.0;\n    }\n    else\n    {\n        _5844 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5854 = _5844 < 1.0;\n    bool _5860;\n    if (_5854)\n    {\n        int param = li;\n        _5860 = fa_light_baked(param);\n    }\n    else\n    {\n        _5860 = _5854;\n    }\n    return _5860 ? _5844 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _804 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _817 = (c - (ru * hx)) - p;\n        vec3 _823 = ru * (2.0 * hx);\n        float _829 = max(dot(_823, _823), 9.9999999392252902907785028219223e-09);\n        float _833 = dot(_817, _823);\n        float t = clamp((-_833) / _829, 0.0, 1.0);\n        if (_804)\n        {\n            float _848 = dot(r, _823);\n            float _854 = _829 - (_848 * _848);\n            if (abs(_854) > (9.9999997473787516355514526367188e-06 * _829))\n            {\n                t = clamp(((dot(r, _817) * _848) - _833) / _854, 0.0, 1.0);\n            }\n        }\n        return (p + _817) + (_823 * t);\n    }\n    vec3 q = p;\n    float _886 = dot(r, axis);\n    bool _894;\n    if (_804)\n    {\n        _894 = abs(_886) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _894 = _804;\n    }\n    if (_894)\n    {\n        float _904 = dot(c - p, axis) / _886;\n        if (_904 > 0.0)\n        {\n            q = p + (r * _904);\n        }\n    }\n    vec3 _917 = q - c;\n    vec2 xy = vec2(dot(_917, ru), dot(_917, uu));\n    if (shape > 0.5)\n    {\n        float _932 = length(xy);\n        if (_932 > hx)\n        {\n            xy *= (hx / _932);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _724 = dot(d, right);\n    float _728 = dot(d, up);\n    float _739;\n    if (((_724 * _724) + (_728 * _728)) > 1.0000000133514319600180897396058e-10)\n    {\n        _739 = atan(_728, _724) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _739 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_739 - floor(_739)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _516 = abs(d);\n    float _518 = _516.x;\n    float _520 = _516.y;\n    bool _521 = _518 >= _520;\n    bool _529;\n    if (_521)\n    {\n        _529 = _518 >= _516.z;\n    }\n    else\n    {\n        _529 = _521;\n    }\n    int _530;\n    if (_529)\n    {\n        _530 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _544;\n        if (_520 >= _516.z)\n        {\n            _544 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _544 = (d.z > 0.0) ? 4 : 5;\n        }\n        _530 = _544;\n    }\n    return _530;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _970 = fa_light_base(param);\n    bool _974 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _970;\n    vec4 _978 = fa_light_texel(param_1);\n    int param_2 = _970 + 1;\n    vec4 _983 = fa_light_texel(param_2);\n    float _986 = _983.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _996 = _974 && (_986 > 2.5);\n    fa_light_is_area = _996;\n    bool _998 = _986 < 0.5;\n    vec3 l;\n    if (_998)\n    {\n        l = normalize(_978.xyz);\n        if (_974)\n        {\n            int param_3 = _970 + 6;\n            vec4 _1012 = fa_light_texel(param_3);\n            if (_1012.z > 0.5)\n            {\n                int param_4 = _970 + 4;\n                vec4 _1022 = fa_light_texel(param_4);\n                int param_5 = _970 + 5;\n                vec4 _1027 = fa_light_texel(param_5);\n                vec2 param_6 = _1012.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1022.xyz) * _1022.w, (-dot(world_pos, _1027.xyz)) * _1027.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1057 = _978.xyz;\n        vec3 _1059 = _1057 - world_pos;\n        vec3 to_light = _1059;\n        float _1062 = length(_1059);\n        float reach = _1062;\n        bool front = true;\n        if (_996)\n        {\n            int param_8 = _970 + 7;\n            reach = max(_1062 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _970 + 4;\n            vec4 _1086 = fa_light_texel(param_9);\n            int param_10 = _970 + 5;\n            vec4 _1091 = fa_light_texel(param_10);\n            int param_11 = _970 + 6;\n            vec4 _1096 = fa_light_texel(param_11);\n            float _1097 = _1096.w;\n            int param_12 = _970 + 2;\n            vec3 _1104 = normalize(fa_light_texel(param_12).xyz);\n            bool _1106 = _1097 > 1.5;\n            bool _1114;\n            if (!_1106)\n            {\n                _1114 = dot(_1104, to_light) < 0.0;\n            }\n            else\n            {\n                _1114 = _1106;\n            }\n            front = _1114;\n            vec3 r = vec3(0.0);\n            bool _1120 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1131;\n            if (_1120)\n            {\n                _1131 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1131 = _1120;\n            }\n            vec4 _1132;\n            if (_1131)\n            {\n                _1132 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1132 = fa_mesh_fs_params[0];\n            }\n            vec3 _1145 = _1132.xyz - world_pos;\n            bool _1149 = dot(n, n) > 0.5;\n            bool _1157;\n            if (_1149)\n            {\n                _1157 = dot(_1145, _1145) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1157 = _1149;\n            }\n            if (_1157)\n            {\n                r = reflect(-normalize(_1145), normalize(n));\n            }\n            vec3 param_13 = _1057;\n            vec3 param_14 = _1104;\n            vec3 param_15 = _1086.xyz;\n            vec3 param_16 = _1091.xyz;\n            float param_17 = _1086.w;\n            float param_18 = _1091.w;\n            float param_19 = _1097;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1193 = length(to_light);\n        dist = _1193;\n        l = to_light / vec3(max(_1193, 9.9999997473787516355514526367188e-05));\n        float _1207 = reach / max(_978.w, 0.001000000047497451305389404296875);\n        float _1213 = clamp(1.0 - (_1207 * _1207), 0.0, 1.0);\n        float _1215;\n        if (front)\n        {\n            _1215 = _1213 * _1213;\n        }\n        else\n        {\n            _1215 = 0.0;\n        }\n        atten = _1215;\n        bool _1226 = _986 < 2.5;\n        if ((_986 > 1.5) && _1226)\n        {\n            int param_22 = _970 + 2;\n            vec4 _1234 = fa_light_texel(param_22);\n            float _1244 = _1234.w;\n            int param_23 = _970 + 3;\n            vec4 _1249 = fa_light_texel(param_23);\n            float _1250 = _1249.x;\n            float cos_inner = _1250;\n            if (_1250 > 1.5)\n            {\n                cos_inner = mix(_1244, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1244, cos_inner, dot(-l, normalize(_1234.xyz)));\n        }\n        if (_974 && (_986 < 1.5))\n        {\n            int param_24 = _970 + 6;\n            vec4 _1274 = fa_light_texel(param_24);\n            if (_1274.z > 0.5)\n            {\n                vec3 _1282 = -to_light;\n                int param_25 = _970 + 4;\n                int param_26 = _970 + 5;\n                vec3 _1296 = fa_light_texel(param_25).xyz;\n                vec3 _1300 = fa_light_texel(param_26).xyz;\n                vec3 _1309 = vec3(dot(_1282, _1296), dot(_1282, _1300), dot(_1282, cross(_1296, _1300)));\n                vec3 param_27 = _1309;\n                int _1313 = fa_cube_face(param_27);\n                int param_28 = _1313;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1340 = vec2(dot(_1309, cross(param_29, param_30)), dot(_1309, param_30)) / vec2(max(dot(_1309, param_29), 9.9999997473787516355514526367188e-05));\n                int _1344 = _1313 / 3;\n                vec2 param_31 = _1274.xy + (vec2(float(_1313 - (_1344 * 3)), float(_1344)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1340.x), 0.5 - (0.5 * _1340.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _970 + 7;\n            vec4 _1374 = fa_light_texel(param_33);\n            if (_1374.z > 0.5)\n            {\n                int param_34 = _970 + 2;\n                int param_35 = _970 + 4;\n                int param_36 = _970 + 5;\n                vec2 param_37 = _1374.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_974 && _1226)\n            {\n                int param_42 = _970 + 6;\n                vec4 _1421 = fa_light_texel(param_42);\n                int param_43 = _970 + 7;\n                vec4 _1426 = fa_light_texel(param_43);\n                bool _1429 = _1421.z > 0.5;\n                bool _1436;\n                if (!_1429)\n                {\n                    _1436 = _1426.z > 0.5;\n                }\n                else\n                {\n                    _1436 = _1429;\n                }\n                if (_1436)\n                {\n                    int param_44 = _970 + 2;\n                    vec4 _1443 = fa_light_texel(param_44);\n                    vec3 _1447 = normalize(_1443.xyz);\n                    int param_45 = _970 + 4;\n                    vec4 _1452 = fa_light_texel(param_45);\n                    int param_46 = _970 + 5;\n                    vec4 _1457 = fa_light_texel(param_46);\n                    if (_1429)\n                    {\n                        vec3 _1465 = -to_light;\n                        float _1472 = _1443.w;\n                        float _1488 = 0.5 / max(dot(_1465, _1447) * (sqrt(max(1.0 - (_1472 * _1472), 0.0)) / max(_1472, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1421.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1465, _1452.xyz) * _1488), 0.5 - (dot(_1465, _1457.xyz) * _1488));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1426.z > 0.5)\n                    {\n                        vec2 param_49 = _1426.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1447;\n                        vec3 param_52 = _1452.xyz;\n                        vec3 param_53 = _1457.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _8262 = _983.xyz * atten;\n    if (_974)\n    {\n        _8262 *= fa_light_tint;\n    }\n    int _1557;\n    if (_998)\n    {\n        _1557 = 0;\n    }\n    else\n    {\n        _1557 = ((_986 > 1.5) && (_986 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _8262, atten, 1.0, dist, _1557);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _5930 = n < 0;\n    bool _5937;\n    if (!_5930)\n    {\n        _5937 = n >= fa_light_count();\n    }\n    else\n    {\n        _5937 = _5930;\n    }\n    if (_5937)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5945 = fa_cl_light(param);\n    int param_1 = _5945;\n    float _5949 = fa_baked_keep(param_1);\n    if (_5949 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5945;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _5965 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_5965.direction, _5965.color * _5949, _5965.attenuation * _5949, _5965.shadow, _5965._distance, _5965.type);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4898 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4901 = _4898.w > 0.5;\n    bool _4911;\n    if (_4901)\n    {\n        _4911 = abs(d - _4898.x) <= tol;\n    }\n    else\n    {\n        _4911 = _4901;\n    }\n    if (_4911)\n    {\n        best = min(best, mod(floor(_4898.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3135 = int(face.y + 0.5);\n    int _3146 = 32 >> _3135;\n    int _3149 = 32 >> ((want < _3135) ? _3135 : want);\n    int n = _3149;\n    vec2 _3161 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3173 = ivec2(clamp(floor(_3161 * float(_3149)), vec2(0.0), vec2(float(_3149 - 1))));\n    ivec2 page = _3173;\n    int _3191 = (((((_3146 * _3146) - (_3149 * _3149)) * 4) / 3) + (_3173.y * _3149)) + _3173.x;\n    int param = int(face.x + 0.5) + (_3191 >> 2);\n    vec4 _3201 = fa_light_texel(param);\n    int _3204 = _3191 & 3;\n    float _3208;\n    if (_3204 == 0)\n    {\n        _3208 = _3201.x;\n    }\n    else\n    {\n        float _3216;\n        if (_3204 == 1)\n        {\n            _3216 = _3201.y;\n        }\n        else\n        {\n            float _3224;\n            if (_3204 == 2)\n            {\n                _3224 = _3201.z;\n            }\n            else\n            {\n                _3224 = _3201.w;\n            }\n            _3216 = _3224;\n        }\n        _3208 = _3216;\n    }\n    if (_3208 < 0.5)\n    {\n        return -1;\n    }\n    int _3243 = int(_3208 + 0.5);\n    int _3247 = (_3243 >> 14) & 15;\n    int _3249 = 32 >> _3247;\n    n = _3249;\n    float _3252 = float(_3249);\n    page = ivec2(clamp(floor(_3161 * _3252), vec2(0.0), vec2(float(_3249 - 1))));\n    int _3264 = (_3243 & 16383) - 1;\n    int _3269 = int(fa_shadows[44].w + 0.5);\n    float _3280 = ((2.0 * face.z) * q.z) / (_3252 * 128.0);\n    float _3285;\n    if (biases.y > 0.0)\n    {\n        _3285 = biases.y;\n    }\n    else\n    {\n        _3285 = 1.5 * _3280;\n    }\n    vec3 _3299 = q + (dq * _3285);\n    float _3307 = _3299.z;\n    int _3327 = _3264 / _3269;\n    vec2 _3337 = vec2(float(_3264 - (_3327 * _3269)), float(_3327)) * 136.0;\n    uv = ((_3337 + vec2(4.0)) + clamp(((((_3299.xy / vec2((2.0 * face.z) * max(_3307, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3337 + vec2(0.5)) / fa_shadows[46].xy, (_3337 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3367;\n    if (biases.x > 0.0)\n    {\n        _3367 = biases.x;\n    }\n    else\n    {\n        _3367 = 1.5 * _3280;\n    }\n    z = vec4(_3307 - (_3367 * (1.0 + (0.5 * biases.z))), _3280, (_3280 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3243 >> 18);\n    return _3247;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2353 = fa_shadow_depth(param, param_1);\n    float _2357;\n    if (conv.x < 0.5)\n    {\n        _2357 = _2353;\n    }\n    else\n    {\n        _2357 = (conv.y * conv.z) / (conv.z - (_2353 * (conv.z - conv.y)));\n    }\n    return _2357;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2255;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2255 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2255 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2255, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2403 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2409 = vec2(cos(_2403), sin(_2403));\n    vec2 dir = _2409;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2418;\n        if (k < 0.0)\n        {\n            _2418 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2418 = k;\n        }\n        float _2441 = clamp((_2418 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2459 = sqrt((float(i) + 0.5) * 0.0625) * _2441;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2459));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2473 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2473 < (zr - (_2459 * plane)))\n            {\n                sum += _2473;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2501 = sum / cnt;\n        float _2511;\n        if (k < 0.0)\n        {\n            _2511 = (-k) / max(_2501, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2511 = k;\n        }\n        fa_shadow_want = ((max(zr - _2501, 0.0) * unit) * _2511) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2409;\n    }\n    float lit = 0.0;\n    int _2539 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2539; i_1++)\n    {\n        float _2558 = sqrt((float(i_1) + 0.5) / float(_2539)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2558));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2558 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2539);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3401 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3408;\n    if (!_3401)\n    {\n        _3408 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3408 = _3401;\n    }\n    if (_3408)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3421 = fa_light_texel(param);\n    float _3422 = _3421.x;\n    if (_3422 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3431 = int(_3422 + 0.5);\n    int param_1 = _3431;\n    vec4 _3435 = fa_light_texel(param_1);\n    int param_2 = _3431 + 1;\n    vec4 _3440 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3443 = _3435.y;\n    if (_3443 > 0.0)\n    {\n        float _3460 = 1.0 - smoothstep(0.75 * _3443, _3443, length(world - fa_shadows[27].xyz));\n        fade = _3460;\n        if (_3460 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3468 = _3435.x;\n    bool _3469 = _3468 > 2.5;\n    int face = 0;\n    bool _3473 = _3468 > 3.5;\n    bool _3485;\n    if (!_3473)\n    {\n        bool _3478 = !_3469;\n        bool _3484;\n        if (_3478)\n        {\n            _3484 = _3468 > 1.5;\n        }\n        else\n        {\n            _3484 = _3478;\n        }\n        _3485 = _3484;\n    }\n    else\n    {\n        _3485 = _3473;\n    }\n    if (_3485)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3499 = clamp(dot(n, l), 0.0, 1.0);\n    float _3505 = sqrt(1.0 - (_3499 * _3499));\n    int _3510 = int(_3435.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3469)\n    {\n        int param_4 = _3431 + 2;\n        vec4 _3529 = fa_light_texel(param_4);\n        int param_5 = (_3431 + 3) + face;\n        vec4 _3536 = fa_light_texel(param_5);\n        if (_3536.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3547 = world - lpos;\n        vec3 axis;\n        if (_3473)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3547;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3505;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3431 + 4;\n            vec3 _3577 = fa_light_texel(param_12).xyz;\n            int param_13 = _3431 + 5;\n            vec3 _3583 = fa_light_texel(param_13).xyz;\n            int param_14 = _3431 + 6;\n            vec3 _3589 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3547, _3577), dot(_3547, _3583), dot(_3547, _3589));\n            vec3 _3609 = vec3(dot(n, _3577), dot(n, _3583), dot(n, _3589));\n            axis = _3609;\n            dq = _3609 * _3505;\n        }\n        planes = _3529.xy;\n        bool _3619 = q.z < _3529.x;\n        bool _3628;\n        if (!_3619)\n        {\n            _3628 = q.z > planes.y;\n        }\n        else\n        {\n            _3628 = _3619;\n        }\n        bool _3641;\n        if (!_3628)\n        {\n            _3641 = abs(q.x) > (_3529.w * q.z);\n        }\n        else\n        {\n            _3641 = _3628;\n        }\n        bool _3654;\n        if (!_3641)\n        {\n            _3654 = abs(q.y) > (_3529.w * q.z);\n        }\n        else\n        {\n            _3654 = _3641;\n        }\n        if (_3654)\n        {\n            return 1.0;\n        }\n        float _3661 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3440.xy, min(sqrt(1.0 - (_3661 * _3661)) / max(abs(dot(n, _3547)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3536.xy, _3529.w, 0.0);\n        int _3734 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3529.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3440.z)), int(_3536.z + 0.5), 5);\n        own = _3734;\n        bool _3739 = (_3510 == 2) && (_3734 < 5);\n        wide = _3739;\n        tries = _3739 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3748 = (_3431 + 2) + (face * 6);\n        int param_15 = _3748;\n        int param_16 = _3748 + 1;\n        int param_17 = _3748 + 3;\n        vec4 _3762 = fa_light_texel(param_17);\n        int param_18 = _3748 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3748 + 5;\n        vec4 _3771 = fa_light_texel(param_19);\n        float _3783 = _3771.x * max(dot(_3762, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3800 = clamp(dot(n, _3762.xyz), -1.0, 1.0);\n        float _3819 = min(sqrt(1.0 - (_3800 * _3800)) / max(abs(dot(n, world - lpos)) / max(dot(_3762, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3822 = _3440.y;\n        float _3824;\n        if (_3822 > 0.0)\n        {\n            _3824 = _3822;\n        }\n        else\n        {\n            _3824 = 1.5 * _3783;\n        }\n        vec4 _3844 = vec4(world + (n * (_3824 * _3505)), 1.0);\n        float _3848 = dot(_3762, _3844);\n        if (_3848 < _3771.y)\n        {\n            return 1.0;\n        }\n        vec2 _3865 = vec2(dot(fa_light_texel(param_15), _3844), dot(fa_light_texel(param_16), _3844)) / vec2(_3848);\n        uv = _3865;\n        bool _3870 = _3865.x < rect.x;\n        bool _3879;\n        if (!_3870)\n        {\n            _3879 = uv.x > rect.z;\n        }\n        else\n        {\n            _3879 = _3870;\n        }\n        bool _3888;\n        if (!_3879)\n        {\n            _3888 = uv.y < rect.y;\n        }\n        else\n        {\n            _3888 = _3879;\n        }\n        bool _3897;\n        if (!_3888)\n        {\n            _3897 = uv.y > rect.w;\n        }\n        else\n        {\n            _3897 = _3888;\n        }\n        if (_3897)\n        {\n            return 1.0;\n        }\n        float _3903 = _3440.x;\n        float _3905;\n        if (_3903 > 0.0)\n        {\n            _3905 = _3903;\n        }\n        else\n        {\n            _3905 = 1.5 * _3783;\n        }\n        z = vec4(_3848 - (_3905 * (1.0 + (0.5 * _3819))), _3783, (_3783 * min(_3819, 3.0)) * 0.5, 0.0);\n        planes = _3771.yz;\n    }\n    float s = -1.0;\n    int _3945;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3469)\n        {\n            if (wide)\n            {\n                _3945 = min((own + 2), 5);\n            }\n            else\n            {\n                _3945 = own;\n            }\n            int param_20 = _3945;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _3966 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3966;\n            if (_3966 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3510;\n        float param_37 = _3435.w;\n        float _4005 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n        if (wide)\n        {\n            wide = false;\n            bool _4010 = _4005 < 1.0;\n            bool _4021;\n            if (_4010)\n            {\n                _4021 = (fa_shadow_want * exp2(float(got - own))) > 3.5;\n            }\n            else\n            {\n                _4021 = _4010;\n            }\n            if (!_4021)\n            {\n                continue;\n            }\n        }\n        s = _4005;\n        if (_3469)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4036;\n    if (s < 0.0)\n    {\n        _4036 = 1.0;\n    }\n    else\n    {\n        _4036 = mix(1.0, s, fade);\n    }\n    return _4036;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4931 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4937;\n    if (_4931)\n    {\n        _4937 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4937 = _4931;\n    }\n    bool _4943;\n    if (_4937)\n    {\n        _4943 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4943 = _4937;\n    }\n    if (_4943)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4955 = fa_light_texel(param);\n        float _4956 = _4955.z;\n        if (_4956 > 0.5)\n        {\n            traced = true;\n            float _4969 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4975 = ((0.00200000009499490261077880859375 * _4969) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _4981 = vec4(world, 1.0);\n            float _4986 = dot(fa_mesh_fs_params[28], _4981);\n            if (_4986 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5003 = vec2(dot(fa_mesh_fs_params[26], _4981), dot(fa_mesh_fs_params[27], _4981)) / vec2(_4986);\n                float _5008 = (_5003.x * 0.5) + 0.5;\n                float _5012;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5012 = (_5003.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5012 = 0.5 - (_5003.y * 0.5);\n                }\n                bool _5028 = _5008 >= 0.0;\n                bool _5034;\n                if (_5028)\n                {\n                    _5034 = _5008 < 1.0;\n                }\n                else\n                {\n                    _5034 = _5028;\n                }\n                bool _5040;\n                if (_5034)\n                {\n                    _5040 = _5012 >= 0.0;\n                }\n                else\n                {\n                    _5040 = _5034;\n                }\n                bool _5046;\n                if (_5040)\n                {\n                    _5046 = _5012 < 1.0;\n                }\n                else\n                {\n                    _5046 = _5040;\n                }\n                if (_5046)\n                {\n                    ivec2 _5053 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5064 = clamp(ivec2(vec2(_5008, _5012) * fa_mesh_fs_params[24].zw), ivec2(0), _5053 - ivec2(1));\n                    float _5068;\n                    if (_4956 < 1.5)\n                    {\n                        _5068 = 1.0;\n                    }\n                    else\n                    {\n                        _5068 = (_4956 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5083 = texelFetch(fa_screen_tex_fa_shadow_smp, _5064, 0);\n                    bool _5086 = _5083.w > 0.5;\n                    bool _5096;\n                    if (_5086)\n                    {\n                        _5096 = abs(_4969 - _5083.x) <= _4975;\n                    }\n                    else\n                    {\n                        _5096 = _5086;\n                    }\n                    if (_5096)\n                    {\n                        best = mod(floor(_5083.z / _5068), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5064 + ivec2(-1);\n                        ivec2 param_2 = _5053;\n                        float param_3 = _4969;\n                        float param_4 = _4975;\n                        float param_5 = _5068;\n                        float param_6 = best;\n                        float _5121 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5121;\n                        ivec2 param_7 = _5064 + ivec2(0, -1);\n                        ivec2 param_8 = _5053;\n                        float param_9 = _4969;\n                        float param_10 = _4975;\n                        float param_11 = _5068;\n                        float param_12 = _5121;\n                        float _5136 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5136;\n                        ivec2 param_13 = _5064 + ivec2(1, -1);\n                        ivec2 param_14 = _5053;\n                        float param_15 = _4969;\n                        float param_16 = _4975;\n                        float param_17 = _5068;\n                        float param_18 = _5136;\n                        float _5151 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5151;\n                        ivec2 param_19 = _5064 + ivec2(-1, 0);\n                        ivec2 param_20 = _5053;\n                        float param_21 = _4969;\n                        float param_22 = _4975;\n                        float param_23 = _5068;\n                        float param_24 = _5151;\n                        float _5166 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5166;\n                        ivec2 param_25 = _5064 + ivec2(1, 0);\n                        ivec2 param_26 = _5053;\n                        float param_27 = _4969;\n                        float param_28 = _4975;\n                        float param_29 = _5068;\n                        float param_30 = _5166;\n                        float _5181 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5181;\n                        ivec2 param_31 = _5064 + ivec2(-1, 1);\n                        ivec2 param_32 = _5053;\n                        float param_33 = _4969;\n                        float param_34 = _4975;\n                        float param_35 = _5068;\n                        float param_36 = _5181;\n                        float _5196 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5196;\n                        ivec2 param_37 = _5064 + ivec2(0, 1);\n                        ivec2 param_38 = _5053;\n                        float param_39 = _4969;\n                        float param_40 = _4975;\n                        float param_41 = _5068;\n                        float param_42 = _5196;\n                        float _5211 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5211;\n                        ivec2 param_43 = _5064 + ivec2(1);\n                        ivec2 param_44 = _5053;\n                        float param_45 = _4969;\n                        float param_46 = _4975;\n                        float param_47 = _5068;\n                        float param_48 = _5211;\n                        float _5226 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5226;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5229 = !traced;\n    bool _5236;\n    if (!_5229)\n    {\n        _5236 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5236 = _5229;\n    }\n    if (_5236)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5249 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5249;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2294;\n    if (i == 0)\n    {\n        _2294 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2312;\n        if (i == 1)\n        {\n            _2312 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2320;\n            if (i == 2)\n            {\n                _2320 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2320 = fa_shadows[24].w;\n            }\n            _2312 = _2320;\n        }\n        _2294 = _2312;\n    }\n    return _2294;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2604 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2609 = clamp(dot(n, l), 0.0, 1.0);\n    float _2615 = sqrt(1.0 - (_2609 * _2609));\n    float _2623 = min(_2615 / max(_2609, 0.20000000298023223876953125), 4.0);\n    float _2628;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2628 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2628 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2653 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2628 * _2615)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2653.xy;\n    z = vec4(0.0);\n    float _2661 = _2653.x;\n    bool _2664 = _2661 < rect.x;\n    bool _2673;\n    if (!_2664)\n    {\n        _2673 = _2661 > rect.z;\n    }\n    else\n    {\n        _2673 = _2664;\n    }\n    bool _2682;\n    if (!_2673)\n    {\n        _2682 = _2653.y < rect.y;\n    }\n    else\n    {\n        _2682 = _2673;\n    }\n    bool _2691;\n    if (!_2682)\n    {\n        _2691 = _2653.y > rect.w;\n    }\n    else\n    {\n        _2691 = _2682;\n    }\n    bool _2698;\n    if (!_2691)\n    {\n        _2698 = _2653.z > 1.0;\n    }\n    else\n    {\n        _2698 = _2691;\n    }\n    if (_2698)\n    {\n        return false;\n    }\n    float _2707;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2707 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2707 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2653.z - ((_2707 * (1.0 + (0.5 * _2623))) / _2604), fa_shadows[ci * 1 + 20].x, _2604, ((fa_shadows[ci * 1 + 20].x * min(_2623, 3.0)) * 0.5) / _2604);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2757 = fa_vsm_texel(param);\n    int _2760 = entry & 3;\n    float _2763;\n    if (_2760 == 0)\n    {\n        _2763 = _2757.x;\n    }\n    else\n    {\n        float _2771;\n        if (_2760 == 1)\n        {\n            _2771 = _2757.y;\n        }\n        else\n        {\n            float _2779;\n            if (_2760 == 2)\n            {\n                _2779 = _2757.z;\n            }\n            else\n            {\n                _2779 = _2757.w;\n            }\n            _2771 = _2779;\n        }\n        _2763 = _2771;\n    }\n    return _2763;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2806 = 0.125 * exp2(float(level));\n    float _2812 = exp2(float(got - level));\n    float _2835 = _2806 * _2812;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2806)) + vec2(0.5))) / vec2(_2812)) * _2835), _2835, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2854 = 0.125 * exp2(float(level));\n    vec2 _2863 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2854));\n    float _2865 = _2863.x;\n    bool _2866 = _2865 < 0.0;\n    bool _2873;\n    if (!_2866)\n    {\n        _2873 = _2863.y < 0.0;\n    }\n    else\n    {\n        _2873 = _2866;\n    }\n    bool _2880;\n    if (!_2873)\n    {\n        _2880 = _2865 >= 64.0;\n    }\n    else\n    {\n        _2880 = _2873;\n    }\n    bool _2887;\n    if (!_2880)\n    {\n        _2887 = _2863.y >= 64.0;\n    }\n    else\n    {\n        _2887 = _2880;\n    }\n    if (_2887)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2903 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2863)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2903.y * 64) + _2903.x;\n    float _2915 = fa_vsm_entry(param, param_1);\n    if (_2915 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2927 = (int(_2915 + 0.5) >> 14) & 15;\n    if (_2927 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2927;\n        vec2 param_4 = _2863;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2915);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2863 * _2854), _2854, _2915);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _2964 = int(found.w + 0.5);\n    int _2972 = (_2964 & 16383) - 1;\n    int _2978 = int(fa_shadows[44].w + 0.5);\n    float _2982 = found.z * 0.0078125;\n    float _2987;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2987 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2987 = found.z * 0.01171875;\n    }\n    float _3000 = _2987 * b.z;\n    int _3026 = _2972 / _2978;\n    vec2 _3037 = vec2(float(_2972 - (_3026 * _2978)), float(_3026)) * 136.0;\n    uv = ((_3037 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3000)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3037 + vec2(0.5)) / fa_shadows[46].xy, (_3037 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3071 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3076;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3076 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3076 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3000)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3076 * (1.0 + (0.5 * b.w))) / _3071), _2982, _3071, ((_2982 * min(b.w, 3.0)) * 0.5) / _3071);\n    fa_vsm_fresh = float(_2964 >> 18);\n    return (_2964 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4056 = int(fa_shadows[25].x + 0.5);\n    if (_4056 < 1)\n    {\n        return 1.0;\n    }\n    bool _4065 = fa_shadows[29].y > 0.5;\n    float _4075 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4078;\n    if (_4065)\n    {\n        _4078 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4056 - 1;\n        _4078 = fa_shadow_split_at(param);\n    }\n    if (_4075 > _4078)\n    {\n        return 1.0;\n    }\n    int _4100 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4065)\n    {\n        int _4117 = int(fa_shadows[45].w + 0.5);\n        float _4132 = log2(max(((fa_shadows[45].x * _4075) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4137 = clamp(int(floor(_4132)), 0, _4117);\n        own = _4137;\n        if (((fa_shadows[25].y > 0.0) && (_4132 > 0.0)) && (_4137 < _4117))\n        {\n            t = clamp((fract(_4132) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4162 = (_4100 == 2) && (own < _4117);\n        wide = _4162;\n        int _4164;\n        if (_4162)\n        {\n            _4164 = min((own + 2), _4117);\n        }\n        else\n        {\n            _4164 = own;\n        }\n        m = _4164;\n        end = _4117 + 1;\n        tries = _4117 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4180 = _4056 > 1;\n        bool _4187;\n        if (_4180)\n        {\n            _4187 = _4075 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4187 = _4180;\n        }\n        if (_4187)\n        {\n            m = 1;\n        }\n        bool _4191 = _4056 > 2;\n        bool _4198;\n        if (_4191)\n        {\n            _4198 = _4075 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4198 = _4191;\n        }\n        if (_4198)\n        {\n            m = 2;\n        }\n        bool _4202 = _4056 > 3;\n        bool _4209;\n        if (_4202)\n        {\n            _4209 = _4075 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4209 = _4202;\n        }\n        if (_4209)\n        {\n            m = 3;\n        }\n        int _4213 = min(_4056, 4);\n        end = _4213;\n        tries = _4213;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4065)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4249 = clamp(dot(n, l), 0.0, 1.0);\n        float _4255 = sqrt(1.0 - (_4249 * _4249));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4255, min(_4255 / max(_4249, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    int _4417;\n    float _4445;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4065)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4302 = fa_vsm_page_at(param_1, param_2);\n            float _4304 = _4302.w;\n            bool _4305 = _4304 >= 0.0;\n            has = _4305;\n            none = (_4304 > (-1.5)) && (!_4305);\n            if (_4305)\n            {\n                vec4 param_3 = _4302;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4325 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4325;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4341 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4341;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4100;\n            float param_25 = fa_shadows[25].w;\n            float _4375 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _4375;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _4384 = (v >= 0.0) && (v < 1.0);\n            bool _4395;\n            if (_4384)\n            {\n                _4395 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _4395 = _4384;\n            }\n            if (!_4395)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4417 = end;\n            }\n            else\n            {\n                _4417 = m + 1;\n            }\n            m = _4417;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4065)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _4445 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _4445 = fa_shadows[28].w;\n                }\n                int param_27 = m;\n                float _4464 = fa_shadows[25].y * max(fa_shadow_split_at(param_27) - _4445, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = clamp((_4075 - (fa_shadow_split_at(param_28) - _4464)) / _4464, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4065)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4065)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4513 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4075 - (fa_shadows[24].x - _4513)) / _4513, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4534;\n        if ((found + 1) < _4056)\n        {\n            _4534 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4534 = 1.0;\n        }\n        s = mix(s, _4534, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4705 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4711;\n    if (_4705)\n    {\n        _4711 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4711 = _4705;\n    }\n    if (_4711)\n    {\n        float _4725 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4733 = vec4(fa_world_pos, 1.0);\n        float _4739 = dot(fa_mesh_fs_params[28], _4733);\n        if (_4739 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4758 = vec2(dot(fa_mesh_fs_params[26], _4733), dot(fa_mesh_fs_params[27], _4733)) / vec2(_4739);\n            float _4763 = (_4758.x * 0.5) + 0.5;\n            float _4767;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4767 = (_4758.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4767 = 0.5 - (_4758.y * 0.5);\n            }\n            bool _4783 = _4763 >= 0.0;\n            bool _4789;\n            if (_4783)\n            {\n                _4789 = _4763 < 1.0;\n            }\n            else\n            {\n                _4789 = _4783;\n            }\n            bool _4795;\n            if (_4789)\n            {\n                _4795 = _4767 >= 0.0;\n            }\n            else\n            {\n                _4795 = _4789;\n            }\n            bool _4801;\n            if (_4795)\n            {\n                _4801 = _4767 < 1.0;\n            }\n            else\n            {\n                _4801 = _4795;\n            }\n            if (_4801)\n            {\n                vec4 _4826 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4763, _4767) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4829 = _4826.w > 0.5;\n                bool _4845;\n                if (_4829)\n                {\n                    _4845 = abs(_4725 - _4826.x) <= (((0.00200000009499490261077880859375 * _4725) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4845 = _4829;\n                }\n                if (_4845)\n                {\n                    rt_hit = true;\n                    rt_vis = _4826.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4852 = !rt_hit;\n    bool _4859;\n    if (!_4852)\n    {\n        _4859 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4859 = _4852;\n    }\n    if (_4859)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4868 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4868;\n    }\n    if (rt_hit)\n    {\n        float _4875;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4875 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4875 = rt_vis;\n        }\n        return _4875;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5570 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5577;\n    if (!_5570)\n    {\n        _5577 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5577 = _5570;\n    }\n    if (_5577)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5590 = fa_light_texel(param);\n    float _5591 = _5590.y;\n    float len = _5591;\n    if (_5591 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5601 = fa_mesh_fs_params[65].x > 0.0;\n    bool _5609;\n    if (_5601)\n    {\n        _5609 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _5609 = _5601;\n    }\n    vec4 _5610;\n    if (_5609)\n    {\n        _5610 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _5610 = fa_mesh_fs_params[0];\n    }\n    float _5621 = length(world - _5610.xyz);\n    float _5630 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5621);\n    if (_5630 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5636 = len;\n    float _5639 = min(_5636, 0.89999997615814208984375 * dist);\n    len = _5639;\n    float _5645 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5621);\n    float _5650 = _5645 + (0.5 * _5639);\n    vec3 _5656 = world + (gn * _5645);\n    float _5658 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5719;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5673 = (float(k) + _5658) * 0.083333335816860198974609375;\n        vec3 _5681 = _5656 + (l * (_5673 * len));\n        vec4 _5687 = vec4(_5681, 1.0);\n        float _5692 = dot(fa_mesh_fs_params[28], _5687);\n        if (_5692 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5710 = vec2(dot(fa_mesh_fs_params[26], _5687), dot(fa_mesh_fs_params[27], _5687)) / vec2(_5692);\n        float _5714 = _5710.x * 0.5;\n        float _5715 = _5714 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5719 = (_5710.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5719 = 0.5 - (_5710.y * 0.5);\n        }\n        bool _5735 = _5715 < 0.0;\n        bool _5742;\n        if (!_5735)\n        {\n            _5742 = _5715 >= 1.0;\n        }\n        else\n        {\n            _5742 = _5735;\n        }\n        bool _5749;\n        if (!_5742)\n        {\n            _5749 = _5719 < 0.0;\n        }\n        else\n        {\n            _5749 = _5742;\n        }\n        bool _5756;\n        if (!_5749)\n        {\n            _5756 = _5719 >= 1.0;\n        }\n        else\n        {\n            _5756 = _5749;\n        }\n        if (_5756)\n        {\n            break;\n        }\n        vec4 _5780 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5715, _5719) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5780.w < 0.5)\n        {\n            continue;\n        }\n        float _5798 = (dot(fa_mesh_fs_params[29].xyz, _5681) + fa_mesh_fs_params[29].w) - _5780.x;\n        if ((_5798 > _5645) && (_5798 < _5650))\n        {\n            occ = max(occ, (1.0 - (_5673 * _5673)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5715, 0.5 - _5714), min(_5719, 1.0 - _5719))));\n        }\n    }\n    return 1.0 - (occ * _5630);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _5980 = n < 0;\n    bool _5987;\n    if (!_5980)\n    {\n        _5987 = n >= fa_light_count();\n    }\n    else\n    {\n        _5987 = _5980;\n    }\n    if (_5987)\n    {\n        return 1.0;\n    }\n    int param = n;\n    int _5994 = fa_cl_light(param);\n    float dist = 1000000000.0;\n    float sh = 1.0;\n    vec3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        vec3 _6009 = normalize(fa_light_texel(param_1).xyz);\n        l = _6009;\n        vec3 param_2 = i.world_normal;\n        vec3 param_3 = _6009;\n        float _6015 = fa_shadow_factor(param_2, param_3);\n        sh = _6015;\n    }\n    else\n    {\n        if (_5994 < fa_cl_ndir)\n        {\n            int param_4 = _5994;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _5994;\n            int param_7 = fa_light_base(param_6);\n            vec3 _6036 = fa_light_texel(param_7).xyz;\n            vec3 _6041 = _6036 - i.world_pos;\n            float _6043 = length(_6041);\n            dist = _6043;\n            vec3 _6048 = _6041 / vec3(max(_6043, 9.9999997473787516355514526367188e-05));\n            l = _6048;\n            int param_8 = _5994;\n            vec3 param_9 = _6036;\n            vec3 param_10 = i.world_pos;\n            vec3 param_11 = i.world_normal;\n            vec3 param_12 = _6048;\n            float _6061 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n            sh = _6061;\n        }\n    }\n    if (fa_mesh_fs_params[24].x > 0.5)\n    {\n        int param_13 = _5994;\n        vec3 param_14 = i.world_pos;\n        vec3 param_15 = i.world_normal;\n        vec3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5355 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5355;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5420 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5425 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5420 > 0.0005000000237487256526947021484375)\n    {\n        if (_5425)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5420;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5420;\n        }\n    }\n    bool _5476 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5476)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5507 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5507)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5425 || _5476) || _5507)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    vec3 _6154 = normalize(s.normal);\n    vec3 param = fa_material[8].xyz;\n    vec3 _6168 = toonShade;\n    vec3 _6175 = (fa_param_color(param) * _6168) * mix(vec3(1.0), s.albedo, vec3(fa_material[9].x));\n    float _6180 = clamp(fa_material[11].x, 0.0, 0.999000012874603271484375);\n    vec3 lit = vec3(0.0);\n    vec3 direct = vec3(0.0);\n    int _6184 = fa_light_count();\n    vec3 _6236;\n    for (int k = 0; k < _6184; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6199 = fa_light_unshadowed(param_1, param_2);\n        float _6215 = clamp((((dot(_6154, _6199.direction) + fa_material[10].x) + 1.0) - _6180) / (2.0 - (2.0 * _6180)), 0.0, 1.0);\n        float band = _6215;\n        if (_6215 > 0.0)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6224 = fa_light_shadow(param_3, param_4);\n            band *= _6224;\n        }\n        direct += (_6199.color * band);\n        if (_6199.type == 0)\n        {\n            _6236 = mix(_6175, s.albedo, vec3(band));\n        }\n        else\n        {\n            _6236 = s.albedo * band;\n        }\n        lit += (_6236 * _6199.color);\n    }\n    vec3 param_5 = _6154;\n    vec3 param_6 = vec3(0.0, 1.0, 0.0);\n    vec3 param_7 = vec3(0.0, -1.0, 0.0);\n    vec3 _6276 = mix(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5, vec3(fa_material[0].x)) * s.occlusion;\n    vec3 param_8 = fa_material[1].xyz;\n    vec3 param_9 = fa_material[4].xyz;\n    return (lit + (_6276 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0 - dot(_6154, i.view_dir)) + fa_material[5].x, 0.0, 1.0), max(fa_material[7].x, 0.001000000047497451305389404296875)))) * (toonRim * mix(vec3(1.0), direct + _6276, vec3(fa_material[6].x))));\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4578 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4581;\n            if (_4578 == 0)\n            {\n                _4581 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4589;\n                if (_4578 == 1)\n                {\n                    _4589 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4597;\n                    if (_4578 == 2)\n                    {\n                        _4597 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4605;\n                        if (_4578 == 3)\n                        {\n                            _4605 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4614 = bvec3(_4578 == 4);\n                            _4605 = vec3(_4614.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4614.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4614.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4597 = _4605;\n                    }\n                    _4589 = _4597;\n                }\n                _4581 = _4589;\n            }\n            paint = mix(_4581, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4636 = int(fa_shadows[25].x + 0.5);\n    float _4646 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4649 = _4636 > 0;\n    bool _4658;\n    if (_4649)\n    {\n        int param = _4636 - 1;\n        _4658 = _4646 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4658 = _4649;\n    }\n    if (_4658)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4662 = _4636 > 1;\n        bool _4669;\n        if (_4662)\n        {\n            _4669 = _4646 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4669 = _4662;\n        }\n        if (_4669)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4673 = _4636 > 2;\n        bool _4680;\n        if (_4673)\n        {\n            _4680 = _4646 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4680 = _4673;\n        }\n        if (_4680)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4684 = _4636 > 3;\n        bool _4691;\n        if (_4684)\n        {\n            _4691 = _4646 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4691 = _4684;\n        }\n        if (_4691)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6395 = ivec2(frag) & ivec2(3);\n    int _6398 = _6395.x;\n    int _6401 = _6395.y;\n    int _6402 = _6401 & 1;\n    int _6415 = _6401 >> 1;\n    return (float((4 * ((2 * ((_6398 & 1) ^ _6402)) + _6402)) + ((2 * ((_6398 >> 1) ^ _6415)) + _6415)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6437 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6437)\n    {\n        vec3 param = c;\n        vec3 _6442 = fa_linear_to_srgb(param);\n        c = _6442;\n    }\n    float _6447 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6452;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _6462;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _6462 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _6462 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6462, 0.0);\n        _6452 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6452 = 0.5;\n    }\n    c = floor((c * _6447) + vec3(_6452)) / vec3(_6447);\n    if (_6437)\n    {\n        vec3 param_2 = c;\n        vec3 _6492 = fa_srgb_to_linear(param_2);\n        c = _6492;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _8045 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _8045 = -_8045;\n    }\n    vec2 param = fa_uv;\n    vec2 _7533 = fa_retro_uv(param);\n    vec4 _8048 = fa_vertex_color;\n    bool _7541 = fa_vertex_color.w < (-0.5);\n    if (_7541)\n    {\n        _8048 = vec4(1.0);\n    }\n    bool _7549 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7557;\n    if (_7549)\n    {\n        _7557 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7557 = _7549;\n    }\n    vec4 _7558;\n    if (_7557)\n    {\n        _7558 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7558 = fa_mesh_fs_params[0];\n    }\n    vec3 _7570 = normalize(_7558.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _8045, fa_world_tangent, _7533, _8048, _7570, gl_FrontFacing);\n    Surface _7578 = fa_standard_surface(param_2);\n    vec3 _8076 = _7578.albedo;\n    float _8077 = _7578.alpha;\n    vec3 _8078 = _7578.normal;\n    float _8079 = _7578.metallic;\n    float _8080 = _7578.roughness;\n    float _8081 = _7578.occlusion;\n    vec3 _8082 = _7578.emission;\n    float _8083 = _7578.clearcoat;\n    float _8084 = _7578.clearcoat_roughness;\n    vec3 _8085 = _7578.sheen_color;\n    float _8086 = _7578.sheen_roughness;\n    float _8087 = _7578.anisotropy;\n    float _8088 = _7578.anisotropy_rotation;\n    float _8089 = _7578.specular;\n    float _8090 = _7578.ior;\n    vec3 _8091 = _7578.specular_color;\n    float _8092 = _7578.transmission;\n    float _8093 = _7578.thickness;\n    vec3 _8094 = _7578.attenuation_color;\n    float _8095 = _7578.attenuation_distance;\n    float _8096 = _7578.hair;\n    float _8097 = _7578.hair_shift;\n    float _8098 = _7578.hair_secondary_shift;\n    vec3 _8099 = _7578.hair_secondary_color;\n    float _8100 = _7578.hair_wrap;\n    vec2 _8101 = _7578.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _8045, fa_world_tangent, _7533, _8048, _7570, gl_FrontFacing);\n    Surface param_4 = _7578;\n    surface(param_3, param_4);\n    _8076 = param_4.albedo;\n    _8077 = param_4.alpha;\n    _8078 = param_4.normal;\n    _8079 = param_4.metallic;\n    _8080 = param_4.roughness;\n    _8081 = param_4.occlusion;\n    _8082 = param_4.emission;\n    _8083 = param_4.clearcoat;\n    _8084 = param_4.clearcoat_roughness;\n    _8085 = param_4.sheen_color;\n    _8086 = param_4.sheen_roughness;\n    _8087 = param_4.anisotropy;\n    _8088 = param_4.anisotropy_rotation;\n    _8089 = param_4.specular;\n    _8090 = param_4.ior;\n    _8091 = param_4.specular_color;\n    _8092 = param_4.transmission;\n    _8093 = param_4.thickness;\n    _8094 = param_4.attenuation_color;\n    _8095 = param_4.attenuation_distance;\n    _8096 = param_4.hair;\n    _8097 = param_4.hair_shift;\n    _8098 = param_4.hair_secondary_shift;\n    _8099 = param_4.hair_secondary_color;\n    _8100 = param_4.hair_wrap;\n    _8101 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _8045;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _8076 = param_7;\n    _8078 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_8076, _8077, _8078, _8079, _8080, _8081, _8082, _8083, _8084, _8085, _8086, _8087, _8088, _8089, _8090, _8091, _8092, _8093, _8094, _8095, _8096, _8097, _8098, _8099, _8100, _8101);\n        vec3 param_10 = _8045;\n        fa_apply_weather(param_9, param_10);\n        _8076 = param_9.albedo;\n        _8077 = param_9.alpha;\n        _8078 = param_9.normal;\n        _8079 = param_9.metallic;\n        _8080 = param_9.roughness;\n        _8081 = param_9.occlusion;\n        _8082 = param_9.emission;\n        _8083 = param_9.clearcoat;\n        _8084 = param_9.clearcoat_roughness;\n        _8085 = param_9.sheen_color;\n        _8086 = param_9.sheen_roughness;\n        _8087 = param_9.anisotropy;\n        _8088 = param_9.anisotropy_rotation;\n        _8089 = param_9.specular;\n        _8090 = param_9.ior;\n        _8091 = param_9.specular_color;\n        _8092 = param_9.transmission;\n        _8093 = param_9.thickness;\n        _8094 = param_9.attenuation_color;\n        _8095 = param_9.attenuation_distance;\n        _8096 = param_9.hair;\n        _8097 = param_9.hair_shift;\n        _8098 = param_9.hair_secondary_shift;\n        _8099 = param_9.hair_secondary_color;\n        _8100 = param_9.hair_wrap;\n        _8101 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (_7541)\n    {\n        vec3 _7622;\n        if (fa_mesh_fs_params[54].z > 0.5)\n        {\n            vec3 param_11 = fa_vertex_color.xyz;\n            vec3 _7628 = fa_srgb_to_linear(param_11);\n            _7622 = _7628;\n        }\n        else\n        {\n            _7622 = fa_vertex_color.xyz;\n        }\n        result = _7622;\n    }\n    else\n    {\n        if (fa_mesh_fs_params[3].w > 0.5)\n        {\n            result = _8076;\n        }\n        else\n        {\n            vec3 _7647 = _8078;\n            vec3 _7648 = normalize(_7647);\n            _8078 = _7648;\n            SurfaceInput param_12 = SurfaceInput(fa_world_pos, _8045, fa_world_tangent, _7533, _8048, _7570, gl_FrontFacing);\n            Surface param_13 = Surface(_8076, _8077, _7648, _8079, _8080, _8081, _8082, _8083, _8084, _8085, _8086, _8087, _8088, _8089, _8090, _8091, _8092, _8093, _8094, _8095, _8096, _8097, _8098, _8099, _8100, _8101);\n            vec3 _7659 = lighting(param_12, param_13);\n            result = _7659;\n        }\n    }\n    if (!_7541)\n    {\n        result += _8082;\n    }\n    vec3 param_14 = result;\n    vec3 param_15 = fa_world_pos;\n    result = fa_shadow_debug(param_14, param_15);\n    bool _7677 = fa_mesh_fs_params[7].w > 0.0;\n    bool _7684;\n    if (!_7677)\n    {\n        _7684 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _7684 = _7677;\n    }\n    if (_7684)\n    {\n        bool _7700;\n        if (_7549)\n        {\n            _7700 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _7700 = _7549;\n        }\n        vec4 _7701;\n        if (_7700)\n        {\n            _7701 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _7701 = fa_mesh_fs_params[0];\n        }\n        vec3 _7711 = fa_world_pos - _7701.xyz;\n        float _7717 = dot(_7711, fa_mesh_fs_params[9].xyz);\n        bool _7721 = fa_mesh_fs_params[9].w > 0.5;\n        float _7722;\n        if (_7721)\n        {\n            _7722 = _7717;\n        }\n        else\n        {\n            _7722 = length(_7711);\n        }\n        float _7734 = _7722 - fa_mesh_fs_params[8].x;\n        if (_7734 > 0.0)\n        {\n            float _7743 = fa_mesh_fs_params[7].w * _7734;\n            float tau = _7743 * _7743;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _7759;\n                if (_7721)\n                {\n                    _7759 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _7717);\n                }\n                else\n                {\n                    bool _7779;\n                    if (_7549)\n                    {\n                        _7779 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _7779 = _7549;\n                    }\n                    vec4 _7780;\n                    if (_7779)\n                    {\n                        _7780 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _7780 = fa_mesh_fs_params[0];\n                    }\n                    _7759 = _7780.y;\n                }\n                float _7799 = mix(_7759, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _7722, 0.0, 1.0));\n                float _7803 = fa_world_pos.y - _7799;\n                float _7808 = _7799 - fa_mesh_fs_params[8].z;\n                float _7813 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _7816 = _7808 <= 0.0;\n                bool _7817 = !_7816;\n                bool _7823;\n                if (_7817)\n                {\n                    _7823 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7823 = _7816;\n                }\n                float _7824;\n                if (_7823)\n                {\n                    _7824 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _7824 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _7808, 80.0));\n                }\n                bool _7851;\n                if (_7817)\n                {\n                    _7851 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7851 = _7816;\n                }\n                float _7852;\n                if (_7851)\n                {\n                    _7852 = fa_mesh_fs_params[8].y * _7808;\n                }\n                else\n                {\n                    _7852 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7808, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _7877 = _7813 <= 0.0;\n                bool _7884;\n                if (!_7877)\n                {\n                    _7884 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7884 = _7877;\n                }\n                float _7885;\n                if (_7884)\n                {\n                    _7885 = fa_mesh_fs_params[8].y * _7813;\n                }\n                else\n                {\n                    _7885 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7813, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _7912;\n                if (abs(_7803) < 0.001000000047497451305389404296875)\n                {\n                    _7912 = _7824;\n                }\n                else\n                {\n                    _7912 = (_7885 - _7852) / _7803;\n                }\n                tau += (_7734 * max(_7912, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_7722 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_16 = result;\n        vec3 _7982 = fa_retro_depth(param_16);\n        result = _7982;\n    }\n    fa_frag_color = vec4(result, _8077);\n}\n\n",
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
            "inst_name": "_67",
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
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_277",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_500",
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
            "inst_name": "_2306",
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
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6161",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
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
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          }
        ]
      }
    },
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(fa_skin[0].y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    vec4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexID >= _421)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _478;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        vec4 _473 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _478 = _473.xy;\n        }\n        else\n        {\n            _478 = _473.zw;\n        }\n        int _496 = ((int(_478.x) * _421) + gl_VertexID) * _438;\n        int param_2 = _496;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _478.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _496 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _478.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _496 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _478.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _555 = tangent;\n    vec3 _557 = _555.xyz + dt;\n    tangent.x = _557.x;\n    tangent.y = _557.y;\n    tangent.z = _557.z;\n    bool _571;\n    if (shading)\n    {\n        _571 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _571 = shading;\n    }\n    if (_571)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_430 & 2) != 0)\n        {\n            vec4 _587 = tangent;\n            vec4 _589 = tangent;\n            vec4 _594 = tangent;\n            vec3 _596 = _594.xyz * inversesqrt(max(dot(_587.xyz, _589.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _596.x;\n            tangent.y = _596.y;\n            tangent.z = _596.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _228 = cross(model[1].xyz, model[2].xyz);\n    float _232 = (dot(model[0].xyz, _228) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_228 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _232, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _232), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _311 = max(fa_material_vs[3].x, 0.0);\n    float _315 = length(v.world_normal);\n    if ((_311 <= 0.0) || (_315 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_315)) * _311);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _107 = fa_mesh_vs_params[11].x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        vec2 _128 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        vec2 _144 = (floor(((_129.xy / vec2(_132)) * _128) + vec2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _156;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _628 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _816 = _628.world_pos;\n    fa_world_pos = _816;\n    fa_world_normal = _628.world_normal;\n    fa_world_tangent = _628.world_tangent;\n    fa_vertex_color = _628.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_816, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _628;\n        vec4 param_7 = clip;\n        vec3 param_8 = _816;\n        vec4 _670 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _670;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _681 = fa_retro_snap(param_9);\n    clip = _681;\n    vec2 param_10 = _628.uv;\n    vec4 param_11 = _681;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_307",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_389",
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
            "inst_name": "_500",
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
            "inst_name": "_2306",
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
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6161",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _366 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _366) & 65535u);\n    return float((weights[i >> 1] >> _366) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _413 = int(fa_skin[1].x);\n    if (_413 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _430 = uintBitsToFloat(weights[i]);\n            int _443 = base + ((int(joints[i]) + ((_430 < 0.0) ? 256 : 0)) * 3);\n            float _446 = abs(_430);\n            int param = _443;\n            r0 += (fa_pal_texel(param) * _446);\n            int param_1 = _443 + 1;\n            r1 += (fa_pal_texel(param_1) * _446);\n            int param_2 = _443 + 2;\n            r2 += (fa_pal_texel(param_2) * _446);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _413)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _497 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_497 == 0.0)\n            {\n                break;\n            }\n            int _508 = base + (param_6 * 3);\n            total += _497;\n            int param_7 = _508;\n            r0 += (fa_pal_texel(param_7) * _497);\n            int param_8 = _508 + 1;\n            r1 += (fa_pal_texel(param_8) * _497);\n            int param_9 = _508 + 2;\n            r2 += (fa_pal_texel(param_9) * _497);\n        }\n        if ((_413 < 8) && (total > 0.0))\n        {\n            vec4 _546 = vec4(total);\n            r0 /= _546;\n            r1 /= _546;\n            r2 /= _546;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _217 = cross(model[1].xyz, model[2].xyz);\n    float _221 = (dot(model[0].xyz, _217) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_217 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _221, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _221), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _300 = max(fa_material_vs[3].x, 0.0);\n    float _304 = length(v.world_normal);\n    if ((_300 <= 0.0) || (_304 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_304)) * _300);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _96 = fa_mesh_vs_params[11].x > 0.0;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        vec2 _117 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        vec2 _133 = (floor(((_118.xy / vec2(_121)) * _117) + vec2(0.5)) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _145;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _620 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _803 = _620.world_pos;\n    fa_world_pos = _803;\n    fa_world_normal = _620.world_normal;\n    fa_world_tangent = _620.world_tangent;\n    fa_vertex_color = _620.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_803, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _620;\n        vec4 param_7 = clip;\n        vec3 param_8 = _803;\n        vec4 _662 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _662;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _673 = fa_retro_snap(param_9);\n    clip = _673;\n    vec2 param_10 = _620.uv;\n    vec4 param_11 = _673;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _755 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _755;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_296",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_400",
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
            "inst_name": "_500",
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
            "inst_name": "_2306",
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
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6161",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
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
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _194 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_194 >> 16) & 255), float((_194 >> 8) & 255), float(_194 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _651 = int(fa_skin[0].y);\n    return (_651 == (-2)) ? fa_anim_header : _651;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _661 = fa_morph_header();\n    if (_661 < 0)\n    {\n        return;\n    }\n    int param = _661;\n    vec4 _670 = fa_pal_texel(param);\n    int _676 = min(int(_670.x), 64);\n    int _680 = int(_670.y);\n    int _685 = max(int(_670.z), 1);\n    int _689 = int(_670.w);\n    int _692 = _689 & 1;\n    int _693 = 1 + _692;\n    int _697 = _693 + ((_689 >> 1) & 1);\n    if (gl_VertexID >= _680)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _737;\n    for (int i = 0; i < _676; i++)\n    {\n        int param_1 = (_661 + 1) + (i >> 1);\n        vec4 _732 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _737 = _732.xy;\n        }\n        else\n        {\n            _737 = _732.zw;\n        }\n        int _755 = ((int(_737.x) * _680) + gl_VertexID) * _697;\n        int param_2 = _755;\n        int param_3 = _685;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _737.y);\n        if (shading)\n        {\n            if (_692 != 0)\n            {\n                int param_4 = _755 + 1;\n                int param_5 = _685;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _737.y);\n            }\n            if ((_689 & 2) != 0)\n            {\n                int param_6 = _755 + _693;\n                int param_7 = _685;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _737.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _814 = tangent;\n    vec3 _816 = _814.xyz + dt;\n    tangent.x = _816.x;\n    tangent.y = _816.y;\n    tangent.z = _816.z;\n    bool _830;\n    if (shading)\n    {\n        _830 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _830 = shading;\n    }\n    if (_830)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_689 & 2) != 0)\n        {\n            vec4 _846 = tangent;\n            vec4 _848 = tangent;\n            vec4 _853 = tangent;\n            vec3 _855 = _853.xyz * inversesqrt(max(dot(_846.xyz, _848.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _855.x;\n            tangent.y = _855.y;\n            tangent.z = _855.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _392 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _392) & 65535u);\n    return float((weights[i >> 1] >> _392) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _439 = int(fa_skin[1].x);\n    if (_439 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _456 = uintBitsToFloat(weights[i]);\n            int _469 = base + ((int(joints[i]) + ((_456 < 0.0) ? 256 : 0)) * 3);\n            float _472 = abs(_456);\n            int param = _469;\n            r0 += (fa_pal_texel(param) * _472);\n            int param_1 = _469 + 1;\n            r1 += (fa_pal_texel(param_1) * _472);\n            int param_2 = _469 + 2;\n            r2 += (fa_pal_texel(param_2) * _472);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _439)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _523 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_523 == 0.0)\n            {\n                break;\n            }\n            int _534 = base + (param_6 * 3);\n            total += _523;\n            int param_7 = _534;\n            r0 += (fa_pal_texel(param_7) * _523);\n            int param_8 = _534 + 1;\n            r1 += (fa_pal_texel(param_8) * _523);\n            int param_9 = _534 + 2;\n            r2 += (fa_pal_texel(param_9) * _523);\n        }\n        if ((_439 < 8) && (total > 0.0))\n        {\n            vec4 _572 = vec4(total);\n            r0 /= _572;\n            r1 /= _572;\n            r2 /= _572;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _243 = cross(model[1].xyz, model[2].xyz);\n    float _247 = (dot(model[0].xyz, _243) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_243 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _247, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _247), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _326 = max(fa_material_vs[3].x, 0.0);\n    float _330 = length(v.world_normal);\n    if ((_326 <= 0.0) || (_330 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_330)) * _326);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _122 = fa_mesh_vs_params[11].x > 0.0;\n    bool _129;\n    if (_122)\n    {\n        _129 = p.w > 0.0;\n    }\n    else\n    {\n        _129 = _122;\n    }\n    if (_129)\n    {\n        vec2 _143 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _144 = p;\n        float _147 = p.w;\n        float _158 = p.w;\n        vec2 _159 = (floor(((_144.xy / vec2(_147)) * _143) + vec2(0.5)) / _143) * _158;\n        p.x = _159.x;\n        p.y = _159.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _171;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _171 = uv * p.w;\n    }\n    else\n    {\n        _171 = uv;\n    }\n    return _171;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _887 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1085 = _887.world_pos;\n    fa_world_pos = _1085;\n    fa_world_normal = _887.world_normal;\n    fa_world_tangent = _887.world_tangent;\n    fa_vertex_color = _887.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1085, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _887;\n        vec4 param_7 = clip;\n        vec3 param_8 = _1085;\n        vec4 _929 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _929;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _940 = fa_retro_snap(param_9);\n    clip = _940;\n    vec2 param_10 = _887.uv;\n    vec4 param_11 = _940;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1042 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1042;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_115",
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
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_322",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_426",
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
            "inst_name": "_500",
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
            "inst_name": "_2306",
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
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6161",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _166 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_166 >> 16) & 255), float((_166 >> 8) & 255), float(_166 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _221 = cross(model[1].xyz, model[2].xyz);\n    float _225 = (dot(model[0].xyz, _221) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_221 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _225, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _225), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _302 = max(fa_material_vs[3].x, 0.0);\n    float _306 = length(v.world_normal);\n    if ((_302 <= 0.0) || (_306 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_306)) * _302);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _100;\n    if (_93)\n    {\n        _100 = p.w > 0.0;\n    }\n    else\n    {\n        _100 = _93;\n    }\n    if (_100)\n    {\n        vec2 _114 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _115 = p;\n        float _118 = p.w;\n        float _129 = p.w;\n        vec2 _130 = (floor(((_115.xy / vec2(_118)) * _114) + vec2(0.5)) / _114) * _129;\n        p.x = _130.x;\n        p.y = _130.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _142;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _142 = uv * p.w;\n    }\n    else\n    {\n        _142 = uv;\n    }\n    return _142;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _401;\n    if (has_prev)\n    {\n        _401 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _401 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _416 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _690 = _416.world_pos;\n    mat4 _419 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _426 = vec4(_690, 1.0);\n    fa_world_pos = _690;\n    fa_world_normal = _416.world_normal;\n    fa_world_tangent = _416.world_tangent;\n    fa_vertex_color = _416.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _426;\n    vec3 seen = _690;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _416;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _461 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _461;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _466 = fa_retro_snap(param_9);\n    clip = _466;\n    vec2 param_10 = _416.uv;\n    vec4 param_11 = _466;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_419 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_419[0].x, _419[1].x, _419[2].x);\n    fa_pre_r1 = vec3(_419[0].y, _419[1].y, _419[2].y);\n    fa_pre_r2 = vec3(_419[0].z, _419[1].z, _419[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_401)\n    {\n        vec4 _530 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _426).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_690 + (fa_prev_model() * _530).xyz) - (model * _530).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 6) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 7) uniform sampler2D rimTex_rimTex_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _286;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _286 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _286 = uv;\n    }\n    return _286;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _270 = fa_linear_to_srgb(param);\n        c = _270;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _278 = fa_srgb_to_linear(param_1);\n            c = _278;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _73;\n    if (i.front_facing)\n    {\n        _73 = i.world_normal;\n    }\n    else\n    {\n        _73 = -i.world_normal;\n    }\n    vec3 _98 = normalize(i.world_tangent.xyz - (_73 * dot(_73, i.world_tangent.xyz)));\n    vec3 _126 = normalize(((_98 * m.x) + ((cross(_73, _98) * i.world_tangent.w) * m.y)) + (_73 * m.z));\n    vec3 _129;\n    if (i.front_facing)\n    {\n        _129 = _126;\n    }\n    else\n    {\n        _129 = -_126;\n    }\n    return _129;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _331 = fa_tex_fix(param_2, param_3);\n    vec4 _1096 = base_t;\n    _1096.x = _331.x;\n    _1096.y = _331.y;\n    _1096.z = _331.z;\n    base_t = _1096;\n    vec4 _347 = (_1096 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1037 = i.world_normal;\n    vec2 _1060 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _386 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_386 * 2.0) - vec3(1.0);\n        bool _394 = fa_mesh_fs_params[57].w > 0.5;\n        bool _401;\n        if (_394)\n        {\n            _401 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _401 = _394;\n        }\n        if (_401)\n        {\n            _1060 = m.xy;\n        }\n        else\n        {\n            vec3 _410 = m;\n            vec2 _412 = _410.xy * fa_mesh_fs_params[6].x;\n            vec3 _1104 = _410;\n            _1104.x = _412.x;\n            _1104.y = _412.y;\n            m = _1104;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1104;\n            _1037 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _443 = fa_tex_fix(param_12, param_13);\n    vec4 _1107 = mrt;\n    _1107.x = _443.x;\n    _1107.y = _443.y;\n    _1107.z = _443.z;\n    mrt = _1107;\n    vec4 _474 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _474.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _486 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _518 = fa_tex_fix(param_20, param_21);\n    float _1042 = fa_mesh_fs_params[20].x;\n    float _1043 = fa_mesh_fs_params[20].y;\n    float _1046 = fa_mesh_fs_params[20].z;\n    float _1045 = fa_mesh_fs_params[21].w;\n    float _1048 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1042 *= _486.y;\n            _1043 *= _486.z;\n            _1045 *= _474.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1046 *= mrt.x;\n            _1048 *= mrt.w;\n        }\n    }\n    return Surface(_347.xyz, _347.w, _1037, clamp(fa_mesh_fs_params[5].x * _443.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _443.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_486.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _518), _1042, _1043, fa_mesh_fs_params[21].xyz, _1045, _1046, fa_mesh_fs_params[20].w, _1048, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _1060);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _142 = normalize(s.normal);\n    vec3 _157 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_157, _142), -dot(cross(i.view_dir, _157), _142)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvoid main()\n{\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _908 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _908 = -_908;\n    }\n    vec2 param = fa_uv;\n    vec2 _688 = fa_retro_uv(param);\n    bool _696 = fa_mesh_fs_params[65].x > 0.0;\n    bool _704;\n    if (_696)\n    {\n        _704 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _704 = _696;\n    }\n    vec4 _705;\n    if (_704)\n    {\n        _705 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _705 = fa_mesh_fs_params[0];\n    }\n    vec3 _718 = normalize(_705.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _908, fa_world_tangent, _688, fa_vertex_color, _718, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _908, fa_world_tangent, _688, fa_vertex_color, _718, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _733 = normalize(param_3.normal);\n    vec3 _748 = normalize(vec3(dot(fa_pre_r0, _733), dot(fa_pre_r1, _733), dot(fa_pre_r2, _733)));\n    float _760 = _748.z;\n    vec2 e = _748.xy / vec2((abs(_748.x) + abs(_748.y)) + abs(_760));\n    if (_760 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _802 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _809;\n    if (_802)\n    {\n        _809 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _809 = _802;\n    }\n    if (_809)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_85",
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
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_298",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_397",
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
            "inst_name": "_193",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _201 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_201 >> 16) & 255), float((_201 >> 8) & 255), float(_201 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _418 = int(fa_skin[0].y);\n    return (_418 == (-2)) ? fa_anim_header : _418;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _428 = fa_morph_header();\n    if (_428 < 0)\n    {\n        return;\n    }\n    int param = _428;\n    vec4 _437 = fa_pal_texel(param);\n    int _443 = min(int(_437.x), 64);\n    int _447 = int(_437.y);\n    int _452 = max(int(_437.z), 1);\n    int _456 = int(_437.w);\n    int _459 = _456 & 1;\n    int _460 = 1 + _459;\n    int _464 = _460 + ((_456 >> 1) & 1);\n    if (gl_VertexID >= _447)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _504;\n    for (int i = 0; i < _443; i++)\n    {\n        int param_1 = (_428 + 1) + (i >> 1);\n        vec4 _499 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _504 = _499.xy;\n        }\n        else\n        {\n            _504 = _499.zw;\n        }\n        int _522 = ((int(_504.x) * _447) + gl_VertexID) * _464;\n        int param_2 = _522;\n        int param_3 = _452;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _504.y);\n        if (shading)\n        {\n            if (_459 != 0)\n            {\n                int param_4 = _522 + 1;\n                int param_5 = _452;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _504.y);\n            }\n            if ((_456 & 2) != 0)\n            {\n                int param_6 = _522 + _460;\n                int param_7 = _452;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _504.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _581 = tangent;\n    vec3 _583 = _581.xyz + dt;\n    tangent.x = _583.x;\n    tangent.y = _583.y;\n    tangent.z = _583.z;\n    bool _597;\n    if (shading)\n    {\n        _597 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _597 = shading;\n    }\n    if (_597)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_456 & 2) != 0)\n        {\n            vec4 _613 = tangent;\n            vec4 _615 = tangent;\n            vec4 _620 = tangent;\n            vec3 _622 = _620.xyz * inversesqrt(max(dot(_613.xyz, _615.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _622.x;\n            tangent.y = _622.y;\n            tangent.z = _622.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _337 = max(fa_material_vs[3].x, 0.0);\n    float _341 = length(v.world_normal);\n    if ((_337 <= 0.0) || (_341 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_341)) * _337);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _129 = fa_mesh_vs_params[11].x > 0.0;\n    bool _136;\n    if (_129)\n    {\n        _136 = p.w > 0.0;\n    }\n    else\n    {\n        _136 = _129;\n    }\n    if (_136)\n    {\n        vec2 _150 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        vec2 _166 = (floor(((_151.xy / vec2(_154)) * _150) + vec2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _178;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _649 = fa_pal_texel(param);\n    int _654 = min(int(_649.x), 64);\n    int _658 = int(_649.y);\n    int _663 = max(int(_649.z), 1);\n    int _667 = int(_649.w);\n    int _675 = (1 + (_667 & 1)) + ((_667 >> 1) & 1);\n    if (gl_VertexID >= _658)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _706;\n    for (int i = 0; i < _654; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _701 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _706 = _701.xy;\n        }\n        else\n        {\n            _706 = _701.zw;\n        }\n        int param_2 = ((int(_706.x) * _658) + gl_VertexID) * _675;\n        int param_3 = _663;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _706.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _742 = int(fa_skin[0].z);\n    int hp = _742;\n    if (_742 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1162 = _870.world_pos;\n    mat4 _873 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _880 = vec4(_1162, 1.0);\n    fa_world_pos = _1162;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _880;\n    vec3 seen = _1162;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _870;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _915 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _915;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _920 = fa_retro_snap(param_9);\n    clip = _920;\n    vec2 param_10 = _870.uv;\n    vec4 param_11 = _920;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_873 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_873[0].x, _873[1].x, _873[2].x);\n    fa_pre_r1 = vec3(_873[0].y, _873[1].y, _873[2].y);\n    fa_pre_r2 = vec3(_873[0].z, _873[1].z, _873[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_855)\n    {\n        vec4 _983 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _880).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1162 + (fa_prev_model() * _983).xyz) - (model * _983).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_122",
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
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_333",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_415",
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
            "inst_name": "_851",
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
            "inst_name": "_193",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _193 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_193 >> 16) & 255), float((_193 >> 8) & 255), float(_193 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _395 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _395) & 65535u);\n    return float((weights[i >> 1] >> _395) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _441 = int(fa_skin[1].x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = uintBitsToFloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0))\n        {\n            vec4 _574 = vec4(total);\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _329 = max(fa_material_vs[3].x, 0.0);\n    float _333 = length(v.world_normal);\n    if ((_329 <= 0.0) || (_333 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_333)) * _329);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _121 = fa_mesh_vs_params[11].x > 0.0;\n    bool _128;\n    if (_121)\n    {\n        _128 = p.w > 0.0;\n    }\n    else\n    {\n        _128 = _121;\n    }\n    if (_128)\n    {\n        vec2 _142 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _143 = p;\n        float _146 = p.w;\n        float _157 = p.w;\n        vec2 _158 = (floor(((_143.xy / vec2(_146)) * _142) + vec2(0.5)) / _142) * _157;\n        p.x = _158.x;\n        p.y = _158.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _170;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _170 = uv * p.w;\n    }\n    else\n    {\n        _170 = uv;\n    }\n    return _170;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _659 = int(fa_skin[1].x);\n    if (_659 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _676 = uintBitsToFloat(weights[i]);\n            int _688 = base + ((int(joints[i]) + ((_676 < 0.0) ? 256 : 0)) * 3);\n            float _691 = abs(_676);\n            int param = _688;\n            r0 += (fa_prev_pal_texel(param) * _691);\n            int param_1 = _688 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _691);\n            int param_2 = _688 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _691);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _659)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _742 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_742 == 0.0)\n            {\n                break;\n            }\n            int _753 = base + (param_6 * 3);\n            total += _742;\n            int param_7 = _753;\n            r0 += (fa_prev_pal_texel(param_7) * _742);\n            int param_8 = _753 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _742);\n            int param_9 = _753 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _742);\n        }\n        if ((_659 < 8) && (total > 0.0))\n        {\n            vec4 _791 = vec4(total);\n            r0 /= _791;\n            r1 /= _791;\n            r2 /= _791;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1113 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1113;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _913;\n    if (has_prev)\n    {\n        _913 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _913 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _928 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1224 = _928.world_pos;\n    mat4 _931 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _938 = vec4(_1224, 1.0);\n    fa_world_pos = _1224;\n    fa_world_normal = _928.world_normal;\n    fa_world_tangent = _928.world_tangent;\n    fa_vertex_color = _928.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _938;\n    vec3 seen = _1224;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _928;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _973 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _973;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _978 = fa_retro_snap(param_9);\n    clip = _978;\n    vec2 param_10 = _928.uv;\n    vec4 param_11 = _978;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_931 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_931[0].x, _931[1].x, _931[2].x);\n    fa_pre_r1 = vec3(_931[0].y, _931[1].y, _931[2].y);\n    fa_pre_r2 = vec3(_931[0].z, _931[1].z, _931[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_913)\n    {\n        vec4 _1042 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _938).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1224 + (fa_prev_model() * _1042).xyz) - (model * _1042).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1173 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1173;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_115",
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
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_325",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_429",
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
            "inst_name": "_909",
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
            "inst_name": "_193",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _224 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_224 >> 16) & 255), float((_224 >> 8) & 255), float(_224 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _901 = int(fa_skin[0].y);\n    return (_901 == (-2)) ? fa_anim_header : _901;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _911 = fa_morph_header();\n    if (_911 < 0)\n    {\n        return;\n    }\n    int param = _911;\n    vec4 _920 = fa_pal_texel(param);\n    int _926 = min(int(_920.x), 64);\n    int _930 = int(_920.y);\n    int _935 = max(int(_920.z), 1);\n    int _939 = int(_920.w);\n    int _942 = _939 & 1;\n    int _943 = 1 + _942;\n    int _947 = _943 + ((_939 >> 1) & 1);\n    if (gl_VertexID >= _930)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _987;\n    for (int i = 0; i < _926; i++)\n    {\n        int param_1 = (_911 + 1) + (i >> 1);\n        vec4 _982 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _987 = _982.xy;\n        }\n        else\n        {\n            _987 = _982.zw;\n        }\n        int _1005 = ((int(_987.x) * _930) + gl_VertexID) * _947;\n        int param_2 = _1005;\n        int param_3 = _935;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _987.y);\n        if (shading)\n        {\n            if (_942 != 0)\n            {\n                int param_4 = _1005 + 1;\n                int param_5 = _935;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _987.y);\n            }\n            if ((_939 & 2) != 0)\n            {\n                int param_6 = _1005 + _943;\n                int param_7 = _935;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _987.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1064 = tangent;\n    vec3 _1066 = _1064.xyz + dt;\n    tangent.x = _1066.x;\n    tangent.y = _1066.y;\n    tangent.z = _1066.z;\n    bool _1080;\n    if (shading)\n    {\n        _1080 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1080 = shading;\n    }\n    if (_1080)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_939 & 2) != 0)\n        {\n            vec4 _1096 = tangent;\n            vec4 _1098 = tangent;\n            vec4 _1103 = tangent;\n            vec3 _1105 = _1103.xyz * inversesqrt(max(dot(_1096.xyz, _1098.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1105.x;\n            tangent.y = _1105.y;\n            tangent.z = _1105.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _426 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _426) & 65535u);\n    return float((weights[i >> 1] >> _426) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _472 = int(fa_skin[1].x);\n    if (_472 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _489 = uintBitsToFloat(weights[i]);\n            int _502 = base + ((int(joints[i]) + ((_489 < 0.0) ? 256 : 0)) * 3);\n            float _505 = abs(_489);\n            int param = _502;\n            r0 += (fa_pal_texel(param) * _505);\n            int param_1 = _502 + 1;\n            r1 += (fa_pal_texel(param_1) * _505);\n            int param_2 = _502 + 2;\n            r2 += (fa_pal_texel(param_2) * _505);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _472)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _556 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_556 == 0.0)\n            {\n                break;\n            }\n            int _567 = base + (param_6 * 3);\n            total += _556;\n            int param_7 = _567;\n            r0 += (fa_pal_texel(param_7) * _556);\n            int param_8 = _567 + 1;\n            r1 += (fa_pal_texel(param_8) * _556);\n            int param_9 = _567 + 2;\n            r2 += (fa_pal_texel(param_9) * _556);\n        }\n        if ((_472 < 8) && (total > 0.0))\n        {\n            vec4 _605 = vec4(total);\n            r0 /= _605;\n            r1 /= _605;\n            r2 /= _605;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _279 = cross(model[1].xyz, model[2].xyz);\n    float _283 = (dot(model[0].xyz, _279) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_279 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _283, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _283), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _360 = max(fa_material_vs[3].x, 0.0);\n    float _364 = length(v.world_normal);\n    if ((_360 <= 0.0) || (_364 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_364)) * _360);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _152 = fa_mesh_vs_params[11].x > 0.0;\n    bool _159;\n    if (_152)\n    {\n        _159 = p.w > 0.0;\n    }\n    else\n    {\n        _159 = _152;\n    }\n    if (_159)\n    {\n        vec2 _173 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _174 = p;\n        float _177 = p.w;\n        float _188 = p.w;\n        vec2 _189 = (floor(((_174.xy / vec2(_177)) * _173) + vec2(0.5)) / _173) * _188;\n        p.x = _189.x;\n        p.y = _189.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _201;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _201 = uv * p.w;\n    }\n    else\n    {\n        _201 = uv;\n    }\n    return _201;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _690 = int(fa_skin[1].x);\n    if (_690 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _707 = uintBitsToFloat(weights[i]);\n            int _719 = base + ((int(joints[i]) + ((_707 < 0.0) ? 256 : 0)) * 3);\n            float _722 = abs(_707);\n            int param = _719;\n            r0 += (fa_prev_pal_texel(param) * _722);\n            int param_1 = _719 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _722);\n            int param_2 = _719 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _722);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _690)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _773 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_773 == 0.0)\n            {\n                break;\n            }\n            int _784 = base + (param_6 * 3);\n            total += _773;\n            int param_7 = _784;\n            r0 += (fa_prev_pal_texel(param_7) * _773);\n            int param_8 = _784 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _773);\n            int param_9 = _784 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _773);\n        }\n        if ((_690 < 8) && (total > 0.0))\n        {\n            vec4 _822 = vec4(total);\n            r0 /= _822;\n            r1 /= _822;\n            r2 /= _822;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1132 = fa_pal_texel(param);\n    int _1137 = min(int(_1132.x), 64);\n    int _1141 = int(_1132.y);\n    int _1146 = max(int(_1132.z), 1);\n    int _1150 = int(_1132.w);\n    int _1158 = (1 + (_1150 & 1)) + ((_1150 >> 1) & 1);\n    if (gl_VertexID >= _1141)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1189;\n    for (int i = 0; i < _1137; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1184 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1189 = _1184.xy;\n        }\n        else\n        {\n            _1189 = _1184.zw;\n        }\n        int param_2 = ((int(_1189.x) * _1141) + gl_VertexID) * _1158;\n        int param_3 = _1146;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1189.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1225 = int(fa_skin[0].z);\n    int hp = _1225;\n    if (_1225 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1532 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1532) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1661 = _1348.world_pos;\n    mat4 _1351 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1358 = vec4(_1661, 1.0);\n    fa_world_pos = _1661;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1358;\n    vec3 seen = _1661;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _1348;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _1393 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1393;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _1398 = fa_retro_snap(param_9);\n    clip = _1398;\n    vec2 param_10 = _1348.uv;\n    vec4 param_11 = _1398;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_1351 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_1351[0].x, _1351[1].x, _1351[2].x);\n    fa_pre_r1 = vec3(_1351[0].y, _1351[1].y, _1351[2].y);\n    fa_pre_r2 = vec3(_1351[0].z, _1351[1].z, _1351[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1333)\n    {\n        vec4 _1461 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1358).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1661 + (fa_prev_model() * _1461).xyz) - (model * _1461).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1614 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1614;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_146",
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
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_356",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_460",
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
            "inst_name": "_1329",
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
            "inst_name": "_193",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    }
  },
  "outline": true
}
