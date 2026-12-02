{
  "format": "factoria.shader/1",
  "engine": "0.42.1",
  "template": "be65d94785e7b88e420a6681c0731cf2a704ae732b7e81d255f567111d9d6d75",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _69 = cross(model[1].xyz, model[2].xyz);\n    float _75 = (dot(model[0].xyz, _69) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_69 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _75, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _75), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _160 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _267 = _160.world_pos;\n    fa_world_pos = _267;\n    fa_world_normal = _160.world_normal;\n    fa_world_tangent = _160.world_tangent;\n    fa_uv = _160.uv;\n    fa_vertex_color = _160.color;\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_267, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4750[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1428 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1435;\n    if (!_1428)\n    {\n        _1435 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1435 = _1428;\n    }\n    bool _1443;\n    if (!_1435)\n    {\n        _1443 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1443 = _1435;\n    }\n    bool _1450;\n    if (!_1443)\n    {\n        _1450 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1450 = _1443;\n    }\n    bool _1457;\n    if (!_1450)\n    {\n        _1457 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1457 = _1450;\n    }\n    if (_1457)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1467 = vec4(world_pos, 1.0);\n    float _1473 = dot(fa_mesh_fs_params[16], _1467);\n    if (!(_1473 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1495 = vec2(dot(fa_mesh_fs_params[14], _1467), dot(fa_mesh_fs_params[15], _1467)) / vec2(_1473);\n    int _1499 = int(fa_mesh_fs_params[18].x);\n    int _1503 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1503) + clamp(int(floor(((_1495.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1503 - 1)) * _1499)) + clamp(int(floor(((_1495.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1499 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1579 = fa_cluster_texel(param);\n    return ivec2(int(_1579.x), int(_1579.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5575 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5578 = fwidth(_5575);\n    bool _5581 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5588;\n    if (!_5581)\n    {\n        _5588 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5588 = _5581;\n    }\n    if (_5588)\n    {\n        fa_rt_slope = min(1.5 * _5578, 0.100000001490116119384765625 * _5575);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5604 = fa_cluster_lookup(param);\n    fa_cl_slot = _5604.x;\n    fa_cl_local = _5604.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5816 = fa_linear_to_srgb(param);\n        c = _5816;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5824 = fa_srgb_to_linear(param_1);\n            c = _5824;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _383;\n    if (i.front_facing)\n    {\n        _383 = i.world_normal;\n    }\n    else\n    {\n        _383 = -i.world_normal;\n    }\n    vec3 _407 = normalize(i.world_tangent.xyz - (_383 * dot(_383, i.world_tangent.xyz)));\n    vec3 _434 = normalize(((_407 * m.x) + ((cross(_383, _407) * i.world_tangent.w) * m.y)) + (_383 * m.z));\n    vec3 _437;\n    if (i.front_facing)\n    {\n        _437 = _434;\n    }\n    else\n    {\n        _437 = -_434;\n    }\n    return _437;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _5856 = fa_tex_fix(param_2, param_3);\n    vec4 _7847 = base_t;\n    _7847.x = _5856.x;\n    _7847.y = _5856.y;\n    _7847.z = _5856.z;\n    base_t = _7847;\n    vec4 _5870 = (_7847 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _7629 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _5904 = fa_tex_fix(param_6, param_7);\n        vec3 _5907 = (_5904 * 2.0) - vec3(1.0);\n        vec2 _5912 = _5907.xy * fa_mesh_fs_params[6].x;\n        vec3 _7855 = _5907;\n        _7855.x = _5912.x;\n        _7855.y = _5912.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _7855;\n        _7629 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _5942 = fa_tex_fix(param_12, param_13);\n    vec4 _7858 = mrt;\n    _7858.x = _5942.x;\n    _7858.y = _5942.y;\n    _7858.z = _5942.z;\n    mrt = _7858;\n    vec4 _5972 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _5972.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _5983 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6015 = fa_tex_fix(param_20, param_21);\n    float _7634 = fa_mesh_fs_params[20].x;\n    float _7635 = fa_mesh_fs_params[20].y;\n    float _7638 = fa_mesh_fs_params[20].z;\n    float _7637 = fa_mesh_fs_params[21].w;\n    float _7640 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _7634 *= _5983.y;\n            _7635 *= _5983.z;\n            _7637 *= _5972.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _7638 *= mrt.x;\n            _7640 *= mrt.w;\n        }\n    }\n    return Surface(_5870.xyz, _5870.w, _7629, clamp(fa_mesh_fs_params[5].x * _5942.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _5942.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_5983.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6015), _7634, _7635, fa_mesh_fs_params[21].xyz, _7637, _7638, fa_mesh_fs_params[20].w, _7640, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1659 = rect.zw - rect.xy;\n    vec2 _1663 = _1659 * atlas;\n    vec2 _1667 = ddx * _1663;\n    vec2 _1671 = ddy * _1663;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1659), clamp(0.5 * log2(max(max(dot(_1667, _1667), dot(_1671, _1671)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1704 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1711;\n    if (!_1704)\n    {\n        _1711 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1711 = _1704;\n    }\n    if (_1711)\n    {\n        return;\n    }\n    vec3 _1717 = dFdx(world_pos);\n    vec3 _1720 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1724 = fa_cluster_texel(param);\n    int _1728 = int(_1724.w);\n    if (_1728 < 1)\n    {\n        return;\n    }\n    int _1738 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1738;\n    vec4 _1742 = fa_light_texel(param_1);\n    vec2 _1745 = _1742.yz;\n    int _1749 = int(_1742.w);\n    int param_2 = _1738 + 1;\n    vec4 _1754 = fa_light_texel(param_2);\n    float _1755 = _1754.x;\n    int _1761 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1765 = int(_1724.z);\n    vec3 _2030;\n    for (int k = 0; k < _1728; k++)\n    {\n        int _1778 = _1765 + k;\n        int param_3 = _1749 + (_1778 >> 2);\n        int _1795 = (_1738 + 2) + (int(fa_light_texel(param_3)[_1778 & 3]) * 7);\n        int param_4 = _1795 + 6;\n        vec4 _1800 = fa_light_texel(param_4);\n        if (((int(_1800.w + 0.5) >> _1761) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1795;\n        vec4 _1815 = fa_light_texel(param_5);\n        int param_6 = _1795 + 1;\n        vec4 _1820 = fa_light_texel(param_6);\n        int param_7 = _1795 + 2;\n        vec4 _1825 = fa_light_texel(param_7);\n        vec3 _1828 = _1815.xyz;\n        float _1833 = dot(_1828, world_pos) + _1815.w;\n        vec3 _1835 = _1820.xyz;\n        float _1840 = dot(_1835, world_pos) + _1820.w;\n        vec3 _1842 = _1825.xyz;\n        float _1847 = dot(_1842, world_pos) + _1825.w;\n        bool _1852 = abs(_1833) > 0.5;\n        bool _1860;\n        if (!_1852)\n        {\n            _1860 = abs(_1840) > 0.5;\n        }\n        else\n        {\n            _1860 = _1852;\n        }\n        bool _1868;\n        if (!_1860)\n        {\n            _1868 = abs(_1847) > 0.5;\n        }\n        else\n        {\n            _1868 = _1860;\n        }\n        if (_1868)\n        {\n            continue;\n        }\n        float _1883 = clamp(dot(geo_normal, normalize(_1842)) * _1800.z, 0.0, 1.0);\n        if (_1883 <= 0.0)\n        {\n            continue;\n        }\n        float _1903 = (clamp((0.5 - abs(_1847)) * 10.0, 0.0, 1.0) * _1883) * _1800.x;\n        vec2 _1911 = vec2(_1833 + 0.5, 0.5 - _1840);\n        vec2 _1921 = vec2(dot(_1828, _1717), dot(_1835, _1717));\n        vec2 _1931 = vec2(dot(_1828, _1720), dot(_1835, _1720));\n        int param_8 = _1795 + 5;\n        vec4 _1936 = fa_light_texel(param_8);\n        int param_9 = _1795 + 3;\n        vec4 _1941 = fa_light_texel(param_9);\n        int param_10 = _1795 + 4;\n        vec4 _1946 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1936.xyz;\n        bool _1956 = _1941.z > _1941.x;\n        if (_1956)\n        {\n            vec4 param_11 = _1941;\n            vec2 param_12 = _1911;\n            vec2 param_13 = _1745;\n            vec2 param_14 = _1921;\n            vec2 param_15 = _1931;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1755 > 0.5) && (_1755 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1982 = fa_dc_to_linear(param_16);\n                vec4 _7717 = tx;\n                _7717.x = _1982.x;\n                _7717.y = _1982.y;\n                _7717.z = _1982.z;\n                tx = _7717;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1903 * tex_a) * _1936.w, 0.0, 1.0)));\n        if (_1946.z > _1946.x)\n        {\n            vec4 param_17 = _1946;\n            vec2 param_18 = _1911;\n            vec2 param_19 = _1745;\n            vec2 param_20 = _1921;\n            vec2 param_21 = _1931;\n            vec4 _2026 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1755 > 1.5)\n            {\n                vec3 param_22 = _2026.xyz;\n                vec3 _2036 = fa_dc_to_srgb(param_22);\n                _2030 = _2036;\n            }\n            else\n            {\n                _2030 = _2026.xyz;\n            }\n            vec3 _2045 = (_2030 * 2.0) - vec3(1.0);\n            vec2 _2050 = _2045.xy * _1800.y;\n            vec3 _2072 = (normalize(_1828) * _2050.x) + (normalize(_1835) * _2050.y);\n            vec3 _2075 = normalize(normal);\n            normal = normalize(mix(_2075, normalize((_2075 * max(_2045.z, 0.0500000007450580596923828125)) + (_2072 - (_2075 * dot(_2075, _2072)))), vec3(clamp(_1903 * (_1956 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3842 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3842;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4488 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4493 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4488 > 0.0005000000237487256526947021484375)\n    {\n        if (_4493)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4488;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4488;\n        }\n    }\n    bool _4544 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4544)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4575 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4575)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4493 || _4544) || _4575)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3862 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3865 = _3862.x;\n    float _3867 = _3862.z;\n    vec2 e = vec2(_3865, _3867);\n    if (_3862.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3867)) * ((_3865 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3865)) * ((_3867 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _6127 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _6132 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _6137 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _6142 = fa_light_texel(param_3);\n    bool _6145 = _6142.z < 0.5;\n    bool _6153;\n    if (!_6145)\n    {\n        _6153 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _6153 = _6145;\n    }\n    if (_6153)\n    {\n        return vec3(0.0);\n    }\n    float _6160 = max(_6127.w, 9.9999997473787516355514526367188e-05);\n    vec3 _6163 = _6132.xyz;\n    vec3 _6167 = _6127.xyz;\n    vec3 _6171 = (fa_world_pos - _6167) / vec3(_6160);\n    vec3 _6180 = min(_6171 + vec3(0.5), (_6163 - vec3(0.5)) - _6171);\n    float _6189 = min(_6180.x, min(_6180.y, _6180.z));\n    if (!(_6189 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6204 = _6163 - vec3(1.0);\n    vec3 _6205 = clamp(_6171, vec3(0.0), _6204);\n    vec3 _6213 = min(floor(_6205), max(_6163 - vec3(2.0), vec3(0.0)));\n    vec3 _6217 = _6205 - _6213;\n    vec3 _6228 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _6160));\n    int _6233 = int(_6137.y + 0.5);\n    float _6238 = 0.3257350027561187744140625 * n.y;\n    float _6242 = 0.3257350027561187744140625 * n.z;\n    float _6246 = 0.3257350027561187744140625 * n.x;\n    float _6253 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _6260 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _6269 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _6276 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _6289 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _6296 = 8 + int(_6142.w);\n    float _6323;\n    float _6336;\n    float _6350;\n    for (int k = 0; k < _6296; k++)\n    {\n        float _6309 = float(k & 1);\n        float _6313 = float((k >> 1) & 1);\n        float _6317 = float((k >> 2) & 1);\n        if (_6309 > 0.5)\n        {\n            _6323 = _6217.x;\n        }\n        else\n        {\n            _6323 = 1.0 - _6217.x;\n        }\n        if (_6313 > 0.5)\n        {\n            _6336 = _6217.y;\n        }\n        else\n        {\n            _6336 = 1.0 - _6217.y;\n        }\n        if (_6317 > 0.5)\n        {\n            _6350 = _6217.z;\n        }\n        else\n        {\n            _6350 = 1.0 - _6217.z;\n        }\n        float _6360 = (_6323 * _6336) * _6350;\n        if (!(_6360 > 0.0))\n        {\n            continue;\n        }\n        vec3 _6373 = min(_6213 + vec3(_6309, _6313, _6317), _6204);\n        int _6393 = int(((_6137.x + _6373.x) + (_6132.x * (_6373.y + (_6132.y * _6373.z)))) + 0.5);\n        vec2 _6408 = vec2(float(_6393 % _6233) * 10.0, 1024.0 + (float(_6393 / _6233) * 11.0));\n        vec2 param_4 = _6408 + vec2(9.5, 10.5);\n        vec4 _6416 = fa_gi_fetch(param_4);\n        bool _6419 = _6416.y < 0.5;\n        bool _6428;\n        if (!_6419)\n        {\n            _6428 = _6416.x > _6142.y;\n        }\n        else\n        {\n            _6428 = _6419;\n        }\n        if (_6428)\n        {\n            continue;\n        }\n        vec3 _6440 = _6228 - (_6167 + (_6373 * _6160));\n        float _6443 = length(_6440);\n        vec3 _6449 = _6440 / vec3(max(_6443, 9.9999997473787516355514526367188e-05));\n        float _6459 = max(9.9999997473787516355514526367188e-05, (dot(-_6449, n) + 1.0) * 0.5);\n        float w = _6360 * (_6459 * _6459);\n        vec3 param_5 = _6449;\n        vec2 param_6 = (_6408 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _6478 = fa_gi_fetch(param_6);\n        float _6485 = _6443 / max(_6137.z, 9.9999997473787516355514526367188e-05);\n        float _6488 = _6478.x;\n        if (_6485 > _6488)\n        {\n            float _6501 = max(_6478.y - (_6488 * _6488), 0.0);\n            float _6506 = _6485 - _6488;\n            float _6515 = _6501 / max(_6501 + (_6506 * _6506), 9.9999999600419720025001879548654e-13);\n            w *= ((_6515 * _6515) * _6515);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _6408 + vec2(0.5, 10.5);\n        vec2 param_8 = _6408 + vec2(1.5, 10.5);\n        vec2 param_9 = _6408 + vec2(2.5, 10.5);\n        vec2 param_10 = _6408 + vec2(3.5, 10.5);\n        vec2 param_11 = _6408 + vec2(4.5, 10.5);\n        vec2 param_12 = _6408 + vec2(5.5, 10.5);\n        vec2 param_13 = _6408 + vec2(6.5, 10.5);\n        vec2 param_14 = _6408 + vec2(7.5, 10.5);\n        vec2 param_15 = _6408 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _6238)) + (fa_gi_fetch(param_9).xyz * _6242)) + (fa_gi_fetch(param_10).xyz * _6246)) + (fa_gi_fetch(param_11).xyz * _6253)) + (fa_gi_fetch(param_12).xyz * _6260)) + (fa_gi_fetch(param_13).xyz * _6269)) + (fa_gi_fetch(param_14).xyz * _6276)) + (fa_gi_fetch(param_15).xyz * _6289)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_6189 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _6641;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _6641 = _6142.x;\n    }\n    else\n    {\n        _6641 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_6137.w * _6641);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _6665 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _6670 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _6675 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _6675) && (k < 8); k++)\n    {\n        int param = _6670 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _6665;\n        vec3 _6700 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _6705 = param_3 * left;\n        acc += (_6700 * _6705);\n        left -= _6705;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _6734 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _6734;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _6776 = vec4(fa_world_pos, 1.0);\n        vec2 _6795 = vec2(dot(fa_mesh_fs_params[26], _6776), dot(fa_mesh_fs_params[27], _6776)) / vec2(max(dot(fa_mesh_fs_params[28], _6776), 9.9999997473787516355514526367188e-05));\n        float _6804;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6804 = (_6795.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6804 = 0.5 - (_6795.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_6795.x * 0.5) + 0.5, _6804) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4675 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4683 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4686 = int(_4675);\n    int _4689 = int(_4683);\n    float _4699 = _4683 - float(_4689);\n    int _4754 = (_4686 * 9) + _4689;\n    int _4774 = ((_4686 + 1) * 9) + _4689;\n    return mix(mix(_4750[_4754], _4750[_4754 + 1], _4699), mix(_4750[_4774], _4750[_4774 + 1], _4699), _4675 - float(_4686));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _7488 = false;\n    float _7489 = 1.0;\n    float _7490 = 1.0;\n    float _7491 = 1.0;\n    float _7492 = 0.0;\n    float _7493 = 0.0;\n    float _7494 = 0.0;\n    float _7495 = 0.0;\n    float _7497 = 1.0;\n    bool _7498 = false;\n    vec3 _7499 = vec3(0.0);\n    float _7500 = 1.0;\n    float _7501 = 1.0;\n    float _7502 = 1.0;\n    float _7503 = 0.0;\n    float _7504 = 0.0;\n    vec3 _7505 = vec3(1.0, 0.0, 0.0);\n    vec3 _7506 = vec3(0.0, 0.0, 1.0);\n    float _7507 = 1.0;\n    float _7508 = 1.0;\n    float _4824 = clamp(s.specular, 0.0, 1.0);\n    float _4828 = clamp(s.ior, 1.0, 3.0);\n    bool _4833 = (_4824 != 1.0) || (_4828 != 1.5);\n    bool _4842;\n    if (!_4833)\n    {\n        _4842 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4842 = _4833;\n    }\n    if (_4842)\n    {\n        float _4850 = (_4828 - 1.0) / (_4828 + 1.0);\n        f0 = mix(min(vec3(_4850 * _4850) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4824, s.albedo, vec3(metallic));\n        _7489 = mix(_4824, 1.0, metallic);\n        _7488 = true;\n    }\n    float _4877 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4877 > 0.0)\n    {\n        float _4885 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _7492 = _4877;\n        _7493 = _4885;\n        float _4892 = _4885 * _4885;\n        _7494 = _4892;\n        _7495 = _4892 * _4892;\n        float _4904 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _7497 = _4904;\n        _7490 = 1.0 - (_4877 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4904, 0.0, 1.0), 5.0))));\n        _7488 = true;\n    }\n    vec3 _4923 = max(s.sheen_color, vec3(0.0));\n    float _4932 = max(_4923.x, max(_4923.y, _4923.z));\n    if (_4932 > 0.0)\n    {\n        float _4940 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _7498 = true;\n        _7499 = _4923;\n        _7500 = _4940;\n        _7501 = _4940 * _4940;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4940;\n        float _4957 = fa_sheen_albedo(param, param_1);\n        _7503 = _4957;\n        _7502 = 1.0 - min(_4932 * _4957, 1.0);\n        _7488 = true;\n    }\n    _7491 = _7490 * _7502;\n    float _4976 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4976 != 0.0)\n    {\n        vec3 _4991 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _4991;\n        if (dot(_4991, _4991) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5003 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5003.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5003.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5003.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5007 = t;\n        vec3 _5008 = normalize(_5007);\n        t = _5008;\n        vec3 _5033 = normalize((_5008 * cos(s.anisotropy_rotation)) + ((cross(n, _5008) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _7505 = _5033;\n        _7506 = cross(n, _5033);\n        float _5043 = roughness * roughness;\n        float _5049 = mix(_5043, 1.0, _4976 * _4976);\n        bool _5051 = _4976 > 0.0;\n        _7507 = _5051 ? _5049 : _5043;\n        _7508 = _5051 ? _5043 : _5049;\n        _7504 = _4976;\n        _7488 = true;\n    }\n    return FaLayers(_7488, _7489, _7490, _7491, _7492, _7493, _7494, _7495, i.world_normal, _7497, _7498, _7499, _7500, _7501, _7502, _7503, _7504, _7505, _7506, _7507, _7508);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4639 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4642 = _4639.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4642 * _4642, exp2((-9.27999973297119140625) * ndv)) * _4642) + _4639.y)) + _4639.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4082 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4089 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4096 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4102 = dot(bx.xyz, d);\n    float _4106 = dot(by.xyz, d);\n    float _4110 = dot(bz.xyz, d);\n    float _4116;\n    if (_4102 > 9.9999999747524270787835121154785e-07)\n    {\n        _4116 = (1.0 - _4082) / _4102;\n    }\n    else\n    {\n        float _4130;\n        if (_4102 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4130 = ((-1.0) - _4082) / _4102;\n        }\n        else\n        {\n            _4130 = 1000000015047466219876688855040.0;\n        }\n        _4116 = _4130;\n    }\n    float tx = _4116;\n    float _4147;\n    if (_4106 > 9.9999999747524270787835121154785e-07)\n    {\n        _4147 = (1.0 - _4089) / _4106;\n    }\n    else\n    {\n        float _4160;\n        if (_4106 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4160 = ((-1.0) - _4089) / _4106;\n        }\n        else\n        {\n            _4160 = 1000000015047466219876688855040.0;\n        }\n        _4147 = _4160;\n    }\n    float ty = _4147;\n    float _4176;\n    if (_4110 > 9.9999999747524270787835121154785e-07)\n    {\n        _4176 = (1.0 - _4096) / _4110;\n    }\n    else\n    {\n        float _4189;\n        if (_4110 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4189 = ((-1.0) - _4096) / _4110;\n        }\n        else\n        {\n            _4189 = 1000000015047466219876688855040.0;\n        }\n        _4176 = _4189;\n    }\n    float _4201 = tx;\n    float _4204 = (_4201 > 0.0) ? _4201 : 1000000015047466219876688855040.0;\n    tx = _4204;\n    float _4205 = ty;\n    float _4208 = (_4205 > 0.0) ? _4205 : 1000000015047466219876688855040.0;\n    ty = _4208;\n    float _4218 = min(_4204, min(_4208, (_4176 > 0.0) ? _4176 : 1000000015047466219876688855040.0));\n    if (_4218 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4234 = (fa_world_pos + (d * _4218)) - posw.xyz;\n    vec3 _4239;\n    if (dot(_4234, _4234) > 1.0000000133514319600180897396058e-10)\n    {\n        _4239 = normalize(_4234);\n    }\n    else\n    {\n        _4239 = d;\n    }\n    return _4239;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3914;\n    if (lv == 0)\n    {\n        _3914 = 0.0;\n    }\n    else\n    {\n        _3914 = res + 2.0;\n    }\n    float _3924;\n    if (lv == 0)\n    {\n        _3924 = 0.0;\n    }\n    else\n    {\n        _3924 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3914, _3924)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3970;\n    if (res > 64.5)\n    {\n        _3970 = 5.0;\n    }\n    else\n    {\n        _3970 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3985 = clamp(rough, 0.0, 1.0) * (_3970 - 1.0);\n    int _3992 = int(min(floor(_3985), _3970 - 2.0));\n    float _3997 = _3985 - float(_3992);\n    vec3 param = d;\n    vec2 _4001 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _3992;\n    vec2 param_4 = _4001;\n    vec3 _4011 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_3997 < 0.00200000009499490261077880859375)\n    {\n        return _4011;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _3992 + 1;\n    vec2 param_8 = _4001;\n    return mix(_4011, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_3997));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4257 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4261 = _4257 > 0.0005000000237487256526947021484375;\n    bool _4268;\n    if (_4261)\n    {\n        _4268 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4268 = _4261;\n    }\n    if (_4268)\n    {\n        float _4274 = rough * rough;\n        float _4305 = 0.60000002384185791015625 * _4274;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4274)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4305, 0.0500000007450580596923828125 + _4305, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4274 * 0.60000002384185791015625)) * _4257;\n    }\n    vec4 _4369;\n    vec4 _4390;\n    vec4 _4404;\n    vec4 _4418;\n    vec4 _4432;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4257;\n        bool _4359;\n        if (_4261)\n        {\n            _4359 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4359 = _4261;\n        }\n        bool run = _4359;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4369 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4369 = fa_mesh_fs_params[47];\n            }\n            origin = _4369.xy;\n            res = _4369.z;\n            wgt = _4369.w;\n            run = _4369.w > 0.0;\n            if (t == 1)\n            {\n                _4390 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4390 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4404 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4404 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4418 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4418 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4432 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4432 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4390;\n                vec4 param_2 = _4404;\n                vec4 param_3 = _4418;\n                vec4 param_4 = _4432;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _5084;\n        if (L.aniso >= 0.0)\n        {\n            _5084 = L.b;\n        }\n        else\n        {\n            _5084 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_5084, v), _5084), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5115 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5115.x) + (vec3(L.f90) * _5115.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5185 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5185.x) + _5185.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5236 = clamp(s.metallic, 0.0, 1.0);\n    float _5240 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _5251 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _5251;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _5236;\n    float param_5 = _5240;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_5236));\n    FaLayers _5268 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5268;\n    vec3 param_8 = _5251;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _5240;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5545;\n    if (fa_lm.z > 0.5)\n    {\n        _5545 = 0.0;\n    }\n    else\n    {\n        _5545 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5556 = _5545 < 1.0;\n    bool _5562;\n    if (_5556)\n    {\n        int param = li;\n        _5562 = fa_light_baked(param);\n    }\n    else\n    {\n        _5562 = _5556;\n    }\n    return _5562 ? _5545 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _678 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _691 = (c - (ru * hx)) - p;\n        vec3 _697 = ru * (2.0 * hx);\n        float _703 = max(dot(_697, _697), 9.9999999392252902907785028219223e-09);\n        float _707 = dot(_691, _697);\n        float t = clamp((-_707) / _703, 0.0, 1.0);\n        if (_678)\n        {\n            float _722 = dot(r, _697);\n            float _728 = _703 - (_722 * _722);\n            if (abs(_728) > (9.9999997473787516355514526367188e-06 * _703))\n            {\n                t = clamp(((dot(r, _691) * _722) - _707) / _728, 0.0, 1.0);\n            }\n        }\n        return (p + _691) + (_697 * t);\n    }\n    vec3 q = p;\n    float _760 = dot(r, axis);\n    bool _768;\n    if (_678)\n    {\n        _768 = abs(_760) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _768 = _678;\n    }\n    if (_768)\n    {\n        float _778 = dot(c - p, axis) / _760;\n        if (_778 > 0.0)\n        {\n            q = p + (r * _778);\n        }\n    }\n    vec3 _791 = q - c;\n    vec2 xy = vec2(dot(_791, ru), dot(_791, uu));\n    if (shape > 0.5)\n    {\n        float _806 = length(xy);\n        if (_806 > hx)\n        {\n            xy *= (hx / _806);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _598 = dot(d, right);\n    float _602 = dot(d, up);\n    float _613;\n    if (((_598 * _598) + (_602 * _602)) > 1.0000000133514319600180897396058e-10)\n    {\n        _613 = atan(_602, _598) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _613 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_613 - floor(_613)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _449 = abs(d);\n    float _451 = _449.x;\n    float _453 = _449.y;\n    bool _454 = _451 >= _453;\n    bool _462;\n    if (_454)\n    {\n        _462 = _451 >= _449.z;\n    }\n    else\n    {\n        _462 = _454;\n    }\n    int _463;\n    if (_462)\n    {\n        _463 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _477;\n        if (_453 >= _449.z)\n        {\n            _477 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _477 = (d.z > 0.0) ? 4 : 5;\n        }\n        _463 = _477;\n    }\n    return _463;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _844 = fa_light_base(param);\n    bool _848 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _844;\n    vec4 _852 = fa_light_texel(param_1);\n    int param_2 = _844 + 1;\n    vec4 _857 = fa_light_texel(param_2);\n    float _860 = _857.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _872 = _848 && (_860 > 2.5);\n    fa_light_is_area = _872;\n    bool _874 = _860 < 0.5;\n    vec3 l;\n    if (_874)\n    {\n        l = normalize(_852.xyz);\n        if (_848)\n        {\n            int param_3 = _844 + 6;\n            vec4 _888 = fa_light_texel(param_3);\n            if (_888.z > 0.5)\n            {\n                int param_4 = _844 + 4;\n                vec4 _898 = fa_light_texel(param_4);\n                int param_5 = _844 + 5;\n                vec4 _903 = fa_light_texel(param_5);\n                vec2 param_6 = _888.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _898.xyz) * _898.w, (-dot(world_pos, _903.xyz)) * _903.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _933 = _852.xyz;\n        vec3 _935 = _933 - world_pos;\n        vec3 to_light = _935;\n        float _938 = length(_935);\n        float reach = _938;\n        bool front = true;\n        if (_872)\n        {\n            int param_8 = _844 + 7;\n            reach = max(_938 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _844 + 4;\n            vec4 _962 = fa_light_texel(param_9);\n            int param_10 = _844 + 5;\n            vec4 _967 = fa_light_texel(param_10);\n            int param_11 = _844 + 6;\n            vec4 _972 = fa_light_texel(param_11);\n            float _973 = _972.w;\n            int param_12 = _844 + 2;\n            vec3 _980 = normalize(fa_light_texel(param_12).xyz);\n            bool _982 = _973 > 1.5;\n            bool _990;\n            if (!_982)\n            {\n                _990 = dot(_980, to_light) < 0.0;\n            }\n            else\n            {\n                _990 = _982;\n            }\n            front = _990;\n            vec3 r = vec3(0.0);\n            vec3 _999 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1003 = dot(n, n) > 0.5;\n            bool _1011;\n            if (_1003)\n            {\n                _1011 = dot(_999, _999) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1011 = _1003;\n            }\n            if (_1011)\n            {\n                r = reflect(-normalize(_999), normalize(n));\n            }\n            vec3 param_13 = _933;\n            vec3 param_14 = _980;\n            vec3 param_15 = _962.xyz;\n            vec3 param_16 = _967.xyz;\n            float param_17 = _962.w;\n            float param_18 = _967.w;\n            float param_19 = _973;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1047 = length(to_light);\n        dist = _1047;\n        l = to_light / vec3(max(_1047, 9.9999997473787516355514526367188e-05));\n        float _1061 = reach / max(_852.w, 0.001000000047497451305389404296875);\n        float _1067 = clamp(1.0 - (_1061 * _1061), 0.0, 1.0);\n        float _1069;\n        if (front)\n        {\n            _1069 = _1067 * _1067;\n        }\n        else\n        {\n            _1069 = 0.0;\n        }\n        atten = _1069;\n        bool _1080 = _860 < 2.5;\n        if ((_860 > 1.5) && _1080)\n        {\n            int param_22 = _844 + 2;\n            vec4 _1088 = fa_light_texel(param_22);\n            float _1098 = _1088.w;\n            int param_23 = _844 + 3;\n            vec4 _1103 = fa_light_texel(param_23);\n            float _1104 = _1103.x;\n            float cos_inner = _1104;\n            if (_1104 > 1.5)\n            {\n                cos_inner = mix(_1098, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1098, cos_inner, dot(-l, normalize(_1088.xyz)));\n        }\n        if (_848 && (_860 < 1.5))\n        {\n            int param_24 = _844 + 6;\n            vec4 _1128 = fa_light_texel(param_24);\n            if (_1128.z > 0.5)\n            {\n                vec3 _1136 = -to_light;\n                int param_25 = _844 + 4;\n                int param_26 = _844 + 5;\n                vec3 _1150 = fa_light_texel(param_25).xyz;\n                vec3 _1154 = fa_light_texel(param_26).xyz;\n                vec3 _1163 = vec3(dot(_1136, _1150), dot(_1136, _1154), dot(_1136, cross(_1150, _1154)));\n                vec3 param_27 = _1163;\n                int _1167 = fa_cube_face(param_27);\n                int param_28 = _1167;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1194 = vec2(dot(_1163, cross(param_29, param_30)), dot(_1163, param_30)) / vec2(max(dot(_1163, param_29), 9.9999997473787516355514526367188e-05));\n                int _1198 = _1167 / 3;\n                vec2 param_31 = _1128.xy + (vec2(float(_1167 - (_1198 * 3)), float(_1198)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1194.x), 0.5 - (0.5 * _1194.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _844 + 7;\n            vec4 _1228 = fa_light_texel(param_33);\n            if (_1228.z > 0.5)\n            {\n                int param_34 = _844 + 2;\n                int param_35 = _844 + 4;\n                int param_36 = _844 + 5;\n                vec2 param_37 = _1228.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_848 && _1080)\n            {\n                int param_42 = _844 + 6;\n                vec4 _1275 = fa_light_texel(param_42);\n                int param_43 = _844 + 7;\n                vec4 _1280 = fa_light_texel(param_43);\n                bool _1283 = _1275.z > 0.5;\n                bool _1290;\n                if (!_1283)\n                {\n                    _1290 = _1280.z > 0.5;\n                }\n                else\n                {\n                    _1290 = _1283;\n                }\n                if (_1290)\n                {\n                    int param_44 = _844 + 2;\n                    vec4 _1297 = fa_light_texel(param_44);\n                    vec3 _1301 = normalize(_1297.xyz);\n                    int param_45 = _844 + 4;\n                    vec4 _1306 = fa_light_texel(param_45);\n                    int param_46 = _844 + 5;\n                    vec4 _1311 = fa_light_texel(param_46);\n                    if (_1283)\n                    {\n                        vec3 _1319 = -to_light;\n                        float _1326 = _1297.w;\n                        float _1342 = 0.5 / max(dot(_1319, _1301) * (sqrt(max(1.0 - (_1326 * _1326), 0.0)) / max(_1326, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1275.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1319, _1306.xyz) * _1342), 0.5 - (dot(_1319, _1311.xyz) * _1342));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1280.z > 0.5)\n                    {\n                        vec2 param_49 = _1280.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1301;\n                        vec3 param_52 = _1306.xyz;\n                        vec3 param_53 = _1311.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _7476 = _857.xyz * atten;\n    if (_848)\n    {\n        _7476 *= fa_light_tint;\n    }\n    int _1410;\n    if (_874)\n    {\n        _1410 = 0;\n    }\n    else\n    {\n        _1410 = ((_860 > 1.5) && (_860 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _7476, atten, 1.0, dist, _1410);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3384 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3387 = _3384.w > 0.5;\n    bool _3397;\n    if (_3387)\n    {\n        _3397 = abs(d - _3384.x) <= tol;\n    }\n    else\n    {\n        _3397 = _3387;\n    }\n    if (_3397)\n    {\n        best = min(best, mod(floor(_3384.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2199 = fa_shadow_depth(param, param_1);\n    float _2203;\n    if (conv.x < 0.5)\n    {\n        _2203 = _2199;\n    }\n    else\n    {\n        _2203 = (conv.y * conv.z) / (conv.z - (_2199 * (conv.z - conv.y)));\n    }\n    return _2203;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2249 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2255 = vec2(cos(_2249), sin(_2249));\n    vec2 dir = _2255;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2264;\n        if (k < 0.0)\n        {\n            _2264 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2264 = k;\n        }\n        float _2283 = clamp((_2264 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2302 = sqrt((float(i) + 0.5) * 0.0625) * _2283;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2302));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2316 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2316 < (zr - (_2302 * plane)))\n            {\n                sum += _2316;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2344 = sum / cnt;\n        float _2354;\n        if (k < 0.0)\n        {\n            _2354 = (-k) / max(_2344, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2354 = k;\n        }\n        radius = clamp(((max(zr - _2344, 0.0) * unit) * _2354) / texel_m, 1.5, 16.0);\n        dir = _2255;\n    }\n    float lit = 0.0;\n    int _2380 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2380; i_1++)\n    {\n        float _2399 = sqrt((float(i_1) + 0.5) / float(_2380)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2399));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2399 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2380);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2604 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2611;\n    if (!_2604)\n    {\n        _2611 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2611 = _2604;\n    }\n    if (_2611)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2624 = fa_light_texel(param);\n    float _2625 = _2624.x;\n    if (_2625 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2634 = int(_2625 + 0.5);\n    int param_1 = _2634;\n    vec4 _2638 = fa_light_texel(param_1);\n    int param_2 = _2634 + 1;\n    vec4 _2643 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2646 = _2638.y;\n    if (_2646 > 0.0)\n    {\n        float _2663 = 1.0 - smoothstep(0.75 * _2646, _2646, length(world - fa_shadows[27].xyz));\n        fade = _2663;\n        if (_2663 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2638.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2687 = (_2634 + 2) + (face * 6);\n    int param_4 = _2687;\n    int param_5 = _2687 + 1;\n    int param_6 = _2687 + 3;\n    vec4 _2701 = fa_light_texel(param_6);\n    int param_7 = _2687 + 4;\n    vec4 _2706 = fa_light_texel(param_7);\n    int param_8 = _2687 + 5;\n    vec4 _2711 = fa_light_texel(param_8);\n    float _2723 = _2711.x * max(dot(_2701, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2728 = clamp(dot(n, l), 0.0, 1.0);\n    float _2751 = clamp(dot(n, _2701.xyz), -1.0, 1.0);\n    float _2770 = min(sqrt(1.0 - (_2751 * _2751)) / max(abs(dot(n, world - lpos)) / max(dot(_2701, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2773 = _2643.y;\n    float _2775;\n    if (_2773 > 0.0)\n    {\n        _2775 = _2773;\n    }\n    else\n    {\n        _2775 = 1.5 * _2723;\n    }\n    vec4 _2795 = vec4(world + (n * (_2775 * sqrt(1.0 - (_2728 * _2728)))), 1.0);\n    float _2799 = dot(_2701, _2795);\n    float _2802 = _2711.y;\n    if (_2799 < _2802)\n    {\n        return 1.0;\n    }\n    vec2 _2817 = vec2(dot(fa_light_texel(param_4), _2795), dot(fa_light_texel(param_5), _2795)) / vec2(_2799);\n    float _2819 = _2817.x;\n    bool _2822 = _2819 < _2706.x;\n    bool _2831;\n    if (!_2822)\n    {\n        _2831 = _2819 > _2706.z;\n    }\n    else\n    {\n        _2831 = _2822;\n    }\n    bool _2840;\n    if (!_2831)\n    {\n        _2840 = _2817.y < _2706.y;\n    }\n    else\n    {\n        _2840 = _2831;\n    }\n    bool _2849;\n    if (!_2840)\n    {\n        _2849 = _2817.y > _2706.w;\n    }\n    else\n    {\n        _2849 = _2840;\n    }\n    if (_2849)\n    {\n        return 1.0;\n    }\n    float _2855 = _2643.x;\n    float _2857;\n    if (_2855 > 0.0)\n    {\n        _2857 = _2855;\n    }\n    else\n    {\n        _2857 = 1.5 * _2723;\n    }\n    vec2 param_9 = _2817;\n    vec4 param_10 = _2706;\n    float param_11 = _2799 - (_2857 * (1.0 + (0.5 * _2770)));\n    float param_12 = _2723;\n    float param_13 = 1.0;\n    float param_14 = _2711.z * 0.25;\n    float param_15 = (_2723 * min(_2770, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2802, _2711.z);\n    int param_17 = int(_2638.z + 0.5);\n    float param_18 = _2638.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3417 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3423;\n    if (_3417)\n    {\n        _3423 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3423 = _3417;\n    }\n    bool _3429;\n    if (_3423)\n    {\n        _3429 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3429 = _3423;\n    }\n    if (_3429)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3441 = fa_light_texel(param);\n        float _3442 = _3441.z;\n        if (_3442 > 0.5)\n        {\n            traced = true;\n            float _3455 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3461 = ((0.00200000009499490261077880859375 * _3455) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3467 = vec4(world, 1.0);\n            float _3472 = dot(fa_mesh_fs_params[28], _3467);\n            if (_3472 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3489 = vec2(dot(fa_mesh_fs_params[26], _3467), dot(fa_mesh_fs_params[27], _3467)) / vec2(_3472);\n                float _3494 = (_3489.x * 0.5) + 0.5;\n                float _3498;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3498 = (_3489.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3498 = 0.5 - (_3489.y * 0.5);\n                }\n                bool _3514 = _3494 >= 0.0;\n                bool _3520;\n                if (_3514)\n                {\n                    _3520 = _3494 < 1.0;\n                }\n                else\n                {\n                    _3520 = _3514;\n                }\n                bool _3526;\n                if (_3520)\n                {\n                    _3526 = _3498 >= 0.0;\n                }\n                else\n                {\n                    _3526 = _3520;\n                }\n                bool _3532;\n                if (_3526)\n                {\n                    _3532 = _3498 < 1.0;\n                }\n                else\n                {\n                    _3532 = _3526;\n                }\n                if (_3532)\n                {\n                    ivec2 _3539 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3550 = clamp(ivec2(vec2(_3494, _3498) * fa_mesh_fs_params[24].zw), ivec2(0), _3539 - ivec2(1));\n                    float _3554;\n                    if (_3442 < 1.5)\n                    {\n                        _3554 = 1.0;\n                    }\n                    else\n                    {\n                        _3554 = (_3442 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3569 = texelFetch(fa_screen_tex_fa_shadow_smp, _3550, 0);\n                    bool _3572 = _3569.w > 0.5;\n                    bool _3582;\n                    if (_3572)\n                    {\n                        _3582 = abs(_3455 - _3569.x) <= _3461;\n                    }\n                    else\n                    {\n                        _3582 = _3572;\n                    }\n                    if (_3582)\n                    {\n                        best = mod(floor(_3569.z / _3554), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3550 + ivec2(-1);\n                        ivec2 param_2 = _3539;\n                        float param_3 = _3455;\n                        float param_4 = _3461;\n                        float param_5 = _3554;\n                        float param_6 = best;\n                        float _3608 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3608;\n                        ivec2 param_7 = _3550 + ivec2(0, -1);\n                        ivec2 param_8 = _3539;\n                        float param_9 = _3455;\n                        float param_10 = _3461;\n                        float param_11 = _3554;\n                        float param_12 = _3608;\n                        float _3623 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3623;\n                        ivec2 param_13 = _3550 + ivec2(1, -1);\n                        ivec2 param_14 = _3539;\n                        float param_15 = _3455;\n                        float param_16 = _3461;\n                        float param_17 = _3554;\n                        float param_18 = _3623;\n                        float _3638 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3638;\n                        ivec2 param_19 = _3550 + ivec2(-1, 0);\n                        ivec2 param_20 = _3539;\n                        float param_21 = _3455;\n                        float param_22 = _3461;\n                        float param_23 = _3554;\n                        float param_24 = _3638;\n                        float _3653 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3653;\n                        ivec2 param_25 = _3550 + ivec2(1, 0);\n                        ivec2 param_26 = _3539;\n                        float param_27 = _3455;\n                        float param_28 = _3461;\n                        float param_29 = _3554;\n                        float param_30 = _3653;\n                        float _3668 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3668;\n                        ivec2 param_31 = _3550 + ivec2(-1, 1);\n                        ivec2 param_32 = _3539;\n                        float param_33 = _3455;\n                        float param_34 = _3461;\n                        float param_35 = _3554;\n                        float param_36 = _3668;\n                        float _3683 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3683;\n                        ivec2 param_37 = _3550 + ivec2(0, 1);\n                        ivec2 param_38 = _3539;\n                        float param_39 = _3455;\n                        float param_40 = _3461;\n                        float param_41 = _3554;\n                        float param_42 = _3683;\n                        float _3698 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3698;\n                        ivec2 param_43 = _3550 + ivec2(1);\n                        ivec2 param_44 = _3539;\n                        float param_45 = _3455;\n                        float param_46 = _3461;\n                        float param_47 = _3554;\n                        float param_48 = _3698;\n                        float _3713 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3713;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3716 = !traced;\n    bool _3723;\n    if (!_3716)\n    {\n        _3723 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3723 = _3716;\n    }\n    if (_3723)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2142;\n    if (i == 0)\n    {\n        _2142 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2158;\n        if (i == 1)\n        {\n            _2158 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2166;\n            if (i == 2)\n            {\n                _2166 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2166 = fa_shadows[24].w;\n            }\n            _2158 = _2166;\n        }\n        _2142 = _2158;\n    }\n    return _2142;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2445 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2450 = clamp(dot(n, l), 0.0, 1.0);\n    float _2456 = sqrt(1.0 - (_2450 * _2450));\n    float _2464 = min(_2456 / max(_2450, 0.20000000298023223876953125), 4.0);\n    float _2469;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2469 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2469 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2494 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2469 * _2456)), 1.0);\n    float _2501 = _2494.x;\n    bool _2504 = _2501 < fa_shadows[ci * 1 + 16].x;\n    bool _2513;\n    if (!_2504)\n    {\n        _2513 = _2501 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2513 = _2504;\n    }\n    bool _2522;\n    if (!_2513)\n    {\n        _2522 = _2494.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2522 = _2513;\n    }\n    bool _2531;\n    if (!_2522)\n    {\n        _2531 = _2494.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2531 = _2522;\n    }\n    bool _2538;\n    if (!_2531)\n    {\n        _2538 = _2494.z > 1.0;\n    }\n    else\n    {\n        _2538 = _2531;\n    }\n    if (_2538)\n    {\n        return -1.0;\n    }\n    float _2546;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2546 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2546 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2494.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2494.z - ((_2546 * (1.0 + (0.5 * _2464))) / _2445);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2445;\n    float param_5 = _2445 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2464, 3.0)) * 0.5) / _2445;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2924 = int(fa_shadows[25].x + 0.5);\n    if (_2924 < 1)\n    {\n        return 1.0;\n    }\n    float _2939 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2924 - 1;\n    if (_2939 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2951 = _2924 > 1;\n    bool _2958;\n    if (_2951)\n    {\n        _2958 = _2939 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2958 = _2951;\n    }\n    if (_2958)\n    {\n        ci = 1;\n    }\n    bool _2962 = _2924 > 2;\n    bool _2969;\n    if (_2962)\n    {\n        _2969 = _2939 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2969 = _2962;\n    }\n    if (_2969)\n    {\n        ci = 2;\n    }\n    bool _2973 = _2924 > 3;\n    bool _2980;\n    if (_2973)\n    {\n        _2980 = _2939 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2980 = _2973;\n    }\n    if (_2980)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2991 = min(_2924, 4);\n    float _3032;\n    for (int c = ci; c < _2991; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3011 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3011;\n            break;\n        }\n        if (_3011 < 0.0)\n        {\n            continue;\n        }\n        s = _3011;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3032 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3032 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3051 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3032, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2939 - (fa_shadow_split_at(param_7) - _3051)) / _3051, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3083;\n        if ((ci + 1) < _2924)\n        {\n            _3083 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3083 = 1.0;\n        }\n        s = mix(s, _3083, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3191 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3197;\n    if (_3191)\n    {\n        _3197 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3197 = _3191;\n    }\n    if (_3197)\n    {\n        float _3211 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3219 = vec4(fa_world_pos, 1.0);\n        float _3225 = dot(fa_mesh_fs_params[28], _3219);\n        if (_3225 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3244 = vec2(dot(fa_mesh_fs_params[26], _3219), dot(fa_mesh_fs_params[27], _3219)) / vec2(_3225);\n            float _3249 = (_3244.x * 0.5) + 0.5;\n            float _3253;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3253 = (_3244.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3253 = 0.5 - (_3244.y * 0.5);\n            }\n            bool _3269 = _3249 >= 0.0;\n            bool _3275;\n            if (_3269)\n            {\n                _3275 = _3249 < 1.0;\n            }\n            else\n            {\n                _3275 = _3269;\n            }\n            bool _3281;\n            if (_3275)\n            {\n                _3281 = _3253 >= 0.0;\n            }\n            else\n            {\n                _3281 = _3275;\n            }\n            bool _3287;\n            if (_3281)\n            {\n                _3287 = _3253 < 1.0;\n            }\n            else\n            {\n                _3287 = _3281;\n            }\n            if (_3287)\n            {\n                vec4 _3312 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3249, _3253) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3315 = _3312.w > 0.5;\n                bool _3331;\n                if (_3315)\n                {\n                    _3331 = abs(_3211 - _3312.x) <= (((0.00200000009499490261077880859375 * _3211) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3331 = _3315;\n                }\n                if (_3331)\n                {\n                    rt_hit = true;\n                    rt_vis = _3312.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3338 = !rt_hit;\n    bool _3345;\n    if (!_3338)\n    {\n        _3345 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3345 = _3338;\n    }\n    if (_3345)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3361;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3361 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3361 = rt_vis;\n        }\n        return _3361;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5289 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5296;\n    if (!_5289)\n    {\n        _5296 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5296 = _5289;\n    }\n    if (_5296)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5309 = fa_light_texel(param);\n    float _5310 = _5309.y;\n    float len = _5310;\n    if (_5310 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5322 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5331 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5322);\n    if (_5331 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5337 = len;\n    float _5340 = min(_5337, 0.89999997615814208984375 * dist);\n    len = _5340;\n    float _5345 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5322);\n    float _5350 = _5345 + (0.5 * _5340);\n    vec3 _5356 = world + (gn * _5345);\n    float _5358 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5419;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5373 = (float(k) + _5358) * 0.083333335816860198974609375;\n        vec3 _5381 = _5356 + (l * (_5373 * len));\n        vec4 _5387 = vec4(_5381, 1.0);\n        float _5392 = dot(fa_mesh_fs_params[28], _5387);\n        if (_5392 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5410 = vec2(dot(fa_mesh_fs_params[26], _5387), dot(fa_mesh_fs_params[27], _5387)) / vec2(_5392);\n        float _5414 = _5410.x * 0.5;\n        float _5415 = _5414 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5419 = (_5410.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5419 = 0.5 - (_5410.y * 0.5);\n        }\n        bool _5435 = _5415 < 0.0;\n        bool _5442;\n        if (!_5435)\n        {\n            _5442 = _5415 >= 1.0;\n        }\n        else\n        {\n            _5442 = _5435;\n        }\n        bool _5449;\n        if (!_5442)\n        {\n            _5449 = _5419 < 0.0;\n        }\n        else\n        {\n            _5449 = _5442;\n        }\n        bool _5456;\n        if (!_5449)\n        {\n            _5456 = _5419 >= 1.0;\n        }\n        else\n        {\n            _5456 = _5449;\n        }\n        if (_5456)\n        {\n            break;\n        }\n        vec4 _5480 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5415, _5419) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5480.w < 0.5)\n        {\n            continue;\n        }\n        float _5498 = (dot(fa_mesh_fs_params[29].xyz, _5381) + fa_mesh_fs_params[29].w) - _5480.x;\n        if ((_5498 > _5345) && (_5498 < _5350))\n        {\n            occ = max(occ, (1.0 - (_5373 * _5373)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5415, 0.5 - _5414), min(_5419, 1.0 - _5419))));\n        }\n    }\n    return 1.0 - (occ * _5331);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5630 = fa_baked_keep(param);\n    if (_5630 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5656 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _7609 = _5656.color;\n    float _7610 = _5656.attenuation;\n    float _7611 = _5656.shadow;\n    bool _5659 = _5656.type == 0;\n    if (_5659 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5656.direction;\n        float _5670 = fa_shadow_factor(param_5, param_6);\n        _7611 = _5670;\n        _7609 *= _5670;\n    }\n    else\n    {\n        bool _5681 = _5656.type != 0;\n        bool _5687;\n        if (_5681)\n        {\n            _5687 = _7610 > 0.0;\n        }\n        else\n        {\n            _5687 = _5681;\n        }\n        if (_5687)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5656.direction;\n            float _5706 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _7611 = _5706;\n            _7609 *= _5706;\n        }\n    }\n    bool _5716 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5722;\n    if (_5716)\n    {\n        _5722 = _7610 > 0.0;\n    }\n    else\n    {\n        _5722 = _5716;\n    }\n    if (_5722)\n    {\n        float _5729;\n        if (_5659)\n        {\n            _5729 = 1000000000.0;\n        }\n        else\n        {\n            _5729 = _5656._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5656.direction;\n        float param_18 = _5729;\n        float _5747 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _7611 *= _5747;\n        _7609 *= _5747;\n    }\n    float _5760 = _7610;\n    float _5761 = _5760 * _5630;\n    _7610 = _5761;\n    vec3 _5765 = _7609;\n    vec3 _5766 = _5765 * _5630;\n    _7609 = _5766;\n    return LightSample(_5656.direction, _5766, _5761, _7611, _5656._distance, _5656.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3111 = int(fa_shadows[25].x + 0.5);\n    float _3121 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3126 = _3111 > 0;\n    bool _3135;\n    if (_3126)\n    {\n        int param = _3111 - 1;\n        _3135 = _3121 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3135 = _3126;\n    }\n    if (_3135)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3141 = _3111 > 1;\n        bool _3148;\n        if (_3141)\n        {\n            _3148 = _3121 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3148 = _3141;\n        }\n        if (_3148)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3154 = _3111 > 2;\n        bool _3161;\n        if (_3154)\n        {\n            _3161 = _3121 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3161 = _3154;\n        }\n        if (_3161)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3167 = _3111 > 3;\n        bool _3174;\n        if (_3167)\n        {\n            _3174 = _3121 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3174 = _3167;\n        }\n        if (_3174)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _7294 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7294 = -_7294;\n    }\n    vec3 _6917 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _7294, fa_world_tangent, fa_uv, fa_vertex_color, _6917, gl_FrontFacing);\n    Surface _6925 = fa_standard_surface(param_1);\n    vec3 _7333 = _6925.albedo;\n    float _7334 = _6925.alpha;\n    vec3 _7335 = _6925.normal;\n    float _7336 = _6925.metallic;\n    float _7337 = _6925.roughness;\n    float _7338 = _6925.occlusion;\n    vec3 _7339 = _6925.emission;\n    float _7340 = _6925.clearcoat;\n    float _7341 = _6925.clearcoat_roughness;\n    vec3 _7342 = _6925.sheen_color;\n    float _7343 = _6925.sheen_roughness;\n    float _7344 = _6925.anisotropy;\n    float _7345 = _6925.anisotropy_rotation;\n    float _7346 = _6925.specular;\n    float _7347 = _6925.ior;\n    vec3 _7348 = _6925.specular_color;\n    float _7349 = _6925.transmission;\n    float _7350 = _6925.thickness;\n    vec3 _7351 = _6925.attenuation_color;\n    float _7352 = _6925.attenuation_distance;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _7294, fa_world_tangent, fa_uv, fa_vertex_color, _6917, gl_FrontFacing);\n    Surface param_3 = _6925;\n    surface(param_2, param_3);\n    _7333 = param_3.albedo;\n    _7334 = param_3.alpha;\n    _7335 = param_3.normal;\n    _7336 = param_3.metallic;\n    _7337 = param_3.roughness;\n    _7338 = param_3.occlusion;\n    _7339 = param_3.emission;\n    _7340 = param_3.clearcoat;\n    _7341 = param_3.clearcoat_roughness;\n    _7342 = param_3.sheen_color;\n    _7343 = param_3.sheen_roughness;\n    _7344 = param_3.anisotropy;\n    _7345 = param_3.anisotropy_rotation;\n    _7346 = param_3.specular;\n    _7347 = param_3.ior;\n    _7348 = param_3.specular_color;\n    _7349 = param_3.transmission;\n    _7350 = param_3.thickness;\n    _7351 = param_3.attenuation_color;\n    _7352 = param_3.attenuation_distance;\n    vec3 param_4 = fa_world_pos;\n    vec3 param_5 = _7294;\n    vec3 param_6 = param_3.albedo;\n    vec3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _7333 = param_6;\n    _7335 = param_7;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _7333;\n    }\n    else\n    {\n        vec3 _6964 = _7335;\n        vec3 _6965 = normalize(_6964);\n        _7335 = _6965;\n        vec3 param_8 = _6965;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _7294, fa_world_tangent, fa_uv, fa_vertex_color, _6917, gl_FrontFacing);\n        Surface param_10 = Surface(_7333, _7334, _7335, _7336, _7337, _7338, _7339, _7340, _7341, _7342, _7343, _7344, _7345, _7346, _7347, _7348, _7349, _7350, _7351, _7352);\n        vec3 param_11 = fa_indirect_diffuse(param_8);\n        vec3 lit = ambient(param_9, param_10, param_11);\n        int _6984 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _6984; ln++)\n        {\n            int param_12 = ln;\n            int _6997 = fa_cl_light(param_12);\n            int param_13 = _6997;\n            if (fa_baked_keep(param_13) <= 0.0)\n            {\n                continue;\n            }\n            int param_14 = _6997;\n            vec3 param_15 = fa_world_pos;\n            vec3 param_16 = _7294;\n            LightSample _7013 = fa_light_shadowed(param_14, param_15, param_16);\n            SurfaceInput param_17 = SurfaceInput(fa_world_pos, _7294, fa_world_tangent, fa_uv, fa_vertex_color, _6917, gl_FrontFacing);\n            Surface param_18 = Surface(_7333, _7334, _7335, _7336, _7337, _7338, _7339, _7340, _7341, _7342, _7343, _7344, _7345, _7346, _7347, _7348, _7349, _7350, _7351, _7352);\n            LightSample param_19 = _7013;\n            lit += light(param_17, param_18, param_19);\n        }\n        result = lit;\n    }\n    vec3 _7028 = result;\n    vec3 _7029 = _7028 + _7339;\n    result = _7029;\n    vec3 param_20 = _7029;\n    vec3 param_21 = fa_world_pos;\n    result = fa_shadow_debug(param_20, param_21);\n    bool _7038 = fa_mesh_fs_params[7].w > 0.0;\n    bool _7045;\n    if (!_7038)\n    {\n        _7045 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _7045 = _7038;\n    }\n    if (_7045)\n    {\n        vec3 _7054 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _7060 = dot(_7054, fa_mesh_fs_params[9].xyz);\n        bool _7064 = fa_mesh_fs_params[9].w > 0.5;\n        float _7065;\n        if (_7064)\n        {\n            _7065 = _7060;\n        }\n        else\n        {\n            _7065 = length(_7054);\n        }\n        float _7077 = _7065 - fa_mesh_fs_params[8].x;\n        if (_7077 > 0.0)\n        {\n            float _7086 = fa_mesh_fs_params[7].w * _7077;\n            float tau = _7086 * _7086;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _7102;\n                if (_7064)\n                {\n                    _7102 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _7060);\n                }\n                else\n                {\n                    _7102 = fa_mesh_fs_params[0].y;\n                }\n                float _7123 = mix(_7102, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _7065, 0.0, 1.0));\n                float _7127 = fa_world_pos.y - _7123;\n                float _7132 = _7123 - fa_mesh_fs_params[8].z;\n                float _7137 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _7140 = _7132 <= 0.0;\n                bool _7141 = !_7140;\n                bool _7147;\n                if (_7141)\n                {\n                    _7147 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7147 = _7140;\n                }\n                float _7148;\n                if (_7147)\n                {\n                    _7148 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _7148 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _7132, 80.0));\n                }\n                bool _7175;\n                if (_7141)\n                {\n                    _7175 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7175 = _7140;\n                }\n                float _7176;\n                if (_7175)\n                {\n                    _7176 = fa_mesh_fs_params[8].y * _7132;\n                }\n                else\n                {\n                    _7176 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7132, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _7201 = _7137 <= 0.0;\n                bool _7208;\n                if (!_7201)\n                {\n                    _7208 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7208 = _7201;\n                }\n                float _7209;\n                if (_7208)\n                {\n                    _7209 = fa_mesh_fs_params[8].y * _7137;\n                }\n                else\n                {\n                    _7209 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7137, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _7236;\n                if (abs(_7127) < 0.001000000047497451305389404296875)\n                {\n                    _7236 = _7148;\n                }\n                else\n                {\n                    _7236 = (_7209 - _7176) / _7127;\n                }\n                tau += (_7077 * max(_7236, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    fa_frag_color = vec4(result, _7334);\n}\n\n",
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
            "inst_name": "_500",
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
            "inst_name": "_2152",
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
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_skin[192];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _174 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_174 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_174 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_174 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _74 = cross(model[1].xyz, model[2].xyz);\n    float _80 = (dot(model[0].xyz, _74) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_74 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _80, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _80), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _273 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _388 = _273.world_pos;\n    fa_world_pos = _388;\n    fa_world_normal = _273.world_normal;\n    fa_world_tangent = _273.world_tangent;\n    fa_uv = _273.uv;\n    fa_vertex_color = _273.color;\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_388, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4750[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1428 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1435;\n    if (!_1428)\n    {\n        _1435 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1435 = _1428;\n    }\n    bool _1443;\n    if (!_1435)\n    {\n        _1443 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1443 = _1435;\n    }\n    bool _1450;\n    if (!_1443)\n    {\n        _1450 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1450 = _1443;\n    }\n    bool _1457;\n    if (!_1450)\n    {\n        _1457 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1457 = _1450;\n    }\n    if (_1457)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1467 = vec4(world_pos, 1.0);\n    float _1473 = dot(fa_mesh_fs_params[16], _1467);\n    if (!(_1473 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1495 = vec2(dot(fa_mesh_fs_params[14], _1467), dot(fa_mesh_fs_params[15], _1467)) / vec2(_1473);\n    int _1499 = int(fa_mesh_fs_params[18].x);\n    int _1503 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1503) + clamp(int(floor(((_1495.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1503 - 1)) * _1499)) + clamp(int(floor(((_1495.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1499 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1579 = fa_cluster_texel(param);\n    return ivec2(int(_1579.x), int(_1579.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5575 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5578 = fwidth(_5575);\n    bool _5581 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5588;\n    if (!_5581)\n    {\n        _5588 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5588 = _5581;\n    }\n    if (_5588)\n    {\n        fa_rt_slope = min(1.5 * _5578, 0.100000001490116119384765625 * _5575);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5604 = fa_cluster_lookup(param);\n    fa_cl_slot = _5604.x;\n    fa_cl_local = _5604.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5816 = fa_linear_to_srgb(param);\n        c = _5816;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5824 = fa_srgb_to_linear(param_1);\n            c = _5824;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _383;\n    if (i.front_facing)\n    {\n        _383 = i.world_normal;\n    }\n    else\n    {\n        _383 = -i.world_normal;\n    }\n    vec3 _407 = normalize(i.world_tangent.xyz - (_383 * dot(_383, i.world_tangent.xyz)));\n    vec3 _434 = normalize(((_407 * m.x) + ((cross(_383, _407) * i.world_tangent.w) * m.y)) + (_383 * m.z));\n    vec3 _437;\n    if (i.front_facing)\n    {\n        _437 = _434;\n    }\n    else\n    {\n        _437 = -_434;\n    }\n    return _437;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _5856 = fa_tex_fix(param_2, param_3);\n    vec4 _7847 = base_t;\n    _7847.x = _5856.x;\n    _7847.y = _5856.y;\n    _7847.z = _5856.z;\n    base_t = _7847;\n    vec4 _5870 = (_7847 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _7629 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _5904 = fa_tex_fix(param_6, param_7);\n        vec3 _5907 = (_5904 * 2.0) - vec3(1.0);\n        vec2 _5912 = _5907.xy * fa_mesh_fs_params[6].x;\n        vec3 _7855 = _5907;\n        _7855.x = _5912.x;\n        _7855.y = _5912.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _7855;\n        _7629 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _5942 = fa_tex_fix(param_12, param_13);\n    vec4 _7858 = mrt;\n    _7858.x = _5942.x;\n    _7858.y = _5942.y;\n    _7858.z = _5942.z;\n    mrt = _7858;\n    vec4 _5972 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _5972.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _5983 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6015 = fa_tex_fix(param_20, param_21);\n    float _7634 = fa_mesh_fs_params[20].x;\n    float _7635 = fa_mesh_fs_params[20].y;\n    float _7638 = fa_mesh_fs_params[20].z;\n    float _7637 = fa_mesh_fs_params[21].w;\n    float _7640 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _7634 *= _5983.y;\n            _7635 *= _5983.z;\n            _7637 *= _5972.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _7638 *= mrt.x;\n            _7640 *= mrt.w;\n        }\n    }\n    return Surface(_5870.xyz, _5870.w, _7629, clamp(fa_mesh_fs_params[5].x * _5942.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _5942.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_5983.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6015), _7634, _7635, fa_mesh_fs_params[21].xyz, _7637, _7638, fa_mesh_fs_params[20].w, _7640, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1659 = rect.zw - rect.xy;\n    vec2 _1663 = _1659 * atlas;\n    vec2 _1667 = ddx * _1663;\n    vec2 _1671 = ddy * _1663;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1659), clamp(0.5 * log2(max(max(dot(_1667, _1667), dot(_1671, _1671)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1704 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1711;\n    if (!_1704)\n    {\n        _1711 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1711 = _1704;\n    }\n    if (_1711)\n    {\n        return;\n    }\n    vec3 _1717 = dFdx(world_pos);\n    vec3 _1720 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1724 = fa_cluster_texel(param);\n    int _1728 = int(_1724.w);\n    if (_1728 < 1)\n    {\n        return;\n    }\n    int _1738 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1738;\n    vec4 _1742 = fa_light_texel(param_1);\n    vec2 _1745 = _1742.yz;\n    int _1749 = int(_1742.w);\n    int param_2 = _1738 + 1;\n    vec4 _1754 = fa_light_texel(param_2);\n    float _1755 = _1754.x;\n    int _1761 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1765 = int(_1724.z);\n    vec3 _2030;\n    for (int k = 0; k < _1728; k++)\n    {\n        int _1778 = _1765 + k;\n        int param_3 = _1749 + (_1778 >> 2);\n        int _1795 = (_1738 + 2) + (int(fa_light_texel(param_3)[_1778 & 3]) * 7);\n        int param_4 = _1795 + 6;\n        vec4 _1800 = fa_light_texel(param_4);\n        if (((int(_1800.w + 0.5) >> _1761) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1795;\n        vec4 _1815 = fa_light_texel(param_5);\n        int param_6 = _1795 + 1;\n        vec4 _1820 = fa_light_texel(param_6);\n        int param_7 = _1795 + 2;\n        vec4 _1825 = fa_light_texel(param_7);\n        vec3 _1828 = _1815.xyz;\n        float _1833 = dot(_1828, world_pos) + _1815.w;\n        vec3 _1835 = _1820.xyz;\n        float _1840 = dot(_1835, world_pos) + _1820.w;\n        vec3 _1842 = _1825.xyz;\n        float _1847 = dot(_1842, world_pos) + _1825.w;\n        bool _1852 = abs(_1833) > 0.5;\n        bool _1860;\n        if (!_1852)\n        {\n            _1860 = abs(_1840) > 0.5;\n        }\n        else\n        {\n            _1860 = _1852;\n        }\n        bool _1868;\n        if (!_1860)\n        {\n            _1868 = abs(_1847) > 0.5;\n        }\n        else\n        {\n            _1868 = _1860;\n        }\n        if (_1868)\n        {\n            continue;\n        }\n        float _1883 = clamp(dot(geo_normal, normalize(_1842)) * _1800.z, 0.0, 1.0);\n        if (_1883 <= 0.0)\n        {\n            continue;\n        }\n        float _1903 = (clamp((0.5 - abs(_1847)) * 10.0, 0.0, 1.0) * _1883) * _1800.x;\n        vec2 _1911 = vec2(_1833 + 0.5, 0.5 - _1840);\n        vec2 _1921 = vec2(dot(_1828, _1717), dot(_1835, _1717));\n        vec2 _1931 = vec2(dot(_1828, _1720), dot(_1835, _1720));\n        int param_8 = _1795 + 5;\n        vec4 _1936 = fa_light_texel(param_8);\n        int param_9 = _1795 + 3;\n        vec4 _1941 = fa_light_texel(param_9);\n        int param_10 = _1795 + 4;\n        vec4 _1946 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1936.xyz;\n        bool _1956 = _1941.z > _1941.x;\n        if (_1956)\n        {\n            vec4 param_11 = _1941;\n            vec2 param_12 = _1911;\n            vec2 param_13 = _1745;\n            vec2 param_14 = _1921;\n            vec2 param_15 = _1931;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1755 > 0.5) && (_1755 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1982 = fa_dc_to_linear(param_16);\n                vec4 _7717 = tx;\n                _7717.x = _1982.x;\n                _7717.y = _1982.y;\n                _7717.z = _1982.z;\n                tx = _7717;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1903 * tex_a) * _1936.w, 0.0, 1.0)));\n        if (_1946.z > _1946.x)\n        {\n            vec4 param_17 = _1946;\n            vec2 param_18 = _1911;\n            vec2 param_19 = _1745;\n            vec2 param_20 = _1921;\n            vec2 param_21 = _1931;\n            vec4 _2026 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1755 > 1.5)\n            {\n                vec3 param_22 = _2026.xyz;\n                vec3 _2036 = fa_dc_to_srgb(param_22);\n                _2030 = _2036;\n            }\n            else\n            {\n                _2030 = _2026.xyz;\n            }\n            vec3 _2045 = (_2030 * 2.0) - vec3(1.0);\n            vec2 _2050 = _2045.xy * _1800.y;\n            vec3 _2072 = (normalize(_1828) * _2050.x) + (normalize(_1835) * _2050.y);\n            vec3 _2075 = normalize(normal);\n            normal = normalize(mix(_2075, normalize((_2075 * max(_2045.z, 0.0500000007450580596923828125)) + (_2072 - (_2075 * dot(_2075, _2072)))), vec3(clamp(_1903 * (_1956 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3842 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3842;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4488 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4493 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4488 > 0.0005000000237487256526947021484375)\n    {\n        if (_4493)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4488;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4488;\n        }\n    }\n    bool _4544 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4544)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4575 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4575)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4493 || _4544) || _4575)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3862 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3865 = _3862.x;\n    float _3867 = _3862.z;\n    vec2 e = vec2(_3865, _3867);\n    if (_3862.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3867)) * ((_3865 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3865)) * ((_3867 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _6127 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _6132 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _6137 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _6142 = fa_light_texel(param_3);\n    bool _6145 = _6142.z < 0.5;\n    bool _6153;\n    if (!_6145)\n    {\n        _6153 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _6153 = _6145;\n    }\n    if (_6153)\n    {\n        return vec3(0.0);\n    }\n    float _6160 = max(_6127.w, 9.9999997473787516355514526367188e-05);\n    vec3 _6163 = _6132.xyz;\n    vec3 _6167 = _6127.xyz;\n    vec3 _6171 = (fa_world_pos - _6167) / vec3(_6160);\n    vec3 _6180 = min(_6171 + vec3(0.5), (_6163 - vec3(0.5)) - _6171);\n    float _6189 = min(_6180.x, min(_6180.y, _6180.z));\n    if (!(_6189 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6204 = _6163 - vec3(1.0);\n    vec3 _6205 = clamp(_6171, vec3(0.0), _6204);\n    vec3 _6213 = min(floor(_6205), max(_6163 - vec3(2.0), vec3(0.0)));\n    vec3 _6217 = _6205 - _6213;\n    vec3 _6228 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _6160));\n    int _6233 = int(_6137.y + 0.5);\n    float _6238 = 0.3257350027561187744140625 * n.y;\n    float _6242 = 0.3257350027561187744140625 * n.z;\n    float _6246 = 0.3257350027561187744140625 * n.x;\n    float _6253 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _6260 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _6269 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _6276 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _6289 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _6296 = 8 + int(_6142.w);\n    float _6323;\n    float _6336;\n    float _6350;\n    for (int k = 0; k < _6296; k++)\n    {\n        float _6309 = float(k & 1);\n        float _6313 = float((k >> 1) & 1);\n        float _6317 = float((k >> 2) & 1);\n        if (_6309 > 0.5)\n        {\n            _6323 = _6217.x;\n        }\n        else\n        {\n            _6323 = 1.0 - _6217.x;\n        }\n        if (_6313 > 0.5)\n        {\n            _6336 = _6217.y;\n        }\n        else\n        {\n            _6336 = 1.0 - _6217.y;\n        }\n        if (_6317 > 0.5)\n        {\n            _6350 = _6217.z;\n        }\n        else\n        {\n            _6350 = 1.0 - _6217.z;\n        }\n        float _6360 = (_6323 * _6336) * _6350;\n        if (!(_6360 > 0.0))\n        {\n            continue;\n        }\n        vec3 _6373 = min(_6213 + vec3(_6309, _6313, _6317), _6204);\n        int _6393 = int(((_6137.x + _6373.x) + (_6132.x * (_6373.y + (_6132.y * _6373.z)))) + 0.5);\n        vec2 _6408 = vec2(float(_6393 % _6233) * 10.0, 1024.0 + (float(_6393 / _6233) * 11.0));\n        vec2 param_4 = _6408 + vec2(9.5, 10.5);\n        vec4 _6416 = fa_gi_fetch(param_4);\n        bool _6419 = _6416.y < 0.5;\n        bool _6428;\n        if (!_6419)\n        {\n            _6428 = _6416.x > _6142.y;\n        }\n        else\n        {\n            _6428 = _6419;\n        }\n        if (_6428)\n        {\n            continue;\n        }\n        vec3 _6440 = _6228 - (_6167 + (_6373 * _6160));\n        float _6443 = length(_6440);\n        vec3 _6449 = _6440 / vec3(max(_6443, 9.9999997473787516355514526367188e-05));\n        float _6459 = max(9.9999997473787516355514526367188e-05, (dot(-_6449, n) + 1.0) * 0.5);\n        float w = _6360 * (_6459 * _6459);\n        vec3 param_5 = _6449;\n        vec2 param_6 = (_6408 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _6478 = fa_gi_fetch(param_6);\n        float _6485 = _6443 / max(_6137.z, 9.9999997473787516355514526367188e-05);\n        float _6488 = _6478.x;\n        if (_6485 > _6488)\n        {\n            float _6501 = max(_6478.y - (_6488 * _6488), 0.0);\n            float _6506 = _6485 - _6488;\n            float _6515 = _6501 / max(_6501 + (_6506 * _6506), 9.9999999600419720025001879548654e-13);\n            w *= ((_6515 * _6515) * _6515);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _6408 + vec2(0.5, 10.5);\n        vec2 param_8 = _6408 + vec2(1.5, 10.5);\n        vec2 param_9 = _6408 + vec2(2.5, 10.5);\n        vec2 param_10 = _6408 + vec2(3.5, 10.5);\n        vec2 param_11 = _6408 + vec2(4.5, 10.5);\n        vec2 param_12 = _6408 + vec2(5.5, 10.5);\n        vec2 param_13 = _6408 + vec2(6.5, 10.5);\n        vec2 param_14 = _6408 + vec2(7.5, 10.5);\n        vec2 param_15 = _6408 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _6238)) + (fa_gi_fetch(param_9).xyz * _6242)) + (fa_gi_fetch(param_10).xyz * _6246)) + (fa_gi_fetch(param_11).xyz * _6253)) + (fa_gi_fetch(param_12).xyz * _6260)) + (fa_gi_fetch(param_13).xyz * _6269)) + (fa_gi_fetch(param_14).xyz * _6276)) + (fa_gi_fetch(param_15).xyz * _6289)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_6189 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _6641;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _6641 = _6142.x;\n    }\n    else\n    {\n        _6641 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_6137.w * _6641);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _6665 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _6670 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _6675 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _6675) && (k < 8); k++)\n    {\n        int param = _6670 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _6665;\n        vec3 _6700 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _6705 = param_3 * left;\n        acc += (_6700 * _6705);\n        left -= _6705;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _6734 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _6734;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _6776 = vec4(fa_world_pos, 1.0);\n        vec2 _6795 = vec2(dot(fa_mesh_fs_params[26], _6776), dot(fa_mesh_fs_params[27], _6776)) / vec2(max(dot(fa_mesh_fs_params[28], _6776), 9.9999997473787516355514526367188e-05));\n        float _6804;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6804 = (_6795.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6804 = 0.5 - (_6795.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_6795.x * 0.5) + 0.5, _6804) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4675 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4683 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4686 = int(_4675);\n    int _4689 = int(_4683);\n    float _4699 = _4683 - float(_4689);\n    int _4754 = (_4686 * 9) + _4689;\n    int _4774 = ((_4686 + 1) * 9) + _4689;\n    return mix(mix(_4750[_4754], _4750[_4754 + 1], _4699), mix(_4750[_4774], _4750[_4774 + 1], _4699), _4675 - float(_4686));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _7488 = false;\n    float _7489 = 1.0;\n    float _7490 = 1.0;\n    float _7491 = 1.0;\n    float _7492 = 0.0;\n    float _7493 = 0.0;\n    float _7494 = 0.0;\n    float _7495 = 0.0;\n    float _7497 = 1.0;\n    bool _7498 = false;\n    vec3 _7499 = vec3(0.0);\n    float _7500 = 1.0;\n    float _7501 = 1.0;\n    float _7502 = 1.0;\n    float _7503 = 0.0;\n    float _7504 = 0.0;\n    vec3 _7505 = vec3(1.0, 0.0, 0.0);\n    vec3 _7506 = vec3(0.0, 0.0, 1.0);\n    float _7507 = 1.0;\n    float _7508 = 1.0;\n    float _4824 = clamp(s.specular, 0.0, 1.0);\n    float _4828 = clamp(s.ior, 1.0, 3.0);\n    bool _4833 = (_4824 != 1.0) || (_4828 != 1.5);\n    bool _4842;\n    if (!_4833)\n    {\n        _4842 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4842 = _4833;\n    }\n    if (_4842)\n    {\n        float _4850 = (_4828 - 1.0) / (_4828 + 1.0);\n        f0 = mix(min(vec3(_4850 * _4850) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4824, s.albedo, vec3(metallic));\n        _7489 = mix(_4824, 1.0, metallic);\n        _7488 = true;\n    }\n    float _4877 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4877 > 0.0)\n    {\n        float _4885 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _7492 = _4877;\n        _7493 = _4885;\n        float _4892 = _4885 * _4885;\n        _7494 = _4892;\n        _7495 = _4892 * _4892;\n        float _4904 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _7497 = _4904;\n        _7490 = 1.0 - (_4877 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4904, 0.0, 1.0), 5.0))));\n        _7488 = true;\n    }\n    vec3 _4923 = max(s.sheen_color, vec3(0.0));\n    float _4932 = max(_4923.x, max(_4923.y, _4923.z));\n    if (_4932 > 0.0)\n    {\n        float _4940 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _7498 = true;\n        _7499 = _4923;\n        _7500 = _4940;\n        _7501 = _4940 * _4940;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4940;\n        float _4957 = fa_sheen_albedo(param, param_1);\n        _7503 = _4957;\n        _7502 = 1.0 - min(_4932 * _4957, 1.0);\n        _7488 = true;\n    }\n    _7491 = _7490 * _7502;\n    float _4976 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4976 != 0.0)\n    {\n        vec3 _4991 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _4991;\n        if (dot(_4991, _4991) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5003 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5003.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5003.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5003.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5007 = t;\n        vec3 _5008 = normalize(_5007);\n        t = _5008;\n        vec3 _5033 = normalize((_5008 * cos(s.anisotropy_rotation)) + ((cross(n, _5008) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _7505 = _5033;\n        _7506 = cross(n, _5033);\n        float _5043 = roughness * roughness;\n        float _5049 = mix(_5043, 1.0, _4976 * _4976);\n        bool _5051 = _4976 > 0.0;\n        _7507 = _5051 ? _5049 : _5043;\n        _7508 = _5051 ? _5043 : _5049;\n        _7504 = _4976;\n        _7488 = true;\n    }\n    return FaLayers(_7488, _7489, _7490, _7491, _7492, _7493, _7494, _7495, i.world_normal, _7497, _7498, _7499, _7500, _7501, _7502, _7503, _7504, _7505, _7506, _7507, _7508);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4639 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4642 = _4639.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4642 * _4642, exp2((-9.27999973297119140625) * ndv)) * _4642) + _4639.y)) + _4639.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4082 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4089 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4096 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4102 = dot(bx.xyz, d);\n    float _4106 = dot(by.xyz, d);\n    float _4110 = dot(bz.xyz, d);\n    float _4116;\n    if (_4102 > 9.9999999747524270787835121154785e-07)\n    {\n        _4116 = (1.0 - _4082) / _4102;\n    }\n    else\n    {\n        float _4130;\n        if (_4102 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4130 = ((-1.0) - _4082) / _4102;\n        }\n        else\n        {\n            _4130 = 1000000015047466219876688855040.0;\n        }\n        _4116 = _4130;\n    }\n    float tx = _4116;\n    float _4147;\n    if (_4106 > 9.9999999747524270787835121154785e-07)\n    {\n        _4147 = (1.0 - _4089) / _4106;\n    }\n    else\n    {\n        float _4160;\n        if (_4106 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4160 = ((-1.0) - _4089) / _4106;\n        }\n        else\n        {\n            _4160 = 1000000015047466219876688855040.0;\n        }\n        _4147 = _4160;\n    }\n    float ty = _4147;\n    float _4176;\n    if (_4110 > 9.9999999747524270787835121154785e-07)\n    {\n        _4176 = (1.0 - _4096) / _4110;\n    }\n    else\n    {\n        float _4189;\n        if (_4110 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4189 = ((-1.0) - _4096) / _4110;\n        }\n        else\n        {\n            _4189 = 1000000015047466219876688855040.0;\n        }\n        _4176 = _4189;\n    }\n    float _4201 = tx;\n    float _4204 = (_4201 > 0.0) ? _4201 : 1000000015047466219876688855040.0;\n    tx = _4204;\n    float _4205 = ty;\n    float _4208 = (_4205 > 0.0) ? _4205 : 1000000015047466219876688855040.0;\n    ty = _4208;\n    float _4218 = min(_4204, min(_4208, (_4176 > 0.0) ? _4176 : 1000000015047466219876688855040.0));\n    if (_4218 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4234 = (fa_world_pos + (d * _4218)) - posw.xyz;\n    vec3 _4239;\n    if (dot(_4234, _4234) > 1.0000000133514319600180897396058e-10)\n    {\n        _4239 = normalize(_4234);\n    }\n    else\n    {\n        _4239 = d;\n    }\n    return _4239;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3914;\n    if (lv == 0)\n    {\n        _3914 = 0.0;\n    }\n    else\n    {\n        _3914 = res + 2.0;\n    }\n    float _3924;\n    if (lv == 0)\n    {\n        _3924 = 0.0;\n    }\n    else\n    {\n        _3924 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3914, _3924)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3970;\n    if (res > 64.5)\n    {\n        _3970 = 5.0;\n    }\n    else\n    {\n        _3970 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3985 = clamp(rough, 0.0, 1.0) * (_3970 - 1.0);\n    int _3992 = int(min(floor(_3985), _3970 - 2.0));\n    float _3997 = _3985 - float(_3992);\n    vec3 param = d;\n    vec2 _4001 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _3992;\n    vec2 param_4 = _4001;\n    vec3 _4011 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_3997 < 0.00200000009499490261077880859375)\n    {\n        return _4011;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _3992 + 1;\n    vec2 param_8 = _4001;\n    return mix(_4011, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_3997));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4257 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4261 = _4257 > 0.0005000000237487256526947021484375;\n    bool _4268;\n    if (_4261)\n    {\n        _4268 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4268 = _4261;\n    }\n    if (_4268)\n    {\n        float _4274 = rough * rough;\n        float _4305 = 0.60000002384185791015625 * _4274;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4274)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4305, 0.0500000007450580596923828125 + _4305, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4274 * 0.60000002384185791015625)) * _4257;\n    }\n    vec4 _4369;\n    vec4 _4390;\n    vec4 _4404;\n    vec4 _4418;\n    vec4 _4432;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4257;\n        bool _4359;\n        if (_4261)\n        {\n            _4359 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4359 = _4261;\n        }\n        bool run = _4359;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4369 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4369 = fa_mesh_fs_params[47];\n            }\n            origin = _4369.xy;\n            res = _4369.z;\n            wgt = _4369.w;\n            run = _4369.w > 0.0;\n            if (t == 1)\n            {\n                _4390 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4390 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4404 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4404 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4418 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4418 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4432 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4432 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4390;\n                vec4 param_2 = _4404;\n                vec4 param_3 = _4418;\n                vec4 param_4 = _4432;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _5084;\n        if (L.aniso >= 0.0)\n        {\n            _5084 = L.b;\n        }\n        else\n        {\n            _5084 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_5084, v), _5084), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5115 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5115.x) + (vec3(L.f90) * _5115.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5185 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5185.x) + _5185.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5236 = clamp(s.metallic, 0.0, 1.0);\n    float _5240 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _5251 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _5251;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _5236;\n    float param_5 = _5240;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_5236));\n    FaLayers _5268 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5268;\n    vec3 param_8 = _5251;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _5240;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5545;\n    if (fa_lm.z > 0.5)\n    {\n        _5545 = 0.0;\n    }\n    else\n    {\n        _5545 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5556 = _5545 < 1.0;\n    bool _5562;\n    if (_5556)\n    {\n        int param = li;\n        _5562 = fa_light_baked(param);\n    }\n    else\n    {\n        _5562 = _5556;\n    }\n    return _5562 ? _5545 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _678 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _691 = (c - (ru * hx)) - p;\n        vec3 _697 = ru * (2.0 * hx);\n        float _703 = max(dot(_697, _697), 9.9999999392252902907785028219223e-09);\n        float _707 = dot(_691, _697);\n        float t = clamp((-_707) / _703, 0.0, 1.0);\n        if (_678)\n        {\n            float _722 = dot(r, _697);\n            float _728 = _703 - (_722 * _722);\n            if (abs(_728) > (9.9999997473787516355514526367188e-06 * _703))\n            {\n                t = clamp(((dot(r, _691) * _722) - _707) / _728, 0.0, 1.0);\n            }\n        }\n        return (p + _691) + (_697 * t);\n    }\n    vec3 q = p;\n    float _760 = dot(r, axis);\n    bool _768;\n    if (_678)\n    {\n        _768 = abs(_760) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _768 = _678;\n    }\n    if (_768)\n    {\n        float _778 = dot(c - p, axis) / _760;\n        if (_778 > 0.0)\n        {\n            q = p + (r * _778);\n        }\n    }\n    vec3 _791 = q - c;\n    vec2 xy = vec2(dot(_791, ru), dot(_791, uu));\n    if (shape > 0.5)\n    {\n        float _806 = length(xy);\n        if (_806 > hx)\n        {\n            xy *= (hx / _806);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _598 = dot(d, right);\n    float _602 = dot(d, up);\n    float _613;\n    if (((_598 * _598) + (_602 * _602)) > 1.0000000133514319600180897396058e-10)\n    {\n        _613 = atan(_602, _598) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _613 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_613 - floor(_613)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _449 = abs(d);\n    float _451 = _449.x;\n    float _453 = _449.y;\n    bool _454 = _451 >= _453;\n    bool _462;\n    if (_454)\n    {\n        _462 = _451 >= _449.z;\n    }\n    else\n    {\n        _462 = _454;\n    }\n    int _463;\n    if (_462)\n    {\n        _463 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _477;\n        if (_453 >= _449.z)\n        {\n            _477 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _477 = (d.z > 0.0) ? 4 : 5;\n        }\n        _463 = _477;\n    }\n    return _463;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _844 = fa_light_base(param);\n    bool _848 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _844;\n    vec4 _852 = fa_light_texel(param_1);\n    int param_2 = _844 + 1;\n    vec4 _857 = fa_light_texel(param_2);\n    float _860 = _857.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _872 = _848 && (_860 > 2.5);\n    fa_light_is_area = _872;\n    bool _874 = _860 < 0.5;\n    vec3 l;\n    if (_874)\n    {\n        l = normalize(_852.xyz);\n        if (_848)\n        {\n            int param_3 = _844 + 6;\n            vec4 _888 = fa_light_texel(param_3);\n            if (_888.z > 0.5)\n            {\n                int param_4 = _844 + 4;\n                vec4 _898 = fa_light_texel(param_4);\n                int param_5 = _844 + 5;\n                vec4 _903 = fa_light_texel(param_5);\n                vec2 param_6 = _888.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _898.xyz) * _898.w, (-dot(world_pos, _903.xyz)) * _903.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _933 = _852.xyz;\n        vec3 _935 = _933 - world_pos;\n        vec3 to_light = _935;\n        float _938 = length(_935);\n        float reach = _938;\n        bool front = true;\n        if (_872)\n        {\n            int param_8 = _844 + 7;\n            reach = max(_938 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _844 + 4;\n            vec4 _962 = fa_light_texel(param_9);\n            int param_10 = _844 + 5;\n            vec4 _967 = fa_light_texel(param_10);\n            int param_11 = _844 + 6;\n            vec4 _972 = fa_light_texel(param_11);\n            float _973 = _972.w;\n            int param_12 = _844 + 2;\n            vec3 _980 = normalize(fa_light_texel(param_12).xyz);\n            bool _982 = _973 > 1.5;\n            bool _990;\n            if (!_982)\n            {\n                _990 = dot(_980, to_light) < 0.0;\n            }\n            else\n            {\n                _990 = _982;\n            }\n            front = _990;\n            vec3 r = vec3(0.0);\n            vec3 _999 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1003 = dot(n, n) > 0.5;\n            bool _1011;\n            if (_1003)\n            {\n                _1011 = dot(_999, _999) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1011 = _1003;\n            }\n            if (_1011)\n            {\n                r = reflect(-normalize(_999), normalize(n));\n            }\n            vec3 param_13 = _933;\n            vec3 param_14 = _980;\n            vec3 param_15 = _962.xyz;\n            vec3 param_16 = _967.xyz;\n            float param_17 = _962.w;\n            float param_18 = _967.w;\n            float param_19 = _973;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1047 = length(to_light);\n        dist = _1047;\n        l = to_light / vec3(max(_1047, 9.9999997473787516355514526367188e-05));\n        float _1061 = reach / max(_852.w, 0.001000000047497451305389404296875);\n        float _1067 = clamp(1.0 - (_1061 * _1061), 0.0, 1.0);\n        float _1069;\n        if (front)\n        {\n            _1069 = _1067 * _1067;\n        }\n        else\n        {\n            _1069 = 0.0;\n        }\n        atten = _1069;\n        bool _1080 = _860 < 2.5;\n        if ((_860 > 1.5) && _1080)\n        {\n            int param_22 = _844 + 2;\n            vec4 _1088 = fa_light_texel(param_22);\n            float _1098 = _1088.w;\n            int param_23 = _844 + 3;\n            vec4 _1103 = fa_light_texel(param_23);\n            float _1104 = _1103.x;\n            float cos_inner = _1104;\n            if (_1104 > 1.5)\n            {\n                cos_inner = mix(_1098, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1098, cos_inner, dot(-l, normalize(_1088.xyz)));\n        }\n        if (_848 && (_860 < 1.5))\n        {\n            int param_24 = _844 + 6;\n            vec4 _1128 = fa_light_texel(param_24);\n            if (_1128.z > 0.5)\n            {\n                vec3 _1136 = -to_light;\n                int param_25 = _844 + 4;\n                int param_26 = _844 + 5;\n                vec3 _1150 = fa_light_texel(param_25).xyz;\n                vec3 _1154 = fa_light_texel(param_26).xyz;\n                vec3 _1163 = vec3(dot(_1136, _1150), dot(_1136, _1154), dot(_1136, cross(_1150, _1154)));\n                vec3 param_27 = _1163;\n                int _1167 = fa_cube_face(param_27);\n                int param_28 = _1167;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1194 = vec2(dot(_1163, cross(param_29, param_30)), dot(_1163, param_30)) / vec2(max(dot(_1163, param_29), 9.9999997473787516355514526367188e-05));\n                int _1198 = _1167 / 3;\n                vec2 param_31 = _1128.xy + (vec2(float(_1167 - (_1198 * 3)), float(_1198)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1194.x), 0.5 - (0.5 * _1194.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _844 + 7;\n            vec4 _1228 = fa_light_texel(param_33);\n            if (_1228.z > 0.5)\n            {\n                int param_34 = _844 + 2;\n                int param_35 = _844 + 4;\n                int param_36 = _844 + 5;\n                vec2 param_37 = _1228.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_848 && _1080)\n            {\n                int param_42 = _844 + 6;\n                vec4 _1275 = fa_light_texel(param_42);\n                int param_43 = _844 + 7;\n                vec4 _1280 = fa_light_texel(param_43);\n                bool _1283 = _1275.z > 0.5;\n                bool _1290;\n                if (!_1283)\n                {\n                    _1290 = _1280.z > 0.5;\n                }\n                else\n                {\n                    _1290 = _1283;\n                }\n                if (_1290)\n                {\n                    int param_44 = _844 + 2;\n                    vec4 _1297 = fa_light_texel(param_44);\n                    vec3 _1301 = normalize(_1297.xyz);\n                    int param_45 = _844 + 4;\n                    vec4 _1306 = fa_light_texel(param_45);\n                    int param_46 = _844 + 5;\n                    vec4 _1311 = fa_light_texel(param_46);\n                    if (_1283)\n                    {\n                        vec3 _1319 = -to_light;\n                        float _1326 = _1297.w;\n                        float _1342 = 0.5 / max(dot(_1319, _1301) * (sqrt(max(1.0 - (_1326 * _1326), 0.0)) / max(_1326, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1275.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1319, _1306.xyz) * _1342), 0.5 - (dot(_1319, _1311.xyz) * _1342));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1280.z > 0.5)\n                    {\n                        vec2 param_49 = _1280.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1301;\n                        vec3 param_52 = _1306.xyz;\n                        vec3 param_53 = _1311.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _7476 = _857.xyz * atten;\n    if (_848)\n    {\n        _7476 *= fa_light_tint;\n    }\n    int _1410;\n    if (_874)\n    {\n        _1410 = 0;\n    }\n    else\n    {\n        _1410 = ((_860 > 1.5) && (_860 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _7476, atten, 1.0, dist, _1410);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3384 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3387 = _3384.w > 0.5;\n    bool _3397;\n    if (_3387)\n    {\n        _3397 = abs(d - _3384.x) <= tol;\n    }\n    else\n    {\n        _3397 = _3387;\n    }\n    if (_3397)\n    {\n        best = min(best, mod(floor(_3384.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2199 = fa_shadow_depth(param, param_1);\n    float _2203;\n    if (conv.x < 0.5)\n    {\n        _2203 = _2199;\n    }\n    else\n    {\n        _2203 = (conv.y * conv.z) / (conv.z - (_2199 * (conv.z - conv.y)));\n    }\n    return _2203;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2249 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2255 = vec2(cos(_2249), sin(_2249));\n    vec2 dir = _2255;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2264;\n        if (k < 0.0)\n        {\n            _2264 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2264 = k;\n        }\n        float _2283 = clamp((_2264 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2302 = sqrt((float(i) + 0.5) * 0.0625) * _2283;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2302));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2316 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2316 < (zr - (_2302 * plane)))\n            {\n                sum += _2316;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2344 = sum / cnt;\n        float _2354;\n        if (k < 0.0)\n        {\n            _2354 = (-k) / max(_2344, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2354 = k;\n        }\n        radius = clamp(((max(zr - _2344, 0.0) * unit) * _2354) / texel_m, 1.5, 16.0);\n        dir = _2255;\n    }\n    float lit = 0.0;\n    int _2380 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2380; i_1++)\n    {\n        float _2399 = sqrt((float(i_1) + 0.5) / float(_2380)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2399));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2399 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2380);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2604 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2611;\n    if (!_2604)\n    {\n        _2611 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2611 = _2604;\n    }\n    if (_2611)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2624 = fa_light_texel(param);\n    float _2625 = _2624.x;\n    if (_2625 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2634 = int(_2625 + 0.5);\n    int param_1 = _2634;\n    vec4 _2638 = fa_light_texel(param_1);\n    int param_2 = _2634 + 1;\n    vec4 _2643 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2646 = _2638.y;\n    if (_2646 > 0.0)\n    {\n        float _2663 = 1.0 - smoothstep(0.75 * _2646, _2646, length(world - fa_shadows[27].xyz));\n        fade = _2663;\n        if (_2663 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2638.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2687 = (_2634 + 2) + (face * 6);\n    int param_4 = _2687;\n    int param_5 = _2687 + 1;\n    int param_6 = _2687 + 3;\n    vec4 _2701 = fa_light_texel(param_6);\n    int param_7 = _2687 + 4;\n    vec4 _2706 = fa_light_texel(param_7);\n    int param_8 = _2687 + 5;\n    vec4 _2711 = fa_light_texel(param_8);\n    float _2723 = _2711.x * max(dot(_2701, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2728 = clamp(dot(n, l), 0.0, 1.0);\n    float _2751 = clamp(dot(n, _2701.xyz), -1.0, 1.0);\n    float _2770 = min(sqrt(1.0 - (_2751 * _2751)) / max(abs(dot(n, world - lpos)) / max(dot(_2701, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2773 = _2643.y;\n    float _2775;\n    if (_2773 > 0.0)\n    {\n        _2775 = _2773;\n    }\n    else\n    {\n        _2775 = 1.5 * _2723;\n    }\n    vec4 _2795 = vec4(world + (n * (_2775 * sqrt(1.0 - (_2728 * _2728)))), 1.0);\n    float _2799 = dot(_2701, _2795);\n    float _2802 = _2711.y;\n    if (_2799 < _2802)\n    {\n        return 1.0;\n    }\n    vec2 _2817 = vec2(dot(fa_light_texel(param_4), _2795), dot(fa_light_texel(param_5), _2795)) / vec2(_2799);\n    float _2819 = _2817.x;\n    bool _2822 = _2819 < _2706.x;\n    bool _2831;\n    if (!_2822)\n    {\n        _2831 = _2819 > _2706.z;\n    }\n    else\n    {\n        _2831 = _2822;\n    }\n    bool _2840;\n    if (!_2831)\n    {\n        _2840 = _2817.y < _2706.y;\n    }\n    else\n    {\n        _2840 = _2831;\n    }\n    bool _2849;\n    if (!_2840)\n    {\n        _2849 = _2817.y > _2706.w;\n    }\n    else\n    {\n        _2849 = _2840;\n    }\n    if (_2849)\n    {\n        return 1.0;\n    }\n    float _2855 = _2643.x;\n    float _2857;\n    if (_2855 > 0.0)\n    {\n        _2857 = _2855;\n    }\n    else\n    {\n        _2857 = 1.5 * _2723;\n    }\n    vec2 param_9 = _2817;\n    vec4 param_10 = _2706;\n    float param_11 = _2799 - (_2857 * (1.0 + (0.5 * _2770)));\n    float param_12 = _2723;\n    float param_13 = 1.0;\n    float param_14 = _2711.z * 0.25;\n    float param_15 = (_2723 * min(_2770, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2802, _2711.z);\n    int param_17 = int(_2638.z + 0.5);\n    float param_18 = _2638.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3417 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3423;\n    if (_3417)\n    {\n        _3423 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3423 = _3417;\n    }\n    bool _3429;\n    if (_3423)\n    {\n        _3429 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3429 = _3423;\n    }\n    if (_3429)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3441 = fa_light_texel(param);\n        float _3442 = _3441.z;\n        if (_3442 > 0.5)\n        {\n            traced = true;\n            float _3455 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3461 = ((0.00200000009499490261077880859375 * _3455) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3467 = vec4(world, 1.0);\n            float _3472 = dot(fa_mesh_fs_params[28], _3467);\n            if (_3472 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3489 = vec2(dot(fa_mesh_fs_params[26], _3467), dot(fa_mesh_fs_params[27], _3467)) / vec2(_3472);\n                float _3494 = (_3489.x * 0.5) + 0.5;\n                float _3498;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3498 = (_3489.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3498 = 0.5 - (_3489.y * 0.5);\n                }\n                bool _3514 = _3494 >= 0.0;\n                bool _3520;\n                if (_3514)\n                {\n                    _3520 = _3494 < 1.0;\n                }\n                else\n                {\n                    _3520 = _3514;\n                }\n                bool _3526;\n                if (_3520)\n                {\n                    _3526 = _3498 >= 0.0;\n                }\n                else\n                {\n                    _3526 = _3520;\n                }\n                bool _3532;\n                if (_3526)\n                {\n                    _3532 = _3498 < 1.0;\n                }\n                else\n                {\n                    _3532 = _3526;\n                }\n                if (_3532)\n                {\n                    ivec2 _3539 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3550 = clamp(ivec2(vec2(_3494, _3498) * fa_mesh_fs_params[24].zw), ivec2(0), _3539 - ivec2(1));\n                    float _3554;\n                    if (_3442 < 1.5)\n                    {\n                        _3554 = 1.0;\n                    }\n                    else\n                    {\n                        _3554 = (_3442 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3569 = texelFetch(fa_screen_tex_fa_shadow_smp, _3550, 0);\n                    bool _3572 = _3569.w > 0.5;\n                    bool _3582;\n                    if (_3572)\n                    {\n                        _3582 = abs(_3455 - _3569.x) <= _3461;\n                    }\n                    else\n                    {\n                        _3582 = _3572;\n                    }\n                    if (_3582)\n                    {\n                        best = mod(floor(_3569.z / _3554), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3550 + ivec2(-1);\n                        ivec2 param_2 = _3539;\n                        float param_3 = _3455;\n                        float param_4 = _3461;\n                        float param_5 = _3554;\n                        float param_6 = best;\n                        float _3608 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3608;\n                        ivec2 param_7 = _3550 + ivec2(0, -1);\n                        ivec2 param_8 = _3539;\n                        float param_9 = _3455;\n                        float param_10 = _3461;\n                        float param_11 = _3554;\n                        float param_12 = _3608;\n                        float _3623 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3623;\n                        ivec2 param_13 = _3550 + ivec2(1, -1);\n                        ivec2 param_14 = _3539;\n                        float param_15 = _3455;\n                        float param_16 = _3461;\n                        float param_17 = _3554;\n                        float param_18 = _3623;\n                        float _3638 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3638;\n                        ivec2 param_19 = _3550 + ivec2(-1, 0);\n                        ivec2 param_20 = _3539;\n                        float param_21 = _3455;\n                        float param_22 = _3461;\n                        float param_23 = _3554;\n                        float param_24 = _3638;\n                        float _3653 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3653;\n                        ivec2 param_25 = _3550 + ivec2(1, 0);\n                        ivec2 param_26 = _3539;\n                        float param_27 = _3455;\n                        float param_28 = _3461;\n                        float param_29 = _3554;\n                        float param_30 = _3653;\n                        float _3668 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3668;\n                        ivec2 param_31 = _3550 + ivec2(-1, 1);\n                        ivec2 param_32 = _3539;\n                        float param_33 = _3455;\n                        float param_34 = _3461;\n                        float param_35 = _3554;\n                        float param_36 = _3668;\n                        float _3683 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3683;\n                        ivec2 param_37 = _3550 + ivec2(0, 1);\n                        ivec2 param_38 = _3539;\n                        float param_39 = _3455;\n                        float param_40 = _3461;\n                        float param_41 = _3554;\n                        float param_42 = _3683;\n                        float _3698 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3698;\n                        ivec2 param_43 = _3550 + ivec2(1);\n                        ivec2 param_44 = _3539;\n                        float param_45 = _3455;\n                        float param_46 = _3461;\n                        float param_47 = _3554;\n                        float param_48 = _3698;\n                        float _3713 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3713;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3716 = !traced;\n    bool _3723;\n    if (!_3716)\n    {\n        _3723 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3723 = _3716;\n    }\n    if (_3723)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2142;\n    if (i == 0)\n    {\n        _2142 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2158;\n        if (i == 1)\n        {\n            _2158 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2166;\n            if (i == 2)\n            {\n                _2166 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2166 = fa_shadows[24].w;\n            }\n            _2158 = _2166;\n        }\n        _2142 = _2158;\n    }\n    return _2142;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2445 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2450 = clamp(dot(n, l), 0.0, 1.0);\n    float _2456 = sqrt(1.0 - (_2450 * _2450));\n    float _2464 = min(_2456 / max(_2450, 0.20000000298023223876953125), 4.0);\n    float _2469;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2469 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2469 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2494 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2469 * _2456)), 1.0);\n    float _2501 = _2494.x;\n    bool _2504 = _2501 < fa_shadows[ci * 1 + 16].x;\n    bool _2513;\n    if (!_2504)\n    {\n        _2513 = _2501 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2513 = _2504;\n    }\n    bool _2522;\n    if (!_2513)\n    {\n        _2522 = _2494.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2522 = _2513;\n    }\n    bool _2531;\n    if (!_2522)\n    {\n        _2531 = _2494.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2531 = _2522;\n    }\n    bool _2538;\n    if (!_2531)\n    {\n        _2538 = _2494.z > 1.0;\n    }\n    else\n    {\n        _2538 = _2531;\n    }\n    if (_2538)\n    {\n        return -1.0;\n    }\n    float _2546;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2546 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2546 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2494.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2494.z - ((_2546 * (1.0 + (0.5 * _2464))) / _2445);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2445;\n    float param_5 = _2445 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2464, 3.0)) * 0.5) / _2445;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2924 = int(fa_shadows[25].x + 0.5);\n    if (_2924 < 1)\n    {\n        return 1.0;\n    }\n    float _2939 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2924 - 1;\n    if (_2939 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2951 = _2924 > 1;\n    bool _2958;\n    if (_2951)\n    {\n        _2958 = _2939 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2958 = _2951;\n    }\n    if (_2958)\n    {\n        ci = 1;\n    }\n    bool _2962 = _2924 > 2;\n    bool _2969;\n    if (_2962)\n    {\n        _2969 = _2939 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2969 = _2962;\n    }\n    if (_2969)\n    {\n        ci = 2;\n    }\n    bool _2973 = _2924 > 3;\n    bool _2980;\n    if (_2973)\n    {\n        _2980 = _2939 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2980 = _2973;\n    }\n    if (_2980)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2991 = min(_2924, 4);\n    float _3032;\n    for (int c = ci; c < _2991; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3011 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3011;\n            break;\n        }\n        if (_3011 < 0.0)\n        {\n            continue;\n        }\n        s = _3011;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3032 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3032 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3051 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3032, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2939 - (fa_shadow_split_at(param_7) - _3051)) / _3051, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3083;\n        if ((ci + 1) < _2924)\n        {\n            _3083 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3083 = 1.0;\n        }\n        s = mix(s, _3083, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3191 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3197;\n    if (_3191)\n    {\n        _3197 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3197 = _3191;\n    }\n    if (_3197)\n    {\n        float _3211 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3219 = vec4(fa_world_pos, 1.0);\n        float _3225 = dot(fa_mesh_fs_params[28], _3219);\n        if (_3225 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3244 = vec2(dot(fa_mesh_fs_params[26], _3219), dot(fa_mesh_fs_params[27], _3219)) / vec2(_3225);\n            float _3249 = (_3244.x * 0.5) + 0.5;\n            float _3253;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3253 = (_3244.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3253 = 0.5 - (_3244.y * 0.5);\n            }\n            bool _3269 = _3249 >= 0.0;\n            bool _3275;\n            if (_3269)\n            {\n                _3275 = _3249 < 1.0;\n            }\n            else\n            {\n                _3275 = _3269;\n            }\n            bool _3281;\n            if (_3275)\n            {\n                _3281 = _3253 >= 0.0;\n            }\n            else\n            {\n                _3281 = _3275;\n            }\n            bool _3287;\n            if (_3281)\n            {\n                _3287 = _3253 < 1.0;\n            }\n            else\n            {\n                _3287 = _3281;\n            }\n            if (_3287)\n            {\n                vec4 _3312 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3249, _3253) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3315 = _3312.w > 0.5;\n                bool _3331;\n                if (_3315)\n                {\n                    _3331 = abs(_3211 - _3312.x) <= (((0.00200000009499490261077880859375 * _3211) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3331 = _3315;\n                }\n                if (_3331)\n                {\n                    rt_hit = true;\n                    rt_vis = _3312.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3338 = !rt_hit;\n    bool _3345;\n    if (!_3338)\n    {\n        _3345 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3345 = _3338;\n    }\n    if (_3345)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3361;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3361 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3361 = rt_vis;\n        }\n        return _3361;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5289 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5296;\n    if (!_5289)\n    {\n        _5296 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5296 = _5289;\n    }\n    if (_5296)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5309 = fa_light_texel(param);\n    float _5310 = _5309.y;\n    float len = _5310;\n    if (_5310 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5322 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5331 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5322);\n    if (_5331 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5337 = len;\n    float _5340 = min(_5337, 0.89999997615814208984375 * dist);\n    len = _5340;\n    float _5345 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5322);\n    float _5350 = _5345 + (0.5 * _5340);\n    vec3 _5356 = world + (gn * _5345);\n    float _5358 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5419;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5373 = (float(k) + _5358) * 0.083333335816860198974609375;\n        vec3 _5381 = _5356 + (l * (_5373 * len));\n        vec4 _5387 = vec4(_5381, 1.0);\n        float _5392 = dot(fa_mesh_fs_params[28], _5387);\n        if (_5392 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5410 = vec2(dot(fa_mesh_fs_params[26], _5387), dot(fa_mesh_fs_params[27], _5387)) / vec2(_5392);\n        float _5414 = _5410.x * 0.5;\n        float _5415 = _5414 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5419 = (_5410.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5419 = 0.5 - (_5410.y * 0.5);\n        }\n        bool _5435 = _5415 < 0.0;\n        bool _5442;\n        if (!_5435)\n        {\n            _5442 = _5415 >= 1.0;\n        }\n        else\n        {\n            _5442 = _5435;\n        }\n        bool _5449;\n        if (!_5442)\n        {\n            _5449 = _5419 < 0.0;\n        }\n        else\n        {\n            _5449 = _5442;\n        }\n        bool _5456;\n        if (!_5449)\n        {\n            _5456 = _5419 >= 1.0;\n        }\n        else\n        {\n            _5456 = _5449;\n        }\n        if (_5456)\n        {\n            break;\n        }\n        vec4 _5480 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5415, _5419) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5480.w < 0.5)\n        {\n            continue;\n        }\n        float _5498 = (dot(fa_mesh_fs_params[29].xyz, _5381) + fa_mesh_fs_params[29].w) - _5480.x;\n        if ((_5498 > _5345) && (_5498 < _5350))\n        {\n            occ = max(occ, (1.0 - (_5373 * _5373)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5415, 0.5 - _5414), min(_5419, 1.0 - _5419))));\n        }\n    }\n    return 1.0 - (occ * _5331);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5630 = fa_baked_keep(param);\n    if (_5630 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5656 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _7609 = _5656.color;\n    float _7610 = _5656.attenuation;\n    float _7611 = _5656.shadow;\n    bool _5659 = _5656.type == 0;\n    if (_5659 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5656.direction;\n        float _5670 = fa_shadow_factor(param_5, param_6);\n        _7611 = _5670;\n        _7609 *= _5670;\n    }\n    else\n    {\n        bool _5681 = _5656.type != 0;\n        bool _5687;\n        if (_5681)\n        {\n            _5687 = _7610 > 0.0;\n        }\n        else\n        {\n            _5687 = _5681;\n        }\n        if (_5687)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5656.direction;\n            float _5706 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _7611 = _5706;\n            _7609 *= _5706;\n        }\n    }\n    bool _5716 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5722;\n    if (_5716)\n    {\n        _5722 = _7610 > 0.0;\n    }\n    else\n    {\n        _5722 = _5716;\n    }\n    if (_5722)\n    {\n        float _5729;\n        if (_5659)\n        {\n            _5729 = 1000000000.0;\n        }\n        else\n        {\n            _5729 = _5656._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5656.direction;\n        float param_18 = _5729;\n        float _5747 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _7611 *= _5747;\n        _7609 *= _5747;\n    }\n    float _5760 = _7610;\n    float _5761 = _5760 * _5630;\n    _7610 = _5761;\n    vec3 _5765 = _7609;\n    vec3 _5766 = _5765 * _5630;\n    _7609 = _5766;\n    return LightSample(_5656.direction, _5766, _5761, _7611, _5656._distance, _5656.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3111 = int(fa_shadows[25].x + 0.5);\n    float _3121 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3126 = _3111 > 0;\n    bool _3135;\n    if (_3126)\n    {\n        int param = _3111 - 1;\n        _3135 = _3121 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3135 = _3126;\n    }\n    if (_3135)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3141 = _3111 > 1;\n        bool _3148;\n        if (_3141)\n        {\n            _3148 = _3121 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3148 = _3141;\n        }\n        if (_3148)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3154 = _3111 > 2;\n        bool _3161;\n        if (_3154)\n        {\n            _3161 = _3121 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3161 = _3154;\n        }\n        if (_3161)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3167 = _3111 > 3;\n        bool _3174;\n        if (_3167)\n        {\n            _3174 = _3121 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3174 = _3167;\n        }\n        if (_3174)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _7294 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7294 = -_7294;\n    }\n    vec3 _6917 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _7294, fa_world_tangent, fa_uv, fa_vertex_color, _6917, gl_FrontFacing);\n    Surface _6925 = fa_standard_surface(param_1);\n    vec3 _7333 = _6925.albedo;\n    float _7334 = _6925.alpha;\n    vec3 _7335 = _6925.normal;\n    float _7336 = _6925.metallic;\n    float _7337 = _6925.roughness;\n    float _7338 = _6925.occlusion;\n    vec3 _7339 = _6925.emission;\n    float _7340 = _6925.clearcoat;\n    float _7341 = _6925.clearcoat_roughness;\n    vec3 _7342 = _6925.sheen_color;\n    float _7343 = _6925.sheen_roughness;\n    float _7344 = _6925.anisotropy;\n    float _7345 = _6925.anisotropy_rotation;\n    float _7346 = _6925.specular;\n    float _7347 = _6925.ior;\n    vec3 _7348 = _6925.specular_color;\n    float _7349 = _6925.transmission;\n    float _7350 = _6925.thickness;\n    vec3 _7351 = _6925.attenuation_color;\n    float _7352 = _6925.attenuation_distance;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _7294, fa_world_tangent, fa_uv, fa_vertex_color, _6917, gl_FrontFacing);\n    Surface param_3 = _6925;\n    surface(param_2, param_3);\n    _7333 = param_3.albedo;\n    _7334 = param_3.alpha;\n    _7335 = param_3.normal;\n    _7336 = param_3.metallic;\n    _7337 = param_3.roughness;\n    _7338 = param_3.occlusion;\n    _7339 = param_3.emission;\n    _7340 = param_3.clearcoat;\n    _7341 = param_3.clearcoat_roughness;\n    _7342 = param_3.sheen_color;\n    _7343 = param_3.sheen_roughness;\n    _7344 = param_3.anisotropy;\n    _7345 = param_3.anisotropy_rotation;\n    _7346 = param_3.specular;\n    _7347 = param_3.ior;\n    _7348 = param_3.specular_color;\n    _7349 = param_3.transmission;\n    _7350 = param_3.thickness;\n    _7351 = param_3.attenuation_color;\n    _7352 = param_3.attenuation_distance;\n    vec3 param_4 = fa_world_pos;\n    vec3 param_5 = _7294;\n    vec3 param_6 = param_3.albedo;\n    vec3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _7333 = param_6;\n    _7335 = param_7;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _7333;\n    }\n    else\n    {\n        vec3 _6964 = _7335;\n        vec3 _6965 = normalize(_6964);\n        _7335 = _6965;\n        vec3 param_8 = _6965;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _7294, fa_world_tangent, fa_uv, fa_vertex_color, _6917, gl_FrontFacing);\n        Surface param_10 = Surface(_7333, _7334, _7335, _7336, _7337, _7338, _7339, _7340, _7341, _7342, _7343, _7344, _7345, _7346, _7347, _7348, _7349, _7350, _7351, _7352);\n        vec3 param_11 = fa_indirect_diffuse(param_8);\n        vec3 lit = ambient(param_9, param_10, param_11);\n        int _6984 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _6984; ln++)\n        {\n            int param_12 = ln;\n            int _6997 = fa_cl_light(param_12);\n            int param_13 = _6997;\n            if (fa_baked_keep(param_13) <= 0.0)\n            {\n                continue;\n            }\n            int param_14 = _6997;\n            vec3 param_15 = fa_world_pos;\n            vec3 param_16 = _7294;\n            LightSample _7013 = fa_light_shadowed(param_14, param_15, param_16);\n            SurfaceInput param_17 = SurfaceInput(fa_world_pos, _7294, fa_world_tangent, fa_uv, fa_vertex_color, _6917, gl_FrontFacing);\n            Surface param_18 = Surface(_7333, _7334, _7335, _7336, _7337, _7338, _7339, _7340, _7341, _7342, _7343, _7344, _7345, _7346, _7347, _7348, _7349, _7350, _7351, _7352);\n            LightSample param_19 = _7013;\n            lit += light(param_17, param_18, param_19);\n        }\n        result = lit;\n    }\n    vec3 _7028 = result;\n    vec3 _7029 = _7028 + _7339;\n    result = _7029;\n    vec3 param_20 = _7029;\n    vec3 param_21 = fa_world_pos;\n    result = fa_shadow_debug(param_20, param_21);\n    bool _7038 = fa_mesh_fs_params[7].w > 0.0;\n    bool _7045;\n    if (!_7038)\n    {\n        _7045 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _7045 = _7038;\n    }\n    if (_7045)\n    {\n        vec3 _7054 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _7060 = dot(_7054, fa_mesh_fs_params[9].xyz);\n        bool _7064 = fa_mesh_fs_params[9].w > 0.5;\n        float _7065;\n        if (_7064)\n        {\n            _7065 = _7060;\n        }\n        else\n        {\n            _7065 = length(_7054);\n        }\n        float _7077 = _7065 - fa_mesh_fs_params[8].x;\n        if (_7077 > 0.0)\n        {\n            float _7086 = fa_mesh_fs_params[7].w * _7077;\n            float tau = _7086 * _7086;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _7102;\n                if (_7064)\n                {\n                    _7102 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _7060);\n                }\n                else\n                {\n                    _7102 = fa_mesh_fs_params[0].y;\n                }\n                float _7123 = mix(_7102, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _7065, 0.0, 1.0));\n                float _7127 = fa_world_pos.y - _7123;\n                float _7132 = _7123 - fa_mesh_fs_params[8].z;\n                float _7137 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _7140 = _7132 <= 0.0;\n                bool _7141 = !_7140;\n                bool _7147;\n                if (_7141)\n                {\n                    _7147 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7147 = _7140;\n                }\n                float _7148;\n                if (_7147)\n                {\n                    _7148 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _7148 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _7132, 80.0));\n                }\n                bool _7175;\n                if (_7141)\n                {\n                    _7175 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7175 = _7140;\n                }\n                float _7176;\n                if (_7175)\n                {\n                    _7176 = fa_mesh_fs_params[8].y * _7132;\n                }\n                else\n                {\n                    _7176 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7132, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _7201 = _7137 <= 0.0;\n                bool _7208;\n                if (!_7201)\n                {\n                    _7208 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7208 = _7201;\n                }\n                float _7209;\n                if (_7208)\n                {\n                    _7209 = fa_mesh_fs_params[8].y * _7137;\n                }\n                else\n                {\n                    _7209 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7137, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _7236;\n                if (abs(_7127) < 0.001000000047497451305389404296875)\n                {\n                    _7236 = _7148;\n                }\n                else\n                {\n                    _7236 = (_7209 - _7176) / _7127;\n                }\n                tau += (_7077 * max(_7236, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    fa_frag_color = vec4(result, _7334);\n}\n\n",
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
            "inst_name": "_500",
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
            "inst_name": "_2152",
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
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _97 = cross(model[1].xyz, model[2].xyz);\n    float _101 = (dot(model[0].xyz, _97) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_97 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _101, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _101), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _231;\n    if (has_prev)\n    {\n        _231 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _231 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _246 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _455 = _246.world_pos;\n    mat4 _250 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _257 = vec4(_455, 1.0);\n    fa_world_pos = _455;\n    fa_world_normal = _246.world_normal;\n    fa_world_tangent = _246.world_tangent;\n    fa_uv = _246.uv;\n    fa_vertex_color = _246.color;\n    fa_pre_depth = -(_250 * _257).z;\n    fa_pre_r0 = vec3(_250[0].x, _250[1].x, _250[2].x);\n    fa_pre_r1 = vec3(_250[0].y, _250[1].y, _250[2].y);\n    fa_pre_r2 = vec3(_250[0].z, _250[1].z, _250[2].z);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _257;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_231)\n    {\n        vec4 _330 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _257).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_455 + (fa_prev_model() * _330).xyz) - (model * _330).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[54];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _172 = fa_linear_to_srgb(param);\n        c = _172;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _181 = fa_srgb_to_linear(param_1);\n            c = _181;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _230 = fa_tex_fix(param_2, param_3);\n    vec4 _889 = base_t;\n    _889.x = _230.x;\n    _889.y = _230.y;\n    _889.z = _230.z;\n    base_t = _889;\n    vec4 _246 = (_889 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _844 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _282 = fa_tex_fix(param_6, param_7);\n        vec3 _286 = (_282 * 2.0) - vec3(1.0);\n        vec2 _291 = _286.xy * fa_mesh_fs_params[6].x;\n        vec3 _897 = _286;\n        _897.x = _291.x;\n        _897.y = _291.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _897;\n        _844 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _322 = fa_tex_fix(param_12, param_13);\n    vec4 _900 = mrt;\n    _900.x = _322.x;\n    _900.y = _322.y;\n    _900.z = _322.z;\n    mrt = _900;\n    vec4 _354 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _354.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _366 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _398 = fa_tex_fix(param_20, param_21);\n    float _849 = fa_mesh_fs_params[20].x;\n    float _850 = fa_mesh_fs_params[20].y;\n    float _853 = fa_mesh_fs_params[20].z;\n    float _852 = fa_mesh_fs_params[21].w;\n    float _855 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _849 *= _366.y;\n            _850 *= _366.z;\n            _852 *= _354.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _853 *= mrt.x;\n            _855 *= mrt.w;\n        }\n    }\n    return Surface(_246.xyz, _246.w, _844, clamp(fa_mesh_fs_params[5].x * _322.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _322.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_366.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _398), _849, _850, fa_mesh_fs_params[21].xyz, _852, _853, fa_mesh_fs_params[20].w, _855, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _739 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _739 = -_739;\n    }\n    vec3 _550 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _739, fa_world_tangent, fa_uv, fa_vertex_color, _550, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _739, fa_world_tangent, fa_uv, fa_vertex_color, _550, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    vec3 _565 = normalize(param_2.normal);\n    vec3 _580 = normalize(vec3(dot(fa_pre_r0, _565), dot(fa_pre_r1, _565), dot(fa_pre_r2, _565)));\n    float _592 = _580.z;\n    vec2 e = _580.xy / vec2((abs(_580.x) + abs(_580.y)) + abs(_592));\n    if (_592 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _636 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _643;\n    if (_636)\n    {\n        _643 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _643 = _636;\n    }\n    if (_643)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_skin[192];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_prev_pal_tex_fa_prev_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _204 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_204 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_204 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_204 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _113 = cross(model[1].xyz, model[2].xyz);\n    float _117 = (dot(model[0].xyz, _113) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_113 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _117, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _117), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_prev_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _332 = base + (int((joints[i] * 255.0) + 0.5) * 3);\n        int param = _332;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _332 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _332 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _475;\n    if (has_prev)\n    {\n        _475 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _475 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _490 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _720 = _490.world_pos;\n    mat4 _494 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _501 = vec4(_720, 1.0);\n    fa_world_pos = _720;\n    fa_world_normal = _490.world_normal;\n    fa_world_tangent = _490.world_tangent;\n    fa_uv = _490.uv;\n    fa_vertex_color = _490.color;\n    fa_pre_depth = -(_494 * _501).z;\n    fa_pre_r0 = vec3(_494[0].x, _494[1].x, _494[2].x);\n    fa_pre_r1 = vec3(_494[0].y, _494[1].y, _494[2].y);\n    fa_pre_r2 = vec3(_494[0].z, _494[1].z, _494[2].z);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _501;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_475)\n    {\n        vec4 _574 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _501).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_720 + (fa_prev_model() * _574).xyz) - (model * _574).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[54];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _172 = fa_linear_to_srgb(param);\n        c = _172;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _181 = fa_srgb_to_linear(param_1);\n            c = _181;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _230 = fa_tex_fix(param_2, param_3);\n    vec4 _889 = base_t;\n    _889.x = _230.x;\n    _889.y = _230.y;\n    _889.z = _230.z;\n    base_t = _889;\n    vec4 _246 = (_889 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _844 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _282 = fa_tex_fix(param_6, param_7);\n        vec3 _286 = (_282 * 2.0) - vec3(1.0);\n        vec2 _291 = _286.xy * fa_mesh_fs_params[6].x;\n        vec3 _897 = _286;\n        _897.x = _291.x;\n        _897.y = _291.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _897;\n        _844 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _322 = fa_tex_fix(param_12, param_13);\n    vec4 _900 = mrt;\n    _900.x = _322.x;\n    _900.y = _322.y;\n    _900.z = _322.z;\n    mrt = _900;\n    vec4 _354 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _354.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _366 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _398 = fa_tex_fix(param_20, param_21);\n    float _849 = fa_mesh_fs_params[20].x;\n    float _850 = fa_mesh_fs_params[20].y;\n    float _853 = fa_mesh_fs_params[20].z;\n    float _852 = fa_mesh_fs_params[21].w;\n    float _855 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _849 *= _366.y;\n            _850 *= _366.z;\n            _852 *= _354.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _853 *= mrt.x;\n            _855 *= mrt.w;\n        }\n    }\n    return Surface(_246.xyz, _246.w, _844, clamp(fa_mesh_fs_params[5].x * _322.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _322.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_366.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _398), _849, _850, fa_mesh_fs_params[21].xyz, _852, _853, fa_mesh_fs_params[20].w, _855, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _739 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _739 = -_739;\n    }\n    vec3 _550 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _739, fa_world_tangent, fa_uv, fa_vertex_color, _550, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _739, fa_world_tangent, fa_uv, fa_vertex_color, _550, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    vec3 _565 = normalize(param_2.normal);\n    vec3 _580 = normalize(vec3(dot(fa_pre_r0, _565), dot(fa_pre_r1, _565), dot(fa_pre_r2, _565)));\n    float _592 = _580.z;\n    vec2 e = _580.xy / vec2((abs(_580.x) + abs(_580.y)) + abs(_592));\n    if (_592 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _636 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _643;\n    if (_636)\n    {\n        _643 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _643 = _636;\n    }\n    if (_643)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
