{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[12];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 7) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 8) uniform sampler2D rimTex_rimTex_smp;\nlayout(binding = 9) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 12) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 13) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6494;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _6494 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6494 = uv;\n    }\n    return _6494;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1624 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1631;\n    if (!_1624)\n    {\n        _1631 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1631 = _1624;\n    }\n    bool _1639;\n    if (!_1631)\n    {\n        _1639 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1639 = _1631;\n    }\n    bool _1646;\n    if (!_1639)\n    {\n        _1646 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1646 = _1639;\n    }\n    bool _1653;\n    if (!_1646)\n    {\n        _1653 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1653 = _1646;\n    }\n    if (_1653)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1663 = vec4(world_pos, 1.0);\n    float _1669 = dot(fa_mesh_fs_params[16], _1663);\n    if (!(_1669 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1691 = vec2(dot(fa_mesh_fs_params[14], _1663), dot(fa_mesh_fs_params[15], _1663)) / vec2(_1669);\n    int _1695 = int(fa_mesh_fs_params[18].x);\n    int _1699 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1699) + clamp(int(floor(((_1691.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1699 - 1)) * _1695)) + clamp(int(floor(((_1691.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1695 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1775 = fa_cluster_texel(param);\n    return ivec2(int(_1775.x), int(_1775.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5988 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5991 = fwidth(_5988);\n    bool _5994 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6001;\n    if (!_5994)\n    {\n        _6001 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6001 = _5994;\n    }\n    if (_6001)\n    {\n        fa_rt_slope = min(1.5 * _5991, 0.100000001490116119384765625 * _5988);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6016 = fa_cluster_lookup(param);\n    fa_cl_slot = _6016.x;\n    fa_cl_local = _6016.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6478 = fa_linear_to_srgb(param);\n        c = _6478;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6486 = fa_srgb_to_linear(param_1);\n            c = _6486;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _459;\n    if (i.front_facing)\n    {\n        _459 = i.world_normal;\n    }\n    else\n    {\n        _459 = -i.world_normal;\n    }\n    vec3 _483 = normalize(i.world_tangent.xyz - (_459 * dot(_459, i.world_tangent.xyz)));\n    vec3 _510 = normalize(((_483 * m.x) + ((cross(_459, _483) * i.world_tangent.w) * m.y)) + (_459 * m.z));\n    vec3 _513;\n    if (i.front_facing)\n    {\n        _513 = _510;\n    }\n    else\n    {\n        _513 = -_510;\n    }\n    return _513;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6639 = fa_tex_fix(param_2, param_3);\n    vec4 _9989 = base_t;\n    _9989.x = _6639.x;\n    _9989.y = _6639.y;\n    _9989.z = _6639.z;\n    base_t = _9989;\n    vec4 _6653 = (_9989 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _9729 = i.world_normal;\n    vec2 _9752 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6688 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6688 * 2.0) - vec3(1.0);\n        bool _6695 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6702;\n        if (_6695)\n        {\n            _6702 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6702 = _6695;\n        }\n        if (_6702)\n        {\n            _9752 = m.xy;\n        }\n        else\n        {\n            vec3 _6711 = m;\n            vec2 _6713 = _6711.xy * fa_mesh_fs_params[6].x;\n            vec3 _9997 = _6711;\n            _9997.x = _6713.x;\n            _9997.y = _6713.y;\n            m = _9997;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _9997;\n            _9729 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6743 = fa_tex_fix(param_12, param_13);\n    vec4 _10000 = mrt;\n    _10000.x = _6743.x;\n    _10000.y = _6743.y;\n    _10000.z = _6743.z;\n    mrt = _10000;\n    vec4 _6773 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6773.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6784 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6816 = fa_tex_fix(param_20, param_21);\n    float _9734 = fa_mesh_fs_params[20].x;\n    float _9735 = fa_mesh_fs_params[20].y;\n    float _9738 = fa_mesh_fs_params[20].z;\n    float _9737 = fa_mesh_fs_params[21].w;\n    float _9740 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _9734 *= _6784.y;\n            _9735 *= _6784.z;\n            _9737 *= _6773.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _9738 *= mrt.x;\n            _9740 *= mrt.w;\n        }\n    }\n    return Surface(_6653.xyz, _6653.w, _9729, clamp(fa_mesh_fs_params[5].x * _6743.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6743.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6784.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6816), _9734, _9735, fa_mesh_fs_params[21].xyz, _9737, _9738, fa_mesh_fs_params[20].w, _9740, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _9752);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _6203 = normalize(s.normal);\n    vec3 _6216 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_6216, _6203), -dot(cross(i.view_dir, _6216), _6203)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1848 = rect.zw - rect.xy;\n    vec2 _1852 = _1848 * atlas;\n    vec2 _1856 = ddx * _1852;\n    vec2 _1860 = ddy * _1852;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1848), clamp(0.5 * log2(max(max(dot(_1856, _1856), dot(_1860, _1860)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1893 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1900;\n    if (!_1893)\n    {\n        _1900 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1900 = _1893;\n    }\n    if (_1900)\n    {\n        return;\n    }\n    vec3 _1906 = dFdx(world_pos);\n    vec3 _1909 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1913 = fa_cluster_texel(param);\n    int _1917 = int(_1913.w);\n    if (_1917 < 1)\n    {\n        return;\n    }\n    int _1927 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1927;\n    vec4 _1931 = fa_light_texel(param_1);\n    vec2 _1934 = _1931.yz;\n    int _1938 = int(_1931.w);\n    int param_2 = _1927 + 1;\n    vec4 _1943 = fa_light_texel(param_2);\n    float _1944 = _1943.x;\n    int _1950 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1954 = int(_1913.z);\n    vec3 _2219;\n    for (int k = 0; k < _1917; k++)\n    {\n        int _1967 = _1954 + k;\n        int param_3 = _1938 + (_1967 >> 2);\n        int _1984 = (_1927 + 2) + (int(fa_light_texel(param_3)[_1967 & 3]) * 7);\n        int param_4 = _1984 + 6;\n        vec4 _1989 = fa_light_texel(param_4);\n        if (((int(_1989.w + 0.5) >> _1950) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1984;\n        vec4 _2004 = fa_light_texel(param_5);\n        int param_6 = _1984 + 1;\n        vec4 _2009 = fa_light_texel(param_6);\n        int param_7 = _1984 + 2;\n        vec4 _2014 = fa_light_texel(param_7);\n        vec3 _2017 = _2004.xyz;\n        float _2022 = dot(_2017, world_pos) + _2004.w;\n        vec3 _2024 = _2009.xyz;\n        float _2029 = dot(_2024, world_pos) + _2009.w;\n        vec3 _2031 = _2014.xyz;\n        float _2036 = dot(_2031, world_pos) + _2014.w;\n        bool _2041 = abs(_2022) > 0.5;\n        bool _2049;\n        if (!_2041)\n        {\n            _2049 = abs(_2029) > 0.5;\n        }\n        else\n        {\n            _2049 = _2041;\n        }\n        bool _2057;\n        if (!_2049)\n        {\n            _2057 = abs(_2036) > 0.5;\n        }\n        else\n        {\n            _2057 = _2049;\n        }\n        if (_2057)\n        {\n            continue;\n        }\n        float _2072 = clamp(dot(geo_normal, normalize(_2031)) * _1989.z, 0.0, 1.0);\n        if (_2072 <= 0.0)\n        {\n            continue;\n        }\n        float _2092 = (clamp((0.5 - abs(_2036)) * 10.0, 0.0, 1.0) * _2072) * _1989.x;\n        vec2 _2100 = vec2(_2022 + 0.5, 0.5 - _2029);\n        vec2 _2110 = vec2(dot(_2017, _1906), dot(_2024, _1906));\n        vec2 _2120 = vec2(dot(_2017, _1909), dot(_2024, _1909));\n        int param_8 = _1984 + 5;\n        vec4 _2125 = fa_light_texel(param_8);\n        int param_9 = _1984 + 3;\n        vec4 _2130 = fa_light_texel(param_9);\n        int param_10 = _1984 + 4;\n        vec4 _2135 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2125.xyz;\n        bool _2145 = _2130.z > _2130.x;\n        if (_2145)\n        {\n            vec4 param_11 = _2130;\n            vec2 param_12 = _2100;\n            vec2 param_13 = _1934;\n            vec2 param_14 = _2110;\n            vec2 param_15 = _2120;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1944 > 0.5) && (_1944 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2171 = fa_dc_to_linear(param_16);\n                vec4 _9830 = tx;\n                _9830.x = _2171.x;\n                _9830.y = _2171.y;\n                _9830.z = _2171.z;\n                tx = _9830;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2092 * tex_a) * _2125.w, 0.0, 1.0)));\n        if (_2135.z > _2135.x)\n        {\n            vec4 param_17 = _2135;\n            vec2 param_18 = _2100;\n            vec2 param_19 = _1934;\n            vec2 param_20 = _2110;\n            vec2 param_21 = _2120;\n            vec4 _2215 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1944 > 1.5)\n            {\n                vec3 param_22 = _2215.xyz;\n                vec3 _2225 = fa_dc_to_srgb(param_22);\n                _2219 = _2225;\n            }\n            else\n            {\n                _2219 = _2215.xyz;\n            }\n            vec3 _2234 = (_2219 * 2.0) - vec3(1.0);\n            vec2 _2239 = _2234.xy * _1989.y;\n            vec3 _2261 = (normalize(_2017) * _2239.x) + (normalize(_2024) * _2239.y);\n            vec3 _2264 = normalize(normal);\n            normal = normalize(mix(_2264, normalize((_2264 * max(_2234.z, 0.0500000007450580596923828125)) + (_2261 - (_2264 * dot(_2264, _2261)))), vec3(clamp(_2092 * (_2145 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _7150 = ix < org.x;\n    bool _7159;\n    if (!_7150)\n    {\n        _7159 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7159 = _7150;\n    }\n    bool _7167;\n    if (!_7159)\n    {\n        _7167 = iz < org.y;\n    }\n    else\n    {\n        _7167 = _7159;\n    }\n    bool _7176;\n    if (!_7167)\n    {\n        _7176 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7176 = _7167;\n    }\n    if (_7176)\n    {\n        return 0.0;\n    }\n    int _7186 = ((ix & 31) * 32) + (iz & 31);\n    int _7191 = base + (_7186 >> 2);\n    vec4 _7202 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_7191 & 1023, _7191 >> 10), 0);\n    int _7205 = _7186 & 3;\n    float _7209;\n    if (_7205 == 0)\n    {\n        _7209 = _7202.x;\n    }\n    else\n    {\n        float _7217;\n        if (_7205 == 1)\n        {\n            _7217 = _7202.y;\n        }\n        else\n        {\n            float _7225;\n            if (_7205 == 2)\n            {\n                _7225 = _7202.z;\n            }\n            else\n            {\n                _7225 = _7202.w;\n            }\n            _7217 = _7225;\n        }\n        _7209 = _7217;\n    }\n    return float(y < (_7209 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _7255 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _7260 = _7255.xz - vec2(0.5);\n    vec2 _7263 = floor(_7260);\n    vec2 _7267 = _7260 - _7263;\n    int _7271 = int(_7263.x);\n    int _7275 = int(_7263.y);\n    int _7279 = int(fa_mesh_fs_params[62].x);\n    ivec2 _7287 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _7271;\n    int param_1 = _7275;\n    float _7295 = _7255.y;\n    float param_2 = _7295;\n    int param_3 = _7279;\n    ivec2 param_4 = _7287;\n    int _7303 = _7271 + 1;\n    int param_5 = _7303;\n    int param_6 = _7275;\n    float param_7 = _7295;\n    int param_8 = _7279;\n    ivec2 param_9 = _7287;\n    int _7317 = _7275 + 1;\n    int param_10 = _7271;\n    int param_11 = _7317;\n    float param_12 = _7295;\n    int param_13 = _7279;\n    ivec2 param_14 = _7287;\n    int param_15 = _7303;\n    int param_16 = _7317;\n    float param_17 = _7295;\n    int param_18 = _7279;\n    ivec2 param_19 = _7287;\n    float _7347 = _7267.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7347), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7347), _7267.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _6937 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _6947 = _6937 + vec3(dot(_6937, _6937.yzx + vec3(33.3300018310546875)));\n    return fract((_6947.x + _6947.y) * _6947.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _6961 = floor(p);\n    vec2 _6964 = fract(p);\n    vec2 _6972 = (_6964 * _6964) * (vec2(3.0) - (_6964 * 2.0));\n    vec2 _6977 = mod(_6961, vec2(period));\n    vec2 _6984 = mod(_6961 + vec2(1.0), vec2(period));\n    vec2 param = _6977;\n    vec2 param_1 = vec2(_6984.x, _6977.y);\n    float _6996 = _6972.x;\n    vec2 param_2 = vec2(_6977.x, _6984.y);\n    vec2 param_3 = _6984;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6996), mix(fa_hash21(param_2), fa_hash21(param_3), _6996), _6972.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _7039 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_7039 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _7047 = xz * 3.0;\n    vec2 _7053 = mod(floor(_7047), vec2(3840.0));\n    vec2 param = _7053 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _7071 = fract(_7047) - vec2(0.5);\n    vec2 param_1 = _7053 + vec2(3.0);\n    vec2 param_2 = _7053 + vec2(29.0);\n    vec2 _7089 = _7071 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _7053 + vec2(17.0);\n    float _7101 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _7104 = length(_7089);\n    float _7109 = _7104 - (_7101 * 0.3499999940395355224609375);\n    return (_7089 / vec2(max(_7104, 9.9999997473787516355514526367188e-05))) * ((sin(_7109 * 70.0) * (((1.0 - _7101) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7109)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_7071.x), abs(_7071.y))))) * _7039);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _7363 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _7363;\n    float _7367 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _7367;\n    float _7371 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _7371;\n    if (((_7363 <= 0.0) && (_7367 <= 0.0)) && (_7371 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _7389 = 1.0 - fa_shelter(param);\n    float _7391 = wet;\n    float _7392 = _7391 * _7389;\n    wet = _7392;\n    float _7394 = snow;\n    float _7395 = _7394 * _7389;\n    snow = _7395;\n    float _7397 = pud;\n    float _7398 = _7397 * _7389;\n    pud = _7398;\n    if (((_7392 <= 0.0) && (_7395 <= 0.0)) && (_7398 <= 0.0))\n    {\n        return;\n    }\n    vec3 _7413 = s.normal;\n    float _7417 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_7413).y);\n    float _7420 = s.metallic;\n    float _7422 = 1.0 - clamp(_7420, 0.0, 1.0);\n    float _7426 = 1.0 - _7417;\n    float _7427 = wet * _7426;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7427) * _7422));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _7427);\n    float _7450 = (0.300000011920928955078125 * _7427) * _7422;\n    if (_7450 > s.clearcoat)\n    {\n        s.clearcoat = _7450;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7463;\n    if (pud > 0.0)\n    {\n        _7463 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7463 = 0.0;\n    }\n    if (_7463 > 0.0)\n    {\n        vec2 _7481 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _7481 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_7481 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7515 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7463) * _7426;\n        if (_7515 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_7515));\n            float _7530 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_7530 > 0.0)\n            {\n                vec2 param_5 = _7481;\n                float param_6 = _7530;\n                float param_7 = fa_footprint;\n                vec2 _7542 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_7542.x, 0.0, _7542.y) * _7515);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7515));\n            s.metallic *= (1.0 - _7515);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7515);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7515);\n            s.clearcoat = max(s.clearcoat, _7515);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_7417 * 0.949999988079071044921875));\n    s.metallic *= _7426;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7417);\n    s.clearcoat *= _7426;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _7631 = float(3 << rootLevel);\n    float span = _7631;\n    vec3 _7637 = floor(rel / vec3(_7631));\n    bool _7640 = any(lessThan(_7637, vec3(0.0)));\n    bool _7648;\n    if (!_7640)\n    {\n        _7648 = any(greaterThanEqual(_7637, dims));\n    }\n    else\n    {\n        _7648 = _7640;\n    }\n    if (_7648)\n    {\n        return 0;\n    }\n    int _7668 = int((_7637.x + (dims.x * (_7637.y + (dims.y * _7637.z)))) + 0.5);\n    int param = base + (_7668 / 4);\n    int code = int(fa_light_texel(param)[_7668 & 3]);\n    vec3 org = _7637 * span;\n    int _7686 = rootLevel + 2;\n    for (int k = 0; (k < _7686) && (code > 0); k++)\n    {\n        float _7699 = span;\n        float _7700 = _7699 * 0.5;\n        span = _7700;\n        vec3 _7702 = org;\n        vec3 _7707 = step(_7702 + vec3(_7700), rel);\n        org = _7702 + (_7707 * _7700);\n        int _7725 = int(((_7707.x + (2.0 * _7707.y)) + (4.0 * _7707.z)) + 0.5);\n        int param_1 = (base + code) + (_7725 / 4);\n        code = int(fa_light_texel(param_1)[_7725 & 3]);\n    }\n    int _7742;\n    if (code < 0)\n    {\n        _7742 = -code;\n    }\n    else\n    {\n        _7742 = 0;\n    }\n    return _7742;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5436 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5439 = _5436.x;\n    float _5441 = _5436.z;\n    vec2 e = vec2(_5439, _5441);\n    if (_5436.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5441)) * ((_5439 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5439)) * ((_5441 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _7757 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _7765 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _7773 = fa_light_texel(param_2);\n    float _7777 = max(_7757.w, 9.9999997473787516355514526367188e-05);\n    vec3 _7785 = (fa_world_pos - _7757.xyz) / vec3(_7777);\n    int _7792 = region + int(_7773.x + 0.5);\n    int param_3 = _7792;\n    vec3 param_4 = _7785;\n    vec3 param_5 = _7765.xyz;\n    int param_6 = int(_7765.w + 0.5);\n    int _7806 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_7806 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _7821 = _7785 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _7825 = _7792 + _7806;\n    int param_7 = _7825;\n    vec4 _7827 = fa_light_texel(param_7);\n    bool _7831 = _7827.x < 0.0;\n    int _7834;\n    if (_7831)\n    {\n        _7834 = min(int(_7827.y + 0.5), 8);\n    }\n    else\n    {\n        _7834 = 1;\n    }\n    float _7848 = 0.3257350027561187744140625 * n.y;\n    float _7852 = 0.3257350027561187744140625 * n.z;\n    float _7856 = 0.3257350027561187744140625 * n.x;\n    float _7863 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7870 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7879 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7886 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7899 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _7909 = 8 + int(_7773.w);\n    int _7921;\n    float _8078;\n    float _8091;\n    float _8105;\n    for (int i = 0; i < _7834; i++)\n    {\n        if (_7831)\n        {\n            int param_8 = (_7825 + 1) + (i / 4);\n            _7921 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _7921 = _7806;\n        }\n        vec4 brick = _7827;\n        if (_7831)\n        {\n            int param_9 = _7792 + _7921;\n            brick = fa_light_texel(param_9);\n        }\n        int _7954 = int(brick.x + 0.5);\n        int _7957 = _7954 & 15;\n        float _7961 = float(1 << _7957);\n        bool _7964 = !_7831;\n        bool _7970;\n        if (_7964)\n        {\n            _7970 = (_7954 & 16) != 0;\n        }\n        else\n        {\n            _7970 = _7964;\n        }\n        bool _7974 = (_7954 & 32) != 0;\n        vec3 spot = _7785;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_7831)\n        {\n            vec3 _7983 = spot;\n            vec3 _7992 = clamp(_7983, brick.yzw, brick.yzw + vec3(3.0 * _7961));\n            float _7999 = 1.0 - (length(_7983 - _7992) / _7961);\n            within = _7999;\n            spot = _7992;\n            if (!(_7999 > 0.0))\n            {\n                continue;\n            }\n            float _8009 = 1.0 - within;\n            pull = within / max(_8009 * _8009, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _7777 * _7961;\n            info.x = float(_7957);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _8036 = (spot - brick.yzw) / vec3(_7961);\n        vec3 _8039 = floor(_8036);\n        vec3 _8041 = clamp(_8039, vec3(0.0), vec3(2.0));\n        vec3 _8046 = clamp(_8036 - _8041, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _7909; k++)\n        {\n            float _8064 = float(k & 1);\n            float _8068 = float((k >> 1) & 1);\n            float _8072 = float((k >> 2) & 1);\n            if (_8064 > 0.5)\n            {\n                _8078 = _8046.x;\n            }\n            else\n            {\n                _8078 = 1.0 - _8046.x;\n            }\n            if (_8068 > 0.5)\n            {\n                _8091 = _8046.y;\n            }\n            else\n            {\n                _8091 = 1.0 - _8046.y;\n            }\n            if (_8072 > 0.5)\n            {\n                _8105 = _8046.z;\n            }\n            else\n            {\n                _8105 = 1.0 - _8046.z;\n            }\n            float w = (_8078 * _8091) * _8105;\n            vec3 _8119 = _8041 + vec3(_8064, _8068, _8072);\n            int _8132 = int(((_8119.x + (4.0 * _8119.y)) + (16.0 * _8119.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_7792 + _7921) + 1) + (_8132 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _8152 = int(blocks[_8132 & 3]);\n            if (_8152 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_8152 < 0))\n            {\n                continue;\n            }\n            vec2 _8180 = vec2(float(_8152 % 102) * 10.0, 1024.0 + (float(_8152 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_7974)\n            {\n                vec2 param_11 = _8180 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _8206 = ((_7821 - (brick.yzw + (_8119 * _7961))) * _7777) - moved;\n            float _8209 = length(_8206);\n            if (_8209 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _8218 = _8206 / vec3(_8209);\n                float _8225 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_8218, n)) * 0.5);\n                w *= (_8225 * _8225);\n                if (!_7970)\n                {\n                    vec3 param_12 = _8218;\n                    vec2 param_13 = (_8180 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _8247 = fa_gi_fetch(param_13);\n                    float _8254 = min(_8209 / _7773.y, 1.0);\n                    float _8257 = _8247.x;\n                    if (_8254 > _8257)\n                    {\n                        float _8270 = max(_8247.y - (_8257 * _8257), 0.0);\n                        float _8275 = _8254 - _8257;\n                        float _8284 = _8270 / max(_8270 + (_8275 * _8275), 9.9999999600419720025001879548654e-13);\n                        w *= ((_8284 * _8284) * _8284);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _8180 + vec2(0.5, 10.5);\n            vec4 _8305 = fa_gi_fetch(param_14);\n            vec2 param_15 = _8180 + vec2(1.5, 10.5);\n            vec4 _8311 = fa_gi_fetch(param_15);\n            vec2 param_16 = _8180 + vec2(2.5, 10.5);\n            vec4 _8317 = fa_gi_fetch(param_16);\n            vec2 param_17 = _8180 + vec2(3.5, 10.5);\n            vec4 _8323 = fa_gi_fetch(param_17);\n            vec2 param_18 = _8180 + vec2(4.5, 10.5);\n            vec4 _8329 = fa_gi_fetch(param_18);\n            vec2 param_19 = _8180 + vec2(5.5, 10.5);\n            vec4 _8336 = fa_gi_fetch(param_19);\n            vec2 param_20 = _8180 + vec2(6.5, 10.5);\n            here += ((((((((((_8305.xyz * 0.2820948064327239990234375) + (vec3(_8305.w, _8311.xy) * _7848)) + (vec3(_8311.zw, _8317.x) * _7852)) + (_8317.yzw * _7856)) + (_8323.xyz * _7863)) + (vec3(_8323.w, _8329.xy) * _7870)) + (vec3(_8329.zw, _8336.x) * _7879)) + (_8336.yzw * _7886)) + (fa_gi_fetch(param_20).xyz * _7899)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _8429 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_8429 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_8429 / total));\n        weights += _8429;\n        if (_7964 || (_8429 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_8039, vec3(1.0)), 2.0);\n        }\n        if (_7831 && (_8429 > strongest))\n        {\n            strongest = _8429;\n            spacing = _7777 * _7961;\n            info.x = float(_7957);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _7773.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _8503 = !moving;\n    bool _8510;\n    if (_8503)\n    {\n        _8510 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _8510 = _8503;\n    }\n    if (_8510)\n    {\n        return;\n    }\n    vec4 _8515 = slot;\n    float _8517 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _8515;\n    spacing = _8517;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _8526 = left * layer.w;\n    bool _8529 = !(left > 0.001000000047497451305389404296875);\n    bool _8536;\n    if (!_8529)\n    {\n        _8536 = !(_8526 > 0.0);\n    }\n    else\n    {\n        _8536 = _8529;\n    }\n    if (_8536)\n    {\n        return;\n    }\n    acc += (layer.xyz * _8526);\n    left -= _8526;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _8554 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _8559 = int(fa_mesh_fs_params[53].z + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _8559) && (i < 8); i++)\n    {\n        int param = _8554;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _8602 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _8602;\n        if (!(_8602.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_8559 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_param_color(vec3 c)\n{\n    vec3 _525 = max(c, vec3(0.0));\n    vec3 _545 = mix(pow((_525 + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), _525 * vec3(0.077399380505084991455078125), step(_525, vec3(0.040449999272823333740234375)));\n    bvec3 _559 = bvec3(fa_mesh_fs_params[54].z > 0.5);\n    return vec3(_559.x ? _545.x : c.x, _559.y ? _545.y : c.y, _559.z ? _545.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5956;\n    if (fa_lm.z > 0.5)\n    {\n        _5956 = 0.0;\n    }\n    else\n    {\n        _5956 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _5969 = _5956 < 1.0;\n    bool _5975;\n    if (_5969)\n    {\n        int param = li;\n        _5975 = fa_light_baked(param);\n    }\n    else\n    {\n        _5975 = _5969;\n    }\n    return _5975 ? _5956 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _853 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _866 = (c - (ru * hx)) - p;\n        vec3 _872 = ru * (2.0 * hx);\n        float _878 = max(dot(_872, _872), 9.9999999392252902907785028219223e-09);\n        float _882 = dot(_866, _872);\n        float t = clamp((-_882) / _878, 0.0, 1.0);\n        if (_853)\n        {\n            float _897 = dot(r, _872);\n            float _903 = _878 - (_897 * _897);\n            if (abs(_903) > (9.9999997473787516355514526367188e-06 * _878))\n            {\n                t = clamp(((dot(r, _866) * _897) - _882) / _903, 0.0, 1.0);\n            }\n        }\n        return (p + _866) + (_872 * t);\n    }\n    vec3 q = p;\n    float _935 = dot(r, axis);\n    bool _943;\n    if (_853)\n    {\n        _943 = abs(_935) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _943 = _853;\n    }\n    if (_943)\n    {\n        float _953 = dot(c - p, axis) / _935;\n        if (_953 > 0.0)\n        {\n            q = p + (r * _953);\n        }\n    }\n    vec3 _966 = q - c;\n    vec2 xy = vec2(dot(_966, ru), dot(_966, uu));\n    if (shape > 0.5)\n    {\n        float _981 = length(xy);\n        if (_981 > hx)\n        {\n            xy *= (hx / _981);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _773 = dot(d, right);\n    float _777 = dot(d, up);\n    float _788;\n    if (((_773 * _773) + (_777 * _777)) > 1.0000000133514319600180897396058e-10)\n    {\n        _788 = atan(_777, _773) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _788 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_788 - floor(_788)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _565 = abs(d);\n    float _567 = _565.x;\n    float _569 = _565.y;\n    bool _570 = _567 >= _569;\n    bool _578;\n    if (_570)\n    {\n        _578 = _567 >= _565.z;\n    }\n    else\n    {\n        _578 = _570;\n    }\n    int _579;\n    if (_578)\n    {\n        _579 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _593;\n        if (_569 >= _565.z)\n        {\n            _593 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _593 = (d.z > 0.0) ? 4 : 5;\n        }\n        _579 = _593;\n    }\n    return _579;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1019 = fa_light_base(param);\n    bool _1023 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1019;\n    vec4 _1027 = fa_light_texel(param_1);\n    int param_2 = _1019 + 1;\n    vec4 _1032 = fa_light_texel(param_2);\n    float _1035 = _1032.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1045 = _1023 && (_1035 > 2.5);\n    fa_light_is_area = _1045;\n    bool _1047 = _1035 < 0.5;\n    vec3 l;\n    if (_1047)\n    {\n        l = normalize(_1027.xyz);\n        if (_1023)\n        {\n            int param_3 = _1019 + 6;\n            vec4 _1061 = fa_light_texel(param_3);\n            if (_1061.z > 0.5)\n            {\n                int param_4 = _1019 + 4;\n                vec4 _1071 = fa_light_texel(param_4);\n                int param_5 = _1019 + 5;\n                vec4 _1076 = fa_light_texel(param_5);\n                vec2 param_6 = _1061.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1071.xyz) * _1071.w, (-dot(world_pos, _1076.xyz)) * _1076.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1106 = _1027.xyz;\n        vec3 _1108 = _1106 - world_pos;\n        vec3 to_light = _1108;\n        float _1111 = length(_1108);\n        float reach = _1111;\n        bool front = true;\n        if (_1045)\n        {\n            int param_8 = _1019 + 7;\n            reach = max(_1111 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1019 + 4;\n            vec4 _1135 = fa_light_texel(param_9);\n            int param_10 = _1019 + 5;\n            vec4 _1140 = fa_light_texel(param_10);\n            int param_11 = _1019 + 6;\n            vec4 _1145 = fa_light_texel(param_11);\n            float _1146 = _1145.w;\n            int param_12 = _1019 + 2;\n            vec3 _1153 = normalize(fa_light_texel(param_12).xyz);\n            bool _1155 = _1146 > 1.5;\n            bool _1163;\n            if (!_1155)\n            {\n                _1163 = dot(_1153, to_light) < 0.0;\n            }\n            else\n            {\n                _1163 = _1155;\n            }\n            front = _1163;\n            vec3 r = vec3(0.0);\n            bool _1169 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1180;\n            if (_1169)\n            {\n                _1180 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1180 = _1169;\n            }\n            vec4 _1181;\n            if (_1180)\n            {\n                _1181 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1181 = fa_mesh_fs_params[0];\n            }\n            vec3 _1194 = _1181.xyz - world_pos;\n            bool _1198 = dot(n, n) > 0.5;\n            bool _1206;\n            if (_1198)\n            {\n                _1206 = dot(_1194, _1194) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1206 = _1198;\n            }\n            if (_1206)\n            {\n                r = reflect(-normalize(_1194), normalize(n));\n            }\n            vec3 param_13 = _1106;\n            vec3 param_14 = _1153;\n            vec3 param_15 = _1135.xyz;\n            vec3 param_16 = _1140.xyz;\n            float param_17 = _1135.w;\n            float param_18 = _1140.w;\n            float param_19 = _1146;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1242 = length(to_light);\n        dist = _1242;\n        l = to_light / vec3(max(_1242, 9.9999997473787516355514526367188e-05));\n        float _1256 = reach / max(_1027.w, 0.001000000047497451305389404296875);\n        float _1262 = clamp(1.0 - (_1256 * _1256), 0.0, 1.0);\n        float _1264;\n        if (front)\n        {\n            _1264 = _1262 * _1262;\n        }\n        else\n        {\n            _1264 = 0.0;\n        }\n        atten = _1264;\n        bool _1275 = _1035 < 2.5;\n        if ((_1035 > 1.5) && _1275)\n        {\n            int param_22 = _1019 + 2;\n            vec4 _1283 = fa_light_texel(param_22);\n            float _1293 = _1283.w;\n            int param_23 = _1019 + 3;\n            vec4 _1298 = fa_light_texel(param_23);\n            float _1299 = _1298.x;\n            float cos_inner = _1299;\n            if (_1299 > 1.5)\n            {\n                cos_inner = mix(_1293, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1293, cos_inner, dot(-l, normalize(_1283.xyz)));\n        }\n        if (_1023 && (_1035 < 1.5))\n        {\n            int param_24 = _1019 + 6;\n            vec4 _1323 = fa_light_texel(param_24);\n            if (_1323.z > 0.5)\n            {\n                vec3 _1331 = -to_light;\n                int param_25 = _1019 + 4;\n                int param_26 = _1019 + 5;\n                vec3 _1345 = fa_light_texel(param_25).xyz;\n                vec3 _1349 = fa_light_texel(param_26).xyz;\n                vec3 _1358 = vec3(dot(_1331, _1345), dot(_1331, _1349), dot(_1331, cross(_1345, _1349)));\n                vec3 param_27 = _1358;\n                int _1362 = fa_cube_face(param_27);\n                int param_28 = _1362;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1389 = vec2(dot(_1358, cross(param_29, param_30)), dot(_1358, param_30)) / vec2(max(dot(_1358, param_29), 9.9999997473787516355514526367188e-05));\n                int _1393 = _1362 / 3;\n                vec2 param_31 = _1323.xy + (vec2(float(_1362 - (_1393 * 3)), float(_1393)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1389.x), 0.5 - (0.5 * _1389.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1019 + 7;\n            vec4 _1423 = fa_light_texel(param_33);\n            if (_1423.z > 0.5)\n            {\n                int param_34 = _1019 + 2;\n                int param_35 = _1019 + 4;\n                int param_36 = _1019 + 5;\n                vec2 param_37 = _1423.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1023 && _1275)\n            {\n                int param_42 = _1019 + 6;\n                vec4 _1470 = fa_light_texel(param_42);\n                int param_43 = _1019 + 7;\n                vec4 _1475 = fa_light_texel(param_43);\n                bool _1478 = _1470.z > 0.5;\n                bool _1485;\n                if (!_1478)\n                {\n                    _1485 = _1475.z > 0.5;\n                }\n                else\n                {\n                    _1485 = _1478;\n                }\n                if (_1485)\n                {\n                    int param_44 = _1019 + 2;\n                    vec4 _1492 = fa_light_texel(param_44);\n                    vec3 _1496 = normalize(_1492.xyz);\n                    int param_45 = _1019 + 4;\n                    vec4 _1501 = fa_light_texel(param_45);\n                    int param_46 = _1019 + 5;\n                    vec4 _1506 = fa_light_texel(param_46);\n                    if (_1478)\n                    {\n                        vec3 _1514 = -to_light;\n                        float _1521 = _1492.w;\n                        float _1537 = 0.5 / max(dot(_1514, _1496) * (sqrt(max(1.0 - (_1521 * _1521), 0.0)) / max(_1521, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1470.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1514, _1501.xyz) * _1537), 0.5 - (dot(_1514, _1506.xyz) * _1537));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1475.z > 0.5)\n                    {\n                        vec2 param_49 = _1475.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1496;\n                        vec3 param_52 = _1501.xyz;\n                        vec3 param_53 = _1506.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _9676 = _1032.xyz * atten;\n    if (_1023)\n    {\n        _9676 *= fa_light_tint;\n    }\n    int _1606;\n    if (_1047)\n    {\n        _1606 = 0;\n    }\n    else\n    {\n        _1606 = ((_1035 > 1.5) && (_1035 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _9676, atten, 1.0, dist, _1606);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _6045 = n < 0;\n    bool _6052;\n    if (!_6045)\n    {\n        _6052 = n >= fa_light_count();\n    }\n    else\n    {\n        _6052 = _6045;\n    }\n    if (_6052)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _6060 = fa_cl_light(param);\n    int param_1 = _6060;\n    float _6064 = fa_baked_keep(param_1);\n    if (_6064 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _6060;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _6080 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_6080.direction, _6080.color * _6064, _6080.attenuation * _6064, _6080.shadow, _6080._distance, _6080.type);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4959 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4962 = _4959.w > 0.5;\n    bool _4972;\n    if (_4962)\n    {\n        _4972 = abs(d - _4959.x) <= tol;\n    }\n    else\n    {\n        _4972 = _4962;\n    }\n    if (_4972)\n    {\n        best = min(best, mod(floor(_4959.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3190 = int(face.y + 0.5);\n    int _3201 = 32 >> _3190;\n    int _3204 = 32 >> ((want < _3190) ? _3190 : want);\n    int n = _3204;\n    vec2 _3216 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3228 = ivec2(clamp(floor(_3216 * float(_3204)), vec2(0.0), vec2(float(_3204 - 1))));\n    ivec2 page = _3228;\n    int _3246 = (((((_3201 * _3201) - (_3204 * _3204)) * 4) / 3) + (_3228.y * _3204)) + _3228.x;\n    int param = int(face.x + 0.5) + (_3246 >> 2);\n    vec4 _3256 = fa_light_texel(param);\n    int _3259 = _3246 & 3;\n    float _3263;\n    if (_3259 == 0)\n    {\n        _3263 = _3256.x;\n    }\n    else\n    {\n        float _3271;\n        if (_3259 == 1)\n        {\n            _3271 = _3256.y;\n        }\n        else\n        {\n            float _3279;\n            if (_3259 == 2)\n            {\n                _3279 = _3256.z;\n            }\n            else\n            {\n                _3279 = _3256.w;\n            }\n            _3271 = _3279;\n        }\n        _3263 = _3271;\n    }\n    if (_3263 < 0.5)\n    {\n        return -1;\n    }\n    int _3298 = int(_3263 + 0.5);\n    int _3302 = (_3298 >> 14) & 15;\n    int _3304 = 32 >> _3302;\n    n = _3304;\n    float _3307 = float(_3304);\n    page = ivec2(clamp(floor(_3216 * _3307), vec2(0.0), vec2(float(_3304 - 1))));\n    int _3319 = (_3298 & 16383) - 1;\n    int _3324 = int(fa_shadows[44].w + 0.5);\n    float _3335 = ((2.0 * face.z) * q.z) / (_3307 * 128.0);\n    float _3340;\n    if (biases.y > 0.0)\n    {\n        _3340 = biases.y;\n    }\n    else\n    {\n        _3340 = 1.5 * _3335;\n    }\n    vec3 _3354 = q + (dq * _3340);\n    float _3362 = _3354.z;\n    int _3382 = _3319 / _3324;\n    vec2 _3392 = vec2(float(_3319 - (_3382 * _3324)), float(_3382)) * 136.0;\n    uv = ((_3392 + vec2(4.0)) + clamp(((((_3354.xy / vec2((2.0 * face.z) * max(_3362, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3392 + vec2(0.5)) / fa_shadows[46].xy, (_3392 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3422;\n    if (biases.x > 0.0)\n    {\n        _3422 = biases.x;\n    }\n    else\n    {\n        _3422 = 1.5 * _3335;\n    }\n    z = vec4(_3362 - (_3422 * (1.0 + (0.5 * biases.z))), _3335, (_3335 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3298 >> 18);\n    return _3302;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2402 = fa_shadow_depth(param, param_1);\n    float _2406;\n    if (conv.x < 0.5)\n    {\n        _2406 = _2402;\n    }\n    else\n    {\n        _2406 = (conv.y * conv.z) / (conv.z - (_2402 * (conv.z - conv.y)));\n    }\n    return _2406;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2304;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2304 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2304 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2304, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2452 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2458 = vec2(cos(_2452), sin(_2452));\n    vec2 dir = _2458;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2467;\n        if (k < 0.0)\n        {\n            _2467 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2467 = k;\n        }\n        float _2490 = clamp((_2467 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2508 = sqrt((float(i) + 0.5) * 0.0625) * _2490;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2508));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2522 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2522 < (zr - (_2508 * plane)))\n            {\n                sum += _2522;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2550 = sum / cnt;\n        float _2560;\n        if (k < 0.0)\n        {\n            _2560 = (-k) / max(_2550, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2560 = k;\n        }\n        fa_shadow_want = ((max(zr - _2550, 0.0) * unit) * _2560) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2458;\n    }\n    float lit = 0.0;\n    int _2594 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2594; i_1++)\n    {\n        float _2613 = sqrt((float(i_1) + 0.5) / float(_2594)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2613));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2613 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2594);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3456 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3463;\n    if (!_3456)\n    {\n        _3463 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3463 = _3456;\n    }\n    if (_3463)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3476 = fa_light_texel(param);\n    float _3477 = _3476.x;\n    if (_3477 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3486 = int(_3477 + 0.5);\n    int param_1 = _3486;\n    vec4 _3490 = fa_light_texel(param_1);\n    int param_2 = _3486 + 1;\n    vec4 _3495 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3498 = _3490.y;\n    if (_3498 > 0.0)\n    {\n        float _3515 = 1.0 - smoothstep(0.75 * _3498, _3498, length(world - fa_shadows[27].xyz));\n        fade = _3515;\n        if (_3515 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3523 = _3490.x;\n    bool _3524 = _3523 > 2.5;\n    int face = 0;\n    bool _3528 = _3523 > 3.5;\n    bool _3540;\n    if (!_3528)\n    {\n        bool _3533 = !_3524;\n        bool _3539;\n        if (_3533)\n        {\n            _3539 = _3523 > 1.5;\n        }\n        else\n        {\n            _3539 = _3533;\n        }\n        _3540 = _3539;\n    }\n    else\n    {\n        _3540 = _3528;\n    }\n    if (_3540)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3554 = clamp(dot(n, l), 0.0, 1.0);\n    float _3560 = sqrt(1.0 - (_3554 * _3554));\n    int _3565 = int(_3490.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3524)\n    {\n        int param_4 = _3486 + 2;\n        vec4 _3584 = fa_light_texel(param_4);\n        int param_5 = (_3486 + 3) + face;\n        vec4 _3591 = fa_light_texel(param_5);\n        if (_3591.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3602 = world - lpos;\n        vec3 axis;\n        if (_3528)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3602;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3560;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3486 + 4;\n            vec3 _3632 = fa_light_texel(param_12).xyz;\n            int param_13 = _3486 + 5;\n            vec3 _3638 = fa_light_texel(param_13).xyz;\n            int param_14 = _3486 + 6;\n            vec3 _3644 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3602, _3632), dot(_3602, _3638), dot(_3602, _3644));\n            vec3 _3664 = vec3(dot(n, _3632), dot(n, _3638), dot(n, _3644));\n            axis = _3664;\n            dq = _3664 * _3560;\n        }\n        planes = _3584.xy;\n        bool _3674 = q.z < _3584.x;\n        bool _3683;\n        if (!_3674)\n        {\n            _3683 = q.z > planes.y;\n        }\n        else\n        {\n            _3683 = _3674;\n        }\n        bool _3696;\n        if (!_3683)\n        {\n            _3696 = abs(q.x) > (_3584.w * q.z);\n        }\n        else\n        {\n            _3696 = _3683;\n        }\n        bool _3709;\n        if (!_3696)\n        {\n            _3709 = abs(q.y) > (_3584.w * q.z);\n        }\n        else\n        {\n            _3709 = _3696;\n        }\n        if (_3709)\n        {\n            return 1.0;\n        }\n        float _3716 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3495.xy, min(sqrt(1.0 - (_3716 * _3716)) / max(abs(dot(n, _3602)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3591.xy, _3584.w, 0.0);\n        int _3789 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3584.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3495.z)), int(_3591.z + 0.5), 5);\n        own = _3789;\n        bool _3794 = (_3565 == 2) && (_3789 < 5);\n        wide = _3794;\n        tries = _3794 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3803 = (_3486 + 2) + (face * 6);\n        int param_15 = _3803;\n        int param_16 = _3803 + 1;\n        int param_17 = _3803 + 3;\n        vec4 _3817 = fa_light_texel(param_17);\n        int param_18 = _3803 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3803 + 5;\n        vec4 _3826 = fa_light_texel(param_19);\n        float _3838 = _3826.x * max(dot(_3817, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3855 = clamp(dot(n, _3817.xyz), -1.0, 1.0);\n        float _3874 = min(sqrt(1.0 - (_3855 * _3855)) / max(abs(dot(n, world - lpos)) / max(dot(_3817, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3877 = _3495.y;\n        float _3879;\n        if (_3877 > 0.0)\n        {\n            _3879 = _3877;\n        }\n        else\n        {\n            _3879 = 1.5 * _3838;\n        }\n        vec4 _3899 = vec4(world + (n * (_3879 * _3560)), 1.0);\n        float _3903 = dot(_3817, _3899);\n        if (_3903 < _3826.y)\n        {\n            return 1.0;\n        }\n        vec2 _3920 = vec2(dot(fa_light_texel(param_15), _3899), dot(fa_light_texel(param_16), _3899)) / vec2(_3903);\n        uv = _3920;\n        bool _3925 = _3920.x < rect.x;\n        bool _3934;\n        if (!_3925)\n        {\n            _3934 = uv.x > rect.z;\n        }\n        else\n        {\n            _3934 = _3925;\n        }\n        bool _3943;\n        if (!_3934)\n        {\n            _3943 = uv.y < rect.y;\n        }\n        else\n        {\n            _3943 = _3934;\n        }\n        bool _3952;\n        if (!_3943)\n        {\n            _3952 = uv.y > rect.w;\n        }\n        else\n        {\n            _3952 = _3943;\n        }\n        if (_3952)\n        {\n            return 1.0;\n        }\n        float _3958 = _3495.x;\n        float _3960;\n        if (_3958 > 0.0)\n        {\n            _3960 = _3958;\n        }\n        else\n        {\n            _3960 = 1.5 * _3838;\n        }\n        z = vec4(_3903 - (_3960 * (1.0 + (0.5 * _3874))), _3838, (_3838 * min(_3874, 3.0)) * 0.5, 0.0);\n        planes = _3826.yz;\n    }\n    float s = -1.0;\n    int _4000;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4032;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3524)\n        {\n            if (wide)\n            {\n                _4000 = min((own + 2), 5);\n            }\n            else\n            {\n                _4000 = own;\n            }\n            int param_20 = _4000;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4021 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4021;\n            if (_4021 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4032 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4032 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3565;\n        float param_37 = _3490.w;\n        float param_38 = _4032;\n        float _4075 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4075 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4075;\n        if (_3524)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4095;\n    if (s < 0.0)\n    {\n        _4095 = 1.0;\n    }\n    else\n    {\n        _4095 = mix(1.0, s, fade);\n    }\n    return _4095;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4992 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4998;\n    if (_4992)\n    {\n        _4998 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4998 = _4992;\n    }\n    bool _5004;\n    if (_4998)\n    {\n        _5004 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5004 = _4998;\n    }\n    if (_5004)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5016 = fa_light_texel(param);\n        float _5017 = _5016.z;\n        if (_5017 > 0.5)\n        {\n            traced = true;\n            float _5030 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5036 = ((0.00200000009499490261077880859375 * _5030) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5042 = vec4(world, 1.0);\n            float _5047 = dot(fa_mesh_fs_params[28], _5042);\n            if (_5047 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5064 = vec2(dot(fa_mesh_fs_params[26], _5042), dot(fa_mesh_fs_params[27], _5042)) / vec2(_5047);\n                float _5069 = (_5064.x * 0.5) + 0.5;\n                float _5073;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5073 = (_5064.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5073 = 0.5 - (_5064.y * 0.5);\n                }\n                bool _5089 = _5069 >= 0.0;\n                bool _5095;\n                if (_5089)\n                {\n                    _5095 = _5069 < 1.0;\n                }\n                else\n                {\n                    _5095 = _5089;\n                }\n                bool _5101;\n                if (_5095)\n                {\n                    _5101 = _5073 >= 0.0;\n                }\n                else\n                {\n                    _5101 = _5095;\n                }\n                bool _5107;\n                if (_5101)\n                {\n                    _5107 = _5073 < 1.0;\n                }\n                else\n                {\n                    _5107 = _5101;\n                }\n                if (_5107)\n                {\n                    ivec2 _5114 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5125 = clamp(ivec2(vec2(_5069, _5073) * fa_mesh_fs_params[24].zw), ivec2(0), _5114 - ivec2(1));\n                    float _5129;\n                    if (_5017 < 1.5)\n                    {\n                        _5129 = 1.0;\n                    }\n                    else\n                    {\n                        _5129 = (_5017 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5144 = texelFetch(fa_screen_tex_fa_shadow_smp, _5125, 0);\n                    bool _5147 = _5144.w > 0.5;\n                    bool _5157;\n                    if (_5147)\n                    {\n                        _5157 = abs(_5030 - _5144.x) <= _5036;\n                    }\n                    else\n                    {\n                        _5157 = _5147;\n                    }\n                    if (_5157)\n                    {\n                        best = mod(floor(_5144.z / _5129), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5125 + ivec2(-1);\n                        ivec2 param_2 = _5114;\n                        float param_3 = _5030;\n                        float param_4 = _5036;\n                        float param_5 = _5129;\n                        float param_6 = best;\n                        float _5182 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5182;\n                        ivec2 param_7 = _5125 + ivec2(0, -1);\n                        ivec2 param_8 = _5114;\n                        float param_9 = _5030;\n                        float param_10 = _5036;\n                        float param_11 = _5129;\n                        float param_12 = _5182;\n                        float _5197 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5197;\n                        ivec2 param_13 = _5125 + ivec2(1, -1);\n                        ivec2 param_14 = _5114;\n                        float param_15 = _5030;\n                        float param_16 = _5036;\n                        float param_17 = _5129;\n                        float param_18 = _5197;\n                        float _5212 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5212;\n                        ivec2 param_19 = _5125 + ivec2(-1, 0);\n                        ivec2 param_20 = _5114;\n                        float param_21 = _5030;\n                        float param_22 = _5036;\n                        float param_23 = _5129;\n                        float param_24 = _5212;\n                        float _5227 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5227;\n                        ivec2 param_25 = _5125 + ivec2(1, 0);\n                        ivec2 param_26 = _5114;\n                        float param_27 = _5030;\n                        float param_28 = _5036;\n                        float param_29 = _5129;\n                        float param_30 = _5227;\n                        float _5242 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5242;\n                        ivec2 param_31 = _5125 + ivec2(-1, 1);\n                        ivec2 param_32 = _5114;\n                        float param_33 = _5030;\n                        float param_34 = _5036;\n                        float param_35 = _5129;\n                        float param_36 = _5242;\n                        float _5257 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5257;\n                        ivec2 param_37 = _5125 + ivec2(0, 1);\n                        ivec2 param_38 = _5114;\n                        float param_39 = _5030;\n                        float param_40 = _5036;\n                        float param_41 = _5129;\n                        float param_42 = _5257;\n                        float _5272 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5272;\n                        ivec2 param_43 = _5125 + ivec2(1);\n                        ivec2 param_44 = _5114;\n                        float param_45 = _5030;\n                        float param_46 = _5036;\n                        float param_47 = _5129;\n                        float param_48 = _5272;\n                        float _5287 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5287;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5290 = !traced;\n    bool _5297;\n    if (!_5290)\n    {\n        _5297 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5297 = _5290;\n    }\n    if (_5297)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5310 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5310;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2343;\n    if (i == 0)\n    {\n        _2343 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2361;\n        if (i == 1)\n        {\n            _2361 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2369;\n            if (i == 2)\n            {\n                _2369 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2369 = fa_shadows[24].w;\n            }\n            _2361 = _2369;\n        }\n        _2343 = _2361;\n    }\n    return _2343;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2659 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2664 = clamp(dot(n, l), 0.0, 1.0);\n    float _2670 = sqrt(1.0 - (_2664 * _2664));\n    float _2678 = min(_2670 / max(_2664, 0.20000000298023223876953125), 4.0);\n    float _2683;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2683 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2683 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2708 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2683 * _2670)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2708.xy;\n    z = vec4(0.0);\n    float _2716 = _2708.x;\n    bool _2719 = _2716 < rect.x;\n    bool _2728;\n    if (!_2719)\n    {\n        _2728 = _2716 > rect.z;\n    }\n    else\n    {\n        _2728 = _2719;\n    }\n    bool _2737;\n    if (!_2728)\n    {\n        _2737 = _2708.y < rect.y;\n    }\n    else\n    {\n        _2737 = _2728;\n    }\n    bool _2746;\n    if (!_2737)\n    {\n        _2746 = _2708.y > rect.w;\n    }\n    else\n    {\n        _2746 = _2737;\n    }\n    bool _2753;\n    if (!_2746)\n    {\n        _2753 = _2708.z > 1.0;\n    }\n    else\n    {\n        _2753 = _2746;\n    }\n    if (_2753)\n    {\n        return false;\n    }\n    float _2762;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2762 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2762 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2708.z - ((_2762 * (1.0 + (0.5 * _2678))) / _2659), fa_shadows[ci * 1 + 20].x, _2659, ((fa_shadows[ci * 1 + 20].x * min(_2678, 3.0)) * 0.5) / _2659);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2812 = fa_vsm_texel(param);\n    int _2815 = entry & 3;\n    float _2818;\n    if (_2815 == 0)\n    {\n        _2818 = _2812.x;\n    }\n    else\n    {\n        float _2826;\n        if (_2815 == 1)\n        {\n            _2826 = _2812.y;\n        }\n        else\n        {\n            float _2834;\n            if (_2815 == 2)\n            {\n                _2834 = _2812.z;\n            }\n            else\n            {\n                _2834 = _2812.w;\n            }\n            _2826 = _2834;\n        }\n        _2818 = _2826;\n    }\n    return _2818;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2861 = 0.125 * exp2(float(level));\n    float _2867 = exp2(float(got - level));\n    float _2890 = _2861 * _2867;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2861)) + vec2(0.5))) / vec2(_2867)) * _2890), _2890, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2909 = 0.125 * exp2(float(level));\n    vec2 _2918 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2909));\n    float _2920 = _2918.x;\n    bool _2921 = _2920 < 0.0;\n    bool _2928;\n    if (!_2921)\n    {\n        _2928 = _2918.y < 0.0;\n    }\n    else\n    {\n        _2928 = _2921;\n    }\n    bool _2935;\n    if (!_2928)\n    {\n        _2935 = _2920 >= 64.0;\n    }\n    else\n    {\n        _2935 = _2928;\n    }\n    bool _2942;\n    if (!_2935)\n    {\n        _2942 = _2918.y >= 64.0;\n    }\n    else\n    {\n        _2942 = _2935;\n    }\n    if (_2942)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2958 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2918)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2958.y * 64) + _2958.x;\n    float _2970 = fa_vsm_entry(param, param_1);\n    if (_2970 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2982 = (int(_2970 + 0.5) >> 14) & 15;\n    if (_2982 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2982;\n        vec2 param_4 = _2918;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2970);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2918 * _2909), _2909, _2970);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3019 = int(found.w + 0.5);\n    int _3027 = (_3019 & 16383) - 1;\n    int _3033 = int(fa_shadows[44].w + 0.5);\n    float _3037 = found.z * 0.0078125;\n    float _3042;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3042 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3042 = found.z * 0.01171875;\n    }\n    float _3055 = _3042 * b.z;\n    int _3081 = _3027 / _3033;\n    vec2 _3092 = vec2(float(_3027 - (_3081 * _3033)), float(_3081)) * 136.0;\n    uv = ((_3092 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3055)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3092 + vec2(0.5)) / fa_shadows[46].xy, (_3092 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3126 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3131;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3131 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3131 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3055)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3131 * (1.0 + (0.5 * b.w))) / _3126), _3037, _3126, ((_3037 * min(b.w, 3.0)) * 0.5) / _3126);\n    fa_vsm_fresh = float(_3019 >> 18);\n    return (_3019 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4115 = int(fa_shadows[25].x + 0.5);\n    if (_4115 < 1)\n    {\n        return 1.0;\n    }\n    bool _4124 = fa_shadows[29].y > 0.5;\n    float _4134 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4137;\n    if (_4124)\n    {\n        _4137 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4115 - 1;\n        _4137 = fa_shadow_split_at(param);\n    }\n    if (_4134 > _4137)\n    {\n        return 1.0;\n    }\n    int _4159 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4124)\n    {\n        int _4176 = int(fa_shadows[45].w + 0.5);\n        float _4191 = log2(max(((fa_shadows[45].x * _4134) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4196 = clamp(int(floor(_4191)), 0, _4176);\n        own = _4196;\n        if (((fa_shadows[25].y > 0.0) && (_4191 > 0.0)) && (_4196 < _4176))\n        {\n            t = clamp((fract(_4191) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4221 = (_4159 == 2) && (own < _4176);\n        wide = _4221;\n        int _4223;\n        if (_4221)\n        {\n            _4223 = min((own + 2), _4176);\n        }\n        else\n        {\n            _4223 = own;\n        }\n        m = _4223;\n        end = _4176 + 1;\n        tries = _4176 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4239 = _4115 > 1;\n        bool _4246;\n        if (_4239)\n        {\n            _4246 = _4134 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4246 = _4239;\n        }\n        if (_4246)\n        {\n            m = 1;\n        }\n        bool _4250 = _4115 > 2;\n        bool _4257;\n        if (_4250)\n        {\n            _4257 = _4134 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4257 = _4250;\n        }\n        if (_4257)\n        {\n            m = 2;\n        }\n        bool _4261 = _4115 > 3;\n        bool _4268;\n        if (_4261)\n        {\n            _4268 = _4134 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4268 = _4261;\n        }\n        if (_4268)\n        {\n            m = 3;\n        }\n        int _4272 = min(_4115, 4);\n        end = _4272;\n        tries = _4272;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4124)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4308 = clamp(dot(n, l), 0.0, 1.0);\n        float _4314 = sqrt(1.0 - (_4308 * _4308));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4314, min(_4314 / max(_4308, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4407;\n    int _4478;\n    float _4506;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4124)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4361 = fa_vsm_page_at(param_1, param_2);\n            float _4363 = _4361.w;\n            bool _4364 = _4363 >= 0.0;\n            has = _4364;\n            none = (_4363 > (-1.5)) && (!_4364);\n            if (_4364)\n            {\n                vec4 param_3 = _4361;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4384 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4384;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4400 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4400;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4407 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4407 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4159;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4407;\n            float _4449 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4449;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4478 = end;\n            }\n            else\n            {\n                _4478 = m + 1;\n            }\n            m = _4478;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4124)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4506 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4506 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4525 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4506, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4134 - (fa_shadow_split_at(param_29) - _4525)) / _4525, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4124)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4124)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4574 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4134 - (fa_shadows[24].x - _4574)) / _4574, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4595;\n        if ((found + 1) < _4115)\n        {\n            _4595 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4595 = 1.0;\n        }\n        s = mix(s, _4595, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4766 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4772;\n    if (_4766)\n    {\n        _4772 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4772 = _4766;\n    }\n    if (_4772)\n    {\n        float _4786 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4794 = vec4(fa_world_pos, 1.0);\n        float _4800 = dot(fa_mesh_fs_params[28], _4794);\n        if (_4800 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4819 = vec2(dot(fa_mesh_fs_params[26], _4794), dot(fa_mesh_fs_params[27], _4794)) / vec2(_4800);\n            float _4824 = (_4819.x * 0.5) + 0.5;\n            float _4828;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4828 = (_4819.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4828 = 0.5 - (_4819.y * 0.5);\n            }\n            bool _4844 = _4824 >= 0.0;\n            bool _4850;\n            if (_4844)\n            {\n                _4850 = _4824 < 1.0;\n            }\n            else\n            {\n                _4850 = _4844;\n            }\n            bool _4856;\n            if (_4850)\n            {\n                _4856 = _4828 >= 0.0;\n            }\n            else\n            {\n                _4856 = _4850;\n            }\n            bool _4862;\n            if (_4856)\n            {\n                _4862 = _4828 < 1.0;\n            }\n            else\n            {\n                _4862 = _4856;\n            }\n            if (_4862)\n            {\n                vec4 _4887 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4824, _4828) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4890 = _4887.w > 0.5;\n                bool _4906;\n                if (_4890)\n                {\n                    _4906 = abs(_4786 - _4887.x) <= (((0.00200000009499490261077880859375 * _4786) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4906 = _4890;\n                }\n                if (_4906)\n                {\n                    rt_hit = true;\n                    rt_vis = _4887.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4913 = !rt_hit;\n    bool _4920;\n    if (!_4913)\n    {\n        _4920 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4920 = _4913;\n    }\n    if (_4920)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4929 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4929;\n    }\n    if (rt_hit)\n    {\n        float _4936;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4936 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4936 = rt_vis;\n        }\n        return _4936;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5682 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5689;\n    if (!_5682)\n    {\n        _5689 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5689 = _5682;\n    }\n    if (_5689)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5702 = fa_light_texel(param);\n    float _5703 = _5702.y;\n    float len = _5703;\n    if (_5703 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5713 = fa_mesh_fs_params[65].x > 0.0;\n    bool _5721;\n    if (_5713)\n    {\n        _5721 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _5721 = _5713;\n    }\n    vec4 _5722;\n    if (_5721)\n    {\n        _5722 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _5722 = fa_mesh_fs_params[0];\n    }\n    float _5733 = length(world - _5722.xyz);\n    float _5742 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5733);\n    if (_5742 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5748 = len;\n    float _5751 = min(_5748, 0.89999997615814208984375 * dist);\n    len = _5751;\n    float _5757 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5733);\n    float _5762 = _5757 + (0.5 * _5751);\n    vec3 _5768 = world + (gn * _5757);\n    float _5770 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5831;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5785 = (float(k) + _5770) * 0.083333335816860198974609375;\n        vec3 _5793 = _5768 + (l * (_5785 * len));\n        vec4 _5799 = vec4(_5793, 1.0);\n        float _5804 = dot(fa_mesh_fs_params[28], _5799);\n        if (_5804 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5822 = vec2(dot(fa_mesh_fs_params[26], _5799), dot(fa_mesh_fs_params[27], _5799)) / vec2(_5804);\n        float _5826 = _5822.x * 0.5;\n        float _5827 = _5826 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5831 = (_5822.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5831 = 0.5 - (_5822.y * 0.5);\n        }\n        bool _5847 = _5827 < 0.0;\n        bool _5854;\n        if (!_5847)\n        {\n            _5854 = _5827 >= 1.0;\n        }\n        else\n        {\n            _5854 = _5847;\n        }\n        bool _5861;\n        if (!_5854)\n        {\n            _5861 = _5831 < 0.0;\n        }\n        else\n        {\n            _5861 = _5854;\n        }\n        bool _5868;\n        if (!_5861)\n        {\n            _5868 = _5831 >= 1.0;\n        }\n        else\n        {\n            _5868 = _5861;\n        }\n        if (_5868)\n        {\n            break;\n        }\n        vec4 _5892 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5827, _5831) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5892.w < 0.5)\n        {\n            continue;\n        }\n        float _5910 = (dot(fa_mesh_fs_params[29].xyz, _5793) + fa_mesh_fs_params[29].w) - _5892.x;\n        if ((_5910 > _5757) && (_5910 < _5762))\n        {\n            occ = max(occ, (1.0 - (_5785 * _5785)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5827, 0.5 - _5826), min(_5831, 1.0 - _5831))));\n        }\n    }\n    return 1.0 - (occ * _5742);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _6095 = n < 0;\n    bool _6102;\n    if (!_6095)\n    {\n        _6102 = n >= fa_light_count();\n    }\n    else\n    {\n        _6102 = _6095;\n    }\n    if (_6102)\n    {\n        return 1.0;\n    }\n    int param = n;\n    int _6109 = fa_cl_light(param);\n    float dist = 1000000000.0;\n    float sh = 1.0;\n    vec3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        vec3 _6124 = normalize(fa_light_texel(param_1).xyz);\n        l = _6124;\n        vec3 param_2 = i.world_normal;\n        vec3 param_3 = _6124;\n        float _6130 = fa_shadow_factor(param_2, param_3);\n        sh = _6130;\n    }\n    else\n    {\n        if (_6109 < fa_cl_ndir)\n        {\n            int param_4 = _6109;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _6109;\n            int param_7 = fa_light_base(param_6);\n            vec3 _6151 = fa_light_texel(param_7).xyz;\n            vec3 _6156 = _6151 - i.world_pos;\n            float _6158 = length(_6156);\n            dist = _6158;\n            vec3 _6163 = _6156 / vec3(max(_6158, 9.9999997473787516355514526367188e-05));\n            l = _6163;\n            int param_8 = _6109;\n            vec3 param_9 = _6151;\n            vec3 param_10 = i.world_pos;\n            vec3 param_11 = i.world_normal;\n            vec3 param_12 = _6163;\n            float _6176 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n            sh = _6176;\n        }\n    }\n    if (fa_mesh_fs_params[24].x > 0.5)\n    {\n        int param_13 = _6109;\n        vec3 param_14 = i.world_pos;\n        vec3 param_15 = i.world_normal;\n        vec3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5416 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5416;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5532 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5537 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5532 > 0.0005000000237487256526947021484375)\n    {\n        if (_5537)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5532;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5532;\n        }\n    }\n    bool _5588 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5588)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5619 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5619)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5537 || _5588) || _5619)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    vec3 _6269 = normalize(s.normal);\n    vec3 param = fa_material[8].xyz;\n    vec3 _6283 = toonShade;\n    vec3 _6290 = (fa_param_color(param) * _6283) * mix(vec3(1.0), s.albedo, vec3(fa_material[9].x));\n    float _6295 = clamp(fa_material[11].x, 0.0, 0.999000012874603271484375);\n    vec3 lit = vec3(0.0);\n    vec3 direct = vec3(0.0);\n    int _6299 = fa_light_count();\n    vec3 _6351;\n    for (int k = 0; k < _6299; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6314 = fa_light_unshadowed(param_1, param_2);\n        float _6330 = clamp((((dot(_6269, _6314.direction) + fa_material[10].x) + 1.0) - _6295) / (2.0 - (2.0 * _6295)), 0.0, 1.0);\n        float band = _6330;\n        if (_6330 > 0.0)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6339 = fa_light_shadow(param_3, param_4);\n            band *= _6339;\n        }\n        direct += (_6314.color * band);\n        if (_6314.type == 0)\n        {\n            _6351 = mix(_6290, s.albedo, vec3(band));\n        }\n        else\n        {\n            _6351 = s.albedo * band;\n        }\n        lit += (_6351 * _6314.color);\n    }\n    vec3 param_5 = _6269;\n    vec3 param_6 = vec3(0.0, 1.0, 0.0);\n    vec3 param_7 = vec3(0.0, -1.0, 0.0);\n    vec3 _6391 = mix(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5, vec3(fa_material[0].x)) * s.occlusion;\n    vec3 param_8 = fa_material[1].xyz;\n    vec3 param_9 = fa_material[4].xyz;\n    return (lit + (_6391 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0 - dot(_6269, i.view_dir)) + fa_material[5].x, 0.0, 1.0), max(fa_material[7].x, 0.001000000047497451305389404296875)))) * (toonRim * mix(vec3(1.0), direct + _6391, vec3(fa_material[6].x))));\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4639 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4642;\n            if (_4639 == 0)\n            {\n                _4642 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4650;\n                if (_4639 == 1)\n                {\n                    _4650 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4658;\n                    if (_4639 == 2)\n                    {\n                        _4658 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4666;\n                        if (_4639 == 3)\n                        {\n                            _4666 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4675 = bvec3(_4639 == 4);\n                            _4666 = vec3(_4675.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4675.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4675.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4658 = _4666;\n                    }\n                    _4650 = _4658;\n                }\n                _4642 = _4650;\n            }\n            paint = mix(_4642, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4697 = int(fa_shadows[25].x + 0.5);\n    float _4707 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4710 = _4697 > 0;\n    bool _4719;\n    if (_4710)\n    {\n        int param = _4697 - 1;\n        _4719 = _4707 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4719 = _4710;\n    }\n    if (_4719)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4723 = _4697 > 1;\n        bool _4730;\n        if (_4723)\n        {\n            _4730 = _4707 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4730 = _4723;\n        }\n        if (_4730)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4734 = _4697 > 2;\n        bool _4741;\n        if (_4734)\n        {\n            _4741 = _4707 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4741 = _4734;\n        }\n        if (_4741)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4745 = _4697 > 3;\n        bool _4752;\n        if (_4745)\n        {\n            _4752 = _4707 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4752 = _4745;\n        }\n        if (_4752)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _8851 = int(fa_pv_info.x + 0.5);\n    vec3 _8855;\n    if (_8851 == 0)\n    {\n        _8855 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _8862;\n        if (_8851 == 1)\n        {\n            _8862 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _8872 = bvec3(_8851 == 2);\n            _8862 = vec3(_8872.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _8872.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _8872.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _8855 = _8862;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _8855 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6510 = ivec2(frag) & ivec2(3);\n    int _6513 = _6510.x;\n    int _6516 = _6510.y;\n    int _6517 = _6516 & 1;\n    int _6530 = _6516 >> 1;\n    return (float((4 * ((2 * ((_6513 & 1) ^ _6517)) + _6517)) + ((2 * ((_6513 >> 1) ^ _6530)) + _6530)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6552 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6552)\n    {\n        vec3 param = c;\n        vec3 _6557 = fa_linear_to_srgb(param);\n        c = _6557;\n    }\n    float _6562 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6567;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _6577;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _6577 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _6577 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6577, 0.0);\n        _6567 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6567 = 0.5;\n    }\n    c = floor((c * _6562) + vec3(_6567)) / vec3(_6562);\n    if (_6552)\n    {\n        vec3 param_2 = c;\n        vec3 _6607 = fa_srgb_to_linear(param_2);\n        c = _6607;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _9459 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9459 = -_9459;\n    }\n    vec2 param = fa_uv;\n    vec2 _8928 = fa_retro_uv(param);\n    vec4 _9462 = fa_vertex_color;\n    bool _8936 = fa_vertex_color.w < (-0.5);\n    if (_8936)\n    {\n        _9462 = vec4(1.0);\n    }\n    bool _8944 = fa_mesh_fs_params[65].x > 0.0;\n    bool _8952;\n    if (_8944)\n    {\n        _8952 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _8952 = _8944;\n    }\n    vec4 _8953;\n    if (_8952)\n    {\n        _8953 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _8953 = fa_mesh_fs_params[0];\n    }\n    vec3 _8965 = normalize(_8953.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9459, fa_world_tangent, _8928, _9462, _8965, gl_FrontFacing);\n    Surface _8973 = fa_standard_surface(param_2);\n    vec3 _9490 = _8973.albedo;\n    float _9491 = _8973.alpha;\n    vec3 _9492 = _8973.normal;\n    float _9493 = _8973.metallic;\n    float _9494 = _8973.roughness;\n    float _9495 = _8973.occlusion;\n    vec3 _9496 = _8973.emission;\n    float _9497 = _8973.clearcoat;\n    float _9498 = _8973.clearcoat_roughness;\n    vec3 _9499 = _8973.sheen_color;\n    float _9500 = _8973.sheen_roughness;\n    float _9501 = _8973.anisotropy;\n    float _9502 = _8973.anisotropy_rotation;\n    float _9503 = _8973.specular;\n    float _9504 = _8973.ior;\n    vec3 _9505 = _8973.specular_color;\n    float _9506 = _8973.transmission;\n    float _9507 = _8973.thickness;\n    vec3 _9508 = _8973.attenuation_color;\n    float _9509 = _8973.attenuation_distance;\n    float _9510 = _8973.hair;\n    float _9511 = _8973.hair_shift;\n    float _9512 = _8973.hair_secondary_shift;\n    vec3 _9513 = _8973.hair_secondary_color;\n    float _9514 = _8973.hair_wrap;\n    vec2 _9515 = _8973.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _9459, fa_world_tangent, _8928, _9462, _8965, gl_FrontFacing);\n    Surface param_4 = _8973;\n    surface(param_3, param_4);\n    _9490 = param_4.albedo;\n    _9491 = param_4.alpha;\n    _9492 = param_4.normal;\n    _9493 = param_4.metallic;\n    _9494 = param_4.roughness;\n    _9495 = param_4.occlusion;\n    _9496 = param_4.emission;\n    _9497 = param_4.clearcoat;\n    _9498 = param_4.clearcoat_roughness;\n    _9499 = param_4.sheen_color;\n    _9500 = param_4.sheen_roughness;\n    _9501 = param_4.anisotropy;\n    _9502 = param_4.anisotropy_rotation;\n    _9503 = param_4.specular;\n    _9504 = param_4.ior;\n    _9505 = param_4.specular_color;\n    _9506 = param_4.transmission;\n    _9507 = param_4.thickness;\n    _9508 = param_4.attenuation_color;\n    _9509 = param_4.attenuation_distance;\n    _9510 = param_4.hair;\n    _9511 = param_4.hair_shift;\n    _9512 = param_4.hair_secondary_shift;\n    _9513 = param_4.hair_secondary_color;\n    _9514 = param_4.hair_wrap;\n    _9515 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _9459;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9490 = param_7;\n    _9492 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_9490, _9491, _9492, _9493, _9494, _9495, _9496, _9497, _9498, _9499, _9500, _9501, _9502, _9503, _9504, _9505, _9506, _9507, _9508, _9509, _9510, _9511, _9512, _9513, _9514, _9515);\n        vec3 param_10 = _9459;\n        fa_apply_weather(param_9, param_10);\n        _9490 = param_9.albedo;\n        _9491 = param_9.alpha;\n        _9492 = param_9.normal;\n        _9493 = param_9.metallic;\n        _9494 = param_9.roughness;\n        _9495 = param_9.occlusion;\n        _9496 = param_9.emission;\n        _9497 = param_9.clearcoat;\n        _9498 = param_9.clearcoat_roughness;\n        _9499 = param_9.sheen_color;\n        _9500 = param_9.sheen_roughness;\n        _9501 = param_9.anisotropy;\n        _9502 = param_9.anisotropy_rotation;\n        _9503 = param_9.specular;\n        _9504 = param_9.ior;\n        _9505 = param_9.specular_color;\n        _9506 = param_9.transmission;\n        _9507 = param_9.thickness;\n        _9508 = param_9.attenuation_color;\n        _9509 = param_9.attenuation_distance;\n        _9510 = param_9.hair;\n        _9511 = param_9.hair_shift;\n        _9512 = param_9.hair_secondary_shift;\n        _9513 = param_9.hair_secondary_color;\n        _9514 = param_9.hair_wrap;\n        _9515 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (_8936)\n    {\n        vec3 _9017;\n        if (fa_mesh_fs_params[54].z > 0.5)\n        {\n            vec3 param_11 = fa_vertex_color.xyz;\n            vec3 _9023 = fa_srgb_to_linear(param_11);\n            _9017 = _9023;\n        }\n        else\n        {\n            _9017 = fa_vertex_color.xyz;\n        }\n        result = _9017;\n    }\n    else\n    {\n        if (fa_mesh_fs_params[3].w > 0.5)\n        {\n            result = _9490;\n        }\n        else\n        {\n            vec3 _9042 = _9492;\n            vec3 _9043 = normalize(_9042);\n            bool _9049 = fa_mesh_fs_params[53].z > 0.5;\n            bool _9055;\n            if (_9049)\n            {\n                _9055 = fa_lm.z <= 0.5;\n            }\n            else\n            {\n                _9055 = _9049;\n            }\n            if (_9055)\n            {\n                vec3 param_12 = _9043;\n                vec3 param_13 = _8965;\n                fa_pv_apply(param_12, param_13);\n            }\n            _9492 = _9043;\n            SurfaceInput param_14 = SurfaceInput(fa_world_pos, _9459, fa_world_tangent, _8928, _9462, _8965, gl_FrontFacing);\n            Surface param_15 = Surface(_9490, _9491, _9043, _9493, _9494, _9495, _9496, _9497, _9498, _9499, _9500, _9501, _9502, _9503, _9504, _9505, _9506, _9507, _9508, _9509, _9510, _9511, _9512, _9513, _9514, _9515);\n            vec3 _9070 = lighting(param_14, param_15);\n            result = _9070;\n        }\n    }\n    if (!_8936)\n    {\n        result += _9496;\n    }\n    vec3 param_16 = result;\n    vec3 param_17 = fa_world_pos;\n    vec3 _9085 = fa_shadow_debug(param_16, param_17);\n    result = _9085;\n    vec3 param_18 = _9085;\n    result = fa_pv_debug(param_18);\n    bool _9091 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9098;\n    if (!_9091)\n    {\n        _9098 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9098 = _9091;\n    }\n    if (_9098)\n    {\n        bool _9114;\n        if (_8944)\n        {\n            _9114 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9114 = _8944;\n        }\n        vec4 _9115;\n        if (_9114)\n        {\n            _9115 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _9115 = fa_mesh_fs_params[0];\n        }\n        vec3 _9125 = fa_world_pos - _9115.xyz;\n        float _9131 = dot(_9125, fa_mesh_fs_params[9].xyz);\n        bool _9135 = fa_mesh_fs_params[9].w > 0.5;\n        float _9136;\n        if (_9135)\n        {\n            _9136 = _9131;\n        }\n        else\n        {\n            _9136 = length(_9125);\n        }\n        float _9148 = _9136 - fa_mesh_fs_params[8].x;\n        if (_9148 > 0.0)\n        {\n            float _9157 = fa_mesh_fs_params[7].w * _9148;\n            float tau = _9157 * _9157;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9173;\n                if (_9135)\n                {\n                    _9173 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9131);\n                }\n                else\n                {\n                    bool _9193;\n                    if (_8944)\n                    {\n                        _9193 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _9193 = _8944;\n                    }\n                    vec4 _9194;\n                    if (_9193)\n                    {\n                        _9194 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _9194 = fa_mesh_fs_params[0];\n                    }\n                    _9173 = _9194.y;\n                }\n                float _9213 = mix(_9173, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9136, 0.0, 1.0));\n                float _9217 = fa_world_pos.y - _9213;\n                float _9222 = _9213 - fa_mesh_fs_params[8].z;\n                float _9227 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9230 = _9222 <= 0.0;\n                bool _9231 = !_9230;\n                bool _9237;\n                if (_9231)\n                {\n                    _9237 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9237 = _9230;\n                }\n                float _9238;\n                if (_9237)\n                {\n                    _9238 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9238 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9222, 80.0));\n                }\n                bool _9265;\n                if (_9231)\n                {\n                    _9265 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9265 = _9230;\n                }\n                float _9266;\n                if (_9265)\n                {\n                    _9266 = fa_mesh_fs_params[8].y * _9222;\n                }\n                else\n                {\n                    _9266 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9222, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9291 = _9227 <= 0.0;\n                bool _9298;\n                if (!_9291)\n                {\n                    _9298 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9298 = _9291;\n                }\n                float _9299;\n                if (_9298)\n                {\n                    _9299 = fa_mesh_fs_params[8].y * _9227;\n                }\n                else\n                {\n                    _9299 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9227, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9326;\n                if (abs(_9217) < 0.001000000047497451305389404296875)\n                {\n                    _9326 = _9238;\n                }\n                else\n                {\n                    _9326 = (_9299 - _9266) / _9217;\n                }\n                tau += (_9148 * max(_9326, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9136 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_19 = result;\n        vec3 _9396 = fa_retro_depth(param_19);\n        result = _9396;\n    }\n    fa_frag_color = vec4(result, _9491);\n}\n\n",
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
            "inst_name": "_549",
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
            "inst_name": "_2355",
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
            "inst_name": "_6276",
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
            "inst_name": "_549",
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
            "inst_name": "_2355",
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
            "inst_name": "_6276",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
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
            "inst_name": "_549",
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
            "inst_name": "_2355",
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
            "inst_name": "_6276",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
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
            "inst_name": "_549",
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
            "inst_name": "_2355",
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
            "inst_name": "_6276",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _166 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_166 >> 16) & 255), float((_166 >> 8) & 255), float(_166 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _221 = cross(model[1].xyz, model[2].xyz);\n    float _225 = (dot(model[0].xyz, _221) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_221 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _225, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _225), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _302 = max(fa_material_vs[3].x, 0.0);\n    float _306 = length(v.world_normal);\n    if ((_302 <= 0.0) || (_306 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_306)) * _302);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _100;\n    if (_93)\n    {\n        _100 = p.w > 0.0;\n    }\n    else\n    {\n        _100 = _93;\n    }\n    if (_100)\n    {\n        vec2 _114 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _115 = p;\n        float _118 = p.w;\n        float _129 = p.w;\n        vec2 _130 = (floor(((_115.xy / vec2(_118)) * _114) + vec2(0.5)) / _114) * _129;\n        p.x = _130.x;\n        p.y = _130.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _142;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _142 = uv * p.w;\n    }\n    else\n    {\n        _142 = uv;\n    }\n    return _142;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _401;\n    if (has_prev)\n    {\n        _401 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _401 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _416 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _690 = _416.world_pos;\n    mat4 _419 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _426 = vec4(_690, 1.0);\n    fa_world_pos = _690;\n    fa_world_normal = _416.world_normal;\n    fa_world_tangent = _416.world_tangent;\n    fa_vertex_color = _416.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _426;\n    vec3 seen = _690;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _416;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _461 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _461;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _466 = fa_retro_snap(param_9);\n    clip = _466;\n    vec2 param_10 = _416.uv;\n    vec4 param_11 = _466;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_419 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_419[0].x, _419[1].x, _419[2].x);\n    fa_pre_r1 = vec3(_419[0].y, _419[1].y, _419[2].y);\n    fa_pre_r2 = vec3(_419[0].z, _419[1].z, _419[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_401)\n    {\n        vec4 _530 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _426).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_690 + (fa_prev_model() * _530).xyz) - (model * _530).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 6) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 7) uniform sampler2D rimTex_rimTex_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _289;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _289 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _289 = uv;\n    }\n    return _289;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _273 = fa_linear_to_srgb(param);\n        c = _273;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _281 = fa_srgb_to_linear(param_1);\n            c = _281;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _77;\n    if (i.front_facing)\n    {\n        _77 = i.world_normal;\n    }\n    else\n    {\n        _77 = -i.world_normal;\n    }\n    vec3 _102 = normalize(i.world_tangent.xyz - (_77 * dot(_77, i.world_tangent.xyz)));\n    vec3 _130 = normalize(((_102 * m.x) + ((cross(_77, _102) * i.world_tangent.w) * m.y)) + (_77 * m.z));\n    vec3 _133;\n    if (i.front_facing)\n    {\n        _133 = _130;\n    }\n    else\n    {\n        _133 = -_130;\n    }\n    return _133;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _334 = fa_tex_fix(param_2, param_3);\n    vec4 _1099 = base_t;\n    _1099.x = _334.x;\n    _1099.y = _334.y;\n    _1099.z = _334.z;\n    base_t = _1099;\n    vec4 _350 = (_1099 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1040 = i.world_normal;\n    vec2 _1063 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _389 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_389 * 2.0) - vec3(1.0);\n        bool _397 = fa_mesh_fs_params[57].w > 0.5;\n        bool _404;\n        if (_397)\n        {\n            _404 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _404 = _397;\n        }\n        if (_404)\n        {\n            _1063 = m.xy;\n        }\n        else\n        {\n            vec3 _413 = m;\n            vec2 _415 = _413.xy * fa_mesh_fs_params[6].x;\n            vec3 _1107 = _413;\n            _1107.x = _415.x;\n            _1107.y = _415.y;\n            m = _1107;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1107;\n            _1040 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _446 = fa_tex_fix(param_12, param_13);\n    vec4 _1110 = mrt;\n    _1110.x = _446.x;\n    _1110.y = _446.y;\n    _1110.z = _446.z;\n    mrt = _1110;\n    vec4 _477 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _477.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _489 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _521 = fa_tex_fix(param_20, param_21);\n    float _1045 = fa_mesh_fs_params[20].x;\n    float _1046 = fa_mesh_fs_params[20].y;\n    float _1049 = fa_mesh_fs_params[20].z;\n    float _1048 = fa_mesh_fs_params[21].w;\n    float _1051 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1045 *= _489.y;\n            _1046 *= _489.z;\n            _1048 *= _477.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1049 *= mrt.x;\n            _1051 *= mrt.w;\n        }\n    }\n    return Surface(_350.xyz, _350.w, _1040, clamp(fa_mesh_fs_params[5].x * _446.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _446.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_489.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _521), _1045, _1046, fa_mesh_fs_params[21].xyz, _1048, _1049, fa_mesh_fs_params[20].w, _1051, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _1063);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _146 = normalize(s.normal);\n    vec3 _161 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_161, _146), -dot(cross(i.view_dir, _161), _146)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _911 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _911 = -_911;\n    }\n    vec2 param = fa_uv;\n    vec2 _691 = fa_retro_uv(param);\n    bool _699 = fa_mesh_fs_params[65].x > 0.0;\n    bool _707;\n    if (_699)\n    {\n        _707 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _707 = _699;\n    }\n    vec4 _708;\n    if (_707)\n    {\n        _708 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _708 = fa_mesh_fs_params[0];\n    }\n    vec3 _721 = normalize(_708.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _911, fa_world_tangent, _691, fa_vertex_color, _721, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _911, fa_world_tangent, _691, fa_vertex_color, _721, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _736 = normalize(param_3.normal);\n    vec3 _751 = normalize(vec3(dot(fa_pre_r0, _736), dot(fa_pre_r1, _736), dot(fa_pre_r2, _736)));\n    float _763 = _751.z;\n    vec2 e = _751.xy / vec2((abs(_751.x) + abs(_751.y)) + abs(_763));\n    if (_763 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _805 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _812;\n    if (_805)\n    {\n        _812 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _812 = _805;\n    }\n    if (_812)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_197",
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
            "inst_name": "_197",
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
            "inst_name": "_197",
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
            "inst_name": "_197",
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
