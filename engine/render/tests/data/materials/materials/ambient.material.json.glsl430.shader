{
  "format": "factoria.shader/1",
  "engine": "0.55.0",
  "template": "1b17f85e66d62f33f6fb898f0b6ade923de7878e63787bba1e71c134113eaf73",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _150 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _150) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_150 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _57 = fa_mesh_vs_params[11].x > 0.0;\n    bool _65;\n    if (_57)\n    {\n        _65 = p.w > 0.0;\n    }\n    else\n    {\n        _65 = _57;\n    }\n    if (_65)\n    {\n        vec2 _79 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _80 = p;\n        float _83 = p.w;\n        float _94 = p.w;\n        vec2 _95 = (floor(((_80.xy / vec2(_83)) * _79) + vec2(0.5)) / _79) * _94;\n        p.x = _95.x;\n        p.y = _95.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _107;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _107 = uv * p.w;\n    }\n    else\n    {\n        _107 = uv;\n    }\n    return _107;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _230 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _345 = _230.world_pos;\n    fa_world_pos = _345;\n    fa_world_normal = _230.world_normal;\n    fa_world_tangent = _230.world_tangent;\n    fa_vertex_color = _230.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_345, 1.0);\n    vec4 _259 = fa_retro_snap(param_6);\n    vec2 param_7 = _230.uv;\n    vec4 param_8 = _259;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _259;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _4583;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _4583 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4583 = uv;\n    }\n    return _4583;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1377 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1384;\n    if (!_1377)\n    {\n        _1384 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1384 = _1377;\n    }\n    bool _1392;\n    if (!_1384)\n    {\n        _1392 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1392 = _1384;\n    }\n    bool _1399;\n    if (!_1392)\n    {\n        _1399 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1399 = _1392;\n    }\n    bool _1406;\n    if (!_1399)\n    {\n        _1406 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1406 = _1399;\n    }\n    if (_1406)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1416 = vec4(world_pos, 1.0);\n    float _1422 = dot(fa_mesh_fs_params[16], _1416);\n    if (!(_1422 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1444 = vec2(dot(fa_mesh_fs_params[14], _1416), dot(fa_mesh_fs_params[15], _1416)) / vec2(_1422);\n    int _1448 = int(fa_mesh_fs_params[18].x);\n    int _1452 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1452) + clamp(int(floor(((_1444.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1452 - 1)) * _1448)) + clamp(int(floor(((_1444.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1448 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1528 = fa_cluster_texel(param);\n    return ivec2(int(_1528.x), int(_1528.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _4328 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _4331 = fwidth(_4328);\n    bool _4334 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4341;\n    if (!_4334)\n    {\n        _4341 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _4341 = _4334;\n    }\n    if (_4341)\n    {\n        fa_rt_slope = min(1.5 * _4331, 0.100000001490116119384765625 * _4328);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _4357 = fa_cluster_lookup(param);\n    fa_cl_slot = _4357.x;\n    fa_cl_local = _4357.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _4567 = fa_linear_to_srgb(param);\n        c = _4567;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _4575 = fa_srgb_to_linear(param_1);\n            c = _4575;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _332;\n    if (i.front_facing)\n    {\n        _332 = i.world_normal;\n    }\n    else\n    {\n        _332 = -i.world_normal;\n    }\n    vec3 _356 = normalize(i.world_tangent.xyz - (_332 * dot(_332, i.world_tangent.xyz)));\n    vec3 _383 = normalize(((_356 * m.x) + ((cross(_332, _356) * i.world_tangent.w) * m.y)) + (_332 * m.z));\n    vec3 _386;\n    if (i.front_facing)\n    {\n        _386 = _383;\n    }\n    else\n    {\n        _386 = -_383;\n    }\n    return _386;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _4715 = fa_tex_fix(param_2, param_3);\n    vec4 _6738 = base_t;\n    _6738.x = _4715.x;\n    _6738.y = _4715.y;\n    _6738.z = _4715.z;\n    base_t = _6738;\n    vec4 _4729 = (_6738 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6534 = i.world_normal;\n    vec2 _6557 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _4765 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_4765 * 2.0) - vec3(1.0);\n        bool _4772 = fa_mesh_fs_params[57].w > 0.5;\n        bool _4779;\n        if (_4772)\n        {\n            _4779 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _4779 = _4772;\n        }\n        if (_4779)\n        {\n            _6557 = m.xy;\n        }\n        else\n        {\n            vec3 _4788 = m;\n            vec2 _4790 = _4788.xy * fa_mesh_fs_params[6].x;\n            vec3 _6746 = _4788;\n            _6746.x = _4790.x;\n            _6746.y = _4790.y;\n            m = _6746;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _6746;\n            _6534 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _4820 = fa_tex_fix(param_12, param_13);\n    vec4 _6749 = mrt;\n    _6749.x = _4820.x;\n    _6749.y = _4820.y;\n    _6749.z = _4820.z;\n    mrt = _6749;\n    vec4 _4850 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _4850.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _4861 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _4893 = fa_tex_fix(param_20, param_21);\n    float _6539 = fa_mesh_fs_params[20].x;\n    float _6540 = fa_mesh_fs_params[20].y;\n    float _6543 = fa_mesh_fs_params[20].z;\n    float _6542 = fa_mesh_fs_params[21].w;\n    float _6545 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6539 *= _4861.y;\n            _6540 *= _4861.z;\n            _6542 *= _4850.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6543 *= mrt.x;\n            _6545 *= mrt.w;\n        }\n    }\n    return Surface(_4729.xyz, _4729.w, _6534, clamp(fa_mesh_fs_params[5].x * _4820.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _4820.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_4861.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _4893), _6539, _6540, fa_mesh_fs_params[21].xyz, _6542, _6543, fa_mesh_fs_params[20].w, _6545, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _6557);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1608 = rect.zw - rect.xy;\n    vec2 _1612 = _1608 * atlas;\n    vec2 _1616 = ddx * _1612;\n    vec2 _1620 = ddy * _1612;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1608), clamp(0.5 * log2(max(max(dot(_1616, _1616), dot(_1620, _1620)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1653 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1660;\n    if (!_1653)\n    {\n        _1660 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1660 = _1653;\n    }\n    if (_1660)\n    {\n        return;\n    }\n    vec3 _1666 = dFdx(world_pos);\n    vec3 _1669 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1673 = fa_cluster_texel(param);\n    int _1677 = int(_1673.w);\n    if (_1677 < 1)\n    {\n        return;\n    }\n    int _1687 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1687;\n    vec4 _1691 = fa_light_texel(param_1);\n    vec2 _1694 = _1691.yz;\n    int _1698 = int(_1691.w);\n    int param_2 = _1687 + 1;\n    vec4 _1703 = fa_light_texel(param_2);\n    float _1704 = _1703.x;\n    int _1710 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1714 = int(_1673.z);\n    vec3 _1979;\n    for (int k = 0; k < _1677; k++)\n    {\n        int _1727 = _1714 + k;\n        int param_3 = _1698 + (_1727 >> 2);\n        int _1744 = (_1687 + 2) + (int(fa_light_texel(param_3)[_1727 & 3]) * 7);\n        int param_4 = _1744 + 6;\n        vec4 _1749 = fa_light_texel(param_4);\n        if (((int(_1749.w + 0.5) >> _1710) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1744;\n        vec4 _1764 = fa_light_texel(param_5);\n        int param_6 = _1744 + 1;\n        vec4 _1769 = fa_light_texel(param_6);\n        int param_7 = _1744 + 2;\n        vec4 _1774 = fa_light_texel(param_7);\n        vec3 _1777 = _1764.xyz;\n        float _1782 = dot(_1777, world_pos) + _1764.w;\n        vec3 _1784 = _1769.xyz;\n        float _1789 = dot(_1784, world_pos) + _1769.w;\n        vec3 _1791 = _1774.xyz;\n        float _1796 = dot(_1791, world_pos) + _1774.w;\n        bool _1801 = abs(_1782) > 0.5;\n        bool _1809;\n        if (!_1801)\n        {\n            _1809 = abs(_1789) > 0.5;\n        }\n        else\n        {\n            _1809 = _1801;\n        }\n        bool _1817;\n        if (!_1809)\n        {\n            _1817 = abs(_1796) > 0.5;\n        }\n        else\n        {\n            _1817 = _1809;\n        }\n        if (_1817)\n        {\n            continue;\n        }\n        float _1832 = clamp(dot(geo_normal, normalize(_1791)) * _1749.z, 0.0, 1.0);\n        if (_1832 <= 0.0)\n        {\n            continue;\n        }\n        float _1852 = (clamp((0.5 - abs(_1796)) * 10.0, 0.0, 1.0) * _1832) * _1749.x;\n        vec2 _1860 = vec2(_1782 + 0.5, 0.5 - _1789);\n        vec2 _1870 = vec2(dot(_1777, _1666), dot(_1784, _1666));\n        vec2 _1880 = vec2(dot(_1777, _1669), dot(_1784, _1669));\n        int param_8 = _1744 + 5;\n        vec4 _1885 = fa_light_texel(param_8);\n        int param_9 = _1744 + 3;\n        vec4 _1890 = fa_light_texel(param_9);\n        int param_10 = _1744 + 4;\n        vec4 _1895 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1885.xyz;\n        bool _1905 = _1890.z > _1890.x;\n        if (_1905)\n        {\n            vec4 param_11 = _1890;\n            vec2 param_12 = _1860;\n            vec2 param_13 = _1694;\n            vec2 param_14 = _1870;\n            vec2 param_15 = _1880;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1704 > 0.5) && (_1704 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1931 = fa_dc_to_linear(param_16);\n                vec4 _6634 = tx;\n                _6634.x = _1931.x;\n                _6634.y = _1931.y;\n                _6634.z = _1931.z;\n                tx = _6634;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1852 * tex_a) * _1885.w, 0.0, 1.0)));\n        if (_1895.z > _1895.x)\n        {\n            vec4 param_17 = _1895;\n            vec2 param_18 = _1860;\n            vec2 param_19 = _1694;\n            vec2 param_20 = _1870;\n            vec2 param_21 = _1880;\n            vec4 _1975 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1704 > 1.5)\n            {\n                vec3 param_22 = _1975.xyz;\n                vec3 _1985 = fa_dc_to_srgb(param_22);\n                _1979 = _1985;\n            }\n            else\n            {\n                _1979 = _1975.xyz;\n            }\n            vec3 _1994 = (_1979 * 2.0) - vec3(1.0);\n            vec2 _1999 = _1994.xy * _1749.y;\n            vec3 _2021 = (normalize(_1777) * _1999.x) + (normalize(_1784) * _1999.y);\n            vec3 _2024 = normalize(normal);\n            normal = normalize(mix(_2024, normalize((_2024 * max(_1994.z, 0.0500000007450580596923828125)) + (_2021 - (_2024 * dot(_2024, _2021)))), vec3(clamp(_1852 * (_1905 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3791 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3791;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _3900 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _3906 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_3900 > 0.0005000000237487256526947021484375)\n    {\n        if (_3906)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3900;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _3900;\n        }\n    }\n    bool _3958 = fa_mesh_fs_params[42].w > 0.0;\n    if (_3958)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _3989 = fa_mesh_fs_params[47].w > 0.0;\n    if (_3989)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_3906 || _3958) || _3989)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3811 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3814 = _3811.x;\n    float _3816 = _3811.z;\n    vec2 e = vec2(_3814, _3816);\n    if (_3811.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3816)) * ((_3814 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3814)) * ((_3816 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _5023 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _5028 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _5033 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _5038 = fa_light_texel(param_3);\n    bool _5041 = _5038.z < 0.5;\n    bool _5049;\n    if (!_5041)\n    {\n        _5049 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _5049 = _5041;\n    }\n    if (_5049)\n    {\n        return vec3(0.0);\n    }\n    float _5056 = max(_5023.w, 9.9999997473787516355514526367188e-05);\n    vec3 _5059 = _5028.xyz;\n    vec3 _5063 = _5023.xyz;\n    vec3 _5067 = (fa_world_pos - _5063) / vec3(_5056);\n    vec3 _5076 = min(_5067 + vec3(0.5), (_5059 - vec3(0.5)) - _5067);\n    float _5085 = min(_5076.x, min(_5076.y, _5076.z));\n    if (!(_5085 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _5100 = _5059 - vec3(1.0);\n    vec3 _5101 = clamp(_5067, vec3(0.0), _5100);\n    vec3 _5109 = min(floor(_5101), max(_5059 - vec3(2.0), vec3(0.0)));\n    vec3 _5113 = _5101 - _5109;\n    vec3 _5125 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _5056));\n    int _5130 = int(_5033.y + 0.5);\n    float _5135 = 0.3257350027561187744140625 * n.y;\n    float _5139 = 0.3257350027561187744140625 * n.z;\n    float _5143 = 0.3257350027561187744140625 * n.x;\n    float _5150 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _5157 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _5166 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _5173 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _5186 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _5193 = 8 + int(_5038.w);\n    float _5220;\n    float _5233;\n    float _5247;\n    for (int k = 0; k < _5193; k++)\n    {\n        float _5206 = float(k & 1);\n        float _5210 = float((k >> 1) & 1);\n        float _5214 = float((k >> 2) & 1);\n        if (_5206 > 0.5)\n        {\n            _5220 = _5113.x;\n        }\n        else\n        {\n            _5220 = 1.0 - _5113.x;\n        }\n        if (_5210 > 0.5)\n        {\n            _5233 = _5113.y;\n        }\n        else\n        {\n            _5233 = 1.0 - _5113.y;\n        }\n        if (_5214 > 0.5)\n        {\n            _5247 = _5113.z;\n        }\n        else\n        {\n            _5247 = 1.0 - _5113.z;\n        }\n        float _5257 = (_5220 * _5233) * _5247;\n        if (!(_5257 > 0.0))\n        {\n            continue;\n        }\n        vec3 _5270 = min(_5109 + vec3(_5206, _5210, _5214), _5100);\n        int _5290 = int(((_5033.x + _5270.x) + (_5028.x * (_5270.y + (_5028.y * _5270.z)))) + 0.5);\n        vec2 _5305 = vec2(float(_5290 % _5130) * 10.0, 1024.0 + (float(_5290 / _5130) * 11.0));\n        vec2 param_4 = _5305 + vec2(9.5, 10.5);\n        vec4 _5313 = fa_gi_fetch(param_4);\n        bool _5316 = _5313.y < 0.5;\n        bool _5325;\n        if (!_5316)\n        {\n            _5325 = _5313.x > _5038.y;\n        }\n        else\n        {\n            _5325 = _5316;\n        }\n        if (_5325)\n        {\n            continue;\n        }\n        vec3 _5337 = _5125 - (_5063 + (_5270 * _5056));\n        float _5340 = length(_5337);\n        vec3 _5346 = _5337 / vec3(max(_5340, 9.9999997473787516355514526367188e-05));\n        float _5356 = max(9.9999997473787516355514526367188e-05, (dot(-_5346, n) + 1.0) * 0.5);\n        float w = _5257 * (_5356 * _5356);\n        vec3 param_5 = _5346;\n        vec2 param_6 = (_5305 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _5376 = fa_gi_fetch(param_6);\n        float _5383 = _5340 / max(_5033.z, 9.9999997473787516355514526367188e-05);\n        float _5386 = _5376.x;\n        if (_5383 > _5386)\n        {\n            float _5399 = max(_5376.y - (_5386 * _5386), 0.0);\n            float _5404 = _5383 - _5386;\n            float _5413 = _5399 / max(_5399 + (_5404 * _5404), 9.9999999600419720025001879548654e-13);\n            w *= ((_5413 * _5413) * _5413);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _5305 + vec2(0.5, 10.5);\n        vec2 param_8 = _5305 + vec2(1.5, 10.5);\n        vec2 param_9 = _5305 + vec2(2.5, 10.5);\n        vec2 param_10 = _5305 + vec2(3.5, 10.5);\n        vec2 param_11 = _5305 + vec2(4.5, 10.5);\n        vec2 param_12 = _5305 + vec2(5.5, 10.5);\n        vec2 param_13 = _5305 + vec2(6.5, 10.5);\n        vec2 param_14 = _5305 + vec2(7.5, 10.5);\n        vec2 param_15 = _5305 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _5135)) + (fa_gi_fetch(param_9).xyz * _5139)) + (fa_gi_fetch(param_10).xyz * _5143)) + (fa_gi_fetch(param_11).xyz * _5150)) + (fa_gi_fetch(param_12).xyz * _5157)) + (fa_gi_fetch(param_13).xyz * _5166)) + (fa_gi_fetch(param_14).xyz * _5173)) + (fa_gi_fetch(param_15).xyz * _5186)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_5085 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _5541;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _5541 = _5038.x;\n    }\n    else\n    {\n        _5541 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_5033.w * _5541);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _5565 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _5570 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _5575 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _5575) && (k < 8); k++)\n    {\n        int param = _5570 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _5565;\n        vec3 _5600 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5605 = param_3 * left;\n        acc += (_5600 * _5605);\n        left -= _5605;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _5634 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5634;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _5676 = vec4(fa_world_pos, 1.0);\n        vec2 _5695 = vec2(dot(fa_mesh_fs_params[26], _5676), dot(fa_mesh_fs_params[27], _5676)) / vec2(max(dot(fa_mesh_fs_params[28], _5676), 9.9999997473787516355514526367188e-05));\n        float _5704;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5704 = (_5695.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5704 = 0.5 - (_5695.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_5695.x * 0.5) + 0.5, _5704) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    return vec3(0.0, ambientColor.y, 0.0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4298;\n    if (fa_lm.z > 0.5)\n    {\n        _4298 = 0.0;\n    }\n    else\n    {\n        _4298 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _4309 = _4298 < 1.0;\n    bool _4315;\n    if (_4309)\n    {\n        int param = li;\n        _4315 = fa_light_baked(param);\n    }\n    else\n    {\n        _4315 = _4309;\n    }\n    return _4315 ? _4298 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _627 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _640 = (c - (ru * hx)) - p;\n        vec3 _646 = ru * (2.0 * hx);\n        float _652 = max(dot(_646, _646), 9.9999999392252902907785028219223e-09);\n        float _656 = dot(_640, _646);\n        float t = clamp((-_656) / _652, 0.0, 1.0);\n        if (_627)\n        {\n            float _671 = dot(r, _646);\n            float _677 = _652 - (_671 * _671);\n            if (abs(_677) > (9.9999997473787516355514526367188e-06 * _652))\n            {\n                t = clamp(((dot(r, _640) * _671) - _656) / _677, 0.0, 1.0);\n            }\n        }\n        return (p + _640) + (_646 * t);\n    }\n    vec3 q = p;\n    float _709 = dot(r, axis);\n    bool _717;\n    if (_627)\n    {\n        _717 = abs(_709) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _717 = _627;\n    }\n    if (_717)\n    {\n        float _727 = dot(c - p, axis) / _709;\n        if (_727 > 0.0)\n        {\n            q = p + (r * _727);\n        }\n    }\n    vec3 _740 = q - c;\n    vec2 xy = vec2(dot(_740, ru), dot(_740, uu));\n    if (shape > 0.5)\n    {\n        float _755 = length(xy);\n        if (_755 > hx)\n        {\n            xy *= (hx / _755);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _547 = dot(d, right);\n    float _551 = dot(d, up);\n    float _562;\n    if (((_547 * _547) + (_551 * _551)) > 1.0000000133514319600180897396058e-10)\n    {\n        _562 = atan(_551, _547) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _562 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_562 - floor(_562)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _398 = abs(d);\n    float _400 = _398.x;\n    float _402 = _398.y;\n    bool _403 = _400 >= _402;\n    bool _411;\n    if (_403)\n    {\n        _411 = _400 >= _398.z;\n    }\n    else\n    {\n        _411 = _403;\n    }\n    int _412;\n    if (_411)\n    {\n        _412 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _426;\n        if (_402 >= _398.z)\n        {\n            _426 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _426 = (d.z > 0.0) ? 4 : 5;\n        }\n        _412 = _426;\n    }\n    return _412;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _793 = fa_light_base(param);\n    bool _797 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _793;\n    vec4 _801 = fa_light_texel(param_1);\n    int param_2 = _793 + 1;\n    vec4 _806 = fa_light_texel(param_2);\n    float _809 = _806.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _821 = _797 && (_809 > 2.5);\n    fa_light_is_area = _821;\n    bool _823 = _809 < 0.5;\n    vec3 l;\n    if (_823)\n    {\n        l = normalize(_801.xyz);\n        if (_797)\n        {\n            int param_3 = _793 + 6;\n            vec4 _837 = fa_light_texel(param_3);\n            if (_837.z > 0.5)\n            {\n                int param_4 = _793 + 4;\n                vec4 _847 = fa_light_texel(param_4);\n                int param_5 = _793 + 5;\n                vec4 _852 = fa_light_texel(param_5);\n                vec2 param_6 = _837.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _847.xyz) * _847.w, (-dot(world_pos, _852.xyz)) * _852.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _882 = _801.xyz;\n        vec3 _884 = _882 - world_pos;\n        vec3 to_light = _884;\n        float _887 = length(_884);\n        float reach = _887;\n        bool front = true;\n        if (_821)\n        {\n            int param_8 = _793 + 7;\n            reach = max(_887 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _793 + 4;\n            vec4 _911 = fa_light_texel(param_9);\n            int param_10 = _793 + 5;\n            vec4 _916 = fa_light_texel(param_10);\n            int param_11 = _793 + 6;\n            vec4 _921 = fa_light_texel(param_11);\n            float _922 = _921.w;\n            int param_12 = _793 + 2;\n            vec3 _929 = normalize(fa_light_texel(param_12).xyz);\n            bool _931 = _922 > 1.5;\n            bool _939;\n            if (!_931)\n            {\n                _939 = dot(_929, to_light) < 0.0;\n            }\n            else\n            {\n                _939 = _931;\n            }\n            front = _939;\n            vec3 r = vec3(0.0);\n            vec3 _948 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _952 = dot(n, n) > 0.5;\n            bool _960;\n            if (_952)\n            {\n                _960 = dot(_948, _948) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _960 = _952;\n            }\n            if (_960)\n            {\n                r = reflect(-normalize(_948), normalize(n));\n            }\n            vec3 param_13 = _882;\n            vec3 param_14 = _929;\n            vec3 param_15 = _911.xyz;\n            vec3 param_16 = _916.xyz;\n            float param_17 = _911.w;\n            float param_18 = _916.w;\n            float param_19 = _922;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _996 = length(to_light);\n        dist = _996;\n        l = to_light / vec3(max(_996, 9.9999997473787516355514526367188e-05));\n        float _1010 = reach / max(_801.w, 0.001000000047497451305389404296875);\n        float _1016 = clamp(1.0 - (_1010 * _1010), 0.0, 1.0);\n        float _1018;\n        if (front)\n        {\n            _1018 = _1016 * _1016;\n        }\n        else\n        {\n            _1018 = 0.0;\n        }\n        atten = _1018;\n        bool _1029 = _809 < 2.5;\n        if ((_809 > 1.5) && _1029)\n        {\n            int param_22 = _793 + 2;\n            vec4 _1037 = fa_light_texel(param_22);\n            float _1047 = _1037.w;\n            int param_23 = _793 + 3;\n            vec4 _1052 = fa_light_texel(param_23);\n            float _1053 = _1052.x;\n            float cos_inner = _1053;\n            if (_1053 > 1.5)\n            {\n                cos_inner = mix(_1047, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1047, cos_inner, dot(-l, normalize(_1037.xyz)));\n        }\n        if (_797 && (_809 < 1.5))\n        {\n            int param_24 = _793 + 6;\n            vec4 _1077 = fa_light_texel(param_24);\n            if (_1077.z > 0.5)\n            {\n                vec3 _1085 = -to_light;\n                int param_25 = _793 + 4;\n                int param_26 = _793 + 5;\n                vec3 _1099 = fa_light_texel(param_25).xyz;\n                vec3 _1103 = fa_light_texel(param_26).xyz;\n                vec3 _1112 = vec3(dot(_1085, _1099), dot(_1085, _1103), dot(_1085, cross(_1099, _1103)));\n                vec3 param_27 = _1112;\n                int _1116 = fa_cube_face(param_27);\n                int param_28 = _1116;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1143 = vec2(dot(_1112, cross(param_29, param_30)), dot(_1112, param_30)) / vec2(max(dot(_1112, param_29), 9.9999997473787516355514526367188e-05));\n                int _1147 = _1116 / 3;\n                vec2 param_31 = _1077.xy + (vec2(float(_1116 - (_1147 * 3)), float(_1147)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1143.x), 0.5 - (0.5 * _1143.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _793 + 7;\n            vec4 _1177 = fa_light_texel(param_33);\n            if (_1177.z > 0.5)\n            {\n                int param_34 = _793 + 2;\n                int param_35 = _793 + 4;\n                int param_36 = _793 + 5;\n                vec2 param_37 = _1177.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_797 && _1029)\n            {\n                int param_42 = _793 + 6;\n                vec4 _1224 = fa_light_texel(param_42);\n                int param_43 = _793 + 7;\n                vec4 _1229 = fa_light_texel(param_43);\n                bool _1232 = _1224.z > 0.5;\n                bool _1239;\n                if (!_1232)\n                {\n                    _1239 = _1229.z > 0.5;\n                }\n                else\n                {\n                    _1239 = _1232;\n                }\n                if (_1239)\n                {\n                    int param_44 = _793 + 2;\n                    vec4 _1246 = fa_light_texel(param_44);\n                    vec3 _1250 = normalize(_1246.xyz);\n                    int param_45 = _793 + 4;\n                    vec4 _1255 = fa_light_texel(param_45);\n                    int param_46 = _793 + 5;\n                    vec4 _1260 = fa_light_texel(param_46);\n                    if (_1232)\n                    {\n                        vec3 _1268 = -to_light;\n                        float _1275 = _1246.w;\n                        float _1291 = 0.5 / max(dot(_1268, _1250) * (sqrt(max(1.0 - (_1275 * _1275), 0.0)) / max(_1275, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1224.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1268, _1255.xyz) * _1291), 0.5 - (dot(_1268, _1260.xyz) * _1291));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1229.z > 0.5)\n                    {\n                        vec2 param_49 = _1229.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1250;\n                        vec3 param_52 = _1255.xyz;\n                        vec3 param_53 = _1260.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6488 = _806.xyz * atten;\n    if (_797)\n    {\n        _6488 *= fa_light_tint;\n    }\n    int _1359;\n    if (_823)\n    {\n        _1359 = 0;\n    }\n    else\n    {\n        _1359 = ((_809 > 1.5) && (_809 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6488, atten, 1.0, dist, _1359);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3333 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3336 = _3333.w > 0.5;\n    bool _3346;\n    if (_3336)\n    {\n        _3346 = abs(d - _3333.x) <= tol;\n    }\n    else\n    {\n        _3346 = _3336;\n    }\n    if (_3346)\n    {\n        best = min(best, mod(floor(_3333.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2148 = fa_shadow_depth(param, param_1);\n    float _2152;\n    if (conv.x < 0.5)\n    {\n        _2152 = _2148;\n    }\n    else\n    {\n        _2152 = (conv.y * conv.z) / (conv.z - (_2148 * (conv.z - conv.y)));\n    }\n    return _2152;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2198 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2204 = vec2(cos(_2198), sin(_2198));\n    vec2 dir = _2204;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2213;\n        if (k < 0.0)\n        {\n            _2213 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2213 = k;\n        }\n        float _2232 = clamp((_2213 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2251 = sqrt((float(i) + 0.5) * 0.0625) * _2232;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2251));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2265 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2265 < (zr - (_2251 * plane)))\n            {\n                sum += _2265;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2293 = sum / cnt;\n        float _2303;\n        if (k < 0.0)\n        {\n            _2303 = (-k) / max(_2293, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2303 = k;\n        }\n        radius = clamp(((max(zr - _2293, 0.0) * unit) * _2303) / texel_m, 1.5, 16.0);\n        dir = _2204;\n    }\n    float lit = 0.0;\n    int _2329 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2329; i_1++)\n    {\n        float _2348 = sqrt((float(i_1) + 0.5) / float(_2329)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2348));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2348 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2329);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2553 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2560;\n    if (!_2553)\n    {\n        _2560 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2560 = _2553;\n    }\n    if (_2560)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2573 = fa_light_texel(param);\n    float _2574 = _2573.x;\n    if (_2574 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2583 = int(_2574 + 0.5);\n    int param_1 = _2583;\n    vec4 _2587 = fa_light_texel(param_1);\n    int param_2 = _2583 + 1;\n    vec4 _2592 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2595 = _2587.y;\n    if (_2595 > 0.0)\n    {\n        float _2612 = 1.0 - smoothstep(0.75 * _2595, _2595, length(world - fa_shadows[27].xyz));\n        fade = _2612;\n        if (_2612 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2587.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2636 = (_2583 + 2) + (face * 6);\n    int param_4 = _2636;\n    int param_5 = _2636 + 1;\n    int param_6 = _2636 + 3;\n    vec4 _2650 = fa_light_texel(param_6);\n    int param_7 = _2636 + 4;\n    vec4 _2655 = fa_light_texel(param_7);\n    int param_8 = _2636 + 5;\n    vec4 _2660 = fa_light_texel(param_8);\n    float _2672 = _2660.x * max(dot(_2650, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2677 = clamp(dot(n, l), 0.0, 1.0);\n    float _2700 = clamp(dot(n, _2650.xyz), -1.0, 1.0);\n    float _2719 = min(sqrt(1.0 - (_2700 * _2700)) / max(abs(dot(n, world - lpos)) / max(dot(_2650, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2722 = _2592.y;\n    float _2724;\n    if (_2722 > 0.0)\n    {\n        _2724 = _2722;\n    }\n    else\n    {\n        _2724 = 1.5 * _2672;\n    }\n    vec4 _2744 = vec4(world + (n * (_2724 * sqrt(1.0 - (_2677 * _2677)))), 1.0);\n    float _2748 = dot(_2650, _2744);\n    float _2751 = _2660.y;\n    if (_2748 < _2751)\n    {\n        return 1.0;\n    }\n    vec2 _2766 = vec2(dot(fa_light_texel(param_4), _2744), dot(fa_light_texel(param_5), _2744)) / vec2(_2748);\n    float _2768 = _2766.x;\n    bool _2771 = _2768 < _2655.x;\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2768 > _2655.z;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2766.y < _2655.y;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2766.y > _2655.w;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    if (_2798)\n    {\n        return 1.0;\n    }\n    float _2804 = _2592.x;\n    float _2806;\n    if (_2804 > 0.0)\n    {\n        _2806 = _2804;\n    }\n    else\n    {\n        _2806 = 1.5 * _2672;\n    }\n    vec2 param_9 = _2766;\n    vec4 param_10 = _2655;\n    float param_11 = _2748 - (_2806 * (1.0 + (0.5 * _2719)));\n    float param_12 = _2672;\n    float param_13 = 1.0;\n    float param_14 = _2660.z * 0.25;\n    float param_15 = (_2672 * min(_2719, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2751, _2660.z);\n    int param_17 = int(_2587.z + 0.5);\n    float param_18 = _2587.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3366 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    bool _3378;\n    if (_3372)\n    {\n        _3378 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3378 = _3372;\n    }\n    if (_3378)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3390 = fa_light_texel(param);\n        float _3391 = _3390.z;\n        if (_3391 > 0.5)\n        {\n            traced = true;\n            float _3404 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3410 = ((0.00200000009499490261077880859375 * _3404) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3416 = vec4(world, 1.0);\n            float _3421 = dot(fa_mesh_fs_params[28], _3416);\n            if (_3421 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3438 = vec2(dot(fa_mesh_fs_params[26], _3416), dot(fa_mesh_fs_params[27], _3416)) / vec2(_3421);\n                float _3443 = (_3438.x * 0.5) + 0.5;\n                float _3447;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3447 = (_3438.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3447 = 0.5 - (_3438.y * 0.5);\n                }\n                bool _3463 = _3443 >= 0.0;\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3443 < 1.0;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3447 >= 0.0;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                bool _3481;\n                if (_3475)\n                {\n                    _3481 = _3447 < 1.0;\n                }\n                else\n                {\n                    _3481 = _3475;\n                }\n                if (_3481)\n                {\n                    ivec2 _3488 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3499 = clamp(ivec2(vec2(_3443, _3447) * fa_mesh_fs_params[24].zw), ivec2(0), _3488 - ivec2(1));\n                    float _3503;\n                    if (_3391 < 1.5)\n                    {\n                        _3503 = 1.0;\n                    }\n                    else\n                    {\n                        _3503 = (_3391 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3518 = texelFetch(fa_screen_tex_fa_shadow_smp, _3499, 0);\n                    bool _3521 = _3518.w > 0.5;\n                    bool _3531;\n                    if (_3521)\n                    {\n                        _3531 = abs(_3404 - _3518.x) <= _3410;\n                    }\n                    else\n                    {\n                        _3531 = _3521;\n                    }\n                    if (_3531)\n                    {\n                        best = mod(floor(_3518.z / _3503), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3499 + ivec2(-1);\n                        ivec2 param_2 = _3488;\n                        float param_3 = _3404;\n                        float param_4 = _3410;\n                        float param_5 = _3503;\n                        float param_6 = best;\n                        float _3557 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3557;\n                        ivec2 param_7 = _3499 + ivec2(0, -1);\n                        ivec2 param_8 = _3488;\n                        float param_9 = _3404;\n                        float param_10 = _3410;\n                        float param_11 = _3503;\n                        float param_12 = _3557;\n                        float _3572 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3572;\n                        ivec2 param_13 = _3499 + ivec2(1, -1);\n                        ivec2 param_14 = _3488;\n                        float param_15 = _3404;\n                        float param_16 = _3410;\n                        float param_17 = _3503;\n                        float param_18 = _3572;\n                        float _3587 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3587;\n                        ivec2 param_19 = _3499 + ivec2(-1, 0);\n                        ivec2 param_20 = _3488;\n                        float param_21 = _3404;\n                        float param_22 = _3410;\n                        float param_23 = _3503;\n                        float param_24 = _3587;\n                        float _3602 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3602;\n                        ivec2 param_25 = _3499 + ivec2(1, 0);\n                        ivec2 param_26 = _3488;\n                        float param_27 = _3404;\n                        float param_28 = _3410;\n                        float param_29 = _3503;\n                        float param_30 = _3602;\n                        float _3617 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3617;\n                        ivec2 param_31 = _3499 + ivec2(-1, 1);\n                        ivec2 param_32 = _3488;\n                        float param_33 = _3404;\n                        float param_34 = _3410;\n                        float param_35 = _3503;\n                        float param_36 = _3617;\n                        float _3632 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3632;\n                        ivec2 param_37 = _3499 + ivec2(0, 1);\n                        ivec2 param_38 = _3488;\n                        float param_39 = _3404;\n                        float param_40 = _3410;\n                        float param_41 = _3503;\n                        float param_42 = _3632;\n                        float _3647 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3647;\n                        ivec2 param_43 = _3499 + ivec2(1);\n                        ivec2 param_44 = _3488;\n                        float param_45 = _3404;\n                        float param_46 = _3410;\n                        float param_47 = _3503;\n                        float param_48 = _3647;\n                        float _3662 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3662;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3665 = !traced;\n    bool _3672;\n    if (!_3665)\n    {\n        _3672 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3672 = _3665;\n    }\n    if (_3672)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2091;\n    if (i == 0)\n    {\n        _2091 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2107;\n        if (i == 1)\n        {\n            _2107 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2115;\n            if (i == 2)\n            {\n                _2115 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2115 = fa_shadows[24].w;\n            }\n            _2107 = _2115;\n        }\n        _2091 = _2107;\n    }\n    return _2091;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2394 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2399 = clamp(dot(n, l), 0.0, 1.0);\n    float _2405 = sqrt(1.0 - (_2399 * _2399));\n    float _2413 = min(_2405 / max(_2399, 0.20000000298023223876953125), 4.0);\n    float _2418;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2418 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2418 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2443 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2418 * _2405)), 1.0);\n    float _2450 = _2443.x;\n    bool _2453 = _2450 < fa_shadows[ci * 1 + 16].x;\n    bool _2462;\n    if (!_2453)\n    {\n        _2462 = _2450 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2462 = _2453;\n    }\n    bool _2471;\n    if (!_2462)\n    {\n        _2471 = _2443.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2471 = _2462;\n    }\n    bool _2480;\n    if (!_2471)\n    {\n        _2480 = _2443.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2480 = _2471;\n    }\n    bool _2487;\n    if (!_2480)\n    {\n        _2487 = _2443.z > 1.0;\n    }\n    else\n    {\n        _2487 = _2480;\n    }\n    if (_2487)\n    {\n        return -1.0;\n    }\n    float _2495;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2495 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2495 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2443.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2443.z - ((_2495 * (1.0 + (0.5 * _2413))) / _2394);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2394;\n    float param_5 = _2394 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2413, 3.0)) * 0.5) / _2394;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2873 = int(fa_shadows[25].x + 0.5);\n    if (_2873 < 1)\n    {\n        return 1.0;\n    }\n    float _2888 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2873 - 1;\n    if (_2888 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2900 = _2873 > 1;\n    bool _2907;\n    if (_2900)\n    {\n        _2907 = _2888 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2907 = _2900;\n    }\n    if (_2907)\n    {\n        ci = 1;\n    }\n    bool _2911 = _2873 > 2;\n    bool _2918;\n    if (_2911)\n    {\n        _2918 = _2888 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2918 = _2911;\n    }\n    if (_2918)\n    {\n        ci = 2;\n    }\n    bool _2922 = _2873 > 3;\n    bool _2929;\n    if (_2922)\n    {\n        _2929 = _2888 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2929 = _2922;\n    }\n    if (_2929)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2940 = min(_2873, 4);\n    float _2981;\n    for (int c = ci; c < _2940; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2960 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2960;\n            break;\n        }\n        if (_2960 < 0.0)\n        {\n            continue;\n        }\n        s = _2960;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2981 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2981 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3000 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _2981, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2888 - (fa_shadow_split_at(param_7) - _3000)) / _3000, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3032;\n        if ((ci + 1) < _2873)\n        {\n            _3032 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3032 = 1.0;\n        }\n        s = mix(s, _3032, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3140 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3146;\n    if (_3140)\n    {\n        _3146 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3146 = _3140;\n    }\n    if (_3146)\n    {\n        float _3160 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3168 = vec4(fa_world_pos, 1.0);\n        float _3174 = dot(fa_mesh_fs_params[28], _3168);\n        if (_3174 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3193 = vec2(dot(fa_mesh_fs_params[26], _3168), dot(fa_mesh_fs_params[27], _3168)) / vec2(_3174);\n            float _3198 = (_3193.x * 0.5) + 0.5;\n            float _3202;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3202 = (_3193.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3202 = 0.5 - (_3193.y * 0.5);\n            }\n            bool _3218 = _3198 >= 0.0;\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3198 < 1.0;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3202 >= 0.0;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            bool _3236;\n            if (_3230)\n            {\n                _3236 = _3202 < 1.0;\n            }\n            else\n            {\n                _3236 = _3230;\n            }\n            if (_3236)\n            {\n                vec4 _3261 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3198, _3202) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3264 = _3261.w > 0.5;\n                bool _3280;\n                if (_3264)\n                {\n                    _3280 = abs(_3160 - _3261.x) <= (((0.00200000009499490261077880859375 * _3160) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3280 = _3264;\n                }\n                if (_3280)\n                {\n                    rt_hit = true;\n                    rt_vis = _3261.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3287 = !rt_hit;\n    bool _3294;\n    if (!_3287)\n    {\n        _3294 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3294 = _3287;\n    }\n    if (_3294)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3310;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3310 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3310 = rt_vis;\n        }\n        return _3310;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4040 = fa_mesh_fs_params[24].x < 0.5;\n    bool _4047;\n    if (!_4040)\n    {\n        _4047 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4047 = _4040;\n    }\n    if (_4047)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4060 = fa_light_texel(param);\n    float _4061 = _4060.y;\n    float len = _4061;\n    if (_4061 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4073 = length(world - fa_mesh_fs_params[0].xyz);\n    float _4082 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _4073);\n    if (_4082 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4088 = len;\n    float _4091 = min(_4088, 0.89999997615814208984375 * dist);\n    len = _4091;\n    float _4097 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4073);\n    float _4102 = _4097 + (0.5 * _4091);\n    vec3 _4108 = world + (gn * _4097);\n    float _4110 = fa_shadow_noise();\n    float occ = 0.0;\n    float _4172;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4126 = (float(k) + _4110) * 0.083333335816860198974609375;\n        vec3 _4134 = _4108 + (l * (_4126 * len));\n        vec4 _4140 = vec4(_4134, 1.0);\n        float _4145 = dot(fa_mesh_fs_params[28], _4140);\n        if (_4145 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _4163 = vec2(dot(fa_mesh_fs_params[26], _4140), dot(fa_mesh_fs_params[27], _4140)) / vec2(_4145);\n        float _4167 = _4163.x * 0.5;\n        float _4168 = _4167 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _4172 = (_4163.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _4172 = 0.5 - (_4163.y * 0.5);\n        }\n        bool _4188 = _4168 < 0.0;\n        bool _4195;\n        if (!_4188)\n        {\n            _4195 = _4168 >= 1.0;\n        }\n        else\n        {\n            _4195 = _4188;\n        }\n        bool _4202;\n        if (!_4195)\n        {\n            _4202 = _4172 < 0.0;\n        }\n        else\n        {\n            _4202 = _4195;\n        }\n        bool _4209;\n        if (!_4202)\n        {\n            _4209 = _4172 >= 1.0;\n        }\n        else\n        {\n            _4209 = _4202;\n        }\n        if (_4209)\n        {\n            break;\n        }\n        vec4 _4233 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4168, _4172) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_4233.w < 0.5)\n        {\n            continue;\n        }\n        float _4251 = (dot(fa_mesh_fs_params[29].xyz, _4134) + fa_mesh_fs_params[29].w) - _4233.x;\n        if ((_4251 > _4097) && (_4251 < _4102))\n        {\n            occ = max(occ, (1.0 - (_4126 * _4126)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_4168, 0.5 - _4167), min(_4172, 1.0 - _4172))));\n        }\n    }\n    return 1.0 - (occ * _4082);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _4383 = fa_baked_keep(param);\n    if (_4383 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _4409 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6514 = _4409.color;\n    float _6515 = _4409.attenuation;\n    float _6516 = _4409.shadow;\n    bool _4412 = _4409.type == 0;\n    if (_4412 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _4409.direction;\n        float _4423 = fa_shadow_factor(param_5, param_6);\n        _6516 = _4423;\n        _6514 *= _4423;\n    }\n    else\n    {\n        bool _4434 = _4409.type != 0;\n        bool _4440;\n        if (_4434)\n        {\n            _4440 = _6515 > 0.0;\n        }\n        else\n        {\n            _4440 = _4434;\n        }\n        if (_4440)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _4409.direction;\n            float _4459 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6516 = _4459;\n            _6514 *= _4459;\n        }\n    }\n    bool _4469 = fa_mesh_fs_params[24].x > 0.5;\n    bool _4475;\n    if (_4469)\n    {\n        _4475 = _6515 > 0.0;\n    }\n    else\n    {\n        _4475 = _4469;\n    }\n    if (_4475)\n    {\n        float _4482;\n        if (_4412)\n        {\n            _4482 = 1000000000.0;\n        }\n        else\n        {\n            _4482 = _4409._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _4409.direction;\n        float param_18 = _4482;\n        float _4500 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6516 *= _4500;\n        _6514 *= _4500;\n    }\n    float _4513 = _6515;\n    float _4514 = _4513 * _4383;\n    _6515 = _4514;\n    vec3 _4518 = _6514;\n    vec3 _4519 = _4518 * _4383;\n    _6514 = _4519;\n    return LightSample(_4409.direction, _4519, _4514, _6516, _4409._distance, _4409.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3060 = int(fa_shadows[25].x + 0.5);\n    float _3070 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3075 = _3060 > 0;\n    bool _3084;\n    if (_3075)\n    {\n        int param = _3060 - 1;\n        _3084 = _3070 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3084 = _3075;\n    }\n    if (_3084)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3090 = _3060 > 1;\n        bool _3097;\n        if (_3090)\n        {\n            _3097 = _3070 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3097 = _3090;\n        }\n        if (_3097)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3103 = _3060 > 2;\n        bool _3110;\n        if (_3103)\n        {\n            _3110 = _3070 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3110 = _3103;\n        }\n        if (_3110)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3116 = _3060 > 3;\n        bool _3123;\n        if (_3116)\n        {\n            _3123 = _3070 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3123 = _3116;\n        }\n        if (_3123)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _4599 = ivec2(frag) & ivec2(3);\n    int _4602 = _4599.x;\n    int _4605 = _4599.y;\n    int _4606 = _4605 & 1;\n    int _4619 = _4605 >> 1;\n    return (float((4 * ((2 * ((_4602 & 1) ^ _4606)) + _4606)) + ((2 * ((_4602 >> 1) ^ _4619)) + _4619)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _4642 = fa_mesh_fs_params[54].z > 0.5;\n    if (_4642)\n    {\n        vec3 param = c;\n        vec3 _4647 = fa_linear_to_srgb(param);\n        c = _4647;\n    }\n    float _4652 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _4657;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _4657 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4657 = 0.5;\n    }\n    c = floor((c * _4652) + vec3(_4657)) / vec3(_4652);\n    if (_4642)\n    {\n        vec3 param_2 = c;\n        vec3 _4683 = fa_srgb_to_linear(param_2);\n        c = _4683;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6270 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6270 = -_6270;\n    }\n    vec2 param = fa_uv;\n    vec2 _5809 = fa_retro_uv(param);\n    vec3 _5819 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n    Surface _5827 = fa_standard_surface(param_2);\n    vec3 _6309 = _5827.albedo;\n    float _6310 = _5827.alpha;\n    vec3 _6311 = _5827.normal;\n    float _6312 = _5827.metallic;\n    float _6313 = _5827.roughness;\n    float _6314 = _5827.occlusion;\n    vec3 _6315 = _5827.emission;\n    float _6316 = _5827.clearcoat;\n    float _6317 = _5827.clearcoat_roughness;\n    vec3 _6318 = _5827.sheen_color;\n    float _6319 = _5827.sheen_roughness;\n    float _6320 = _5827.anisotropy;\n    float _6321 = _5827.anisotropy_rotation;\n    float _6322 = _5827.specular;\n    float _6323 = _5827.ior;\n    vec3 _6324 = _5827.specular_color;\n    float _6325 = _5827.transmission;\n    float _6326 = _5827.thickness;\n    vec3 _6327 = _5827.attenuation_color;\n    float _6328 = _5827.attenuation_distance;\n    float _6329 = _5827.hair;\n    float _6330 = _5827.hair_shift;\n    float _6331 = _5827.hair_secondary_shift;\n    vec3 _6332 = _5827.hair_secondary_color;\n    float _6333 = _5827.hair_wrap;\n    vec2 _6334 = _5827.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n    Surface param_4 = _5827;\n    surface(param_3, param_4);\n    _6309 = param_4.albedo;\n    _6310 = param_4.alpha;\n    _6311 = param_4.normal;\n    _6312 = param_4.metallic;\n    _6313 = param_4.roughness;\n    _6314 = param_4.occlusion;\n    _6315 = param_4.emission;\n    _6316 = param_4.clearcoat;\n    _6317 = param_4.clearcoat_roughness;\n    _6318 = param_4.sheen_color;\n    _6319 = param_4.sheen_roughness;\n    _6320 = param_4.anisotropy;\n    _6321 = param_4.anisotropy_rotation;\n    _6322 = param_4.specular;\n    _6323 = param_4.ior;\n    _6324 = param_4.specular_color;\n    _6325 = param_4.transmission;\n    _6326 = param_4.thickness;\n    _6327 = param_4.attenuation_color;\n    _6328 = param_4.attenuation_distance;\n    _6329 = param_4.hair;\n    _6330 = param_4.hair_shift;\n    _6331 = param_4.hair_secondary_shift;\n    _6332 = param_4.hair_secondary_color;\n    _6333 = param_4.hair_wrap;\n    _6334 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6270;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6309 = param_7;\n    _6311 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6309;\n    }\n    else\n    {\n        vec3 _5866 = _6311;\n        vec3 _5867 = normalize(_5866);\n        _6311 = _5867;\n        vec3 param_9 = _5867;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n        Surface param_11 = Surface(_6309, _6310, _6311, _6312, _6313, _6314, _6315, _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334);\n        vec3 param_12 = fa_indirect_diffuse(param_9);\n        vec3 lit = ambient(param_10, param_11, param_12);\n        int _5886 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5886; ln++)\n        {\n            int param_13 = ln;\n            int _5899 = fa_cl_light(param_13);\n            int param_14 = _5899;\n            if (fa_baked_keep(param_14) <= 0.0)\n            {\n                continue;\n            }\n            int param_15 = _5899;\n            vec3 param_16 = fa_world_pos;\n            vec3 param_17 = _6270;\n            LightSample _5915 = fa_light_shadowed(param_15, param_16, param_17);\n            SurfaceInput param_18 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n            Surface param_19 = Surface(_6309, _6310, _6311, _6312, _6313, _6314, _6315, _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334);\n            LightSample param_20 = _5915;\n            lit += light(param_18, param_19, param_20);\n        }\n        result = lit;\n    }\n    vec3 _5930 = result;\n    vec3 _5931 = _5930 + _6315;\n    result = _5931;\n    vec3 param_21 = _5931;\n    vec3 param_22 = fa_world_pos;\n    result = fa_shadow_debug(param_21, param_22);\n    bool _5940 = fa_mesh_fs_params[7].w > 0.0;\n    bool _5947;\n    if (!_5940)\n    {\n        _5947 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _5947 = _5940;\n    }\n    if (_5947)\n    {\n        vec3 _5956 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _5962 = dot(_5956, fa_mesh_fs_params[9].xyz);\n        bool _5966 = fa_mesh_fs_params[9].w > 0.5;\n        float _5967;\n        if (_5966)\n        {\n            _5967 = _5962;\n        }\n        else\n        {\n            _5967 = length(_5956);\n        }\n        float _5979 = _5967 - fa_mesh_fs_params[8].x;\n        if (_5979 > 0.0)\n        {\n            float _5988 = fa_mesh_fs_params[7].w * _5979;\n            float tau = _5988 * _5988;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6004;\n                if (_5966)\n                {\n                    _6004 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _5962);\n                }\n                else\n                {\n                    _6004 = fa_mesh_fs_params[0].y;\n                }\n                float _6025 = mix(_6004, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _5967, 0.0, 1.0));\n                float _6029 = fa_world_pos.y - _6025;\n                float _6034 = _6025 - fa_mesh_fs_params[8].z;\n                float _6039 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6042 = _6034 <= 0.0;\n                bool _6043 = !_6042;\n                bool _6049;\n                if (_6043)\n                {\n                    _6049 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6049 = _6042;\n                }\n                float _6050;\n                if (_6049)\n                {\n                    _6050 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6050 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6034, 80.0));\n                }\n                bool _6077;\n                if (_6043)\n                {\n                    _6077 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6077 = _6042;\n                }\n                float _6078;\n                if (_6077)\n                {\n                    _6078 = fa_mesh_fs_params[8].y * _6034;\n                }\n                else\n                {\n                    _6078 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6034, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6103 = _6039 <= 0.0;\n                bool _6110;\n                if (!_6103)\n                {\n                    _6110 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6110 = _6103;\n                }\n                float _6111;\n                if (_6110)\n                {\n                    _6111 = fa_mesh_fs_params[8].y * _6039;\n                }\n                else\n                {\n                    _6111 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6039, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6138;\n                if (abs(_6029) < 0.001000000047497451305389404296875)\n                {\n                    _6138 = _6050;\n                }\n                else\n                {\n                    _6138 = (_6111 - _6078) / _6029;\n                }\n                tau += (_5979 * max(_6138, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_5967 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_23 = result;\n        vec3 _6208 = fa_retro_depth(param_23);\n        result = _6208;\n    }\n    fa_frag_color = vec4(result, _6310);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_48",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_449",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_2101",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _284 = int(fa_skin[0].y);\n    if (_284 < 0)\n    {\n        return;\n    }\n    int param = _284;\n    vec4 _293 = fa_pal_texel(param);\n    int _299 = min(int(_293.x), 64);\n    int _303 = int(_293.y);\n    int _308 = max(int(_293.z), 1);\n    int _312 = int(_293.w);\n    int _315 = _312 & 1;\n    int _316 = 1 + _315;\n    int _320 = _316 + ((_312 >> 1) & 1);\n    if (gl_VertexID >= _303)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _360;\n    for (int i = 0; i < _299; i++)\n    {\n        int param_1 = (_284 + 1) + (i >> 1);\n        vec4 _355 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _360 = _355.xy;\n        }\n        else\n        {\n            _360 = _355.zw;\n        }\n        int _378 = ((int(_360.x) * _303) + gl_VertexID) * _320;\n        int param_2 = _378;\n        int param_3 = _308;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _360.y);\n        if (shading)\n        {\n            if (_315 != 0)\n            {\n                int param_4 = _378 + 1;\n                int param_5 = _308;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _360.y);\n            }\n            if ((_312 & 2) != 0)\n            {\n                int param_6 = _378 + _316;\n                int param_7 = _308;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _360.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _437 = tangent;\n    vec3 _439 = _437.xyz + dt;\n    tangent.x = _439.x;\n    tangent.y = _439.y;\n    tangent.z = _439.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _174 = cross(model[1].xyz, model[2].xyz);\n    float _178 = (dot(model[0].xyz, _174) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_174 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _178, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _178), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _81 = fa_mesh_vs_params[11].x > 0.0;\n    bool _89;\n    if (_81)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _81;\n    }\n    if (_89)\n    {\n        vec2 _103 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        vec2 _119 = (floor(((_104.xy / vec2(_107)) * _103) + vec2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _131;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _471 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _601 = _471.world_pos;\n    fa_world_pos = _601;\n    fa_world_normal = _471.world_normal;\n    fa_world_tangent = _471.world_tangent;\n    fa_vertex_color = _471.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_601, 1.0);\n    vec4 _500 = fa_retro_snap(param_6);\n    vec2 param_7 = _471.uv;\n    vec4 param_8 = _500;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _500;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _4583;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _4583 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4583 = uv;\n    }\n    return _4583;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1377 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1384;\n    if (!_1377)\n    {\n        _1384 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1384 = _1377;\n    }\n    bool _1392;\n    if (!_1384)\n    {\n        _1392 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1392 = _1384;\n    }\n    bool _1399;\n    if (!_1392)\n    {\n        _1399 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1399 = _1392;\n    }\n    bool _1406;\n    if (!_1399)\n    {\n        _1406 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1406 = _1399;\n    }\n    if (_1406)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1416 = vec4(world_pos, 1.0);\n    float _1422 = dot(fa_mesh_fs_params[16], _1416);\n    if (!(_1422 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1444 = vec2(dot(fa_mesh_fs_params[14], _1416), dot(fa_mesh_fs_params[15], _1416)) / vec2(_1422);\n    int _1448 = int(fa_mesh_fs_params[18].x);\n    int _1452 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1452) + clamp(int(floor(((_1444.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1452 - 1)) * _1448)) + clamp(int(floor(((_1444.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1448 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1528 = fa_cluster_texel(param);\n    return ivec2(int(_1528.x), int(_1528.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _4328 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _4331 = fwidth(_4328);\n    bool _4334 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4341;\n    if (!_4334)\n    {\n        _4341 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _4341 = _4334;\n    }\n    if (_4341)\n    {\n        fa_rt_slope = min(1.5 * _4331, 0.100000001490116119384765625 * _4328);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _4357 = fa_cluster_lookup(param);\n    fa_cl_slot = _4357.x;\n    fa_cl_local = _4357.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _4567 = fa_linear_to_srgb(param);\n        c = _4567;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _4575 = fa_srgb_to_linear(param_1);\n            c = _4575;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _332;\n    if (i.front_facing)\n    {\n        _332 = i.world_normal;\n    }\n    else\n    {\n        _332 = -i.world_normal;\n    }\n    vec3 _356 = normalize(i.world_tangent.xyz - (_332 * dot(_332, i.world_tangent.xyz)));\n    vec3 _383 = normalize(((_356 * m.x) + ((cross(_332, _356) * i.world_tangent.w) * m.y)) + (_332 * m.z));\n    vec3 _386;\n    if (i.front_facing)\n    {\n        _386 = _383;\n    }\n    else\n    {\n        _386 = -_383;\n    }\n    return _386;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _4715 = fa_tex_fix(param_2, param_3);\n    vec4 _6738 = base_t;\n    _6738.x = _4715.x;\n    _6738.y = _4715.y;\n    _6738.z = _4715.z;\n    base_t = _6738;\n    vec4 _4729 = (_6738 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6534 = i.world_normal;\n    vec2 _6557 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _4765 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_4765 * 2.0) - vec3(1.0);\n        bool _4772 = fa_mesh_fs_params[57].w > 0.5;\n        bool _4779;\n        if (_4772)\n        {\n            _4779 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _4779 = _4772;\n        }\n        if (_4779)\n        {\n            _6557 = m.xy;\n        }\n        else\n        {\n            vec3 _4788 = m;\n            vec2 _4790 = _4788.xy * fa_mesh_fs_params[6].x;\n            vec3 _6746 = _4788;\n            _6746.x = _4790.x;\n            _6746.y = _4790.y;\n            m = _6746;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _6746;\n            _6534 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _4820 = fa_tex_fix(param_12, param_13);\n    vec4 _6749 = mrt;\n    _6749.x = _4820.x;\n    _6749.y = _4820.y;\n    _6749.z = _4820.z;\n    mrt = _6749;\n    vec4 _4850 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _4850.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _4861 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _4893 = fa_tex_fix(param_20, param_21);\n    float _6539 = fa_mesh_fs_params[20].x;\n    float _6540 = fa_mesh_fs_params[20].y;\n    float _6543 = fa_mesh_fs_params[20].z;\n    float _6542 = fa_mesh_fs_params[21].w;\n    float _6545 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6539 *= _4861.y;\n            _6540 *= _4861.z;\n            _6542 *= _4850.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6543 *= mrt.x;\n            _6545 *= mrt.w;\n        }\n    }\n    return Surface(_4729.xyz, _4729.w, _6534, clamp(fa_mesh_fs_params[5].x * _4820.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _4820.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_4861.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _4893), _6539, _6540, fa_mesh_fs_params[21].xyz, _6542, _6543, fa_mesh_fs_params[20].w, _6545, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _6557);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1608 = rect.zw - rect.xy;\n    vec2 _1612 = _1608 * atlas;\n    vec2 _1616 = ddx * _1612;\n    vec2 _1620 = ddy * _1612;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1608), clamp(0.5 * log2(max(max(dot(_1616, _1616), dot(_1620, _1620)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1653 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1660;\n    if (!_1653)\n    {\n        _1660 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1660 = _1653;\n    }\n    if (_1660)\n    {\n        return;\n    }\n    vec3 _1666 = dFdx(world_pos);\n    vec3 _1669 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1673 = fa_cluster_texel(param);\n    int _1677 = int(_1673.w);\n    if (_1677 < 1)\n    {\n        return;\n    }\n    int _1687 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1687;\n    vec4 _1691 = fa_light_texel(param_1);\n    vec2 _1694 = _1691.yz;\n    int _1698 = int(_1691.w);\n    int param_2 = _1687 + 1;\n    vec4 _1703 = fa_light_texel(param_2);\n    float _1704 = _1703.x;\n    int _1710 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1714 = int(_1673.z);\n    vec3 _1979;\n    for (int k = 0; k < _1677; k++)\n    {\n        int _1727 = _1714 + k;\n        int param_3 = _1698 + (_1727 >> 2);\n        int _1744 = (_1687 + 2) + (int(fa_light_texel(param_3)[_1727 & 3]) * 7);\n        int param_4 = _1744 + 6;\n        vec4 _1749 = fa_light_texel(param_4);\n        if (((int(_1749.w + 0.5) >> _1710) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1744;\n        vec4 _1764 = fa_light_texel(param_5);\n        int param_6 = _1744 + 1;\n        vec4 _1769 = fa_light_texel(param_6);\n        int param_7 = _1744 + 2;\n        vec4 _1774 = fa_light_texel(param_7);\n        vec3 _1777 = _1764.xyz;\n        float _1782 = dot(_1777, world_pos) + _1764.w;\n        vec3 _1784 = _1769.xyz;\n        float _1789 = dot(_1784, world_pos) + _1769.w;\n        vec3 _1791 = _1774.xyz;\n        float _1796 = dot(_1791, world_pos) + _1774.w;\n        bool _1801 = abs(_1782) > 0.5;\n        bool _1809;\n        if (!_1801)\n        {\n            _1809 = abs(_1789) > 0.5;\n        }\n        else\n        {\n            _1809 = _1801;\n        }\n        bool _1817;\n        if (!_1809)\n        {\n            _1817 = abs(_1796) > 0.5;\n        }\n        else\n        {\n            _1817 = _1809;\n        }\n        if (_1817)\n        {\n            continue;\n        }\n        float _1832 = clamp(dot(geo_normal, normalize(_1791)) * _1749.z, 0.0, 1.0);\n        if (_1832 <= 0.0)\n        {\n            continue;\n        }\n        float _1852 = (clamp((0.5 - abs(_1796)) * 10.0, 0.0, 1.0) * _1832) * _1749.x;\n        vec2 _1860 = vec2(_1782 + 0.5, 0.5 - _1789);\n        vec2 _1870 = vec2(dot(_1777, _1666), dot(_1784, _1666));\n        vec2 _1880 = vec2(dot(_1777, _1669), dot(_1784, _1669));\n        int param_8 = _1744 + 5;\n        vec4 _1885 = fa_light_texel(param_8);\n        int param_9 = _1744 + 3;\n        vec4 _1890 = fa_light_texel(param_9);\n        int param_10 = _1744 + 4;\n        vec4 _1895 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1885.xyz;\n        bool _1905 = _1890.z > _1890.x;\n        if (_1905)\n        {\n            vec4 param_11 = _1890;\n            vec2 param_12 = _1860;\n            vec2 param_13 = _1694;\n            vec2 param_14 = _1870;\n            vec2 param_15 = _1880;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1704 > 0.5) && (_1704 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1931 = fa_dc_to_linear(param_16);\n                vec4 _6634 = tx;\n                _6634.x = _1931.x;\n                _6634.y = _1931.y;\n                _6634.z = _1931.z;\n                tx = _6634;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1852 * tex_a) * _1885.w, 0.0, 1.0)));\n        if (_1895.z > _1895.x)\n        {\n            vec4 param_17 = _1895;\n            vec2 param_18 = _1860;\n            vec2 param_19 = _1694;\n            vec2 param_20 = _1870;\n            vec2 param_21 = _1880;\n            vec4 _1975 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1704 > 1.5)\n            {\n                vec3 param_22 = _1975.xyz;\n                vec3 _1985 = fa_dc_to_srgb(param_22);\n                _1979 = _1985;\n            }\n            else\n            {\n                _1979 = _1975.xyz;\n            }\n            vec3 _1994 = (_1979 * 2.0) - vec3(1.0);\n            vec2 _1999 = _1994.xy * _1749.y;\n            vec3 _2021 = (normalize(_1777) * _1999.x) + (normalize(_1784) * _1999.y);\n            vec3 _2024 = normalize(normal);\n            normal = normalize(mix(_2024, normalize((_2024 * max(_1994.z, 0.0500000007450580596923828125)) + (_2021 - (_2024 * dot(_2024, _2021)))), vec3(clamp(_1852 * (_1905 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3791 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3791;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _3900 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _3906 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_3900 > 0.0005000000237487256526947021484375)\n    {\n        if (_3906)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3900;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _3900;\n        }\n    }\n    bool _3958 = fa_mesh_fs_params[42].w > 0.0;\n    if (_3958)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _3989 = fa_mesh_fs_params[47].w > 0.0;\n    if (_3989)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_3906 || _3958) || _3989)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3811 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3814 = _3811.x;\n    float _3816 = _3811.z;\n    vec2 e = vec2(_3814, _3816);\n    if (_3811.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3816)) * ((_3814 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3814)) * ((_3816 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _5023 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _5028 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _5033 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _5038 = fa_light_texel(param_3);\n    bool _5041 = _5038.z < 0.5;\n    bool _5049;\n    if (!_5041)\n    {\n        _5049 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _5049 = _5041;\n    }\n    if (_5049)\n    {\n        return vec3(0.0);\n    }\n    float _5056 = max(_5023.w, 9.9999997473787516355514526367188e-05);\n    vec3 _5059 = _5028.xyz;\n    vec3 _5063 = _5023.xyz;\n    vec3 _5067 = (fa_world_pos - _5063) / vec3(_5056);\n    vec3 _5076 = min(_5067 + vec3(0.5), (_5059 - vec3(0.5)) - _5067);\n    float _5085 = min(_5076.x, min(_5076.y, _5076.z));\n    if (!(_5085 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _5100 = _5059 - vec3(1.0);\n    vec3 _5101 = clamp(_5067, vec3(0.0), _5100);\n    vec3 _5109 = min(floor(_5101), max(_5059 - vec3(2.0), vec3(0.0)));\n    vec3 _5113 = _5101 - _5109;\n    vec3 _5125 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _5056));\n    int _5130 = int(_5033.y + 0.5);\n    float _5135 = 0.3257350027561187744140625 * n.y;\n    float _5139 = 0.3257350027561187744140625 * n.z;\n    float _5143 = 0.3257350027561187744140625 * n.x;\n    float _5150 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _5157 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _5166 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _5173 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _5186 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _5193 = 8 + int(_5038.w);\n    float _5220;\n    float _5233;\n    float _5247;\n    for (int k = 0; k < _5193; k++)\n    {\n        float _5206 = float(k & 1);\n        float _5210 = float((k >> 1) & 1);\n        float _5214 = float((k >> 2) & 1);\n        if (_5206 > 0.5)\n        {\n            _5220 = _5113.x;\n        }\n        else\n        {\n            _5220 = 1.0 - _5113.x;\n        }\n        if (_5210 > 0.5)\n        {\n            _5233 = _5113.y;\n        }\n        else\n        {\n            _5233 = 1.0 - _5113.y;\n        }\n        if (_5214 > 0.5)\n        {\n            _5247 = _5113.z;\n        }\n        else\n        {\n            _5247 = 1.0 - _5113.z;\n        }\n        float _5257 = (_5220 * _5233) * _5247;\n        if (!(_5257 > 0.0))\n        {\n            continue;\n        }\n        vec3 _5270 = min(_5109 + vec3(_5206, _5210, _5214), _5100);\n        int _5290 = int(((_5033.x + _5270.x) + (_5028.x * (_5270.y + (_5028.y * _5270.z)))) + 0.5);\n        vec2 _5305 = vec2(float(_5290 % _5130) * 10.0, 1024.0 + (float(_5290 / _5130) * 11.0));\n        vec2 param_4 = _5305 + vec2(9.5, 10.5);\n        vec4 _5313 = fa_gi_fetch(param_4);\n        bool _5316 = _5313.y < 0.5;\n        bool _5325;\n        if (!_5316)\n        {\n            _5325 = _5313.x > _5038.y;\n        }\n        else\n        {\n            _5325 = _5316;\n        }\n        if (_5325)\n        {\n            continue;\n        }\n        vec3 _5337 = _5125 - (_5063 + (_5270 * _5056));\n        float _5340 = length(_5337);\n        vec3 _5346 = _5337 / vec3(max(_5340, 9.9999997473787516355514526367188e-05));\n        float _5356 = max(9.9999997473787516355514526367188e-05, (dot(-_5346, n) + 1.0) * 0.5);\n        float w = _5257 * (_5356 * _5356);\n        vec3 param_5 = _5346;\n        vec2 param_6 = (_5305 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _5376 = fa_gi_fetch(param_6);\n        float _5383 = _5340 / max(_5033.z, 9.9999997473787516355514526367188e-05);\n        float _5386 = _5376.x;\n        if (_5383 > _5386)\n        {\n            float _5399 = max(_5376.y - (_5386 * _5386), 0.0);\n            float _5404 = _5383 - _5386;\n            float _5413 = _5399 / max(_5399 + (_5404 * _5404), 9.9999999600419720025001879548654e-13);\n            w *= ((_5413 * _5413) * _5413);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _5305 + vec2(0.5, 10.5);\n        vec2 param_8 = _5305 + vec2(1.5, 10.5);\n        vec2 param_9 = _5305 + vec2(2.5, 10.5);\n        vec2 param_10 = _5305 + vec2(3.5, 10.5);\n        vec2 param_11 = _5305 + vec2(4.5, 10.5);\n        vec2 param_12 = _5305 + vec2(5.5, 10.5);\n        vec2 param_13 = _5305 + vec2(6.5, 10.5);\n        vec2 param_14 = _5305 + vec2(7.5, 10.5);\n        vec2 param_15 = _5305 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _5135)) + (fa_gi_fetch(param_9).xyz * _5139)) + (fa_gi_fetch(param_10).xyz * _5143)) + (fa_gi_fetch(param_11).xyz * _5150)) + (fa_gi_fetch(param_12).xyz * _5157)) + (fa_gi_fetch(param_13).xyz * _5166)) + (fa_gi_fetch(param_14).xyz * _5173)) + (fa_gi_fetch(param_15).xyz * _5186)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_5085 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _5541;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _5541 = _5038.x;\n    }\n    else\n    {\n        _5541 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_5033.w * _5541);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _5565 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _5570 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _5575 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _5575) && (k < 8); k++)\n    {\n        int param = _5570 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _5565;\n        vec3 _5600 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5605 = param_3 * left;\n        acc += (_5600 * _5605);\n        left -= _5605;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _5634 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5634;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _5676 = vec4(fa_world_pos, 1.0);\n        vec2 _5695 = vec2(dot(fa_mesh_fs_params[26], _5676), dot(fa_mesh_fs_params[27], _5676)) / vec2(max(dot(fa_mesh_fs_params[28], _5676), 9.9999997473787516355514526367188e-05));\n        float _5704;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5704 = (_5695.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5704 = 0.5 - (_5695.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_5695.x * 0.5) + 0.5, _5704) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    return vec3(0.0, ambientColor.y, 0.0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4298;\n    if (fa_lm.z > 0.5)\n    {\n        _4298 = 0.0;\n    }\n    else\n    {\n        _4298 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _4309 = _4298 < 1.0;\n    bool _4315;\n    if (_4309)\n    {\n        int param = li;\n        _4315 = fa_light_baked(param);\n    }\n    else\n    {\n        _4315 = _4309;\n    }\n    return _4315 ? _4298 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _627 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _640 = (c - (ru * hx)) - p;\n        vec3 _646 = ru * (2.0 * hx);\n        float _652 = max(dot(_646, _646), 9.9999999392252902907785028219223e-09);\n        float _656 = dot(_640, _646);\n        float t = clamp((-_656) / _652, 0.0, 1.0);\n        if (_627)\n        {\n            float _671 = dot(r, _646);\n            float _677 = _652 - (_671 * _671);\n            if (abs(_677) > (9.9999997473787516355514526367188e-06 * _652))\n            {\n                t = clamp(((dot(r, _640) * _671) - _656) / _677, 0.0, 1.0);\n            }\n        }\n        return (p + _640) + (_646 * t);\n    }\n    vec3 q = p;\n    float _709 = dot(r, axis);\n    bool _717;\n    if (_627)\n    {\n        _717 = abs(_709) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _717 = _627;\n    }\n    if (_717)\n    {\n        float _727 = dot(c - p, axis) / _709;\n        if (_727 > 0.0)\n        {\n            q = p + (r * _727);\n        }\n    }\n    vec3 _740 = q - c;\n    vec2 xy = vec2(dot(_740, ru), dot(_740, uu));\n    if (shape > 0.5)\n    {\n        float _755 = length(xy);\n        if (_755 > hx)\n        {\n            xy *= (hx / _755);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _547 = dot(d, right);\n    float _551 = dot(d, up);\n    float _562;\n    if (((_547 * _547) + (_551 * _551)) > 1.0000000133514319600180897396058e-10)\n    {\n        _562 = atan(_551, _547) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _562 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_562 - floor(_562)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _398 = abs(d);\n    float _400 = _398.x;\n    float _402 = _398.y;\n    bool _403 = _400 >= _402;\n    bool _411;\n    if (_403)\n    {\n        _411 = _400 >= _398.z;\n    }\n    else\n    {\n        _411 = _403;\n    }\n    int _412;\n    if (_411)\n    {\n        _412 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _426;\n        if (_402 >= _398.z)\n        {\n            _426 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _426 = (d.z > 0.0) ? 4 : 5;\n        }\n        _412 = _426;\n    }\n    return _412;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _793 = fa_light_base(param);\n    bool _797 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _793;\n    vec4 _801 = fa_light_texel(param_1);\n    int param_2 = _793 + 1;\n    vec4 _806 = fa_light_texel(param_2);\n    float _809 = _806.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _821 = _797 && (_809 > 2.5);\n    fa_light_is_area = _821;\n    bool _823 = _809 < 0.5;\n    vec3 l;\n    if (_823)\n    {\n        l = normalize(_801.xyz);\n        if (_797)\n        {\n            int param_3 = _793 + 6;\n            vec4 _837 = fa_light_texel(param_3);\n            if (_837.z > 0.5)\n            {\n                int param_4 = _793 + 4;\n                vec4 _847 = fa_light_texel(param_4);\n                int param_5 = _793 + 5;\n                vec4 _852 = fa_light_texel(param_5);\n                vec2 param_6 = _837.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _847.xyz) * _847.w, (-dot(world_pos, _852.xyz)) * _852.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _882 = _801.xyz;\n        vec3 _884 = _882 - world_pos;\n        vec3 to_light = _884;\n        float _887 = length(_884);\n        float reach = _887;\n        bool front = true;\n        if (_821)\n        {\n            int param_8 = _793 + 7;\n            reach = max(_887 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _793 + 4;\n            vec4 _911 = fa_light_texel(param_9);\n            int param_10 = _793 + 5;\n            vec4 _916 = fa_light_texel(param_10);\n            int param_11 = _793 + 6;\n            vec4 _921 = fa_light_texel(param_11);\n            float _922 = _921.w;\n            int param_12 = _793 + 2;\n            vec3 _929 = normalize(fa_light_texel(param_12).xyz);\n            bool _931 = _922 > 1.5;\n            bool _939;\n            if (!_931)\n            {\n                _939 = dot(_929, to_light) < 0.0;\n            }\n            else\n            {\n                _939 = _931;\n            }\n            front = _939;\n            vec3 r = vec3(0.0);\n            vec3 _948 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _952 = dot(n, n) > 0.5;\n            bool _960;\n            if (_952)\n            {\n                _960 = dot(_948, _948) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _960 = _952;\n            }\n            if (_960)\n            {\n                r = reflect(-normalize(_948), normalize(n));\n            }\n            vec3 param_13 = _882;\n            vec3 param_14 = _929;\n            vec3 param_15 = _911.xyz;\n            vec3 param_16 = _916.xyz;\n            float param_17 = _911.w;\n            float param_18 = _916.w;\n            float param_19 = _922;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _996 = length(to_light);\n        dist = _996;\n        l = to_light / vec3(max(_996, 9.9999997473787516355514526367188e-05));\n        float _1010 = reach / max(_801.w, 0.001000000047497451305389404296875);\n        float _1016 = clamp(1.0 - (_1010 * _1010), 0.0, 1.0);\n        float _1018;\n        if (front)\n        {\n            _1018 = _1016 * _1016;\n        }\n        else\n        {\n            _1018 = 0.0;\n        }\n        atten = _1018;\n        bool _1029 = _809 < 2.5;\n        if ((_809 > 1.5) && _1029)\n        {\n            int param_22 = _793 + 2;\n            vec4 _1037 = fa_light_texel(param_22);\n            float _1047 = _1037.w;\n            int param_23 = _793 + 3;\n            vec4 _1052 = fa_light_texel(param_23);\n            float _1053 = _1052.x;\n            float cos_inner = _1053;\n            if (_1053 > 1.5)\n            {\n                cos_inner = mix(_1047, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1047, cos_inner, dot(-l, normalize(_1037.xyz)));\n        }\n        if (_797 && (_809 < 1.5))\n        {\n            int param_24 = _793 + 6;\n            vec4 _1077 = fa_light_texel(param_24);\n            if (_1077.z > 0.5)\n            {\n                vec3 _1085 = -to_light;\n                int param_25 = _793 + 4;\n                int param_26 = _793 + 5;\n                vec3 _1099 = fa_light_texel(param_25).xyz;\n                vec3 _1103 = fa_light_texel(param_26).xyz;\n                vec3 _1112 = vec3(dot(_1085, _1099), dot(_1085, _1103), dot(_1085, cross(_1099, _1103)));\n                vec3 param_27 = _1112;\n                int _1116 = fa_cube_face(param_27);\n                int param_28 = _1116;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1143 = vec2(dot(_1112, cross(param_29, param_30)), dot(_1112, param_30)) / vec2(max(dot(_1112, param_29), 9.9999997473787516355514526367188e-05));\n                int _1147 = _1116 / 3;\n                vec2 param_31 = _1077.xy + (vec2(float(_1116 - (_1147 * 3)), float(_1147)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1143.x), 0.5 - (0.5 * _1143.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _793 + 7;\n            vec4 _1177 = fa_light_texel(param_33);\n            if (_1177.z > 0.5)\n            {\n                int param_34 = _793 + 2;\n                int param_35 = _793 + 4;\n                int param_36 = _793 + 5;\n                vec2 param_37 = _1177.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_797 && _1029)\n            {\n                int param_42 = _793 + 6;\n                vec4 _1224 = fa_light_texel(param_42);\n                int param_43 = _793 + 7;\n                vec4 _1229 = fa_light_texel(param_43);\n                bool _1232 = _1224.z > 0.5;\n                bool _1239;\n                if (!_1232)\n                {\n                    _1239 = _1229.z > 0.5;\n                }\n                else\n                {\n                    _1239 = _1232;\n                }\n                if (_1239)\n                {\n                    int param_44 = _793 + 2;\n                    vec4 _1246 = fa_light_texel(param_44);\n                    vec3 _1250 = normalize(_1246.xyz);\n                    int param_45 = _793 + 4;\n                    vec4 _1255 = fa_light_texel(param_45);\n                    int param_46 = _793 + 5;\n                    vec4 _1260 = fa_light_texel(param_46);\n                    if (_1232)\n                    {\n                        vec3 _1268 = -to_light;\n                        float _1275 = _1246.w;\n                        float _1291 = 0.5 / max(dot(_1268, _1250) * (sqrt(max(1.0 - (_1275 * _1275), 0.0)) / max(_1275, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1224.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1268, _1255.xyz) * _1291), 0.5 - (dot(_1268, _1260.xyz) * _1291));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1229.z > 0.5)\n                    {\n                        vec2 param_49 = _1229.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1250;\n                        vec3 param_52 = _1255.xyz;\n                        vec3 param_53 = _1260.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6488 = _806.xyz * atten;\n    if (_797)\n    {\n        _6488 *= fa_light_tint;\n    }\n    int _1359;\n    if (_823)\n    {\n        _1359 = 0;\n    }\n    else\n    {\n        _1359 = ((_809 > 1.5) && (_809 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6488, atten, 1.0, dist, _1359);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3333 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3336 = _3333.w > 0.5;\n    bool _3346;\n    if (_3336)\n    {\n        _3346 = abs(d - _3333.x) <= tol;\n    }\n    else\n    {\n        _3346 = _3336;\n    }\n    if (_3346)\n    {\n        best = min(best, mod(floor(_3333.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2148 = fa_shadow_depth(param, param_1);\n    float _2152;\n    if (conv.x < 0.5)\n    {\n        _2152 = _2148;\n    }\n    else\n    {\n        _2152 = (conv.y * conv.z) / (conv.z - (_2148 * (conv.z - conv.y)));\n    }\n    return _2152;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2198 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2204 = vec2(cos(_2198), sin(_2198));\n    vec2 dir = _2204;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2213;\n        if (k < 0.0)\n        {\n            _2213 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2213 = k;\n        }\n        float _2232 = clamp((_2213 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2251 = sqrt((float(i) + 0.5) * 0.0625) * _2232;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2251));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2265 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2265 < (zr - (_2251 * plane)))\n            {\n                sum += _2265;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2293 = sum / cnt;\n        float _2303;\n        if (k < 0.0)\n        {\n            _2303 = (-k) / max(_2293, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2303 = k;\n        }\n        radius = clamp(((max(zr - _2293, 0.0) * unit) * _2303) / texel_m, 1.5, 16.0);\n        dir = _2204;\n    }\n    float lit = 0.0;\n    int _2329 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2329; i_1++)\n    {\n        float _2348 = sqrt((float(i_1) + 0.5) / float(_2329)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2348));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2348 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2329);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2553 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2560;\n    if (!_2553)\n    {\n        _2560 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2560 = _2553;\n    }\n    if (_2560)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2573 = fa_light_texel(param);\n    float _2574 = _2573.x;\n    if (_2574 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2583 = int(_2574 + 0.5);\n    int param_1 = _2583;\n    vec4 _2587 = fa_light_texel(param_1);\n    int param_2 = _2583 + 1;\n    vec4 _2592 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2595 = _2587.y;\n    if (_2595 > 0.0)\n    {\n        float _2612 = 1.0 - smoothstep(0.75 * _2595, _2595, length(world - fa_shadows[27].xyz));\n        fade = _2612;\n        if (_2612 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2587.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2636 = (_2583 + 2) + (face * 6);\n    int param_4 = _2636;\n    int param_5 = _2636 + 1;\n    int param_6 = _2636 + 3;\n    vec4 _2650 = fa_light_texel(param_6);\n    int param_7 = _2636 + 4;\n    vec4 _2655 = fa_light_texel(param_7);\n    int param_8 = _2636 + 5;\n    vec4 _2660 = fa_light_texel(param_8);\n    float _2672 = _2660.x * max(dot(_2650, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2677 = clamp(dot(n, l), 0.0, 1.0);\n    float _2700 = clamp(dot(n, _2650.xyz), -1.0, 1.0);\n    float _2719 = min(sqrt(1.0 - (_2700 * _2700)) / max(abs(dot(n, world - lpos)) / max(dot(_2650, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2722 = _2592.y;\n    float _2724;\n    if (_2722 > 0.0)\n    {\n        _2724 = _2722;\n    }\n    else\n    {\n        _2724 = 1.5 * _2672;\n    }\n    vec4 _2744 = vec4(world + (n * (_2724 * sqrt(1.0 - (_2677 * _2677)))), 1.0);\n    float _2748 = dot(_2650, _2744);\n    float _2751 = _2660.y;\n    if (_2748 < _2751)\n    {\n        return 1.0;\n    }\n    vec2 _2766 = vec2(dot(fa_light_texel(param_4), _2744), dot(fa_light_texel(param_5), _2744)) / vec2(_2748);\n    float _2768 = _2766.x;\n    bool _2771 = _2768 < _2655.x;\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2768 > _2655.z;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2766.y < _2655.y;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2766.y > _2655.w;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    if (_2798)\n    {\n        return 1.0;\n    }\n    float _2804 = _2592.x;\n    float _2806;\n    if (_2804 > 0.0)\n    {\n        _2806 = _2804;\n    }\n    else\n    {\n        _2806 = 1.5 * _2672;\n    }\n    vec2 param_9 = _2766;\n    vec4 param_10 = _2655;\n    float param_11 = _2748 - (_2806 * (1.0 + (0.5 * _2719)));\n    float param_12 = _2672;\n    float param_13 = 1.0;\n    float param_14 = _2660.z * 0.25;\n    float param_15 = (_2672 * min(_2719, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2751, _2660.z);\n    int param_17 = int(_2587.z + 0.5);\n    float param_18 = _2587.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3366 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    bool _3378;\n    if (_3372)\n    {\n        _3378 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3378 = _3372;\n    }\n    if (_3378)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3390 = fa_light_texel(param);\n        float _3391 = _3390.z;\n        if (_3391 > 0.5)\n        {\n            traced = true;\n            float _3404 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3410 = ((0.00200000009499490261077880859375 * _3404) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3416 = vec4(world, 1.0);\n            float _3421 = dot(fa_mesh_fs_params[28], _3416);\n            if (_3421 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3438 = vec2(dot(fa_mesh_fs_params[26], _3416), dot(fa_mesh_fs_params[27], _3416)) / vec2(_3421);\n                float _3443 = (_3438.x * 0.5) + 0.5;\n                float _3447;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3447 = (_3438.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3447 = 0.5 - (_3438.y * 0.5);\n                }\n                bool _3463 = _3443 >= 0.0;\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3443 < 1.0;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3447 >= 0.0;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                bool _3481;\n                if (_3475)\n                {\n                    _3481 = _3447 < 1.0;\n                }\n                else\n                {\n                    _3481 = _3475;\n                }\n                if (_3481)\n                {\n                    ivec2 _3488 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3499 = clamp(ivec2(vec2(_3443, _3447) * fa_mesh_fs_params[24].zw), ivec2(0), _3488 - ivec2(1));\n                    float _3503;\n                    if (_3391 < 1.5)\n                    {\n                        _3503 = 1.0;\n                    }\n                    else\n                    {\n                        _3503 = (_3391 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3518 = texelFetch(fa_screen_tex_fa_shadow_smp, _3499, 0);\n                    bool _3521 = _3518.w > 0.5;\n                    bool _3531;\n                    if (_3521)\n                    {\n                        _3531 = abs(_3404 - _3518.x) <= _3410;\n                    }\n                    else\n                    {\n                        _3531 = _3521;\n                    }\n                    if (_3531)\n                    {\n                        best = mod(floor(_3518.z / _3503), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3499 + ivec2(-1);\n                        ivec2 param_2 = _3488;\n                        float param_3 = _3404;\n                        float param_4 = _3410;\n                        float param_5 = _3503;\n                        float param_6 = best;\n                        float _3557 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3557;\n                        ivec2 param_7 = _3499 + ivec2(0, -1);\n                        ivec2 param_8 = _3488;\n                        float param_9 = _3404;\n                        float param_10 = _3410;\n                        float param_11 = _3503;\n                        float param_12 = _3557;\n                        float _3572 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3572;\n                        ivec2 param_13 = _3499 + ivec2(1, -1);\n                        ivec2 param_14 = _3488;\n                        float param_15 = _3404;\n                        float param_16 = _3410;\n                        float param_17 = _3503;\n                        float param_18 = _3572;\n                        float _3587 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3587;\n                        ivec2 param_19 = _3499 + ivec2(-1, 0);\n                        ivec2 param_20 = _3488;\n                        float param_21 = _3404;\n                        float param_22 = _3410;\n                        float param_23 = _3503;\n                        float param_24 = _3587;\n                        float _3602 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3602;\n                        ivec2 param_25 = _3499 + ivec2(1, 0);\n                        ivec2 param_26 = _3488;\n                        float param_27 = _3404;\n                        float param_28 = _3410;\n                        float param_29 = _3503;\n                        float param_30 = _3602;\n                        float _3617 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3617;\n                        ivec2 param_31 = _3499 + ivec2(-1, 1);\n                        ivec2 param_32 = _3488;\n                        float param_33 = _3404;\n                        float param_34 = _3410;\n                        float param_35 = _3503;\n                        float param_36 = _3617;\n                        float _3632 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3632;\n                        ivec2 param_37 = _3499 + ivec2(0, 1);\n                        ivec2 param_38 = _3488;\n                        float param_39 = _3404;\n                        float param_40 = _3410;\n                        float param_41 = _3503;\n                        float param_42 = _3632;\n                        float _3647 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3647;\n                        ivec2 param_43 = _3499 + ivec2(1);\n                        ivec2 param_44 = _3488;\n                        float param_45 = _3404;\n                        float param_46 = _3410;\n                        float param_47 = _3503;\n                        float param_48 = _3647;\n                        float _3662 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3662;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3665 = !traced;\n    bool _3672;\n    if (!_3665)\n    {\n        _3672 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3672 = _3665;\n    }\n    if (_3672)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2091;\n    if (i == 0)\n    {\n        _2091 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2107;\n        if (i == 1)\n        {\n            _2107 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2115;\n            if (i == 2)\n            {\n                _2115 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2115 = fa_shadows[24].w;\n            }\n            _2107 = _2115;\n        }\n        _2091 = _2107;\n    }\n    return _2091;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2394 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2399 = clamp(dot(n, l), 0.0, 1.0);\n    float _2405 = sqrt(1.0 - (_2399 * _2399));\n    float _2413 = min(_2405 / max(_2399, 0.20000000298023223876953125), 4.0);\n    float _2418;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2418 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2418 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2443 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2418 * _2405)), 1.0);\n    float _2450 = _2443.x;\n    bool _2453 = _2450 < fa_shadows[ci * 1 + 16].x;\n    bool _2462;\n    if (!_2453)\n    {\n        _2462 = _2450 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2462 = _2453;\n    }\n    bool _2471;\n    if (!_2462)\n    {\n        _2471 = _2443.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2471 = _2462;\n    }\n    bool _2480;\n    if (!_2471)\n    {\n        _2480 = _2443.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2480 = _2471;\n    }\n    bool _2487;\n    if (!_2480)\n    {\n        _2487 = _2443.z > 1.0;\n    }\n    else\n    {\n        _2487 = _2480;\n    }\n    if (_2487)\n    {\n        return -1.0;\n    }\n    float _2495;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2495 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2495 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2443.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2443.z - ((_2495 * (1.0 + (0.5 * _2413))) / _2394);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2394;\n    float param_5 = _2394 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2413, 3.0)) * 0.5) / _2394;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2873 = int(fa_shadows[25].x + 0.5);\n    if (_2873 < 1)\n    {\n        return 1.0;\n    }\n    float _2888 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2873 - 1;\n    if (_2888 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2900 = _2873 > 1;\n    bool _2907;\n    if (_2900)\n    {\n        _2907 = _2888 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2907 = _2900;\n    }\n    if (_2907)\n    {\n        ci = 1;\n    }\n    bool _2911 = _2873 > 2;\n    bool _2918;\n    if (_2911)\n    {\n        _2918 = _2888 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2918 = _2911;\n    }\n    if (_2918)\n    {\n        ci = 2;\n    }\n    bool _2922 = _2873 > 3;\n    bool _2929;\n    if (_2922)\n    {\n        _2929 = _2888 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2929 = _2922;\n    }\n    if (_2929)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2940 = min(_2873, 4);\n    float _2981;\n    for (int c = ci; c < _2940; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2960 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2960;\n            break;\n        }\n        if (_2960 < 0.0)\n        {\n            continue;\n        }\n        s = _2960;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2981 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2981 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3000 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _2981, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2888 - (fa_shadow_split_at(param_7) - _3000)) / _3000, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3032;\n        if ((ci + 1) < _2873)\n        {\n            _3032 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3032 = 1.0;\n        }\n        s = mix(s, _3032, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3140 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3146;\n    if (_3140)\n    {\n        _3146 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3146 = _3140;\n    }\n    if (_3146)\n    {\n        float _3160 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3168 = vec4(fa_world_pos, 1.0);\n        float _3174 = dot(fa_mesh_fs_params[28], _3168);\n        if (_3174 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3193 = vec2(dot(fa_mesh_fs_params[26], _3168), dot(fa_mesh_fs_params[27], _3168)) / vec2(_3174);\n            float _3198 = (_3193.x * 0.5) + 0.5;\n            float _3202;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3202 = (_3193.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3202 = 0.5 - (_3193.y * 0.5);\n            }\n            bool _3218 = _3198 >= 0.0;\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3198 < 1.0;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3202 >= 0.0;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            bool _3236;\n            if (_3230)\n            {\n                _3236 = _3202 < 1.0;\n            }\n            else\n            {\n                _3236 = _3230;\n            }\n            if (_3236)\n            {\n                vec4 _3261 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3198, _3202) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3264 = _3261.w > 0.5;\n                bool _3280;\n                if (_3264)\n                {\n                    _3280 = abs(_3160 - _3261.x) <= (((0.00200000009499490261077880859375 * _3160) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3280 = _3264;\n                }\n                if (_3280)\n                {\n                    rt_hit = true;\n                    rt_vis = _3261.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3287 = !rt_hit;\n    bool _3294;\n    if (!_3287)\n    {\n        _3294 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3294 = _3287;\n    }\n    if (_3294)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3310;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3310 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3310 = rt_vis;\n        }\n        return _3310;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4040 = fa_mesh_fs_params[24].x < 0.5;\n    bool _4047;\n    if (!_4040)\n    {\n        _4047 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4047 = _4040;\n    }\n    if (_4047)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4060 = fa_light_texel(param);\n    float _4061 = _4060.y;\n    float len = _4061;\n    if (_4061 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4073 = length(world - fa_mesh_fs_params[0].xyz);\n    float _4082 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _4073);\n    if (_4082 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4088 = len;\n    float _4091 = min(_4088, 0.89999997615814208984375 * dist);\n    len = _4091;\n    float _4097 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4073);\n    float _4102 = _4097 + (0.5 * _4091);\n    vec3 _4108 = world + (gn * _4097);\n    float _4110 = fa_shadow_noise();\n    float occ = 0.0;\n    float _4172;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4126 = (float(k) + _4110) * 0.083333335816860198974609375;\n        vec3 _4134 = _4108 + (l * (_4126 * len));\n        vec4 _4140 = vec4(_4134, 1.0);\n        float _4145 = dot(fa_mesh_fs_params[28], _4140);\n        if (_4145 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _4163 = vec2(dot(fa_mesh_fs_params[26], _4140), dot(fa_mesh_fs_params[27], _4140)) / vec2(_4145);\n        float _4167 = _4163.x * 0.5;\n        float _4168 = _4167 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _4172 = (_4163.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _4172 = 0.5 - (_4163.y * 0.5);\n        }\n        bool _4188 = _4168 < 0.0;\n        bool _4195;\n        if (!_4188)\n        {\n            _4195 = _4168 >= 1.0;\n        }\n        else\n        {\n            _4195 = _4188;\n        }\n        bool _4202;\n        if (!_4195)\n        {\n            _4202 = _4172 < 0.0;\n        }\n        else\n        {\n            _4202 = _4195;\n        }\n        bool _4209;\n        if (!_4202)\n        {\n            _4209 = _4172 >= 1.0;\n        }\n        else\n        {\n            _4209 = _4202;\n        }\n        if (_4209)\n        {\n            break;\n        }\n        vec4 _4233 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4168, _4172) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_4233.w < 0.5)\n        {\n            continue;\n        }\n        float _4251 = (dot(fa_mesh_fs_params[29].xyz, _4134) + fa_mesh_fs_params[29].w) - _4233.x;\n        if ((_4251 > _4097) && (_4251 < _4102))\n        {\n            occ = max(occ, (1.0 - (_4126 * _4126)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_4168, 0.5 - _4167), min(_4172, 1.0 - _4172))));\n        }\n    }\n    return 1.0 - (occ * _4082);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _4383 = fa_baked_keep(param);\n    if (_4383 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _4409 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6514 = _4409.color;\n    float _6515 = _4409.attenuation;\n    float _6516 = _4409.shadow;\n    bool _4412 = _4409.type == 0;\n    if (_4412 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _4409.direction;\n        float _4423 = fa_shadow_factor(param_5, param_6);\n        _6516 = _4423;\n        _6514 *= _4423;\n    }\n    else\n    {\n        bool _4434 = _4409.type != 0;\n        bool _4440;\n        if (_4434)\n        {\n            _4440 = _6515 > 0.0;\n        }\n        else\n        {\n            _4440 = _4434;\n        }\n        if (_4440)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _4409.direction;\n            float _4459 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6516 = _4459;\n            _6514 *= _4459;\n        }\n    }\n    bool _4469 = fa_mesh_fs_params[24].x > 0.5;\n    bool _4475;\n    if (_4469)\n    {\n        _4475 = _6515 > 0.0;\n    }\n    else\n    {\n        _4475 = _4469;\n    }\n    if (_4475)\n    {\n        float _4482;\n        if (_4412)\n        {\n            _4482 = 1000000000.0;\n        }\n        else\n        {\n            _4482 = _4409._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _4409.direction;\n        float param_18 = _4482;\n        float _4500 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6516 *= _4500;\n        _6514 *= _4500;\n    }\n    float _4513 = _6515;\n    float _4514 = _4513 * _4383;\n    _6515 = _4514;\n    vec3 _4518 = _6514;\n    vec3 _4519 = _4518 * _4383;\n    _6514 = _4519;\n    return LightSample(_4409.direction, _4519, _4514, _6516, _4409._distance, _4409.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3060 = int(fa_shadows[25].x + 0.5);\n    float _3070 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3075 = _3060 > 0;\n    bool _3084;\n    if (_3075)\n    {\n        int param = _3060 - 1;\n        _3084 = _3070 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3084 = _3075;\n    }\n    if (_3084)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3090 = _3060 > 1;\n        bool _3097;\n        if (_3090)\n        {\n            _3097 = _3070 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3097 = _3090;\n        }\n        if (_3097)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3103 = _3060 > 2;\n        bool _3110;\n        if (_3103)\n        {\n            _3110 = _3070 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3110 = _3103;\n        }\n        if (_3110)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3116 = _3060 > 3;\n        bool _3123;\n        if (_3116)\n        {\n            _3123 = _3070 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3123 = _3116;\n        }\n        if (_3123)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _4599 = ivec2(frag) & ivec2(3);\n    int _4602 = _4599.x;\n    int _4605 = _4599.y;\n    int _4606 = _4605 & 1;\n    int _4619 = _4605 >> 1;\n    return (float((4 * ((2 * ((_4602 & 1) ^ _4606)) + _4606)) + ((2 * ((_4602 >> 1) ^ _4619)) + _4619)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _4642 = fa_mesh_fs_params[54].z > 0.5;\n    if (_4642)\n    {\n        vec3 param = c;\n        vec3 _4647 = fa_linear_to_srgb(param);\n        c = _4647;\n    }\n    float _4652 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _4657;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _4657 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4657 = 0.5;\n    }\n    c = floor((c * _4652) + vec3(_4657)) / vec3(_4652);\n    if (_4642)\n    {\n        vec3 param_2 = c;\n        vec3 _4683 = fa_srgb_to_linear(param_2);\n        c = _4683;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6270 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6270 = -_6270;\n    }\n    vec2 param = fa_uv;\n    vec2 _5809 = fa_retro_uv(param);\n    vec3 _5819 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n    Surface _5827 = fa_standard_surface(param_2);\n    vec3 _6309 = _5827.albedo;\n    float _6310 = _5827.alpha;\n    vec3 _6311 = _5827.normal;\n    float _6312 = _5827.metallic;\n    float _6313 = _5827.roughness;\n    float _6314 = _5827.occlusion;\n    vec3 _6315 = _5827.emission;\n    float _6316 = _5827.clearcoat;\n    float _6317 = _5827.clearcoat_roughness;\n    vec3 _6318 = _5827.sheen_color;\n    float _6319 = _5827.sheen_roughness;\n    float _6320 = _5827.anisotropy;\n    float _6321 = _5827.anisotropy_rotation;\n    float _6322 = _5827.specular;\n    float _6323 = _5827.ior;\n    vec3 _6324 = _5827.specular_color;\n    float _6325 = _5827.transmission;\n    float _6326 = _5827.thickness;\n    vec3 _6327 = _5827.attenuation_color;\n    float _6328 = _5827.attenuation_distance;\n    float _6329 = _5827.hair;\n    float _6330 = _5827.hair_shift;\n    float _6331 = _5827.hair_secondary_shift;\n    vec3 _6332 = _5827.hair_secondary_color;\n    float _6333 = _5827.hair_wrap;\n    vec2 _6334 = _5827.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n    Surface param_4 = _5827;\n    surface(param_3, param_4);\n    _6309 = param_4.albedo;\n    _6310 = param_4.alpha;\n    _6311 = param_4.normal;\n    _6312 = param_4.metallic;\n    _6313 = param_4.roughness;\n    _6314 = param_4.occlusion;\n    _6315 = param_4.emission;\n    _6316 = param_4.clearcoat;\n    _6317 = param_4.clearcoat_roughness;\n    _6318 = param_4.sheen_color;\n    _6319 = param_4.sheen_roughness;\n    _6320 = param_4.anisotropy;\n    _6321 = param_4.anisotropy_rotation;\n    _6322 = param_4.specular;\n    _6323 = param_4.ior;\n    _6324 = param_4.specular_color;\n    _6325 = param_4.transmission;\n    _6326 = param_4.thickness;\n    _6327 = param_4.attenuation_color;\n    _6328 = param_4.attenuation_distance;\n    _6329 = param_4.hair;\n    _6330 = param_4.hair_shift;\n    _6331 = param_4.hair_secondary_shift;\n    _6332 = param_4.hair_secondary_color;\n    _6333 = param_4.hair_wrap;\n    _6334 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6270;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6309 = param_7;\n    _6311 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6309;\n    }\n    else\n    {\n        vec3 _5866 = _6311;\n        vec3 _5867 = normalize(_5866);\n        _6311 = _5867;\n        vec3 param_9 = _5867;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n        Surface param_11 = Surface(_6309, _6310, _6311, _6312, _6313, _6314, _6315, _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334);\n        vec3 param_12 = fa_indirect_diffuse(param_9);\n        vec3 lit = ambient(param_10, param_11, param_12);\n        int _5886 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5886; ln++)\n        {\n            int param_13 = ln;\n            int _5899 = fa_cl_light(param_13);\n            int param_14 = _5899;\n            if (fa_baked_keep(param_14) <= 0.0)\n            {\n                continue;\n            }\n            int param_15 = _5899;\n            vec3 param_16 = fa_world_pos;\n            vec3 param_17 = _6270;\n            LightSample _5915 = fa_light_shadowed(param_15, param_16, param_17);\n            SurfaceInput param_18 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n            Surface param_19 = Surface(_6309, _6310, _6311, _6312, _6313, _6314, _6315, _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334);\n            LightSample param_20 = _5915;\n            lit += light(param_18, param_19, param_20);\n        }\n        result = lit;\n    }\n    vec3 _5930 = result;\n    vec3 _5931 = _5930 + _6315;\n    result = _5931;\n    vec3 param_21 = _5931;\n    vec3 param_22 = fa_world_pos;\n    result = fa_shadow_debug(param_21, param_22);\n    bool _5940 = fa_mesh_fs_params[7].w > 0.0;\n    bool _5947;\n    if (!_5940)\n    {\n        _5947 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _5947 = _5940;\n    }\n    if (_5947)\n    {\n        vec3 _5956 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _5962 = dot(_5956, fa_mesh_fs_params[9].xyz);\n        bool _5966 = fa_mesh_fs_params[9].w > 0.5;\n        float _5967;\n        if (_5966)\n        {\n            _5967 = _5962;\n        }\n        else\n        {\n            _5967 = length(_5956);\n        }\n        float _5979 = _5967 - fa_mesh_fs_params[8].x;\n        if (_5979 > 0.0)\n        {\n            float _5988 = fa_mesh_fs_params[7].w * _5979;\n            float tau = _5988 * _5988;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6004;\n                if (_5966)\n                {\n                    _6004 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _5962);\n                }\n                else\n                {\n                    _6004 = fa_mesh_fs_params[0].y;\n                }\n                float _6025 = mix(_6004, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _5967, 0.0, 1.0));\n                float _6029 = fa_world_pos.y - _6025;\n                float _6034 = _6025 - fa_mesh_fs_params[8].z;\n                float _6039 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6042 = _6034 <= 0.0;\n                bool _6043 = !_6042;\n                bool _6049;\n                if (_6043)\n                {\n                    _6049 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6049 = _6042;\n                }\n                float _6050;\n                if (_6049)\n                {\n                    _6050 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6050 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6034, 80.0));\n                }\n                bool _6077;\n                if (_6043)\n                {\n                    _6077 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6077 = _6042;\n                }\n                float _6078;\n                if (_6077)\n                {\n                    _6078 = fa_mesh_fs_params[8].y * _6034;\n                }\n                else\n                {\n                    _6078 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6034, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6103 = _6039 <= 0.0;\n                bool _6110;\n                if (!_6103)\n                {\n                    _6110 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6110 = _6103;\n                }\n                float _6111;\n                if (_6110)\n                {\n                    _6111 = fa_mesh_fs_params[8].y * _6039;\n                }\n                else\n                {\n                    _6111 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6039, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6138;\n                if (abs(_6029) < 0.001000000047497451305389404296875)\n                {\n                    _6138 = _6050;\n                }\n                else\n                {\n                    _6138 = (_6111 - _6078) / _6029;\n                }\n                tau += (_5979 * max(_6138, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_5967 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_23 = result;\n        vec3 _6208 = fa_retro_depth(param_23);\n        result = _6208;\n    }\n    fa_frag_color = vec4(result, _6310);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_73",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_281",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_449",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_2101",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _255 = int(fa_skin[0].x);\n    if (_255 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _290 = _255 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _290;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _290 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _290 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _164 = (dot(model[0].xyz, _160) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _164, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _164), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _67 = fa_mesh_vs_params[11].x > 0.0;\n    bool _75;\n    if (_67)\n    {\n        _75 = p.w > 0.0;\n    }\n    else\n    {\n        _75 = _67;\n    }\n    if (_75)\n    {\n        vec2 _89 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _90 = p;\n        float _93 = p.w;\n        float _104 = p.w;\n        vec2 _105 = (floor(((_90.xy / vec2(_93)) * _89) + vec2(0.5)) / _89) * _104;\n        p.x = _105.x;\n        p.y = _105.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _117;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _117 = uv * p.w;\n    }\n    else\n    {\n        _117 = uv;\n    }\n    return _117;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _384 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _507 = _384.world_pos;\n    fa_world_pos = _507;\n    fa_world_normal = _384.world_normal;\n    fa_world_tangent = _384.world_tangent;\n    fa_vertex_color = _384.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_507, 1.0);\n    vec4 _413 = fa_retro_snap(param_6);\n    vec2 param_7 = _384.uv;\n    vec4 param_8 = _413;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _413;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _4583;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _4583 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4583 = uv;\n    }\n    return _4583;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1377 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1384;\n    if (!_1377)\n    {\n        _1384 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1384 = _1377;\n    }\n    bool _1392;\n    if (!_1384)\n    {\n        _1392 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1392 = _1384;\n    }\n    bool _1399;\n    if (!_1392)\n    {\n        _1399 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1399 = _1392;\n    }\n    bool _1406;\n    if (!_1399)\n    {\n        _1406 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1406 = _1399;\n    }\n    if (_1406)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1416 = vec4(world_pos, 1.0);\n    float _1422 = dot(fa_mesh_fs_params[16], _1416);\n    if (!(_1422 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1444 = vec2(dot(fa_mesh_fs_params[14], _1416), dot(fa_mesh_fs_params[15], _1416)) / vec2(_1422);\n    int _1448 = int(fa_mesh_fs_params[18].x);\n    int _1452 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1452) + clamp(int(floor(((_1444.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1452 - 1)) * _1448)) + clamp(int(floor(((_1444.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1448 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1528 = fa_cluster_texel(param);\n    return ivec2(int(_1528.x), int(_1528.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _4328 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _4331 = fwidth(_4328);\n    bool _4334 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4341;\n    if (!_4334)\n    {\n        _4341 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _4341 = _4334;\n    }\n    if (_4341)\n    {\n        fa_rt_slope = min(1.5 * _4331, 0.100000001490116119384765625 * _4328);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _4357 = fa_cluster_lookup(param);\n    fa_cl_slot = _4357.x;\n    fa_cl_local = _4357.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _4567 = fa_linear_to_srgb(param);\n        c = _4567;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _4575 = fa_srgb_to_linear(param_1);\n            c = _4575;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _332;\n    if (i.front_facing)\n    {\n        _332 = i.world_normal;\n    }\n    else\n    {\n        _332 = -i.world_normal;\n    }\n    vec3 _356 = normalize(i.world_tangent.xyz - (_332 * dot(_332, i.world_tangent.xyz)));\n    vec3 _383 = normalize(((_356 * m.x) + ((cross(_332, _356) * i.world_tangent.w) * m.y)) + (_332 * m.z));\n    vec3 _386;\n    if (i.front_facing)\n    {\n        _386 = _383;\n    }\n    else\n    {\n        _386 = -_383;\n    }\n    return _386;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _4715 = fa_tex_fix(param_2, param_3);\n    vec4 _6738 = base_t;\n    _6738.x = _4715.x;\n    _6738.y = _4715.y;\n    _6738.z = _4715.z;\n    base_t = _6738;\n    vec4 _4729 = (_6738 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6534 = i.world_normal;\n    vec2 _6557 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _4765 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_4765 * 2.0) - vec3(1.0);\n        bool _4772 = fa_mesh_fs_params[57].w > 0.5;\n        bool _4779;\n        if (_4772)\n        {\n            _4779 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _4779 = _4772;\n        }\n        if (_4779)\n        {\n            _6557 = m.xy;\n        }\n        else\n        {\n            vec3 _4788 = m;\n            vec2 _4790 = _4788.xy * fa_mesh_fs_params[6].x;\n            vec3 _6746 = _4788;\n            _6746.x = _4790.x;\n            _6746.y = _4790.y;\n            m = _6746;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _6746;\n            _6534 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _4820 = fa_tex_fix(param_12, param_13);\n    vec4 _6749 = mrt;\n    _6749.x = _4820.x;\n    _6749.y = _4820.y;\n    _6749.z = _4820.z;\n    mrt = _6749;\n    vec4 _4850 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _4850.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _4861 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _4893 = fa_tex_fix(param_20, param_21);\n    float _6539 = fa_mesh_fs_params[20].x;\n    float _6540 = fa_mesh_fs_params[20].y;\n    float _6543 = fa_mesh_fs_params[20].z;\n    float _6542 = fa_mesh_fs_params[21].w;\n    float _6545 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6539 *= _4861.y;\n            _6540 *= _4861.z;\n            _6542 *= _4850.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6543 *= mrt.x;\n            _6545 *= mrt.w;\n        }\n    }\n    return Surface(_4729.xyz, _4729.w, _6534, clamp(fa_mesh_fs_params[5].x * _4820.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _4820.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_4861.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _4893), _6539, _6540, fa_mesh_fs_params[21].xyz, _6542, _6543, fa_mesh_fs_params[20].w, _6545, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _6557);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1608 = rect.zw - rect.xy;\n    vec2 _1612 = _1608 * atlas;\n    vec2 _1616 = ddx * _1612;\n    vec2 _1620 = ddy * _1612;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1608), clamp(0.5 * log2(max(max(dot(_1616, _1616), dot(_1620, _1620)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1653 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1660;\n    if (!_1653)\n    {\n        _1660 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1660 = _1653;\n    }\n    if (_1660)\n    {\n        return;\n    }\n    vec3 _1666 = dFdx(world_pos);\n    vec3 _1669 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1673 = fa_cluster_texel(param);\n    int _1677 = int(_1673.w);\n    if (_1677 < 1)\n    {\n        return;\n    }\n    int _1687 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1687;\n    vec4 _1691 = fa_light_texel(param_1);\n    vec2 _1694 = _1691.yz;\n    int _1698 = int(_1691.w);\n    int param_2 = _1687 + 1;\n    vec4 _1703 = fa_light_texel(param_2);\n    float _1704 = _1703.x;\n    int _1710 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1714 = int(_1673.z);\n    vec3 _1979;\n    for (int k = 0; k < _1677; k++)\n    {\n        int _1727 = _1714 + k;\n        int param_3 = _1698 + (_1727 >> 2);\n        int _1744 = (_1687 + 2) + (int(fa_light_texel(param_3)[_1727 & 3]) * 7);\n        int param_4 = _1744 + 6;\n        vec4 _1749 = fa_light_texel(param_4);\n        if (((int(_1749.w + 0.5) >> _1710) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1744;\n        vec4 _1764 = fa_light_texel(param_5);\n        int param_6 = _1744 + 1;\n        vec4 _1769 = fa_light_texel(param_6);\n        int param_7 = _1744 + 2;\n        vec4 _1774 = fa_light_texel(param_7);\n        vec3 _1777 = _1764.xyz;\n        float _1782 = dot(_1777, world_pos) + _1764.w;\n        vec3 _1784 = _1769.xyz;\n        float _1789 = dot(_1784, world_pos) + _1769.w;\n        vec3 _1791 = _1774.xyz;\n        float _1796 = dot(_1791, world_pos) + _1774.w;\n        bool _1801 = abs(_1782) > 0.5;\n        bool _1809;\n        if (!_1801)\n        {\n            _1809 = abs(_1789) > 0.5;\n        }\n        else\n        {\n            _1809 = _1801;\n        }\n        bool _1817;\n        if (!_1809)\n        {\n            _1817 = abs(_1796) > 0.5;\n        }\n        else\n        {\n            _1817 = _1809;\n        }\n        if (_1817)\n        {\n            continue;\n        }\n        float _1832 = clamp(dot(geo_normal, normalize(_1791)) * _1749.z, 0.0, 1.0);\n        if (_1832 <= 0.0)\n        {\n            continue;\n        }\n        float _1852 = (clamp((0.5 - abs(_1796)) * 10.0, 0.0, 1.0) * _1832) * _1749.x;\n        vec2 _1860 = vec2(_1782 + 0.5, 0.5 - _1789);\n        vec2 _1870 = vec2(dot(_1777, _1666), dot(_1784, _1666));\n        vec2 _1880 = vec2(dot(_1777, _1669), dot(_1784, _1669));\n        int param_8 = _1744 + 5;\n        vec4 _1885 = fa_light_texel(param_8);\n        int param_9 = _1744 + 3;\n        vec4 _1890 = fa_light_texel(param_9);\n        int param_10 = _1744 + 4;\n        vec4 _1895 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1885.xyz;\n        bool _1905 = _1890.z > _1890.x;\n        if (_1905)\n        {\n            vec4 param_11 = _1890;\n            vec2 param_12 = _1860;\n            vec2 param_13 = _1694;\n            vec2 param_14 = _1870;\n            vec2 param_15 = _1880;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1704 > 0.5) && (_1704 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1931 = fa_dc_to_linear(param_16);\n                vec4 _6634 = tx;\n                _6634.x = _1931.x;\n                _6634.y = _1931.y;\n                _6634.z = _1931.z;\n                tx = _6634;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1852 * tex_a) * _1885.w, 0.0, 1.0)));\n        if (_1895.z > _1895.x)\n        {\n            vec4 param_17 = _1895;\n            vec2 param_18 = _1860;\n            vec2 param_19 = _1694;\n            vec2 param_20 = _1870;\n            vec2 param_21 = _1880;\n            vec4 _1975 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1704 > 1.5)\n            {\n                vec3 param_22 = _1975.xyz;\n                vec3 _1985 = fa_dc_to_srgb(param_22);\n                _1979 = _1985;\n            }\n            else\n            {\n                _1979 = _1975.xyz;\n            }\n            vec3 _1994 = (_1979 * 2.0) - vec3(1.0);\n            vec2 _1999 = _1994.xy * _1749.y;\n            vec3 _2021 = (normalize(_1777) * _1999.x) + (normalize(_1784) * _1999.y);\n            vec3 _2024 = normalize(normal);\n            normal = normalize(mix(_2024, normalize((_2024 * max(_1994.z, 0.0500000007450580596923828125)) + (_2021 - (_2024 * dot(_2024, _2021)))), vec3(clamp(_1852 * (_1905 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3791 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3791;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _3900 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _3906 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_3900 > 0.0005000000237487256526947021484375)\n    {\n        if (_3906)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3900;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _3900;\n        }\n    }\n    bool _3958 = fa_mesh_fs_params[42].w > 0.0;\n    if (_3958)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _3989 = fa_mesh_fs_params[47].w > 0.0;\n    if (_3989)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_3906 || _3958) || _3989)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3811 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3814 = _3811.x;\n    float _3816 = _3811.z;\n    vec2 e = vec2(_3814, _3816);\n    if (_3811.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3816)) * ((_3814 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3814)) * ((_3816 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _5023 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _5028 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _5033 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _5038 = fa_light_texel(param_3);\n    bool _5041 = _5038.z < 0.5;\n    bool _5049;\n    if (!_5041)\n    {\n        _5049 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _5049 = _5041;\n    }\n    if (_5049)\n    {\n        return vec3(0.0);\n    }\n    float _5056 = max(_5023.w, 9.9999997473787516355514526367188e-05);\n    vec3 _5059 = _5028.xyz;\n    vec3 _5063 = _5023.xyz;\n    vec3 _5067 = (fa_world_pos - _5063) / vec3(_5056);\n    vec3 _5076 = min(_5067 + vec3(0.5), (_5059 - vec3(0.5)) - _5067);\n    float _5085 = min(_5076.x, min(_5076.y, _5076.z));\n    if (!(_5085 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _5100 = _5059 - vec3(1.0);\n    vec3 _5101 = clamp(_5067, vec3(0.0), _5100);\n    vec3 _5109 = min(floor(_5101), max(_5059 - vec3(2.0), vec3(0.0)));\n    vec3 _5113 = _5101 - _5109;\n    vec3 _5125 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _5056));\n    int _5130 = int(_5033.y + 0.5);\n    float _5135 = 0.3257350027561187744140625 * n.y;\n    float _5139 = 0.3257350027561187744140625 * n.z;\n    float _5143 = 0.3257350027561187744140625 * n.x;\n    float _5150 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _5157 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _5166 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _5173 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _5186 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _5193 = 8 + int(_5038.w);\n    float _5220;\n    float _5233;\n    float _5247;\n    for (int k = 0; k < _5193; k++)\n    {\n        float _5206 = float(k & 1);\n        float _5210 = float((k >> 1) & 1);\n        float _5214 = float((k >> 2) & 1);\n        if (_5206 > 0.5)\n        {\n            _5220 = _5113.x;\n        }\n        else\n        {\n            _5220 = 1.0 - _5113.x;\n        }\n        if (_5210 > 0.5)\n        {\n            _5233 = _5113.y;\n        }\n        else\n        {\n            _5233 = 1.0 - _5113.y;\n        }\n        if (_5214 > 0.5)\n        {\n            _5247 = _5113.z;\n        }\n        else\n        {\n            _5247 = 1.0 - _5113.z;\n        }\n        float _5257 = (_5220 * _5233) * _5247;\n        if (!(_5257 > 0.0))\n        {\n            continue;\n        }\n        vec3 _5270 = min(_5109 + vec3(_5206, _5210, _5214), _5100);\n        int _5290 = int(((_5033.x + _5270.x) + (_5028.x * (_5270.y + (_5028.y * _5270.z)))) + 0.5);\n        vec2 _5305 = vec2(float(_5290 % _5130) * 10.0, 1024.0 + (float(_5290 / _5130) * 11.0));\n        vec2 param_4 = _5305 + vec2(9.5, 10.5);\n        vec4 _5313 = fa_gi_fetch(param_4);\n        bool _5316 = _5313.y < 0.5;\n        bool _5325;\n        if (!_5316)\n        {\n            _5325 = _5313.x > _5038.y;\n        }\n        else\n        {\n            _5325 = _5316;\n        }\n        if (_5325)\n        {\n            continue;\n        }\n        vec3 _5337 = _5125 - (_5063 + (_5270 * _5056));\n        float _5340 = length(_5337);\n        vec3 _5346 = _5337 / vec3(max(_5340, 9.9999997473787516355514526367188e-05));\n        float _5356 = max(9.9999997473787516355514526367188e-05, (dot(-_5346, n) + 1.0) * 0.5);\n        float w = _5257 * (_5356 * _5356);\n        vec3 param_5 = _5346;\n        vec2 param_6 = (_5305 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _5376 = fa_gi_fetch(param_6);\n        float _5383 = _5340 / max(_5033.z, 9.9999997473787516355514526367188e-05);\n        float _5386 = _5376.x;\n        if (_5383 > _5386)\n        {\n            float _5399 = max(_5376.y - (_5386 * _5386), 0.0);\n            float _5404 = _5383 - _5386;\n            float _5413 = _5399 / max(_5399 + (_5404 * _5404), 9.9999999600419720025001879548654e-13);\n            w *= ((_5413 * _5413) * _5413);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _5305 + vec2(0.5, 10.5);\n        vec2 param_8 = _5305 + vec2(1.5, 10.5);\n        vec2 param_9 = _5305 + vec2(2.5, 10.5);\n        vec2 param_10 = _5305 + vec2(3.5, 10.5);\n        vec2 param_11 = _5305 + vec2(4.5, 10.5);\n        vec2 param_12 = _5305 + vec2(5.5, 10.5);\n        vec2 param_13 = _5305 + vec2(6.5, 10.5);\n        vec2 param_14 = _5305 + vec2(7.5, 10.5);\n        vec2 param_15 = _5305 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _5135)) + (fa_gi_fetch(param_9).xyz * _5139)) + (fa_gi_fetch(param_10).xyz * _5143)) + (fa_gi_fetch(param_11).xyz * _5150)) + (fa_gi_fetch(param_12).xyz * _5157)) + (fa_gi_fetch(param_13).xyz * _5166)) + (fa_gi_fetch(param_14).xyz * _5173)) + (fa_gi_fetch(param_15).xyz * _5186)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_5085 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _5541;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _5541 = _5038.x;\n    }\n    else\n    {\n        _5541 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_5033.w * _5541);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _5565 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _5570 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _5575 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _5575) && (k < 8); k++)\n    {\n        int param = _5570 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _5565;\n        vec3 _5600 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5605 = param_3 * left;\n        acc += (_5600 * _5605);\n        left -= _5605;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _5634 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5634;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _5676 = vec4(fa_world_pos, 1.0);\n        vec2 _5695 = vec2(dot(fa_mesh_fs_params[26], _5676), dot(fa_mesh_fs_params[27], _5676)) / vec2(max(dot(fa_mesh_fs_params[28], _5676), 9.9999997473787516355514526367188e-05));\n        float _5704;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5704 = (_5695.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5704 = 0.5 - (_5695.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_5695.x * 0.5) + 0.5, _5704) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    return vec3(0.0, ambientColor.y, 0.0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4298;\n    if (fa_lm.z > 0.5)\n    {\n        _4298 = 0.0;\n    }\n    else\n    {\n        _4298 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _4309 = _4298 < 1.0;\n    bool _4315;\n    if (_4309)\n    {\n        int param = li;\n        _4315 = fa_light_baked(param);\n    }\n    else\n    {\n        _4315 = _4309;\n    }\n    return _4315 ? _4298 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _627 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _640 = (c - (ru * hx)) - p;\n        vec3 _646 = ru * (2.0 * hx);\n        float _652 = max(dot(_646, _646), 9.9999999392252902907785028219223e-09);\n        float _656 = dot(_640, _646);\n        float t = clamp((-_656) / _652, 0.0, 1.0);\n        if (_627)\n        {\n            float _671 = dot(r, _646);\n            float _677 = _652 - (_671 * _671);\n            if (abs(_677) > (9.9999997473787516355514526367188e-06 * _652))\n            {\n                t = clamp(((dot(r, _640) * _671) - _656) / _677, 0.0, 1.0);\n            }\n        }\n        return (p + _640) + (_646 * t);\n    }\n    vec3 q = p;\n    float _709 = dot(r, axis);\n    bool _717;\n    if (_627)\n    {\n        _717 = abs(_709) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _717 = _627;\n    }\n    if (_717)\n    {\n        float _727 = dot(c - p, axis) / _709;\n        if (_727 > 0.0)\n        {\n            q = p + (r * _727);\n        }\n    }\n    vec3 _740 = q - c;\n    vec2 xy = vec2(dot(_740, ru), dot(_740, uu));\n    if (shape > 0.5)\n    {\n        float _755 = length(xy);\n        if (_755 > hx)\n        {\n            xy *= (hx / _755);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _547 = dot(d, right);\n    float _551 = dot(d, up);\n    float _562;\n    if (((_547 * _547) + (_551 * _551)) > 1.0000000133514319600180897396058e-10)\n    {\n        _562 = atan(_551, _547) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _562 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_562 - floor(_562)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _398 = abs(d);\n    float _400 = _398.x;\n    float _402 = _398.y;\n    bool _403 = _400 >= _402;\n    bool _411;\n    if (_403)\n    {\n        _411 = _400 >= _398.z;\n    }\n    else\n    {\n        _411 = _403;\n    }\n    int _412;\n    if (_411)\n    {\n        _412 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _426;\n        if (_402 >= _398.z)\n        {\n            _426 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _426 = (d.z > 0.0) ? 4 : 5;\n        }\n        _412 = _426;\n    }\n    return _412;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _793 = fa_light_base(param);\n    bool _797 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _793;\n    vec4 _801 = fa_light_texel(param_1);\n    int param_2 = _793 + 1;\n    vec4 _806 = fa_light_texel(param_2);\n    float _809 = _806.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _821 = _797 && (_809 > 2.5);\n    fa_light_is_area = _821;\n    bool _823 = _809 < 0.5;\n    vec3 l;\n    if (_823)\n    {\n        l = normalize(_801.xyz);\n        if (_797)\n        {\n            int param_3 = _793 + 6;\n            vec4 _837 = fa_light_texel(param_3);\n            if (_837.z > 0.5)\n            {\n                int param_4 = _793 + 4;\n                vec4 _847 = fa_light_texel(param_4);\n                int param_5 = _793 + 5;\n                vec4 _852 = fa_light_texel(param_5);\n                vec2 param_6 = _837.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _847.xyz) * _847.w, (-dot(world_pos, _852.xyz)) * _852.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _882 = _801.xyz;\n        vec3 _884 = _882 - world_pos;\n        vec3 to_light = _884;\n        float _887 = length(_884);\n        float reach = _887;\n        bool front = true;\n        if (_821)\n        {\n            int param_8 = _793 + 7;\n            reach = max(_887 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _793 + 4;\n            vec4 _911 = fa_light_texel(param_9);\n            int param_10 = _793 + 5;\n            vec4 _916 = fa_light_texel(param_10);\n            int param_11 = _793 + 6;\n            vec4 _921 = fa_light_texel(param_11);\n            float _922 = _921.w;\n            int param_12 = _793 + 2;\n            vec3 _929 = normalize(fa_light_texel(param_12).xyz);\n            bool _931 = _922 > 1.5;\n            bool _939;\n            if (!_931)\n            {\n                _939 = dot(_929, to_light) < 0.0;\n            }\n            else\n            {\n                _939 = _931;\n            }\n            front = _939;\n            vec3 r = vec3(0.0);\n            vec3 _948 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _952 = dot(n, n) > 0.5;\n            bool _960;\n            if (_952)\n            {\n                _960 = dot(_948, _948) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _960 = _952;\n            }\n            if (_960)\n            {\n                r = reflect(-normalize(_948), normalize(n));\n            }\n            vec3 param_13 = _882;\n            vec3 param_14 = _929;\n            vec3 param_15 = _911.xyz;\n            vec3 param_16 = _916.xyz;\n            float param_17 = _911.w;\n            float param_18 = _916.w;\n            float param_19 = _922;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _996 = length(to_light);\n        dist = _996;\n        l = to_light / vec3(max(_996, 9.9999997473787516355514526367188e-05));\n        float _1010 = reach / max(_801.w, 0.001000000047497451305389404296875);\n        float _1016 = clamp(1.0 - (_1010 * _1010), 0.0, 1.0);\n        float _1018;\n        if (front)\n        {\n            _1018 = _1016 * _1016;\n        }\n        else\n        {\n            _1018 = 0.0;\n        }\n        atten = _1018;\n        bool _1029 = _809 < 2.5;\n        if ((_809 > 1.5) && _1029)\n        {\n            int param_22 = _793 + 2;\n            vec4 _1037 = fa_light_texel(param_22);\n            float _1047 = _1037.w;\n            int param_23 = _793 + 3;\n            vec4 _1052 = fa_light_texel(param_23);\n            float _1053 = _1052.x;\n            float cos_inner = _1053;\n            if (_1053 > 1.5)\n            {\n                cos_inner = mix(_1047, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1047, cos_inner, dot(-l, normalize(_1037.xyz)));\n        }\n        if (_797 && (_809 < 1.5))\n        {\n            int param_24 = _793 + 6;\n            vec4 _1077 = fa_light_texel(param_24);\n            if (_1077.z > 0.5)\n            {\n                vec3 _1085 = -to_light;\n                int param_25 = _793 + 4;\n                int param_26 = _793 + 5;\n                vec3 _1099 = fa_light_texel(param_25).xyz;\n                vec3 _1103 = fa_light_texel(param_26).xyz;\n                vec3 _1112 = vec3(dot(_1085, _1099), dot(_1085, _1103), dot(_1085, cross(_1099, _1103)));\n                vec3 param_27 = _1112;\n                int _1116 = fa_cube_face(param_27);\n                int param_28 = _1116;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1143 = vec2(dot(_1112, cross(param_29, param_30)), dot(_1112, param_30)) / vec2(max(dot(_1112, param_29), 9.9999997473787516355514526367188e-05));\n                int _1147 = _1116 / 3;\n                vec2 param_31 = _1077.xy + (vec2(float(_1116 - (_1147 * 3)), float(_1147)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1143.x), 0.5 - (0.5 * _1143.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _793 + 7;\n            vec4 _1177 = fa_light_texel(param_33);\n            if (_1177.z > 0.5)\n            {\n                int param_34 = _793 + 2;\n                int param_35 = _793 + 4;\n                int param_36 = _793 + 5;\n                vec2 param_37 = _1177.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_797 && _1029)\n            {\n                int param_42 = _793 + 6;\n                vec4 _1224 = fa_light_texel(param_42);\n                int param_43 = _793 + 7;\n                vec4 _1229 = fa_light_texel(param_43);\n                bool _1232 = _1224.z > 0.5;\n                bool _1239;\n                if (!_1232)\n                {\n                    _1239 = _1229.z > 0.5;\n                }\n                else\n                {\n                    _1239 = _1232;\n                }\n                if (_1239)\n                {\n                    int param_44 = _793 + 2;\n                    vec4 _1246 = fa_light_texel(param_44);\n                    vec3 _1250 = normalize(_1246.xyz);\n                    int param_45 = _793 + 4;\n                    vec4 _1255 = fa_light_texel(param_45);\n                    int param_46 = _793 + 5;\n                    vec4 _1260 = fa_light_texel(param_46);\n                    if (_1232)\n                    {\n                        vec3 _1268 = -to_light;\n                        float _1275 = _1246.w;\n                        float _1291 = 0.5 / max(dot(_1268, _1250) * (sqrt(max(1.0 - (_1275 * _1275), 0.0)) / max(_1275, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1224.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1268, _1255.xyz) * _1291), 0.5 - (dot(_1268, _1260.xyz) * _1291));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1229.z > 0.5)\n                    {\n                        vec2 param_49 = _1229.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1250;\n                        vec3 param_52 = _1255.xyz;\n                        vec3 param_53 = _1260.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6488 = _806.xyz * atten;\n    if (_797)\n    {\n        _6488 *= fa_light_tint;\n    }\n    int _1359;\n    if (_823)\n    {\n        _1359 = 0;\n    }\n    else\n    {\n        _1359 = ((_809 > 1.5) && (_809 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6488, atten, 1.0, dist, _1359);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3333 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3336 = _3333.w > 0.5;\n    bool _3346;\n    if (_3336)\n    {\n        _3346 = abs(d - _3333.x) <= tol;\n    }\n    else\n    {\n        _3346 = _3336;\n    }\n    if (_3346)\n    {\n        best = min(best, mod(floor(_3333.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2148 = fa_shadow_depth(param, param_1);\n    float _2152;\n    if (conv.x < 0.5)\n    {\n        _2152 = _2148;\n    }\n    else\n    {\n        _2152 = (conv.y * conv.z) / (conv.z - (_2148 * (conv.z - conv.y)));\n    }\n    return _2152;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2198 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2204 = vec2(cos(_2198), sin(_2198));\n    vec2 dir = _2204;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2213;\n        if (k < 0.0)\n        {\n            _2213 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2213 = k;\n        }\n        float _2232 = clamp((_2213 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2251 = sqrt((float(i) + 0.5) * 0.0625) * _2232;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2251));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2265 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2265 < (zr - (_2251 * plane)))\n            {\n                sum += _2265;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2293 = sum / cnt;\n        float _2303;\n        if (k < 0.0)\n        {\n            _2303 = (-k) / max(_2293, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2303 = k;\n        }\n        radius = clamp(((max(zr - _2293, 0.0) * unit) * _2303) / texel_m, 1.5, 16.0);\n        dir = _2204;\n    }\n    float lit = 0.0;\n    int _2329 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2329; i_1++)\n    {\n        float _2348 = sqrt((float(i_1) + 0.5) / float(_2329)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2348));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2348 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2329);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2553 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2560;\n    if (!_2553)\n    {\n        _2560 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2560 = _2553;\n    }\n    if (_2560)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2573 = fa_light_texel(param);\n    float _2574 = _2573.x;\n    if (_2574 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2583 = int(_2574 + 0.5);\n    int param_1 = _2583;\n    vec4 _2587 = fa_light_texel(param_1);\n    int param_2 = _2583 + 1;\n    vec4 _2592 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2595 = _2587.y;\n    if (_2595 > 0.0)\n    {\n        float _2612 = 1.0 - smoothstep(0.75 * _2595, _2595, length(world - fa_shadows[27].xyz));\n        fade = _2612;\n        if (_2612 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2587.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2636 = (_2583 + 2) + (face * 6);\n    int param_4 = _2636;\n    int param_5 = _2636 + 1;\n    int param_6 = _2636 + 3;\n    vec4 _2650 = fa_light_texel(param_6);\n    int param_7 = _2636 + 4;\n    vec4 _2655 = fa_light_texel(param_7);\n    int param_8 = _2636 + 5;\n    vec4 _2660 = fa_light_texel(param_8);\n    float _2672 = _2660.x * max(dot(_2650, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2677 = clamp(dot(n, l), 0.0, 1.0);\n    float _2700 = clamp(dot(n, _2650.xyz), -1.0, 1.0);\n    float _2719 = min(sqrt(1.0 - (_2700 * _2700)) / max(abs(dot(n, world - lpos)) / max(dot(_2650, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2722 = _2592.y;\n    float _2724;\n    if (_2722 > 0.0)\n    {\n        _2724 = _2722;\n    }\n    else\n    {\n        _2724 = 1.5 * _2672;\n    }\n    vec4 _2744 = vec4(world + (n * (_2724 * sqrt(1.0 - (_2677 * _2677)))), 1.0);\n    float _2748 = dot(_2650, _2744);\n    float _2751 = _2660.y;\n    if (_2748 < _2751)\n    {\n        return 1.0;\n    }\n    vec2 _2766 = vec2(dot(fa_light_texel(param_4), _2744), dot(fa_light_texel(param_5), _2744)) / vec2(_2748);\n    float _2768 = _2766.x;\n    bool _2771 = _2768 < _2655.x;\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2768 > _2655.z;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2766.y < _2655.y;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2766.y > _2655.w;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    if (_2798)\n    {\n        return 1.0;\n    }\n    float _2804 = _2592.x;\n    float _2806;\n    if (_2804 > 0.0)\n    {\n        _2806 = _2804;\n    }\n    else\n    {\n        _2806 = 1.5 * _2672;\n    }\n    vec2 param_9 = _2766;\n    vec4 param_10 = _2655;\n    float param_11 = _2748 - (_2806 * (1.0 + (0.5 * _2719)));\n    float param_12 = _2672;\n    float param_13 = 1.0;\n    float param_14 = _2660.z * 0.25;\n    float param_15 = (_2672 * min(_2719, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2751, _2660.z);\n    int param_17 = int(_2587.z + 0.5);\n    float param_18 = _2587.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3366 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    bool _3378;\n    if (_3372)\n    {\n        _3378 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3378 = _3372;\n    }\n    if (_3378)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3390 = fa_light_texel(param);\n        float _3391 = _3390.z;\n        if (_3391 > 0.5)\n        {\n            traced = true;\n            float _3404 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3410 = ((0.00200000009499490261077880859375 * _3404) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3416 = vec4(world, 1.0);\n            float _3421 = dot(fa_mesh_fs_params[28], _3416);\n            if (_3421 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3438 = vec2(dot(fa_mesh_fs_params[26], _3416), dot(fa_mesh_fs_params[27], _3416)) / vec2(_3421);\n                float _3443 = (_3438.x * 0.5) + 0.5;\n                float _3447;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3447 = (_3438.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3447 = 0.5 - (_3438.y * 0.5);\n                }\n                bool _3463 = _3443 >= 0.0;\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3443 < 1.0;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3447 >= 0.0;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                bool _3481;\n                if (_3475)\n                {\n                    _3481 = _3447 < 1.0;\n                }\n                else\n                {\n                    _3481 = _3475;\n                }\n                if (_3481)\n                {\n                    ivec2 _3488 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3499 = clamp(ivec2(vec2(_3443, _3447) * fa_mesh_fs_params[24].zw), ivec2(0), _3488 - ivec2(1));\n                    float _3503;\n                    if (_3391 < 1.5)\n                    {\n                        _3503 = 1.0;\n                    }\n                    else\n                    {\n                        _3503 = (_3391 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3518 = texelFetch(fa_screen_tex_fa_shadow_smp, _3499, 0);\n                    bool _3521 = _3518.w > 0.5;\n                    bool _3531;\n                    if (_3521)\n                    {\n                        _3531 = abs(_3404 - _3518.x) <= _3410;\n                    }\n                    else\n                    {\n                        _3531 = _3521;\n                    }\n                    if (_3531)\n                    {\n                        best = mod(floor(_3518.z / _3503), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3499 + ivec2(-1);\n                        ivec2 param_2 = _3488;\n                        float param_3 = _3404;\n                        float param_4 = _3410;\n                        float param_5 = _3503;\n                        float param_6 = best;\n                        float _3557 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3557;\n                        ivec2 param_7 = _3499 + ivec2(0, -1);\n                        ivec2 param_8 = _3488;\n                        float param_9 = _3404;\n                        float param_10 = _3410;\n                        float param_11 = _3503;\n                        float param_12 = _3557;\n                        float _3572 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3572;\n                        ivec2 param_13 = _3499 + ivec2(1, -1);\n                        ivec2 param_14 = _3488;\n                        float param_15 = _3404;\n                        float param_16 = _3410;\n                        float param_17 = _3503;\n                        float param_18 = _3572;\n                        float _3587 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3587;\n                        ivec2 param_19 = _3499 + ivec2(-1, 0);\n                        ivec2 param_20 = _3488;\n                        float param_21 = _3404;\n                        float param_22 = _3410;\n                        float param_23 = _3503;\n                        float param_24 = _3587;\n                        float _3602 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3602;\n                        ivec2 param_25 = _3499 + ivec2(1, 0);\n                        ivec2 param_26 = _3488;\n                        float param_27 = _3404;\n                        float param_28 = _3410;\n                        float param_29 = _3503;\n                        float param_30 = _3602;\n                        float _3617 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3617;\n                        ivec2 param_31 = _3499 + ivec2(-1, 1);\n                        ivec2 param_32 = _3488;\n                        float param_33 = _3404;\n                        float param_34 = _3410;\n                        float param_35 = _3503;\n                        float param_36 = _3617;\n                        float _3632 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3632;\n                        ivec2 param_37 = _3499 + ivec2(0, 1);\n                        ivec2 param_38 = _3488;\n                        float param_39 = _3404;\n                        float param_40 = _3410;\n                        float param_41 = _3503;\n                        float param_42 = _3632;\n                        float _3647 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3647;\n                        ivec2 param_43 = _3499 + ivec2(1);\n                        ivec2 param_44 = _3488;\n                        float param_45 = _3404;\n                        float param_46 = _3410;\n                        float param_47 = _3503;\n                        float param_48 = _3647;\n                        float _3662 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3662;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3665 = !traced;\n    bool _3672;\n    if (!_3665)\n    {\n        _3672 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3672 = _3665;\n    }\n    if (_3672)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2091;\n    if (i == 0)\n    {\n        _2091 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2107;\n        if (i == 1)\n        {\n            _2107 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2115;\n            if (i == 2)\n            {\n                _2115 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2115 = fa_shadows[24].w;\n            }\n            _2107 = _2115;\n        }\n        _2091 = _2107;\n    }\n    return _2091;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2394 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2399 = clamp(dot(n, l), 0.0, 1.0);\n    float _2405 = sqrt(1.0 - (_2399 * _2399));\n    float _2413 = min(_2405 / max(_2399, 0.20000000298023223876953125), 4.0);\n    float _2418;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2418 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2418 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2443 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2418 * _2405)), 1.0);\n    float _2450 = _2443.x;\n    bool _2453 = _2450 < fa_shadows[ci * 1 + 16].x;\n    bool _2462;\n    if (!_2453)\n    {\n        _2462 = _2450 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2462 = _2453;\n    }\n    bool _2471;\n    if (!_2462)\n    {\n        _2471 = _2443.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2471 = _2462;\n    }\n    bool _2480;\n    if (!_2471)\n    {\n        _2480 = _2443.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2480 = _2471;\n    }\n    bool _2487;\n    if (!_2480)\n    {\n        _2487 = _2443.z > 1.0;\n    }\n    else\n    {\n        _2487 = _2480;\n    }\n    if (_2487)\n    {\n        return -1.0;\n    }\n    float _2495;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2495 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2495 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2443.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2443.z - ((_2495 * (1.0 + (0.5 * _2413))) / _2394);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2394;\n    float param_5 = _2394 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2413, 3.0)) * 0.5) / _2394;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2873 = int(fa_shadows[25].x + 0.5);\n    if (_2873 < 1)\n    {\n        return 1.0;\n    }\n    float _2888 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2873 - 1;\n    if (_2888 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2900 = _2873 > 1;\n    bool _2907;\n    if (_2900)\n    {\n        _2907 = _2888 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2907 = _2900;\n    }\n    if (_2907)\n    {\n        ci = 1;\n    }\n    bool _2911 = _2873 > 2;\n    bool _2918;\n    if (_2911)\n    {\n        _2918 = _2888 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2918 = _2911;\n    }\n    if (_2918)\n    {\n        ci = 2;\n    }\n    bool _2922 = _2873 > 3;\n    bool _2929;\n    if (_2922)\n    {\n        _2929 = _2888 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2929 = _2922;\n    }\n    if (_2929)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2940 = min(_2873, 4);\n    float _2981;\n    for (int c = ci; c < _2940; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2960 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2960;\n            break;\n        }\n        if (_2960 < 0.0)\n        {\n            continue;\n        }\n        s = _2960;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2981 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2981 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3000 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _2981, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2888 - (fa_shadow_split_at(param_7) - _3000)) / _3000, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3032;\n        if ((ci + 1) < _2873)\n        {\n            _3032 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3032 = 1.0;\n        }\n        s = mix(s, _3032, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3140 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3146;\n    if (_3140)\n    {\n        _3146 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3146 = _3140;\n    }\n    if (_3146)\n    {\n        float _3160 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3168 = vec4(fa_world_pos, 1.0);\n        float _3174 = dot(fa_mesh_fs_params[28], _3168);\n        if (_3174 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3193 = vec2(dot(fa_mesh_fs_params[26], _3168), dot(fa_mesh_fs_params[27], _3168)) / vec2(_3174);\n            float _3198 = (_3193.x * 0.5) + 0.5;\n            float _3202;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3202 = (_3193.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3202 = 0.5 - (_3193.y * 0.5);\n            }\n            bool _3218 = _3198 >= 0.0;\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3198 < 1.0;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3202 >= 0.0;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            bool _3236;\n            if (_3230)\n            {\n                _3236 = _3202 < 1.0;\n            }\n            else\n            {\n                _3236 = _3230;\n            }\n            if (_3236)\n            {\n                vec4 _3261 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3198, _3202) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3264 = _3261.w > 0.5;\n                bool _3280;\n                if (_3264)\n                {\n                    _3280 = abs(_3160 - _3261.x) <= (((0.00200000009499490261077880859375 * _3160) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3280 = _3264;\n                }\n                if (_3280)\n                {\n                    rt_hit = true;\n                    rt_vis = _3261.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3287 = !rt_hit;\n    bool _3294;\n    if (!_3287)\n    {\n        _3294 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3294 = _3287;\n    }\n    if (_3294)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3310;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3310 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3310 = rt_vis;\n        }\n        return _3310;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4040 = fa_mesh_fs_params[24].x < 0.5;\n    bool _4047;\n    if (!_4040)\n    {\n        _4047 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4047 = _4040;\n    }\n    if (_4047)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4060 = fa_light_texel(param);\n    float _4061 = _4060.y;\n    float len = _4061;\n    if (_4061 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4073 = length(world - fa_mesh_fs_params[0].xyz);\n    float _4082 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _4073);\n    if (_4082 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4088 = len;\n    float _4091 = min(_4088, 0.89999997615814208984375 * dist);\n    len = _4091;\n    float _4097 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4073);\n    float _4102 = _4097 + (0.5 * _4091);\n    vec3 _4108 = world + (gn * _4097);\n    float _4110 = fa_shadow_noise();\n    float occ = 0.0;\n    float _4172;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4126 = (float(k) + _4110) * 0.083333335816860198974609375;\n        vec3 _4134 = _4108 + (l * (_4126 * len));\n        vec4 _4140 = vec4(_4134, 1.0);\n        float _4145 = dot(fa_mesh_fs_params[28], _4140);\n        if (_4145 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _4163 = vec2(dot(fa_mesh_fs_params[26], _4140), dot(fa_mesh_fs_params[27], _4140)) / vec2(_4145);\n        float _4167 = _4163.x * 0.5;\n        float _4168 = _4167 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _4172 = (_4163.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _4172 = 0.5 - (_4163.y * 0.5);\n        }\n        bool _4188 = _4168 < 0.0;\n        bool _4195;\n        if (!_4188)\n        {\n            _4195 = _4168 >= 1.0;\n        }\n        else\n        {\n            _4195 = _4188;\n        }\n        bool _4202;\n        if (!_4195)\n        {\n            _4202 = _4172 < 0.0;\n        }\n        else\n        {\n            _4202 = _4195;\n        }\n        bool _4209;\n        if (!_4202)\n        {\n            _4209 = _4172 >= 1.0;\n        }\n        else\n        {\n            _4209 = _4202;\n        }\n        if (_4209)\n        {\n            break;\n        }\n        vec4 _4233 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4168, _4172) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_4233.w < 0.5)\n        {\n            continue;\n        }\n        float _4251 = (dot(fa_mesh_fs_params[29].xyz, _4134) + fa_mesh_fs_params[29].w) - _4233.x;\n        if ((_4251 > _4097) && (_4251 < _4102))\n        {\n            occ = max(occ, (1.0 - (_4126 * _4126)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_4168, 0.5 - _4167), min(_4172, 1.0 - _4172))));\n        }\n    }\n    return 1.0 - (occ * _4082);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _4383 = fa_baked_keep(param);\n    if (_4383 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _4409 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6514 = _4409.color;\n    float _6515 = _4409.attenuation;\n    float _6516 = _4409.shadow;\n    bool _4412 = _4409.type == 0;\n    if (_4412 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _4409.direction;\n        float _4423 = fa_shadow_factor(param_5, param_6);\n        _6516 = _4423;\n        _6514 *= _4423;\n    }\n    else\n    {\n        bool _4434 = _4409.type != 0;\n        bool _4440;\n        if (_4434)\n        {\n            _4440 = _6515 > 0.0;\n        }\n        else\n        {\n            _4440 = _4434;\n        }\n        if (_4440)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _4409.direction;\n            float _4459 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6516 = _4459;\n            _6514 *= _4459;\n        }\n    }\n    bool _4469 = fa_mesh_fs_params[24].x > 0.5;\n    bool _4475;\n    if (_4469)\n    {\n        _4475 = _6515 > 0.0;\n    }\n    else\n    {\n        _4475 = _4469;\n    }\n    if (_4475)\n    {\n        float _4482;\n        if (_4412)\n        {\n            _4482 = 1000000000.0;\n        }\n        else\n        {\n            _4482 = _4409._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _4409.direction;\n        float param_18 = _4482;\n        float _4500 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6516 *= _4500;\n        _6514 *= _4500;\n    }\n    float _4513 = _6515;\n    float _4514 = _4513 * _4383;\n    _6515 = _4514;\n    vec3 _4518 = _6514;\n    vec3 _4519 = _4518 * _4383;\n    _6514 = _4519;\n    return LightSample(_4409.direction, _4519, _4514, _6516, _4409._distance, _4409.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3060 = int(fa_shadows[25].x + 0.5);\n    float _3070 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3075 = _3060 > 0;\n    bool _3084;\n    if (_3075)\n    {\n        int param = _3060 - 1;\n        _3084 = _3070 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3084 = _3075;\n    }\n    if (_3084)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3090 = _3060 > 1;\n        bool _3097;\n        if (_3090)\n        {\n            _3097 = _3070 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3097 = _3090;\n        }\n        if (_3097)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3103 = _3060 > 2;\n        bool _3110;\n        if (_3103)\n        {\n            _3110 = _3070 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3110 = _3103;\n        }\n        if (_3110)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3116 = _3060 > 3;\n        bool _3123;\n        if (_3116)\n        {\n            _3123 = _3070 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3123 = _3116;\n        }\n        if (_3123)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _4599 = ivec2(frag) & ivec2(3);\n    int _4602 = _4599.x;\n    int _4605 = _4599.y;\n    int _4606 = _4605 & 1;\n    int _4619 = _4605 >> 1;\n    return (float((4 * ((2 * ((_4602 & 1) ^ _4606)) + _4606)) + ((2 * ((_4602 >> 1) ^ _4619)) + _4619)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _4642 = fa_mesh_fs_params[54].z > 0.5;\n    if (_4642)\n    {\n        vec3 param = c;\n        vec3 _4647 = fa_linear_to_srgb(param);\n        c = _4647;\n    }\n    float _4652 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _4657;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _4657 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4657 = 0.5;\n    }\n    c = floor((c * _4652) + vec3(_4657)) / vec3(_4652);\n    if (_4642)\n    {\n        vec3 param_2 = c;\n        vec3 _4683 = fa_srgb_to_linear(param_2);\n        c = _4683;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6270 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6270 = -_6270;\n    }\n    vec2 param = fa_uv;\n    vec2 _5809 = fa_retro_uv(param);\n    vec3 _5819 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n    Surface _5827 = fa_standard_surface(param_2);\n    vec3 _6309 = _5827.albedo;\n    float _6310 = _5827.alpha;\n    vec3 _6311 = _5827.normal;\n    float _6312 = _5827.metallic;\n    float _6313 = _5827.roughness;\n    float _6314 = _5827.occlusion;\n    vec3 _6315 = _5827.emission;\n    float _6316 = _5827.clearcoat;\n    float _6317 = _5827.clearcoat_roughness;\n    vec3 _6318 = _5827.sheen_color;\n    float _6319 = _5827.sheen_roughness;\n    float _6320 = _5827.anisotropy;\n    float _6321 = _5827.anisotropy_rotation;\n    float _6322 = _5827.specular;\n    float _6323 = _5827.ior;\n    vec3 _6324 = _5827.specular_color;\n    float _6325 = _5827.transmission;\n    float _6326 = _5827.thickness;\n    vec3 _6327 = _5827.attenuation_color;\n    float _6328 = _5827.attenuation_distance;\n    float _6329 = _5827.hair;\n    float _6330 = _5827.hair_shift;\n    float _6331 = _5827.hair_secondary_shift;\n    vec3 _6332 = _5827.hair_secondary_color;\n    float _6333 = _5827.hair_wrap;\n    vec2 _6334 = _5827.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n    Surface param_4 = _5827;\n    surface(param_3, param_4);\n    _6309 = param_4.albedo;\n    _6310 = param_4.alpha;\n    _6311 = param_4.normal;\n    _6312 = param_4.metallic;\n    _6313 = param_4.roughness;\n    _6314 = param_4.occlusion;\n    _6315 = param_4.emission;\n    _6316 = param_4.clearcoat;\n    _6317 = param_4.clearcoat_roughness;\n    _6318 = param_4.sheen_color;\n    _6319 = param_4.sheen_roughness;\n    _6320 = param_4.anisotropy;\n    _6321 = param_4.anisotropy_rotation;\n    _6322 = param_4.specular;\n    _6323 = param_4.ior;\n    _6324 = param_4.specular_color;\n    _6325 = param_4.transmission;\n    _6326 = param_4.thickness;\n    _6327 = param_4.attenuation_color;\n    _6328 = param_4.attenuation_distance;\n    _6329 = param_4.hair;\n    _6330 = param_4.hair_shift;\n    _6331 = param_4.hair_secondary_shift;\n    _6332 = param_4.hair_secondary_color;\n    _6333 = param_4.hair_wrap;\n    _6334 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6270;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6309 = param_7;\n    _6311 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6309;\n    }\n    else\n    {\n        vec3 _5866 = _6311;\n        vec3 _5867 = normalize(_5866);\n        _6311 = _5867;\n        vec3 param_9 = _5867;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n        Surface param_11 = Surface(_6309, _6310, _6311, _6312, _6313, _6314, _6315, _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334);\n        vec3 param_12 = fa_indirect_diffuse(param_9);\n        vec3 lit = ambient(param_10, param_11, param_12);\n        int _5886 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5886; ln++)\n        {\n            int param_13 = ln;\n            int _5899 = fa_cl_light(param_13);\n            int param_14 = _5899;\n            if (fa_baked_keep(param_14) <= 0.0)\n            {\n                continue;\n            }\n            int param_15 = _5899;\n            vec3 param_16 = fa_world_pos;\n            vec3 param_17 = _6270;\n            LightSample _5915 = fa_light_shadowed(param_15, param_16, param_17);\n            SurfaceInput param_18 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n            Surface param_19 = Surface(_6309, _6310, _6311, _6312, _6313, _6314, _6315, _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334);\n            LightSample param_20 = _5915;\n            lit += light(param_18, param_19, param_20);\n        }\n        result = lit;\n    }\n    vec3 _5930 = result;\n    vec3 _5931 = _5930 + _6315;\n    result = _5931;\n    vec3 param_21 = _5931;\n    vec3 param_22 = fa_world_pos;\n    result = fa_shadow_debug(param_21, param_22);\n    bool _5940 = fa_mesh_fs_params[7].w > 0.0;\n    bool _5947;\n    if (!_5940)\n    {\n        _5947 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _5947 = _5940;\n    }\n    if (_5947)\n    {\n        vec3 _5956 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _5962 = dot(_5956, fa_mesh_fs_params[9].xyz);\n        bool _5966 = fa_mesh_fs_params[9].w > 0.5;\n        float _5967;\n        if (_5966)\n        {\n            _5967 = _5962;\n        }\n        else\n        {\n            _5967 = length(_5956);\n        }\n        float _5979 = _5967 - fa_mesh_fs_params[8].x;\n        if (_5979 > 0.0)\n        {\n            float _5988 = fa_mesh_fs_params[7].w * _5979;\n            float tau = _5988 * _5988;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6004;\n                if (_5966)\n                {\n                    _6004 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _5962);\n                }\n                else\n                {\n                    _6004 = fa_mesh_fs_params[0].y;\n                }\n                float _6025 = mix(_6004, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _5967, 0.0, 1.0));\n                float _6029 = fa_world_pos.y - _6025;\n                float _6034 = _6025 - fa_mesh_fs_params[8].z;\n                float _6039 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6042 = _6034 <= 0.0;\n                bool _6043 = !_6042;\n                bool _6049;\n                if (_6043)\n                {\n                    _6049 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6049 = _6042;\n                }\n                float _6050;\n                if (_6049)\n                {\n                    _6050 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6050 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6034, 80.0));\n                }\n                bool _6077;\n                if (_6043)\n                {\n                    _6077 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6077 = _6042;\n                }\n                float _6078;\n                if (_6077)\n                {\n                    _6078 = fa_mesh_fs_params[8].y * _6034;\n                }\n                else\n                {\n                    _6078 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6034, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6103 = _6039 <= 0.0;\n                bool _6110;\n                if (!_6103)\n                {\n                    _6110 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6110 = _6103;\n                }\n                float _6111;\n                if (_6110)\n                {\n                    _6111 = fa_mesh_fs_params[8].y * _6039;\n                }\n                else\n                {\n                    _6111 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6039, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6138;\n                if (abs(_6029) < 0.001000000047497451305389404296875)\n                {\n                    _6138 = _6050;\n                }\n                else\n                {\n                    _6138 = (_6111 - _6078) / _6029;\n                }\n                tau += (_5979 * max(_6138, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_5967 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_23 = result;\n        vec3 _6208 = fa_retro_depth(param_23);\n        result = _6208;\n    }\n    fa_frag_color = vec4(result, _6310);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_59",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_252",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_449",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_2101",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
      }
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _408 = int(fa_skin[0].y);\n    if (_408 < 0)\n    {\n        return;\n    }\n    int param = _408;\n    vec4 _417 = fa_pal_texel(param);\n    int _423 = min(int(_417.x), 64);\n    int _427 = int(_417.y);\n    int _432 = max(int(_417.z), 1);\n    int _436 = int(_417.w);\n    int _439 = _436 & 1;\n    int _440 = 1 + _439;\n    int _444 = _440 + ((_436 >> 1) & 1);\n    if (gl_VertexID >= _427)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _484;\n    for (int i = 0; i < _423; i++)\n    {\n        int param_1 = (_408 + 1) + (i >> 1);\n        vec4 _479 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _484 = _479.xy;\n        }\n        else\n        {\n            _484 = _479.zw;\n        }\n        int _502 = ((int(_484.x) * _427) + gl_VertexID) * _444;\n        int param_2 = _502;\n        int param_3 = _432;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _484.y);\n        if (shading)\n        {\n            if (_439 != 0)\n            {\n                int param_4 = _502 + 1;\n                int param_5 = _432;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _484.y);\n            }\n            if ((_436 & 2) != 0)\n            {\n                int param_6 = _502 + _440;\n                int param_7 = _432;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _484.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _561 = tangent;\n    vec3 _563 = _561.xyz + dt;\n    tangent.x = _563.x;\n    tangent.y = _563.y;\n    tangent.z = _563.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _274 = int(fa_skin[0].x);\n    if (_274 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _309 = _274 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _309;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _309 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _309 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _179 = cross(model[1].xyz, model[2].xyz);\n    float _183 = (dot(model[0].xyz, _179) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_179 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _183, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _183), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _94;\n    if (_86)\n    {\n        _94 = p.w > 0.0;\n    }\n    else\n    {\n        _94 = _86;\n    }\n    if (_94)\n    {\n        vec2 _108 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _109 = p;\n        float _112 = p.w;\n        float _123 = p.w;\n        vec2 _124 = (floor(((_109.xy / vec2(_112)) * _108) + vec2(0.5)) / _108) * _123;\n        p.x = _124.x;\n        p.y = _124.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _136;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _136 = uv * p.w;\n    }\n    else\n    {\n        _136 = uv;\n    }\n    return _136;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _733 = _595.world_pos;\n    fa_world_pos = _733;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_733, 1.0);\n    vec4 _624 = fa_retro_snap(param_6);\n    vec2 param_7 = _595.uv;\n    vec4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _624;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    fa_shade_vertex(param_5, param_6, param_7, param_8, param_9, param_10);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _4583;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _4583 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4583 = uv;\n    }\n    return _4583;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1377 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1384;\n    if (!_1377)\n    {\n        _1384 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1384 = _1377;\n    }\n    bool _1392;\n    if (!_1384)\n    {\n        _1392 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1392 = _1384;\n    }\n    bool _1399;\n    if (!_1392)\n    {\n        _1399 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1399 = _1392;\n    }\n    bool _1406;\n    if (!_1399)\n    {\n        _1406 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1406 = _1399;\n    }\n    if (_1406)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1416 = vec4(world_pos, 1.0);\n    float _1422 = dot(fa_mesh_fs_params[16], _1416);\n    if (!(_1422 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1444 = vec2(dot(fa_mesh_fs_params[14], _1416), dot(fa_mesh_fs_params[15], _1416)) / vec2(_1422);\n    int _1448 = int(fa_mesh_fs_params[18].x);\n    int _1452 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1452) + clamp(int(floor(((_1444.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1452 - 1)) * _1448)) + clamp(int(floor(((_1444.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1448 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1528 = fa_cluster_texel(param);\n    return ivec2(int(_1528.x), int(_1528.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _4328 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _4331 = fwidth(_4328);\n    bool _4334 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4341;\n    if (!_4334)\n    {\n        _4341 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _4341 = _4334;\n    }\n    if (_4341)\n    {\n        fa_rt_slope = min(1.5 * _4331, 0.100000001490116119384765625 * _4328);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _4357 = fa_cluster_lookup(param);\n    fa_cl_slot = _4357.x;\n    fa_cl_local = _4357.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _4567 = fa_linear_to_srgb(param);\n        c = _4567;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _4575 = fa_srgb_to_linear(param_1);\n            c = _4575;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _332;\n    if (i.front_facing)\n    {\n        _332 = i.world_normal;\n    }\n    else\n    {\n        _332 = -i.world_normal;\n    }\n    vec3 _356 = normalize(i.world_tangent.xyz - (_332 * dot(_332, i.world_tangent.xyz)));\n    vec3 _383 = normalize(((_356 * m.x) + ((cross(_332, _356) * i.world_tangent.w) * m.y)) + (_332 * m.z));\n    vec3 _386;\n    if (i.front_facing)\n    {\n        _386 = _383;\n    }\n    else\n    {\n        _386 = -_383;\n    }\n    return _386;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _4715 = fa_tex_fix(param_2, param_3);\n    vec4 _6738 = base_t;\n    _6738.x = _4715.x;\n    _6738.y = _4715.y;\n    _6738.z = _4715.z;\n    base_t = _6738;\n    vec4 _4729 = (_6738 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6534 = i.world_normal;\n    vec2 _6557 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _4765 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_4765 * 2.0) - vec3(1.0);\n        bool _4772 = fa_mesh_fs_params[57].w > 0.5;\n        bool _4779;\n        if (_4772)\n        {\n            _4779 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _4779 = _4772;\n        }\n        if (_4779)\n        {\n            _6557 = m.xy;\n        }\n        else\n        {\n            vec3 _4788 = m;\n            vec2 _4790 = _4788.xy * fa_mesh_fs_params[6].x;\n            vec3 _6746 = _4788;\n            _6746.x = _4790.x;\n            _6746.y = _4790.y;\n            m = _6746;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _6746;\n            _6534 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _4820 = fa_tex_fix(param_12, param_13);\n    vec4 _6749 = mrt;\n    _6749.x = _4820.x;\n    _6749.y = _4820.y;\n    _6749.z = _4820.z;\n    mrt = _6749;\n    vec4 _4850 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _4850.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _4861 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _4893 = fa_tex_fix(param_20, param_21);\n    float _6539 = fa_mesh_fs_params[20].x;\n    float _6540 = fa_mesh_fs_params[20].y;\n    float _6543 = fa_mesh_fs_params[20].z;\n    float _6542 = fa_mesh_fs_params[21].w;\n    float _6545 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6539 *= _4861.y;\n            _6540 *= _4861.z;\n            _6542 *= _4850.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6543 *= mrt.x;\n            _6545 *= mrt.w;\n        }\n    }\n    return Surface(_4729.xyz, _4729.w, _6534, clamp(fa_mesh_fs_params[5].x * _4820.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _4820.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_4861.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _4893), _6539, _6540, fa_mesh_fs_params[21].xyz, _6542, _6543, fa_mesh_fs_params[20].w, _6545, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _6557);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1608 = rect.zw - rect.xy;\n    vec2 _1612 = _1608 * atlas;\n    vec2 _1616 = ddx * _1612;\n    vec2 _1620 = ddy * _1612;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1608), clamp(0.5 * log2(max(max(dot(_1616, _1616), dot(_1620, _1620)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1653 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1660;\n    if (!_1653)\n    {\n        _1660 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1660 = _1653;\n    }\n    if (_1660)\n    {\n        return;\n    }\n    vec3 _1666 = dFdx(world_pos);\n    vec3 _1669 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1673 = fa_cluster_texel(param);\n    int _1677 = int(_1673.w);\n    if (_1677 < 1)\n    {\n        return;\n    }\n    int _1687 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1687;\n    vec4 _1691 = fa_light_texel(param_1);\n    vec2 _1694 = _1691.yz;\n    int _1698 = int(_1691.w);\n    int param_2 = _1687 + 1;\n    vec4 _1703 = fa_light_texel(param_2);\n    float _1704 = _1703.x;\n    int _1710 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1714 = int(_1673.z);\n    vec3 _1979;\n    for (int k = 0; k < _1677; k++)\n    {\n        int _1727 = _1714 + k;\n        int param_3 = _1698 + (_1727 >> 2);\n        int _1744 = (_1687 + 2) + (int(fa_light_texel(param_3)[_1727 & 3]) * 7);\n        int param_4 = _1744 + 6;\n        vec4 _1749 = fa_light_texel(param_4);\n        if (((int(_1749.w + 0.5) >> _1710) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1744;\n        vec4 _1764 = fa_light_texel(param_5);\n        int param_6 = _1744 + 1;\n        vec4 _1769 = fa_light_texel(param_6);\n        int param_7 = _1744 + 2;\n        vec4 _1774 = fa_light_texel(param_7);\n        vec3 _1777 = _1764.xyz;\n        float _1782 = dot(_1777, world_pos) + _1764.w;\n        vec3 _1784 = _1769.xyz;\n        float _1789 = dot(_1784, world_pos) + _1769.w;\n        vec3 _1791 = _1774.xyz;\n        float _1796 = dot(_1791, world_pos) + _1774.w;\n        bool _1801 = abs(_1782) > 0.5;\n        bool _1809;\n        if (!_1801)\n        {\n            _1809 = abs(_1789) > 0.5;\n        }\n        else\n        {\n            _1809 = _1801;\n        }\n        bool _1817;\n        if (!_1809)\n        {\n            _1817 = abs(_1796) > 0.5;\n        }\n        else\n        {\n            _1817 = _1809;\n        }\n        if (_1817)\n        {\n            continue;\n        }\n        float _1832 = clamp(dot(geo_normal, normalize(_1791)) * _1749.z, 0.0, 1.0);\n        if (_1832 <= 0.0)\n        {\n            continue;\n        }\n        float _1852 = (clamp((0.5 - abs(_1796)) * 10.0, 0.0, 1.0) * _1832) * _1749.x;\n        vec2 _1860 = vec2(_1782 + 0.5, 0.5 - _1789);\n        vec2 _1870 = vec2(dot(_1777, _1666), dot(_1784, _1666));\n        vec2 _1880 = vec2(dot(_1777, _1669), dot(_1784, _1669));\n        int param_8 = _1744 + 5;\n        vec4 _1885 = fa_light_texel(param_8);\n        int param_9 = _1744 + 3;\n        vec4 _1890 = fa_light_texel(param_9);\n        int param_10 = _1744 + 4;\n        vec4 _1895 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1885.xyz;\n        bool _1905 = _1890.z > _1890.x;\n        if (_1905)\n        {\n            vec4 param_11 = _1890;\n            vec2 param_12 = _1860;\n            vec2 param_13 = _1694;\n            vec2 param_14 = _1870;\n            vec2 param_15 = _1880;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1704 > 0.5) && (_1704 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1931 = fa_dc_to_linear(param_16);\n                vec4 _6634 = tx;\n                _6634.x = _1931.x;\n                _6634.y = _1931.y;\n                _6634.z = _1931.z;\n                tx = _6634;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1852 * tex_a) * _1885.w, 0.0, 1.0)));\n        if (_1895.z > _1895.x)\n        {\n            vec4 param_17 = _1895;\n            vec2 param_18 = _1860;\n            vec2 param_19 = _1694;\n            vec2 param_20 = _1870;\n            vec2 param_21 = _1880;\n            vec4 _1975 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1704 > 1.5)\n            {\n                vec3 param_22 = _1975.xyz;\n                vec3 _1985 = fa_dc_to_srgb(param_22);\n                _1979 = _1985;\n            }\n            else\n            {\n                _1979 = _1975.xyz;\n            }\n            vec3 _1994 = (_1979 * 2.0) - vec3(1.0);\n            vec2 _1999 = _1994.xy * _1749.y;\n            vec3 _2021 = (normalize(_1777) * _1999.x) + (normalize(_1784) * _1999.y);\n            vec3 _2024 = normalize(normal);\n            normal = normalize(mix(_2024, normalize((_2024 * max(_1994.z, 0.0500000007450580596923828125)) + (_2021 - (_2024 * dot(_2024, _2021)))), vec3(clamp(_1852 * (_1905 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3791 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3791;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _3900 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _3906 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_3900 > 0.0005000000237487256526947021484375)\n    {\n        if (_3906)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3900;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _3900;\n        }\n    }\n    bool _3958 = fa_mesh_fs_params[42].w > 0.0;\n    if (_3958)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _3989 = fa_mesh_fs_params[47].w > 0.0;\n    if (_3989)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_3906 || _3958) || _3989)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3811 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3814 = _3811.x;\n    float _3816 = _3811.z;\n    vec2 e = vec2(_3814, _3816);\n    if (_3811.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3816)) * ((_3814 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3814)) * ((_3816 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _5023 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _5028 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _5033 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _5038 = fa_light_texel(param_3);\n    bool _5041 = _5038.z < 0.5;\n    bool _5049;\n    if (!_5041)\n    {\n        _5049 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _5049 = _5041;\n    }\n    if (_5049)\n    {\n        return vec3(0.0);\n    }\n    float _5056 = max(_5023.w, 9.9999997473787516355514526367188e-05);\n    vec3 _5059 = _5028.xyz;\n    vec3 _5063 = _5023.xyz;\n    vec3 _5067 = (fa_world_pos - _5063) / vec3(_5056);\n    vec3 _5076 = min(_5067 + vec3(0.5), (_5059 - vec3(0.5)) - _5067);\n    float _5085 = min(_5076.x, min(_5076.y, _5076.z));\n    if (!(_5085 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _5100 = _5059 - vec3(1.0);\n    vec3 _5101 = clamp(_5067, vec3(0.0), _5100);\n    vec3 _5109 = min(floor(_5101), max(_5059 - vec3(2.0), vec3(0.0)));\n    vec3 _5113 = _5101 - _5109;\n    vec3 _5125 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _5056));\n    int _5130 = int(_5033.y + 0.5);\n    float _5135 = 0.3257350027561187744140625 * n.y;\n    float _5139 = 0.3257350027561187744140625 * n.z;\n    float _5143 = 0.3257350027561187744140625 * n.x;\n    float _5150 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _5157 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _5166 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _5173 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _5186 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _5193 = 8 + int(_5038.w);\n    float _5220;\n    float _5233;\n    float _5247;\n    for (int k = 0; k < _5193; k++)\n    {\n        float _5206 = float(k & 1);\n        float _5210 = float((k >> 1) & 1);\n        float _5214 = float((k >> 2) & 1);\n        if (_5206 > 0.5)\n        {\n            _5220 = _5113.x;\n        }\n        else\n        {\n            _5220 = 1.0 - _5113.x;\n        }\n        if (_5210 > 0.5)\n        {\n            _5233 = _5113.y;\n        }\n        else\n        {\n            _5233 = 1.0 - _5113.y;\n        }\n        if (_5214 > 0.5)\n        {\n            _5247 = _5113.z;\n        }\n        else\n        {\n            _5247 = 1.0 - _5113.z;\n        }\n        float _5257 = (_5220 * _5233) * _5247;\n        if (!(_5257 > 0.0))\n        {\n            continue;\n        }\n        vec3 _5270 = min(_5109 + vec3(_5206, _5210, _5214), _5100);\n        int _5290 = int(((_5033.x + _5270.x) + (_5028.x * (_5270.y + (_5028.y * _5270.z)))) + 0.5);\n        vec2 _5305 = vec2(float(_5290 % _5130) * 10.0, 1024.0 + (float(_5290 / _5130) * 11.0));\n        vec2 param_4 = _5305 + vec2(9.5, 10.5);\n        vec4 _5313 = fa_gi_fetch(param_4);\n        bool _5316 = _5313.y < 0.5;\n        bool _5325;\n        if (!_5316)\n        {\n            _5325 = _5313.x > _5038.y;\n        }\n        else\n        {\n            _5325 = _5316;\n        }\n        if (_5325)\n        {\n            continue;\n        }\n        vec3 _5337 = _5125 - (_5063 + (_5270 * _5056));\n        float _5340 = length(_5337);\n        vec3 _5346 = _5337 / vec3(max(_5340, 9.9999997473787516355514526367188e-05));\n        float _5356 = max(9.9999997473787516355514526367188e-05, (dot(-_5346, n) + 1.0) * 0.5);\n        float w = _5257 * (_5356 * _5356);\n        vec3 param_5 = _5346;\n        vec2 param_6 = (_5305 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _5376 = fa_gi_fetch(param_6);\n        float _5383 = _5340 / max(_5033.z, 9.9999997473787516355514526367188e-05);\n        float _5386 = _5376.x;\n        if (_5383 > _5386)\n        {\n            float _5399 = max(_5376.y - (_5386 * _5386), 0.0);\n            float _5404 = _5383 - _5386;\n            float _5413 = _5399 / max(_5399 + (_5404 * _5404), 9.9999999600419720025001879548654e-13);\n            w *= ((_5413 * _5413) * _5413);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _5305 + vec2(0.5, 10.5);\n        vec2 param_8 = _5305 + vec2(1.5, 10.5);\n        vec2 param_9 = _5305 + vec2(2.5, 10.5);\n        vec2 param_10 = _5305 + vec2(3.5, 10.5);\n        vec2 param_11 = _5305 + vec2(4.5, 10.5);\n        vec2 param_12 = _5305 + vec2(5.5, 10.5);\n        vec2 param_13 = _5305 + vec2(6.5, 10.5);\n        vec2 param_14 = _5305 + vec2(7.5, 10.5);\n        vec2 param_15 = _5305 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _5135)) + (fa_gi_fetch(param_9).xyz * _5139)) + (fa_gi_fetch(param_10).xyz * _5143)) + (fa_gi_fetch(param_11).xyz * _5150)) + (fa_gi_fetch(param_12).xyz * _5157)) + (fa_gi_fetch(param_13).xyz * _5166)) + (fa_gi_fetch(param_14).xyz * _5173)) + (fa_gi_fetch(param_15).xyz * _5186)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_5085 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _5541;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _5541 = _5038.x;\n    }\n    else\n    {\n        _5541 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_5033.w * _5541);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _5565 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _5570 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _5575 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _5575) && (k < 8); k++)\n    {\n        int param = _5570 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _5565;\n        vec3 _5600 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5605 = param_3 * left;\n        acc += (_5600 * _5605);\n        left -= _5605;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _5634 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5634;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _5676 = vec4(fa_world_pos, 1.0);\n        vec2 _5695 = vec2(dot(fa_mesh_fs_params[26], _5676), dot(fa_mesh_fs_params[27], _5676)) / vec2(max(dot(fa_mesh_fs_params[28], _5676), 9.9999997473787516355514526367188e-05));\n        float _5704;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5704 = (_5695.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5704 = 0.5 - (_5695.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_5695.x * 0.5) + 0.5, _5704) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    return vec3(0.0, ambientColor.y, 0.0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4298;\n    if (fa_lm.z > 0.5)\n    {\n        _4298 = 0.0;\n    }\n    else\n    {\n        _4298 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _4309 = _4298 < 1.0;\n    bool _4315;\n    if (_4309)\n    {\n        int param = li;\n        _4315 = fa_light_baked(param);\n    }\n    else\n    {\n        _4315 = _4309;\n    }\n    return _4315 ? _4298 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _627 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _640 = (c - (ru * hx)) - p;\n        vec3 _646 = ru * (2.0 * hx);\n        float _652 = max(dot(_646, _646), 9.9999999392252902907785028219223e-09);\n        float _656 = dot(_640, _646);\n        float t = clamp((-_656) / _652, 0.0, 1.0);\n        if (_627)\n        {\n            float _671 = dot(r, _646);\n            float _677 = _652 - (_671 * _671);\n            if (abs(_677) > (9.9999997473787516355514526367188e-06 * _652))\n            {\n                t = clamp(((dot(r, _640) * _671) - _656) / _677, 0.0, 1.0);\n            }\n        }\n        return (p + _640) + (_646 * t);\n    }\n    vec3 q = p;\n    float _709 = dot(r, axis);\n    bool _717;\n    if (_627)\n    {\n        _717 = abs(_709) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _717 = _627;\n    }\n    if (_717)\n    {\n        float _727 = dot(c - p, axis) / _709;\n        if (_727 > 0.0)\n        {\n            q = p + (r * _727);\n        }\n    }\n    vec3 _740 = q - c;\n    vec2 xy = vec2(dot(_740, ru), dot(_740, uu));\n    if (shape > 0.5)\n    {\n        float _755 = length(xy);\n        if (_755 > hx)\n        {\n            xy *= (hx / _755);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _547 = dot(d, right);\n    float _551 = dot(d, up);\n    float _562;\n    if (((_547 * _547) + (_551 * _551)) > 1.0000000133514319600180897396058e-10)\n    {\n        _562 = atan(_551, _547) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _562 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_562 - floor(_562)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _398 = abs(d);\n    float _400 = _398.x;\n    float _402 = _398.y;\n    bool _403 = _400 >= _402;\n    bool _411;\n    if (_403)\n    {\n        _411 = _400 >= _398.z;\n    }\n    else\n    {\n        _411 = _403;\n    }\n    int _412;\n    if (_411)\n    {\n        _412 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _426;\n        if (_402 >= _398.z)\n        {\n            _426 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _426 = (d.z > 0.0) ? 4 : 5;\n        }\n        _412 = _426;\n    }\n    return _412;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _793 = fa_light_base(param);\n    bool _797 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _793;\n    vec4 _801 = fa_light_texel(param_1);\n    int param_2 = _793 + 1;\n    vec4 _806 = fa_light_texel(param_2);\n    float _809 = _806.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _821 = _797 && (_809 > 2.5);\n    fa_light_is_area = _821;\n    bool _823 = _809 < 0.5;\n    vec3 l;\n    if (_823)\n    {\n        l = normalize(_801.xyz);\n        if (_797)\n        {\n            int param_3 = _793 + 6;\n            vec4 _837 = fa_light_texel(param_3);\n            if (_837.z > 0.5)\n            {\n                int param_4 = _793 + 4;\n                vec4 _847 = fa_light_texel(param_4);\n                int param_5 = _793 + 5;\n                vec4 _852 = fa_light_texel(param_5);\n                vec2 param_6 = _837.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _847.xyz) * _847.w, (-dot(world_pos, _852.xyz)) * _852.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _882 = _801.xyz;\n        vec3 _884 = _882 - world_pos;\n        vec3 to_light = _884;\n        float _887 = length(_884);\n        float reach = _887;\n        bool front = true;\n        if (_821)\n        {\n            int param_8 = _793 + 7;\n            reach = max(_887 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _793 + 4;\n            vec4 _911 = fa_light_texel(param_9);\n            int param_10 = _793 + 5;\n            vec4 _916 = fa_light_texel(param_10);\n            int param_11 = _793 + 6;\n            vec4 _921 = fa_light_texel(param_11);\n            float _922 = _921.w;\n            int param_12 = _793 + 2;\n            vec3 _929 = normalize(fa_light_texel(param_12).xyz);\n            bool _931 = _922 > 1.5;\n            bool _939;\n            if (!_931)\n            {\n                _939 = dot(_929, to_light) < 0.0;\n            }\n            else\n            {\n                _939 = _931;\n            }\n            front = _939;\n            vec3 r = vec3(0.0);\n            vec3 _948 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _952 = dot(n, n) > 0.5;\n            bool _960;\n            if (_952)\n            {\n                _960 = dot(_948, _948) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _960 = _952;\n            }\n            if (_960)\n            {\n                r = reflect(-normalize(_948), normalize(n));\n            }\n            vec3 param_13 = _882;\n            vec3 param_14 = _929;\n            vec3 param_15 = _911.xyz;\n            vec3 param_16 = _916.xyz;\n            float param_17 = _911.w;\n            float param_18 = _916.w;\n            float param_19 = _922;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _996 = length(to_light);\n        dist = _996;\n        l = to_light / vec3(max(_996, 9.9999997473787516355514526367188e-05));\n        float _1010 = reach / max(_801.w, 0.001000000047497451305389404296875);\n        float _1016 = clamp(1.0 - (_1010 * _1010), 0.0, 1.0);\n        float _1018;\n        if (front)\n        {\n            _1018 = _1016 * _1016;\n        }\n        else\n        {\n            _1018 = 0.0;\n        }\n        atten = _1018;\n        bool _1029 = _809 < 2.5;\n        if ((_809 > 1.5) && _1029)\n        {\n            int param_22 = _793 + 2;\n            vec4 _1037 = fa_light_texel(param_22);\n            float _1047 = _1037.w;\n            int param_23 = _793 + 3;\n            vec4 _1052 = fa_light_texel(param_23);\n            float _1053 = _1052.x;\n            float cos_inner = _1053;\n            if (_1053 > 1.5)\n            {\n                cos_inner = mix(_1047, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1047, cos_inner, dot(-l, normalize(_1037.xyz)));\n        }\n        if (_797 && (_809 < 1.5))\n        {\n            int param_24 = _793 + 6;\n            vec4 _1077 = fa_light_texel(param_24);\n            if (_1077.z > 0.5)\n            {\n                vec3 _1085 = -to_light;\n                int param_25 = _793 + 4;\n                int param_26 = _793 + 5;\n                vec3 _1099 = fa_light_texel(param_25).xyz;\n                vec3 _1103 = fa_light_texel(param_26).xyz;\n                vec3 _1112 = vec3(dot(_1085, _1099), dot(_1085, _1103), dot(_1085, cross(_1099, _1103)));\n                vec3 param_27 = _1112;\n                int _1116 = fa_cube_face(param_27);\n                int param_28 = _1116;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1143 = vec2(dot(_1112, cross(param_29, param_30)), dot(_1112, param_30)) / vec2(max(dot(_1112, param_29), 9.9999997473787516355514526367188e-05));\n                int _1147 = _1116 / 3;\n                vec2 param_31 = _1077.xy + (vec2(float(_1116 - (_1147 * 3)), float(_1147)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1143.x), 0.5 - (0.5 * _1143.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _793 + 7;\n            vec4 _1177 = fa_light_texel(param_33);\n            if (_1177.z > 0.5)\n            {\n                int param_34 = _793 + 2;\n                int param_35 = _793 + 4;\n                int param_36 = _793 + 5;\n                vec2 param_37 = _1177.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_797 && _1029)\n            {\n                int param_42 = _793 + 6;\n                vec4 _1224 = fa_light_texel(param_42);\n                int param_43 = _793 + 7;\n                vec4 _1229 = fa_light_texel(param_43);\n                bool _1232 = _1224.z > 0.5;\n                bool _1239;\n                if (!_1232)\n                {\n                    _1239 = _1229.z > 0.5;\n                }\n                else\n                {\n                    _1239 = _1232;\n                }\n                if (_1239)\n                {\n                    int param_44 = _793 + 2;\n                    vec4 _1246 = fa_light_texel(param_44);\n                    vec3 _1250 = normalize(_1246.xyz);\n                    int param_45 = _793 + 4;\n                    vec4 _1255 = fa_light_texel(param_45);\n                    int param_46 = _793 + 5;\n                    vec4 _1260 = fa_light_texel(param_46);\n                    if (_1232)\n                    {\n                        vec3 _1268 = -to_light;\n                        float _1275 = _1246.w;\n                        float _1291 = 0.5 / max(dot(_1268, _1250) * (sqrt(max(1.0 - (_1275 * _1275), 0.0)) / max(_1275, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1224.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1268, _1255.xyz) * _1291), 0.5 - (dot(_1268, _1260.xyz) * _1291));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1229.z > 0.5)\n                    {\n                        vec2 param_49 = _1229.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1250;\n                        vec3 param_52 = _1255.xyz;\n                        vec3 param_53 = _1260.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6488 = _806.xyz * atten;\n    if (_797)\n    {\n        _6488 *= fa_light_tint;\n    }\n    int _1359;\n    if (_823)\n    {\n        _1359 = 0;\n    }\n    else\n    {\n        _1359 = ((_809 > 1.5) && (_809 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6488, atten, 1.0, dist, _1359);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3333 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3336 = _3333.w > 0.5;\n    bool _3346;\n    if (_3336)\n    {\n        _3346 = abs(d - _3333.x) <= tol;\n    }\n    else\n    {\n        _3346 = _3336;\n    }\n    if (_3346)\n    {\n        best = min(best, mod(floor(_3333.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2148 = fa_shadow_depth(param, param_1);\n    float _2152;\n    if (conv.x < 0.5)\n    {\n        _2152 = _2148;\n    }\n    else\n    {\n        _2152 = (conv.y * conv.z) / (conv.z - (_2148 * (conv.z - conv.y)));\n    }\n    return _2152;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2198 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2204 = vec2(cos(_2198), sin(_2198));\n    vec2 dir = _2204;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2213;\n        if (k < 0.0)\n        {\n            _2213 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2213 = k;\n        }\n        float _2232 = clamp((_2213 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2251 = sqrt((float(i) + 0.5) * 0.0625) * _2232;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2251));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2265 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2265 < (zr - (_2251 * plane)))\n            {\n                sum += _2265;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2293 = sum / cnt;\n        float _2303;\n        if (k < 0.0)\n        {\n            _2303 = (-k) / max(_2293, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2303 = k;\n        }\n        radius = clamp(((max(zr - _2293, 0.0) * unit) * _2303) / texel_m, 1.5, 16.0);\n        dir = _2204;\n    }\n    float lit = 0.0;\n    int _2329 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2329; i_1++)\n    {\n        float _2348 = sqrt((float(i_1) + 0.5) / float(_2329)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2348));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2348 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2329);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2553 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2560;\n    if (!_2553)\n    {\n        _2560 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2560 = _2553;\n    }\n    if (_2560)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2573 = fa_light_texel(param);\n    float _2574 = _2573.x;\n    if (_2574 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2583 = int(_2574 + 0.5);\n    int param_1 = _2583;\n    vec4 _2587 = fa_light_texel(param_1);\n    int param_2 = _2583 + 1;\n    vec4 _2592 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2595 = _2587.y;\n    if (_2595 > 0.0)\n    {\n        float _2612 = 1.0 - smoothstep(0.75 * _2595, _2595, length(world - fa_shadows[27].xyz));\n        fade = _2612;\n        if (_2612 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2587.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2636 = (_2583 + 2) + (face * 6);\n    int param_4 = _2636;\n    int param_5 = _2636 + 1;\n    int param_6 = _2636 + 3;\n    vec4 _2650 = fa_light_texel(param_6);\n    int param_7 = _2636 + 4;\n    vec4 _2655 = fa_light_texel(param_7);\n    int param_8 = _2636 + 5;\n    vec4 _2660 = fa_light_texel(param_8);\n    float _2672 = _2660.x * max(dot(_2650, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2677 = clamp(dot(n, l), 0.0, 1.0);\n    float _2700 = clamp(dot(n, _2650.xyz), -1.0, 1.0);\n    float _2719 = min(sqrt(1.0 - (_2700 * _2700)) / max(abs(dot(n, world - lpos)) / max(dot(_2650, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2722 = _2592.y;\n    float _2724;\n    if (_2722 > 0.0)\n    {\n        _2724 = _2722;\n    }\n    else\n    {\n        _2724 = 1.5 * _2672;\n    }\n    vec4 _2744 = vec4(world + (n * (_2724 * sqrt(1.0 - (_2677 * _2677)))), 1.0);\n    float _2748 = dot(_2650, _2744);\n    float _2751 = _2660.y;\n    if (_2748 < _2751)\n    {\n        return 1.0;\n    }\n    vec2 _2766 = vec2(dot(fa_light_texel(param_4), _2744), dot(fa_light_texel(param_5), _2744)) / vec2(_2748);\n    float _2768 = _2766.x;\n    bool _2771 = _2768 < _2655.x;\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2768 > _2655.z;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2766.y < _2655.y;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2766.y > _2655.w;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    if (_2798)\n    {\n        return 1.0;\n    }\n    float _2804 = _2592.x;\n    float _2806;\n    if (_2804 > 0.0)\n    {\n        _2806 = _2804;\n    }\n    else\n    {\n        _2806 = 1.5 * _2672;\n    }\n    vec2 param_9 = _2766;\n    vec4 param_10 = _2655;\n    float param_11 = _2748 - (_2806 * (1.0 + (0.5 * _2719)));\n    float param_12 = _2672;\n    float param_13 = 1.0;\n    float param_14 = _2660.z * 0.25;\n    float param_15 = (_2672 * min(_2719, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2751, _2660.z);\n    int param_17 = int(_2587.z + 0.5);\n    float param_18 = _2587.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3366 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    bool _3378;\n    if (_3372)\n    {\n        _3378 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3378 = _3372;\n    }\n    if (_3378)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3390 = fa_light_texel(param);\n        float _3391 = _3390.z;\n        if (_3391 > 0.5)\n        {\n            traced = true;\n            float _3404 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3410 = ((0.00200000009499490261077880859375 * _3404) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3416 = vec4(world, 1.0);\n            float _3421 = dot(fa_mesh_fs_params[28], _3416);\n            if (_3421 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3438 = vec2(dot(fa_mesh_fs_params[26], _3416), dot(fa_mesh_fs_params[27], _3416)) / vec2(_3421);\n                float _3443 = (_3438.x * 0.5) + 0.5;\n                float _3447;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3447 = (_3438.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3447 = 0.5 - (_3438.y * 0.5);\n                }\n                bool _3463 = _3443 >= 0.0;\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3443 < 1.0;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3447 >= 0.0;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                bool _3481;\n                if (_3475)\n                {\n                    _3481 = _3447 < 1.0;\n                }\n                else\n                {\n                    _3481 = _3475;\n                }\n                if (_3481)\n                {\n                    ivec2 _3488 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3499 = clamp(ivec2(vec2(_3443, _3447) * fa_mesh_fs_params[24].zw), ivec2(0), _3488 - ivec2(1));\n                    float _3503;\n                    if (_3391 < 1.5)\n                    {\n                        _3503 = 1.0;\n                    }\n                    else\n                    {\n                        _3503 = (_3391 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3518 = texelFetch(fa_screen_tex_fa_shadow_smp, _3499, 0);\n                    bool _3521 = _3518.w > 0.5;\n                    bool _3531;\n                    if (_3521)\n                    {\n                        _3531 = abs(_3404 - _3518.x) <= _3410;\n                    }\n                    else\n                    {\n                        _3531 = _3521;\n                    }\n                    if (_3531)\n                    {\n                        best = mod(floor(_3518.z / _3503), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3499 + ivec2(-1);\n                        ivec2 param_2 = _3488;\n                        float param_3 = _3404;\n                        float param_4 = _3410;\n                        float param_5 = _3503;\n                        float param_6 = best;\n                        float _3557 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3557;\n                        ivec2 param_7 = _3499 + ivec2(0, -1);\n                        ivec2 param_8 = _3488;\n                        float param_9 = _3404;\n                        float param_10 = _3410;\n                        float param_11 = _3503;\n                        float param_12 = _3557;\n                        float _3572 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3572;\n                        ivec2 param_13 = _3499 + ivec2(1, -1);\n                        ivec2 param_14 = _3488;\n                        float param_15 = _3404;\n                        float param_16 = _3410;\n                        float param_17 = _3503;\n                        float param_18 = _3572;\n                        float _3587 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3587;\n                        ivec2 param_19 = _3499 + ivec2(-1, 0);\n                        ivec2 param_20 = _3488;\n                        float param_21 = _3404;\n                        float param_22 = _3410;\n                        float param_23 = _3503;\n                        float param_24 = _3587;\n                        float _3602 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3602;\n                        ivec2 param_25 = _3499 + ivec2(1, 0);\n                        ivec2 param_26 = _3488;\n                        float param_27 = _3404;\n                        float param_28 = _3410;\n                        float param_29 = _3503;\n                        float param_30 = _3602;\n                        float _3617 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3617;\n                        ivec2 param_31 = _3499 + ivec2(-1, 1);\n                        ivec2 param_32 = _3488;\n                        float param_33 = _3404;\n                        float param_34 = _3410;\n                        float param_35 = _3503;\n                        float param_36 = _3617;\n                        float _3632 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3632;\n                        ivec2 param_37 = _3499 + ivec2(0, 1);\n                        ivec2 param_38 = _3488;\n                        float param_39 = _3404;\n                        float param_40 = _3410;\n                        float param_41 = _3503;\n                        float param_42 = _3632;\n                        float _3647 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3647;\n                        ivec2 param_43 = _3499 + ivec2(1);\n                        ivec2 param_44 = _3488;\n                        float param_45 = _3404;\n                        float param_46 = _3410;\n                        float param_47 = _3503;\n                        float param_48 = _3647;\n                        float _3662 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3662;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3665 = !traced;\n    bool _3672;\n    if (!_3665)\n    {\n        _3672 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3672 = _3665;\n    }\n    if (_3672)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2091;\n    if (i == 0)\n    {\n        _2091 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2107;\n        if (i == 1)\n        {\n            _2107 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2115;\n            if (i == 2)\n            {\n                _2115 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2115 = fa_shadows[24].w;\n            }\n            _2107 = _2115;\n        }\n        _2091 = _2107;\n    }\n    return _2091;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2394 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2399 = clamp(dot(n, l), 0.0, 1.0);\n    float _2405 = sqrt(1.0 - (_2399 * _2399));\n    float _2413 = min(_2405 / max(_2399, 0.20000000298023223876953125), 4.0);\n    float _2418;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2418 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2418 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2443 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2418 * _2405)), 1.0);\n    float _2450 = _2443.x;\n    bool _2453 = _2450 < fa_shadows[ci * 1 + 16].x;\n    bool _2462;\n    if (!_2453)\n    {\n        _2462 = _2450 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2462 = _2453;\n    }\n    bool _2471;\n    if (!_2462)\n    {\n        _2471 = _2443.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2471 = _2462;\n    }\n    bool _2480;\n    if (!_2471)\n    {\n        _2480 = _2443.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2480 = _2471;\n    }\n    bool _2487;\n    if (!_2480)\n    {\n        _2487 = _2443.z > 1.0;\n    }\n    else\n    {\n        _2487 = _2480;\n    }\n    if (_2487)\n    {\n        return -1.0;\n    }\n    float _2495;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2495 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2495 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2443.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2443.z - ((_2495 * (1.0 + (0.5 * _2413))) / _2394);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2394;\n    float param_5 = _2394 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2413, 3.0)) * 0.5) / _2394;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2873 = int(fa_shadows[25].x + 0.5);\n    if (_2873 < 1)\n    {\n        return 1.0;\n    }\n    float _2888 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2873 - 1;\n    if (_2888 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2900 = _2873 > 1;\n    bool _2907;\n    if (_2900)\n    {\n        _2907 = _2888 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2907 = _2900;\n    }\n    if (_2907)\n    {\n        ci = 1;\n    }\n    bool _2911 = _2873 > 2;\n    bool _2918;\n    if (_2911)\n    {\n        _2918 = _2888 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2918 = _2911;\n    }\n    if (_2918)\n    {\n        ci = 2;\n    }\n    bool _2922 = _2873 > 3;\n    bool _2929;\n    if (_2922)\n    {\n        _2929 = _2888 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2929 = _2922;\n    }\n    if (_2929)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2940 = min(_2873, 4);\n    float _2981;\n    for (int c = ci; c < _2940; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2960 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2960;\n            break;\n        }\n        if (_2960 < 0.0)\n        {\n            continue;\n        }\n        s = _2960;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2981 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2981 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3000 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _2981, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2888 - (fa_shadow_split_at(param_7) - _3000)) / _3000, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3032;\n        if ((ci + 1) < _2873)\n        {\n            _3032 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3032 = 1.0;\n        }\n        s = mix(s, _3032, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3140 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3146;\n    if (_3140)\n    {\n        _3146 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3146 = _3140;\n    }\n    if (_3146)\n    {\n        float _3160 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3168 = vec4(fa_world_pos, 1.0);\n        float _3174 = dot(fa_mesh_fs_params[28], _3168);\n        if (_3174 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3193 = vec2(dot(fa_mesh_fs_params[26], _3168), dot(fa_mesh_fs_params[27], _3168)) / vec2(_3174);\n            float _3198 = (_3193.x * 0.5) + 0.5;\n            float _3202;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3202 = (_3193.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3202 = 0.5 - (_3193.y * 0.5);\n            }\n            bool _3218 = _3198 >= 0.0;\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3198 < 1.0;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3202 >= 0.0;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            bool _3236;\n            if (_3230)\n            {\n                _3236 = _3202 < 1.0;\n            }\n            else\n            {\n                _3236 = _3230;\n            }\n            if (_3236)\n            {\n                vec4 _3261 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3198, _3202) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3264 = _3261.w > 0.5;\n                bool _3280;\n                if (_3264)\n                {\n                    _3280 = abs(_3160 - _3261.x) <= (((0.00200000009499490261077880859375 * _3160) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3280 = _3264;\n                }\n                if (_3280)\n                {\n                    rt_hit = true;\n                    rt_vis = _3261.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3287 = !rt_hit;\n    bool _3294;\n    if (!_3287)\n    {\n        _3294 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3294 = _3287;\n    }\n    if (_3294)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3310;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3310 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3310 = rt_vis;\n        }\n        return _3310;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4040 = fa_mesh_fs_params[24].x < 0.5;\n    bool _4047;\n    if (!_4040)\n    {\n        _4047 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4047 = _4040;\n    }\n    if (_4047)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4060 = fa_light_texel(param);\n    float _4061 = _4060.y;\n    float len = _4061;\n    if (_4061 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4073 = length(world - fa_mesh_fs_params[0].xyz);\n    float _4082 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _4073);\n    if (_4082 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4088 = len;\n    float _4091 = min(_4088, 0.89999997615814208984375 * dist);\n    len = _4091;\n    float _4097 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4073);\n    float _4102 = _4097 + (0.5 * _4091);\n    vec3 _4108 = world + (gn * _4097);\n    float _4110 = fa_shadow_noise();\n    float occ = 0.0;\n    float _4172;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4126 = (float(k) + _4110) * 0.083333335816860198974609375;\n        vec3 _4134 = _4108 + (l * (_4126 * len));\n        vec4 _4140 = vec4(_4134, 1.0);\n        float _4145 = dot(fa_mesh_fs_params[28], _4140);\n        if (_4145 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _4163 = vec2(dot(fa_mesh_fs_params[26], _4140), dot(fa_mesh_fs_params[27], _4140)) / vec2(_4145);\n        float _4167 = _4163.x * 0.5;\n        float _4168 = _4167 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _4172 = (_4163.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _4172 = 0.5 - (_4163.y * 0.5);\n        }\n        bool _4188 = _4168 < 0.0;\n        bool _4195;\n        if (!_4188)\n        {\n            _4195 = _4168 >= 1.0;\n        }\n        else\n        {\n            _4195 = _4188;\n        }\n        bool _4202;\n        if (!_4195)\n        {\n            _4202 = _4172 < 0.0;\n        }\n        else\n        {\n            _4202 = _4195;\n        }\n        bool _4209;\n        if (!_4202)\n        {\n            _4209 = _4172 >= 1.0;\n        }\n        else\n        {\n            _4209 = _4202;\n        }\n        if (_4209)\n        {\n            break;\n        }\n        vec4 _4233 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4168, _4172) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_4233.w < 0.5)\n        {\n            continue;\n        }\n        float _4251 = (dot(fa_mesh_fs_params[29].xyz, _4134) + fa_mesh_fs_params[29].w) - _4233.x;\n        if ((_4251 > _4097) && (_4251 < _4102))\n        {\n            occ = max(occ, (1.0 - (_4126 * _4126)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_4168, 0.5 - _4167), min(_4172, 1.0 - _4172))));\n        }\n    }\n    return 1.0 - (occ * _4082);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _4383 = fa_baked_keep(param);\n    if (_4383 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _4409 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6514 = _4409.color;\n    float _6515 = _4409.attenuation;\n    float _6516 = _4409.shadow;\n    bool _4412 = _4409.type == 0;\n    if (_4412 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _4409.direction;\n        float _4423 = fa_shadow_factor(param_5, param_6);\n        _6516 = _4423;\n        _6514 *= _4423;\n    }\n    else\n    {\n        bool _4434 = _4409.type != 0;\n        bool _4440;\n        if (_4434)\n        {\n            _4440 = _6515 > 0.0;\n        }\n        else\n        {\n            _4440 = _4434;\n        }\n        if (_4440)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _4409.direction;\n            float _4459 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6516 = _4459;\n            _6514 *= _4459;\n        }\n    }\n    bool _4469 = fa_mesh_fs_params[24].x > 0.5;\n    bool _4475;\n    if (_4469)\n    {\n        _4475 = _6515 > 0.0;\n    }\n    else\n    {\n        _4475 = _4469;\n    }\n    if (_4475)\n    {\n        float _4482;\n        if (_4412)\n        {\n            _4482 = 1000000000.0;\n        }\n        else\n        {\n            _4482 = _4409._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _4409.direction;\n        float param_18 = _4482;\n        float _4500 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6516 *= _4500;\n        _6514 *= _4500;\n    }\n    float _4513 = _6515;\n    float _4514 = _4513 * _4383;\n    _6515 = _4514;\n    vec3 _4518 = _6514;\n    vec3 _4519 = _4518 * _4383;\n    _6514 = _4519;\n    return LightSample(_4409.direction, _4519, _4514, _6516, _4409._distance, _4409.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3060 = int(fa_shadows[25].x + 0.5);\n    float _3070 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3075 = _3060 > 0;\n    bool _3084;\n    if (_3075)\n    {\n        int param = _3060 - 1;\n        _3084 = _3070 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3084 = _3075;\n    }\n    if (_3084)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3090 = _3060 > 1;\n        bool _3097;\n        if (_3090)\n        {\n            _3097 = _3070 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3097 = _3090;\n        }\n        if (_3097)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3103 = _3060 > 2;\n        bool _3110;\n        if (_3103)\n        {\n            _3110 = _3070 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3110 = _3103;\n        }\n        if (_3110)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3116 = _3060 > 3;\n        bool _3123;\n        if (_3116)\n        {\n            _3123 = _3070 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3123 = _3116;\n        }\n        if (_3123)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _4599 = ivec2(frag) & ivec2(3);\n    int _4602 = _4599.x;\n    int _4605 = _4599.y;\n    int _4606 = _4605 & 1;\n    int _4619 = _4605 >> 1;\n    return (float((4 * ((2 * ((_4602 & 1) ^ _4606)) + _4606)) + ((2 * ((_4602 >> 1) ^ _4619)) + _4619)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _4642 = fa_mesh_fs_params[54].z > 0.5;\n    if (_4642)\n    {\n        vec3 param = c;\n        vec3 _4647 = fa_linear_to_srgb(param);\n        c = _4647;\n    }\n    float _4652 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _4657;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _4657 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4657 = 0.5;\n    }\n    c = floor((c * _4652) + vec3(_4657)) / vec3(_4652);\n    if (_4642)\n    {\n        vec3 param_2 = c;\n        vec3 _4683 = fa_srgb_to_linear(param_2);\n        c = _4683;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6270 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6270 = -_6270;\n    }\n    vec2 param = fa_uv;\n    vec2 _5809 = fa_retro_uv(param);\n    vec3 _5819 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n    Surface _5827 = fa_standard_surface(param_2);\n    vec3 _6309 = _5827.albedo;\n    float _6310 = _5827.alpha;\n    vec3 _6311 = _5827.normal;\n    float _6312 = _5827.metallic;\n    float _6313 = _5827.roughness;\n    float _6314 = _5827.occlusion;\n    vec3 _6315 = _5827.emission;\n    float _6316 = _5827.clearcoat;\n    float _6317 = _5827.clearcoat_roughness;\n    vec3 _6318 = _5827.sheen_color;\n    float _6319 = _5827.sheen_roughness;\n    float _6320 = _5827.anisotropy;\n    float _6321 = _5827.anisotropy_rotation;\n    float _6322 = _5827.specular;\n    float _6323 = _5827.ior;\n    vec3 _6324 = _5827.specular_color;\n    float _6325 = _5827.transmission;\n    float _6326 = _5827.thickness;\n    vec3 _6327 = _5827.attenuation_color;\n    float _6328 = _5827.attenuation_distance;\n    float _6329 = _5827.hair;\n    float _6330 = _5827.hair_shift;\n    float _6331 = _5827.hair_secondary_shift;\n    vec3 _6332 = _5827.hair_secondary_color;\n    float _6333 = _5827.hair_wrap;\n    vec2 _6334 = _5827.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n    Surface param_4 = _5827;\n    surface(param_3, param_4);\n    _6309 = param_4.albedo;\n    _6310 = param_4.alpha;\n    _6311 = param_4.normal;\n    _6312 = param_4.metallic;\n    _6313 = param_4.roughness;\n    _6314 = param_4.occlusion;\n    _6315 = param_4.emission;\n    _6316 = param_4.clearcoat;\n    _6317 = param_4.clearcoat_roughness;\n    _6318 = param_4.sheen_color;\n    _6319 = param_4.sheen_roughness;\n    _6320 = param_4.anisotropy;\n    _6321 = param_4.anisotropy_rotation;\n    _6322 = param_4.specular;\n    _6323 = param_4.ior;\n    _6324 = param_4.specular_color;\n    _6325 = param_4.transmission;\n    _6326 = param_4.thickness;\n    _6327 = param_4.attenuation_color;\n    _6328 = param_4.attenuation_distance;\n    _6329 = param_4.hair;\n    _6330 = param_4.hair_shift;\n    _6331 = param_4.hair_secondary_shift;\n    _6332 = param_4.hair_secondary_color;\n    _6333 = param_4.hair_wrap;\n    _6334 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6270;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6309 = param_7;\n    _6311 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6309;\n    }\n    else\n    {\n        vec3 _5866 = _6311;\n        vec3 _5867 = normalize(_5866);\n        _6311 = _5867;\n        vec3 param_9 = _5867;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n        Surface param_11 = Surface(_6309, _6310, _6311, _6312, _6313, _6314, _6315, _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334);\n        vec3 param_12 = fa_indirect_diffuse(param_9);\n        vec3 lit = ambient(param_10, param_11, param_12);\n        int _5886 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5886; ln++)\n        {\n            int param_13 = ln;\n            int _5899 = fa_cl_light(param_13);\n            int param_14 = _5899;\n            if (fa_baked_keep(param_14) <= 0.0)\n            {\n                continue;\n            }\n            int param_15 = _5899;\n            vec3 param_16 = fa_world_pos;\n            vec3 param_17 = _6270;\n            LightSample _5915 = fa_light_shadowed(param_15, param_16, param_17);\n            SurfaceInput param_18 = SurfaceInput(fa_world_pos, _6270, fa_world_tangent, _5809, fa_vertex_color, _5819, gl_FrontFacing);\n            Surface param_19 = Surface(_6309, _6310, _6311, _6312, _6313, _6314, _6315, _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334);\n            LightSample param_20 = _5915;\n            lit += light(param_18, param_19, param_20);\n        }\n        result = lit;\n    }\n    vec3 _5930 = result;\n    vec3 _5931 = _5930 + _6315;\n    result = _5931;\n    vec3 param_21 = _5931;\n    vec3 param_22 = fa_world_pos;\n    result = fa_shadow_debug(param_21, param_22);\n    bool _5940 = fa_mesh_fs_params[7].w > 0.0;\n    bool _5947;\n    if (!_5940)\n    {\n        _5947 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _5947 = _5940;\n    }\n    if (_5947)\n    {\n        vec3 _5956 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _5962 = dot(_5956, fa_mesh_fs_params[9].xyz);\n        bool _5966 = fa_mesh_fs_params[9].w > 0.5;\n        float _5967;\n        if (_5966)\n        {\n            _5967 = _5962;\n        }\n        else\n        {\n            _5967 = length(_5956);\n        }\n        float _5979 = _5967 - fa_mesh_fs_params[8].x;\n        if (_5979 > 0.0)\n        {\n            float _5988 = fa_mesh_fs_params[7].w * _5979;\n            float tau = _5988 * _5988;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6004;\n                if (_5966)\n                {\n                    _6004 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _5962);\n                }\n                else\n                {\n                    _6004 = fa_mesh_fs_params[0].y;\n                }\n                float _6025 = mix(_6004, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _5967, 0.0, 1.0));\n                float _6029 = fa_world_pos.y - _6025;\n                float _6034 = _6025 - fa_mesh_fs_params[8].z;\n                float _6039 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6042 = _6034 <= 0.0;\n                bool _6043 = !_6042;\n                bool _6049;\n                if (_6043)\n                {\n                    _6049 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6049 = _6042;\n                }\n                float _6050;\n                if (_6049)\n                {\n                    _6050 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6050 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6034, 80.0));\n                }\n                bool _6077;\n                if (_6043)\n                {\n                    _6077 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6077 = _6042;\n                }\n                float _6078;\n                if (_6077)\n                {\n                    _6078 = fa_mesh_fs_params[8].y * _6034;\n                }\n                else\n                {\n                    _6078 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6034, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6103 = _6039 <= 0.0;\n                bool _6110;\n                if (!_6103)\n                {\n                    _6110 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6110 = _6103;\n                }\n                float _6111;\n                if (_6110)\n                {\n                    _6111 = fa_mesh_fs_params[8].y * _6039;\n                }\n                else\n                {\n                    _6111 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6039, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6138;\n                if (abs(_6029) < 0.001000000047497451305389404296875)\n                {\n                    _6138 = _6050;\n                }\n                else\n                {\n                    _6138 = (_6111 - _6078) / _6029;\n                }\n                tau += (_5979 * max(_6138, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_5967 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_23 = result;\n        vec3 _6208 = fa_retro_depth(param_23);\n        result = _6208;\n    }\n    fa_frag_color = vec4(result, _6310);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_78",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_271",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_449",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_2101",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
      }
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _177 = (dot(model[0].xyz, _173) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _177, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _177), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _74 = fa_mesh_vs_params[11].x > 0.0;\n    bool _82;\n    if (_74)\n    {\n        _82 = p.w > 0.0;\n    }\n    else\n    {\n        _82 = _74;\n    }\n    if (_82)\n    {\n        vec2 _96 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _97 = p;\n        float _100 = p.w;\n        float _111 = p.w;\n        vec2 _112 = (floor(((_97.xy / vec2(_100)) * _96) + vec2(0.5)) / _96) * _111;\n        p.x = _112.x;\n        p.y = _112.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _124;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _124 = uv * p.w;\n    }\n    else\n    {\n        _124 = uv;\n    }\n    return _124;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _299;\n    if (has_prev)\n    {\n        _299 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _299 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _314 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _531 = _314.world_pos;\n    mat4 _318 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _325 = vec4(_531, 1.0);\n    fa_world_pos = _531;\n    fa_world_normal = _314.world_normal;\n    fa_world_tangent = _314.world_tangent;\n    fa_vertex_color = _314.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _325;\n    vec4 _346 = fa_retro_snap(param_6);\n    vec2 param_7 = _314.uv;\n    vec4 param_8 = _346;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_318 * _325).z;\n    fa_pre_r0 = vec3(_318[0].x, _318[1].x, _318[2].x);\n    fa_pre_r1 = vec3(_318[0].y, _318[1].y, _318[2].y);\n    fa_pre_r2 = vec3(_318[0].z, _318[1].z, _318[2].z);\n    gl_Position = _346;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_299)\n    {\n        vec4 _406 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _325).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_531 + (fa_prev_model() * _406).xyz) - (model * _406).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _985 = base_t;\n    _985.x = _253.x;\n    _985.y = _253.y;\n    _985.z = _253.z;\n    base_t = _985;\n    vec4 _269 = (_985 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _928 = i.world_normal;\n    vec2 _951 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _993 = _332;\n            _993.x = _334.x;\n            _993.y = _334.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _996 = mrt;\n    _996.x = _365.x;\n    _996.y = _365.y;\n    _996.z = _365.z;\n    mrt = _996;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _933 = fa_mesh_fs_params[20].x;\n    float _934 = fa_mesh_fs_params[20].y;\n    float _937 = fa_mesh_fs_params[20].z;\n    float _936 = fa_mesh_fs_params[21].w;\n    float _939 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _933 *= _409.y;\n            _934 *= _409.z;\n            _936 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _928, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _933, _934, fa_mesh_fs_params[21].xyz, _936, _937, fa_mesh_fs_params[20].w, _939, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _951);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_66",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_295",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _310 = int(fa_skin[0].y);\n    if (_310 < 0)\n    {\n        return;\n    }\n    int param = _310;\n    vec4 _319 = fa_pal_texel(param);\n    int _325 = min(int(_319.x), 64);\n    int _329 = int(_319.y);\n    int _334 = max(int(_319.z), 1);\n    int _338 = int(_319.w);\n    int _341 = _338 & 1;\n    int _342 = 1 + _341;\n    int _346 = _342 + ((_338 >> 1) & 1);\n    if (gl_VertexID >= _329)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _386;\n    for (int i = 0; i < _325; i++)\n    {\n        int param_1 = (_310 + 1) + (i >> 1);\n        vec4 _381 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _386 = _381.xy;\n        }\n        else\n        {\n            _386 = _381.zw;\n        }\n        int _404 = ((int(_386.x) * _329) + gl_VertexID) * _346;\n        int param_2 = _404;\n        int param_3 = _334;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _386.y);\n        if (shading)\n        {\n            if (_341 != 0)\n            {\n                int param_4 = _404 + 1;\n                int param_5 = _334;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _386.y);\n            }\n            if ((_338 & 2) != 0)\n            {\n                int param_6 = _404 + _342;\n                int param_7 = _334;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _386.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _463 = tangent;\n    vec3 _465 = _463.xyz + dt;\n    tangent.x = _465.x;\n    tangent.y = _465.y;\n    tangent.z = _465.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _202 = cross(model[1].xyz, model[2].xyz);\n    float _206 = (dot(model[0].xyz, _202) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_202 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _206, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _206), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _103 = fa_mesh_vs_params[11].x > 0.0;\n    bool _111;\n    if (_103)\n    {\n        _111 = p.w > 0.0;\n    }\n    else\n    {\n        _111 = _103;\n    }\n    if (_111)\n    {\n        vec2 _125 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        vec2 _141 = (floor(((_126.xy / vec2(_129)) * _125) + vec2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _153;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _492 = fa_pal_texel(param);\n    int _497 = min(int(_492.x), 64);\n    int _501 = int(_492.y);\n    int _506 = max(int(_492.z), 1);\n    int _510 = int(_492.w);\n    int _518 = (1 + (_510 & 1)) + ((_510 >> 1) & 1);\n    if (gl_VertexID >= _501)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _549;\n    for (int i = 0; i < _497; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _544 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _549 = _544.xy;\n        }\n        else\n        {\n            _549 = _544.zw;\n        }\n        int param_2 = ((int(_549.x) * _501) + gl_VertexID) * _518;\n        int param_3 = _506;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _549.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _585 = int(fa_skin[0].z);\n    if (_585 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _585;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _695;\n    if (has_prev)\n    {\n        _695 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _695 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _710 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _943 = _710.world_pos;\n    mat4 _714 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _721 = vec4(_943, 1.0);\n    fa_world_pos = _943;\n    fa_world_normal = _710.world_normal;\n    fa_world_tangent = _710.world_tangent;\n    fa_vertex_color = _710.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _721;\n    vec4 _742 = fa_retro_snap(param_6);\n    vec2 param_7 = _710.uv;\n    vec4 param_8 = _742;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_714 * _721).z;\n    fa_pre_r0 = vec3(_714[0].x, _714[1].x, _714[2].x);\n    fa_pre_r1 = vec3(_714[0].y, _714[1].y, _714[2].y);\n    fa_pre_r2 = vec3(_714[0].z, _714[1].z, _714[2].z);\n    gl_Position = _742;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_695)\n    {\n        vec4 _801 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _721).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_943 + (fa_prev_model() * _801).xyz) - (model * _801).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _985 = base_t;\n    _985.x = _253.x;\n    _985.y = _253.y;\n    _985.z = _253.z;\n    base_t = _985;\n    vec4 _269 = (_985 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _928 = i.world_normal;\n    vec2 _951 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _993 = _332;\n            _993.x = _334.x;\n            _993.y = _334.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _996 = mrt;\n    _996.x = _365.x;\n    _996.y = _365.y;\n    _996.z = _365.z;\n    mrt = _996;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _933 = fa_mesh_fs_params[20].x;\n    float _934 = fa_mesh_fs_params[20].y;\n    float _937 = fa_mesh_fs_params[20].z;\n    float _936 = fa_mesh_fs_params[21].w;\n    float _939 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _933 *= _409.y;\n            _934 *= _409.z;\n            _936 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _928, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _933, _934, fa_mesh_fs_params[21].xyz, _936, _937, fa_mesh_fs_params[20].w, _939, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _951);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_96",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_307",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_691",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _285 = int(fa_skin[0].x);\n    if (_285 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _319 = _285 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _319;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _319 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _319 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _192 = cross(model[1].xyz, model[2].xyz);\n    float _196 = (dot(model[0].xyz, _192) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_192 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _196, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _196), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_93)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _93;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _434 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _434;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _434 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _434 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _576;\n    if (has_prev)\n    {\n        _576 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _576 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _591 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _829 = _591.world_pos;\n    mat4 _595 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _602 = vec4(_829, 1.0);\n    fa_world_pos = _829;\n    fa_world_normal = _591.world_normal;\n    fa_world_tangent = _591.world_tangent;\n    fa_vertex_color = _591.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _602;\n    vec4 _623 = fa_retro_snap(param_6);\n    vec2 param_7 = _591.uv;\n    vec4 param_8 = _623;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_595 * _602).z;\n    fa_pre_r0 = vec3(_595[0].x, _595[1].x, _595[2].x);\n    fa_pre_r1 = vec3(_595[0].y, _595[1].y, _595[2].y);\n    fa_pre_r2 = vec3(_595[0].z, _595[1].z, _595[2].z);\n    gl_Position = _623;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_576)\n    {\n        vec4 _683 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _602).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_829 + (fa_prev_model() * _683).xyz) - (model * _683).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _985 = base_t;\n    _985.x = _253.x;\n    _985.y = _253.y;\n    _985.z = _253.z;\n    base_t = _985;\n    vec4 _269 = (_985 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _928 = i.world_normal;\n    vec2 _951 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _993 = _332;\n            _993.x = _334.x;\n            _993.y = _334.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _996 = mrt;\n    _996.x = _365.x;\n    _996.y = _365.y;\n    _996.z = _365.z;\n    mrt = _996;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _933 = fa_mesh_fs_params[20].x;\n    float _934 = fa_mesh_fs_params[20].y;\n    float _937 = fa_mesh_fs_params[20].z;\n    float _936 = fa_mesh_fs_params[21].w;\n    float _939 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _933 *= _409.y;\n            _934 *= _409.z;\n            _936 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _928, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _933, _934, fa_mesh_fs_params[21].xyz, _936, _937, fa_mesh_fs_params[20].w, _939, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _951);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_86",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_282",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_572",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _557 = int(fa_skin[0].y);\n    if (_557 < 0)\n    {\n        return;\n    }\n    int param = _557;\n    vec4 _566 = fa_pal_texel(param);\n    int _572 = min(int(_566.x), 64);\n    int _576 = int(_566.y);\n    int _581 = max(int(_566.z), 1);\n    int _585 = int(_566.w);\n    int _588 = _585 & 1;\n    int _589 = 1 + _588;\n    int _593 = _589 + ((_585 >> 1) & 1);\n    if (gl_VertexID >= _576)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _633;\n    for (int i = 0; i < _572; i++)\n    {\n        int param_1 = (_557 + 1) + (i >> 1);\n        vec4 _628 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _633 = _628.xy;\n        }\n        else\n        {\n            _633 = _628.zw;\n        }\n        int _651 = ((int(_633.x) * _576) + gl_VertexID) * _593;\n        int param_2 = _651;\n        int param_3 = _581;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _633.y);\n        if (shading)\n        {\n            if (_588 != 0)\n            {\n                int param_4 = _651 + 1;\n                int param_5 = _581;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _633.y);\n            }\n            if ((_585 & 2) != 0)\n            {\n                int param_6 = _651 + _589;\n                int param_7 = _581;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _633.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _710 = tangent;\n    vec3 _712 = _710.xyz + dt;\n    tangent.x = _712.x;\n    tangent.y = _712.y;\n    tangent.z = _712.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _309 = int(fa_skin[0].x);\n    if (_309 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _343 = _309 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _343;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _343 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _343 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _216 = cross(model[1].xyz, model[2].xyz);\n    float _220 = (dot(model[0].xyz, _216) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_216 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _220, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _220), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _125;\n    if (_117)\n    {\n        _125 = p.w > 0.0;\n    }\n    else\n    {\n        _125 = _117;\n    }\n    if (_125)\n    {\n        vec2 _139 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _140 = p;\n        float _143 = p.w;\n        float _154 = p.w;\n        vec2 _155 = (floor(((_140.xy / vec2(_143)) * _139) + vec2(0.5)) / _139) * _154;\n        p.x = _155.x;\n        p.y = _155.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _167;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _167 = uv * p.w;\n    }\n    else\n    {\n        _167 = uv;\n    }\n    return _167;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _458 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _458;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _458 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _458 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _739 = fa_pal_texel(param);\n    int _744 = min(int(_739.x), 64);\n    int _748 = int(_739.y);\n    int _753 = max(int(_739.z), 1);\n    int _757 = int(_739.w);\n    int _765 = (1 + (_757 & 1)) + ((_757 >> 1) & 1);\n    if (gl_VertexID >= _748)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _796;\n    for (int i = 0; i < _744; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _791 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _796 = _791.xy;\n        }\n        else\n        {\n            _796 = _791.zw;\n        }\n        int param_2 = ((int(_796.x) * _748) + gl_VertexID) * _765;\n        int param_3 = _753;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _796.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _832 = int(fa_skin[0].z);\n    if (_832 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _832;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5)) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _937;\n    if (has_prev)\n    {\n        _937 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _937 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _952 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1207 = _952.world_pos;\n    mat4 _956 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _963 = vec4(_1207, 1.0);\n    fa_world_pos = _1207;\n    fa_world_normal = _952.world_normal;\n    fa_world_tangent = _952.world_tangent;\n    fa_vertex_color = _952.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _963;\n    vec4 _984 = fa_retro_snap(param_6);\n    vec2 param_7 = _952.uv;\n    vec4 param_8 = _984;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_956 * _963).z;\n    fa_pre_r0 = vec3(_956[0].x, _956[1].x, _956[2].x);\n    fa_pre_r1 = vec3(_956[0].y, _956[1].y, _956[2].y);\n    fa_pre_r2 = vec3(_956[0].z, _956[1].z, _956[2].z);\n    gl_Position = _984;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_937)\n    {\n        vec4 _1043 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _963).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1207 + (fa_prev_model() * _1043).xyz) - (model * _1043).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    bool param_11 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_5, param_6, param_7, param_8, param_9, param_10, param_11);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _985 = base_t;\n    _985.x = _253.x;\n    _985.y = _253.y;\n    _985.z = _253.z;\n    base_t = _985;\n    vec4 _269 = (_985 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _928 = i.world_normal;\n    vec2 _951 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _993 = _332;\n            _993.x = _334.x;\n            _993.y = _334.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _996 = mrt;\n    _996.x = _365.x;\n    _996.y = _365.y;\n    _996.z = _365.z;\n    mrt = _996;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _933 = fa_mesh_fs_params[20].x;\n    float _934 = fa_mesh_fs_params[20].y;\n    float _937 = fa_mesh_fs_params[20].z;\n    float _936 = fa_mesh_fs_params[21].w;\n    float _939 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _933 *= _409.y;\n            _934 *= _409.z;\n            _936 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _928, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _933, _934, fa_mesh_fs_params[21].xyz, _936, _937, fa_mesh_fs_params[20].w, _939, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _951);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_306",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_933",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    }
  }
}
