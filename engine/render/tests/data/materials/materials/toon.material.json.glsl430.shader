{
  "format": "factoria.shader/1",
  "engine": "0.42.1",
  "template": "be65d94785e7b88e420a6681c0731cf2a704ae732b7e81d255f567111d9d6d75",
  "slang": "glsl430",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _69 = cross(model[1].xyz, model[2].xyz);\n    float _75 = (dot(model[0].xyz, _69) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_69 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _75, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _75), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _160 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _270 = _160.world_pos;\n    fa_world_pos = _270;\n    fa_world_normal = _160.world_normal;\n    fa_world_tangent = _160.world_tangent;\n    fa_uv = _160.uv;\n    fa_vertex_color = _160.color;\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_270, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1361 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1368;\n    if (!_1361)\n    {\n        _1368 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1368 = _1361;\n    }\n    bool _1376;\n    if (!_1368)\n    {\n        _1376 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1376 = _1368;\n    }\n    bool _1383;\n    if (!_1376)\n    {\n        _1383 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1383 = _1376;\n    }\n    bool _1390;\n    if (!_1383)\n    {\n        _1390 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1390 = _1383;\n    }\n    if (_1390)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1400 = vec4(world_pos, 1.0);\n    float _1406 = dot(fa_mesh_fs_params[16], _1400);\n    if (!(_1406 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1428 = vec2(dot(fa_mesh_fs_params[14], _1400), dot(fa_mesh_fs_params[15], _1400)) / vec2(_1406);\n    int _1432 = int(fa_mesh_fs_params[18].x);\n    int _1436 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1436) + clamp(int(floor(((_1428.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1436 - 1)) * _1432)) + clamp(int(floor(((_1428.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1432 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1512 = fa_cluster_texel(param);\n    return ivec2(int(_1512.x), int(_1512.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _4312 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _4315 = fwidth(_4312);\n    bool _4318 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4325;\n    if (!_4318)\n    {\n        _4325 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _4325 = _4318;\n    }\n    if (_4325)\n    {\n        fa_rt_slope = min(1.5 * _4315, 0.100000001490116119384765625 * _4312);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _4341 = fa_cluster_lookup(param);\n    fa_cl_slot = _4341.x;\n    fa_cl_local = _4341.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _4572 = fa_linear_to_srgb(param);\n        c = _4572;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _4580 = fa_srgb_to_linear(param_1);\n            c = _4580;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _316;\n    if (i.front_facing)\n    {\n        _316 = i.world_normal;\n    }\n    else\n    {\n        _316 = -i.world_normal;\n    }\n    vec3 _340 = normalize(i.world_tangent.xyz - (_316 * dot(_316, i.world_tangent.xyz)));\n    vec3 _367 = normalize(((_340 * m.x) + ((cross(_316, _340) * i.world_tangent.w) * m.y)) + (_316 * m.z));\n    vec3 _370;\n    if (i.front_facing)\n    {\n        _370 = _367;\n    }\n    else\n    {\n        _370 = -_367;\n    }\n    return _370;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _4612 = fa_tex_fix(param_2, param_3);\n    vec4 _6490 = base_t;\n    _6490.x = _4612.x;\n    _6490.y = _4612.y;\n    _6490.z = _4612.z;\n    base_t = _6490;\n    vec4 _4626 = (_6490 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6304 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _4660 = fa_tex_fix(param_6, param_7);\n        vec3 _4663 = (_4660 * 2.0) - vec3(1.0);\n        vec2 _4668 = _4663.xy * fa_mesh_fs_params[6].x;\n        vec3 _6498 = _4663;\n        _6498.x = _4668.x;\n        _6498.y = _4668.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _6498;\n        _6304 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _4698 = fa_tex_fix(param_12, param_13);\n    vec4 _6501 = mrt;\n    _6501.x = _4698.x;\n    _6501.y = _4698.y;\n    _6501.z = _4698.z;\n    mrt = _6501;\n    vec4 _4728 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _4728.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _4739 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _4771 = fa_tex_fix(param_20, param_21);\n    float _6309 = fa_mesh_fs_params[20].x;\n    float _6310 = fa_mesh_fs_params[20].y;\n    float _6313 = fa_mesh_fs_params[20].z;\n    float _6312 = fa_mesh_fs_params[21].w;\n    float _6315 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6309 *= _4739.y;\n            _6310 *= _4739.z;\n            _6312 *= _4728.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6313 *= mrt.x;\n            _6315 *= mrt.w;\n        }\n    }\n    return Surface(_4626.xyz, _4626.w, _6304, clamp(fa_mesh_fs_params[5].x * _4698.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _4698.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_4739.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _4771), _6309, _6310, fa_mesh_fs_params[21].xyz, _6312, _6313, fa_mesh_fs_params[20].w, _6315, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1592 = rect.zw - rect.xy;\n    vec2 _1596 = _1592 * atlas;\n    vec2 _1600 = ddx * _1596;\n    vec2 _1604 = ddy * _1596;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1592), clamp(0.5 * log2(max(max(dot(_1600, _1600), dot(_1604, _1604)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1637 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1644;\n    if (!_1637)\n    {\n        _1644 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1644 = _1637;\n    }\n    if (_1644)\n    {\n        return;\n    }\n    vec3 _1650 = dFdx(world_pos);\n    vec3 _1653 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1657 = fa_cluster_texel(param);\n    int _1661 = int(_1657.w);\n    if (_1661 < 1)\n    {\n        return;\n    }\n    int _1671 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1671;\n    vec4 _1675 = fa_light_texel(param_1);\n    vec2 _1678 = _1675.yz;\n    int _1682 = int(_1675.w);\n    int param_2 = _1671 + 1;\n    vec4 _1687 = fa_light_texel(param_2);\n    float _1688 = _1687.x;\n    int _1694 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1698 = int(_1657.z);\n    vec3 _1963;\n    for (int k = 0; k < _1661; k++)\n    {\n        int _1711 = _1698 + k;\n        int param_3 = _1682 + (_1711 >> 2);\n        int _1728 = (_1671 + 2) + (int(fa_light_texel(param_3)[_1711 & 3]) * 7);\n        int param_4 = _1728 + 6;\n        vec4 _1733 = fa_light_texel(param_4);\n        if (((int(_1733.w + 0.5) >> _1694) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1728;\n        vec4 _1748 = fa_light_texel(param_5);\n        int param_6 = _1728 + 1;\n        vec4 _1753 = fa_light_texel(param_6);\n        int param_7 = _1728 + 2;\n        vec4 _1758 = fa_light_texel(param_7);\n        vec3 _1761 = _1748.xyz;\n        float _1766 = dot(_1761, world_pos) + _1748.w;\n        vec3 _1768 = _1753.xyz;\n        float _1773 = dot(_1768, world_pos) + _1753.w;\n        vec3 _1775 = _1758.xyz;\n        float _1780 = dot(_1775, world_pos) + _1758.w;\n        bool _1785 = abs(_1766) > 0.5;\n        bool _1793;\n        if (!_1785)\n        {\n            _1793 = abs(_1773) > 0.5;\n        }\n        else\n        {\n            _1793 = _1785;\n        }\n        bool _1801;\n        if (!_1793)\n        {\n            _1801 = abs(_1780) > 0.5;\n        }\n        else\n        {\n            _1801 = _1793;\n        }\n        if (_1801)\n        {\n            continue;\n        }\n        float _1816 = clamp(dot(geo_normal, normalize(_1775)) * _1733.z, 0.0, 1.0);\n        if (_1816 <= 0.0)\n        {\n            continue;\n        }\n        float _1836 = (clamp((0.5 - abs(_1780)) * 10.0, 0.0, 1.0) * _1816) * _1733.x;\n        vec2 _1844 = vec2(_1766 + 0.5, 0.5 - _1773);\n        vec2 _1854 = vec2(dot(_1761, _1650), dot(_1768, _1650));\n        vec2 _1864 = vec2(dot(_1761, _1653), dot(_1768, _1653));\n        int param_8 = _1728 + 5;\n        vec4 _1869 = fa_light_texel(param_8);\n        int param_9 = _1728 + 3;\n        vec4 _1874 = fa_light_texel(param_9);\n        int param_10 = _1728 + 4;\n        vec4 _1879 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1869.xyz;\n        bool _1889 = _1874.z > _1874.x;\n        if (_1889)\n        {\n            vec4 param_11 = _1874;\n            vec2 param_12 = _1844;\n            vec2 param_13 = _1678;\n            vec2 param_14 = _1854;\n            vec2 param_15 = _1864;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1688 > 0.5) && (_1688 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1915 = fa_dc_to_linear(param_16);\n                vec4 _6392 = tx;\n                _6392.x = _1915.x;\n                _6392.y = _1915.y;\n                _6392.z = _1915.z;\n                tx = _6392;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1836 * tex_a) * _1869.w, 0.0, 1.0)));\n        if (_1879.z > _1879.x)\n        {\n            vec4 param_17 = _1879;\n            vec2 param_18 = _1844;\n            vec2 param_19 = _1678;\n            vec2 param_20 = _1854;\n            vec2 param_21 = _1864;\n            vec4 _1959 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1688 > 1.5)\n            {\n                vec3 param_22 = _1959.xyz;\n                vec3 _1969 = fa_dc_to_srgb(param_22);\n                _1963 = _1969;\n            }\n            else\n            {\n                _1963 = _1959.xyz;\n            }\n            vec3 _1978 = (_1963 * 2.0) - vec3(1.0);\n            vec2 _1983 = _1978.xy * _1733.y;\n            vec3 _2005 = (normalize(_1761) * _1983.x) + (normalize(_1768) * _1983.y);\n            vec3 _2008 = normalize(normal);\n            normal = normalize(mix(_2008, normalize((_2008 * max(_1978.z, 0.0500000007450580596923828125)) + (_2005 - (_2008 * dot(_2008, _2005)))), vec3(clamp(_1836 * (_1889 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3775 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3775;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _3884 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _3890 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_3884 > 0.0005000000237487256526947021484375)\n    {\n        if (_3890)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3884;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _3884;\n        }\n    }\n    bool _3942 = fa_mesh_fs_params[42].w > 0.0;\n    if (_3942)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _3973 = fa_mesh_fs_params[47].w > 0.0;\n    if (_3973)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_3890 || _3942) || _3973)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3795 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3798 = _3795.x;\n    float _3800 = _3795.z;\n    vec2 e = vec2(_3798, _3800);\n    if (_3795.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3800)) * ((_3798 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3798)) * ((_3800 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _4885 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _4890 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _4895 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _4900 = fa_light_texel(param_3);\n    bool _4903 = _4900.z < 0.5;\n    bool _4911;\n    if (!_4903)\n    {\n        _4911 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _4911 = _4903;\n    }\n    if (_4911)\n    {\n        return vec3(0.0);\n    }\n    float _4918 = max(_4885.w, 9.9999997473787516355514526367188e-05);\n    vec3 _4921 = _4890.xyz;\n    vec3 _4925 = _4885.xyz;\n    vec3 _4929 = (fa_world_pos - _4925) / vec3(_4918);\n    vec3 _4938 = min(_4929 + vec3(0.5), (_4921 - vec3(0.5)) - _4929);\n    float _4947 = min(_4938.x, min(_4938.y, _4938.z));\n    if (!(_4947 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _4962 = _4921 - vec3(1.0);\n    vec3 _4963 = clamp(_4929, vec3(0.0), _4962);\n    vec3 _4971 = min(floor(_4963), max(_4921 - vec3(2.0), vec3(0.0)));\n    vec3 _4975 = _4963 - _4971;\n    vec3 _4987 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _4918));\n    int _4992 = int(_4895.y + 0.5);\n    float _4997 = 0.3257350027561187744140625 * n.y;\n    float _5001 = 0.3257350027561187744140625 * n.z;\n    float _5005 = 0.3257350027561187744140625 * n.x;\n    float _5012 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _5019 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _5028 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _5035 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _5048 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _5055 = 8 + int(_4900.w);\n    float _5082;\n    float _5095;\n    float _5109;\n    for (int k = 0; k < _5055; k++)\n    {\n        float _5068 = float(k & 1);\n        float _5072 = float((k >> 1) & 1);\n        float _5076 = float((k >> 2) & 1);\n        if (_5068 > 0.5)\n        {\n            _5082 = _4975.x;\n        }\n        else\n        {\n            _5082 = 1.0 - _4975.x;\n        }\n        if (_5072 > 0.5)\n        {\n            _5095 = _4975.y;\n        }\n        else\n        {\n            _5095 = 1.0 - _4975.y;\n        }\n        if (_5076 > 0.5)\n        {\n            _5109 = _4975.z;\n        }\n        else\n        {\n            _5109 = 1.0 - _4975.z;\n        }\n        float _5119 = (_5082 * _5095) * _5109;\n        if (!(_5119 > 0.0))\n        {\n            continue;\n        }\n        vec3 _5132 = min(_4971 + vec3(_5068, _5072, _5076), _4962);\n        int _5152 = int(((_4895.x + _5132.x) + (_4890.x * (_5132.y + (_4890.y * _5132.z)))) + 0.5);\n        vec2 _5167 = vec2(float(_5152 % _4992) * 10.0, 1024.0 + (float(_5152 / _4992) * 11.0));\n        vec2 param_4 = _5167 + vec2(9.5, 10.5);\n        vec4 _5175 = fa_gi_fetch(param_4);\n        bool _5178 = _5175.y < 0.5;\n        bool _5187;\n        if (!_5178)\n        {\n            _5187 = _5175.x > _4900.y;\n        }\n        else\n        {\n            _5187 = _5178;\n        }\n        if (_5187)\n        {\n            continue;\n        }\n        vec3 _5199 = _4987 - (_4925 + (_5132 * _4918));\n        float _5202 = length(_5199);\n        vec3 _5208 = _5199 / vec3(max(_5202, 9.9999997473787516355514526367188e-05));\n        float _5218 = max(9.9999997473787516355514526367188e-05, (dot(-_5208, n) + 1.0) * 0.5);\n        float w = _5119 * (_5218 * _5218);\n        vec3 param_5 = _5208;\n        vec2 param_6 = (_5167 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _5238 = fa_gi_fetch(param_6);\n        float _5245 = _5202 / max(_4895.z, 9.9999997473787516355514526367188e-05);\n        float _5248 = _5238.x;\n        if (_5245 > _5248)\n        {\n            float _5261 = max(_5238.y - (_5248 * _5248), 0.0);\n            float _5266 = _5245 - _5248;\n            float _5275 = _5261 / max(_5261 + (_5266 * _5266), 9.9999999600419720025001879548654e-13);\n            w *= ((_5275 * _5275) * _5275);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _5167 + vec2(0.5, 10.5);\n        vec2 param_8 = _5167 + vec2(1.5, 10.5);\n        vec2 param_9 = _5167 + vec2(2.5, 10.5);\n        vec2 param_10 = _5167 + vec2(3.5, 10.5);\n        vec2 param_11 = _5167 + vec2(4.5, 10.5);\n        vec2 param_12 = _5167 + vec2(5.5, 10.5);\n        vec2 param_13 = _5167 + vec2(6.5, 10.5);\n        vec2 param_14 = _5167 + vec2(7.5, 10.5);\n        vec2 param_15 = _5167 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _4997)) + (fa_gi_fetch(param_9).xyz * _5001)) + (fa_gi_fetch(param_10).xyz * _5005)) + (fa_gi_fetch(param_11).xyz * _5012)) + (fa_gi_fetch(param_12).xyz * _5019)) + (fa_gi_fetch(param_13).xyz * _5028)) + (fa_gi_fetch(param_14).xyz * _5035)) + (fa_gi_fetch(param_15).xyz * _5048)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_4947 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _5403;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _5403 = _4900.x;\n    }\n    else\n    {\n        _5403 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_4895.w * _5403);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _5427 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _5432 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _5437 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _5437) && (k < 8); k++)\n    {\n        int param = _5432 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _5427;\n        vec3 _5462 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5467 = param_3 * left;\n        acc += (_5462 * _5467);\n        left -= _5467;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _5496 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5496;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _5538 = vec4(fa_world_pos, 1.0);\n        vec2 _5557 = vec2(dot(fa_mesh_fs_params[26], _5538), dot(fa_mesh_fs_params[27], _5538)) / vec2(max(dot(fa_mesh_fs_params[28], _5538), 9.9999997473787516355514526367188e-05));\n        float _5566;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5566 = (_5557.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5566 = 0.5 - (_5557.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_5557.x * 0.5) + 0.5, _5566) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4282;\n    if (fa_lm.z > 0.5)\n    {\n        _4282 = 0.0;\n    }\n    else\n    {\n        _4282 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _4293 = _4282 < 1.0;\n    bool _4299;\n    if (_4293)\n    {\n        int param = li;\n        _4299 = fa_light_baked(param);\n    }\n    else\n    {\n        _4299 = _4293;\n    }\n    return _4299 ? _4282 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _611 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _624 = (c - (ru * hx)) - p;\n        vec3 _630 = ru * (2.0 * hx);\n        float _636 = max(dot(_630, _630), 9.9999999392252902907785028219223e-09);\n        float _640 = dot(_624, _630);\n        float t = clamp((-_640) / _636, 0.0, 1.0);\n        if (_611)\n        {\n            float _655 = dot(r, _630);\n            float _661 = _636 - (_655 * _655);\n            if (abs(_661) > (9.9999997473787516355514526367188e-06 * _636))\n            {\n                t = clamp(((dot(r, _624) * _655) - _640) / _661, 0.0, 1.0);\n            }\n        }\n        return (p + _624) + (_630 * t);\n    }\n    vec3 q = p;\n    float _693 = dot(r, axis);\n    bool _701;\n    if (_611)\n    {\n        _701 = abs(_693) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _701 = _611;\n    }\n    if (_701)\n    {\n        float _711 = dot(c - p, axis) / _693;\n        if (_711 > 0.0)\n        {\n            q = p + (r * _711);\n        }\n    }\n    vec3 _724 = q - c;\n    vec2 xy = vec2(dot(_724, ru), dot(_724, uu));\n    if (shape > 0.5)\n    {\n        float _739 = length(xy);\n        if (_739 > hx)\n        {\n            xy *= (hx / _739);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _531 = dot(d, right);\n    float _535 = dot(d, up);\n    float _546;\n    if (((_531 * _531) + (_535 * _535)) > 1.0000000133514319600180897396058e-10)\n    {\n        _546 = atan(_535, _531) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _546 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_546 - floor(_546)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _382 = abs(d);\n    float _384 = _382.x;\n    float _386 = _382.y;\n    bool _387 = _384 >= _386;\n    bool _395;\n    if (_387)\n    {\n        _395 = _384 >= _382.z;\n    }\n    else\n    {\n        _395 = _387;\n    }\n    int _396;\n    if (_395)\n    {\n        _396 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _410;\n        if (_386 >= _382.z)\n        {\n            _410 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _410 = (d.z > 0.0) ? 4 : 5;\n        }\n        _396 = _410;\n    }\n    return _396;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _777 = fa_light_base(param);\n    bool _781 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _777;\n    vec4 _785 = fa_light_texel(param_1);\n    int param_2 = _777 + 1;\n    vec4 _790 = fa_light_texel(param_2);\n    float _793 = _790.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _805 = _781 && (_793 > 2.5);\n    fa_light_is_area = _805;\n    bool _807 = _793 < 0.5;\n    vec3 l;\n    if (_807)\n    {\n        l = normalize(_785.xyz);\n        if (_781)\n        {\n            int param_3 = _777 + 6;\n            vec4 _821 = fa_light_texel(param_3);\n            if (_821.z > 0.5)\n            {\n                int param_4 = _777 + 4;\n                vec4 _831 = fa_light_texel(param_4);\n                int param_5 = _777 + 5;\n                vec4 _836 = fa_light_texel(param_5);\n                vec2 param_6 = _821.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _831.xyz) * _831.w, (-dot(world_pos, _836.xyz)) * _836.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _866 = _785.xyz;\n        vec3 _868 = _866 - world_pos;\n        vec3 to_light = _868;\n        float _871 = length(_868);\n        float reach = _871;\n        bool front = true;\n        if (_805)\n        {\n            int param_8 = _777 + 7;\n            reach = max(_871 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _777 + 4;\n            vec4 _895 = fa_light_texel(param_9);\n            int param_10 = _777 + 5;\n            vec4 _900 = fa_light_texel(param_10);\n            int param_11 = _777 + 6;\n            vec4 _905 = fa_light_texel(param_11);\n            float _906 = _905.w;\n            int param_12 = _777 + 2;\n            vec3 _913 = normalize(fa_light_texel(param_12).xyz);\n            bool _915 = _906 > 1.5;\n            bool _923;\n            if (!_915)\n            {\n                _923 = dot(_913, to_light) < 0.0;\n            }\n            else\n            {\n                _923 = _915;\n            }\n            front = _923;\n            vec3 r = vec3(0.0);\n            vec3 _932 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _936 = dot(n, n) > 0.5;\n            bool _944;\n            if (_936)\n            {\n                _944 = dot(_932, _932) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _944 = _936;\n            }\n            if (_944)\n            {\n                r = reflect(-normalize(_932), normalize(n));\n            }\n            vec3 param_13 = _866;\n            vec3 param_14 = _913;\n            vec3 param_15 = _895.xyz;\n            vec3 param_16 = _900.xyz;\n            float param_17 = _895.w;\n            float param_18 = _900.w;\n            float param_19 = _906;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _980 = length(to_light);\n        dist = _980;\n        l = to_light / vec3(max(_980, 9.9999997473787516355514526367188e-05));\n        float _994 = reach / max(_785.w, 0.001000000047497451305389404296875);\n        float _1000 = clamp(1.0 - (_994 * _994), 0.0, 1.0);\n        float _1002;\n        if (front)\n        {\n            _1002 = _1000 * _1000;\n        }\n        else\n        {\n            _1002 = 0.0;\n        }\n        atten = _1002;\n        bool _1013 = _793 < 2.5;\n        if ((_793 > 1.5) && _1013)\n        {\n            int param_22 = _777 + 2;\n            vec4 _1021 = fa_light_texel(param_22);\n            float _1031 = _1021.w;\n            int param_23 = _777 + 3;\n            vec4 _1036 = fa_light_texel(param_23);\n            float _1037 = _1036.x;\n            float cos_inner = _1037;\n            if (_1037 > 1.5)\n            {\n                cos_inner = mix(_1031, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1031, cos_inner, dot(-l, normalize(_1021.xyz)));\n        }\n        if (_781 && (_793 < 1.5))\n        {\n            int param_24 = _777 + 6;\n            vec4 _1061 = fa_light_texel(param_24);\n            if (_1061.z > 0.5)\n            {\n                vec3 _1069 = -to_light;\n                int param_25 = _777 + 4;\n                int param_26 = _777 + 5;\n                vec3 _1083 = fa_light_texel(param_25).xyz;\n                vec3 _1087 = fa_light_texel(param_26).xyz;\n                vec3 _1096 = vec3(dot(_1069, _1083), dot(_1069, _1087), dot(_1069, cross(_1083, _1087)));\n                vec3 param_27 = _1096;\n                int _1100 = fa_cube_face(param_27);\n                int param_28 = _1100;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1127 = vec2(dot(_1096, cross(param_29, param_30)), dot(_1096, param_30)) / vec2(max(dot(_1096, param_29), 9.9999997473787516355514526367188e-05));\n                int _1131 = _1100 / 3;\n                vec2 param_31 = _1061.xy + (vec2(float(_1100 - (_1131 * 3)), float(_1131)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1127.x), 0.5 - (0.5 * _1127.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _777 + 7;\n            vec4 _1161 = fa_light_texel(param_33);\n            if (_1161.z > 0.5)\n            {\n                int param_34 = _777 + 2;\n                int param_35 = _777 + 4;\n                int param_36 = _777 + 5;\n                vec2 param_37 = _1161.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_781 && _1013)\n            {\n                int param_42 = _777 + 6;\n                vec4 _1208 = fa_light_texel(param_42);\n                int param_43 = _777 + 7;\n                vec4 _1213 = fa_light_texel(param_43);\n                bool _1216 = _1208.z > 0.5;\n                bool _1223;\n                if (!_1216)\n                {\n                    _1223 = _1213.z > 0.5;\n                }\n                else\n                {\n                    _1223 = _1216;\n                }\n                if (_1223)\n                {\n                    int param_44 = _777 + 2;\n                    vec4 _1230 = fa_light_texel(param_44);\n                    vec3 _1234 = normalize(_1230.xyz);\n                    int param_45 = _777 + 4;\n                    vec4 _1239 = fa_light_texel(param_45);\n                    int param_46 = _777 + 5;\n                    vec4 _1244 = fa_light_texel(param_46);\n                    if (_1216)\n                    {\n                        vec3 _1252 = -to_light;\n                        float _1259 = _1230.w;\n                        float _1275 = 0.5 / max(dot(_1252, _1234) * (sqrt(max(1.0 - (_1259 * _1259), 0.0)) / max(_1259, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1208.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1252, _1239.xyz) * _1275), 0.5 - (dot(_1252, _1244.xyz) * _1275));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1213.z > 0.5)\n                    {\n                        vec2 param_49 = _1213.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1234;\n                        vec3 param_52 = _1239.xyz;\n                        vec3 param_53 = _1244.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6258 = _790.xyz * atten;\n    if (_781)\n    {\n        _6258 *= fa_light_tint;\n    }\n    int _1343;\n    if (_807)\n    {\n        _1343 = 0;\n    }\n    else\n    {\n        _1343 = ((_793 > 1.5) && (_793 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6258, atten, 1.0, dist, _1343);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3317 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3320 = _3317.w > 0.5;\n    bool _3330;\n    if (_3320)\n    {\n        _3330 = abs(d - _3317.x) <= tol;\n    }\n    else\n    {\n        _3330 = _3320;\n    }\n    if (_3330)\n    {\n        best = min(best, mod(floor(_3317.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2132 = fa_shadow_depth(param, param_1);\n    float _2136;\n    if (conv.x < 0.5)\n    {\n        _2136 = _2132;\n    }\n    else\n    {\n        _2136 = (conv.y * conv.z) / (conv.z - (_2132 * (conv.z - conv.y)));\n    }\n    return _2136;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2182 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2188 = vec2(cos(_2182), sin(_2182));\n    vec2 dir = _2188;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2197;\n        if (k < 0.0)\n        {\n            _2197 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2197 = k;\n        }\n        float _2216 = clamp((_2197 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2235 = sqrt((float(i) + 0.5) * 0.0625) * _2216;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2235));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2249 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2249 < (zr - (_2235 * plane)))\n            {\n                sum += _2249;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2277 = sum / cnt;\n        float _2287;\n        if (k < 0.0)\n        {\n            _2287 = (-k) / max(_2277, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2287 = k;\n        }\n        radius = clamp(((max(zr - _2277, 0.0) * unit) * _2287) / texel_m, 1.5, 16.0);\n        dir = _2188;\n    }\n    float lit = 0.0;\n    int _2313 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2313; i_1++)\n    {\n        float _2332 = sqrt((float(i_1) + 0.5) / float(_2313)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2332));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2332 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2313);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2537 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2544;\n    if (!_2537)\n    {\n        _2544 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2544 = _2537;\n    }\n    if (_2544)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2557 = fa_light_texel(param);\n    float _2558 = _2557.x;\n    if (_2558 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2567 = int(_2558 + 0.5);\n    int param_1 = _2567;\n    vec4 _2571 = fa_light_texel(param_1);\n    int param_2 = _2567 + 1;\n    vec4 _2576 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2579 = _2571.y;\n    if (_2579 > 0.0)\n    {\n        float _2596 = 1.0 - smoothstep(0.75 * _2579, _2579, length(world - fa_shadows[27].xyz));\n        fade = _2596;\n        if (_2596 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2571.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2620 = (_2567 + 2) + (face * 6);\n    int param_4 = _2620;\n    int param_5 = _2620 + 1;\n    int param_6 = _2620 + 3;\n    vec4 _2634 = fa_light_texel(param_6);\n    int param_7 = _2620 + 4;\n    vec4 _2639 = fa_light_texel(param_7);\n    int param_8 = _2620 + 5;\n    vec4 _2644 = fa_light_texel(param_8);\n    float _2656 = _2644.x * max(dot(_2634, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2661 = clamp(dot(n, l), 0.0, 1.0);\n    float _2684 = clamp(dot(n, _2634.xyz), -1.0, 1.0);\n    float _2703 = min(sqrt(1.0 - (_2684 * _2684)) / max(abs(dot(n, world - lpos)) / max(dot(_2634, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2706 = _2576.y;\n    float _2708;\n    if (_2706 > 0.0)\n    {\n        _2708 = _2706;\n    }\n    else\n    {\n        _2708 = 1.5 * _2656;\n    }\n    vec4 _2728 = vec4(world + (n * (_2708 * sqrt(1.0 - (_2661 * _2661)))), 1.0);\n    float _2732 = dot(_2634, _2728);\n    float _2735 = _2644.y;\n    if (_2732 < _2735)\n    {\n        return 1.0;\n    }\n    vec2 _2750 = vec2(dot(fa_light_texel(param_4), _2728), dot(fa_light_texel(param_5), _2728)) / vec2(_2732);\n    float _2752 = _2750.x;\n    bool _2755 = _2752 < _2639.x;\n    bool _2764;\n    if (!_2755)\n    {\n        _2764 = _2752 > _2639.z;\n    }\n    else\n    {\n        _2764 = _2755;\n    }\n    bool _2773;\n    if (!_2764)\n    {\n        _2773 = _2750.y < _2639.y;\n    }\n    else\n    {\n        _2773 = _2764;\n    }\n    bool _2782;\n    if (!_2773)\n    {\n        _2782 = _2750.y > _2639.w;\n    }\n    else\n    {\n        _2782 = _2773;\n    }\n    if (_2782)\n    {\n        return 1.0;\n    }\n    float _2788 = _2576.x;\n    float _2790;\n    if (_2788 > 0.0)\n    {\n        _2790 = _2788;\n    }\n    else\n    {\n        _2790 = 1.5 * _2656;\n    }\n    vec2 param_9 = _2750;\n    vec4 param_10 = _2639;\n    float param_11 = _2732 - (_2790 * (1.0 + (0.5 * _2703)));\n    float param_12 = _2656;\n    float param_13 = 1.0;\n    float param_14 = _2644.z * 0.25;\n    float param_15 = (_2656 * min(_2703, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2735, _2644.z);\n    int param_17 = int(_2571.z + 0.5);\n    float param_18 = _2571.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3350 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3356;\n    if (_3350)\n    {\n        _3356 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3356 = _3350;\n    }\n    bool _3362;\n    if (_3356)\n    {\n        _3362 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3362 = _3356;\n    }\n    if (_3362)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3374 = fa_light_texel(param);\n        float _3375 = _3374.z;\n        if (_3375 > 0.5)\n        {\n            traced = true;\n            float _3388 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3394 = ((0.00200000009499490261077880859375 * _3388) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3400 = vec4(world, 1.0);\n            float _3405 = dot(fa_mesh_fs_params[28], _3400);\n            if (_3405 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3422 = vec2(dot(fa_mesh_fs_params[26], _3400), dot(fa_mesh_fs_params[27], _3400)) / vec2(_3405);\n                float _3427 = (_3422.x * 0.5) + 0.5;\n                float _3431;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3431 = (_3422.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3431 = 0.5 - (_3422.y * 0.5);\n                }\n                bool _3447 = _3427 >= 0.0;\n                bool _3453;\n                if (_3447)\n                {\n                    _3453 = _3427 < 1.0;\n                }\n                else\n                {\n                    _3453 = _3447;\n                }\n                bool _3459;\n                if (_3453)\n                {\n                    _3459 = _3431 >= 0.0;\n                }\n                else\n                {\n                    _3459 = _3453;\n                }\n                bool _3465;\n                if (_3459)\n                {\n                    _3465 = _3431 < 1.0;\n                }\n                else\n                {\n                    _3465 = _3459;\n                }\n                if (_3465)\n                {\n                    ivec2 _3472 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3483 = clamp(ivec2(vec2(_3427, _3431) * fa_mesh_fs_params[24].zw), ivec2(0), _3472 - ivec2(1));\n                    float _3487;\n                    if (_3375 < 1.5)\n                    {\n                        _3487 = 1.0;\n                    }\n                    else\n                    {\n                        _3487 = (_3375 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3502 = texelFetch(fa_screen_tex_fa_shadow_smp, _3483, 0);\n                    bool _3505 = _3502.w > 0.5;\n                    bool _3515;\n                    if (_3505)\n                    {\n                        _3515 = abs(_3388 - _3502.x) <= _3394;\n                    }\n                    else\n                    {\n                        _3515 = _3505;\n                    }\n                    if (_3515)\n                    {\n                        best = mod(floor(_3502.z / _3487), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3483 + ivec2(-1);\n                        ivec2 param_2 = _3472;\n                        float param_3 = _3388;\n                        float param_4 = _3394;\n                        float param_5 = _3487;\n                        float param_6 = best;\n                        float _3541 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3541;\n                        ivec2 param_7 = _3483 + ivec2(0, -1);\n                        ivec2 param_8 = _3472;\n                        float param_9 = _3388;\n                        float param_10 = _3394;\n                        float param_11 = _3487;\n                        float param_12 = _3541;\n                        float _3556 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3556;\n                        ivec2 param_13 = _3483 + ivec2(1, -1);\n                        ivec2 param_14 = _3472;\n                        float param_15 = _3388;\n                        float param_16 = _3394;\n                        float param_17 = _3487;\n                        float param_18 = _3556;\n                        float _3571 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3571;\n                        ivec2 param_19 = _3483 + ivec2(-1, 0);\n                        ivec2 param_20 = _3472;\n                        float param_21 = _3388;\n                        float param_22 = _3394;\n                        float param_23 = _3487;\n                        float param_24 = _3571;\n                        float _3586 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3586;\n                        ivec2 param_25 = _3483 + ivec2(1, 0);\n                        ivec2 param_26 = _3472;\n                        float param_27 = _3388;\n                        float param_28 = _3394;\n                        float param_29 = _3487;\n                        float param_30 = _3586;\n                        float _3601 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3601;\n                        ivec2 param_31 = _3483 + ivec2(-1, 1);\n                        ivec2 param_32 = _3472;\n                        float param_33 = _3388;\n                        float param_34 = _3394;\n                        float param_35 = _3487;\n                        float param_36 = _3601;\n                        float _3616 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3616;\n                        ivec2 param_37 = _3483 + ivec2(0, 1);\n                        ivec2 param_38 = _3472;\n                        float param_39 = _3388;\n                        float param_40 = _3394;\n                        float param_41 = _3487;\n                        float param_42 = _3616;\n                        float _3631 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3631;\n                        ivec2 param_43 = _3483 + ivec2(1);\n                        ivec2 param_44 = _3472;\n                        float param_45 = _3388;\n                        float param_46 = _3394;\n                        float param_47 = _3487;\n                        float param_48 = _3631;\n                        float _3646 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3646;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3649 = !traced;\n    bool _3656;\n    if (!_3649)\n    {\n        _3656 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3656 = _3649;\n    }\n    if (_3656)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2075;\n    if (i == 0)\n    {\n        _2075 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2091;\n        if (i == 1)\n        {\n            _2091 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2099;\n            if (i == 2)\n            {\n                _2099 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2099 = fa_shadows[24].w;\n            }\n            _2091 = _2099;\n        }\n        _2075 = _2091;\n    }\n    return _2075;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2378 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2383 = clamp(dot(n, l), 0.0, 1.0);\n    float _2389 = sqrt(1.0 - (_2383 * _2383));\n    float _2397 = min(_2389 / max(_2383, 0.20000000298023223876953125), 4.0);\n    float _2402;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2402 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2402 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2427 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2402 * _2389)), 1.0);\n    float _2434 = _2427.x;\n    bool _2437 = _2434 < fa_shadows[ci * 1 + 16].x;\n    bool _2446;\n    if (!_2437)\n    {\n        _2446 = _2434 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2446 = _2437;\n    }\n    bool _2455;\n    if (!_2446)\n    {\n        _2455 = _2427.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2455 = _2446;\n    }\n    bool _2464;\n    if (!_2455)\n    {\n        _2464 = _2427.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2464 = _2455;\n    }\n    bool _2471;\n    if (!_2464)\n    {\n        _2471 = _2427.z > 1.0;\n    }\n    else\n    {\n        _2471 = _2464;\n    }\n    if (_2471)\n    {\n        return -1.0;\n    }\n    float _2479;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2479 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2479 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2427.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2427.z - ((_2479 * (1.0 + (0.5 * _2397))) / _2378);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2378;\n    float param_5 = _2378 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2397, 3.0)) * 0.5) / _2378;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2857 = int(fa_shadows[25].x + 0.5);\n    if (_2857 < 1)\n    {\n        return 1.0;\n    }\n    float _2872 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2857 - 1;\n    if (_2872 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2884 = _2857 > 1;\n    bool _2891;\n    if (_2884)\n    {\n        _2891 = _2872 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2891 = _2884;\n    }\n    if (_2891)\n    {\n        ci = 1;\n    }\n    bool _2895 = _2857 > 2;\n    bool _2902;\n    if (_2895)\n    {\n        _2902 = _2872 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2902 = _2895;\n    }\n    if (_2902)\n    {\n        ci = 2;\n    }\n    bool _2906 = _2857 > 3;\n    bool _2913;\n    if (_2906)\n    {\n        _2913 = _2872 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2913 = _2906;\n    }\n    if (_2913)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2924 = min(_2857, 4);\n    float _2965;\n    for (int c = ci; c < _2924; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2944 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2944;\n            break;\n        }\n        if (_2944 < 0.0)\n        {\n            continue;\n        }\n        s = _2944;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2965 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2965 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _2984 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _2965, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2872 - (fa_shadow_split_at(param_7) - _2984)) / _2984, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3016;\n        if ((ci + 1) < _2857)\n        {\n            _3016 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3016 = 1.0;\n        }\n        s = mix(s, _3016, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3124 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3130;\n    if (_3124)\n    {\n        _3130 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3130 = _3124;\n    }\n    if (_3130)\n    {\n        float _3144 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3152 = vec4(fa_world_pos, 1.0);\n        float _3158 = dot(fa_mesh_fs_params[28], _3152);\n        if (_3158 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3177 = vec2(dot(fa_mesh_fs_params[26], _3152), dot(fa_mesh_fs_params[27], _3152)) / vec2(_3158);\n            float _3182 = (_3177.x * 0.5) + 0.5;\n            float _3186;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3186 = (_3177.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3186 = 0.5 - (_3177.y * 0.5);\n            }\n            bool _3202 = _3182 >= 0.0;\n            bool _3208;\n            if (_3202)\n            {\n                _3208 = _3182 < 1.0;\n            }\n            else\n            {\n                _3208 = _3202;\n            }\n            bool _3214;\n            if (_3208)\n            {\n                _3214 = _3186 >= 0.0;\n            }\n            else\n            {\n                _3214 = _3208;\n            }\n            bool _3220;\n            if (_3214)\n            {\n                _3220 = _3186 < 1.0;\n            }\n            else\n            {\n                _3220 = _3214;\n            }\n            if (_3220)\n            {\n                vec4 _3245 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3182, _3186) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3248 = _3245.w > 0.5;\n                bool _3264;\n                if (_3248)\n                {\n                    _3264 = abs(_3144 - _3245.x) <= (((0.00200000009499490261077880859375 * _3144) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3264 = _3248;\n                }\n                if (_3264)\n                {\n                    rt_hit = true;\n                    rt_vis = _3245.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3271 = !rt_hit;\n    bool _3278;\n    if (!_3271)\n    {\n        _3278 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3278 = _3271;\n    }\n    if (_3278)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3294;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3294 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3294 = rt_vis;\n        }\n        return _3294;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4024 = fa_mesh_fs_params[24].x < 0.5;\n    bool _4031;\n    if (!_4024)\n    {\n        _4031 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4031 = _4024;\n    }\n    if (_4031)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4044 = fa_light_texel(param);\n    float _4045 = _4044.y;\n    float len = _4045;\n    if (_4045 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4057 = length(world - fa_mesh_fs_params[0].xyz);\n    float _4066 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _4057);\n    if (_4066 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4072 = len;\n    float _4075 = min(_4072, 0.89999997615814208984375 * dist);\n    len = _4075;\n    float _4081 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4057);\n    float _4086 = _4081 + (0.5 * _4075);\n    vec3 _4092 = world + (gn * _4081);\n    float _4094 = fa_shadow_noise();\n    float occ = 0.0;\n    float _4156;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4110 = (float(k) + _4094) * 0.083333335816860198974609375;\n        vec3 _4118 = _4092 + (l * (_4110 * len));\n        vec4 _4124 = vec4(_4118, 1.0);\n        float _4129 = dot(fa_mesh_fs_params[28], _4124);\n        if (_4129 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _4147 = vec2(dot(fa_mesh_fs_params[26], _4124), dot(fa_mesh_fs_params[27], _4124)) / vec2(_4129);\n        float _4151 = _4147.x * 0.5;\n        float _4152 = _4151 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _4156 = (_4147.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _4156 = 0.5 - (_4147.y * 0.5);\n        }\n        bool _4172 = _4152 < 0.0;\n        bool _4179;\n        if (!_4172)\n        {\n            _4179 = _4152 >= 1.0;\n        }\n        else\n        {\n            _4179 = _4172;\n        }\n        bool _4186;\n        if (!_4179)\n        {\n            _4186 = _4156 < 0.0;\n        }\n        else\n        {\n            _4186 = _4179;\n        }\n        bool _4193;\n        if (!_4186)\n        {\n            _4193 = _4156 >= 1.0;\n        }\n        else\n        {\n            _4193 = _4186;\n        }\n        if (_4193)\n        {\n            break;\n        }\n        vec4 _4217 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4152, _4156) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_4217.w < 0.5)\n        {\n            continue;\n        }\n        float _4235 = (dot(fa_mesh_fs_params[29].xyz, _4118) + fa_mesh_fs_params[29].w) - _4217.x;\n        if ((_4235 > _4081) && (_4235 < _4086))\n        {\n            occ = max(occ, (1.0 - (_4110 * _4110)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_4152, 0.5 - _4151), min(_4156, 1.0 - _4156))));\n        }\n    }\n    return 1.0 - (occ * _4066);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _4367 = fa_baked_keep(param);\n    if (_4367 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _4393 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6284 = _4393.color;\n    float _6285 = _4393.attenuation;\n    float _6286 = _4393.shadow;\n    bool _4396 = _4393.type == 0;\n    if (_4396 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _4393.direction;\n        float _4407 = fa_shadow_factor(param_5, param_6);\n        _6286 = _4407;\n        _6284 *= _4407;\n    }\n    else\n    {\n        bool _4418 = _4393.type != 0;\n        bool _4424;\n        if (_4418)\n        {\n            _4424 = _6285 > 0.0;\n        }\n        else\n        {\n            _4424 = _4418;\n        }\n        if (_4424)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _4393.direction;\n            float _4443 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6286 = _4443;\n            _6284 *= _4443;\n        }\n    }\n    bool _4453 = fa_mesh_fs_params[24].x > 0.5;\n    bool _4459;\n    if (_4453)\n    {\n        _4459 = _6285 > 0.0;\n    }\n    else\n    {\n        _4459 = _4453;\n    }\n    if (_4459)\n    {\n        float _4466;\n        if (_4396)\n        {\n            _4466 = 1000000000.0;\n        }\n        else\n        {\n            _4466 = _4393._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _4393.direction;\n        float param_18 = _4466;\n        float _4484 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6286 *= _4484;\n        _6284 *= _4484;\n    }\n    float _4497 = _6285;\n    float _4498 = _4497 * _4367;\n    _6285 = _4498;\n    vec3 _4502 = _6284;\n    vec3 _4503 = _4502 * _4367;\n    _6284 = _4503;\n    return LightSample(_4393.direction, _4503, _4498, _6286, _4393._distance, _4393.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _4517;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _4517 = 1.0;\n    }\n    else\n    {\n        _4517 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _4517;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3044 = int(fa_shadows[25].x + 0.5);\n    float _3054 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3059 = _3044 > 0;\n    bool _3068;\n    if (_3059)\n    {\n        int param = _3044 - 1;\n        _3068 = _3054 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3068 = _3059;\n    }\n    if (_3068)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3074 = _3044 > 1;\n        bool _3081;\n        if (_3074)\n        {\n            _3081 = _3054 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3081 = _3074;\n        }\n        if (_3081)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3087 = _3044 > 2;\n        bool _3094;\n        if (_3087)\n        {\n            _3094 = _3054 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3094 = _3087;\n        }\n        if (_3094)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3100 = _3044 > 3;\n        bool _3107;\n        if (_3100)\n        {\n            _3107 = _3054 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3107 = _3100;\n        }\n        if (_3107)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6105 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6105 = -_6105;\n    }\n    vec3 _5679 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _6105, fa_world_tangent, fa_uv, fa_vertex_color, _5679, gl_FrontFacing);\n    Surface _5687 = fa_standard_surface(param_1);\n    vec3 _6136 = _5687.albedo;\n    float _6137 = _5687.alpha;\n    vec3 _6138 = _5687.normal;\n    float _6139 = _5687.metallic;\n    float _6140 = _5687.roughness;\n    float _6141 = _5687.occlusion;\n    vec3 _6142 = _5687.emission;\n    float _6143 = _5687.clearcoat;\n    float _6144 = _5687.clearcoat_roughness;\n    vec3 _6145 = _5687.sheen_color;\n    float _6146 = _5687.sheen_roughness;\n    float _6147 = _5687.anisotropy;\n    float _6148 = _5687.anisotropy_rotation;\n    float _6149 = _5687.specular;\n    float _6150 = _5687.ior;\n    vec3 _6151 = _5687.specular_color;\n    float _6152 = _5687.transmission;\n    float _6153 = _5687.thickness;\n    vec3 _6154 = _5687.attenuation_color;\n    float _6155 = _5687.attenuation_distance;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6105, fa_world_tangent, fa_uv, fa_vertex_color, _5679, gl_FrontFacing);\n    Surface param_3 = _5687;\n    surface(param_2, param_3);\n    _6136 = param_3.albedo;\n    _6137 = param_3.alpha;\n    _6138 = param_3.normal;\n    _6139 = param_3.metallic;\n    _6140 = param_3.roughness;\n    _6141 = param_3.occlusion;\n    _6142 = param_3.emission;\n    _6143 = param_3.clearcoat;\n    _6144 = param_3.clearcoat_roughness;\n    _6145 = param_3.sheen_color;\n    _6146 = param_3.sheen_roughness;\n    _6147 = param_3.anisotropy;\n    _6148 = param_3.anisotropy_rotation;\n    _6149 = param_3.specular;\n    _6150 = param_3.ior;\n    _6151 = param_3.specular_color;\n    _6152 = param_3.transmission;\n    _6153 = param_3.thickness;\n    _6154 = param_3.attenuation_color;\n    _6155 = param_3.attenuation_distance;\n    vec3 param_4 = fa_world_pos;\n    vec3 param_5 = _6105;\n    vec3 param_6 = param_3.albedo;\n    vec3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _6136 = param_6;\n    _6138 = param_7;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6136;\n    }\n    else\n    {\n        vec3 _5726 = _6138;\n        vec3 _5727 = normalize(_5726);\n        _6138 = _5727;\n        vec3 param_8 = _5727;\n        vec3 lit = (fa_indirect_diffuse(param_8) * _6136) * _6141;\n        int _5746 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5746; ln++)\n        {\n            int param_9 = ln;\n            int _5759 = fa_cl_light(param_9);\n            int param_10 = _5759;\n            if (fa_baked_keep(param_10) <= 0.0)\n            {\n                continue;\n            }\n            int param_11 = _5759;\n            vec3 param_12 = fa_world_pos;\n            vec3 param_13 = _6105;\n            LightSample _5775 = fa_light_shadowed(param_11, param_12, param_13);\n            SurfaceInput param_14 = SurfaceInput(fa_world_pos, _6105, fa_world_tangent, fa_uv, fa_vertex_color, _5679, gl_FrontFacing);\n            Surface param_15 = Surface(_6136, _6137, _6138, _6139, _6140, _6141, _6142, _6143, _6144, _6145, _6146, _6147, _6148, _6149, _6150, _6151, _6152, _6153, _6154, _6155);\n            LightSample param_16 = _5775;\n            lit += light(param_14, param_15, param_16);\n        }\n        result = lit;\n    }\n    vec3 _5790 = result;\n    vec3 _5791 = _5790 + _6142;\n    result = _5791;\n    vec3 param_17 = _5791;\n    vec3 param_18 = fa_world_pos;\n    result = fa_shadow_debug(param_17, param_18);\n    bool _5800 = fa_mesh_fs_params[7].w > 0.0;\n    bool _5807;\n    if (!_5800)\n    {\n        _5807 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _5807 = _5800;\n    }\n    if (_5807)\n    {\n        vec3 _5816 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _5822 = dot(_5816, fa_mesh_fs_params[9].xyz);\n        bool _5826 = fa_mesh_fs_params[9].w > 0.5;\n        float _5827;\n        if (_5826)\n        {\n            _5827 = _5822;\n        }\n        else\n        {\n            _5827 = length(_5816);\n        }\n        float _5839 = _5827 - fa_mesh_fs_params[8].x;\n        if (_5839 > 0.0)\n        {\n            float _5848 = fa_mesh_fs_params[7].w * _5839;\n            float tau = _5848 * _5848;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _5864;\n                if (_5826)\n                {\n                    _5864 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _5822);\n                }\n                else\n                {\n                    _5864 = fa_mesh_fs_params[0].y;\n                }\n                float _5885 = mix(_5864, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _5827, 0.0, 1.0));\n                float _5889 = fa_world_pos.y - _5885;\n                float _5894 = _5885 - fa_mesh_fs_params[8].z;\n                float _5899 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _5902 = _5894 <= 0.0;\n                bool _5903 = !_5902;\n                bool _5909;\n                if (_5903)\n                {\n                    _5909 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _5909 = _5902;\n                }\n                float _5910;\n                if (_5909)\n                {\n                    _5910 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _5910 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _5894, 80.0));\n                }\n                bool _5937;\n                if (_5903)\n                {\n                    _5937 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _5937 = _5902;\n                }\n                float _5938;\n                if (_5937)\n                {\n                    _5938 = fa_mesh_fs_params[8].y * _5894;\n                }\n                else\n                {\n                    _5938 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _5894, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _5963 = _5899 <= 0.0;\n                bool _5970;\n                if (!_5963)\n                {\n                    _5970 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _5970 = _5963;\n                }\n                float _5971;\n                if (_5970)\n                {\n                    _5971 = fa_mesh_fs_params[8].y * _5899;\n                }\n                else\n                {\n                    _5971 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _5899, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _5998;\n                if (abs(_5889) < 0.001000000047497451305389404296875)\n                {\n                    _5998 = _5910;\n                }\n                else\n                {\n                    _5998 = (_5971 - _5938) / _5889;\n                }\n                tau += (_5839 * max(_5998, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    fa_frag_color = vec4(result, _6137);\n}\n\n",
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
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_131",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 11,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_433",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 54,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2085",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
            "inst_name": "_4523",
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
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_skin[192];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _174 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_174 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_174 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_174 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _74 = cross(model[1].xyz, model[2].xyz);\n    float _80 = (dot(model[0].xyz, _74) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_74 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _80, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _80), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _273 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _391 = _273.world_pos;\n    fa_world_pos = _391;\n    fa_world_normal = _273.world_normal;\n    fa_world_tangent = _273.world_tangent;\n    fa_uv = _273.uv;\n    fa_vertex_color = _273.color;\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_391, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1361 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1368;\n    if (!_1361)\n    {\n        _1368 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1368 = _1361;\n    }\n    bool _1376;\n    if (!_1368)\n    {\n        _1376 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1376 = _1368;\n    }\n    bool _1383;\n    if (!_1376)\n    {\n        _1383 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1383 = _1376;\n    }\n    bool _1390;\n    if (!_1383)\n    {\n        _1390 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1390 = _1383;\n    }\n    if (_1390)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1400 = vec4(world_pos, 1.0);\n    float _1406 = dot(fa_mesh_fs_params[16], _1400);\n    if (!(_1406 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1428 = vec2(dot(fa_mesh_fs_params[14], _1400), dot(fa_mesh_fs_params[15], _1400)) / vec2(_1406);\n    int _1432 = int(fa_mesh_fs_params[18].x);\n    int _1436 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1436) + clamp(int(floor(((_1428.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1436 - 1)) * _1432)) + clamp(int(floor(((_1428.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1432 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1512 = fa_cluster_texel(param);\n    return ivec2(int(_1512.x), int(_1512.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _4312 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _4315 = fwidth(_4312);\n    bool _4318 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4325;\n    if (!_4318)\n    {\n        _4325 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _4325 = _4318;\n    }\n    if (_4325)\n    {\n        fa_rt_slope = min(1.5 * _4315, 0.100000001490116119384765625 * _4312);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _4341 = fa_cluster_lookup(param);\n    fa_cl_slot = _4341.x;\n    fa_cl_local = _4341.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _4572 = fa_linear_to_srgb(param);\n        c = _4572;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _4580 = fa_srgb_to_linear(param_1);\n            c = _4580;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _316;\n    if (i.front_facing)\n    {\n        _316 = i.world_normal;\n    }\n    else\n    {\n        _316 = -i.world_normal;\n    }\n    vec3 _340 = normalize(i.world_tangent.xyz - (_316 * dot(_316, i.world_tangent.xyz)));\n    vec3 _367 = normalize(((_340 * m.x) + ((cross(_316, _340) * i.world_tangent.w) * m.y)) + (_316 * m.z));\n    vec3 _370;\n    if (i.front_facing)\n    {\n        _370 = _367;\n    }\n    else\n    {\n        _370 = -_367;\n    }\n    return _370;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _4612 = fa_tex_fix(param_2, param_3);\n    vec4 _6490 = base_t;\n    _6490.x = _4612.x;\n    _6490.y = _4612.y;\n    _6490.z = _4612.z;\n    base_t = _6490;\n    vec4 _4626 = (_6490 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6304 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _4660 = fa_tex_fix(param_6, param_7);\n        vec3 _4663 = (_4660 * 2.0) - vec3(1.0);\n        vec2 _4668 = _4663.xy * fa_mesh_fs_params[6].x;\n        vec3 _6498 = _4663;\n        _6498.x = _4668.x;\n        _6498.y = _4668.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _6498;\n        _6304 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _4698 = fa_tex_fix(param_12, param_13);\n    vec4 _6501 = mrt;\n    _6501.x = _4698.x;\n    _6501.y = _4698.y;\n    _6501.z = _4698.z;\n    mrt = _6501;\n    vec4 _4728 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _4728.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _4739 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _4771 = fa_tex_fix(param_20, param_21);\n    float _6309 = fa_mesh_fs_params[20].x;\n    float _6310 = fa_mesh_fs_params[20].y;\n    float _6313 = fa_mesh_fs_params[20].z;\n    float _6312 = fa_mesh_fs_params[21].w;\n    float _6315 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6309 *= _4739.y;\n            _6310 *= _4739.z;\n            _6312 *= _4728.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6313 *= mrt.x;\n            _6315 *= mrt.w;\n        }\n    }\n    return Surface(_4626.xyz, _4626.w, _6304, clamp(fa_mesh_fs_params[5].x * _4698.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _4698.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_4739.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _4771), _6309, _6310, fa_mesh_fs_params[21].xyz, _6312, _6313, fa_mesh_fs_params[20].w, _6315, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1592 = rect.zw - rect.xy;\n    vec2 _1596 = _1592 * atlas;\n    vec2 _1600 = ddx * _1596;\n    vec2 _1604 = ddy * _1596;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1592), clamp(0.5 * log2(max(max(dot(_1600, _1600), dot(_1604, _1604)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1637 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1644;\n    if (!_1637)\n    {\n        _1644 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1644 = _1637;\n    }\n    if (_1644)\n    {\n        return;\n    }\n    vec3 _1650 = dFdx(world_pos);\n    vec3 _1653 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1657 = fa_cluster_texel(param);\n    int _1661 = int(_1657.w);\n    if (_1661 < 1)\n    {\n        return;\n    }\n    int _1671 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1671;\n    vec4 _1675 = fa_light_texel(param_1);\n    vec2 _1678 = _1675.yz;\n    int _1682 = int(_1675.w);\n    int param_2 = _1671 + 1;\n    vec4 _1687 = fa_light_texel(param_2);\n    float _1688 = _1687.x;\n    int _1694 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1698 = int(_1657.z);\n    vec3 _1963;\n    for (int k = 0; k < _1661; k++)\n    {\n        int _1711 = _1698 + k;\n        int param_3 = _1682 + (_1711 >> 2);\n        int _1728 = (_1671 + 2) + (int(fa_light_texel(param_3)[_1711 & 3]) * 7);\n        int param_4 = _1728 + 6;\n        vec4 _1733 = fa_light_texel(param_4);\n        if (((int(_1733.w + 0.5) >> _1694) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1728;\n        vec4 _1748 = fa_light_texel(param_5);\n        int param_6 = _1728 + 1;\n        vec4 _1753 = fa_light_texel(param_6);\n        int param_7 = _1728 + 2;\n        vec4 _1758 = fa_light_texel(param_7);\n        vec3 _1761 = _1748.xyz;\n        float _1766 = dot(_1761, world_pos) + _1748.w;\n        vec3 _1768 = _1753.xyz;\n        float _1773 = dot(_1768, world_pos) + _1753.w;\n        vec3 _1775 = _1758.xyz;\n        float _1780 = dot(_1775, world_pos) + _1758.w;\n        bool _1785 = abs(_1766) > 0.5;\n        bool _1793;\n        if (!_1785)\n        {\n            _1793 = abs(_1773) > 0.5;\n        }\n        else\n        {\n            _1793 = _1785;\n        }\n        bool _1801;\n        if (!_1793)\n        {\n            _1801 = abs(_1780) > 0.5;\n        }\n        else\n        {\n            _1801 = _1793;\n        }\n        if (_1801)\n        {\n            continue;\n        }\n        float _1816 = clamp(dot(geo_normal, normalize(_1775)) * _1733.z, 0.0, 1.0);\n        if (_1816 <= 0.0)\n        {\n            continue;\n        }\n        float _1836 = (clamp((0.5 - abs(_1780)) * 10.0, 0.0, 1.0) * _1816) * _1733.x;\n        vec2 _1844 = vec2(_1766 + 0.5, 0.5 - _1773);\n        vec2 _1854 = vec2(dot(_1761, _1650), dot(_1768, _1650));\n        vec2 _1864 = vec2(dot(_1761, _1653), dot(_1768, _1653));\n        int param_8 = _1728 + 5;\n        vec4 _1869 = fa_light_texel(param_8);\n        int param_9 = _1728 + 3;\n        vec4 _1874 = fa_light_texel(param_9);\n        int param_10 = _1728 + 4;\n        vec4 _1879 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1869.xyz;\n        bool _1889 = _1874.z > _1874.x;\n        if (_1889)\n        {\n            vec4 param_11 = _1874;\n            vec2 param_12 = _1844;\n            vec2 param_13 = _1678;\n            vec2 param_14 = _1854;\n            vec2 param_15 = _1864;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1688 > 0.5) && (_1688 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1915 = fa_dc_to_linear(param_16);\n                vec4 _6392 = tx;\n                _6392.x = _1915.x;\n                _6392.y = _1915.y;\n                _6392.z = _1915.z;\n                tx = _6392;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1836 * tex_a) * _1869.w, 0.0, 1.0)));\n        if (_1879.z > _1879.x)\n        {\n            vec4 param_17 = _1879;\n            vec2 param_18 = _1844;\n            vec2 param_19 = _1678;\n            vec2 param_20 = _1854;\n            vec2 param_21 = _1864;\n            vec4 _1959 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1688 > 1.5)\n            {\n                vec3 param_22 = _1959.xyz;\n                vec3 _1969 = fa_dc_to_srgb(param_22);\n                _1963 = _1969;\n            }\n            else\n            {\n                _1963 = _1959.xyz;\n            }\n            vec3 _1978 = (_1963 * 2.0) - vec3(1.0);\n            vec2 _1983 = _1978.xy * _1733.y;\n            vec3 _2005 = (normalize(_1761) * _1983.x) + (normalize(_1768) * _1983.y);\n            vec3 _2008 = normalize(normal);\n            normal = normalize(mix(_2008, normalize((_2008 * max(_1978.z, 0.0500000007450580596923828125)) + (_2005 - (_2008 * dot(_2008, _2005)))), vec3(clamp(_1836 * (_1889 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3775 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3775;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _3884 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _3890 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_3884 > 0.0005000000237487256526947021484375)\n    {\n        if (_3890)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3884;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _3884;\n        }\n    }\n    bool _3942 = fa_mesh_fs_params[42].w > 0.0;\n    if (_3942)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _3973 = fa_mesh_fs_params[47].w > 0.0;\n    if (_3973)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_3890 || _3942) || _3973)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3795 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3798 = _3795.x;\n    float _3800 = _3795.z;\n    vec2 e = vec2(_3798, _3800);\n    if (_3795.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3800)) * ((_3798 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3798)) * ((_3800 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _4885 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _4890 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _4895 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _4900 = fa_light_texel(param_3);\n    bool _4903 = _4900.z < 0.5;\n    bool _4911;\n    if (!_4903)\n    {\n        _4911 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _4911 = _4903;\n    }\n    if (_4911)\n    {\n        return vec3(0.0);\n    }\n    float _4918 = max(_4885.w, 9.9999997473787516355514526367188e-05);\n    vec3 _4921 = _4890.xyz;\n    vec3 _4925 = _4885.xyz;\n    vec3 _4929 = (fa_world_pos - _4925) / vec3(_4918);\n    vec3 _4938 = min(_4929 + vec3(0.5), (_4921 - vec3(0.5)) - _4929);\n    float _4947 = min(_4938.x, min(_4938.y, _4938.z));\n    if (!(_4947 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _4962 = _4921 - vec3(1.0);\n    vec3 _4963 = clamp(_4929, vec3(0.0), _4962);\n    vec3 _4971 = min(floor(_4963), max(_4921 - vec3(2.0), vec3(0.0)));\n    vec3 _4975 = _4963 - _4971;\n    vec3 _4987 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _4918));\n    int _4992 = int(_4895.y + 0.5);\n    float _4997 = 0.3257350027561187744140625 * n.y;\n    float _5001 = 0.3257350027561187744140625 * n.z;\n    float _5005 = 0.3257350027561187744140625 * n.x;\n    float _5012 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _5019 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _5028 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _5035 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _5048 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _5055 = 8 + int(_4900.w);\n    float _5082;\n    float _5095;\n    float _5109;\n    for (int k = 0; k < _5055; k++)\n    {\n        float _5068 = float(k & 1);\n        float _5072 = float((k >> 1) & 1);\n        float _5076 = float((k >> 2) & 1);\n        if (_5068 > 0.5)\n        {\n            _5082 = _4975.x;\n        }\n        else\n        {\n            _5082 = 1.0 - _4975.x;\n        }\n        if (_5072 > 0.5)\n        {\n            _5095 = _4975.y;\n        }\n        else\n        {\n            _5095 = 1.0 - _4975.y;\n        }\n        if (_5076 > 0.5)\n        {\n            _5109 = _4975.z;\n        }\n        else\n        {\n            _5109 = 1.0 - _4975.z;\n        }\n        float _5119 = (_5082 * _5095) * _5109;\n        if (!(_5119 > 0.0))\n        {\n            continue;\n        }\n        vec3 _5132 = min(_4971 + vec3(_5068, _5072, _5076), _4962);\n        int _5152 = int(((_4895.x + _5132.x) + (_4890.x * (_5132.y + (_4890.y * _5132.z)))) + 0.5);\n        vec2 _5167 = vec2(float(_5152 % _4992) * 10.0, 1024.0 + (float(_5152 / _4992) * 11.0));\n        vec2 param_4 = _5167 + vec2(9.5, 10.5);\n        vec4 _5175 = fa_gi_fetch(param_4);\n        bool _5178 = _5175.y < 0.5;\n        bool _5187;\n        if (!_5178)\n        {\n            _5187 = _5175.x > _4900.y;\n        }\n        else\n        {\n            _5187 = _5178;\n        }\n        if (_5187)\n        {\n            continue;\n        }\n        vec3 _5199 = _4987 - (_4925 + (_5132 * _4918));\n        float _5202 = length(_5199);\n        vec3 _5208 = _5199 / vec3(max(_5202, 9.9999997473787516355514526367188e-05));\n        float _5218 = max(9.9999997473787516355514526367188e-05, (dot(-_5208, n) + 1.0) * 0.5);\n        float w = _5119 * (_5218 * _5218);\n        vec3 param_5 = _5208;\n        vec2 param_6 = (_5167 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _5238 = fa_gi_fetch(param_6);\n        float _5245 = _5202 / max(_4895.z, 9.9999997473787516355514526367188e-05);\n        float _5248 = _5238.x;\n        if (_5245 > _5248)\n        {\n            float _5261 = max(_5238.y - (_5248 * _5248), 0.0);\n            float _5266 = _5245 - _5248;\n            float _5275 = _5261 / max(_5261 + (_5266 * _5266), 9.9999999600419720025001879548654e-13);\n            w *= ((_5275 * _5275) * _5275);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _5167 + vec2(0.5, 10.5);\n        vec2 param_8 = _5167 + vec2(1.5, 10.5);\n        vec2 param_9 = _5167 + vec2(2.5, 10.5);\n        vec2 param_10 = _5167 + vec2(3.5, 10.5);\n        vec2 param_11 = _5167 + vec2(4.5, 10.5);\n        vec2 param_12 = _5167 + vec2(5.5, 10.5);\n        vec2 param_13 = _5167 + vec2(6.5, 10.5);\n        vec2 param_14 = _5167 + vec2(7.5, 10.5);\n        vec2 param_15 = _5167 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _4997)) + (fa_gi_fetch(param_9).xyz * _5001)) + (fa_gi_fetch(param_10).xyz * _5005)) + (fa_gi_fetch(param_11).xyz * _5012)) + (fa_gi_fetch(param_12).xyz * _5019)) + (fa_gi_fetch(param_13).xyz * _5028)) + (fa_gi_fetch(param_14).xyz * _5035)) + (fa_gi_fetch(param_15).xyz * _5048)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_4947 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _5403;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _5403 = _4900.x;\n    }\n    else\n    {\n        _5403 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_4895.w * _5403);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _5427 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _5432 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _5437 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _5437) && (k < 8); k++)\n    {\n        int param = _5432 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _5427;\n        vec3 _5462 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5467 = param_3 * left;\n        acc += (_5462 * _5467);\n        left -= _5467;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _5496 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5496;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _5538 = vec4(fa_world_pos, 1.0);\n        vec2 _5557 = vec2(dot(fa_mesh_fs_params[26], _5538), dot(fa_mesh_fs_params[27], _5538)) / vec2(max(dot(fa_mesh_fs_params[28], _5538), 9.9999997473787516355514526367188e-05));\n        float _5566;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5566 = (_5557.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5566 = 0.5 - (_5557.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_5557.x * 0.5) + 0.5, _5566) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4282;\n    if (fa_lm.z > 0.5)\n    {\n        _4282 = 0.0;\n    }\n    else\n    {\n        _4282 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _4293 = _4282 < 1.0;\n    bool _4299;\n    if (_4293)\n    {\n        int param = li;\n        _4299 = fa_light_baked(param);\n    }\n    else\n    {\n        _4299 = _4293;\n    }\n    return _4299 ? _4282 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _611 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _624 = (c - (ru * hx)) - p;\n        vec3 _630 = ru * (2.0 * hx);\n        float _636 = max(dot(_630, _630), 9.9999999392252902907785028219223e-09);\n        float _640 = dot(_624, _630);\n        float t = clamp((-_640) / _636, 0.0, 1.0);\n        if (_611)\n        {\n            float _655 = dot(r, _630);\n            float _661 = _636 - (_655 * _655);\n            if (abs(_661) > (9.9999997473787516355514526367188e-06 * _636))\n            {\n                t = clamp(((dot(r, _624) * _655) - _640) / _661, 0.0, 1.0);\n            }\n        }\n        return (p + _624) + (_630 * t);\n    }\n    vec3 q = p;\n    float _693 = dot(r, axis);\n    bool _701;\n    if (_611)\n    {\n        _701 = abs(_693) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _701 = _611;\n    }\n    if (_701)\n    {\n        float _711 = dot(c - p, axis) / _693;\n        if (_711 > 0.0)\n        {\n            q = p + (r * _711);\n        }\n    }\n    vec3 _724 = q - c;\n    vec2 xy = vec2(dot(_724, ru), dot(_724, uu));\n    if (shape > 0.5)\n    {\n        float _739 = length(xy);\n        if (_739 > hx)\n        {\n            xy *= (hx / _739);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _531 = dot(d, right);\n    float _535 = dot(d, up);\n    float _546;\n    if (((_531 * _531) + (_535 * _535)) > 1.0000000133514319600180897396058e-10)\n    {\n        _546 = atan(_535, _531) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _546 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_546 - floor(_546)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _382 = abs(d);\n    float _384 = _382.x;\n    float _386 = _382.y;\n    bool _387 = _384 >= _386;\n    bool _395;\n    if (_387)\n    {\n        _395 = _384 >= _382.z;\n    }\n    else\n    {\n        _395 = _387;\n    }\n    int _396;\n    if (_395)\n    {\n        _396 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _410;\n        if (_386 >= _382.z)\n        {\n            _410 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _410 = (d.z > 0.0) ? 4 : 5;\n        }\n        _396 = _410;\n    }\n    return _396;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _777 = fa_light_base(param);\n    bool _781 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _777;\n    vec4 _785 = fa_light_texel(param_1);\n    int param_2 = _777 + 1;\n    vec4 _790 = fa_light_texel(param_2);\n    float _793 = _790.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _805 = _781 && (_793 > 2.5);\n    fa_light_is_area = _805;\n    bool _807 = _793 < 0.5;\n    vec3 l;\n    if (_807)\n    {\n        l = normalize(_785.xyz);\n        if (_781)\n        {\n            int param_3 = _777 + 6;\n            vec4 _821 = fa_light_texel(param_3);\n            if (_821.z > 0.5)\n            {\n                int param_4 = _777 + 4;\n                vec4 _831 = fa_light_texel(param_4);\n                int param_5 = _777 + 5;\n                vec4 _836 = fa_light_texel(param_5);\n                vec2 param_6 = _821.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _831.xyz) * _831.w, (-dot(world_pos, _836.xyz)) * _836.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _866 = _785.xyz;\n        vec3 _868 = _866 - world_pos;\n        vec3 to_light = _868;\n        float _871 = length(_868);\n        float reach = _871;\n        bool front = true;\n        if (_805)\n        {\n            int param_8 = _777 + 7;\n            reach = max(_871 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _777 + 4;\n            vec4 _895 = fa_light_texel(param_9);\n            int param_10 = _777 + 5;\n            vec4 _900 = fa_light_texel(param_10);\n            int param_11 = _777 + 6;\n            vec4 _905 = fa_light_texel(param_11);\n            float _906 = _905.w;\n            int param_12 = _777 + 2;\n            vec3 _913 = normalize(fa_light_texel(param_12).xyz);\n            bool _915 = _906 > 1.5;\n            bool _923;\n            if (!_915)\n            {\n                _923 = dot(_913, to_light) < 0.0;\n            }\n            else\n            {\n                _923 = _915;\n            }\n            front = _923;\n            vec3 r = vec3(0.0);\n            vec3 _932 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _936 = dot(n, n) > 0.5;\n            bool _944;\n            if (_936)\n            {\n                _944 = dot(_932, _932) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _944 = _936;\n            }\n            if (_944)\n            {\n                r = reflect(-normalize(_932), normalize(n));\n            }\n            vec3 param_13 = _866;\n            vec3 param_14 = _913;\n            vec3 param_15 = _895.xyz;\n            vec3 param_16 = _900.xyz;\n            float param_17 = _895.w;\n            float param_18 = _900.w;\n            float param_19 = _906;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _980 = length(to_light);\n        dist = _980;\n        l = to_light / vec3(max(_980, 9.9999997473787516355514526367188e-05));\n        float _994 = reach / max(_785.w, 0.001000000047497451305389404296875);\n        float _1000 = clamp(1.0 - (_994 * _994), 0.0, 1.0);\n        float _1002;\n        if (front)\n        {\n            _1002 = _1000 * _1000;\n        }\n        else\n        {\n            _1002 = 0.0;\n        }\n        atten = _1002;\n        bool _1013 = _793 < 2.5;\n        if ((_793 > 1.5) && _1013)\n        {\n            int param_22 = _777 + 2;\n            vec4 _1021 = fa_light_texel(param_22);\n            float _1031 = _1021.w;\n            int param_23 = _777 + 3;\n            vec4 _1036 = fa_light_texel(param_23);\n            float _1037 = _1036.x;\n            float cos_inner = _1037;\n            if (_1037 > 1.5)\n            {\n                cos_inner = mix(_1031, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1031, cos_inner, dot(-l, normalize(_1021.xyz)));\n        }\n        if (_781 && (_793 < 1.5))\n        {\n            int param_24 = _777 + 6;\n            vec4 _1061 = fa_light_texel(param_24);\n            if (_1061.z > 0.5)\n            {\n                vec3 _1069 = -to_light;\n                int param_25 = _777 + 4;\n                int param_26 = _777 + 5;\n                vec3 _1083 = fa_light_texel(param_25).xyz;\n                vec3 _1087 = fa_light_texel(param_26).xyz;\n                vec3 _1096 = vec3(dot(_1069, _1083), dot(_1069, _1087), dot(_1069, cross(_1083, _1087)));\n                vec3 param_27 = _1096;\n                int _1100 = fa_cube_face(param_27);\n                int param_28 = _1100;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1127 = vec2(dot(_1096, cross(param_29, param_30)), dot(_1096, param_30)) / vec2(max(dot(_1096, param_29), 9.9999997473787516355514526367188e-05));\n                int _1131 = _1100 / 3;\n                vec2 param_31 = _1061.xy + (vec2(float(_1100 - (_1131 * 3)), float(_1131)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1127.x), 0.5 - (0.5 * _1127.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _777 + 7;\n            vec4 _1161 = fa_light_texel(param_33);\n            if (_1161.z > 0.5)\n            {\n                int param_34 = _777 + 2;\n                int param_35 = _777 + 4;\n                int param_36 = _777 + 5;\n                vec2 param_37 = _1161.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_781 && _1013)\n            {\n                int param_42 = _777 + 6;\n                vec4 _1208 = fa_light_texel(param_42);\n                int param_43 = _777 + 7;\n                vec4 _1213 = fa_light_texel(param_43);\n                bool _1216 = _1208.z > 0.5;\n                bool _1223;\n                if (!_1216)\n                {\n                    _1223 = _1213.z > 0.5;\n                }\n                else\n                {\n                    _1223 = _1216;\n                }\n                if (_1223)\n                {\n                    int param_44 = _777 + 2;\n                    vec4 _1230 = fa_light_texel(param_44);\n                    vec3 _1234 = normalize(_1230.xyz);\n                    int param_45 = _777 + 4;\n                    vec4 _1239 = fa_light_texel(param_45);\n                    int param_46 = _777 + 5;\n                    vec4 _1244 = fa_light_texel(param_46);\n                    if (_1216)\n                    {\n                        vec3 _1252 = -to_light;\n                        float _1259 = _1230.w;\n                        float _1275 = 0.5 / max(dot(_1252, _1234) * (sqrt(max(1.0 - (_1259 * _1259), 0.0)) / max(_1259, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1208.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1252, _1239.xyz) * _1275), 0.5 - (dot(_1252, _1244.xyz) * _1275));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1213.z > 0.5)\n                    {\n                        vec2 param_49 = _1213.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1234;\n                        vec3 param_52 = _1239.xyz;\n                        vec3 param_53 = _1244.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6258 = _790.xyz * atten;\n    if (_781)\n    {\n        _6258 *= fa_light_tint;\n    }\n    int _1343;\n    if (_807)\n    {\n        _1343 = 0;\n    }\n    else\n    {\n        _1343 = ((_793 > 1.5) && (_793 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6258, atten, 1.0, dist, _1343);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3317 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3320 = _3317.w > 0.5;\n    bool _3330;\n    if (_3320)\n    {\n        _3330 = abs(d - _3317.x) <= tol;\n    }\n    else\n    {\n        _3330 = _3320;\n    }\n    if (_3330)\n    {\n        best = min(best, mod(floor(_3317.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2132 = fa_shadow_depth(param, param_1);\n    float _2136;\n    if (conv.x < 0.5)\n    {\n        _2136 = _2132;\n    }\n    else\n    {\n        _2136 = (conv.y * conv.z) / (conv.z - (_2132 * (conv.z - conv.y)));\n    }\n    return _2136;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2182 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2188 = vec2(cos(_2182), sin(_2182));\n    vec2 dir = _2188;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2197;\n        if (k < 0.0)\n        {\n            _2197 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2197 = k;\n        }\n        float _2216 = clamp((_2197 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2235 = sqrt((float(i) + 0.5) * 0.0625) * _2216;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2235));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2249 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2249 < (zr - (_2235 * plane)))\n            {\n                sum += _2249;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2277 = sum / cnt;\n        float _2287;\n        if (k < 0.0)\n        {\n            _2287 = (-k) / max(_2277, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2287 = k;\n        }\n        radius = clamp(((max(zr - _2277, 0.0) * unit) * _2287) / texel_m, 1.5, 16.0);\n        dir = _2188;\n    }\n    float lit = 0.0;\n    int _2313 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2313; i_1++)\n    {\n        float _2332 = sqrt((float(i_1) + 0.5) / float(_2313)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2332));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2332 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2313);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2537 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2544;\n    if (!_2537)\n    {\n        _2544 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2544 = _2537;\n    }\n    if (_2544)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2557 = fa_light_texel(param);\n    float _2558 = _2557.x;\n    if (_2558 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2567 = int(_2558 + 0.5);\n    int param_1 = _2567;\n    vec4 _2571 = fa_light_texel(param_1);\n    int param_2 = _2567 + 1;\n    vec4 _2576 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2579 = _2571.y;\n    if (_2579 > 0.0)\n    {\n        float _2596 = 1.0 - smoothstep(0.75 * _2579, _2579, length(world - fa_shadows[27].xyz));\n        fade = _2596;\n        if (_2596 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2571.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2620 = (_2567 + 2) + (face * 6);\n    int param_4 = _2620;\n    int param_5 = _2620 + 1;\n    int param_6 = _2620 + 3;\n    vec4 _2634 = fa_light_texel(param_6);\n    int param_7 = _2620 + 4;\n    vec4 _2639 = fa_light_texel(param_7);\n    int param_8 = _2620 + 5;\n    vec4 _2644 = fa_light_texel(param_8);\n    float _2656 = _2644.x * max(dot(_2634, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2661 = clamp(dot(n, l), 0.0, 1.0);\n    float _2684 = clamp(dot(n, _2634.xyz), -1.0, 1.0);\n    float _2703 = min(sqrt(1.0 - (_2684 * _2684)) / max(abs(dot(n, world - lpos)) / max(dot(_2634, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2706 = _2576.y;\n    float _2708;\n    if (_2706 > 0.0)\n    {\n        _2708 = _2706;\n    }\n    else\n    {\n        _2708 = 1.5 * _2656;\n    }\n    vec4 _2728 = vec4(world + (n * (_2708 * sqrt(1.0 - (_2661 * _2661)))), 1.0);\n    float _2732 = dot(_2634, _2728);\n    float _2735 = _2644.y;\n    if (_2732 < _2735)\n    {\n        return 1.0;\n    }\n    vec2 _2750 = vec2(dot(fa_light_texel(param_4), _2728), dot(fa_light_texel(param_5), _2728)) / vec2(_2732);\n    float _2752 = _2750.x;\n    bool _2755 = _2752 < _2639.x;\n    bool _2764;\n    if (!_2755)\n    {\n        _2764 = _2752 > _2639.z;\n    }\n    else\n    {\n        _2764 = _2755;\n    }\n    bool _2773;\n    if (!_2764)\n    {\n        _2773 = _2750.y < _2639.y;\n    }\n    else\n    {\n        _2773 = _2764;\n    }\n    bool _2782;\n    if (!_2773)\n    {\n        _2782 = _2750.y > _2639.w;\n    }\n    else\n    {\n        _2782 = _2773;\n    }\n    if (_2782)\n    {\n        return 1.0;\n    }\n    float _2788 = _2576.x;\n    float _2790;\n    if (_2788 > 0.0)\n    {\n        _2790 = _2788;\n    }\n    else\n    {\n        _2790 = 1.5 * _2656;\n    }\n    vec2 param_9 = _2750;\n    vec4 param_10 = _2639;\n    float param_11 = _2732 - (_2790 * (1.0 + (0.5 * _2703)));\n    float param_12 = _2656;\n    float param_13 = 1.0;\n    float param_14 = _2644.z * 0.25;\n    float param_15 = (_2656 * min(_2703, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2735, _2644.z);\n    int param_17 = int(_2571.z + 0.5);\n    float param_18 = _2571.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3350 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3356;\n    if (_3350)\n    {\n        _3356 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3356 = _3350;\n    }\n    bool _3362;\n    if (_3356)\n    {\n        _3362 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3362 = _3356;\n    }\n    if (_3362)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3374 = fa_light_texel(param);\n        float _3375 = _3374.z;\n        if (_3375 > 0.5)\n        {\n            traced = true;\n            float _3388 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3394 = ((0.00200000009499490261077880859375 * _3388) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3400 = vec4(world, 1.0);\n            float _3405 = dot(fa_mesh_fs_params[28], _3400);\n            if (_3405 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3422 = vec2(dot(fa_mesh_fs_params[26], _3400), dot(fa_mesh_fs_params[27], _3400)) / vec2(_3405);\n                float _3427 = (_3422.x * 0.5) + 0.5;\n                float _3431;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3431 = (_3422.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3431 = 0.5 - (_3422.y * 0.5);\n                }\n                bool _3447 = _3427 >= 0.0;\n                bool _3453;\n                if (_3447)\n                {\n                    _3453 = _3427 < 1.0;\n                }\n                else\n                {\n                    _3453 = _3447;\n                }\n                bool _3459;\n                if (_3453)\n                {\n                    _3459 = _3431 >= 0.0;\n                }\n                else\n                {\n                    _3459 = _3453;\n                }\n                bool _3465;\n                if (_3459)\n                {\n                    _3465 = _3431 < 1.0;\n                }\n                else\n                {\n                    _3465 = _3459;\n                }\n                if (_3465)\n                {\n                    ivec2 _3472 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3483 = clamp(ivec2(vec2(_3427, _3431) * fa_mesh_fs_params[24].zw), ivec2(0), _3472 - ivec2(1));\n                    float _3487;\n                    if (_3375 < 1.5)\n                    {\n                        _3487 = 1.0;\n                    }\n                    else\n                    {\n                        _3487 = (_3375 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3502 = texelFetch(fa_screen_tex_fa_shadow_smp, _3483, 0);\n                    bool _3505 = _3502.w > 0.5;\n                    bool _3515;\n                    if (_3505)\n                    {\n                        _3515 = abs(_3388 - _3502.x) <= _3394;\n                    }\n                    else\n                    {\n                        _3515 = _3505;\n                    }\n                    if (_3515)\n                    {\n                        best = mod(floor(_3502.z / _3487), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3483 + ivec2(-1);\n                        ivec2 param_2 = _3472;\n                        float param_3 = _3388;\n                        float param_4 = _3394;\n                        float param_5 = _3487;\n                        float param_6 = best;\n                        float _3541 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3541;\n                        ivec2 param_7 = _3483 + ivec2(0, -1);\n                        ivec2 param_8 = _3472;\n                        float param_9 = _3388;\n                        float param_10 = _3394;\n                        float param_11 = _3487;\n                        float param_12 = _3541;\n                        float _3556 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3556;\n                        ivec2 param_13 = _3483 + ivec2(1, -1);\n                        ivec2 param_14 = _3472;\n                        float param_15 = _3388;\n                        float param_16 = _3394;\n                        float param_17 = _3487;\n                        float param_18 = _3556;\n                        float _3571 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3571;\n                        ivec2 param_19 = _3483 + ivec2(-1, 0);\n                        ivec2 param_20 = _3472;\n                        float param_21 = _3388;\n                        float param_22 = _3394;\n                        float param_23 = _3487;\n                        float param_24 = _3571;\n                        float _3586 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3586;\n                        ivec2 param_25 = _3483 + ivec2(1, 0);\n                        ivec2 param_26 = _3472;\n                        float param_27 = _3388;\n                        float param_28 = _3394;\n                        float param_29 = _3487;\n                        float param_30 = _3586;\n                        float _3601 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3601;\n                        ivec2 param_31 = _3483 + ivec2(-1, 1);\n                        ivec2 param_32 = _3472;\n                        float param_33 = _3388;\n                        float param_34 = _3394;\n                        float param_35 = _3487;\n                        float param_36 = _3601;\n                        float _3616 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3616;\n                        ivec2 param_37 = _3483 + ivec2(0, 1);\n                        ivec2 param_38 = _3472;\n                        float param_39 = _3388;\n                        float param_40 = _3394;\n                        float param_41 = _3487;\n                        float param_42 = _3616;\n                        float _3631 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3631;\n                        ivec2 param_43 = _3483 + ivec2(1);\n                        ivec2 param_44 = _3472;\n                        float param_45 = _3388;\n                        float param_46 = _3394;\n                        float param_47 = _3487;\n                        float param_48 = _3631;\n                        float _3646 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3646;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3649 = !traced;\n    bool _3656;\n    if (!_3649)\n    {\n        _3656 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3656 = _3649;\n    }\n    if (_3656)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2075;\n    if (i == 0)\n    {\n        _2075 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2091;\n        if (i == 1)\n        {\n            _2091 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2099;\n            if (i == 2)\n            {\n                _2099 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2099 = fa_shadows[24].w;\n            }\n            _2091 = _2099;\n        }\n        _2075 = _2091;\n    }\n    return _2075;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2378 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2383 = clamp(dot(n, l), 0.0, 1.0);\n    float _2389 = sqrt(1.0 - (_2383 * _2383));\n    float _2397 = min(_2389 / max(_2383, 0.20000000298023223876953125), 4.0);\n    float _2402;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2402 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2402 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2427 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2402 * _2389)), 1.0);\n    float _2434 = _2427.x;\n    bool _2437 = _2434 < fa_shadows[ci * 1 + 16].x;\n    bool _2446;\n    if (!_2437)\n    {\n        _2446 = _2434 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2446 = _2437;\n    }\n    bool _2455;\n    if (!_2446)\n    {\n        _2455 = _2427.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2455 = _2446;\n    }\n    bool _2464;\n    if (!_2455)\n    {\n        _2464 = _2427.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2464 = _2455;\n    }\n    bool _2471;\n    if (!_2464)\n    {\n        _2471 = _2427.z > 1.0;\n    }\n    else\n    {\n        _2471 = _2464;\n    }\n    if (_2471)\n    {\n        return -1.0;\n    }\n    float _2479;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2479 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2479 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2427.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2427.z - ((_2479 * (1.0 + (0.5 * _2397))) / _2378);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2378;\n    float param_5 = _2378 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2397, 3.0)) * 0.5) / _2378;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2857 = int(fa_shadows[25].x + 0.5);\n    if (_2857 < 1)\n    {\n        return 1.0;\n    }\n    float _2872 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2857 - 1;\n    if (_2872 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2884 = _2857 > 1;\n    bool _2891;\n    if (_2884)\n    {\n        _2891 = _2872 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2891 = _2884;\n    }\n    if (_2891)\n    {\n        ci = 1;\n    }\n    bool _2895 = _2857 > 2;\n    bool _2902;\n    if (_2895)\n    {\n        _2902 = _2872 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2902 = _2895;\n    }\n    if (_2902)\n    {\n        ci = 2;\n    }\n    bool _2906 = _2857 > 3;\n    bool _2913;\n    if (_2906)\n    {\n        _2913 = _2872 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2913 = _2906;\n    }\n    if (_2913)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2924 = min(_2857, 4);\n    float _2965;\n    for (int c = ci; c < _2924; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2944 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2944;\n            break;\n        }\n        if (_2944 < 0.0)\n        {\n            continue;\n        }\n        s = _2944;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2965 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2965 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _2984 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _2965, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2872 - (fa_shadow_split_at(param_7) - _2984)) / _2984, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3016;\n        if ((ci + 1) < _2857)\n        {\n            _3016 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3016 = 1.0;\n        }\n        s = mix(s, _3016, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3124 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3130;\n    if (_3124)\n    {\n        _3130 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3130 = _3124;\n    }\n    if (_3130)\n    {\n        float _3144 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3152 = vec4(fa_world_pos, 1.0);\n        float _3158 = dot(fa_mesh_fs_params[28], _3152);\n        if (_3158 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3177 = vec2(dot(fa_mesh_fs_params[26], _3152), dot(fa_mesh_fs_params[27], _3152)) / vec2(_3158);\n            float _3182 = (_3177.x * 0.5) + 0.5;\n            float _3186;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3186 = (_3177.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3186 = 0.5 - (_3177.y * 0.5);\n            }\n            bool _3202 = _3182 >= 0.0;\n            bool _3208;\n            if (_3202)\n            {\n                _3208 = _3182 < 1.0;\n            }\n            else\n            {\n                _3208 = _3202;\n            }\n            bool _3214;\n            if (_3208)\n            {\n                _3214 = _3186 >= 0.0;\n            }\n            else\n            {\n                _3214 = _3208;\n            }\n            bool _3220;\n            if (_3214)\n            {\n                _3220 = _3186 < 1.0;\n            }\n            else\n            {\n                _3220 = _3214;\n            }\n            if (_3220)\n            {\n                vec4 _3245 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3182, _3186) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3248 = _3245.w > 0.5;\n                bool _3264;\n                if (_3248)\n                {\n                    _3264 = abs(_3144 - _3245.x) <= (((0.00200000009499490261077880859375 * _3144) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3264 = _3248;\n                }\n                if (_3264)\n                {\n                    rt_hit = true;\n                    rt_vis = _3245.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3271 = !rt_hit;\n    bool _3278;\n    if (!_3271)\n    {\n        _3278 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3278 = _3271;\n    }\n    if (_3278)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3294;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3294 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3294 = rt_vis;\n        }\n        return _3294;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4024 = fa_mesh_fs_params[24].x < 0.5;\n    bool _4031;\n    if (!_4024)\n    {\n        _4031 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4031 = _4024;\n    }\n    if (_4031)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4044 = fa_light_texel(param);\n    float _4045 = _4044.y;\n    float len = _4045;\n    if (_4045 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4057 = length(world - fa_mesh_fs_params[0].xyz);\n    float _4066 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _4057);\n    if (_4066 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4072 = len;\n    float _4075 = min(_4072, 0.89999997615814208984375 * dist);\n    len = _4075;\n    float _4081 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4057);\n    float _4086 = _4081 + (0.5 * _4075);\n    vec3 _4092 = world + (gn * _4081);\n    float _4094 = fa_shadow_noise();\n    float occ = 0.0;\n    float _4156;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4110 = (float(k) + _4094) * 0.083333335816860198974609375;\n        vec3 _4118 = _4092 + (l * (_4110 * len));\n        vec4 _4124 = vec4(_4118, 1.0);\n        float _4129 = dot(fa_mesh_fs_params[28], _4124);\n        if (_4129 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _4147 = vec2(dot(fa_mesh_fs_params[26], _4124), dot(fa_mesh_fs_params[27], _4124)) / vec2(_4129);\n        float _4151 = _4147.x * 0.5;\n        float _4152 = _4151 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _4156 = (_4147.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _4156 = 0.5 - (_4147.y * 0.5);\n        }\n        bool _4172 = _4152 < 0.0;\n        bool _4179;\n        if (!_4172)\n        {\n            _4179 = _4152 >= 1.0;\n        }\n        else\n        {\n            _4179 = _4172;\n        }\n        bool _4186;\n        if (!_4179)\n        {\n            _4186 = _4156 < 0.0;\n        }\n        else\n        {\n            _4186 = _4179;\n        }\n        bool _4193;\n        if (!_4186)\n        {\n            _4193 = _4156 >= 1.0;\n        }\n        else\n        {\n            _4193 = _4186;\n        }\n        if (_4193)\n        {\n            break;\n        }\n        vec4 _4217 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4152, _4156) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_4217.w < 0.5)\n        {\n            continue;\n        }\n        float _4235 = (dot(fa_mesh_fs_params[29].xyz, _4118) + fa_mesh_fs_params[29].w) - _4217.x;\n        if ((_4235 > _4081) && (_4235 < _4086))\n        {\n            occ = max(occ, (1.0 - (_4110 * _4110)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_4152, 0.5 - _4151), min(_4156, 1.0 - _4156))));\n        }\n    }\n    return 1.0 - (occ * _4066);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _4367 = fa_baked_keep(param);\n    if (_4367 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _4393 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6284 = _4393.color;\n    float _6285 = _4393.attenuation;\n    float _6286 = _4393.shadow;\n    bool _4396 = _4393.type == 0;\n    if (_4396 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _4393.direction;\n        float _4407 = fa_shadow_factor(param_5, param_6);\n        _6286 = _4407;\n        _6284 *= _4407;\n    }\n    else\n    {\n        bool _4418 = _4393.type != 0;\n        bool _4424;\n        if (_4418)\n        {\n            _4424 = _6285 > 0.0;\n        }\n        else\n        {\n            _4424 = _4418;\n        }\n        if (_4424)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _4393.direction;\n            float _4443 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6286 = _4443;\n            _6284 *= _4443;\n        }\n    }\n    bool _4453 = fa_mesh_fs_params[24].x > 0.5;\n    bool _4459;\n    if (_4453)\n    {\n        _4459 = _6285 > 0.0;\n    }\n    else\n    {\n        _4459 = _4453;\n    }\n    if (_4459)\n    {\n        float _4466;\n        if (_4396)\n        {\n            _4466 = 1000000000.0;\n        }\n        else\n        {\n            _4466 = _4393._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _4393.direction;\n        float param_18 = _4466;\n        float _4484 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6286 *= _4484;\n        _6284 *= _4484;\n    }\n    float _4497 = _6285;\n    float _4498 = _4497 * _4367;\n    _6285 = _4498;\n    vec3 _4502 = _6284;\n    vec3 _4503 = _4502 * _4367;\n    _6284 = _4503;\n    return LightSample(_4393.direction, _4503, _4498, _6286, _4393._distance, _4393.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _4517;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _4517 = 1.0;\n    }\n    else\n    {\n        _4517 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _4517;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3044 = int(fa_shadows[25].x + 0.5);\n    float _3054 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3059 = _3044 > 0;\n    bool _3068;\n    if (_3059)\n    {\n        int param = _3044 - 1;\n        _3068 = _3054 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3068 = _3059;\n    }\n    if (_3068)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3074 = _3044 > 1;\n        bool _3081;\n        if (_3074)\n        {\n            _3081 = _3054 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3081 = _3074;\n        }\n        if (_3081)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3087 = _3044 > 2;\n        bool _3094;\n        if (_3087)\n        {\n            _3094 = _3054 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3094 = _3087;\n        }\n        if (_3094)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3100 = _3044 > 3;\n        bool _3107;\n        if (_3100)\n        {\n            _3107 = _3054 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3107 = _3100;\n        }\n        if (_3107)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6105 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6105 = -_6105;\n    }\n    vec3 _5679 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _6105, fa_world_tangent, fa_uv, fa_vertex_color, _5679, gl_FrontFacing);\n    Surface _5687 = fa_standard_surface(param_1);\n    vec3 _6136 = _5687.albedo;\n    float _6137 = _5687.alpha;\n    vec3 _6138 = _5687.normal;\n    float _6139 = _5687.metallic;\n    float _6140 = _5687.roughness;\n    float _6141 = _5687.occlusion;\n    vec3 _6142 = _5687.emission;\n    float _6143 = _5687.clearcoat;\n    float _6144 = _5687.clearcoat_roughness;\n    vec3 _6145 = _5687.sheen_color;\n    float _6146 = _5687.sheen_roughness;\n    float _6147 = _5687.anisotropy;\n    float _6148 = _5687.anisotropy_rotation;\n    float _6149 = _5687.specular;\n    float _6150 = _5687.ior;\n    vec3 _6151 = _5687.specular_color;\n    float _6152 = _5687.transmission;\n    float _6153 = _5687.thickness;\n    vec3 _6154 = _5687.attenuation_color;\n    float _6155 = _5687.attenuation_distance;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6105, fa_world_tangent, fa_uv, fa_vertex_color, _5679, gl_FrontFacing);\n    Surface param_3 = _5687;\n    surface(param_2, param_3);\n    _6136 = param_3.albedo;\n    _6137 = param_3.alpha;\n    _6138 = param_3.normal;\n    _6139 = param_3.metallic;\n    _6140 = param_3.roughness;\n    _6141 = param_3.occlusion;\n    _6142 = param_3.emission;\n    _6143 = param_3.clearcoat;\n    _6144 = param_3.clearcoat_roughness;\n    _6145 = param_3.sheen_color;\n    _6146 = param_3.sheen_roughness;\n    _6147 = param_3.anisotropy;\n    _6148 = param_3.anisotropy_rotation;\n    _6149 = param_3.specular;\n    _6150 = param_3.ior;\n    _6151 = param_3.specular_color;\n    _6152 = param_3.transmission;\n    _6153 = param_3.thickness;\n    _6154 = param_3.attenuation_color;\n    _6155 = param_3.attenuation_distance;\n    vec3 param_4 = fa_world_pos;\n    vec3 param_5 = _6105;\n    vec3 param_6 = param_3.albedo;\n    vec3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _6136 = param_6;\n    _6138 = param_7;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6136;\n    }\n    else\n    {\n        vec3 _5726 = _6138;\n        vec3 _5727 = normalize(_5726);\n        _6138 = _5727;\n        vec3 param_8 = _5727;\n        vec3 lit = (fa_indirect_diffuse(param_8) * _6136) * _6141;\n        int _5746 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5746; ln++)\n        {\n            int param_9 = ln;\n            int _5759 = fa_cl_light(param_9);\n            int param_10 = _5759;\n            if (fa_baked_keep(param_10) <= 0.0)\n            {\n                continue;\n            }\n            int param_11 = _5759;\n            vec3 param_12 = fa_world_pos;\n            vec3 param_13 = _6105;\n            LightSample _5775 = fa_light_shadowed(param_11, param_12, param_13);\n            SurfaceInput param_14 = SurfaceInput(fa_world_pos, _6105, fa_world_tangent, fa_uv, fa_vertex_color, _5679, gl_FrontFacing);\n            Surface param_15 = Surface(_6136, _6137, _6138, _6139, _6140, _6141, _6142, _6143, _6144, _6145, _6146, _6147, _6148, _6149, _6150, _6151, _6152, _6153, _6154, _6155);\n            LightSample param_16 = _5775;\n            lit += light(param_14, param_15, param_16);\n        }\n        result = lit;\n    }\n    vec3 _5790 = result;\n    vec3 _5791 = _5790 + _6142;\n    result = _5791;\n    vec3 param_17 = _5791;\n    vec3 param_18 = fa_world_pos;\n    result = fa_shadow_debug(param_17, param_18);\n    bool _5800 = fa_mesh_fs_params[7].w > 0.0;\n    bool _5807;\n    if (!_5800)\n    {\n        _5807 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _5807 = _5800;\n    }\n    if (_5807)\n    {\n        vec3 _5816 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _5822 = dot(_5816, fa_mesh_fs_params[9].xyz);\n        bool _5826 = fa_mesh_fs_params[9].w > 0.5;\n        float _5827;\n        if (_5826)\n        {\n            _5827 = _5822;\n        }\n        else\n        {\n            _5827 = length(_5816);\n        }\n        float _5839 = _5827 - fa_mesh_fs_params[8].x;\n        if (_5839 > 0.0)\n        {\n            float _5848 = fa_mesh_fs_params[7].w * _5839;\n            float tau = _5848 * _5848;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _5864;\n                if (_5826)\n                {\n                    _5864 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _5822);\n                }\n                else\n                {\n                    _5864 = fa_mesh_fs_params[0].y;\n                }\n                float _5885 = mix(_5864, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _5827, 0.0, 1.0));\n                float _5889 = fa_world_pos.y - _5885;\n                float _5894 = _5885 - fa_mesh_fs_params[8].z;\n                float _5899 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _5902 = _5894 <= 0.0;\n                bool _5903 = !_5902;\n                bool _5909;\n                if (_5903)\n                {\n                    _5909 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _5909 = _5902;\n                }\n                float _5910;\n                if (_5909)\n                {\n                    _5910 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _5910 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _5894, 80.0));\n                }\n                bool _5937;\n                if (_5903)\n                {\n                    _5937 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _5937 = _5902;\n                }\n                float _5938;\n                if (_5937)\n                {\n                    _5938 = fa_mesh_fs_params[8].y * _5894;\n                }\n                else\n                {\n                    _5938 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _5894, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _5963 = _5899 <= 0.0;\n                bool _5970;\n                if (!_5963)\n                {\n                    _5970 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _5970 = _5963;\n                }\n                float _5971;\n                if (_5970)\n                {\n                    _5971 = fa_mesh_fs_params[8].y * _5899;\n                }\n                else\n                {\n                    _5971 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _5899, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _5998;\n                if (abs(_5889) < 0.001000000047497451305389404296875)\n                {\n                    _5998 = _5910;\n                }\n                else\n                {\n                    _5998 = (_5971 - _5938) / _5889;\n                }\n                tau += (_5839 * max(_5998, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    fa_frag_color = vec4(result, _6137);\n}\n\n",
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
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_136",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 11,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 3072,
            "struct_name": "fa_skin",
            "inst_name": "_183",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 192,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_433",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 54,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2085",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
            "inst_name": "_4523",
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
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _97 = cross(model[1].xyz, model[2].xyz);\n    float _101 = (dot(model[0].xyz, _97) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_97 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _101, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _101), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _231;\n    if (has_prev)\n    {\n        _231 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _231 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _246 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _458 = _246.world_pos;\n    mat4 _250 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _257 = vec4(_458, 1.0);\n    fa_world_pos = _458;\n    fa_world_normal = _246.world_normal;\n    fa_world_tangent = _246.world_tangent;\n    fa_uv = _246.uv;\n    fa_vertex_color = _246.color;\n    fa_pre_depth = -(_250 * _257).z;\n    fa_pre_r0 = vec3(_250[0].x, _250[1].x, _250[2].x);\n    fa_pre_r1 = vec3(_250[0].y, _250[1].y, _250[2].y);\n    fa_pre_r2 = vec3(_250[0].z, _250[1].z, _250[2].z);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _257;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_231)\n    {\n        vec4 _330 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _257).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_458 + (fa_prev_model() * _330).xyz) - (model * _330).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[54];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _172 = fa_linear_to_srgb(param);\n        c = _172;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _181 = fa_srgb_to_linear(param_1);\n            c = _181;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _230 = fa_tex_fix(param_2, param_3);\n    vec4 _892 = base_t;\n    _892.x = _230.x;\n    _892.y = _230.y;\n    _892.z = _230.z;\n    base_t = _892;\n    vec4 _246 = (_892 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _847 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _282 = fa_tex_fix(param_6, param_7);\n        vec3 _286 = (_282 * 2.0) - vec3(1.0);\n        vec2 _291 = _286.xy * fa_mesh_fs_params[6].x;\n        vec3 _900 = _286;\n        _900.x = _291.x;\n        _900.y = _291.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _900;\n        _847 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _322 = fa_tex_fix(param_12, param_13);\n    vec4 _903 = mrt;\n    _903.x = _322.x;\n    _903.y = _322.y;\n    _903.z = _322.z;\n    mrt = _903;\n    vec4 _354 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _354.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _366 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _398 = fa_tex_fix(param_20, param_21);\n    float _852 = fa_mesh_fs_params[20].x;\n    float _853 = fa_mesh_fs_params[20].y;\n    float _856 = fa_mesh_fs_params[20].z;\n    float _855 = fa_mesh_fs_params[21].w;\n    float _858 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _852 *= _366.y;\n            _853 *= _366.z;\n            _855 *= _354.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _856 *= mrt.x;\n            _858 *= mrt.w;\n        }\n    }\n    return Surface(_246.xyz, _246.w, _847, clamp(fa_mesh_fs_params[5].x * _322.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _322.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_366.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _398), _852, _853, fa_mesh_fs_params[21].xyz, _855, _856, fa_mesh_fs_params[20].w, _858, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _742 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _742 = -_742;\n    }\n    vec3 _550 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _742, fa_world_tangent, fa_uv, fa_vertex_color, _550, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _742, fa_world_tangent, fa_uv, fa_vertex_color, _550, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    vec3 _565 = normalize(param_2.normal);\n    vec3 _580 = normalize(vec3(dot(fa_pre_r0, _565), dot(fa_pre_r1, _565), dot(fa_pre_r2, _565)));\n    float _592 = _580.z;\n    vec2 e = _580.xy / vec2((abs(_580.x) + abs(_580.y)) + abs(_592));\n    if (_592 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _636 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _643;\n    if (_636)\n    {\n        _643 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _643 = _636;\n    }\n    if (_643)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 11,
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
            "inst_name": "_225",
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
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_214",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 54,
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
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_skin[192];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_prev_pal_tex_fa_prev_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _204 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_204 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_204 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_204 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _113 = cross(model[1].xyz, model[2].xyz);\n    float _117 = (dot(model[0].xyz, _113) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_113 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _117, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _117), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_prev_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _332 = base + (int((joints[i] * 255.0) + 0.5) * 3);\n        int param = _332;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _332 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _332 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _475;\n    if (has_prev)\n    {\n        _475 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _475 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _490 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _723 = _490.world_pos;\n    mat4 _494 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _501 = vec4(_723, 1.0);\n    fa_world_pos = _723;\n    fa_world_normal = _490.world_normal;\n    fa_world_tangent = _490.world_tangent;\n    fa_uv = _490.uv;\n    fa_vertex_color = _490.color;\n    fa_pre_depth = -(_494 * _501).z;\n    fa_pre_r0 = vec3(_494[0].x, _494[1].x, _494[2].x);\n    fa_pre_r1 = vec3(_494[0].y, _494[1].y, _494[2].y);\n    fa_pre_r2 = vec3(_494[0].z, _494[1].z, _494[2].z);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _501;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_475)\n    {\n        vec4 _574 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _501).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_723 + (fa_prev_model() * _574).xyz) - (model * _574).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[54];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _172 = fa_linear_to_srgb(param);\n        c = _172;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _181 = fa_srgb_to_linear(param_1);\n            c = _181;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _230 = fa_tex_fix(param_2, param_3);\n    vec4 _892 = base_t;\n    _892.x = _230.x;\n    _892.y = _230.y;\n    _892.z = _230.z;\n    base_t = _892;\n    vec4 _246 = (_892 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _847 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _282 = fa_tex_fix(param_6, param_7);\n        vec3 _286 = (_282 * 2.0) - vec3(1.0);\n        vec2 _291 = _286.xy * fa_mesh_fs_params[6].x;\n        vec3 _900 = _286;\n        _900.x = _291.x;\n        _900.y = _291.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _900;\n        _847 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _322 = fa_tex_fix(param_12, param_13);\n    vec4 _903 = mrt;\n    _903.x = _322.x;\n    _903.y = _322.y;\n    _903.z = _322.z;\n    mrt = _903;\n    vec4 _354 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _354.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _366 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _398 = fa_tex_fix(param_20, param_21);\n    float _852 = fa_mesh_fs_params[20].x;\n    float _853 = fa_mesh_fs_params[20].y;\n    float _856 = fa_mesh_fs_params[20].z;\n    float _855 = fa_mesh_fs_params[21].w;\n    float _858 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _852 *= _366.y;\n            _853 *= _366.z;\n            _855 *= _354.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _856 *= mrt.x;\n            _858 *= mrt.w;\n        }\n    }\n    return Surface(_246.xyz, _246.w, _847, clamp(fa_mesh_fs_params[5].x * _322.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _322.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_366.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _398), _852, _853, fa_mesh_fs_params[21].xyz, _855, _856, fa_mesh_fs_params[20].w, _858, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _742 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _742 = -_742;\n    }\n    vec3 _550 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _742, fa_world_tangent, fa_uv, fa_vertex_color, _550, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _742, fa_world_tangent, fa_uv, fa_vertex_color, _550, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    vec3 _565 = normalize(param_2.normal);\n    vec3 _580 = normalize(vec3(dot(fa_pre_r0, _565), dot(fa_pre_r1, _565), dot(fa_pre_r2, _565)));\n    float _592 = _580.z;\n    vec2 e = _580.xy / vec2((abs(_580.x) + abs(_580.y)) + abs(_592));\n    if (_592 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _636 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _643;\n    if (_636)\n    {\n        _643 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _643 = _636;\n    }\n    if (_643)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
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
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_74",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 11,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 3072,
            "struct_name": "fa_skin",
            "inst_name": "_213",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 192,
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
            "inst_name": "_470",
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
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_214",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 54,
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
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_prev_pal_smp",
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
            "name": "fa_prev_pal_tex_fa_prev_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_prev_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11,
            "glsl_name": "fa_prev_pal_tex_fa_prev_pal_smp"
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
          }
        ]
      }
    }
  }
}
