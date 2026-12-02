{
  "format": "factoria.shader/1",
  "engine": "0.42.1",
  "template": "be65d94785e7b88e420a6681c0731cf2a704ae732b7e81d255f567111d9d6d75",
  "slang": "glsl430",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _69 = cross(model[1].xyz, model[2].xyz);\n    float _75 = (dot(model[0].xyz, _69) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_69 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _75, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _75), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _160 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _270 = _160.world_pos;\n    fa_world_pos = _270;\n    fa_world_normal = _160.world_normal;\n    fa_world_tangent = _160.world_tangent;\n    fa_uv = _160.uv;\n    fa_vertex_color = _160.color;\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_270, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4448[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 9) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1399 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1406;\n    if (!_1399)\n    {\n        _1406 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1406 = _1399;\n    }\n    bool _1414;\n    if (!_1406)\n    {\n        _1414 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1414 = _1406;\n    }\n    bool _1421;\n    if (!_1414)\n    {\n        _1421 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1421 = _1414;\n    }\n    bool _1428;\n    if (!_1421)\n    {\n        _1428 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1428 = _1421;\n    }\n    if (_1428)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1438 = vec4(world_pos, 1.0);\n    float _1444 = dot(fa_mesh_fs_params[16], _1438);\n    if (!(_1444 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1466 = vec2(dot(fa_mesh_fs_params[14], _1438), dot(fa_mesh_fs_params[15], _1438)) / vec2(_1444);\n    int _1470 = int(fa_mesh_fs_params[18].x);\n    int _1474 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1474) + clamp(int(floor(((_1466.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1474 - 1)) * _1470)) + clamp(int(floor(((_1466.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1470 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1550 = fa_cluster_texel(param);\n    return ivec2(int(_1550.x), int(_1550.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5284 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5287 = fwidth(_5284);\n    bool _5290 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5297;\n    if (!_5290)\n    {\n        _5297 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5297 = _5290;\n    }\n    if (_5297)\n    {\n        fa_rt_slope = min(1.5 * _5287, 0.100000001490116119384765625 * _5284);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5313 = fa_cluster_lookup(param);\n    fa_cl_slot = _5313.x;\n    fa_cl_local = _5313.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5689 = fa_linear_to_srgb(param);\n        c = _5689;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5697 = fa_srgb_to_linear(param_1);\n            c = _5697;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _351;\n    if (i.front_facing)\n    {\n        _351 = i.world_normal;\n    }\n    else\n    {\n        _351 = -i.world_normal;\n    }\n    vec3 _375 = normalize(i.world_tangent.xyz - (_351 * dot(_351, i.world_tangent.xyz)));\n    vec3 _403 = normalize(((_375 * m.x) + ((cross(_351, _375) * i.world_tangent.w) * m.y)) + (_351 * m.z));\n    vec3 _406;\n    if (i.front_facing)\n    {\n        _406 = _403;\n    }\n    else\n    {\n        _406 = -_403;\n    }\n    return _406;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _5729 = fa_tex_fix(param_2, param_3);\n    vec4 _6900 = base_t;\n    _6900.x = _5729.x;\n    _6900.y = _5729.y;\n    _6900.z = _5729.z;\n    base_t = _6900;\n    vec4 _5743 = (_6900 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6682 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _5777 = fa_tex_fix(param_6, param_7);\n        vec3 _5780 = (_5777 * 2.0) - vec3(1.0);\n        vec2 _5785 = _5780.xy * fa_mesh_fs_params[6].x;\n        vec3 _6908 = _5780;\n        _6908.x = _5785.x;\n        _6908.y = _5785.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _6908;\n        _6682 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _5815 = fa_tex_fix(param_12, param_13);\n    vec4 _6911 = mrt;\n    _6911.x = _5815.x;\n    _6911.y = _5815.y;\n    _6911.z = _5815.z;\n    mrt = _6911;\n    vec4 _5845 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _5845.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _5856 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _5888 = fa_tex_fix(param_20, param_21);\n    float _6687 = fa_mesh_fs_params[20].x;\n    float _6688 = fa_mesh_fs_params[20].y;\n    float _6691 = fa_mesh_fs_params[20].z;\n    float _6690 = fa_mesh_fs_params[21].w;\n    float _6693 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6687 *= _5856.y;\n            _6688 *= _5856.z;\n            _6690 *= _5845.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6691 *= mrt.x;\n            _6693 *= mrt.w;\n        }\n    }\n    return Surface(_5743.xyz, _5743.w, _6682, clamp(fa_mesh_fs_params[5].x * _5815.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _5815.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_5856.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _5888), _6687, _6688, fa_mesh_fs_params[21].xyz, _6690, _6691, fa_mesh_fs_params[20].w, _6693, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1630 = rect.zw - rect.xy;\n    vec2 _1634 = _1630 * atlas;\n    vec2 _1638 = ddx * _1634;\n    vec2 _1642 = ddy * _1634;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1630), clamp(0.5 * log2(max(max(dot(_1638, _1638), dot(_1642, _1642)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1675 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1682;\n    if (!_1675)\n    {\n        _1682 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1682 = _1675;\n    }\n    if (_1682)\n    {\n        return;\n    }\n    vec3 _1688 = dFdx(world_pos);\n    vec3 _1691 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1695 = fa_cluster_texel(param);\n    int _1699 = int(_1695.w);\n    if (_1699 < 1)\n    {\n        return;\n    }\n    int _1709 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1709;\n    vec4 _1713 = fa_light_texel(param_1);\n    vec2 _1716 = _1713.yz;\n    int _1720 = int(_1713.w);\n    int param_2 = _1709 + 1;\n    vec4 _1725 = fa_light_texel(param_2);\n    float _1726 = _1725.x;\n    int _1732 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1736 = int(_1695.z);\n    vec3 _2001;\n    for (int k = 0; k < _1699; k++)\n    {\n        int _1749 = _1736 + k;\n        int param_3 = _1720 + (_1749 >> 2);\n        int _1766 = (_1709 + 2) + (int(fa_light_texel(param_3)[_1749 & 3]) * 7);\n        int param_4 = _1766 + 6;\n        vec4 _1771 = fa_light_texel(param_4);\n        if (((int(_1771.w + 0.5) >> _1732) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1766;\n        vec4 _1786 = fa_light_texel(param_5);\n        int param_6 = _1766 + 1;\n        vec4 _1791 = fa_light_texel(param_6);\n        int param_7 = _1766 + 2;\n        vec4 _1796 = fa_light_texel(param_7);\n        vec3 _1799 = _1786.xyz;\n        float _1804 = dot(_1799, world_pos) + _1786.w;\n        vec3 _1806 = _1791.xyz;\n        float _1811 = dot(_1806, world_pos) + _1791.w;\n        vec3 _1813 = _1796.xyz;\n        float _1818 = dot(_1813, world_pos) + _1796.w;\n        bool _1823 = abs(_1804) > 0.5;\n        bool _1831;\n        if (!_1823)\n        {\n            _1831 = abs(_1811) > 0.5;\n        }\n        else\n        {\n            _1831 = _1823;\n        }\n        bool _1839;\n        if (!_1831)\n        {\n            _1839 = abs(_1818) > 0.5;\n        }\n        else\n        {\n            _1839 = _1831;\n        }\n        if (_1839)\n        {\n            continue;\n        }\n        float _1854 = clamp(dot(geo_normal, normalize(_1813)) * _1771.z, 0.0, 1.0);\n        if (_1854 <= 0.0)\n        {\n            continue;\n        }\n        float _1874 = (clamp((0.5 - abs(_1818)) * 10.0, 0.0, 1.0) * _1854) * _1771.x;\n        vec2 _1882 = vec2(_1804 + 0.5, 0.5 - _1811);\n        vec2 _1892 = vec2(dot(_1799, _1688), dot(_1806, _1688));\n        vec2 _1902 = vec2(dot(_1799, _1691), dot(_1806, _1691));\n        int param_8 = _1766 + 5;\n        vec4 _1907 = fa_light_texel(param_8);\n        int param_9 = _1766 + 3;\n        vec4 _1912 = fa_light_texel(param_9);\n        int param_10 = _1766 + 4;\n        vec4 _1917 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1907.xyz;\n        bool _1927 = _1912.z > _1912.x;\n        if (_1927)\n        {\n            vec4 param_11 = _1912;\n            vec2 param_12 = _1882;\n            vec2 param_13 = _1716;\n            vec2 param_14 = _1892;\n            vec2 param_15 = _1902;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1726 > 0.5) && (_1726 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1953 = fa_dc_to_linear(param_16);\n                vec4 _6770 = tx;\n                _6770.x = _1953.x;\n                _6770.y = _1953.y;\n                _6770.z = _1953.z;\n                tx = _6770;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1874 * tex_a) * _1907.w, 0.0, 1.0)));\n        if (_1917.z > _1917.x)\n        {\n            vec4 param_17 = _1917;\n            vec2 param_18 = _1882;\n            vec2 param_19 = _1716;\n            vec2 param_20 = _1892;\n            vec2 param_21 = _1902;\n            vec4 _1997 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1726 > 1.5)\n            {\n                vec3 param_22 = _1997.xyz;\n                vec3 _2007 = fa_dc_to_srgb(param_22);\n                _2001 = _2007;\n            }\n            else\n            {\n                _2001 = _1997.xyz;\n            }\n            vec3 _2016 = (_2001 * 2.0) - vec3(1.0);\n            vec2 _2021 = _2016.xy * _1771.y;\n            vec3 _2043 = (normalize(_1799) * _2021.x) + (normalize(_1806) * _2021.y);\n            vec3 _2046 = normalize(normal);\n            normal = normalize(mix(_2046, normalize((_2046 * max(_2016.z, 0.0500000007450580596923828125)) + (_2043 - (_2046 * dot(_2046, _2043)))), vec3(clamp(_1874 * (_1927 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5254;\n    if (fa_lm.z > 0.5)\n    {\n        _5254 = 0.0;\n    }\n    else\n    {\n        _5254 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5265 = _5254 < 1.0;\n    bool _5271;\n    if (_5265)\n    {\n        int param = li;\n        _5271 = fa_light_baked(param);\n    }\n    else\n    {\n        _5271 = _5265;\n    }\n    return _5271 ? _5254 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _648 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _661 = (c - (ru * hx)) - p;\n        vec3 _667 = ru * (2.0 * hx);\n        float _673 = max(dot(_667, _667), 9.9999999392252902907785028219223e-09);\n        float _677 = dot(_661, _667);\n        float t = clamp((-_677) / _673, 0.0, 1.0);\n        if (_648)\n        {\n            float _692 = dot(r, _667);\n            float _698 = _673 - (_692 * _692);\n            if (abs(_698) > (9.9999997473787516355514526367188e-06 * _673))\n            {\n                t = clamp(((dot(r, _661) * _692) - _677) / _698, 0.0, 1.0);\n            }\n        }\n        return (p + _661) + (_667 * t);\n    }\n    vec3 q = p;\n    float _730 = dot(r, axis);\n    bool _738;\n    if (_648)\n    {\n        _738 = abs(_730) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _738 = _648;\n    }\n    if (_738)\n    {\n        float _748 = dot(c - p, axis) / _730;\n        if (_748 > 0.0)\n        {\n            q = p + (r * _748);\n        }\n    }\n    vec3 _761 = q - c;\n    vec2 xy = vec2(dot(_761, ru), dot(_761, uu));\n    if (shape > 0.5)\n    {\n        float _776 = length(xy);\n        if (_776 > hx)\n        {\n            xy *= (hx / _776);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _568 = dot(d, right);\n    float _572 = dot(d, up);\n    float _583;\n    if (((_568 * _568) + (_572 * _572)) > 1.0000000133514319600180897396058e-10)\n    {\n        _583 = atan(_572, _568) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _583 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_583 - floor(_583)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _418 = abs(d);\n    float _420 = _418.x;\n    float _422 = _418.y;\n    bool _423 = _420 >= _422;\n    bool _431;\n    if (_423)\n    {\n        _431 = _420 >= _418.z;\n    }\n    else\n    {\n        _431 = _423;\n    }\n    int _432;\n    if (_431)\n    {\n        _432 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _446;\n        if (_422 >= _418.z)\n        {\n            _446 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _446 = (d.z > 0.0) ? 4 : 5;\n        }\n        _432 = _446;\n    }\n    return _432;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _814 = fa_light_base(param);\n    bool _818 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _814;\n    vec4 _822 = fa_light_texel(param_1);\n    int param_2 = _814 + 1;\n    vec4 _827 = fa_light_texel(param_2);\n    float _830 = _827.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _842 = _818 && (_830 > 2.5);\n    fa_light_is_area = _842;\n    bool _844 = _830 < 0.5;\n    vec3 l;\n    if (_844)\n    {\n        l = normalize(_822.xyz);\n        if (_818)\n        {\n            int param_3 = _814 + 6;\n            vec4 _858 = fa_light_texel(param_3);\n            if (_858.z > 0.5)\n            {\n                int param_4 = _814 + 4;\n                vec4 _868 = fa_light_texel(param_4);\n                int param_5 = _814 + 5;\n                vec4 _873 = fa_light_texel(param_5);\n                vec2 param_6 = _858.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _868.xyz) * _868.w, (-dot(world_pos, _873.xyz)) * _873.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _903 = _822.xyz;\n        vec3 _905 = _903 - world_pos;\n        vec3 to_light = _905;\n        float _908 = length(_905);\n        float reach = _908;\n        bool front = true;\n        if (_842)\n        {\n            int param_8 = _814 + 7;\n            reach = max(_908 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _814 + 4;\n            vec4 _932 = fa_light_texel(param_9);\n            int param_10 = _814 + 5;\n            vec4 _937 = fa_light_texel(param_10);\n            int param_11 = _814 + 6;\n            vec4 _942 = fa_light_texel(param_11);\n            float _943 = _942.w;\n            int param_12 = _814 + 2;\n            vec3 _950 = normalize(fa_light_texel(param_12).xyz);\n            bool _952 = _943 > 1.5;\n            bool _960;\n            if (!_952)\n            {\n                _960 = dot(_950, to_light) < 0.0;\n            }\n            else\n            {\n                _960 = _952;\n            }\n            front = _960;\n            vec3 r = vec3(0.0);\n            vec3 _969 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _973 = dot(n, n) > 0.5;\n            bool _981;\n            if (_973)\n            {\n                _981 = dot(_969, _969) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _981 = _973;\n            }\n            if (_981)\n            {\n                r = reflect(-normalize(_969), normalize(n));\n            }\n            vec3 param_13 = _903;\n            vec3 param_14 = _950;\n            vec3 param_15 = _932.xyz;\n            vec3 param_16 = _937.xyz;\n            float param_17 = _932.w;\n            float param_18 = _937.w;\n            float param_19 = _943;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1017 = length(to_light);\n        dist = _1017;\n        l = to_light / vec3(max(_1017, 9.9999997473787516355514526367188e-05));\n        float _1031 = reach / max(_822.w, 0.001000000047497451305389404296875);\n        float _1037 = clamp(1.0 - (_1031 * _1031), 0.0, 1.0);\n        float _1039;\n        if (front)\n        {\n            _1039 = _1037 * _1037;\n        }\n        else\n        {\n            _1039 = 0.0;\n        }\n        atten = _1039;\n        bool _1050 = _830 < 2.5;\n        if ((_830 > 1.5) && _1050)\n        {\n            int param_22 = _814 + 2;\n            vec4 _1058 = fa_light_texel(param_22);\n            float _1068 = _1058.w;\n            int param_23 = _814 + 3;\n            vec4 _1073 = fa_light_texel(param_23);\n            float _1074 = _1073.x;\n            float cos_inner = _1074;\n            if (_1074 > 1.5)\n            {\n                cos_inner = mix(_1068, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1068, cos_inner, dot(-l, normalize(_1058.xyz)));\n        }\n        if (_818 && (_830 < 1.5))\n        {\n            int param_24 = _814 + 6;\n            vec4 _1098 = fa_light_texel(param_24);\n            if (_1098.z > 0.5)\n            {\n                vec3 _1106 = -to_light;\n                int param_25 = _814 + 4;\n                int param_26 = _814 + 5;\n                vec3 _1120 = fa_light_texel(param_25).xyz;\n                vec3 _1124 = fa_light_texel(param_26).xyz;\n                vec3 _1133 = vec3(dot(_1106, _1120), dot(_1106, _1124), dot(_1106, cross(_1120, _1124)));\n                vec3 param_27 = _1133;\n                int _1137 = fa_cube_face(param_27);\n                int param_28 = _1137;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1164 = vec2(dot(_1133, cross(param_29, param_30)), dot(_1133, param_30)) / vec2(max(dot(_1133, param_29), 9.9999997473787516355514526367188e-05));\n                int _1168 = _1137 / 3;\n                vec2 param_31 = _1098.xy + (vec2(float(_1137 - (_1168 * 3)), float(_1168)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1164.x), 0.5 - (0.5 * _1164.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _814 + 7;\n            vec4 _1198 = fa_light_texel(param_33);\n            if (_1198.z > 0.5)\n            {\n                int param_34 = _814 + 2;\n                int param_35 = _814 + 4;\n                int param_36 = _814 + 5;\n                vec2 param_37 = _1198.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_818 && _1050)\n            {\n                int param_42 = _814 + 6;\n                vec4 _1245 = fa_light_texel(param_42);\n                int param_43 = _814 + 7;\n                vec4 _1250 = fa_light_texel(param_43);\n                bool _1253 = _1245.z > 0.5;\n                bool _1260;\n                if (!_1253)\n                {\n                    _1260 = _1250.z > 0.5;\n                }\n                else\n                {\n                    _1260 = _1253;\n                }\n                if (_1260)\n                {\n                    int param_44 = _814 + 2;\n                    vec4 _1267 = fa_light_texel(param_44);\n                    vec3 _1271 = normalize(_1267.xyz);\n                    int param_45 = _814 + 4;\n                    vec4 _1276 = fa_light_texel(param_45);\n                    int param_46 = _814 + 5;\n                    vec4 _1281 = fa_light_texel(param_46);\n                    if (_1253)\n                    {\n                        vec3 _1289 = -to_light;\n                        float _1296 = _1267.w;\n                        float _1312 = 0.5 / max(dot(_1289, _1271) * (sqrt(max(1.0 - (_1296 * _1296), 0.0)) / max(_1296, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1245.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1289, _1276.xyz) * _1312), 0.5 - (dot(_1289, _1281.xyz) * _1312));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1250.z > 0.5)\n                    {\n                        vec2 param_49 = _1250.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1271;\n                        vec3 param_52 = _1276.xyz;\n                        vec3 param_53 = _1281.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6488 = _827.xyz * atten;\n    if (_818)\n    {\n        _6488 *= fa_light_tint;\n    }\n    int _1381;\n    if (_844)\n    {\n        _1381 = 0;\n    }\n    else\n    {\n        _1381 = ((_830 > 1.5) && (_830 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6488, atten, 1.0, dist, _1381);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _5512 = n < 0;\n    bool _5519;\n    if (!_5512)\n    {\n        _5519 = n >= fa_light_count();\n    }\n    else\n    {\n        _5519 = _5512;\n    }\n    if (_5519)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5527 = fa_cl_light(param);\n    int param_1 = _5527;\n    float _5531 = fa_baked_keep(param_1);\n    if (_5531 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5527;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _5547 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_5547.direction, _5547.color * _5531, _5547.attenuation * _5531, _5547.shadow, _5547._distance, _5547.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3355 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3358 = _3355.w > 0.5;\n    bool _3368;\n    if (_3358)\n    {\n        _3368 = abs(d - _3355.x) <= tol;\n    }\n    else\n    {\n        _3368 = _3358;\n    }\n    if (_3368)\n    {\n        best = min(best, mod(floor(_3355.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2170 = fa_shadow_depth(param, param_1);\n    float _2174;\n    if (conv.x < 0.5)\n    {\n        _2174 = _2170;\n    }\n    else\n    {\n        _2174 = (conv.y * conv.z) / (conv.z - (_2170 * (conv.z - conv.y)));\n    }\n    return _2174;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2220 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2226 = vec2(cos(_2220), sin(_2220));\n    vec2 dir = _2226;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2235;\n        if (k < 0.0)\n        {\n            _2235 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2235 = k;\n        }\n        float _2254 = clamp((_2235 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2273 = sqrt((float(i) + 0.5) * 0.0625) * _2254;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2273));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2287 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2287 < (zr - (_2273 * plane)))\n            {\n                sum += _2287;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2315 = sum / cnt;\n        float _2325;\n        if (k < 0.0)\n        {\n            _2325 = (-k) / max(_2315, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2325 = k;\n        }\n        radius = clamp(((max(zr - _2315, 0.0) * unit) * _2325) / texel_m, 1.5, 16.0);\n        dir = _2226;\n    }\n    float lit = 0.0;\n    int _2351 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2351; i_1++)\n    {\n        float _2370 = sqrt((float(i_1) + 0.5) / float(_2351)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2370));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2370 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2351);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2575 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2582;\n    if (!_2575)\n    {\n        _2582 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2582 = _2575;\n    }\n    if (_2582)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2595 = fa_light_texel(param);\n    float _2596 = _2595.x;\n    if (_2596 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2605 = int(_2596 + 0.5);\n    int param_1 = _2605;\n    vec4 _2609 = fa_light_texel(param_1);\n    int param_2 = _2605 + 1;\n    vec4 _2614 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2617 = _2609.y;\n    if (_2617 > 0.0)\n    {\n        float _2634 = 1.0 - smoothstep(0.75 * _2617, _2617, length(world - fa_shadows[27].xyz));\n        fade = _2634;\n        if (_2634 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2609.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2658 = (_2605 + 2) + (face * 6);\n    int param_4 = _2658;\n    int param_5 = _2658 + 1;\n    int param_6 = _2658 + 3;\n    vec4 _2672 = fa_light_texel(param_6);\n    int param_7 = _2658 + 4;\n    vec4 _2677 = fa_light_texel(param_7);\n    int param_8 = _2658 + 5;\n    vec4 _2682 = fa_light_texel(param_8);\n    float _2694 = _2682.x * max(dot(_2672, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2699 = clamp(dot(n, l), 0.0, 1.0);\n    float _2722 = clamp(dot(n, _2672.xyz), -1.0, 1.0);\n    float _2741 = min(sqrt(1.0 - (_2722 * _2722)) / max(abs(dot(n, world - lpos)) / max(dot(_2672, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2744 = _2614.y;\n    float _2746;\n    if (_2744 > 0.0)\n    {\n        _2746 = _2744;\n    }\n    else\n    {\n        _2746 = 1.5 * _2694;\n    }\n    vec4 _2766 = vec4(world + (n * (_2746 * sqrt(1.0 - (_2699 * _2699)))), 1.0);\n    float _2770 = dot(_2672, _2766);\n    float _2773 = _2682.y;\n    if (_2770 < _2773)\n    {\n        return 1.0;\n    }\n    vec2 _2788 = vec2(dot(fa_light_texel(param_4), _2766), dot(fa_light_texel(param_5), _2766)) / vec2(_2770);\n    float _2790 = _2788.x;\n    bool _2793 = _2790 < _2677.x;\n    bool _2802;\n    if (!_2793)\n    {\n        _2802 = _2790 > _2677.z;\n    }\n    else\n    {\n        _2802 = _2793;\n    }\n    bool _2811;\n    if (!_2802)\n    {\n        _2811 = _2788.y < _2677.y;\n    }\n    else\n    {\n        _2811 = _2802;\n    }\n    bool _2820;\n    if (!_2811)\n    {\n        _2820 = _2788.y > _2677.w;\n    }\n    else\n    {\n        _2820 = _2811;\n    }\n    if (_2820)\n    {\n        return 1.0;\n    }\n    float _2826 = _2614.x;\n    float _2828;\n    if (_2826 > 0.0)\n    {\n        _2828 = _2826;\n    }\n    else\n    {\n        _2828 = 1.5 * _2694;\n    }\n    vec2 param_9 = _2788;\n    vec4 param_10 = _2677;\n    float param_11 = _2770 - (_2828 * (1.0 + (0.5 * _2741)));\n    float param_12 = _2694;\n    float param_13 = 1.0;\n    float param_14 = _2682.z * 0.25;\n    float param_15 = (_2694 * min(_2741, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2773, _2682.z);\n    int param_17 = int(_2609.z + 0.5);\n    float param_18 = _2609.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3388 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3394;\n    if (_3388)\n    {\n        _3394 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3394 = _3388;\n    }\n    bool _3400;\n    if (_3394)\n    {\n        _3400 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3400 = _3394;\n    }\n    if (_3400)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3412 = fa_light_texel(param);\n        float _3413 = _3412.z;\n        if (_3413 > 0.5)\n        {\n            traced = true;\n            float _3426 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3432 = ((0.00200000009499490261077880859375 * _3426) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3438 = vec4(world, 1.0);\n            float _3443 = dot(fa_mesh_fs_params[28], _3438);\n            if (_3443 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3460 = vec2(dot(fa_mesh_fs_params[26], _3438), dot(fa_mesh_fs_params[27], _3438)) / vec2(_3443);\n                float _3465 = (_3460.x * 0.5) + 0.5;\n                float _3469;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3469 = (_3460.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3469 = 0.5 - (_3460.y * 0.5);\n                }\n                bool _3485 = _3465 >= 0.0;\n                bool _3491;\n                if (_3485)\n                {\n                    _3491 = _3465 < 1.0;\n                }\n                else\n                {\n                    _3491 = _3485;\n                }\n                bool _3497;\n                if (_3491)\n                {\n                    _3497 = _3469 >= 0.0;\n                }\n                else\n                {\n                    _3497 = _3491;\n                }\n                bool _3503;\n                if (_3497)\n                {\n                    _3503 = _3469 < 1.0;\n                }\n                else\n                {\n                    _3503 = _3497;\n                }\n                if (_3503)\n                {\n                    ivec2 _3510 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3521 = clamp(ivec2(vec2(_3465, _3469) * fa_mesh_fs_params[24].zw), ivec2(0), _3510 - ivec2(1));\n                    float _3525;\n                    if (_3413 < 1.5)\n                    {\n                        _3525 = 1.0;\n                    }\n                    else\n                    {\n                        _3525 = (_3413 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3540 = texelFetch(fa_screen_tex_fa_shadow_smp, _3521, 0);\n                    bool _3543 = _3540.w > 0.5;\n                    bool _3553;\n                    if (_3543)\n                    {\n                        _3553 = abs(_3426 - _3540.x) <= _3432;\n                    }\n                    else\n                    {\n                        _3553 = _3543;\n                    }\n                    if (_3553)\n                    {\n                        best = mod(floor(_3540.z / _3525), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3521 + ivec2(-1);\n                        ivec2 param_2 = _3510;\n                        float param_3 = _3426;\n                        float param_4 = _3432;\n                        float param_5 = _3525;\n                        float param_6 = best;\n                        float _3579 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3579;\n                        ivec2 param_7 = _3521 + ivec2(0, -1);\n                        ivec2 param_8 = _3510;\n                        float param_9 = _3426;\n                        float param_10 = _3432;\n                        float param_11 = _3525;\n                        float param_12 = _3579;\n                        float _3594 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3594;\n                        ivec2 param_13 = _3521 + ivec2(1, -1);\n                        ivec2 param_14 = _3510;\n                        float param_15 = _3426;\n                        float param_16 = _3432;\n                        float param_17 = _3525;\n                        float param_18 = _3594;\n                        float _3609 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3609;\n                        ivec2 param_19 = _3521 + ivec2(-1, 0);\n                        ivec2 param_20 = _3510;\n                        float param_21 = _3426;\n                        float param_22 = _3432;\n                        float param_23 = _3525;\n                        float param_24 = _3609;\n                        float _3624 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3624;\n                        ivec2 param_25 = _3521 + ivec2(1, 0);\n                        ivec2 param_26 = _3510;\n                        float param_27 = _3426;\n                        float param_28 = _3432;\n                        float param_29 = _3525;\n                        float param_30 = _3624;\n                        float _3639 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3639;\n                        ivec2 param_31 = _3521 + ivec2(-1, 1);\n                        ivec2 param_32 = _3510;\n                        float param_33 = _3426;\n                        float param_34 = _3432;\n                        float param_35 = _3525;\n                        float param_36 = _3639;\n                        float _3654 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3654;\n                        ivec2 param_37 = _3521 + ivec2(0, 1);\n                        ivec2 param_38 = _3510;\n                        float param_39 = _3426;\n                        float param_40 = _3432;\n                        float param_41 = _3525;\n                        float param_42 = _3654;\n                        float _3669 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3669;\n                        ivec2 param_43 = _3521 + ivec2(1);\n                        ivec2 param_44 = _3510;\n                        float param_45 = _3426;\n                        float param_46 = _3432;\n                        float param_47 = _3525;\n                        float param_48 = _3669;\n                        float _3684 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3684;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3687 = !traced;\n    bool _3694;\n    if (!_3687)\n    {\n        _3694 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3694 = _3687;\n    }\n    if (_3694)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2113;\n    if (i == 0)\n    {\n        _2113 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2129;\n        if (i == 1)\n        {\n            _2129 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2137;\n            if (i == 2)\n            {\n                _2137 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2137 = fa_shadows[24].w;\n            }\n            _2129 = _2137;\n        }\n        _2113 = _2129;\n    }\n    return _2113;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2416 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2421 = clamp(dot(n, l), 0.0, 1.0);\n    float _2427 = sqrt(1.0 - (_2421 * _2421));\n    float _2435 = min(_2427 / max(_2421, 0.20000000298023223876953125), 4.0);\n    float _2440;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2440 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2440 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2465 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2440 * _2427)), 1.0);\n    float _2472 = _2465.x;\n    bool _2475 = _2472 < fa_shadows[ci * 1 + 16].x;\n    bool _2484;\n    if (!_2475)\n    {\n        _2484 = _2472 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2484 = _2475;\n    }\n    bool _2493;\n    if (!_2484)\n    {\n        _2493 = _2465.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2493 = _2484;\n    }\n    bool _2502;\n    if (!_2493)\n    {\n        _2502 = _2465.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2502 = _2493;\n    }\n    bool _2509;\n    if (!_2502)\n    {\n        _2509 = _2465.z > 1.0;\n    }\n    else\n    {\n        _2509 = _2502;\n    }\n    if (_2509)\n    {\n        return -1.0;\n    }\n    float _2517;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2517 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2517 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2465.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2465.z - ((_2517 * (1.0 + (0.5 * _2435))) / _2416);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2416;\n    float param_5 = _2416 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2435, 3.0)) * 0.5) / _2416;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2895 = int(fa_shadows[25].x + 0.5);\n    if (_2895 < 1)\n    {\n        return 1.0;\n    }\n    float _2910 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2895 - 1;\n    if (_2910 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2922 = _2895 > 1;\n    bool _2929;\n    if (_2922)\n    {\n        _2929 = _2910 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2929 = _2922;\n    }\n    if (_2929)\n    {\n        ci = 1;\n    }\n    bool _2933 = _2895 > 2;\n    bool _2940;\n    if (_2933)\n    {\n        _2940 = _2910 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2940 = _2933;\n    }\n    if (_2940)\n    {\n        ci = 2;\n    }\n    bool _2944 = _2895 > 3;\n    bool _2951;\n    if (_2944)\n    {\n        _2951 = _2910 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2951 = _2944;\n    }\n    if (_2951)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2962 = min(_2895, 4);\n    float _3003;\n    for (int c = ci; c < _2962; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2982 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2982;\n            break;\n        }\n        if (_2982 < 0.0)\n        {\n            continue;\n        }\n        s = _2982;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3003 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3003 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3022 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3003, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2910 - (fa_shadow_split_at(param_7) - _3022)) / _3022, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3054;\n        if ((ci + 1) < _2895)\n        {\n            _3054 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3054 = 1.0;\n        }\n        s = mix(s, _3054, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3162 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3168;\n    if (_3162)\n    {\n        _3168 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3168 = _3162;\n    }\n    if (_3168)\n    {\n        float _3182 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3190 = vec4(fa_world_pos, 1.0);\n        float _3196 = dot(fa_mesh_fs_params[28], _3190);\n        if (_3196 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3215 = vec2(dot(fa_mesh_fs_params[26], _3190), dot(fa_mesh_fs_params[27], _3190)) / vec2(_3196);\n            float _3220 = (_3215.x * 0.5) + 0.5;\n            float _3224;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3224 = (_3215.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3224 = 0.5 - (_3215.y * 0.5);\n            }\n            bool _3240 = _3220 >= 0.0;\n            bool _3246;\n            if (_3240)\n            {\n                _3246 = _3220 < 1.0;\n            }\n            else\n            {\n                _3246 = _3240;\n            }\n            bool _3252;\n            if (_3246)\n            {\n                _3252 = _3224 >= 0.0;\n            }\n            else\n            {\n                _3252 = _3246;\n            }\n            bool _3258;\n            if (_3252)\n            {\n                _3258 = _3224 < 1.0;\n            }\n            else\n            {\n                _3258 = _3252;\n            }\n            if (_3258)\n            {\n                vec4 _3283 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3220, _3224) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3286 = _3283.w > 0.5;\n                bool _3302;\n                if (_3286)\n                {\n                    _3302 = abs(_3182 - _3283.x) <= (((0.00200000009499490261077880859375 * _3182) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3302 = _3286;\n                }\n                if (_3302)\n                {\n                    rt_hit = true;\n                    rt_vis = _3283.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3309 = !rt_hit;\n    bool _3316;\n    if (!_3309)\n    {\n        _3316 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3316 = _3309;\n    }\n    if (_3316)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3332;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3332 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3332 = rt_vis;\n        }\n        return _3332;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4998 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5005;\n    if (!_4998)\n    {\n        _5005 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5005 = _4998;\n    }\n    if (_5005)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5018 = fa_light_texel(param);\n    float _5019 = _5018.y;\n    float len = _5019;\n    if (_5019 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5031 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5040 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5031);\n    if (_5040 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5046 = len;\n    float _5049 = min(_5046, 0.89999997615814208984375 * dist);\n    len = _5049;\n    float _5054 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5031);\n    float _5059 = _5054 + (0.5 * _5049);\n    vec3 _5065 = world + (gn * _5054);\n    float _5067 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5128;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5082 = (float(k) + _5067) * 0.083333335816860198974609375;\n        vec3 _5090 = _5065 + (l * (_5082 * len));\n        vec4 _5096 = vec4(_5090, 1.0);\n        float _5101 = dot(fa_mesh_fs_params[28], _5096);\n        if (_5101 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5119 = vec2(dot(fa_mesh_fs_params[26], _5096), dot(fa_mesh_fs_params[27], _5096)) / vec2(_5101);\n        float _5123 = _5119.x * 0.5;\n        float _5124 = _5123 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5128 = (_5119.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5128 = 0.5 - (_5119.y * 0.5);\n        }\n        bool _5144 = _5124 < 0.0;\n        bool _5151;\n        if (!_5144)\n        {\n            _5151 = _5124 >= 1.0;\n        }\n        else\n        {\n            _5151 = _5144;\n        }\n        bool _5158;\n        if (!_5151)\n        {\n            _5158 = _5128 < 0.0;\n        }\n        else\n        {\n            _5158 = _5151;\n        }\n        bool _5165;\n        if (!_5158)\n        {\n            _5165 = _5128 >= 1.0;\n        }\n        else\n        {\n            _5165 = _5158;\n        }\n        if (_5165)\n        {\n            break;\n        }\n        vec4 _5189 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5124, _5128) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5189.w < 0.5)\n        {\n            continue;\n        }\n        float _5207 = (dot(fa_mesh_fs_params[29].xyz, _5090) + fa_mesh_fs_params[29].w) - _5189.x;\n        if ((_5207 > _5054) && (_5207 < _5059))\n        {\n            occ = max(occ, (1.0 - (_5082 * _5082)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5124, 0.5 - _5123), min(_5128, 1.0 - _5128))));\n        }\n    }\n    return 1.0 - (occ * _5040);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5339 = fa_baked_keep(param);\n    if (_5339 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5365 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6634 = _5365.color;\n    float _6635 = _5365.attenuation;\n    float _6636 = _5365.shadow;\n    bool _5368 = _5365.type == 0;\n    if (_5368 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5365.direction;\n        float _5379 = fa_shadow_factor(param_5, param_6);\n        _6636 = _5379;\n        _6634 *= _5379;\n    }\n    else\n    {\n        bool _5390 = _5365.type != 0;\n        bool _5396;\n        if (_5390)\n        {\n            _5396 = _6635 > 0.0;\n        }\n        else\n        {\n            _5396 = _5390;\n        }\n        if (_5396)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5365.direction;\n            float _5415 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6636 = _5415;\n            _6634 *= _5415;\n        }\n    }\n    bool _5425 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5431;\n    if (_5425)\n    {\n        _5431 = _6635 > 0.0;\n    }\n    else\n    {\n        _5431 = _5425;\n    }\n    if (_5431)\n    {\n        float _5438;\n        if (_5368)\n        {\n            _5438 = 1000000000.0;\n        }\n        else\n        {\n            _5438 = _5365._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5365.direction;\n        float param_18 = _5438;\n        float _5456 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6636 *= _5456;\n        _6634 *= _5456;\n    }\n    float _5469 = _6635;\n    float _5470 = _5469 * _5339;\n    _6635 = _5470;\n    vec3 _5474 = _6634;\n    vec3 _5475 = _5474 * _5339;\n    _6634 = _5475;\n    return LightSample(_5365.direction, _5475, _5470, _6636, _5365._distance, _5365.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _5486 = n < 0;\n    bool _5493;\n    if (!_5486)\n    {\n        _5493 = n >= fa_light_count();\n    }\n    else\n    {\n        _5493 = _5486;\n    }\n    if (_5493)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    LightSample _5508 = fa_light_shadowed(param_1, param_2, param_3);\n    return _5508;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4373 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4381 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4384 = int(_4373);\n    int _4387 = int(_4381);\n    float _4397 = _4381 - float(_4387);\n    int _4453 = (_4384 * 9) + _4387;\n    int _4473 = ((_4384 + 1) * 9) + _4387;\n    return mix(mix(_4448[_4453], _4448[_4453 + 1], _4397), mix(_4448[_4473], _4448[_4473 + 1], _4397), _4373 - float(_4384));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _6500 = false;\n    float _6501 = 1.0;\n    float _6502 = 1.0;\n    float _6503 = 1.0;\n    float _6504 = 0.0;\n    float _6505 = 0.0;\n    float _6506 = 0.0;\n    float _6507 = 0.0;\n    float _6509 = 1.0;\n    bool _6510 = false;\n    vec3 _6511 = vec3(0.0);\n    float _6512 = 1.0;\n    float _6513 = 1.0;\n    float _6514 = 1.0;\n    float _6515 = 0.0;\n    float _6516 = 0.0;\n    vec3 _6517 = vec3(1.0, 0.0, 0.0);\n    vec3 _6518 = vec3(0.0, 0.0, 1.0);\n    float _6519 = 1.0;\n    float _6520 = 1.0;\n    float _4523 = clamp(s.specular, 0.0, 1.0);\n    float _4527 = clamp(s.ior, 1.0, 3.0);\n    bool _4532 = (_4523 != 1.0) || (_4527 != 1.5);\n    bool _4541;\n    if (!_4532)\n    {\n        _4541 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4541 = _4532;\n    }\n    if (_4541)\n    {\n        float _4549 = (_4527 - 1.0) / (_4527 + 1.0);\n        f0 = mix(min(vec3(_4549 * _4549) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4523, s.albedo, vec3(metallic));\n        _6501 = mix(_4523, 1.0, metallic);\n        _6500 = true;\n    }\n    float _4576 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4576 > 0.0)\n    {\n        float _4584 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _6504 = _4576;\n        _6505 = _4584;\n        float _4591 = _4584 * _4584;\n        _6506 = _4591;\n        _6507 = _4591 * _4591;\n        float _4603 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _6509 = _4603;\n        _6502 = 1.0 - (_4576 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4603, 0.0, 1.0), 5.0))));\n        _6500 = true;\n    }\n    vec3 _4622 = max(s.sheen_color, vec3(0.0));\n    float _4631 = max(_4622.x, max(_4622.y, _4622.z));\n    if (_4631 > 0.0)\n    {\n        float _4639 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _6510 = true;\n        _6511 = _4622;\n        _6512 = _4639;\n        _6513 = _4639 * _4639;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4639;\n        float _4656 = fa_sheen_albedo(param, param_1);\n        _6515 = _4656;\n        _6514 = 1.0 - min(_4631 * _4656, 1.0);\n        _6500 = true;\n    }\n    _6503 = _6502 * _6514;\n    float _4675 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4675 != 0.0)\n    {\n        vec3 _4690 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _4690;\n        if (dot(_4690, _4690) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _4702 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_4702.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _4702.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _4702.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _4706 = t;\n        vec3 _4707 = normalize(_4706);\n        t = _4707;\n        vec3 _4732 = normalize((_4707 * cos(s.anisotropy_rotation)) + ((cross(n, _4707) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _6517 = _4732;\n        _6518 = cross(n, _4732);\n        float _4742 = roughness * roughness;\n        float _4748 = mix(_4742, 1.0, _4675 * _4675);\n        bool _4750 = _4675 > 0.0;\n        _6519 = _4750 ? _4748 : _4742;\n        _6520 = _4750 ? _4742 : _4748;\n        _6516 = _4675;\n        _6500 = true;\n    }\n    return FaLayers(_6500, _6501, _6502, _6503, _6504, _6505, _6506, _6507, i.world_normal, _6509, _6510, _6511, _6512, _6513, _6514, _6515, _6516, _6517, _6518, _6519, _6520);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4337 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4340 = _4337.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4340 * _4340, exp2((-9.27999973297119140625) * ndv)) * _4340) + _4337.y)) + _4337.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _3924 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _3931 = dot(by.xyz, fa_world_pos) + by.w;\n    float _3938 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _3944 = dot(bx.xyz, d);\n    float _3948 = dot(by.xyz, d);\n    float _3952 = dot(bz.xyz, d);\n    float _3958;\n    if (_3944 > 9.9999999747524270787835121154785e-07)\n    {\n        _3958 = (1.0 - _3924) / _3944;\n    }\n    else\n    {\n        float _3972;\n        if (_3944 < (-9.9999999747524270787835121154785e-07))\n        {\n            _3972 = ((-1.0) - _3924) / _3944;\n        }\n        else\n        {\n            _3972 = 1000000015047466219876688855040.0;\n        }\n        _3958 = _3972;\n    }\n    float tx = _3958;\n    float _3989;\n    if (_3948 > 9.9999999747524270787835121154785e-07)\n    {\n        _3989 = (1.0 - _3931) / _3948;\n    }\n    else\n    {\n        float _4002;\n        if (_3948 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4002 = ((-1.0) - _3931) / _3948;\n        }\n        else\n        {\n            _4002 = 1000000015047466219876688855040.0;\n        }\n        _3989 = _4002;\n    }\n    float ty = _3989;\n    float _4018;\n    if (_3952 > 9.9999999747524270787835121154785e-07)\n    {\n        _4018 = (1.0 - _3938) / _3952;\n    }\n    else\n    {\n        float _4031;\n        if (_3952 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4031 = ((-1.0) - _3938) / _3952;\n        }\n        else\n        {\n            _4031 = 1000000015047466219876688855040.0;\n        }\n        _4018 = _4031;\n    }\n    float _4043 = tx;\n    float _4046 = (_4043 > 0.0) ? _4043 : 1000000015047466219876688855040.0;\n    tx = _4046;\n    float _4047 = ty;\n    float _4050 = (_4047 > 0.0) ? _4047 : 1000000015047466219876688855040.0;\n    ty = _4050;\n    float _4060 = min(_4046, min(_4050, (_4018 > 0.0) ? _4018 : 1000000015047466219876688855040.0));\n    if (_4060 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4076 = (fa_world_pos + (d * _4060)) - posw.xyz;\n    vec3 _4081;\n    if (dot(_4076, _4076) > 1.0000000133514319600180897396058e-10)\n    {\n        _4081 = normalize(_4076);\n    }\n    else\n    {\n        _4081 = d;\n    }\n    return _4081;\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3738 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3741 = _3738.x;\n    float _3743 = _3738.z;\n    vec2 e = vec2(_3741, _3743);\n    if (_3738.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3743)) * ((_3741 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3741)) * ((_3743 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3790;\n    if (lv == 0)\n    {\n        _3790 = 0.0;\n    }\n    else\n    {\n        _3790 = res + 2.0;\n    }\n    float _3800;\n    if (lv == 0)\n    {\n        _3800 = 0.0;\n    }\n    else\n    {\n        _3800 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3790, _3800)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3846;\n    if (res > 64.5)\n    {\n        _3846 = 5.0;\n    }\n    else\n    {\n        _3846 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3861 = clamp(rough, 0.0, 1.0) * (_3846 - 1.0);\n    int _3868 = int(min(floor(_3861), _3846 - 2.0));\n    float _3873 = _3861 - float(_3868);\n    vec3 param = d;\n    vec2 _3877 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _3868;\n    vec2 param_4 = _3877;\n    vec3 _3887 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_3873 < 0.00200000009499490261077880859375)\n    {\n        return _3887;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _3868 + 1;\n    vec2 param_8 = _3877;\n    return mix(_3887, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_3873));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4099 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4103 = _4099 > 0.0005000000237487256526947021484375;\n    bool _4110;\n    if (_4103)\n    {\n        _4110 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4110 = _4103;\n    }\n    if (_4110)\n    {\n        float _4116 = rough * rough;\n        float _4147 = 0.60000002384185791015625 * _4116;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4116)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4147, 0.0500000007450580596923828125 + _4147, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4116 * 0.60000002384185791015625)) * _4099;\n    }\n    vec4 _4213;\n    vec4 _4234;\n    vec4 _4248;\n    vec4 _4262;\n    vec4 _4276;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4099;\n        bool _4203;\n        if (_4103)\n        {\n            _4203 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4203 = _4103;\n        }\n        bool run = _4203;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4213 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4213 = fa_mesh_fs_params[47];\n            }\n            origin = _4213.xy;\n            res = _4213.z;\n            wgt = _4213.w;\n            run = _4213.w > 0.0;\n            if (t == 1)\n            {\n                _4234 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4234 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4248 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4248 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4262 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4262 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4276 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4276 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4234;\n                vec4 param_2 = _4248;\n                vec4 param_3 = _4262;\n                vec4 param_4 = _4276;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _4783;\n        if (L.aniso >= 0.0)\n        {\n            _4783 = L.b;\n        }\n        else\n        {\n            _4783 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_4783, v), _4783), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _4814 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _4814.x) + (vec3(L.f90) * _4814.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _4884 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _4884.x) + _4884.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _4945 = clamp(s.metallic, 0.0, 1.0);\n    float _4949 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _4960 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _4960;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _4945;\n    float param_5 = _4949;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_4945));\n    FaLayers _4977 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _4977;\n    vec3 param_8 = _4960;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _4949;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _5577 = fa_light_unshadowed(param, param_1);\n        float _5585 = dot(_5577.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_5585 > bestPower)\n        {\n            bestPower = _5585;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _5614 = fa_light(param_2, param_3);\n        float _5622;\n        if (dot(s.normal, _5614.direction) > 0.5)\n        {\n            _5622 = 1.0;\n        }\n        else\n        {\n            _5622 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _5614.color) * _5622);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3082 = int(fa_shadows[25].x + 0.5);\n    float _3092 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3097 = _3082 > 0;\n    bool _3106;\n    if (_3097)\n    {\n        int param = _3082 - 1;\n        _3106 = _3092 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3106 = _3097;\n    }\n    if (_3106)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3112 = _3082 > 1;\n        bool _3119;\n        if (_3112)\n        {\n            _3119 = _3092 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3119 = _3112;\n        }\n        if (_3119)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3125 = _3082 > 2;\n        bool _3132;\n        if (_3125)\n        {\n            _3132 = _3092 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3132 = _3125;\n        }\n        if (_3132)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3138 = _3082 > 3;\n        bool _3145;\n        if (_3138)\n        {\n            _3145 = _3092 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3145 = _3138;\n        }\n        if (_3145)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6354 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6354 = -_6354;\n    }\n    vec3 _6024 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _6354, fa_world_tangent, fa_uv, fa_vertex_color, _6024, gl_FrontFacing);\n    Surface _6032 = fa_standard_surface(param_1);\n    vec3 _6385 = _6032.albedo;\n    float _6386 = _6032.alpha;\n    vec3 _6387 = _6032.normal;\n    float _6388 = _6032.metallic;\n    float _6389 = _6032.roughness;\n    float _6390 = _6032.occlusion;\n    vec3 _6391 = _6032.emission;\n    float _6392 = _6032.clearcoat;\n    float _6393 = _6032.clearcoat_roughness;\n    vec3 _6394 = _6032.sheen_color;\n    float _6395 = _6032.sheen_roughness;\n    float _6396 = _6032.anisotropy;\n    float _6397 = _6032.anisotropy_rotation;\n    float _6398 = _6032.specular;\n    float _6399 = _6032.ior;\n    vec3 _6400 = _6032.specular_color;\n    float _6401 = _6032.transmission;\n    float _6402 = _6032.thickness;\n    vec3 _6403 = _6032.attenuation_color;\n    float _6404 = _6032.attenuation_distance;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6354, fa_world_tangent, fa_uv, fa_vertex_color, _6024, gl_FrontFacing);\n    Surface param_3 = _6032;\n    surface(param_2, param_3);\n    _6385 = param_3.albedo;\n    _6386 = param_3.alpha;\n    _6387 = param_3.normal;\n    _6388 = param_3.metallic;\n    _6389 = param_3.roughness;\n    _6390 = param_3.occlusion;\n    _6391 = param_3.emission;\n    _6392 = param_3.clearcoat;\n    _6393 = param_3.clearcoat_roughness;\n    _6394 = param_3.sheen_color;\n    _6395 = param_3.sheen_roughness;\n    _6396 = param_3.anisotropy;\n    _6397 = param_3.anisotropy_rotation;\n    _6398 = param_3.specular;\n    _6399 = param_3.ior;\n    _6400 = param_3.specular_color;\n    _6401 = param_3.transmission;\n    _6402 = param_3.thickness;\n    _6403 = param_3.attenuation_color;\n    _6404 = param_3.attenuation_distance;\n    vec3 param_4 = fa_world_pos;\n    vec3 param_5 = _6354;\n    vec3 param_6 = param_3.albedo;\n    vec3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _6385 = param_6;\n    _6387 = param_7;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6385;\n    }\n    else\n    {\n        vec3 _6071 = _6387;\n        vec3 _6072 = normalize(_6071);\n        _6387 = _6072;\n        SurfaceInput param_8 = SurfaceInput(fa_world_pos, _6354, fa_world_tangent, fa_uv, fa_vertex_color, _6024, gl_FrontFacing);\n        Surface param_9 = Surface(_6385, _6386, _6072, _6388, _6389, _6390, _6391, _6392, _6393, _6394, _6395, _6396, _6397, _6398, _6399, _6400, _6401, _6402, _6403, _6404);\n        vec3 _6083 = lighting(param_8, param_9);\n        result = _6083;\n    }\n    vec3 _6087 = result;\n    vec3 _6088 = _6087 + _6391;\n    result = _6088;\n    vec3 param_10 = _6088;\n    vec3 param_11 = fa_world_pos;\n    result = fa_shadow_debug(param_10, param_11);\n    bool _6097 = fa_mesh_fs_params[7].w > 0.0;\n    bool _6104;\n    if (!_6097)\n    {\n        _6104 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _6104 = _6097;\n    }\n    if (_6104)\n    {\n        vec3 _6113 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _6119 = dot(_6113, fa_mesh_fs_params[9].xyz);\n        bool _6123 = fa_mesh_fs_params[9].w > 0.5;\n        float _6124;\n        if (_6123)\n        {\n            _6124 = _6119;\n        }\n        else\n        {\n            _6124 = length(_6113);\n        }\n        float _6136 = _6124 - fa_mesh_fs_params[8].x;\n        if (_6136 > 0.0)\n        {\n            float _6145 = fa_mesh_fs_params[7].w * _6136;\n            float tau = _6145 * _6145;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6161;\n                if (_6123)\n                {\n                    _6161 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _6119);\n                }\n                else\n                {\n                    _6161 = fa_mesh_fs_params[0].y;\n                }\n                float _6182 = mix(_6161, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _6124, 0.0, 1.0));\n                float _6186 = fa_world_pos.y - _6182;\n                float _6191 = _6182 - fa_mesh_fs_params[8].z;\n                float _6196 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6199 = _6191 <= 0.0;\n                bool _6200 = !_6199;\n                bool _6206;\n                if (_6200)\n                {\n                    _6206 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6206 = _6199;\n                }\n                float _6207;\n                if (_6206)\n                {\n                    _6207 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6207 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6191, 80.0));\n                }\n                bool _6234;\n                if (_6200)\n                {\n                    _6234 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6234 = _6199;\n                }\n                float _6235;\n                if (_6234)\n                {\n                    _6235 = fa_mesh_fs_params[8].y * _6191;\n                }\n                else\n                {\n                    _6235 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6191, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6260 = _6196 <= 0.0;\n                bool _6267;\n                if (!_6260)\n                {\n                    _6267 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6267 = _6260;\n                }\n                float _6268;\n                if (_6267)\n                {\n                    _6268 = fa_mesh_fs_params[8].y * _6196;\n                }\n                else\n                {\n                    _6268 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6196, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6295;\n                if (abs(_6186) < 0.001000000047497451305389404296875)\n                {\n                    _6295 = _6207;\n                }\n                else\n                {\n                    _6295 = (_6268 - _6235) / _6186;\n                }\n                tau += (_6136 * max(_6295, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    fa_frag_color = vec4(result, _6386);\n}\n\n",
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
            "inst_name": "_470",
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
            "inst_name": "_2123",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5628",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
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
          }
        ]
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_skin[192];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _174 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_174 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_174 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_174 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _74 = cross(model[1].xyz, model[2].xyz);\n    float _80 = (dot(model[0].xyz, _74) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_74 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _80, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _80), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _273 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _391 = _273.world_pos;\n    fa_world_pos = _391;\n    fa_world_normal = _273.world_normal;\n    fa_world_tangent = _273.world_tangent;\n    fa_uv = _273.uv;\n    fa_vertex_color = _273.color;\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_391, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4448[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 9) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1399 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1406;\n    if (!_1399)\n    {\n        _1406 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1406 = _1399;\n    }\n    bool _1414;\n    if (!_1406)\n    {\n        _1414 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1414 = _1406;\n    }\n    bool _1421;\n    if (!_1414)\n    {\n        _1421 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1421 = _1414;\n    }\n    bool _1428;\n    if (!_1421)\n    {\n        _1428 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1428 = _1421;\n    }\n    if (_1428)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1438 = vec4(world_pos, 1.0);\n    float _1444 = dot(fa_mesh_fs_params[16], _1438);\n    if (!(_1444 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1466 = vec2(dot(fa_mesh_fs_params[14], _1438), dot(fa_mesh_fs_params[15], _1438)) / vec2(_1444);\n    int _1470 = int(fa_mesh_fs_params[18].x);\n    int _1474 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1474) + clamp(int(floor(((_1466.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1474 - 1)) * _1470)) + clamp(int(floor(((_1466.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1470 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1550 = fa_cluster_texel(param);\n    return ivec2(int(_1550.x), int(_1550.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5284 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5287 = fwidth(_5284);\n    bool _5290 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5297;\n    if (!_5290)\n    {\n        _5297 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5297 = _5290;\n    }\n    if (_5297)\n    {\n        fa_rt_slope = min(1.5 * _5287, 0.100000001490116119384765625 * _5284);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5313 = fa_cluster_lookup(param);\n    fa_cl_slot = _5313.x;\n    fa_cl_local = _5313.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5689 = fa_linear_to_srgb(param);\n        c = _5689;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5697 = fa_srgb_to_linear(param_1);\n            c = _5697;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _351;\n    if (i.front_facing)\n    {\n        _351 = i.world_normal;\n    }\n    else\n    {\n        _351 = -i.world_normal;\n    }\n    vec3 _375 = normalize(i.world_tangent.xyz - (_351 * dot(_351, i.world_tangent.xyz)));\n    vec3 _403 = normalize(((_375 * m.x) + ((cross(_351, _375) * i.world_tangent.w) * m.y)) + (_351 * m.z));\n    vec3 _406;\n    if (i.front_facing)\n    {\n        _406 = _403;\n    }\n    else\n    {\n        _406 = -_403;\n    }\n    return _406;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _5729 = fa_tex_fix(param_2, param_3);\n    vec4 _6900 = base_t;\n    _6900.x = _5729.x;\n    _6900.y = _5729.y;\n    _6900.z = _5729.z;\n    base_t = _6900;\n    vec4 _5743 = (_6900 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6682 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _5777 = fa_tex_fix(param_6, param_7);\n        vec3 _5780 = (_5777 * 2.0) - vec3(1.0);\n        vec2 _5785 = _5780.xy * fa_mesh_fs_params[6].x;\n        vec3 _6908 = _5780;\n        _6908.x = _5785.x;\n        _6908.y = _5785.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _6908;\n        _6682 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _5815 = fa_tex_fix(param_12, param_13);\n    vec4 _6911 = mrt;\n    _6911.x = _5815.x;\n    _6911.y = _5815.y;\n    _6911.z = _5815.z;\n    mrt = _6911;\n    vec4 _5845 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _5845.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _5856 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _5888 = fa_tex_fix(param_20, param_21);\n    float _6687 = fa_mesh_fs_params[20].x;\n    float _6688 = fa_mesh_fs_params[20].y;\n    float _6691 = fa_mesh_fs_params[20].z;\n    float _6690 = fa_mesh_fs_params[21].w;\n    float _6693 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6687 *= _5856.y;\n            _6688 *= _5856.z;\n            _6690 *= _5845.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6691 *= mrt.x;\n            _6693 *= mrt.w;\n        }\n    }\n    return Surface(_5743.xyz, _5743.w, _6682, clamp(fa_mesh_fs_params[5].x * _5815.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _5815.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_5856.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _5888), _6687, _6688, fa_mesh_fs_params[21].xyz, _6690, _6691, fa_mesh_fs_params[20].w, _6693, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1630 = rect.zw - rect.xy;\n    vec2 _1634 = _1630 * atlas;\n    vec2 _1638 = ddx * _1634;\n    vec2 _1642 = ddy * _1634;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1630), clamp(0.5 * log2(max(max(dot(_1638, _1638), dot(_1642, _1642)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1675 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1682;\n    if (!_1675)\n    {\n        _1682 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1682 = _1675;\n    }\n    if (_1682)\n    {\n        return;\n    }\n    vec3 _1688 = dFdx(world_pos);\n    vec3 _1691 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1695 = fa_cluster_texel(param);\n    int _1699 = int(_1695.w);\n    if (_1699 < 1)\n    {\n        return;\n    }\n    int _1709 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1709;\n    vec4 _1713 = fa_light_texel(param_1);\n    vec2 _1716 = _1713.yz;\n    int _1720 = int(_1713.w);\n    int param_2 = _1709 + 1;\n    vec4 _1725 = fa_light_texel(param_2);\n    float _1726 = _1725.x;\n    int _1732 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1736 = int(_1695.z);\n    vec3 _2001;\n    for (int k = 0; k < _1699; k++)\n    {\n        int _1749 = _1736 + k;\n        int param_3 = _1720 + (_1749 >> 2);\n        int _1766 = (_1709 + 2) + (int(fa_light_texel(param_3)[_1749 & 3]) * 7);\n        int param_4 = _1766 + 6;\n        vec4 _1771 = fa_light_texel(param_4);\n        if (((int(_1771.w + 0.5) >> _1732) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1766;\n        vec4 _1786 = fa_light_texel(param_5);\n        int param_6 = _1766 + 1;\n        vec4 _1791 = fa_light_texel(param_6);\n        int param_7 = _1766 + 2;\n        vec4 _1796 = fa_light_texel(param_7);\n        vec3 _1799 = _1786.xyz;\n        float _1804 = dot(_1799, world_pos) + _1786.w;\n        vec3 _1806 = _1791.xyz;\n        float _1811 = dot(_1806, world_pos) + _1791.w;\n        vec3 _1813 = _1796.xyz;\n        float _1818 = dot(_1813, world_pos) + _1796.w;\n        bool _1823 = abs(_1804) > 0.5;\n        bool _1831;\n        if (!_1823)\n        {\n            _1831 = abs(_1811) > 0.5;\n        }\n        else\n        {\n            _1831 = _1823;\n        }\n        bool _1839;\n        if (!_1831)\n        {\n            _1839 = abs(_1818) > 0.5;\n        }\n        else\n        {\n            _1839 = _1831;\n        }\n        if (_1839)\n        {\n            continue;\n        }\n        float _1854 = clamp(dot(geo_normal, normalize(_1813)) * _1771.z, 0.0, 1.0);\n        if (_1854 <= 0.0)\n        {\n            continue;\n        }\n        float _1874 = (clamp((0.5 - abs(_1818)) * 10.0, 0.0, 1.0) * _1854) * _1771.x;\n        vec2 _1882 = vec2(_1804 + 0.5, 0.5 - _1811);\n        vec2 _1892 = vec2(dot(_1799, _1688), dot(_1806, _1688));\n        vec2 _1902 = vec2(dot(_1799, _1691), dot(_1806, _1691));\n        int param_8 = _1766 + 5;\n        vec4 _1907 = fa_light_texel(param_8);\n        int param_9 = _1766 + 3;\n        vec4 _1912 = fa_light_texel(param_9);\n        int param_10 = _1766 + 4;\n        vec4 _1917 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1907.xyz;\n        bool _1927 = _1912.z > _1912.x;\n        if (_1927)\n        {\n            vec4 param_11 = _1912;\n            vec2 param_12 = _1882;\n            vec2 param_13 = _1716;\n            vec2 param_14 = _1892;\n            vec2 param_15 = _1902;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1726 > 0.5) && (_1726 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1953 = fa_dc_to_linear(param_16);\n                vec4 _6770 = tx;\n                _6770.x = _1953.x;\n                _6770.y = _1953.y;\n                _6770.z = _1953.z;\n                tx = _6770;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1874 * tex_a) * _1907.w, 0.0, 1.0)));\n        if (_1917.z > _1917.x)\n        {\n            vec4 param_17 = _1917;\n            vec2 param_18 = _1882;\n            vec2 param_19 = _1716;\n            vec2 param_20 = _1892;\n            vec2 param_21 = _1902;\n            vec4 _1997 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1726 > 1.5)\n            {\n                vec3 param_22 = _1997.xyz;\n                vec3 _2007 = fa_dc_to_srgb(param_22);\n                _2001 = _2007;\n            }\n            else\n            {\n                _2001 = _1997.xyz;\n            }\n            vec3 _2016 = (_2001 * 2.0) - vec3(1.0);\n            vec2 _2021 = _2016.xy * _1771.y;\n            vec3 _2043 = (normalize(_1799) * _2021.x) + (normalize(_1806) * _2021.y);\n            vec3 _2046 = normalize(normal);\n            normal = normalize(mix(_2046, normalize((_2046 * max(_2016.z, 0.0500000007450580596923828125)) + (_2043 - (_2046 * dot(_2046, _2043)))), vec3(clamp(_1874 * (_1927 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5254;\n    if (fa_lm.z > 0.5)\n    {\n        _5254 = 0.0;\n    }\n    else\n    {\n        _5254 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5265 = _5254 < 1.0;\n    bool _5271;\n    if (_5265)\n    {\n        int param = li;\n        _5271 = fa_light_baked(param);\n    }\n    else\n    {\n        _5271 = _5265;\n    }\n    return _5271 ? _5254 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _648 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _661 = (c - (ru * hx)) - p;\n        vec3 _667 = ru * (2.0 * hx);\n        float _673 = max(dot(_667, _667), 9.9999999392252902907785028219223e-09);\n        float _677 = dot(_661, _667);\n        float t = clamp((-_677) / _673, 0.0, 1.0);\n        if (_648)\n        {\n            float _692 = dot(r, _667);\n            float _698 = _673 - (_692 * _692);\n            if (abs(_698) > (9.9999997473787516355514526367188e-06 * _673))\n            {\n                t = clamp(((dot(r, _661) * _692) - _677) / _698, 0.0, 1.0);\n            }\n        }\n        return (p + _661) + (_667 * t);\n    }\n    vec3 q = p;\n    float _730 = dot(r, axis);\n    bool _738;\n    if (_648)\n    {\n        _738 = abs(_730) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _738 = _648;\n    }\n    if (_738)\n    {\n        float _748 = dot(c - p, axis) / _730;\n        if (_748 > 0.0)\n        {\n            q = p + (r * _748);\n        }\n    }\n    vec3 _761 = q - c;\n    vec2 xy = vec2(dot(_761, ru), dot(_761, uu));\n    if (shape > 0.5)\n    {\n        float _776 = length(xy);\n        if (_776 > hx)\n        {\n            xy *= (hx / _776);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _568 = dot(d, right);\n    float _572 = dot(d, up);\n    float _583;\n    if (((_568 * _568) + (_572 * _572)) > 1.0000000133514319600180897396058e-10)\n    {\n        _583 = atan(_572, _568) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _583 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_583 - floor(_583)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _418 = abs(d);\n    float _420 = _418.x;\n    float _422 = _418.y;\n    bool _423 = _420 >= _422;\n    bool _431;\n    if (_423)\n    {\n        _431 = _420 >= _418.z;\n    }\n    else\n    {\n        _431 = _423;\n    }\n    int _432;\n    if (_431)\n    {\n        _432 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _446;\n        if (_422 >= _418.z)\n        {\n            _446 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _446 = (d.z > 0.0) ? 4 : 5;\n        }\n        _432 = _446;\n    }\n    return _432;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _814 = fa_light_base(param);\n    bool _818 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _814;\n    vec4 _822 = fa_light_texel(param_1);\n    int param_2 = _814 + 1;\n    vec4 _827 = fa_light_texel(param_2);\n    float _830 = _827.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _842 = _818 && (_830 > 2.5);\n    fa_light_is_area = _842;\n    bool _844 = _830 < 0.5;\n    vec3 l;\n    if (_844)\n    {\n        l = normalize(_822.xyz);\n        if (_818)\n        {\n            int param_3 = _814 + 6;\n            vec4 _858 = fa_light_texel(param_3);\n            if (_858.z > 0.5)\n            {\n                int param_4 = _814 + 4;\n                vec4 _868 = fa_light_texel(param_4);\n                int param_5 = _814 + 5;\n                vec4 _873 = fa_light_texel(param_5);\n                vec2 param_6 = _858.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _868.xyz) * _868.w, (-dot(world_pos, _873.xyz)) * _873.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _903 = _822.xyz;\n        vec3 _905 = _903 - world_pos;\n        vec3 to_light = _905;\n        float _908 = length(_905);\n        float reach = _908;\n        bool front = true;\n        if (_842)\n        {\n            int param_8 = _814 + 7;\n            reach = max(_908 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _814 + 4;\n            vec4 _932 = fa_light_texel(param_9);\n            int param_10 = _814 + 5;\n            vec4 _937 = fa_light_texel(param_10);\n            int param_11 = _814 + 6;\n            vec4 _942 = fa_light_texel(param_11);\n            float _943 = _942.w;\n            int param_12 = _814 + 2;\n            vec3 _950 = normalize(fa_light_texel(param_12).xyz);\n            bool _952 = _943 > 1.5;\n            bool _960;\n            if (!_952)\n            {\n                _960 = dot(_950, to_light) < 0.0;\n            }\n            else\n            {\n                _960 = _952;\n            }\n            front = _960;\n            vec3 r = vec3(0.0);\n            vec3 _969 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _973 = dot(n, n) > 0.5;\n            bool _981;\n            if (_973)\n            {\n                _981 = dot(_969, _969) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _981 = _973;\n            }\n            if (_981)\n            {\n                r = reflect(-normalize(_969), normalize(n));\n            }\n            vec3 param_13 = _903;\n            vec3 param_14 = _950;\n            vec3 param_15 = _932.xyz;\n            vec3 param_16 = _937.xyz;\n            float param_17 = _932.w;\n            float param_18 = _937.w;\n            float param_19 = _943;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1017 = length(to_light);\n        dist = _1017;\n        l = to_light / vec3(max(_1017, 9.9999997473787516355514526367188e-05));\n        float _1031 = reach / max(_822.w, 0.001000000047497451305389404296875);\n        float _1037 = clamp(1.0 - (_1031 * _1031), 0.0, 1.0);\n        float _1039;\n        if (front)\n        {\n            _1039 = _1037 * _1037;\n        }\n        else\n        {\n            _1039 = 0.0;\n        }\n        atten = _1039;\n        bool _1050 = _830 < 2.5;\n        if ((_830 > 1.5) && _1050)\n        {\n            int param_22 = _814 + 2;\n            vec4 _1058 = fa_light_texel(param_22);\n            float _1068 = _1058.w;\n            int param_23 = _814 + 3;\n            vec4 _1073 = fa_light_texel(param_23);\n            float _1074 = _1073.x;\n            float cos_inner = _1074;\n            if (_1074 > 1.5)\n            {\n                cos_inner = mix(_1068, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1068, cos_inner, dot(-l, normalize(_1058.xyz)));\n        }\n        if (_818 && (_830 < 1.5))\n        {\n            int param_24 = _814 + 6;\n            vec4 _1098 = fa_light_texel(param_24);\n            if (_1098.z > 0.5)\n            {\n                vec3 _1106 = -to_light;\n                int param_25 = _814 + 4;\n                int param_26 = _814 + 5;\n                vec3 _1120 = fa_light_texel(param_25).xyz;\n                vec3 _1124 = fa_light_texel(param_26).xyz;\n                vec3 _1133 = vec3(dot(_1106, _1120), dot(_1106, _1124), dot(_1106, cross(_1120, _1124)));\n                vec3 param_27 = _1133;\n                int _1137 = fa_cube_face(param_27);\n                int param_28 = _1137;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1164 = vec2(dot(_1133, cross(param_29, param_30)), dot(_1133, param_30)) / vec2(max(dot(_1133, param_29), 9.9999997473787516355514526367188e-05));\n                int _1168 = _1137 / 3;\n                vec2 param_31 = _1098.xy + (vec2(float(_1137 - (_1168 * 3)), float(_1168)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1164.x), 0.5 - (0.5 * _1164.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _814 + 7;\n            vec4 _1198 = fa_light_texel(param_33);\n            if (_1198.z > 0.5)\n            {\n                int param_34 = _814 + 2;\n                int param_35 = _814 + 4;\n                int param_36 = _814 + 5;\n                vec2 param_37 = _1198.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_818 && _1050)\n            {\n                int param_42 = _814 + 6;\n                vec4 _1245 = fa_light_texel(param_42);\n                int param_43 = _814 + 7;\n                vec4 _1250 = fa_light_texel(param_43);\n                bool _1253 = _1245.z > 0.5;\n                bool _1260;\n                if (!_1253)\n                {\n                    _1260 = _1250.z > 0.5;\n                }\n                else\n                {\n                    _1260 = _1253;\n                }\n                if (_1260)\n                {\n                    int param_44 = _814 + 2;\n                    vec4 _1267 = fa_light_texel(param_44);\n                    vec3 _1271 = normalize(_1267.xyz);\n                    int param_45 = _814 + 4;\n                    vec4 _1276 = fa_light_texel(param_45);\n                    int param_46 = _814 + 5;\n                    vec4 _1281 = fa_light_texel(param_46);\n                    if (_1253)\n                    {\n                        vec3 _1289 = -to_light;\n                        float _1296 = _1267.w;\n                        float _1312 = 0.5 / max(dot(_1289, _1271) * (sqrt(max(1.0 - (_1296 * _1296), 0.0)) / max(_1296, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1245.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1289, _1276.xyz) * _1312), 0.5 - (dot(_1289, _1281.xyz) * _1312));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1250.z > 0.5)\n                    {\n                        vec2 param_49 = _1250.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1271;\n                        vec3 param_52 = _1276.xyz;\n                        vec3 param_53 = _1281.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6488 = _827.xyz * atten;\n    if (_818)\n    {\n        _6488 *= fa_light_tint;\n    }\n    int _1381;\n    if (_844)\n    {\n        _1381 = 0;\n    }\n    else\n    {\n        _1381 = ((_830 > 1.5) && (_830 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6488, atten, 1.0, dist, _1381);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _5512 = n < 0;\n    bool _5519;\n    if (!_5512)\n    {\n        _5519 = n >= fa_light_count();\n    }\n    else\n    {\n        _5519 = _5512;\n    }\n    if (_5519)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5527 = fa_cl_light(param);\n    int param_1 = _5527;\n    float _5531 = fa_baked_keep(param_1);\n    if (_5531 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5527;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _5547 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_5547.direction, _5547.color * _5531, _5547.attenuation * _5531, _5547.shadow, _5547._distance, _5547.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3355 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3358 = _3355.w > 0.5;\n    bool _3368;\n    if (_3358)\n    {\n        _3368 = abs(d - _3355.x) <= tol;\n    }\n    else\n    {\n        _3368 = _3358;\n    }\n    if (_3368)\n    {\n        best = min(best, mod(floor(_3355.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2170 = fa_shadow_depth(param, param_1);\n    float _2174;\n    if (conv.x < 0.5)\n    {\n        _2174 = _2170;\n    }\n    else\n    {\n        _2174 = (conv.y * conv.z) / (conv.z - (_2170 * (conv.z - conv.y)));\n    }\n    return _2174;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2220 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2226 = vec2(cos(_2220), sin(_2220));\n    vec2 dir = _2226;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2235;\n        if (k < 0.0)\n        {\n            _2235 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2235 = k;\n        }\n        float _2254 = clamp((_2235 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2273 = sqrt((float(i) + 0.5) * 0.0625) * _2254;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2273));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2287 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2287 < (zr - (_2273 * plane)))\n            {\n                sum += _2287;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2315 = sum / cnt;\n        float _2325;\n        if (k < 0.0)\n        {\n            _2325 = (-k) / max(_2315, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2325 = k;\n        }\n        radius = clamp(((max(zr - _2315, 0.0) * unit) * _2325) / texel_m, 1.5, 16.0);\n        dir = _2226;\n    }\n    float lit = 0.0;\n    int _2351 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2351; i_1++)\n    {\n        float _2370 = sqrt((float(i_1) + 0.5) / float(_2351)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2370));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2370 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2351);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2575 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2582;\n    if (!_2575)\n    {\n        _2582 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2582 = _2575;\n    }\n    if (_2582)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2595 = fa_light_texel(param);\n    float _2596 = _2595.x;\n    if (_2596 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2605 = int(_2596 + 0.5);\n    int param_1 = _2605;\n    vec4 _2609 = fa_light_texel(param_1);\n    int param_2 = _2605 + 1;\n    vec4 _2614 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2617 = _2609.y;\n    if (_2617 > 0.0)\n    {\n        float _2634 = 1.0 - smoothstep(0.75 * _2617, _2617, length(world - fa_shadows[27].xyz));\n        fade = _2634;\n        if (_2634 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2609.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2658 = (_2605 + 2) + (face * 6);\n    int param_4 = _2658;\n    int param_5 = _2658 + 1;\n    int param_6 = _2658 + 3;\n    vec4 _2672 = fa_light_texel(param_6);\n    int param_7 = _2658 + 4;\n    vec4 _2677 = fa_light_texel(param_7);\n    int param_8 = _2658 + 5;\n    vec4 _2682 = fa_light_texel(param_8);\n    float _2694 = _2682.x * max(dot(_2672, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2699 = clamp(dot(n, l), 0.0, 1.0);\n    float _2722 = clamp(dot(n, _2672.xyz), -1.0, 1.0);\n    float _2741 = min(sqrt(1.0 - (_2722 * _2722)) / max(abs(dot(n, world - lpos)) / max(dot(_2672, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2744 = _2614.y;\n    float _2746;\n    if (_2744 > 0.0)\n    {\n        _2746 = _2744;\n    }\n    else\n    {\n        _2746 = 1.5 * _2694;\n    }\n    vec4 _2766 = vec4(world + (n * (_2746 * sqrt(1.0 - (_2699 * _2699)))), 1.0);\n    float _2770 = dot(_2672, _2766);\n    float _2773 = _2682.y;\n    if (_2770 < _2773)\n    {\n        return 1.0;\n    }\n    vec2 _2788 = vec2(dot(fa_light_texel(param_4), _2766), dot(fa_light_texel(param_5), _2766)) / vec2(_2770);\n    float _2790 = _2788.x;\n    bool _2793 = _2790 < _2677.x;\n    bool _2802;\n    if (!_2793)\n    {\n        _2802 = _2790 > _2677.z;\n    }\n    else\n    {\n        _2802 = _2793;\n    }\n    bool _2811;\n    if (!_2802)\n    {\n        _2811 = _2788.y < _2677.y;\n    }\n    else\n    {\n        _2811 = _2802;\n    }\n    bool _2820;\n    if (!_2811)\n    {\n        _2820 = _2788.y > _2677.w;\n    }\n    else\n    {\n        _2820 = _2811;\n    }\n    if (_2820)\n    {\n        return 1.0;\n    }\n    float _2826 = _2614.x;\n    float _2828;\n    if (_2826 > 0.0)\n    {\n        _2828 = _2826;\n    }\n    else\n    {\n        _2828 = 1.5 * _2694;\n    }\n    vec2 param_9 = _2788;\n    vec4 param_10 = _2677;\n    float param_11 = _2770 - (_2828 * (1.0 + (0.5 * _2741)));\n    float param_12 = _2694;\n    float param_13 = 1.0;\n    float param_14 = _2682.z * 0.25;\n    float param_15 = (_2694 * min(_2741, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2773, _2682.z);\n    int param_17 = int(_2609.z + 0.5);\n    float param_18 = _2609.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3388 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3394;\n    if (_3388)\n    {\n        _3394 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3394 = _3388;\n    }\n    bool _3400;\n    if (_3394)\n    {\n        _3400 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3400 = _3394;\n    }\n    if (_3400)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3412 = fa_light_texel(param);\n        float _3413 = _3412.z;\n        if (_3413 > 0.5)\n        {\n            traced = true;\n            float _3426 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3432 = ((0.00200000009499490261077880859375 * _3426) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3438 = vec4(world, 1.0);\n            float _3443 = dot(fa_mesh_fs_params[28], _3438);\n            if (_3443 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3460 = vec2(dot(fa_mesh_fs_params[26], _3438), dot(fa_mesh_fs_params[27], _3438)) / vec2(_3443);\n                float _3465 = (_3460.x * 0.5) + 0.5;\n                float _3469;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3469 = (_3460.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3469 = 0.5 - (_3460.y * 0.5);\n                }\n                bool _3485 = _3465 >= 0.0;\n                bool _3491;\n                if (_3485)\n                {\n                    _3491 = _3465 < 1.0;\n                }\n                else\n                {\n                    _3491 = _3485;\n                }\n                bool _3497;\n                if (_3491)\n                {\n                    _3497 = _3469 >= 0.0;\n                }\n                else\n                {\n                    _3497 = _3491;\n                }\n                bool _3503;\n                if (_3497)\n                {\n                    _3503 = _3469 < 1.0;\n                }\n                else\n                {\n                    _3503 = _3497;\n                }\n                if (_3503)\n                {\n                    ivec2 _3510 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3521 = clamp(ivec2(vec2(_3465, _3469) * fa_mesh_fs_params[24].zw), ivec2(0), _3510 - ivec2(1));\n                    float _3525;\n                    if (_3413 < 1.5)\n                    {\n                        _3525 = 1.0;\n                    }\n                    else\n                    {\n                        _3525 = (_3413 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3540 = texelFetch(fa_screen_tex_fa_shadow_smp, _3521, 0);\n                    bool _3543 = _3540.w > 0.5;\n                    bool _3553;\n                    if (_3543)\n                    {\n                        _3553 = abs(_3426 - _3540.x) <= _3432;\n                    }\n                    else\n                    {\n                        _3553 = _3543;\n                    }\n                    if (_3553)\n                    {\n                        best = mod(floor(_3540.z / _3525), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3521 + ivec2(-1);\n                        ivec2 param_2 = _3510;\n                        float param_3 = _3426;\n                        float param_4 = _3432;\n                        float param_5 = _3525;\n                        float param_6 = best;\n                        float _3579 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3579;\n                        ivec2 param_7 = _3521 + ivec2(0, -1);\n                        ivec2 param_8 = _3510;\n                        float param_9 = _3426;\n                        float param_10 = _3432;\n                        float param_11 = _3525;\n                        float param_12 = _3579;\n                        float _3594 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3594;\n                        ivec2 param_13 = _3521 + ivec2(1, -1);\n                        ivec2 param_14 = _3510;\n                        float param_15 = _3426;\n                        float param_16 = _3432;\n                        float param_17 = _3525;\n                        float param_18 = _3594;\n                        float _3609 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3609;\n                        ivec2 param_19 = _3521 + ivec2(-1, 0);\n                        ivec2 param_20 = _3510;\n                        float param_21 = _3426;\n                        float param_22 = _3432;\n                        float param_23 = _3525;\n                        float param_24 = _3609;\n                        float _3624 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3624;\n                        ivec2 param_25 = _3521 + ivec2(1, 0);\n                        ivec2 param_26 = _3510;\n                        float param_27 = _3426;\n                        float param_28 = _3432;\n                        float param_29 = _3525;\n                        float param_30 = _3624;\n                        float _3639 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3639;\n                        ivec2 param_31 = _3521 + ivec2(-1, 1);\n                        ivec2 param_32 = _3510;\n                        float param_33 = _3426;\n                        float param_34 = _3432;\n                        float param_35 = _3525;\n                        float param_36 = _3639;\n                        float _3654 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3654;\n                        ivec2 param_37 = _3521 + ivec2(0, 1);\n                        ivec2 param_38 = _3510;\n                        float param_39 = _3426;\n                        float param_40 = _3432;\n                        float param_41 = _3525;\n                        float param_42 = _3654;\n                        float _3669 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3669;\n                        ivec2 param_43 = _3521 + ivec2(1);\n                        ivec2 param_44 = _3510;\n                        float param_45 = _3426;\n                        float param_46 = _3432;\n                        float param_47 = _3525;\n                        float param_48 = _3669;\n                        float _3684 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3684;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3687 = !traced;\n    bool _3694;\n    if (!_3687)\n    {\n        _3694 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3694 = _3687;\n    }\n    if (_3694)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2113;\n    if (i == 0)\n    {\n        _2113 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2129;\n        if (i == 1)\n        {\n            _2129 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2137;\n            if (i == 2)\n            {\n                _2137 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2137 = fa_shadows[24].w;\n            }\n            _2129 = _2137;\n        }\n        _2113 = _2129;\n    }\n    return _2113;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2416 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2421 = clamp(dot(n, l), 0.0, 1.0);\n    float _2427 = sqrt(1.0 - (_2421 * _2421));\n    float _2435 = min(_2427 / max(_2421, 0.20000000298023223876953125), 4.0);\n    float _2440;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2440 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2440 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2465 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2440 * _2427)), 1.0);\n    float _2472 = _2465.x;\n    bool _2475 = _2472 < fa_shadows[ci * 1 + 16].x;\n    bool _2484;\n    if (!_2475)\n    {\n        _2484 = _2472 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2484 = _2475;\n    }\n    bool _2493;\n    if (!_2484)\n    {\n        _2493 = _2465.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2493 = _2484;\n    }\n    bool _2502;\n    if (!_2493)\n    {\n        _2502 = _2465.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2502 = _2493;\n    }\n    bool _2509;\n    if (!_2502)\n    {\n        _2509 = _2465.z > 1.0;\n    }\n    else\n    {\n        _2509 = _2502;\n    }\n    if (_2509)\n    {\n        return -1.0;\n    }\n    float _2517;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2517 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2517 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2465.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2465.z - ((_2517 * (1.0 + (0.5 * _2435))) / _2416);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2416;\n    float param_5 = _2416 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2435, 3.0)) * 0.5) / _2416;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2895 = int(fa_shadows[25].x + 0.5);\n    if (_2895 < 1)\n    {\n        return 1.0;\n    }\n    float _2910 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2895 - 1;\n    if (_2910 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2922 = _2895 > 1;\n    bool _2929;\n    if (_2922)\n    {\n        _2929 = _2910 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2929 = _2922;\n    }\n    if (_2929)\n    {\n        ci = 1;\n    }\n    bool _2933 = _2895 > 2;\n    bool _2940;\n    if (_2933)\n    {\n        _2940 = _2910 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2940 = _2933;\n    }\n    if (_2940)\n    {\n        ci = 2;\n    }\n    bool _2944 = _2895 > 3;\n    bool _2951;\n    if (_2944)\n    {\n        _2951 = _2910 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2951 = _2944;\n    }\n    if (_2951)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2962 = min(_2895, 4);\n    float _3003;\n    for (int c = ci; c < _2962; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2982 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2982;\n            break;\n        }\n        if (_2982 < 0.0)\n        {\n            continue;\n        }\n        s = _2982;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3003 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3003 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3022 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3003, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2910 - (fa_shadow_split_at(param_7) - _3022)) / _3022, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3054;\n        if ((ci + 1) < _2895)\n        {\n            _3054 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3054 = 1.0;\n        }\n        s = mix(s, _3054, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3162 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3168;\n    if (_3162)\n    {\n        _3168 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3168 = _3162;\n    }\n    if (_3168)\n    {\n        float _3182 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3190 = vec4(fa_world_pos, 1.0);\n        float _3196 = dot(fa_mesh_fs_params[28], _3190);\n        if (_3196 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3215 = vec2(dot(fa_mesh_fs_params[26], _3190), dot(fa_mesh_fs_params[27], _3190)) / vec2(_3196);\n            float _3220 = (_3215.x * 0.5) + 0.5;\n            float _3224;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3224 = (_3215.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3224 = 0.5 - (_3215.y * 0.5);\n            }\n            bool _3240 = _3220 >= 0.0;\n            bool _3246;\n            if (_3240)\n            {\n                _3246 = _3220 < 1.0;\n            }\n            else\n            {\n                _3246 = _3240;\n            }\n            bool _3252;\n            if (_3246)\n            {\n                _3252 = _3224 >= 0.0;\n            }\n            else\n            {\n                _3252 = _3246;\n            }\n            bool _3258;\n            if (_3252)\n            {\n                _3258 = _3224 < 1.0;\n            }\n            else\n            {\n                _3258 = _3252;\n            }\n            if (_3258)\n            {\n                vec4 _3283 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3220, _3224) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3286 = _3283.w > 0.5;\n                bool _3302;\n                if (_3286)\n                {\n                    _3302 = abs(_3182 - _3283.x) <= (((0.00200000009499490261077880859375 * _3182) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3302 = _3286;\n                }\n                if (_3302)\n                {\n                    rt_hit = true;\n                    rt_vis = _3283.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3309 = !rt_hit;\n    bool _3316;\n    if (!_3309)\n    {\n        _3316 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3316 = _3309;\n    }\n    if (_3316)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3332;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3332 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3332 = rt_vis;\n        }\n        return _3332;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4998 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5005;\n    if (!_4998)\n    {\n        _5005 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5005 = _4998;\n    }\n    if (_5005)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5018 = fa_light_texel(param);\n    float _5019 = _5018.y;\n    float len = _5019;\n    if (_5019 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5031 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5040 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5031);\n    if (_5040 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5046 = len;\n    float _5049 = min(_5046, 0.89999997615814208984375 * dist);\n    len = _5049;\n    float _5054 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5031);\n    float _5059 = _5054 + (0.5 * _5049);\n    vec3 _5065 = world + (gn * _5054);\n    float _5067 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5128;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5082 = (float(k) + _5067) * 0.083333335816860198974609375;\n        vec3 _5090 = _5065 + (l * (_5082 * len));\n        vec4 _5096 = vec4(_5090, 1.0);\n        float _5101 = dot(fa_mesh_fs_params[28], _5096);\n        if (_5101 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5119 = vec2(dot(fa_mesh_fs_params[26], _5096), dot(fa_mesh_fs_params[27], _5096)) / vec2(_5101);\n        float _5123 = _5119.x * 0.5;\n        float _5124 = _5123 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5128 = (_5119.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5128 = 0.5 - (_5119.y * 0.5);\n        }\n        bool _5144 = _5124 < 0.0;\n        bool _5151;\n        if (!_5144)\n        {\n            _5151 = _5124 >= 1.0;\n        }\n        else\n        {\n            _5151 = _5144;\n        }\n        bool _5158;\n        if (!_5151)\n        {\n            _5158 = _5128 < 0.0;\n        }\n        else\n        {\n            _5158 = _5151;\n        }\n        bool _5165;\n        if (!_5158)\n        {\n            _5165 = _5128 >= 1.0;\n        }\n        else\n        {\n            _5165 = _5158;\n        }\n        if (_5165)\n        {\n            break;\n        }\n        vec4 _5189 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5124, _5128) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5189.w < 0.5)\n        {\n            continue;\n        }\n        float _5207 = (dot(fa_mesh_fs_params[29].xyz, _5090) + fa_mesh_fs_params[29].w) - _5189.x;\n        if ((_5207 > _5054) && (_5207 < _5059))\n        {\n            occ = max(occ, (1.0 - (_5082 * _5082)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5124, 0.5 - _5123), min(_5128, 1.0 - _5128))));\n        }\n    }\n    return 1.0 - (occ * _5040);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5339 = fa_baked_keep(param);\n    if (_5339 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5365 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6634 = _5365.color;\n    float _6635 = _5365.attenuation;\n    float _6636 = _5365.shadow;\n    bool _5368 = _5365.type == 0;\n    if (_5368 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5365.direction;\n        float _5379 = fa_shadow_factor(param_5, param_6);\n        _6636 = _5379;\n        _6634 *= _5379;\n    }\n    else\n    {\n        bool _5390 = _5365.type != 0;\n        bool _5396;\n        if (_5390)\n        {\n            _5396 = _6635 > 0.0;\n        }\n        else\n        {\n            _5396 = _5390;\n        }\n        if (_5396)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5365.direction;\n            float _5415 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6636 = _5415;\n            _6634 *= _5415;\n        }\n    }\n    bool _5425 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5431;\n    if (_5425)\n    {\n        _5431 = _6635 > 0.0;\n    }\n    else\n    {\n        _5431 = _5425;\n    }\n    if (_5431)\n    {\n        float _5438;\n        if (_5368)\n        {\n            _5438 = 1000000000.0;\n        }\n        else\n        {\n            _5438 = _5365._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5365.direction;\n        float param_18 = _5438;\n        float _5456 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6636 *= _5456;\n        _6634 *= _5456;\n    }\n    float _5469 = _6635;\n    float _5470 = _5469 * _5339;\n    _6635 = _5470;\n    vec3 _5474 = _6634;\n    vec3 _5475 = _5474 * _5339;\n    _6634 = _5475;\n    return LightSample(_5365.direction, _5475, _5470, _6636, _5365._distance, _5365.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _5486 = n < 0;\n    bool _5493;\n    if (!_5486)\n    {\n        _5493 = n >= fa_light_count();\n    }\n    else\n    {\n        _5493 = _5486;\n    }\n    if (_5493)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    LightSample _5508 = fa_light_shadowed(param_1, param_2, param_3);\n    return _5508;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4373 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4381 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4384 = int(_4373);\n    int _4387 = int(_4381);\n    float _4397 = _4381 - float(_4387);\n    int _4453 = (_4384 * 9) + _4387;\n    int _4473 = ((_4384 + 1) * 9) + _4387;\n    return mix(mix(_4448[_4453], _4448[_4453 + 1], _4397), mix(_4448[_4473], _4448[_4473 + 1], _4397), _4373 - float(_4384));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _6500 = false;\n    float _6501 = 1.0;\n    float _6502 = 1.0;\n    float _6503 = 1.0;\n    float _6504 = 0.0;\n    float _6505 = 0.0;\n    float _6506 = 0.0;\n    float _6507 = 0.0;\n    float _6509 = 1.0;\n    bool _6510 = false;\n    vec3 _6511 = vec3(0.0);\n    float _6512 = 1.0;\n    float _6513 = 1.0;\n    float _6514 = 1.0;\n    float _6515 = 0.0;\n    float _6516 = 0.0;\n    vec3 _6517 = vec3(1.0, 0.0, 0.0);\n    vec3 _6518 = vec3(0.0, 0.0, 1.0);\n    float _6519 = 1.0;\n    float _6520 = 1.0;\n    float _4523 = clamp(s.specular, 0.0, 1.0);\n    float _4527 = clamp(s.ior, 1.0, 3.0);\n    bool _4532 = (_4523 != 1.0) || (_4527 != 1.5);\n    bool _4541;\n    if (!_4532)\n    {\n        _4541 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4541 = _4532;\n    }\n    if (_4541)\n    {\n        float _4549 = (_4527 - 1.0) / (_4527 + 1.0);\n        f0 = mix(min(vec3(_4549 * _4549) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4523, s.albedo, vec3(metallic));\n        _6501 = mix(_4523, 1.0, metallic);\n        _6500 = true;\n    }\n    float _4576 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4576 > 0.0)\n    {\n        float _4584 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _6504 = _4576;\n        _6505 = _4584;\n        float _4591 = _4584 * _4584;\n        _6506 = _4591;\n        _6507 = _4591 * _4591;\n        float _4603 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _6509 = _4603;\n        _6502 = 1.0 - (_4576 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4603, 0.0, 1.0), 5.0))));\n        _6500 = true;\n    }\n    vec3 _4622 = max(s.sheen_color, vec3(0.0));\n    float _4631 = max(_4622.x, max(_4622.y, _4622.z));\n    if (_4631 > 0.0)\n    {\n        float _4639 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _6510 = true;\n        _6511 = _4622;\n        _6512 = _4639;\n        _6513 = _4639 * _4639;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4639;\n        float _4656 = fa_sheen_albedo(param, param_1);\n        _6515 = _4656;\n        _6514 = 1.0 - min(_4631 * _4656, 1.0);\n        _6500 = true;\n    }\n    _6503 = _6502 * _6514;\n    float _4675 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4675 != 0.0)\n    {\n        vec3 _4690 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _4690;\n        if (dot(_4690, _4690) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _4702 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_4702.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _4702.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _4702.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _4706 = t;\n        vec3 _4707 = normalize(_4706);\n        t = _4707;\n        vec3 _4732 = normalize((_4707 * cos(s.anisotropy_rotation)) + ((cross(n, _4707) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _6517 = _4732;\n        _6518 = cross(n, _4732);\n        float _4742 = roughness * roughness;\n        float _4748 = mix(_4742, 1.0, _4675 * _4675);\n        bool _4750 = _4675 > 0.0;\n        _6519 = _4750 ? _4748 : _4742;\n        _6520 = _4750 ? _4742 : _4748;\n        _6516 = _4675;\n        _6500 = true;\n    }\n    return FaLayers(_6500, _6501, _6502, _6503, _6504, _6505, _6506, _6507, i.world_normal, _6509, _6510, _6511, _6512, _6513, _6514, _6515, _6516, _6517, _6518, _6519, _6520);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4337 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4340 = _4337.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4340 * _4340, exp2((-9.27999973297119140625) * ndv)) * _4340) + _4337.y)) + _4337.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _3924 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _3931 = dot(by.xyz, fa_world_pos) + by.w;\n    float _3938 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _3944 = dot(bx.xyz, d);\n    float _3948 = dot(by.xyz, d);\n    float _3952 = dot(bz.xyz, d);\n    float _3958;\n    if (_3944 > 9.9999999747524270787835121154785e-07)\n    {\n        _3958 = (1.0 - _3924) / _3944;\n    }\n    else\n    {\n        float _3972;\n        if (_3944 < (-9.9999999747524270787835121154785e-07))\n        {\n            _3972 = ((-1.0) - _3924) / _3944;\n        }\n        else\n        {\n            _3972 = 1000000015047466219876688855040.0;\n        }\n        _3958 = _3972;\n    }\n    float tx = _3958;\n    float _3989;\n    if (_3948 > 9.9999999747524270787835121154785e-07)\n    {\n        _3989 = (1.0 - _3931) / _3948;\n    }\n    else\n    {\n        float _4002;\n        if (_3948 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4002 = ((-1.0) - _3931) / _3948;\n        }\n        else\n        {\n            _4002 = 1000000015047466219876688855040.0;\n        }\n        _3989 = _4002;\n    }\n    float ty = _3989;\n    float _4018;\n    if (_3952 > 9.9999999747524270787835121154785e-07)\n    {\n        _4018 = (1.0 - _3938) / _3952;\n    }\n    else\n    {\n        float _4031;\n        if (_3952 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4031 = ((-1.0) - _3938) / _3952;\n        }\n        else\n        {\n            _4031 = 1000000015047466219876688855040.0;\n        }\n        _4018 = _4031;\n    }\n    float _4043 = tx;\n    float _4046 = (_4043 > 0.0) ? _4043 : 1000000015047466219876688855040.0;\n    tx = _4046;\n    float _4047 = ty;\n    float _4050 = (_4047 > 0.0) ? _4047 : 1000000015047466219876688855040.0;\n    ty = _4050;\n    float _4060 = min(_4046, min(_4050, (_4018 > 0.0) ? _4018 : 1000000015047466219876688855040.0));\n    if (_4060 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4076 = (fa_world_pos + (d * _4060)) - posw.xyz;\n    vec3 _4081;\n    if (dot(_4076, _4076) > 1.0000000133514319600180897396058e-10)\n    {\n        _4081 = normalize(_4076);\n    }\n    else\n    {\n        _4081 = d;\n    }\n    return _4081;\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3738 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3741 = _3738.x;\n    float _3743 = _3738.z;\n    vec2 e = vec2(_3741, _3743);\n    if (_3738.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3743)) * ((_3741 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3741)) * ((_3743 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3790;\n    if (lv == 0)\n    {\n        _3790 = 0.0;\n    }\n    else\n    {\n        _3790 = res + 2.0;\n    }\n    float _3800;\n    if (lv == 0)\n    {\n        _3800 = 0.0;\n    }\n    else\n    {\n        _3800 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3790, _3800)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3846;\n    if (res > 64.5)\n    {\n        _3846 = 5.0;\n    }\n    else\n    {\n        _3846 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3861 = clamp(rough, 0.0, 1.0) * (_3846 - 1.0);\n    int _3868 = int(min(floor(_3861), _3846 - 2.0));\n    float _3873 = _3861 - float(_3868);\n    vec3 param = d;\n    vec2 _3877 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _3868;\n    vec2 param_4 = _3877;\n    vec3 _3887 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_3873 < 0.00200000009499490261077880859375)\n    {\n        return _3887;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _3868 + 1;\n    vec2 param_8 = _3877;\n    return mix(_3887, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_3873));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4099 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4103 = _4099 > 0.0005000000237487256526947021484375;\n    bool _4110;\n    if (_4103)\n    {\n        _4110 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4110 = _4103;\n    }\n    if (_4110)\n    {\n        float _4116 = rough * rough;\n        float _4147 = 0.60000002384185791015625 * _4116;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4116)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4147, 0.0500000007450580596923828125 + _4147, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4116 * 0.60000002384185791015625)) * _4099;\n    }\n    vec4 _4213;\n    vec4 _4234;\n    vec4 _4248;\n    vec4 _4262;\n    vec4 _4276;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4099;\n        bool _4203;\n        if (_4103)\n        {\n            _4203 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4203 = _4103;\n        }\n        bool run = _4203;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4213 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4213 = fa_mesh_fs_params[47];\n            }\n            origin = _4213.xy;\n            res = _4213.z;\n            wgt = _4213.w;\n            run = _4213.w > 0.0;\n            if (t == 1)\n            {\n                _4234 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4234 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4248 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4248 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4262 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4262 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4276 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4276 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4234;\n                vec4 param_2 = _4248;\n                vec4 param_3 = _4262;\n                vec4 param_4 = _4276;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _4783;\n        if (L.aniso >= 0.0)\n        {\n            _4783 = L.b;\n        }\n        else\n        {\n            _4783 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_4783, v), _4783), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _4814 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _4814.x) + (vec3(L.f90) * _4814.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _4884 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _4884.x) + _4884.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _4945 = clamp(s.metallic, 0.0, 1.0);\n    float _4949 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _4960 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _4960;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _4945;\n    float param_5 = _4949;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_4945));\n    FaLayers _4977 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _4977;\n    vec3 param_8 = _4960;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _4949;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _5577 = fa_light_unshadowed(param, param_1);\n        float _5585 = dot(_5577.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_5585 > bestPower)\n        {\n            bestPower = _5585;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _5614 = fa_light(param_2, param_3);\n        float _5622;\n        if (dot(s.normal, _5614.direction) > 0.5)\n        {\n            _5622 = 1.0;\n        }\n        else\n        {\n            _5622 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _5614.color) * _5622);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3082 = int(fa_shadows[25].x + 0.5);\n    float _3092 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3097 = _3082 > 0;\n    bool _3106;\n    if (_3097)\n    {\n        int param = _3082 - 1;\n        _3106 = _3092 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3106 = _3097;\n    }\n    if (_3106)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3112 = _3082 > 1;\n        bool _3119;\n        if (_3112)\n        {\n            _3119 = _3092 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3119 = _3112;\n        }\n        if (_3119)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3125 = _3082 > 2;\n        bool _3132;\n        if (_3125)\n        {\n            _3132 = _3092 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3132 = _3125;\n        }\n        if (_3132)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3138 = _3082 > 3;\n        bool _3145;\n        if (_3138)\n        {\n            _3145 = _3092 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3145 = _3138;\n        }\n        if (_3145)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6354 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6354 = -_6354;\n    }\n    vec3 _6024 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _6354, fa_world_tangent, fa_uv, fa_vertex_color, _6024, gl_FrontFacing);\n    Surface _6032 = fa_standard_surface(param_1);\n    vec3 _6385 = _6032.albedo;\n    float _6386 = _6032.alpha;\n    vec3 _6387 = _6032.normal;\n    float _6388 = _6032.metallic;\n    float _6389 = _6032.roughness;\n    float _6390 = _6032.occlusion;\n    vec3 _6391 = _6032.emission;\n    float _6392 = _6032.clearcoat;\n    float _6393 = _6032.clearcoat_roughness;\n    vec3 _6394 = _6032.sheen_color;\n    float _6395 = _6032.sheen_roughness;\n    float _6396 = _6032.anisotropy;\n    float _6397 = _6032.anisotropy_rotation;\n    float _6398 = _6032.specular;\n    float _6399 = _6032.ior;\n    vec3 _6400 = _6032.specular_color;\n    float _6401 = _6032.transmission;\n    float _6402 = _6032.thickness;\n    vec3 _6403 = _6032.attenuation_color;\n    float _6404 = _6032.attenuation_distance;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6354, fa_world_tangent, fa_uv, fa_vertex_color, _6024, gl_FrontFacing);\n    Surface param_3 = _6032;\n    surface(param_2, param_3);\n    _6385 = param_3.albedo;\n    _6386 = param_3.alpha;\n    _6387 = param_3.normal;\n    _6388 = param_3.metallic;\n    _6389 = param_3.roughness;\n    _6390 = param_3.occlusion;\n    _6391 = param_3.emission;\n    _6392 = param_3.clearcoat;\n    _6393 = param_3.clearcoat_roughness;\n    _6394 = param_3.sheen_color;\n    _6395 = param_3.sheen_roughness;\n    _6396 = param_3.anisotropy;\n    _6397 = param_3.anisotropy_rotation;\n    _6398 = param_3.specular;\n    _6399 = param_3.ior;\n    _6400 = param_3.specular_color;\n    _6401 = param_3.transmission;\n    _6402 = param_3.thickness;\n    _6403 = param_3.attenuation_color;\n    _6404 = param_3.attenuation_distance;\n    vec3 param_4 = fa_world_pos;\n    vec3 param_5 = _6354;\n    vec3 param_6 = param_3.albedo;\n    vec3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _6385 = param_6;\n    _6387 = param_7;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6385;\n    }\n    else\n    {\n        vec3 _6071 = _6387;\n        vec3 _6072 = normalize(_6071);\n        _6387 = _6072;\n        SurfaceInput param_8 = SurfaceInput(fa_world_pos, _6354, fa_world_tangent, fa_uv, fa_vertex_color, _6024, gl_FrontFacing);\n        Surface param_9 = Surface(_6385, _6386, _6072, _6388, _6389, _6390, _6391, _6392, _6393, _6394, _6395, _6396, _6397, _6398, _6399, _6400, _6401, _6402, _6403, _6404);\n        vec3 _6083 = lighting(param_8, param_9);\n        result = _6083;\n    }\n    vec3 _6087 = result;\n    vec3 _6088 = _6087 + _6391;\n    result = _6088;\n    vec3 param_10 = _6088;\n    vec3 param_11 = fa_world_pos;\n    result = fa_shadow_debug(param_10, param_11);\n    bool _6097 = fa_mesh_fs_params[7].w > 0.0;\n    bool _6104;\n    if (!_6097)\n    {\n        _6104 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _6104 = _6097;\n    }\n    if (_6104)\n    {\n        vec3 _6113 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _6119 = dot(_6113, fa_mesh_fs_params[9].xyz);\n        bool _6123 = fa_mesh_fs_params[9].w > 0.5;\n        float _6124;\n        if (_6123)\n        {\n            _6124 = _6119;\n        }\n        else\n        {\n            _6124 = length(_6113);\n        }\n        float _6136 = _6124 - fa_mesh_fs_params[8].x;\n        if (_6136 > 0.0)\n        {\n            float _6145 = fa_mesh_fs_params[7].w * _6136;\n            float tau = _6145 * _6145;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6161;\n                if (_6123)\n                {\n                    _6161 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _6119);\n                }\n                else\n                {\n                    _6161 = fa_mesh_fs_params[0].y;\n                }\n                float _6182 = mix(_6161, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _6124, 0.0, 1.0));\n                float _6186 = fa_world_pos.y - _6182;\n                float _6191 = _6182 - fa_mesh_fs_params[8].z;\n                float _6196 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6199 = _6191 <= 0.0;\n                bool _6200 = !_6199;\n                bool _6206;\n                if (_6200)\n                {\n                    _6206 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6206 = _6199;\n                }\n                float _6207;\n                if (_6206)\n                {\n                    _6207 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6207 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6191, 80.0));\n                }\n                bool _6234;\n                if (_6200)\n                {\n                    _6234 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6234 = _6199;\n                }\n                float _6235;\n                if (_6234)\n                {\n                    _6235 = fa_mesh_fs_params[8].y * _6191;\n                }\n                else\n                {\n                    _6235 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6191, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6260 = _6196 <= 0.0;\n                bool _6267;\n                if (!_6260)\n                {\n                    _6267 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6267 = _6260;\n                }\n                float _6268;\n                if (_6267)\n                {\n                    _6268 = fa_mesh_fs_params[8].y * _6196;\n                }\n                else\n                {\n                    _6268 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6196, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6295;\n                if (abs(_6186) < 0.001000000047497451305389404296875)\n                {\n                    _6295 = _6207;\n                }\n                else\n                {\n                    _6295 = (_6268 - _6235) / _6186;\n                }\n                tau += (_6136 * max(_6295, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    fa_frag_color = vec4(result, _6386);\n}\n\n",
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
            "inst_name": "_470",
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
            "inst_name": "_2123",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5628",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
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
