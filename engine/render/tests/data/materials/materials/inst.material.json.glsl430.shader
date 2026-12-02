{
  "format": "factoria.shader/1",
  "engine": "0.42.1",
  "template": "be65d94785e7b88e420a6681c0731cf2a704ae732b7e81d255f567111d9d6d75",
  "slang": "glsl430",
  "params": [
    "boost"
  ],
  "textures": [],
  "instanced": [
    {
      "name": "raise",
      "vec4": 0,
      "offset": 0,
      "components": 1
    },
    {
      "name": "tint",
      "vec4": 1,
      "offset": 0,
      "components": 4
    }
  ],
  "instanceVec4": 2,
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _94 = cross(model[1].xyz, model[2].xyz);\n    float _100 = (dot(model[0].xyz, _94) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_94 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _100, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _100), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_uv = param_6.uv;\n    fa_vertex_color = param_6.color;\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4918[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1596 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1603;\n    if (!_1596)\n    {\n        _1603 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1603 = _1596;\n    }\n    bool _1611;\n    if (!_1603)\n    {\n        _1611 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1611 = _1603;\n    }\n    bool _1618;\n    if (!_1611)\n    {\n        _1618 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1618 = _1611;\n    }\n    bool _1625;\n    if (!_1618)\n    {\n        _1625 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1625 = _1618;\n    }\n    if (_1625)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1635 = vec4(world_pos, 1.0);\n    float _1641 = dot(fa_mesh_fs_params[16], _1635);\n    if (!(_1641 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1663 = vec2(dot(fa_mesh_fs_params[14], _1635), dot(fa_mesh_fs_params[15], _1635)) / vec2(_1641);\n    int _1667 = int(fa_mesh_fs_params[18].x);\n    int _1671 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1671) + clamp(int(floor(((_1663.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1671 - 1)) * _1667)) + clamp(int(floor(((_1663.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1667 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1747 = fa_cluster_texel(param);\n    return ivec2(int(_1747.x), int(_1747.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6580 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6583 = fwidth(_6580);\n    bool _6586 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6593;\n    if (!_6586)\n    {\n        _6593 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6593 = _6586;\n    }\n    if (_6593)\n    {\n        fa_rt_slope = min(1.5 * _6583, 0.100000001490116119384765625 * _6580);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6609 = fa_cluster_lookup(param);\n    fa_cl_slot = _6609.x;\n    fa_cl_local = _6609.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7797 = fa_linear_to_srgb(param);\n        c = _7797;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7805 = fa_srgb_to_linear(param_1);\n            c = _7805;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _541;\n    if (i.front_facing)\n    {\n        _541 = i.world_normal;\n    }\n    else\n    {\n        _541 = -i.world_normal;\n    }\n    vec3 _565 = normalize(i.world_tangent.xyz - (_541 * dot(_541, i.world_tangent.xyz)));\n    vec3 _592 = normalize(((_565 * m.x) + ((cross(_541, _565) * i.world_tangent.w) * m.y)) + (_541 * m.z));\n    vec3 _595;\n    if (i.front_facing)\n    {\n        _595 = _592;\n    }\n    else\n    {\n        _595 = -_592;\n    }\n    return _595;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7837 = fa_tex_fix(param_2, param_3);\n    vec4 _10192 = base_t;\n    _10192.x = _7837.x;\n    _10192.y = _7837.y;\n    _10192.z = _7837.z;\n    base_t = _10192;\n    vec4 _7851 = (_10192 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _9939 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7885 = fa_tex_fix(param_6, param_7);\n        vec3 _7888 = (_7885 * 2.0) - vec3(1.0);\n        vec2 _7893 = _7888.xy * fa_mesh_fs_params[6].x;\n        vec3 _10200 = _7888;\n        _10200.x = _7893.x;\n        _10200.y = _7893.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _10200;\n        _9939 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _7923 = fa_tex_fix(param_12, param_13);\n    vec4 _10203 = mrt;\n    _10203.x = _7923.x;\n    _10203.y = _7923.y;\n    _10203.z = _7923.z;\n    mrt = _10203;\n    vec4 _7953 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _7953.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _7964 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _7996 = fa_tex_fix(param_20, param_21);\n    float _9944 = fa_mesh_fs_params[20].x;\n    float _9945 = fa_mesh_fs_params[20].y;\n    float _9948 = fa_mesh_fs_params[20].z;\n    float _9947 = fa_mesh_fs_params[21].w;\n    float _9950 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _9944 *= _7964.y;\n            _9945 *= _7964.z;\n            _9947 *= _7953.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _9948 *= mrt.x;\n            _9950 *= mrt.w;\n        }\n    }\n    return Surface(_7851.xyz, _7851.w, _9939, clamp(fa_mesh_fs_params[5].x * _7923.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7923.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7964.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7996), _9944, _9945, fa_mesh_fs_params[21].xyz, _9947, _9948, fa_mesh_fs_params[20].w, _9950, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1827 = rect.zw - rect.xy;\n    vec2 _1831 = _1827 * atlas;\n    vec2 _1835 = ddx * _1831;\n    vec2 _1839 = ddy * _1831;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1827), clamp(0.5 * log2(max(max(dot(_1835, _1835), dot(_1839, _1839)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1872 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1879;\n    if (!_1872)\n    {\n        _1879 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1879 = _1872;\n    }\n    if (_1879)\n    {\n        return;\n    }\n    vec3 _1885 = dFdx(world_pos);\n    vec3 _1888 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1892 = fa_cluster_texel(param);\n    int _1896 = int(_1892.w);\n    if (_1896 < 1)\n    {\n        return;\n    }\n    int _1906 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1906;\n    vec4 _1910 = fa_light_texel(param_1);\n    vec2 _1913 = _1910.yz;\n    int _1917 = int(_1910.w);\n    int param_2 = _1906 + 1;\n    vec4 _1922 = fa_light_texel(param_2);\n    float _1923 = _1922.x;\n    int _1929 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1933 = int(_1892.z);\n    vec3 _2198;\n    for (int k = 0; k < _1896; k++)\n    {\n        int _1946 = _1933 + k;\n        int param_3 = _1917 + (_1946 >> 2);\n        int _1963 = (_1906 + 2) + (int(fa_light_texel(param_3)[_1946 & 3]) * 7);\n        int param_4 = _1963 + 6;\n        vec4 _1968 = fa_light_texel(param_4);\n        if (((int(_1968.w + 0.5) >> _1929) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1963;\n        vec4 _1983 = fa_light_texel(param_5);\n        int param_6 = _1963 + 1;\n        vec4 _1988 = fa_light_texel(param_6);\n        int param_7 = _1963 + 2;\n        vec4 _1993 = fa_light_texel(param_7);\n        vec3 _1996 = _1983.xyz;\n        float _2001 = dot(_1996, world_pos) + _1983.w;\n        vec3 _2003 = _1988.xyz;\n        float _2008 = dot(_2003, world_pos) + _1988.w;\n        vec3 _2010 = _1993.xyz;\n        float _2015 = dot(_2010, world_pos) + _1993.w;\n        bool _2020 = abs(_2001) > 0.5;\n        bool _2028;\n        if (!_2020)\n        {\n            _2028 = abs(_2008) > 0.5;\n        }\n        else\n        {\n            _2028 = _2020;\n        }\n        bool _2036;\n        if (!_2028)\n        {\n            _2036 = abs(_2015) > 0.5;\n        }\n        else\n        {\n            _2036 = _2028;\n        }\n        if (_2036)\n        {\n            continue;\n        }\n        float _2051 = clamp(dot(geo_normal, normalize(_2010)) * _1968.z, 0.0, 1.0);\n        if (_2051 <= 0.0)\n        {\n            continue;\n        }\n        float _2071 = (clamp((0.5 - abs(_2015)) * 10.0, 0.0, 1.0) * _2051) * _1968.x;\n        vec2 _2079 = vec2(_2001 + 0.5, 0.5 - _2008);\n        vec2 _2089 = vec2(dot(_1996, _1885), dot(_2003, _1885));\n        vec2 _2099 = vec2(dot(_1996, _1888), dot(_2003, _1888));\n        int param_8 = _1963 + 5;\n        vec4 _2104 = fa_light_texel(param_8);\n        int param_9 = _1963 + 3;\n        vec4 _2109 = fa_light_texel(param_9);\n        int param_10 = _1963 + 4;\n        vec4 _2114 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2104.xyz;\n        bool _2124 = _2109.z > _2109.x;\n        if (_2124)\n        {\n            vec4 param_11 = _2109;\n            vec2 param_12 = _2079;\n            vec2 param_13 = _1913;\n            vec2 param_14 = _2089;\n            vec2 param_15 = _2099;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1923 > 0.5) && (_1923 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2150 = fa_dc_to_linear(param_16);\n                vec4 _10027 = tx;\n                _10027.x = _2150.x;\n                _10027.y = _2150.y;\n                _10027.z = _2150.z;\n                tx = _10027;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2071 * tex_a) * _2104.w, 0.0, 1.0)));\n        if (_2114.z > _2114.x)\n        {\n            vec4 param_17 = _2114;\n            vec2 param_18 = _2079;\n            vec2 param_19 = _1913;\n            vec2 param_20 = _2089;\n            vec2 param_21 = _2099;\n            vec4 _2194 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1923 > 1.5)\n            {\n                vec3 param_22 = _2194.xyz;\n                vec3 _2204 = fa_dc_to_srgb(param_22);\n                _2198 = _2204;\n            }\n            else\n            {\n                _2198 = _2194.xyz;\n            }\n            vec3 _2213 = (_2198 * 2.0) - vec3(1.0);\n            vec2 _2218 = _2213.xy * _1968.y;\n            vec3 _2240 = (normalize(_1996) * _2218.x) + (normalize(_2003) * _2218.y);\n            vec3 _2243 = normalize(normal);\n            normal = normalize(mix(_2243, normalize((_2243 * max(_2213.z, 0.0500000007450580596923828125)) + (_2240 - (_2243 * dot(_2243, _2240)))), vec3(clamp(_2071 * (_2124 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4843 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4851 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4854 = int(_4843);\n    int _4857 = int(_4851);\n    float _4867 = _4851 - float(_4857);\n    int _4922 = (_4854 * 9) + _4857;\n    int _4942 = ((_4854 + 1) * 9) + _4857;\n    return mix(mix(_4918[_4922], _4918[_4922 + 1], _4867), mix(_4918[_4942], _4918[_4942 + 1], _4867), _4843 - float(_4854));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _9862 = false;\n    float _9863 = 1.0;\n    float _9864 = 1.0;\n    float _9865 = 1.0;\n    float _9866 = 0.0;\n    float _9867 = 0.0;\n    float _9868 = 0.0;\n    float _9869 = 0.0;\n    float _9871 = 1.0;\n    bool _9872 = false;\n    vec3 _9873 = vec3(0.0);\n    float _9874 = 1.0;\n    float _9875 = 1.0;\n    float _9876 = 1.0;\n    float _9877 = 0.0;\n    float _9878 = 0.0;\n    vec3 _9879 = vec3(1.0, 0.0, 0.0);\n    vec3 _9880 = vec3(0.0, 0.0, 1.0);\n    float _9881 = 1.0;\n    float _9882 = 1.0;\n    float _4992 = clamp(s.specular, 0.0, 1.0);\n    float _4996 = clamp(s.ior, 1.0, 3.0);\n    bool _5001 = (_4992 != 1.0) || (_4996 != 1.5);\n    bool _5010;\n    if (!_5001)\n    {\n        _5010 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5010 = _5001;\n    }\n    if (_5010)\n    {\n        float _5018 = (_4996 - 1.0) / (_4996 + 1.0);\n        f0 = mix(min(vec3(_5018 * _5018) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4992, s.albedo, vec3(metallic));\n        _9863 = mix(_4992, 1.0, metallic);\n        _9862 = true;\n    }\n    float _5045 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5045 > 0.0)\n    {\n        float _5053 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _9866 = _5045;\n        _9867 = _5053;\n        float _5060 = _5053 * _5053;\n        _9868 = _5060;\n        _9869 = _5060 * _5060;\n        float _5072 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _9871 = _5072;\n        _9864 = 1.0 - (_5045 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5072, 0.0, 1.0), 5.0))));\n        _9862 = true;\n    }\n    vec3 _5091 = max(s.sheen_color, vec3(0.0));\n    float _5100 = max(_5091.x, max(_5091.y, _5091.z));\n    if (_5100 > 0.0)\n    {\n        float _5108 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _9872 = true;\n        _9873 = _5091;\n        _9874 = _5108;\n        _9875 = _5108 * _5108;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5108;\n        float _5125 = fa_sheen_albedo(param, param_1);\n        _9877 = _5125;\n        _9876 = 1.0 - min(_5100 * _5125, 1.0);\n        _9862 = true;\n    }\n    _9865 = _9864 * _9876;\n    float _5144 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5144 != 0.0)\n    {\n        vec3 _5159 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5159;\n        if (dot(_5159, _5159) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5171 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5171.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5171.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5171.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5175 = t;\n        vec3 _5176 = normalize(_5175);\n        t = _5176;\n        vec3 _5201 = normalize((_5176 * cos(s.anisotropy_rotation)) + ((cross(n, _5176) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _9879 = _5201;\n        _9880 = cross(n, _5201);\n        float _5211 = roughness * roughness;\n        float _5217 = mix(_5211, 1.0, _5144 * _5144);\n        bool _5219 = _5144 > 0.0;\n        _9881 = _5219 ? _5217 : _5211;\n        _9882 = _5219 ? _5211 : _5217;\n        _9878 = _5144;\n        _9862 = true;\n    }\n    return FaLayers(_9862, _9863, _9864, _9865, _9866, _9867, _9868, _9869, i.world_normal, _9871, _9872, _9873, _9874, _9875, _9876, _9877, _9878, _9879, _9880, _9881, _9882);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4010 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4010;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4656 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4661 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4656 > 0.0005000000237487256526947021484375)\n    {\n        if (_4661)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4656;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4656;\n        }\n    }\n    bool _4712 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4712)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4743 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4743)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4661 || _4712) || _4743)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4030 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4033 = _4030.x;\n    float _4035 = _4030.z;\n    vec2 e = vec2(_4033, _4035);\n    if (_4030.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4035)) * ((_4033 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4033)) * ((_4035 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8106 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8111 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8116 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8121 = fa_light_texel(param_3);\n    bool _8124 = _8121.z < 0.5;\n    bool _8132;\n    if (!_8124)\n    {\n        _8132 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8132 = _8124;\n    }\n    if (_8132)\n    {\n        return vec3(0.0);\n    }\n    float _8139 = max(_8106.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8142 = _8111.xyz;\n    vec3 _8146 = _8106.xyz;\n    vec3 _8150 = (fa_world_pos - _8146) / vec3(_8139);\n    vec3 _8159 = min(_8150 + vec3(0.5), (_8142 - vec3(0.5)) - _8150);\n    float _8168 = min(_8159.x, min(_8159.y, _8159.z));\n    if (!(_8168 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8183 = _8142 - vec3(1.0);\n    vec3 _8184 = clamp(_8150, vec3(0.0), _8183);\n    vec3 _8192 = min(floor(_8184), max(_8142 - vec3(2.0), vec3(0.0)));\n    vec3 _8196 = _8184 - _8192;\n    vec3 _8207 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8139));\n    int _8212 = int(_8116.y + 0.5);\n    float _8217 = 0.3257350027561187744140625 * n.y;\n    float _8221 = 0.3257350027561187744140625 * n.z;\n    float _8225 = 0.3257350027561187744140625 * n.x;\n    float _8232 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8239 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8248 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8255 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8268 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8275 = 8 + int(_8121.w);\n    float _8302;\n    float _8315;\n    float _8329;\n    for (int k = 0; k < _8275; k++)\n    {\n        float _8288 = float(k & 1);\n        float _8292 = float((k >> 1) & 1);\n        float _8296 = float((k >> 2) & 1);\n        if (_8288 > 0.5)\n        {\n            _8302 = _8196.x;\n        }\n        else\n        {\n            _8302 = 1.0 - _8196.x;\n        }\n        if (_8292 > 0.5)\n        {\n            _8315 = _8196.y;\n        }\n        else\n        {\n            _8315 = 1.0 - _8196.y;\n        }\n        if (_8296 > 0.5)\n        {\n            _8329 = _8196.z;\n        }\n        else\n        {\n            _8329 = 1.0 - _8196.z;\n        }\n        float _8339 = (_8302 * _8315) * _8329;\n        if (!(_8339 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8352 = min(_8192 + vec3(_8288, _8292, _8296), _8183);\n        int _8372 = int(((_8116.x + _8352.x) + (_8111.x * (_8352.y + (_8111.y * _8352.z)))) + 0.5);\n        vec2 _8387 = vec2(float(_8372 % _8212) * 10.0, 1024.0 + (float(_8372 / _8212) * 11.0));\n        vec2 param_4 = _8387 + vec2(9.5, 10.5);\n        vec4 _8395 = fa_gi_fetch(param_4);\n        bool _8398 = _8395.y < 0.5;\n        bool _8407;\n        if (!_8398)\n        {\n            _8407 = _8395.x > _8121.y;\n        }\n        else\n        {\n            _8407 = _8398;\n        }\n        if (_8407)\n        {\n            continue;\n        }\n        vec3 _8419 = _8207 - (_8146 + (_8352 * _8139));\n        float _8422 = length(_8419);\n        vec3 _8428 = _8419 / vec3(max(_8422, 9.9999997473787516355514526367188e-05));\n        float _8438 = max(9.9999997473787516355514526367188e-05, (dot(-_8428, n) + 1.0) * 0.5);\n        float w = _8339 * (_8438 * _8438);\n        vec3 param_5 = _8428;\n        vec2 param_6 = (_8387 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8457 = fa_gi_fetch(param_6);\n        float _8464 = _8422 / max(_8116.z, 9.9999997473787516355514526367188e-05);\n        float _8467 = _8457.x;\n        if (_8464 > _8467)\n        {\n            float _8480 = max(_8457.y - (_8467 * _8467), 0.0);\n            float _8485 = _8464 - _8467;\n            float _8494 = _8480 / max(_8480 + (_8485 * _8485), 9.9999999600419720025001879548654e-13);\n            w *= ((_8494 * _8494) * _8494);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8387 + vec2(0.5, 10.5);\n        vec2 param_8 = _8387 + vec2(1.5, 10.5);\n        vec2 param_9 = _8387 + vec2(2.5, 10.5);\n        vec2 param_10 = _8387 + vec2(3.5, 10.5);\n        vec2 param_11 = _8387 + vec2(4.5, 10.5);\n        vec2 param_12 = _8387 + vec2(5.5, 10.5);\n        vec2 param_13 = _8387 + vec2(6.5, 10.5);\n        vec2 param_14 = _8387 + vec2(7.5, 10.5);\n        vec2 param_15 = _8387 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8217)) + (fa_gi_fetch(param_9).xyz * _8221)) + (fa_gi_fetch(param_10).xyz * _8225)) + (fa_gi_fetch(param_11).xyz * _8232)) + (fa_gi_fetch(param_12).xyz * _8239)) + (fa_gi_fetch(param_13).xyz * _8248)) + (fa_gi_fetch(param_14).xyz * _8255)) + (fa_gi_fetch(param_15).xyz * _8268)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8168 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8619;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8619 = _8121.x;\n    }\n    else\n    {\n        _8619 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8116.w * _8619);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _8643 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _8648 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8653 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8653) && (k < 8); k++)\n    {\n        int param = _8648 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8643;\n        vec3 _8678 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8683 = param_3 * left;\n        acc += (_8678 * _8683);\n        left -= _8683;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _8712 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8712;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _8754 = vec4(fa_world_pos, 1.0);\n        vec2 _8773 = vec2(dot(fa_mesh_fs_params[26], _8754), dot(fa_mesh_fs_params[27], _8754)) / vec2(max(dot(fa_mesh_fs_params[28], _8754), 9.9999997473787516355514526367188e-05));\n        float _8782;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8782 = (_8773.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8782 = 0.5 - (_8773.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_8773.x * 0.5) + 0.5, _8782) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6550;\n    if (fa_lm.z > 0.5)\n    {\n        _6550 = 0.0;\n    }\n    else\n    {\n        _6550 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6561 = _6550 < 1.0;\n    bool _6567;\n    if (_6561)\n    {\n        int param = li;\n        _6567 = fa_light_baked(param);\n    }\n    else\n    {\n        _6567 = _6561;\n    }\n    return _6567 ? _6550 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _845 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _858 = (c - (ru * hx)) - p;\n        vec3 _864 = ru * (2.0 * hx);\n        float _870 = max(dot(_864, _864), 9.9999999392252902907785028219223e-09);\n        float _874 = dot(_858, _864);\n        float t = clamp((-_874) / _870, 0.0, 1.0);\n        if (_845)\n        {\n            float _889 = dot(r, _864);\n            float _895 = _870 - (_889 * _889);\n            if (abs(_895) > (9.9999997473787516355514526367188e-06 * _870))\n            {\n                t = clamp(((dot(r, _858) * _889) - _874) / _895, 0.0, 1.0);\n            }\n        }\n        return (p + _858) + (_864 * t);\n    }\n    vec3 q = p;\n    float _927 = dot(r, axis);\n    bool _935;\n    if (_845)\n    {\n        _935 = abs(_927) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _935 = _845;\n    }\n    if (_935)\n    {\n        float _945 = dot(c - p, axis) / _927;\n        if (_945 > 0.0)\n        {\n            q = p + (r * _945);\n        }\n    }\n    vec3 _958 = q - c;\n    vec2 xy = vec2(dot(_958, ru), dot(_958, uu));\n    if (shape > 0.5)\n    {\n        float _973 = length(xy);\n        if (_973 > hx)\n        {\n            xy *= (hx / _973);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _607 = abs(d);\n    float _609 = _607.x;\n    float _611 = _607.y;\n    bool _612 = _609 >= _611;\n    bool _620;\n    if (_612)\n    {\n        _620 = _609 >= _607.z;\n    }\n    else\n    {\n        _620 = _612;\n    }\n    int _621;\n    if (_620)\n    {\n        _621 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _635;\n        if (_611 >= _607.z)\n        {\n            _635 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _635 = (d.z > 0.0) ? 4 : 5;\n        }\n        _621 = _635;\n    }\n    return _621;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _765 = dot(d, right);\n    float _769 = dot(d, up);\n    float _780;\n    if (((_765 * _765) + (_769 * _769)) > 1.0000000133514319600180897396058e-10)\n    {\n        _780 = atan(_769, _765) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _780 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_780 - floor(_780)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1011 = fa_light_base(param);\n    bool _1015 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1011;\n    vec4 _1019 = fa_light_texel(param_1);\n    int param_2 = _1011 + 1;\n    vec4 _1024 = fa_light_texel(param_2);\n    float _1027 = _1024.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1039 = _1015 && (_1027 > 2.5);\n    fa_light_is_area = _1039;\n    bool _1041 = _1027 < 0.5;\n    vec3 l;\n    if (_1041)\n    {\n        l = normalize(_1019.xyz);\n        if (_1015)\n        {\n            int param_3 = _1011 + 6;\n            vec4 _1055 = fa_light_texel(param_3);\n            if (_1055.z > 0.5)\n            {\n                int param_4 = _1011 + 4;\n                vec4 _1065 = fa_light_texel(param_4);\n                int param_5 = _1011 + 5;\n                vec4 _1070 = fa_light_texel(param_5);\n                vec2 param_6 = _1055.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1065.xyz) * _1065.w, (-dot(world_pos, _1070.xyz)) * _1070.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1100 = _1019.xyz;\n        vec3 _1102 = _1100 - world_pos;\n        vec3 to_light = _1102;\n        float _1105 = length(_1102);\n        float reach = _1105;\n        bool front = true;\n        if (_1039)\n        {\n            int param_8 = _1011 + 7;\n            reach = max(_1105 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1011 + 4;\n            vec4 _1129 = fa_light_texel(param_9);\n            int param_10 = _1011 + 5;\n            vec4 _1134 = fa_light_texel(param_10);\n            int param_11 = _1011 + 6;\n            vec4 _1139 = fa_light_texel(param_11);\n            float _1140 = _1139.w;\n            int param_12 = _1011 + 2;\n            vec3 _1147 = normalize(fa_light_texel(param_12).xyz);\n            bool _1149 = _1140 > 1.5;\n            bool _1157;\n            if (!_1149)\n            {\n                _1157 = dot(_1147, to_light) < 0.0;\n            }\n            else\n            {\n                _1157 = _1149;\n            }\n            front = _1157;\n            vec3 r = vec3(0.0);\n            vec3 _1166 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1170 = dot(n, n) > 0.5;\n            bool _1178;\n            if (_1170)\n            {\n                _1178 = dot(_1166, _1166) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1178 = _1170;\n            }\n            if (_1178)\n            {\n                r = reflect(-normalize(_1166), normalize(n));\n            }\n            vec3 param_13 = _1100;\n            vec3 param_14 = _1147;\n            vec3 param_15 = _1129.xyz;\n            vec3 param_16 = _1134.xyz;\n            float param_17 = _1129.w;\n            float param_18 = _1134.w;\n            float param_19 = _1140;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1214 = length(to_light);\n        dist = _1214;\n        l = to_light / vec3(max(_1214, 9.9999997473787516355514526367188e-05));\n        float _1228 = reach / max(_1019.w, 0.001000000047497451305389404296875);\n        float _1234 = clamp(1.0 - (_1228 * _1228), 0.0, 1.0);\n        float _1236;\n        if (front)\n        {\n            _1236 = _1234 * _1234;\n        }\n        else\n        {\n            _1236 = 0.0;\n        }\n        atten = _1236;\n        bool _1247 = _1027 < 2.5;\n        if ((_1027 > 1.5) && _1247)\n        {\n            int param_22 = _1011 + 2;\n            vec4 _1255 = fa_light_texel(param_22);\n            float _1265 = _1255.w;\n            int param_23 = _1011 + 3;\n            vec4 _1270 = fa_light_texel(param_23);\n            float _1271 = _1270.x;\n            float cos_inner = _1271;\n            if (_1271 > 1.5)\n            {\n                cos_inner = mix(_1265, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1265, cos_inner, dot(-l, normalize(_1255.xyz)));\n        }\n        if (_1015 && (_1027 < 1.5))\n        {\n            int param_24 = _1011 + 6;\n            vec4 _1295 = fa_light_texel(param_24);\n            if (_1295.z > 0.5)\n            {\n                vec3 _1303 = -to_light;\n                int param_25 = _1011 + 4;\n                int param_26 = _1011 + 5;\n                vec3 _1317 = fa_light_texel(param_25).xyz;\n                vec3 _1321 = fa_light_texel(param_26).xyz;\n                vec3 _1330 = vec3(dot(_1303, _1317), dot(_1303, _1321), dot(_1303, cross(_1317, _1321)));\n                vec3 param_27 = _1330;\n                int _1334 = fa_cube_face(param_27);\n                int param_28 = _1334;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1361 = vec2(dot(_1330, cross(param_29, param_30)), dot(_1330, param_30)) / vec2(max(dot(_1330, param_29), 9.9999997473787516355514526367188e-05));\n                int _1365 = _1334 / 3;\n                vec2 param_31 = _1295.xy + (vec2(float(_1334 - (_1365 * 3)), float(_1365)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1361.x), 0.5 - (0.5 * _1361.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1011 + 7;\n            vec4 _1395 = fa_light_texel(param_33);\n            if (_1395.z > 0.5)\n            {\n                int param_34 = _1011 + 2;\n                int param_35 = _1011 + 4;\n                int param_36 = _1011 + 5;\n                vec2 param_37 = _1395.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1015 && _1247)\n            {\n                int param_42 = _1011 + 6;\n                vec4 _1442 = fa_light_texel(param_42);\n                int param_43 = _1011 + 7;\n                vec4 _1447 = fa_light_texel(param_43);\n                bool _1450 = _1442.z > 0.5;\n                bool _1457;\n                if (!_1450)\n                {\n                    _1457 = _1447.z > 0.5;\n                }\n                else\n                {\n                    _1457 = _1450;\n                }\n                if (_1457)\n                {\n                    int param_44 = _1011 + 2;\n                    vec4 _1464 = fa_light_texel(param_44);\n                    vec3 _1468 = normalize(_1464.xyz);\n                    int param_45 = _1011 + 4;\n                    vec4 _1473 = fa_light_texel(param_45);\n                    int param_46 = _1011 + 5;\n                    vec4 _1478 = fa_light_texel(param_46);\n                    if (_1450)\n                    {\n                        vec3 _1486 = -to_light;\n                        float _1493 = _1464.w;\n                        float _1509 = 0.5 / max(dot(_1486, _1468) * (sqrt(max(1.0 - (_1493 * _1493), 0.0)) / max(_1493, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1442.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1486, _1473.xyz) * _1509), 0.5 - (dot(_1486, _1478.xyz) * _1509));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1447.z > 0.5)\n                    {\n                        vec2 param_49 = _1447.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1468;\n                        vec3 param_52 = _1473.xyz;\n                        vec3 param_53 = _1478.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _9850 = _1024.xyz * atten;\n    if (_1015)\n    {\n        _9850 *= fa_light_tint;\n    }\n    int _1578;\n    if (_1041)\n    {\n        _1578 = 0;\n    }\n    else\n    {\n        _1578 = ((_1027 > 1.5) && (_1027 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _9850, atten, 1.0, dist, _1578);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2310;\n    if (i == 0)\n    {\n        _2310 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2326;\n        if (i == 1)\n        {\n            _2326 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2334;\n            if (i == 2)\n            {\n                _2334 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2334 = fa_shadows[24].w;\n            }\n            _2326 = _2334;\n        }\n        _2310 = _2326;\n    }\n    return _2310;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2367 = fa_shadow_depth(param, param_1);\n    float _2371;\n    if (conv.x < 0.5)\n    {\n        _2371 = _2367;\n    }\n    else\n    {\n        _2371 = (conv.y * conv.z) / (conv.z - (_2367 * (conv.z - conv.y)));\n    }\n    return _2371;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2417 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2423 = vec2(cos(_2417), sin(_2417));\n    vec2 dir = _2423;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2432;\n        if (k < 0.0)\n        {\n            _2432 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2432 = k;\n        }\n        float _2451 = clamp((_2432 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2470 = sqrt((float(i) + 0.5) * 0.0625) * _2451;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2470));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2484 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2484 < (zr - (_2470 * plane)))\n            {\n                sum += _2484;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2512 = sum / cnt;\n        float _2522;\n        if (k < 0.0)\n        {\n            _2522 = (-k) / max(_2512, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2522 = k;\n        }\n        radius = clamp(((max(zr - _2512, 0.0) * unit) * _2522) / texel_m, 1.5, 16.0);\n        dir = _2423;\n    }\n    float lit = 0.0;\n    int _2548 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2548; i_1++)\n    {\n        float _2567 = sqrt((float(i_1) + 0.5) / float(_2548)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2567));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2567 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2548);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2613 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2618 = clamp(dot(n, l), 0.0, 1.0);\n    float _2624 = sqrt(1.0 - (_2618 * _2618));\n    float _2632 = min(_2624 / max(_2618, 0.20000000298023223876953125), 4.0);\n    float _2637;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2637 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2637 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2662 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2637 * _2624)), 1.0);\n    float _2669 = _2662.x;\n    bool _2672 = _2669 < fa_shadows[ci * 1 + 16].x;\n    bool _2681;\n    if (!_2672)\n    {\n        _2681 = _2669 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2681 = _2672;\n    }\n    bool _2690;\n    if (!_2681)\n    {\n        _2690 = _2662.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2690 = _2681;\n    }\n    bool _2699;\n    if (!_2690)\n    {\n        _2699 = _2662.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2699 = _2690;\n    }\n    bool _2706;\n    if (!_2699)\n    {\n        _2706 = _2662.z > 1.0;\n    }\n    else\n    {\n        _2706 = _2699;\n    }\n    if (_2706)\n    {\n        return -1.0;\n    }\n    float _2714;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2714 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2714 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2662.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2662.z - ((_2714 * (1.0 + (0.5 * _2632))) / _2613);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2613;\n    float param_5 = _2613 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2632, 3.0)) * 0.5) / _2613;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3092 = int(fa_shadows[25].x + 0.5);\n    if (_3092 < 1)\n    {\n        return 1.0;\n    }\n    float _3107 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3092 - 1;\n    if (_3107 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3119 = _3092 > 1;\n    bool _3126;\n    if (_3119)\n    {\n        _3126 = _3107 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3126 = _3119;\n    }\n    if (_3126)\n    {\n        ci = 1;\n    }\n    bool _3130 = _3092 > 2;\n    bool _3137;\n    if (_3130)\n    {\n        _3137 = _3107 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3137 = _3130;\n    }\n    if (_3137)\n    {\n        ci = 2;\n    }\n    bool _3141 = _3092 > 3;\n    bool _3148;\n    if (_3141)\n    {\n        _3148 = _3107 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    if (_3148)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3159 = min(_3092, 4);\n    float _3200;\n    for (int c = ci; c < _3159; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3179 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3179;\n            break;\n        }\n        if (_3179 < 0.0)\n        {\n            continue;\n        }\n        s = _3179;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3200 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3200 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3219 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3200, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3107 - (fa_shadow_split_at(param_7) - _3219)) / _3219, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3251;\n        if ((ci + 1) < _3092)\n        {\n            _3251 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3251 = 1.0;\n        }\n        s = mix(s, _3251, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3359 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3365;\n    if (_3359)\n    {\n        _3365 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3365 = _3359;\n    }\n    if (_3365)\n    {\n        float _3379 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3387 = vec4(fa_world_pos, 1.0);\n        float _3393 = dot(fa_mesh_fs_params[28], _3387);\n        if (_3393 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3412 = vec2(dot(fa_mesh_fs_params[26], _3387), dot(fa_mesh_fs_params[27], _3387)) / vec2(_3393);\n            float _3417 = (_3412.x * 0.5) + 0.5;\n            float _3421;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3421 = (_3412.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3421 = 0.5 - (_3412.y * 0.5);\n            }\n            bool _3437 = _3417 >= 0.0;\n            bool _3443;\n            if (_3437)\n            {\n                _3443 = _3417 < 1.0;\n            }\n            else\n            {\n                _3443 = _3437;\n            }\n            bool _3449;\n            if (_3443)\n            {\n                _3449 = _3421 >= 0.0;\n            }\n            else\n            {\n                _3449 = _3443;\n            }\n            bool _3455;\n            if (_3449)\n            {\n                _3455 = _3421 < 1.0;\n            }\n            else\n            {\n                _3455 = _3449;\n            }\n            if (_3455)\n            {\n                vec4 _3480 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3417, _3421) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3483 = _3480.w > 0.5;\n                bool _3499;\n                if (_3483)\n                {\n                    _3499 = abs(_3379 - _3480.x) <= (((0.00200000009499490261077880859375 * _3379) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3499 = _3483;\n                }\n                if (_3499)\n                {\n                    rt_hit = true;\n                    rt_vis = _3480.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3506 = !rt_hit;\n    bool _3513;\n    if (!_3506)\n    {\n        _3513 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3513 = _3506;\n    }\n    if (_3513)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3529;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3529 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3529 = rt_vis;\n        }\n        return _3529;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3552 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3555 = _3552.w > 0.5;\n    bool _3565;\n    if (_3555)\n    {\n        _3565 = abs(d - _3552.x) <= tol;\n    }\n    else\n    {\n        _3565 = _3555;\n    }\n    if (_3565)\n    {\n        best = min(best, mod(floor(_3552.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2772 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2779;\n    if (!_2772)\n    {\n        _2779 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2779 = _2772;\n    }\n    if (_2779)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2792 = fa_light_texel(param);\n    float _2793 = _2792.x;\n    if (_2793 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2802 = int(_2793 + 0.5);\n    int param_1 = _2802;\n    vec4 _2806 = fa_light_texel(param_1);\n    int param_2 = _2802 + 1;\n    vec4 _2811 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2814 = _2806.y;\n    if (_2814 > 0.0)\n    {\n        float _2831 = 1.0 - smoothstep(0.75 * _2814, _2814, length(world - fa_shadows[27].xyz));\n        fade = _2831;\n        if (_2831 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2806.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2855 = (_2802 + 2) + (face * 6);\n    int param_4 = _2855;\n    int param_5 = _2855 + 1;\n    int param_6 = _2855 + 3;\n    vec4 _2869 = fa_light_texel(param_6);\n    int param_7 = _2855 + 4;\n    vec4 _2874 = fa_light_texel(param_7);\n    int param_8 = _2855 + 5;\n    vec4 _2879 = fa_light_texel(param_8);\n    float _2891 = _2879.x * max(dot(_2869, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2896 = clamp(dot(n, l), 0.0, 1.0);\n    float _2919 = clamp(dot(n, _2869.xyz), -1.0, 1.0);\n    float _2938 = min(sqrt(1.0 - (_2919 * _2919)) / max(abs(dot(n, world - lpos)) / max(dot(_2869, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2941 = _2811.y;\n    float _2943;\n    if (_2941 > 0.0)\n    {\n        _2943 = _2941;\n    }\n    else\n    {\n        _2943 = 1.5 * _2891;\n    }\n    vec4 _2963 = vec4(world + (n * (_2943 * sqrt(1.0 - (_2896 * _2896)))), 1.0);\n    float _2967 = dot(_2869, _2963);\n    float _2970 = _2879.y;\n    if (_2967 < _2970)\n    {\n        return 1.0;\n    }\n    vec2 _2985 = vec2(dot(fa_light_texel(param_4), _2963), dot(fa_light_texel(param_5), _2963)) / vec2(_2967);\n    float _2987 = _2985.x;\n    bool _2990 = _2987 < _2874.x;\n    bool _2999;\n    if (!_2990)\n    {\n        _2999 = _2987 > _2874.z;\n    }\n    else\n    {\n        _2999 = _2990;\n    }\n    bool _3008;\n    if (!_2999)\n    {\n        _3008 = _2985.y < _2874.y;\n    }\n    else\n    {\n        _3008 = _2999;\n    }\n    bool _3017;\n    if (!_3008)\n    {\n        _3017 = _2985.y > _2874.w;\n    }\n    else\n    {\n        _3017 = _3008;\n    }\n    if (_3017)\n    {\n        return 1.0;\n    }\n    float _3023 = _2811.x;\n    float _3025;\n    if (_3023 > 0.0)\n    {\n        _3025 = _3023;\n    }\n    else\n    {\n        _3025 = 1.5 * _2891;\n    }\n    vec2 param_9 = _2985;\n    vec4 param_10 = _2874;\n    float param_11 = _2967 - (_3025 * (1.0 + (0.5 * _2938)));\n    float param_12 = _2891;\n    float param_13 = 1.0;\n    float param_14 = _2879.z * 0.25;\n    float param_15 = (_2891 * min(_2938, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2970, _2879.z);\n    int param_17 = int(_2806.z + 0.5);\n    float param_18 = _2806.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3585 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3591;\n    if (_3585)\n    {\n        _3591 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3591 = _3585;\n    }\n    bool _3597;\n    if (_3591)\n    {\n        _3597 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3597 = _3591;\n    }\n    if (_3597)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3609 = fa_light_texel(param);\n        float _3610 = _3609.z;\n        if (_3610 > 0.5)\n        {\n            traced = true;\n            float _3623 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3629 = ((0.00200000009499490261077880859375 * _3623) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3635 = vec4(world, 1.0);\n            float _3640 = dot(fa_mesh_fs_params[28], _3635);\n            if (_3640 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3657 = vec2(dot(fa_mesh_fs_params[26], _3635), dot(fa_mesh_fs_params[27], _3635)) / vec2(_3640);\n                float _3662 = (_3657.x * 0.5) + 0.5;\n                float _3666;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3666 = (_3657.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3666 = 0.5 - (_3657.y * 0.5);\n                }\n                bool _3682 = _3662 >= 0.0;\n                bool _3688;\n                if (_3682)\n                {\n                    _3688 = _3662 < 1.0;\n                }\n                else\n                {\n                    _3688 = _3682;\n                }\n                bool _3694;\n                if (_3688)\n                {\n                    _3694 = _3666 >= 0.0;\n                }\n                else\n                {\n                    _3694 = _3688;\n                }\n                bool _3700;\n                if (_3694)\n                {\n                    _3700 = _3666 < 1.0;\n                }\n                else\n                {\n                    _3700 = _3694;\n                }\n                if (_3700)\n                {\n                    ivec2 _3707 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3718 = clamp(ivec2(vec2(_3662, _3666) * fa_mesh_fs_params[24].zw), ivec2(0), _3707 - ivec2(1));\n                    float _3722;\n                    if (_3610 < 1.5)\n                    {\n                        _3722 = 1.0;\n                    }\n                    else\n                    {\n                        _3722 = (_3610 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3737 = texelFetch(fa_screen_tex_fa_shadow_smp, _3718, 0);\n                    bool _3740 = _3737.w > 0.5;\n                    bool _3750;\n                    if (_3740)\n                    {\n                        _3750 = abs(_3623 - _3737.x) <= _3629;\n                    }\n                    else\n                    {\n                        _3750 = _3740;\n                    }\n                    if (_3750)\n                    {\n                        best = mod(floor(_3737.z / _3722), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3718 + ivec2(-1);\n                        ivec2 param_2 = _3707;\n                        float param_3 = _3623;\n                        float param_4 = _3629;\n                        float param_5 = _3722;\n                        float param_6 = best;\n                        float _3776 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3776;\n                        ivec2 param_7 = _3718 + ivec2(0, -1);\n                        ivec2 param_8 = _3707;\n                        float param_9 = _3623;\n                        float param_10 = _3629;\n                        float param_11 = _3722;\n                        float param_12 = _3776;\n                        float _3791 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3791;\n                        ivec2 param_13 = _3718 + ivec2(1, -1);\n                        ivec2 param_14 = _3707;\n                        float param_15 = _3623;\n                        float param_16 = _3629;\n                        float param_17 = _3722;\n                        float param_18 = _3791;\n                        float _3806 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3806;\n                        ivec2 param_19 = _3718 + ivec2(-1, 0);\n                        ivec2 param_20 = _3707;\n                        float param_21 = _3623;\n                        float param_22 = _3629;\n                        float param_23 = _3722;\n                        float param_24 = _3806;\n                        float _3821 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3821;\n                        ivec2 param_25 = _3718 + ivec2(1, 0);\n                        ivec2 param_26 = _3707;\n                        float param_27 = _3623;\n                        float param_28 = _3629;\n                        float param_29 = _3722;\n                        float param_30 = _3821;\n                        float _3836 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3836;\n                        ivec2 param_31 = _3718 + ivec2(-1, 1);\n                        ivec2 param_32 = _3707;\n                        float param_33 = _3623;\n                        float param_34 = _3629;\n                        float param_35 = _3722;\n                        float param_36 = _3836;\n                        float _3851 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3851;\n                        ivec2 param_37 = _3718 + ivec2(0, 1);\n                        ivec2 param_38 = _3707;\n                        float param_39 = _3623;\n                        float param_40 = _3629;\n                        float param_41 = _3722;\n                        float param_42 = _3851;\n                        float _3866 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3866;\n                        ivec2 param_43 = _3718 + ivec2(1);\n                        ivec2 param_44 = _3707;\n                        float param_45 = _3623;\n                        float param_46 = _3629;\n                        float param_47 = _3722;\n                        float param_48 = _3866;\n                        float _3881 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3881;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3884 = !traced;\n    bool _3891;\n    if (!_3884)\n    {\n        _3891 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3891 = _3884;\n    }\n    if (_3891)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5764 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5771;\n    if (!_5764)\n    {\n        _5771 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5771 = _5764;\n    }\n    if (_5771)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5784 = fa_light_texel(param);\n    float _5785 = _5784.y;\n    float len = _5785;\n    if (_5785 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5797 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5806 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5797);\n    if (_5806 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5812 = len;\n    float _5815 = min(_5812, 0.89999997615814208984375 * dist);\n    len = _5815;\n    float _5820 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5797);\n    float _5825 = _5820 + (0.5 * _5815);\n    vec3 _5831 = world + (gn * _5820);\n    float _5833 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5894;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5848 = (float(k) + _5833) * 0.083333335816860198974609375;\n        vec3 _5856 = _5831 + (l * (_5848 * len));\n        vec4 _5862 = vec4(_5856, 1.0);\n        float _5867 = dot(fa_mesh_fs_params[28], _5862);\n        if (_5867 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5885 = vec2(dot(fa_mesh_fs_params[26], _5862), dot(fa_mesh_fs_params[27], _5862)) / vec2(_5867);\n        float _5889 = _5885.x * 0.5;\n        float _5890 = _5889 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5894 = (_5885.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5894 = 0.5 - (_5885.y * 0.5);\n        }\n        bool _5910 = _5890 < 0.0;\n        bool _5917;\n        if (!_5910)\n        {\n            _5917 = _5890 >= 1.0;\n        }\n        else\n        {\n            _5917 = _5910;\n        }\n        bool _5924;\n        if (!_5917)\n        {\n            _5924 = _5894 < 0.0;\n        }\n        else\n        {\n            _5924 = _5917;\n        }\n        bool _5931;\n        if (!_5924)\n        {\n            _5931 = _5894 >= 1.0;\n        }\n        else\n        {\n            _5931 = _5924;\n        }\n        if (_5931)\n        {\n            break;\n        }\n        vec4 _5955 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5890, _5894) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5955.w < 0.5)\n        {\n            continue;\n        }\n        float _5973 = (dot(fa_mesh_fs_params[29].xyz, _5856) + fa_mesh_fs_params[29].w) - _5955.x;\n        if ((_5973 > _5820) && (_5973 < _5825))\n        {\n            occ = max(occ, (1.0 - (_5848 * _5848)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5890, 0.5 - _5889), min(_5894, 1.0 - _5894))));\n        }\n    }\n    return 1.0 - (occ * _5806);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6635 = fa_baked_keep(param);\n    if (_6635 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6661 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _9919 = _6661.color;\n    float _9920 = _6661.attenuation;\n    float _9921 = _6661.shadow;\n    bool _6664 = _6661.type == 0;\n    if (_6664 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6661.direction;\n        float _6675 = fa_shadow_factor(param_5, param_6);\n        _9921 = _6675;\n        _9919 *= _6675;\n    }\n    else\n    {\n        bool _6686 = _6661.type != 0;\n        bool _6692;\n        if (_6686)\n        {\n            _6692 = _9920 > 0.0;\n        }\n        else\n        {\n            _6692 = _6686;\n        }\n        if (_6692)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6661.direction;\n            float _6711 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9921 = _6711;\n            _9919 *= _6711;\n        }\n    }\n    bool _6721 = fa_mesh_fs_params[24].x > 0.5;\n    bool _6727;\n    if (_6721)\n    {\n        _6727 = _9920 > 0.0;\n    }\n    else\n    {\n        _6727 = _6721;\n    }\n    if (_6727)\n    {\n        float _6734;\n        if (_6664)\n        {\n            _6734 = 1000000000.0;\n        }\n        else\n        {\n            _6734 = _6661._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6661.direction;\n        float param_18 = _6734;\n        float _6752 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9921 *= _6752;\n        _9919 *= _6752;\n    }\n    float _6765 = _9920;\n    float _6766 = _6765 * _6635;\n    _9920 = _6766;\n    vec3 _6770 = _9919;\n    vec3 _6771 = _6770 * _6635;\n    _9919 = _6771;\n    return LightSample(_6661.direction, _6771, _6766, _9921, _6661._distance, _6661.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _6805 = v - (n * dot(v, n));\n    vec3 t = _6805;\n    float _6809 = dot(_6805, _6805);\n    float l2 = _6809;\n    if (_6809 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _6819;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _6819 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _6819 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _6819;\n        l2 = dot(_6819, _6819);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7206;\n    if ((j == 0) || (j == 7))\n    {\n        _7206 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7216;\n        if ((j == 3) || (j == 4))\n        {\n            _7216 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7216 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7206 = _7216;\n    }\n    float _7237;\n    if ((j == 1) || (j == 2))\n    {\n        _7237 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7246;\n        if ((j == 5) || (j == 6))\n        {\n            _7246 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7246 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7237 = _7246;\n    }\n    return (pc + (ex * _7206)) + (ey * _7237);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _6854 = dot(a, a);\n    float _6858 = dot(b, b);\n    if ((_6854 < 1.0000000195414813782625560981111e-24) || (_6858 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6872 = a * inversesqrt(_6854);\n    vec3 _6877 = b * inversesqrt(_6858);\n    float _6881 = dot(_6872, _6877);\n    float _6884 = abs(_6881);\n    float g = (((((((((((0.0416471660137176513671875 * _6884) - 0.1924748718738555908203125) * _6884) + 0.4179156124591827392578125) * _6884) - 0.616057217121124267578125) * _6884) + 0.777722418308258056640625) * _6884) - 0.999542415142059326171875) * _6884) + 1.570791721343994140625;\n    if (_6881 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_6881 * _6881), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_6872, _6877) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _6941 = a.z > 0.0;\n    bool _6945 = b.z > 0.0;\n    if (_6941 && _6945)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_6941 != _6945)\n        {\n            vec3 _6980 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _6980.z = 0.0;\n            if (_6941)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _6980;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _6980;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _6980;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _6980;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7029 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7055 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7081 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7107 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7029;\n    vec3 param_1 = _7055;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7055;\n    vec3 param_7 = _7081;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7081;\n    vec3 param_13 = _7107;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7107;\n    vec3 param_19 = _7029;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7275 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7293;\n    for (int k = 0; k < (2 * _7275); k++)\n    {\n        bool _7290 = k >= _7275;\n        if (_7290)\n        {\n            _7293 = k - _7275;\n        }\n        else\n        {\n            _7293 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7275 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7339 = 2 * _7293;\n            int param_4 = _7339 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7339 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7339 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7376 = bvec4(_7290);\n        vec4 param_16 = vec4(_7376.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7376.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7376.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7376.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7387 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7290)\n        {\n            vec2 _10175 = sum;\n            _10175.y = _10175.y + _7387;\n            sum = _10175;\n        }\n        else\n        {\n            vec2 _10178 = sum;\n            _10178.x = _10178.x + _7387;\n            sum = _10178;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7411 = fa_light_base(param);\n    int param_1 = _7411;\n    int param_2 = _7411 + 1;\n    int param_3 = _7411 + 2;\n    int param_4 = _7411 + 4;\n    vec4 _7433 = fa_light_texel(param_4);\n    int param_5 = _7411 + 5;\n    vec4 _7438 = fa_light_texel(param_5);\n    int param_6 = _7411 + 6;\n    vec4 _7443 = fa_light_texel(param_6);\n    float _7444 = _7443.w;\n    vec3 _7449 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7451 = _7444 < 1.5;\n    bool _7458;\n    if (_7451)\n    {\n        _7458 = dot(normalize(fa_light_texel(param_3).xyz), _7449) >= 0.0;\n    }\n    else\n    {\n        _7458 = _7451;\n    }\n    if (_7458)\n    {\n        return vec3(0.0);\n    }\n    bool _7467 = (_7444 > 0.5) && _7451;\n    float _7471 = _7467 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7474 = _7433.xyz;\n    float _7476 = _7433.w;\n    vec3 _7482 = _7438.xyz;\n    float _7484 = _7438.w;\n    vec3 up = _7482 * (_7484 * _7471);\n    float _7490;\n    if (_7467)\n    {\n        _7490 = (3.1415927410125732421875 * _7476) * _7476;\n    }\n    else\n    {\n        _7490 = (4.0 * _7476) * _7484;\n    }\n    if (_7444 > 1.5)\n    {\n        vec3 _7516 = cross(_7474, -_7449);\n        vec3 perp = _7516;\n        float _7520 = dot(_7516, _7516);\n        vec3 _7523;\n        if (_7520 > 1.0000000133514319600180897396058e-10)\n        {\n            _7523 = perp * inversesqrt(_7520);\n        }\n        else\n        {\n            _7523 = _7482;\n        }\n        perp = _7523;\n        up = _7523 * _7484;\n    }\n    float _7544 = max(_7490, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7554 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7554;\n    vec3 param_10 = n;\n    vec3 param_11 = _7449;\n    vec3 param_12 = _7554;\n    vec3 param_13 = n;\n    vec3 param_14 = _7474 * (_7476 * _7471);\n    vec3 param_15 = _7554;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7585 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7585;\n    vec2 param_21 = _7585 + vec2(64.0, 0.0);\n    vec4 _7595 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7444;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7607 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7607.x) + (((f0 * _7595.x) + ((vec3(f90) - f0) * _7595.y)) * _7607.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7449, _7449)) + _7544) / _7544) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5501 = 1.0 / alpha;\n    return ((2.0 + _5501) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5501)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5536 = max(dot(L.nc, l), 0.0);\n    float _5542 = max(dot(L.nc, h), 0.0);\n    float _5551 = ((_5542 * _5542) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5551) * _5551)) * (0.5 / max(mix((2.0 * _5536) * L.coat_ndv, _5536 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5536)) * _5536;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7644;\n    if (L.sheen_on)\n    {\n        _7644 = L.sheen_scale;\n    }\n    else\n    {\n        _7644 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7644);\n    vec3 _7657 = normalize(l + v);\n    int param = li;\n    vec3 _7668 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7677 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7657), 0.0);\n        float param_3 = _7677;\n        float param_4 = ndv;\n        result += ((L.sheen * _7668) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7677)) * _7677) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7657;\n        float param_8 = max(dot(v, _7657), 0.0);\n        result += (_7668 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5404 = tdh / at;\n    float _5408 = bdh / ab;\n    float _5420 = ((_5404 * _5404) + (_5408 * _5408)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5420) * _5420);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5600 = step(9.9999997473787516355514526367188e-05, ndl);\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5679 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5679) * _5679);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + (((f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0))) * ((d_ggx * vis) * 3.1415927410125732421875)) * _5600);\n    if (L.sheen_on)\n    {\n        float param_13 = L.sheen_alpha;\n        float param_14 = ndh;\n        float param_15 = ndl;\n        float param_16 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_13, param_14) * fa_v_ashikhmin(param_15, param_16)) * 3.1415927410125732421875) * _5600));\n    }\n    vec3 result = base * (L.keep * ndl);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_17 = L;\n        vec3 param_18 = l;\n        vec3 param_19 = h;\n        float param_20 = vdh;\n        result += vec3(fa_layers_coat(param_17, param_18, param_19, param_20));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4807 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4810 = _4807.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4810 * _4810, exp2((-9.27999973297119140625) * ndv)) * _4810) + _4807.y)) + _4807.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4250 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4257 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4264 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4270 = dot(bx.xyz, d);\n    float _4274 = dot(by.xyz, d);\n    float _4278 = dot(bz.xyz, d);\n    float _4284;\n    if (_4270 > 9.9999999747524270787835121154785e-07)\n    {\n        _4284 = (1.0 - _4250) / _4270;\n    }\n    else\n    {\n        float _4298;\n        if (_4270 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4298 = ((-1.0) - _4250) / _4270;\n        }\n        else\n        {\n            _4298 = 1000000015047466219876688855040.0;\n        }\n        _4284 = _4298;\n    }\n    float tx = _4284;\n    float _4315;\n    if (_4274 > 9.9999999747524270787835121154785e-07)\n    {\n        _4315 = (1.0 - _4257) / _4274;\n    }\n    else\n    {\n        float _4328;\n        if (_4274 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4328 = ((-1.0) - _4257) / _4274;\n        }\n        else\n        {\n            _4328 = 1000000015047466219876688855040.0;\n        }\n        _4315 = _4328;\n    }\n    float ty = _4315;\n    float _4344;\n    if (_4278 > 9.9999999747524270787835121154785e-07)\n    {\n        _4344 = (1.0 - _4264) / _4278;\n    }\n    else\n    {\n        float _4357;\n        if (_4278 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4357 = ((-1.0) - _4264) / _4278;\n        }\n        else\n        {\n            _4357 = 1000000015047466219876688855040.0;\n        }\n        _4344 = _4357;\n    }\n    float _4369 = tx;\n    float _4372 = (_4369 > 0.0) ? _4369 : 1000000015047466219876688855040.0;\n    tx = _4372;\n    float _4373 = ty;\n    float _4376 = (_4373 > 0.0) ? _4373 : 1000000015047466219876688855040.0;\n    ty = _4376;\n    float _4386 = min(_4372, min(_4376, (_4344 > 0.0) ? _4344 : 1000000015047466219876688855040.0));\n    if (_4386 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4402 = (fa_world_pos + (d * _4386)) - posw.xyz;\n    vec3 _4407;\n    if (dot(_4402, _4402) > 1.0000000133514319600180897396058e-10)\n    {\n        _4407 = normalize(_4402);\n    }\n    else\n    {\n        _4407 = d;\n    }\n    return _4407;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4082;\n    if (lv == 0)\n    {\n        _4082 = 0.0;\n    }\n    else\n    {\n        _4082 = res + 2.0;\n    }\n    float _4092;\n    if (lv == 0)\n    {\n        _4092 = 0.0;\n    }\n    else\n    {\n        _4092 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4082, _4092)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4138;\n    if (res > 64.5)\n    {\n        _4138 = 5.0;\n    }\n    else\n    {\n        _4138 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4153 = clamp(rough, 0.0, 1.0) * (_4138 - 1.0);\n    int _4160 = int(min(floor(_4153), _4138 - 2.0));\n    float _4165 = _4153 - float(_4160);\n    vec3 param = d;\n    vec2 _4169 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4160;\n    vec2 param_4 = _4169;\n    vec3 _4179 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4165 < 0.00200000009499490261077880859375)\n    {\n        return _4179;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4160 + 1;\n    vec2 param_8 = _4169;\n    return mix(_4179, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4165));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4425 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4429 = _4425 > 0.0005000000237487256526947021484375;\n    bool _4436;\n    if (_4429)\n    {\n        _4436 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4436 = _4429;\n    }\n    if (_4436)\n    {\n        float _4442 = rough * rough;\n        float _4473 = 0.60000002384185791015625 * _4442;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4442)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4473, 0.0500000007450580596923828125 + _4473, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4442 * 0.60000002384185791015625)) * _4425;\n    }\n    vec4 _4537;\n    vec4 _4558;\n    vec4 _4572;\n    vec4 _4586;\n    vec4 _4600;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4425;\n        bool _4527;\n        if (_4429)\n        {\n            _4527 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4527 = _4429;\n        }\n        bool run = _4527;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4537 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4537 = fa_mesh_fs_params[47];\n            }\n            origin = _4537.xy;\n            res = _4537.z;\n            wgt = _4537.w;\n            run = _4537.w > 0.0;\n            if (t == 1)\n            {\n                _4558 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4558 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4572 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4572 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4586 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4586 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4600 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4600 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4558;\n                vec4 param_2 = _4572;\n                vec4 param_3 = _4586;\n                vec4 param_4 = _4600;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _5252;\n        if (L.aniso >= 0.0)\n        {\n            _5252 = L.b;\n        }\n        else\n        {\n            _5252 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_5252, v), _5252), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5283 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5283.x) + (vec3(L.f90) * _5283.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5353 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5353.x) + _5353.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6077 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6081 = fa_xm_origin(param_1);\n    vec2 _6087 = (uv * _6077) - vec2(0.5);\n    vec2 _6090 = fract(_6087);\n    vec2 _6093 = floor(_6087);\n    vec2 param_2 = _6077;\n    vec2 param_3 = _6081;\n    vec2 param_4 = _6093;\n    vec2 param_5 = _6077;\n    vec2 param_6 = _6081;\n    vec2 param_7 = _6093 + vec2(1.0, 0.0);\n    vec2 param_8 = _6077;\n    vec2 param_9 = _6081;\n    vec2 param_10 = _6093 + vec2(0.0, 1.0);\n    vec2 param_11 = _6077;\n    vec2 param_12 = _6081;\n    vec2 param_13 = _6093 + vec2(1.0);\n    vec3 _6135 = vec3(_6090.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6135), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6135), vec3(_6090.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6154 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6158 = clamp(lod, 0.0, _6154);\n    int _6162 = int(floor(_6158));\n    int param = _6162;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6172 = float(_6162);\n    float _6173 = _6158 - _6172;\n    bool _6175 = _6173 > 0.001000000047497451305389404296875;\n    bool _6182;\n    if (_6175)\n    {\n        _6182 = _6172 < _6154;\n    }\n    else\n    {\n        _6182 = _6175;\n    }\n    if (_6182)\n    {\n        int param_2 = _6162 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6173));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6208 = fa_env_brdf(param, param_1);\n    vec3 _6232 = ((vec3(1.0) - clamp((f0 * _6208.x) + (vec3(f90) * _6208.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6232;\n    float _6238 = max(s.thickness, 0.0);\n    bool _6243 = _6238 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6243)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6238);\n    }\n    bool _6268 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6274;\n    if (_6268)\n    {\n        _6274 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6274 = _6268;\n    }\n    bool _6281;\n    if (!_6274)\n    {\n        _6281 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6281 = _6274;\n    }\n    if (_6281)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6296 = vec4(fa_world_pos, 1.0);\n    float _6301 = dot(fa_mesh_fs_params[28], _6296);\n    vec2 uv0 = vec2(0.5);\n    if (_6301 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6319 = vec2(dot(fa_mesh_fs_params[26], _6296), dot(fa_mesh_fs_params[27], _6296)) / vec2(_6301);\n        float _6327;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6327 = (_6319.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6327 = 0.5 - (_6319.y * 0.5);\n        }\n        uv0 = vec2((_6319.x * 0.5) + 0.5, _6327);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6348 = fa_xm_size(param_2);\n        vec2 _6356 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6348);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6356), 0).w > 0.5)\n        {\n            int _6376 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6399 = abs(dx) > _6376;\n                    bool _6407;\n                    if (!_6399)\n                    {\n                        _6407 = abs(dy) > _6376;\n                    }\n                    else\n                    {\n                        _6407 = _6399;\n                    }\n                    if (_6407)\n                    {\n                        continue;\n                    }\n                    vec4 _6428 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6356 + vec2(float(dx), float(dy)), vec2(0.0), _6348 - vec2(1.0))), 0);\n                    if (_6428.w > 0.5)\n                    {\n                        acc += _6428.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6232 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6243)\n    {\n        vec4 _6476 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6238), 1.0);\n        float _6481 = dot(fa_mesh_fs_params[28], _6476);\n        uv = vec2(0.5);\n        if (_6481 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6498 = vec2(dot(fa_mesh_fs_params[26], _6476), dot(fa_mesh_fs_params[27], _6476)) / vec2(_6481);\n            float _6506;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6506 = (_6498.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6506 = 0.5 - (_6498.y * 0.5);\n            }\n            uv = vec2((_6498.x * 0.5) + 0.5, _6506);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3279 = int(fa_shadows[25].x + 0.5);\n    float _3289 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _3294 = _3279 > 0;\n    bool _3303;\n    if (_3294)\n    {\n        int param = _3279 - 1;\n        _3303 = _3289 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3303 = _3294;\n    }\n    if (_3303)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3309 = _3279 > 1;\n        bool _3316;\n        if (_3309)\n        {\n            _3316 = _3289 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3316 = _3309;\n        }\n        if (_3316)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3322 = _3279 > 2;\n        bool _3329;\n        if (_3322)\n        {\n            _3329 = _3289 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3329 = _3322;\n        }\n        if (_3329)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3335 = _3279 > 3;\n        bool _3342;\n        if (_3335)\n        {\n            _3342 = _3289 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3342 = _3335;\n        }\n        if (_3342)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _9578 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9578 = -_9578;\n    }\n    vec3 _8895 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _9578, fa_world_tangent, fa_uv, fa_vertex_color, _8895, gl_FrontFacing);\n    Surface _8903 = fa_standard_surface(param_1);\n    vec3 _9609 = _8903.albedo;\n    float _9610 = _8903.alpha;\n    vec3 _9611 = _8903.normal;\n    float _9612 = _8903.metallic;\n    float _9613 = _8903.roughness;\n    float _9614 = _8903.occlusion;\n    vec3 _9615 = _8903.emission;\n    float _9616 = _8903.clearcoat;\n    float _9617 = _8903.clearcoat_roughness;\n    vec3 _9618 = _8903.sheen_color;\n    float _9619 = _8903.sheen_roughness;\n    float _9620 = _8903.anisotropy;\n    float _9621 = _8903.anisotropy_rotation;\n    float _9622 = _8903.specular;\n    float _9623 = _8903.ior;\n    vec3 _9624 = _8903.specular_color;\n    float _9625 = _8903.transmission;\n    float _9626 = _8903.thickness;\n    vec3 _9627 = _8903.attenuation_color;\n    float _9628 = _8903.attenuation_distance;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9578, fa_world_tangent, fa_uv, fa_vertex_color, _8895, gl_FrontFacing);\n    Surface param_3 = _8903;\n    surface(param_2, param_3);\n    _9609 = param_3.albedo;\n    _9610 = param_3.alpha;\n    _9611 = param_3.normal;\n    _9612 = param_3.metallic;\n    _9613 = param_3.roughness;\n    _9614 = param_3.occlusion;\n    _9615 = param_3.emission;\n    _9616 = param_3.clearcoat;\n    _9617 = param_3.clearcoat_roughness;\n    _9618 = param_3.sheen_color;\n    _9619 = param_3.sheen_roughness;\n    _9620 = param_3.anisotropy;\n    _9621 = param_3.anisotropy_rotation;\n    _9622 = param_3.specular;\n    _9623 = param_3.ior;\n    _9624 = param_3.specular_color;\n    _9625 = param_3.transmission;\n    _9626 = param_3.thickness;\n    _9627 = param_3.attenuation_color;\n    _9628 = param_3.attenuation_distance;\n    vec3 param_4 = fa_world_pos;\n    vec3 param_5 = _9578;\n    vec3 param_6 = param_3.albedo;\n    vec3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _9609 = param_6;\n    _9611 = param_7;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9609;\n    }\n    else\n    {\n        vec3 _8943 = normalize(_9611);\n        float _8950 = clamp(_9612, 0.0, 1.0);\n        float _8954 = clamp(_9613, 0.0500000007450580596923828125, 1.0);\n        float _8958 = _8954 * _8954;\n        float _8962 = _8958 * _8958;\n        float _8967 = max(dot(_8943, _8895), 9.9999997473787516355514526367188e-05);\n        float _8973 = 1.0 - _8950;\n        float _8974 = clamp(_9625, 0.0, 1.0) * _8973;\n        vec3 _8983 = (_9609 * _8973) * (1.0 - _8974);\n        vec3 _8990 = mix(vec3(0.039999999105930328369140625), _9609, vec3(_8950));\n        vec3 f0 = _8990;\n        SurfaceInput param_8 = SurfaceInput(fa_world_pos, _9578, fa_world_tangent, fa_uv, fa_vertex_color, _8895, gl_FrontFacing);\n        Surface param_9 = Surface(_9609, _9610, _9611, _9612, _9613, _9614, _9615, _9616, _9617, _9618, _9619, _9620, _9621, _9622, _9623, _9624, _9625, _9626, _9627, _9628);\n        vec3 param_10 = _8943;\n        vec3 param_11 = _8895;\n        float param_12 = _8950;\n        float param_13 = _8954;\n        vec3 param_14 = _8990;\n        FaLayers _9006 = fa_layers_setup(param_8, param_9, param_10, param_11, param_12, param_13, param_14);\n        f0 = param_14;\n        vec3 param_15 = _8943;\n        vec3 lit = (fa_indirect_diffuse(param_15) * _8983) * _9614;\n        if (_9006.on)\n        {\n            lit *= _9006.base_scale;\n        }\n        int _9028 = fa_cl_ndir + fa_cl_local;\n        float _9093;\n        for (int ln = 0; ln < _9028; ln++)\n        {\n            int param_16 = ln;\n            int _9041 = fa_cl_light(param_16);\n            int param_17 = _9041;\n            if (fa_baked_keep(param_17) <= 0.0)\n            {\n                continue;\n            }\n            int param_18 = _9041;\n            vec3 param_19 = fa_world_pos;\n            vec3 param_20 = _9578;\n            LightSample _9057 = fa_light_shadowed(param_18, param_19, param_20);\n            float _9065 = max(dot(_8943, _9057.direction), 0.0);\n            float _9071 = _9057.attenuation * _9057.shadow;\n            vec3 _9076 = normalize(_9057.direction + _8895);\n            float _9081 = max(dot(_8943, _9076), 0.0);\n            float _9086 = max(dot(_8895, _9076), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9006.on)\n                {\n                    _9093 = _9006.f90;\n                }\n                else\n                {\n                    _9093 = 1.0;\n                }\n                int param_21 = _9041;\n                vec3 param_22 = fa_world_pos;\n                vec3 param_23 = _8943;\n                vec3 param_24 = _8895;\n                vec3 param_25 = _8983;\n                vec3 param_26 = f0;\n                float param_27 = _9093;\n                float param_28 = _8954;\n                float param_29 = _8967;\n                float param_30 = _9071;\n                vec3 area = fa_area_shade(param_21, param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n                if (_9006.on)\n                {\n                    FaLayers param_31 = _9006;\n                    vec3 param_32 = area;\n                    int param_33 = _9041;\n                    vec3 param_34 = _8943;\n                    vec3 param_35 = _8895;\n                    vec3 param_36 = _9057.direction;\n                    float param_37 = _8967;\n                    float param_38 = _9071;\n                    area = fa_area_layers(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9006.on)\n                {\n                    FaLayers param_39 = _9006;\n                    vec3 param_40 = _8983;\n                    vec3 param_41 = f0;\n                    vec3 param_42 = _8943;\n                    vec3 param_43 = _8895;\n                    vec3 param_44 = _9057.direction;\n                    vec3 param_45 = _9076;\n                    float param_46 = _9065;\n                    float param_47 = _8967;\n                    float param_48 = _9081;\n                    float param_49 = _9086;\n                    float param_50 = _8958;\n                    float param_51 = _8962;\n                    int param_52 = _9041;\n                    lit += (fa_layers_light(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51) * ((fa_light_rgb(param_52) * fa_light_tint) * _9071));\n                }\n                else\n                {\n                    float _9195 = ((_9081 * _9081) * (_8962 - 1.0)) + 1.0;\n                    int param_53 = _9041;\n                    lit += (((_8983 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9086, 5.0))) * (((_8962 / ((3.1415927410125732421875 * _9195) * _9195)) * (0.5 / max(mix((2.0 * _9065) * _8967, _9065 + _8967, _8958), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9065))) * (fa_light_rgb(param_53) * fa_light_tint)) * (_9065 * _9071));\n                }\n            }\n        }\n        FaLayers param_54 = _9006;\n        vec3 param_55 = _8943;\n        vec3 param_56 = _8895;\n        vec3 param_57 = f0;\n        float param_58 = _8954;\n        float param_59 = _9614;\n        lit += fa_layers_ibl(param_54, param_55, param_56, param_57, param_58, param_59);\n        if (_8974 > 0.0)\n        {\n            float _9274;\n            if (_9006.on)\n            {\n                _9274 = _9006.f90;\n            }\n            else\n            {\n                _9274 = 1.0;\n            }\n            float _9282;\n            if (_9006.on)\n            {\n                _9282 = _9006.base_scale;\n            }\n            else\n            {\n                _9282 = 1.0;\n            }\n            Surface param_60 = Surface(_9609, _9610, _9611, _9612, _9613, _9614, _9615, _9616, _9617, _9618, _9619, _9620, _9621, _9622, _9623, _9624, _9625, _9626, _9627, _9628);\n            vec3 param_61 = _8943;\n            vec3 param_62 = _8895;\n            float param_63 = _8954;\n            vec3 param_64 = f0;\n            float param_65 = _9274;\n            float param_66 = _9282;\n            float param_67 = _8974;\n            float param_68 = fa_tr_blend;\n            vec3 _9306 = fa_transmitted(param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68);\n            fa_tr_blend = param_68;\n            lit += _9306;\n        }\n        result = lit;\n    }\n    vec3 _9313 = result;\n    vec3 _9314 = _9313 + _9615;\n    result = _9314;\n    vec3 param_69 = _9314;\n    vec3 param_70 = fa_world_pos;\n    result = fa_shadow_debug(param_69, param_70);\n    bool _9323 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9330;\n    if (!_9323)\n    {\n        _9330 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9330 = _9323;\n    }\n    if (_9330)\n    {\n        vec3 _9339 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9345 = dot(_9339, fa_mesh_fs_params[9].xyz);\n        bool _9349 = fa_mesh_fs_params[9].w > 0.5;\n        float _9350;\n        if (_9349)\n        {\n            _9350 = _9345;\n        }\n        else\n        {\n            _9350 = length(_9339);\n        }\n        float _9362 = _9350 - fa_mesh_fs_params[8].x;\n        if (_9362 > 0.0)\n        {\n            float _9371 = fa_mesh_fs_params[7].w * _9362;\n            float tau = _9371 * _9371;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9387;\n                if (_9349)\n                {\n                    _9387 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9345);\n                }\n                else\n                {\n                    _9387 = fa_mesh_fs_params[0].y;\n                }\n                float _9408 = mix(_9387, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9350, 0.0, 1.0));\n                float _9412 = fa_world_pos.y - _9408;\n                float _9417 = _9408 - fa_mesh_fs_params[8].z;\n                float _9422 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9425 = _9417 <= 0.0;\n                bool _9426 = !_9425;\n                bool _9432;\n                if (_9426)\n                {\n                    _9432 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9432 = _9425;\n                }\n                float _9433;\n                if (_9432)\n                {\n                    _9433 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9433 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9417, 80.0));\n                }\n                bool _9460;\n                if (_9426)\n                {\n                    _9460 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9460 = _9425;\n                }\n                float _9461;\n                if (_9460)\n                {\n                    _9461 = fa_mesh_fs_params[8].y * _9417;\n                }\n                else\n                {\n                    _9461 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9417, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9486 = _9422 <= 0.0;\n                bool _9493;\n                if (!_9486)\n                {\n                    _9493 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9493 = _9486;\n                }\n                float _9494;\n                if (_9493)\n                {\n                    _9494 = fa_mesh_fs_params[8].y * _9422;\n                }\n                else\n                {\n                    _9494 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9422, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9521;\n                if (abs(_9412) < 0.001000000047497451305389404296875)\n                {\n                    _9521 = _9433;\n                }\n                else\n                {\n                    _9521 = (_9494 - _9461) / _9412;\n                }\n                tau += (_9362 * max(_9521, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9557 = 1.0 - fa_tr_blend;\n        result /= vec3(_9557);\n        _9610 *= _9557;\n    }\n    fa_frag_color = vec4(result, _9610);\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_153",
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
            "inst_name": "_658",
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
            "inst_name": "_2320",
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
            "inst_name": "_7745",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_skin[192];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _196 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_196 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_196 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_196 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _99 = cross(model[1].xyz, model[2].xyz);\n    float _105 = (dot(model[0].xyz, _99) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_99 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _105, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _105), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_uv = param_6.uv;\n    fa_vertex_color = param_6.color;\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4918[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1596 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1603;\n    if (!_1596)\n    {\n        _1603 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1603 = _1596;\n    }\n    bool _1611;\n    if (!_1603)\n    {\n        _1611 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1611 = _1603;\n    }\n    bool _1618;\n    if (!_1611)\n    {\n        _1618 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1618 = _1611;\n    }\n    bool _1625;\n    if (!_1618)\n    {\n        _1625 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1625 = _1618;\n    }\n    if (_1625)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1635 = vec4(world_pos, 1.0);\n    float _1641 = dot(fa_mesh_fs_params[16], _1635);\n    if (!(_1641 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1663 = vec2(dot(fa_mesh_fs_params[14], _1635), dot(fa_mesh_fs_params[15], _1635)) / vec2(_1641);\n    int _1667 = int(fa_mesh_fs_params[18].x);\n    int _1671 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1671) + clamp(int(floor(((_1663.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1671 - 1)) * _1667)) + clamp(int(floor(((_1663.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1667 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1747 = fa_cluster_texel(param);\n    return ivec2(int(_1747.x), int(_1747.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6580 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6583 = fwidth(_6580);\n    bool _6586 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6593;\n    if (!_6586)\n    {\n        _6593 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6593 = _6586;\n    }\n    if (_6593)\n    {\n        fa_rt_slope = min(1.5 * _6583, 0.100000001490116119384765625 * _6580);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6609 = fa_cluster_lookup(param);\n    fa_cl_slot = _6609.x;\n    fa_cl_local = _6609.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7797 = fa_linear_to_srgb(param);\n        c = _7797;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7805 = fa_srgb_to_linear(param_1);\n            c = _7805;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _541;\n    if (i.front_facing)\n    {\n        _541 = i.world_normal;\n    }\n    else\n    {\n        _541 = -i.world_normal;\n    }\n    vec3 _565 = normalize(i.world_tangent.xyz - (_541 * dot(_541, i.world_tangent.xyz)));\n    vec3 _592 = normalize(((_565 * m.x) + ((cross(_541, _565) * i.world_tangent.w) * m.y)) + (_541 * m.z));\n    vec3 _595;\n    if (i.front_facing)\n    {\n        _595 = _592;\n    }\n    else\n    {\n        _595 = -_592;\n    }\n    return _595;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7837 = fa_tex_fix(param_2, param_3);\n    vec4 _10192 = base_t;\n    _10192.x = _7837.x;\n    _10192.y = _7837.y;\n    _10192.z = _7837.z;\n    base_t = _10192;\n    vec4 _7851 = (_10192 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _9939 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7885 = fa_tex_fix(param_6, param_7);\n        vec3 _7888 = (_7885 * 2.0) - vec3(1.0);\n        vec2 _7893 = _7888.xy * fa_mesh_fs_params[6].x;\n        vec3 _10200 = _7888;\n        _10200.x = _7893.x;\n        _10200.y = _7893.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _10200;\n        _9939 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _7923 = fa_tex_fix(param_12, param_13);\n    vec4 _10203 = mrt;\n    _10203.x = _7923.x;\n    _10203.y = _7923.y;\n    _10203.z = _7923.z;\n    mrt = _10203;\n    vec4 _7953 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _7953.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _7964 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _7996 = fa_tex_fix(param_20, param_21);\n    float _9944 = fa_mesh_fs_params[20].x;\n    float _9945 = fa_mesh_fs_params[20].y;\n    float _9948 = fa_mesh_fs_params[20].z;\n    float _9947 = fa_mesh_fs_params[21].w;\n    float _9950 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _9944 *= _7964.y;\n            _9945 *= _7964.z;\n            _9947 *= _7953.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _9948 *= mrt.x;\n            _9950 *= mrt.w;\n        }\n    }\n    return Surface(_7851.xyz, _7851.w, _9939, clamp(fa_mesh_fs_params[5].x * _7923.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7923.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7964.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7996), _9944, _9945, fa_mesh_fs_params[21].xyz, _9947, _9948, fa_mesh_fs_params[20].w, _9950, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1827 = rect.zw - rect.xy;\n    vec2 _1831 = _1827 * atlas;\n    vec2 _1835 = ddx * _1831;\n    vec2 _1839 = ddy * _1831;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1827), clamp(0.5 * log2(max(max(dot(_1835, _1835), dot(_1839, _1839)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1872 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1879;\n    if (!_1872)\n    {\n        _1879 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1879 = _1872;\n    }\n    if (_1879)\n    {\n        return;\n    }\n    vec3 _1885 = dFdx(world_pos);\n    vec3 _1888 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1892 = fa_cluster_texel(param);\n    int _1896 = int(_1892.w);\n    if (_1896 < 1)\n    {\n        return;\n    }\n    int _1906 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1906;\n    vec4 _1910 = fa_light_texel(param_1);\n    vec2 _1913 = _1910.yz;\n    int _1917 = int(_1910.w);\n    int param_2 = _1906 + 1;\n    vec4 _1922 = fa_light_texel(param_2);\n    float _1923 = _1922.x;\n    int _1929 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1933 = int(_1892.z);\n    vec3 _2198;\n    for (int k = 0; k < _1896; k++)\n    {\n        int _1946 = _1933 + k;\n        int param_3 = _1917 + (_1946 >> 2);\n        int _1963 = (_1906 + 2) + (int(fa_light_texel(param_3)[_1946 & 3]) * 7);\n        int param_4 = _1963 + 6;\n        vec4 _1968 = fa_light_texel(param_4);\n        if (((int(_1968.w + 0.5) >> _1929) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1963;\n        vec4 _1983 = fa_light_texel(param_5);\n        int param_6 = _1963 + 1;\n        vec4 _1988 = fa_light_texel(param_6);\n        int param_7 = _1963 + 2;\n        vec4 _1993 = fa_light_texel(param_7);\n        vec3 _1996 = _1983.xyz;\n        float _2001 = dot(_1996, world_pos) + _1983.w;\n        vec3 _2003 = _1988.xyz;\n        float _2008 = dot(_2003, world_pos) + _1988.w;\n        vec3 _2010 = _1993.xyz;\n        float _2015 = dot(_2010, world_pos) + _1993.w;\n        bool _2020 = abs(_2001) > 0.5;\n        bool _2028;\n        if (!_2020)\n        {\n            _2028 = abs(_2008) > 0.5;\n        }\n        else\n        {\n            _2028 = _2020;\n        }\n        bool _2036;\n        if (!_2028)\n        {\n            _2036 = abs(_2015) > 0.5;\n        }\n        else\n        {\n            _2036 = _2028;\n        }\n        if (_2036)\n        {\n            continue;\n        }\n        float _2051 = clamp(dot(geo_normal, normalize(_2010)) * _1968.z, 0.0, 1.0);\n        if (_2051 <= 0.0)\n        {\n            continue;\n        }\n        float _2071 = (clamp((0.5 - abs(_2015)) * 10.0, 0.0, 1.0) * _2051) * _1968.x;\n        vec2 _2079 = vec2(_2001 + 0.5, 0.5 - _2008);\n        vec2 _2089 = vec2(dot(_1996, _1885), dot(_2003, _1885));\n        vec2 _2099 = vec2(dot(_1996, _1888), dot(_2003, _1888));\n        int param_8 = _1963 + 5;\n        vec4 _2104 = fa_light_texel(param_8);\n        int param_9 = _1963 + 3;\n        vec4 _2109 = fa_light_texel(param_9);\n        int param_10 = _1963 + 4;\n        vec4 _2114 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2104.xyz;\n        bool _2124 = _2109.z > _2109.x;\n        if (_2124)\n        {\n            vec4 param_11 = _2109;\n            vec2 param_12 = _2079;\n            vec2 param_13 = _1913;\n            vec2 param_14 = _2089;\n            vec2 param_15 = _2099;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1923 > 0.5) && (_1923 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2150 = fa_dc_to_linear(param_16);\n                vec4 _10027 = tx;\n                _10027.x = _2150.x;\n                _10027.y = _2150.y;\n                _10027.z = _2150.z;\n                tx = _10027;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2071 * tex_a) * _2104.w, 0.0, 1.0)));\n        if (_2114.z > _2114.x)\n        {\n            vec4 param_17 = _2114;\n            vec2 param_18 = _2079;\n            vec2 param_19 = _1913;\n            vec2 param_20 = _2089;\n            vec2 param_21 = _2099;\n            vec4 _2194 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1923 > 1.5)\n            {\n                vec3 param_22 = _2194.xyz;\n                vec3 _2204 = fa_dc_to_srgb(param_22);\n                _2198 = _2204;\n            }\n            else\n            {\n                _2198 = _2194.xyz;\n            }\n            vec3 _2213 = (_2198 * 2.0) - vec3(1.0);\n            vec2 _2218 = _2213.xy * _1968.y;\n            vec3 _2240 = (normalize(_1996) * _2218.x) + (normalize(_2003) * _2218.y);\n            vec3 _2243 = normalize(normal);\n            normal = normalize(mix(_2243, normalize((_2243 * max(_2213.z, 0.0500000007450580596923828125)) + (_2240 - (_2243 * dot(_2243, _2240)))), vec3(clamp(_2071 * (_2124 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4843 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4851 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4854 = int(_4843);\n    int _4857 = int(_4851);\n    float _4867 = _4851 - float(_4857);\n    int _4922 = (_4854 * 9) + _4857;\n    int _4942 = ((_4854 + 1) * 9) + _4857;\n    return mix(mix(_4918[_4922], _4918[_4922 + 1], _4867), mix(_4918[_4942], _4918[_4942 + 1], _4867), _4843 - float(_4854));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _9862 = false;\n    float _9863 = 1.0;\n    float _9864 = 1.0;\n    float _9865 = 1.0;\n    float _9866 = 0.0;\n    float _9867 = 0.0;\n    float _9868 = 0.0;\n    float _9869 = 0.0;\n    float _9871 = 1.0;\n    bool _9872 = false;\n    vec3 _9873 = vec3(0.0);\n    float _9874 = 1.0;\n    float _9875 = 1.0;\n    float _9876 = 1.0;\n    float _9877 = 0.0;\n    float _9878 = 0.0;\n    vec3 _9879 = vec3(1.0, 0.0, 0.0);\n    vec3 _9880 = vec3(0.0, 0.0, 1.0);\n    float _9881 = 1.0;\n    float _9882 = 1.0;\n    float _4992 = clamp(s.specular, 0.0, 1.0);\n    float _4996 = clamp(s.ior, 1.0, 3.0);\n    bool _5001 = (_4992 != 1.0) || (_4996 != 1.5);\n    bool _5010;\n    if (!_5001)\n    {\n        _5010 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5010 = _5001;\n    }\n    if (_5010)\n    {\n        float _5018 = (_4996 - 1.0) / (_4996 + 1.0);\n        f0 = mix(min(vec3(_5018 * _5018) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4992, s.albedo, vec3(metallic));\n        _9863 = mix(_4992, 1.0, metallic);\n        _9862 = true;\n    }\n    float _5045 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5045 > 0.0)\n    {\n        float _5053 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _9866 = _5045;\n        _9867 = _5053;\n        float _5060 = _5053 * _5053;\n        _9868 = _5060;\n        _9869 = _5060 * _5060;\n        float _5072 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _9871 = _5072;\n        _9864 = 1.0 - (_5045 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5072, 0.0, 1.0), 5.0))));\n        _9862 = true;\n    }\n    vec3 _5091 = max(s.sheen_color, vec3(0.0));\n    float _5100 = max(_5091.x, max(_5091.y, _5091.z));\n    if (_5100 > 0.0)\n    {\n        float _5108 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _9872 = true;\n        _9873 = _5091;\n        _9874 = _5108;\n        _9875 = _5108 * _5108;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5108;\n        float _5125 = fa_sheen_albedo(param, param_1);\n        _9877 = _5125;\n        _9876 = 1.0 - min(_5100 * _5125, 1.0);\n        _9862 = true;\n    }\n    _9865 = _9864 * _9876;\n    float _5144 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5144 != 0.0)\n    {\n        vec3 _5159 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5159;\n        if (dot(_5159, _5159) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5171 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5171.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5171.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5171.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5175 = t;\n        vec3 _5176 = normalize(_5175);\n        t = _5176;\n        vec3 _5201 = normalize((_5176 * cos(s.anisotropy_rotation)) + ((cross(n, _5176) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _9879 = _5201;\n        _9880 = cross(n, _5201);\n        float _5211 = roughness * roughness;\n        float _5217 = mix(_5211, 1.0, _5144 * _5144);\n        bool _5219 = _5144 > 0.0;\n        _9881 = _5219 ? _5217 : _5211;\n        _9882 = _5219 ? _5211 : _5217;\n        _9878 = _5144;\n        _9862 = true;\n    }\n    return FaLayers(_9862, _9863, _9864, _9865, _9866, _9867, _9868, _9869, i.world_normal, _9871, _9872, _9873, _9874, _9875, _9876, _9877, _9878, _9879, _9880, _9881, _9882);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4010 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4010;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4656 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4661 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4656 > 0.0005000000237487256526947021484375)\n    {\n        if (_4661)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4656;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4656;\n        }\n    }\n    bool _4712 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4712)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4743 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4743)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4661 || _4712) || _4743)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4030 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4033 = _4030.x;\n    float _4035 = _4030.z;\n    vec2 e = vec2(_4033, _4035);\n    if (_4030.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4035)) * ((_4033 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4033)) * ((_4035 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8106 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8111 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8116 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8121 = fa_light_texel(param_3);\n    bool _8124 = _8121.z < 0.5;\n    bool _8132;\n    if (!_8124)\n    {\n        _8132 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8132 = _8124;\n    }\n    if (_8132)\n    {\n        return vec3(0.0);\n    }\n    float _8139 = max(_8106.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8142 = _8111.xyz;\n    vec3 _8146 = _8106.xyz;\n    vec3 _8150 = (fa_world_pos - _8146) / vec3(_8139);\n    vec3 _8159 = min(_8150 + vec3(0.5), (_8142 - vec3(0.5)) - _8150);\n    float _8168 = min(_8159.x, min(_8159.y, _8159.z));\n    if (!(_8168 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8183 = _8142 - vec3(1.0);\n    vec3 _8184 = clamp(_8150, vec3(0.0), _8183);\n    vec3 _8192 = min(floor(_8184), max(_8142 - vec3(2.0), vec3(0.0)));\n    vec3 _8196 = _8184 - _8192;\n    vec3 _8207 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8139));\n    int _8212 = int(_8116.y + 0.5);\n    float _8217 = 0.3257350027561187744140625 * n.y;\n    float _8221 = 0.3257350027561187744140625 * n.z;\n    float _8225 = 0.3257350027561187744140625 * n.x;\n    float _8232 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8239 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8248 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8255 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8268 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8275 = 8 + int(_8121.w);\n    float _8302;\n    float _8315;\n    float _8329;\n    for (int k = 0; k < _8275; k++)\n    {\n        float _8288 = float(k & 1);\n        float _8292 = float((k >> 1) & 1);\n        float _8296 = float((k >> 2) & 1);\n        if (_8288 > 0.5)\n        {\n            _8302 = _8196.x;\n        }\n        else\n        {\n            _8302 = 1.0 - _8196.x;\n        }\n        if (_8292 > 0.5)\n        {\n            _8315 = _8196.y;\n        }\n        else\n        {\n            _8315 = 1.0 - _8196.y;\n        }\n        if (_8296 > 0.5)\n        {\n            _8329 = _8196.z;\n        }\n        else\n        {\n            _8329 = 1.0 - _8196.z;\n        }\n        float _8339 = (_8302 * _8315) * _8329;\n        if (!(_8339 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8352 = min(_8192 + vec3(_8288, _8292, _8296), _8183);\n        int _8372 = int(((_8116.x + _8352.x) + (_8111.x * (_8352.y + (_8111.y * _8352.z)))) + 0.5);\n        vec2 _8387 = vec2(float(_8372 % _8212) * 10.0, 1024.0 + (float(_8372 / _8212) * 11.0));\n        vec2 param_4 = _8387 + vec2(9.5, 10.5);\n        vec4 _8395 = fa_gi_fetch(param_4);\n        bool _8398 = _8395.y < 0.5;\n        bool _8407;\n        if (!_8398)\n        {\n            _8407 = _8395.x > _8121.y;\n        }\n        else\n        {\n            _8407 = _8398;\n        }\n        if (_8407)\n        {\n            continue;\n        }\n        vec3 _8419 = _8207 - (_8146 + (_8352 * _8139));\n        float _8422 = length(_8419);\n        vec3 _8428 = _8419 / vec3(max(_8422, 9.9999997473787516355514526367188e-05));\n        float _8438 = max(9.9999997473787516355514526367188e-05, (dot(-_8428, n) + 1.0) * 0.5);\n        float w = _8339 * (_8438 * _8438);\n        vec3 param_5 = _8428;\n        vec2 param_6 = (_8387 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8457 = fa_gi_fetch(param_6);\n        float _8464 = _8422 / max(_8116.z, 9.9999997473787516355514526367188e-05);\n        float _8467 = _8457.x;\n        if (_8464 > _8467)\n        {\n            float _8480 = max(_8457.y - (_8467 * _8467), 0.0);\n            float _8485 = _8464 - _8467;\n            float _8494 = _8480 / max(_8480 + (_8485 * _8485), 9.9999999600419720025001879548654e-13);\n            w *= ((_8494 * _8494) * _8494);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8387 + vec2(0.5, 10.5);\n        vec2 param_8 = _8387 + vec2(1.5, 10.5);\n        vec2 param_9 = _8387 + vec2(2.5, 10.5);\n        vec2 param_10 = _8387 + vec2(3.5, 10.5);\n        vec2 param_11 = _8387 + vec2(4.5, 10.5);\n        vec2 param_12 = _8387 + vec2(5.5, 10.5);\n        vec2 param_13 = _8387 + vec2(6.5, 10.5);\n        vec2 param_14 = _8387 + vec2(7.5, 10.5);\n        vec2 param_15 = _8387 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8217)) + (fa_gi_fetch(param_9).xyz * _8221)) + (fa_gi_fetch(param_10).xyz * _8225)) + (fa_gi_fetch(param_11).xyz * _8232)) + (fa_gi_fetch(param_12).xyz * _8239)) + (fa_gi_fetch(param_13).xyz * _8248)) + (fa_gi_fetch(param_14).xyz * _8255)) + (fa_gi_fetch(param_15).xyz * _8268)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8168 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8619;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8619 = _8121.x;\n    }\n    else\n    {\n        _8619 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8116.w * _8619);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _8643 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _8648 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8653 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8653) && (k < 8); k++)\n    {\n        int param = _8648 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8643;\n        vec3 _8678 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8683 = param_3 * left;\n        acc += (_8678 * _8683);\n        left -= _8683;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _8712 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8712;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _8754 = vec4(fa_world_pos, 1.0);\n        vec2 _8773 = vec2(dot(fa_mesh_fs_params[26], _8754), dot(fa_mesh_fs_params[27], _8754)) / vec2(max(dot(fa_mesh_fs_params[28], _8754), 9.9999997473787516355514526367188e-05));\n        float _8782;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8782 = (_8773.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8782 = 0.5 - (_8773.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_8773.x * 0.5) + 0.5, _8782) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6550;\n    if (fa_lm.z > 0.5)\n    {\n        _6550 = 0.0;\n    }\n    else\n    {\n        _6550 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6561 = _6550 < 1.0;\n    bool _6567;\n    if (_6561)\n    {\n        int param = li;\n        _6567 = fa_light_baked(param);\n    }\n    else\n    {\n        _6567 = _6561;\n    }\n    return _6567 ? _6550 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _845 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _858 = (c - (ru * hx)) - p;\n        vec3 _864 = ru * (2.0 * hx);\n        float _870 = max(dot(_864, _864), 9.9999999392252902907785028219223e-09);\n        float _874 = dot(_858, _864);\n        float t = clamp((-_874) / _870, 0.0, 1.0);\n        if (_845)\n        {\n            float _889 = dot(r, _864);\n            float _895 = _870 - (_889 * _889);\n            if (abs(_895) > (9.9999997473787516355514526367188e-06 * _870))\n            {\n                t = clamp(((dot(r, _858) * _889) - _874) / _895, 0.0, 1.0);\n            }\n        }\n        return (p + _858) + (_864 * t);\n    }\n    vec3 q = p;\n    float _927 = dot(r, axis);\n    bool _935;\n    if (_845)\n    {\n        _935 = abs(_927) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _935 = _845;\n    }\n    if (_935)\n    {\n        float _945 = dot(c - p, axis) / _927;\n        if (_945 > 0.0)\n        {\n            q = p + (r * _945);\n        }\n    }\n    vec3 _958 = q - c;\n    vec2 xy = vec2(dot(_958, ru), dot(_958, uu));\n    if (shape > 0.5)\n    {\n        float _973 = length(xy);\n        if (_973 > hx)\n        {\n            xy *= (hx / _973);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _607 = abs(d);\n    float _609 = _607.x;\n    float _611 = _607.y;\n    bool _612 = _609 >= _611;\n    bool _620;\n    if (_612)\n    {\n        _620 = _609 >= _607.z;\n    }\n    else\n    {\n        _620 = _612;\n    }\n    int _621;\n    if (_620)\n    {\n        _621 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _635;\n        if (_611 >= _607.z)\n        {\n            _635 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _635 = (d.z > 0.0) ? 4 : 5;\n        }\n        _621 = _635;\n    }\n    return _621;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _765 = dot(d, right);\n    float _769 = dot(d, up);\n    float _780;\n    if (((_765 * _765) + (_769 * _769)) > 1.0000000133514319600180897396058e-10)\n    {\n        _780 = atan(_769, _765) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _780 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_780 - floor(_780)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1011 = fa_light_base(param);\n    bool _1015 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1011;\n    vec4 _1019 = fa_light_texel(param_1);\n    int param_2 = _1011 + 1;\n    vec4 _1024 = fa_light_texel(param_2);\n    float _1027 = _1024.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1039 = _1015 && (_1027 > 2.5);\n    fa_light_is_area = _1039;\n    bool _1041 = _1027 < 0.5;\n    vec3 l;\n    if (_1041)\n    {\n        l = normalize(_1019.xyz);\n        if (_1015)\n        {\n            int param_3 = _1011 + 6;\n            vec4 _1055 = fa_light_texel(param_3);\n            if (_1055.z > 0.5)\n            {\n                int param_4 = _1011 + 4;\n                vec4 _1065 = fa_light_texel(param_4);\n                int param_5 = _1011 + 5;\n                vec4 _1070 = fa_light_texel(param_5);\n                vec2 param_6 = _1055.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1065.xyz) * _1065.w, (-dot(world_pos, _1070.xyz)) * _1070.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1100 = _1019.xyz;\n        vec3 _1102 = _1100 - world_pos;\n        vec3 to_light = _1102;\n        float _1105 = length(_1102);\n        float reach = _1105;\n        bool front = true;\n        if (_1039)\n        {\n            int param_8 = _1011 + 7;\n            reach = max(_1105 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1011 + 4;\n            vec4 _1129 = fa_light_texel(param_9);\n            int param_10 = _1011 + 5;\n            vec4 _1134 = fa_light_texel(param_10);\n            int param_11 = _1011 + 6;\n            vec4 _1139 = fa_light_texel(param_11);\n            float _1140 = _1139.w;\n            int param_12 = _1011 + 2;\n            vec3 _1147 = normalize(fa_light_texel(param_12).xyz);\n            bool _1149 = _1140 > 1.5;\n            bool _1157;\n            if (!_1149)\n            {\n                _1157 = dot(_1147, to_light) < 0.0;\n            }\n            else\n            {\n                _1157 = _1149;\n            }\n            front = _1157;\n            vec3 r = vec3(0.0);\n            vec3 _1166 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1170 = dot(n, n) > 0.5;\n            bool _1178;\n            if (_1170)\n            {\n                _1178 = dot(_1166, _1166) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1178 = _1170;\n            }\n            if (_1178)\n            {\n                r = reflect(-normalize(_1166), normalize(n));\n            }\n            vec3 param_13 = _1100;\n            vec3 param_14 = _1147;\n            vec3 param_15 = _1129.xyz;\n            vec3 param_16 = _1134.xyz;\n            float param_17 = _1129.w;\n            float param_18 = _1134.w;\n            float param_19 = _1140;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1214 = length(to_light);\n        dist = _1214;\n        l = to_light / vec3(max(_1214, 9.9999997473787516355514526367188e-05));\n        float _1228 = reach / max(_1019.w, 0.001000000047497451305389404296875);\n        float _1234 = clamp(1.0 - (_1228 * _1228), 0.0, 1.0);\n        float _1236;\n        if (front)\n        {\n            _1236 = _1234 * _1234;\n        }\n        else\n        {\n            _1236 = 0.0;\n        }\n        atten = _1236;\n        bool _1247 = _1027 < 2.5;\n        if ((_1027 > 1.5) && _1247)\n        {\n            int param_22 = _1011 + 2;\n            vec4 _1255 = fa_light_texel(param_22);\n            float _1265 = _1255.w;\n            int param_23 = _1011 + 3;\n            vec4 _1270 = fa_light_texel(param_23);\n            float _1271 = _1270.x;\n            float cos_inner = _1271;\n            if (_1271 > 1.5)\n            {\n                cos_inner = mix(_1265, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1265, cos_inner, dot(-l, normalize(_1255.xyz)));\n        }\n        if (_1015 && (_1027 < 1.5))\n        {\n            int param_24 = _1011 + 6;\n            vec4 _1295 = fa_light_texel(param_24);\n            if (_1295.z > 0.5)\n            {\n                vec3 _1303 = -to_light;\n                int param_25 = _1011 + 4;\n                int param_26 = _1011 + 5;\n                vec3 _1317 = fa_light_texel(param_25).xyz;\n                vec3 _1321 = fa_light_texel(param_26).xyz;\n                vec3 _1330 = vec3(dot(_1303, _1317), dot(_1303, _1321), dot(_1303, cross(_1317, _1321)));\n                vec3 param_27 = _1330;\n                int _1334 = fa_cube_face(param_27);\n                int param_28 = _1334;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1361 = vec2(dot(_1330, cross(param_29, param_30)), dot(_1330, param_30)) / vec2(max(dot(_1330, param_29), 9.9999997473787516355514526367188e-05));\n                int _1365 = _1334 / 3;\n                vec2 param_31 = _1295.xy + (vec2(float(_1334 - (_1365 * 3)), float(_1365)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1361.x), 0.5 - (0.5 * _1361.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1011 + 7;\n            vec4 _1395 = fa_light_texel(param_33);\n            if (_1395.z > 0.5)\n            {\n                int param_34 = _1011 + 2;\n                int param_35 = _1011 + 4;\n                int param_36 = _1011 + 5;\n                vec2 param_37 = _1395.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1015 && _1247)\n            {\n                int param_42 = _1011 + 6;\n                vec4 _1442 = fa_light_texel(param_42);\n                int param_43 = _1011 + 7;\n                vec4 _1447 = fa_light_texel(param_43);\n                bool _1450 = _1442.z > 0.5;\n                bool _1457;\n                if (!_1450)\n                {\n                    _1457 = _1447.z > 0.5;\n                }\n                else\n                {\n                    _1457 = _1450;\n                }\n                if (_1457)\n                {\n                    int param_44 = _1011 + 2;\n                    vec4 _1464 = fa_light_texel(param_44);\n                    vec3 _1468 = normalize(_1464.xyz);\n                    int param_45 = _1011 + 4;\n                    vec4 _1473 = fa_light_texel(param_45);\n                    int param_46 = _1011 + 5;\n                    vec4 _1478 = fa_light_texel(param_46);\n                    if (_1450)\n                    {\n                        vec3 _1486 = -to_light;\n                        float _1493 = _1464.w;\n                        float _1509 = 0.5 / max(dot(_1486, _1468) * (sqrt(max(1.0 - (_1493 * _1493), 0.0)) / max(_1493, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1442.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1486, _1473.xyz) * _1509), 0.5 - (dot(_1486, _1478.xyz) * _1509));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1447.z > 0.5)\n                    {\n                        vec2 param_49 = _1447.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1468;\n                        vec3 param_52 = _1473.xyz;\n                        vec3 param_53 = _1478.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _9850 = _1024.xyz * atten;\n    if (_1015)\n    {\n        _9850 *= fa_light_tint;\n    }\n    int _1578;\n    if (_1041)\n    {\n        _1578 = 0;\n    }\n    else\n    {\n        _1578 = ((_1027 > 1.5) && (_1027 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _9850, atten, 1.0, dist, _1578);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2310;\n    if (i == 0)\n    {\n        _2310 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2326;\n        if (i == 1)\n        {\n            _2326 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2334;\n            if (i == 2)\n            {\n                _2334 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2334 = fa_shadows[24].w;\n            }\n            _2326 = _2334;\n        }\n        _2310 = _2326;\n    }\n    return _2310;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2367 = fa_shadow_depth(param, param_1);\n    float _2371;\n    if (conv.x < 0.5)\n    {\n        _2371 = _2367;\n    }\n    else\n    {\n        _2371 = (conv.y * conv.z) / (conv.z - (_2367 * (conv.z - conv.y)));\n    }\n    return _2371;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2417 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2423 = vec2(cos(_2417), sin(_2417));\n    vec2 dir = _2423;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2432;\n        if (k < 0.0)\n        {\n            _2432 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2432 = k;\n        }\n        float _2451 = clamp((_2432 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2470 = sqrt((float(i) + 0.5) * 0.0625) * _2451;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2470));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2484 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2484 < (zr - (_2470 * plane)))\n            {\n                sum += _2484;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2512 = sum / cnt;\n        float _2522;\n        if (k < 0.0)\n        {\n            _2522 = (-k) / max(_2512, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2522 = k;\n        }\n        radius = clamp(((max(zr - _2512, 0.0) * unit) * _2522) / texel_m, 1.5, 16.0);\n        dir = _2423;\n    }\n    float lit = 0.0;\n    int _2548 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2548; i_1++)\n    {\n        float _2567 = sqrt((float(i_1) + 0.5) / float(_2548)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2567));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2567 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2548);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2613 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2618 = clamp(dot(n, l), 0.0, 1.0);\n    float _2624 = sqrt(1.0 - (_2618 * _2618));\n    float _2632 = min(_2624 / max(_2618, 0.20000000298023223876953125), 4.0);\n    float _2637;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2637 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2637 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2662 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2637 * _2624)), 1.0);\n    float _2669 = _2662.x;\n    bool _2672 = _2669 < fa_shadows[ci * 1 + 16].x;\n    bool _2681;\n    if (!_2672)\n    {\n        _2681 = _2669 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2681 = _2672;\n    }\n    bool _2690;\n    if (!_2681)\n    {\n        _2690 = _2662.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2690 = _2681;\n    }\n    bool _2699;\n    if (!_2690)\n    {\n        _2699 = _2662.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2699 = _2690;\n    }\n    bool _2706;\n    if (!_2699)\n    {\n        _2706 = _2662.z > 1.0;\n    }\n    else\n    {\n        _2706 = _2699;\n    }\n    if (_2706)\n    {\n        return -1.0;\n    }\n    float _2714;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2714 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2714 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2662.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2662.z - ((_2714 * (1.0 + (0.5 * _2632))) / _2613);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2613;\n    float param_5 = _2613 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2632, 3.0)) * 0.5) / _2613;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3092 = int(fa_shadows[25].x + 0.5);\n    if (_3092 < 1)\n    {\n        return 1.0;\n    }\n    float _3107 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3092 - 1;\n    if (_3107 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3119 = _3092 > 1;\n    bool _3126;\n    if (_3119)\n    {\n        _3126 = _3107 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3126 = _3119;\n    }\n    if (_3126)\n    {\n        ci = 1;\n    }\n    bool _3130 = _3092 > 2;\n    bool _3137;\n    if (_3130)\n    {\n        _3137 = _3107 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3137 = _3130;\n    }\n    if (_3137)\n    {\n        ci = 2;\n    }\n    bool _3141 = _3092 > 3;\n    bool _3148;\n    if (_3141)\n    {\n        _3148 = _3107 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    if (_3148)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3159 = min(_3092, 4);\n    float _3200;\n    for (int c = ci; c < _3159; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3179 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3179;\n            break;\n        }\n        if (_3179 < 0.0)\n        {\n            continue;\n        }\n        s = _3179;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3200 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3200 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3219 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3200, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3107 - (fa_shadow_split_at(param_7) - _3219)) / _3219, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3251;\n        if ((ci + 1) < _3092)\n        {\n            _3251 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3251 = 1.0;\n        }\n        s = mix(s, _3251, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3359 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3365;\n    if (_3359)\n    {\n        _3365 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3365 = _3359;\n    }\n    if (_3365)\n    {\n        float _3379 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3387 = vec4(fa_world_pos, 1.0);\n        float _3393 = dot(fa_mesh_fs_params[28], _3387);\n        if (_3393 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3412 = vec2(dot(fa_mesh_fs_params[26], _3387), dot(fa_mesh_fs_params[27], _3387)) / vec2(_3393);\n            float _3417 = (_3412.x * 0.5) + 0.5;\n            float _3421;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3421 = (_3412.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3421 = 0.5 - (_3412.y * 0.5);\n            }\n            bool _3437 = _3417 >= 0.0;\n            bool _3443;\n            if (_3437)\n            {\n                _3443 = _3417 < 1.0;\n            }\n            else\n            {\n                _3443 = _3437;\n            }\n            bool _3449;\n            if (_3443)\n            {\n                _3449 = _3421 >= 0.0;\n            }\n            else\n            {\n                _3449 = _3443;\n            }\n            bool _3455;\n            if (_3449)\n            {\n                _3455 = _3421 < 1.0;\n            }\n            else\n            {\n                _3455 = _3449;\n            }\n            if (_3455)\n            {\n                vec4 _3480 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3417, _3421) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3483 = _3480.w > 0.5;\n                bool _3499;\n                if (_3483)\n                {\n                    _3499 = abs(_3379 - _3480.x) <= (((0.00200000009499490261077880859375 * _3379) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3499 = _3483;\n                }\n                if (_3499)\n                {\n                    rt_hit = true;\n                    rt_vis = _3480.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3506 = !rt_hit;\n    bool _3513;\n    if (!_3506)\n    {\n        _3513 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3513 = _3506;\n    }\n    if (_3513)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3529;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3529 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3529 = rt_vis;\n        }\n        return _3529;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3552 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3555 = _3552.w > 0.5;\n    bool _3565;\n    if (_3555)\n    {\n        _3565 = abs(d - _3552.x) <= tol;\n    }\n    else\n    {\n        _3565 = _3555;\n    }\n    if (_3565)\n    {\n        best = min(best, mod(floor(_3552.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2772 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2779;\n    if (!_2772)\n    {\n        _2779 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2779 = _2772;\n    }\n    if (_2779)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2792 = fa_light_texel(param);\n    float _2793 = _2792.x;\n    if (_2793 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2802 = int(_2793 + 0.5);\n    int param_1 = _2802;\n    vec4 _2806 = fa_light_texel(param_1);\n    int param_2 = _2802 + 1;\n    vec4 _2811 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2814 = _2806.y;\n    if (_2814 > 0.0)\n    {\n        float _2831 = 1.0 - smoothstep(0.75 * _2814, _2814, length(world - fa_shadows[27].xyz));\n        fade = _2831;\n        if (_2831 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2806.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2855 = (_2802 + 2) + (face * 6);\n    int param_4 = _2855;\n    int param_5 = _2855 + 1;\n    int param_6 = _2855 + 3;\n    vec4 _2869 = fa_light_texel(param_6);\n    int param_7 = _2855 + 4;\n    vec4 _2874 = fa_light_texel(param_7);\n    int param_8 = _2855 + 5;\n    vec4 _2879 = fa_light_texel(param_8);\n    float _2891 = _2879.x * max(dot(_2869, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2896 = clamp(dot(n, l), 0.0, 1.0);\n    float _2919 = clamp(dot(n, _2869.xyz), -1.0, 1.0);\n    float _2938 = min(sqrt(1.0 - (_2919 * _2919)) / max(abs(dot(n, world - lpos)) / max(dot(_2869, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2941 = _2811.y;\n    float _2943;\n    if (_2941 > 0.0)\n    {\n        _2943 = _2941;\n    }\n    else\n    {\n        _2943 = 1.5 * _2891;\n    }\n    vec4 _2963 = vec4(world + (n * (_2943 * sqrt(1.0 - (_2896 * _2896)))), 1.0);\n    float _2967 = dot(_2869, _2963);\n    float _2970 = _2879.y;\n    if (_2967 < _2970)\n    {\n        return 1.0;\n    }\n    vec2 _2985 = vec2(dot(fa_light_texel(param_4), _2963), dot(fa_light_texel(param_5), _2963)) / vec2(_2967);\n    float _2987 = _2985.x;\n    bool _2990 = _2987 < _2874.x;\n    bool _2999;\n    if (!_2990)\n    {\n        _2999 = _2987 > _2874.z;\n    }\n    else\n    {\n        _2999 = _2990;\n    }\n    bool _3008;\n    if (!_2999)\n    {\n        _3008 = _2985.y < _2874.y;\n    }\n    else\n    {\n        _3008 = _2999;\n    }\n    bool _3017;\n    if (!_3008)\n    {\n        _3017 = _2985.y > _2874.w;\n    }\n    else\n    {\n        _3017 = _3008;\n    }\n    if (_3017)\n    {\n        return 1.0;\n    }\n    float _3023 = _2811.x;\n    float _3025;\n    if (_3023 > 0.0)\n    {\n        _3025 = _3023;\n    }\n    else\n    {\n        _3025 = 1.5 * _2891;\n    }\n    vec2 param_9 = _2985;\n    vec4 param_10 = _2874;\n    float param_11 = _2967 - (_3025 * (1.0 + (0.5 * _2938)));\n    float param_12 = _2891;\n    float param_13 = 1.0;\n    float param_14 = _2879.z * 0.25;\n    float param_15 = (_2891 * min(_2938, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2970, _2879.z);\n    int param_17 = int(_2806.z + 0.5);\n    float param_18 = _2806.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3585 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3591;\n    if (_3585)\n    {\n        _3591 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3591 = _3585;\n    }\n    bool _3597;\n    if (_3591)\n    {\n        _3597 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3597 = _3591;\n    }\n    if (_3597)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3609 = fa_light_texel(param);\n        float _3610 = _3609.z;\n        if (_3610 > 0.5)\n        {\n            traced = true;\n            float _3623 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3629 = ((0.00200000009499490261077880859375 * _3623) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3635 = vec4(world, 1.0);\n            float _3640 = dot(fa_mesh_fs_params[28], _3635);\n            if (_3640 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3657 = vec2(dot(fa_mesh_fs_params[26], _3635), dot(fa_mesh_fs_params[27], _3635)) / vec2(_3640);\n                float _3662 = (_3657.x * 0.5) + 0.5;\n                float _3666;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3666 = (_3657.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3666 = 0.5 - (_3657.y * 0.5);\n                }\n                bool _3682 = _3662 >= 0.0;\n                bool _3688;\n                if (_3682)\n                {\n                    _3688 = _3662 < 1.0;\n                }\n                else\n                {\n                    _3688 = _3682;\n                }\n                bool _3694;\n                if (_3688)\n                {\n                    _3694 = _3666 >= 0.0;\n                }\n                else\n                {\n                    _3694 = _3688;\n                }\n                bool _3700;\n                if (_3694)\n                {\n                    _3700 = _3666 < 1.0;\n                }\n                else\n                {\n                    _3700 = _3694;\n                }\n                if (_3700)\n                {\n                    ivec2 _3707 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3718 = clamp(ivec2(vec2(_3662, _3666) * fa_mesh_fs_params[24].zw), ivec2(0), _3707 - ivec2(1));\n                    float _3722;\n                    if (_3610 < 1.5)\n                    {\n                        _3722 = 1.0;\n                    }\n                    else\n                    {\n                        _3722 = (_3610 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3737 = texelFetch(fa_screen_tex_fa_shadow_smp, _3718, 0);\n                    bool _3740 = _3737.w > 0.5;\n                    bool _3750;\n                    if (_3740)\n                    {\n                        _3750 = abs(_3623 - _3737.x) <= _3629;\n                    }\n                    else\n                    {\n                        _3750 = _3740;\n                    }\n                    if (_3750)\n                    {\n                        best = mod(floor(_3737.z / _3722), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3718 + ivec2(-1);\n                        ivec2 param_2 = _3707;\n                        float param_3 = _3623;\n                        float param_4 = _3629;\n                        float param_5 = _3722;\n                        float param_6 = best;\n                        float _3776 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3776;\n                        ivec2 param_7 = _3718 + ivec2(0, -1);\n                        ivec2 param_8 = _3707;\n                        float param_9 = _3623;\n                        float param_10 = _3629;\n                        float param_11 = _3722;\n                        float param_12 = _3776;\n                        float _3791 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3791;\n                        ivec2 param_13 = _3718 + ivec2(1, -1);\n                        ivec2 param_14 = _3707;\n                        float param_15 = _3623;\n                        float param_16 = _3629;\n                        float param_17 = _3722;\n                        float param_18 = _3791;\n                        float _3806 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3806;\n                        ivec2 param_19 = _3718 + ivec2(-1, 0);\n                        ivec2 param_20 = _3707;\n                        float param_21 = _3623;\n                        float param_22 = _3629;\n                        float param_23 = _3722;\n                        float param_24 = _3806;\n                        float _3821 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3821;\n                        ivec2 param_25 = _3718 + ivec2(1, 0);\n                        ivec2 param_26 = _3707;\n                        float param_27 = _3623;\n                        float param_28 = _3629;\n                        float param_29 = _3722;\n                        float param_30 = _3821;\n                        float _3836 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3836;\n                        ivec2 param_31 = _3718 + ivec2(-1, 1);\n                        ivec2 param_32 = _3707;\n                        float param_33 = _3623;\n                        float param_34 = _3629;\n                        float param_35 = _3722;\n                        float param_36 = _3836;\n                        float _3851 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3851;\n                        ivec2 param_37 = _3718 + ivec2(0, 1);\n                        ivec2 param_38 = _3707;\n                        float param_39 = _3623;\n                        float param_40 = _3629;\n                        float param_41 = _3722;\n                        float param_42 = _3851;\n                        float _3866 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3866;\n                        ivec2 param_43 = _3718 + ivec2(1);\n                        ivec2 param_44 = _3707;\n                        float param_45 = _3623;\n                        float param_46 = _3629;\n                        float param_47 = _3722;\n                        float param_48 = _3866;\n                        float _3881 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3881;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3884 = !traced;\n    bool _3891;\n    if (!_3884)\n    {\n        _3891 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3891 = _3884;\n    }\n    if (_3891)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5764 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5771;\n    if (!_5764)\n    {\n        _5771 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5771 = _5764;\n    }\n    if (_5771)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5784 = fa_light_texel(param);\n    float _5785 = _5784.y;\n    float len = _5785;\n    if (_5785 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5797 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5806 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5797);\n    if (_5806 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5812 = len;\n    float _5815 = min(_5812, 0.89999997615814208984375 * dist);\n    len = _5815;\n    float _5820 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5797);\n    float _5825 = _5820 + (0.5 * _5815);\n    vec3 _5831 = world + (gn * _5820);\n    float _5833 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5894;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5848 = (float(k) + _5833) * 0.083333335816860198974609375;\n        vec3 _5856 = _5831 + (l * (_5848 * len));\n        vec4 _5862 = vec4(_5856, 1.0);\n        float _5867 = dot(fa_mesh_fs_params[28], _5862);\n        if (_5867 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5885 = vec2(dot(fa_mesh_fs_params[26], _5862), dot(fa_mesh_fs_params[27], _5862)) / vec2(_5867);\n        float _5889 = _5885.x * 0.5;\n        float _5890 = _5889 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5894 = (_5885.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5894 = 0.5 - (_5885.y * 0.5);\n        }\n        bool _5910 = _5890 < 0.0;\n        bool _5917;\n        if (!_5910)\n        {\n            _5917 = _5890 >= 1.0;\n        }\n        else\n        {\n            _5917 = _5910;\n        }\n        bool _5924;\n        if (!_5917)\n        {\n            _5924 = _5894 < 0.0;\n        }\n        else\n        {\n            _5924 = _5917;\n        }\n        bool _5931;\n        if (!_5924)\n        {\n            _5931 = _5894 >= 1.0;\n        }\n        else\n        {\n            _5931 = _5924;\n        }\n        if (_5931)\n        {\n            break;\n        }\n        vec4 _5955 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5890, _5894) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5955.w < 0.5)\n        {\n            continue;\n        }\n        float _5973 = (dot(fa_mesh_fs_params[29].xyz, _5856) + fa_mesh_fs_params[29].w) - _5955.x;\n        if ((_5973 > _5820) && (_5973 < _5825))\n        {\n            occ = max(occ, (1.0 - (_5848 * _5848)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5890, 0.5 - _5889), min(_5894, 1.0 - _5894))));\n        }\n    }\n    return 1.0 - (occ * _5806);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6635 = fa_baked_keep(param);\n    if (_6635 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6661 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _9919 = _6661.color;\n    float _9920 = _6661.attenuation;\n    float _9921 = _6661.shadow;\n    bool _6664 = _6661.type == 0;\n    if (_6664 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6661.direction;\n        float _6675 = fa_shadow_factor(param_5, param_6);\n        _9921 = _6675;\n        _9919 *= _6675;\n    }\n    else\n    {\n        bool _6686 = _6661.type != 0;\n        bool _6692;\n        if (_6686)\n        {\n            _6692 = _9920 > 0.0;\n        }\n        else\n        {\n            _6692 = _6686;\n        }\n        if (_6692)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6661.direction;\n            float _6711 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9921 = _6711;\n            _9919 *= _6711;\n        }\n    }\n    bool _6721 = fa_mesh_fs_params[24].x > 0.5;\n    bool _6727;\n    if (_6721)\n    {\n        _6727 = _9920 > 0.0;\n    }\n    else\n    {\n        _6727 = _6721;\n    }\n    if (_6727)\n    {\n        float _6734;\n        if (_6664)\n        {\n            _6734 = 1000000000.0;\n        }\n        else\n        {\n            _6734 = _6661._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6661.direction;\n        float param_18 = _6734;\n        float _6752 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9921 *= _6752;\n        _9919 *= _6752;\n    }\n    float _6765 = _9920;\n    float _6766 = _6765 * _6635;\n    _9920 = _6766;\n    vec3 _6770 = _9919;\n    vec3 _6771 = _6770 * _6635;\n    _9919 = _6771;\n    return LightSample(_6661.direction, _6771, _6766, _9921, _6661._distance, _6661.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _6805 = v - (n * dot(v, n));\n    vec3 t = _6805;\n    float _6809 = dot(_6805, _6805);\n    float l2 = _6809;\n    if (_6809 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _6819;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _6819 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _6819 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _6819;\n        l2 = dot(_6819, _6819);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7206;\n    if ((j == 0) || (j == 7))\n    {\n        _7206 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7216;\n        if ((j == 3) || (j == 4))\n        {\n            _7216 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7216 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7206 = _7216;\n    }\n    float _7237;\n    if ((j == 1) || (j == 2))\n    {\n        _7237 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7246;\n        if ((j == 5) || (j == 6))\n        {\n            _7246 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7246 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7237 = _7246;\n    }\n    return (pc + (ex * _7206)) + (ey * _7237);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _6854 = dot(a, a);\n    float _6858 = dot(b, b);\n    if ((_6854 < 1.0000000195414813782625560981111e-24) || (_6858 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6872 = a * inversesqrt(_6854);\n    vec3 _6877 = b * inversesqrt(_6858);\n    float _6881 = dot(_6872, _6877);\n    float _6884 = abs(_6881);\n    float g = (((((((((((0.0416471660137176513671875 * _6884) - 0.1924748718738555908203125) * _6884) + 0.4179156124591827392578125) * _6884) - 0.616057217121124267578125) * _6884) + 0.777722418308258056640625) * _6884) - 0.999542415142059326171875) * _6884) + 1.570791721343994140625;\n    if (_6881 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_6881 * _6881), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_6872, _6877) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _6941 = a.z > 0.0;\n    bool _6945 = b.z > 0.0;\n    if (_6941 && _6945)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_6941 != _6945)\n        {\n            vec3 _6980 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _6980.z = 0.0;\n            if (_6941)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _6980;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _6980;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _6980;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _6980;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7029 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7055 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7081 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7107 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7029;\n    vec3 param_1 = _7055;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7055;\n    vec3 param_7 = _7081;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7081;\n    vec3 param_13 = _7107;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7107;\n    vec3 param_19 = _7029;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7275 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7293;\n    for (int k = 0; k < (2 * _7275); k++)\n    {\n        bool _7290 = k >= _7275;\n        if (_7290)\n        {\n            _7293 = k - _7275;\n        }\n        else\n        {\n            _7293 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7275 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7339 = 2 * _7293;\n            int param_4 = _7339 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7339 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7339 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7376 = bvec4(_7290);\n        vec4 param_16 = vec4(_7376.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7376.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7376.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7376.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7387 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7290)\n        {\n            vec2 _10175 = sum;\n            _10175.y = _10175.y + _7387;\n            sum = _10175;\n        }\n        else\n        {\n            vec2 _10178 = sum;\n            _10178.x = _10178.x + _7387;\n            sum = _10178;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7411 = fa_light_base(param);\n    int param_1 = _7411;\n    int param_2 = _7411 + 1;\n    int param_3 = _7411 + 2;\n    int param_4 = _7411 + 4;\n    vec4 _7433 = fa_light_texel(param_4);\n    int param_5 = _7411 + 5;\n    vec4 _7438 = fa_light_texel(param_5);\n    int param_6 = _7411 + 6;\n    vec4 _7443 = fa_light_texel(param_6);\n    float _7444 = _7443.w;\n    vec3 _7449 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7451 = _7444 < 1.5;\n    bool _7458;\n    if (_7451)\n    {\n        _7458 = dot(normalize(fa_light_texel(param_3).xyz), _7449) >= 0.0;\n    }\n    else\n    {\n        _7458 = _7451;\n    }\n    if (_7458)\n    {\n        return vec3(0.0);\n    }\n    bool _7467 = (_7444 > 0.5) && _7451;\n    float _7471 = _7467 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7474 = _7433.xyz;\n    float _7476 = _7433.w;\n    vec3 _7482 = _7438.xyz;\n    float _7484 = _7438.w;\n    vec3 up = _7482 * (_7484 * _7471);\n    float _7490;\n    if (_7467)\n    {\n        _7490 = (3.1415927410125732421875 * _7476) * _7476;\n    }\n    else\n    {\n        _7490 = (4.0 * _7476) * _7484;\n    }\n    if (_7444 > 1.5)\n    {\n        vec3 _7516 = cross(_7474, -_7449);\n        vec3 perp = _7516;\n        float _7520 = dot(_7516, _7516);\n        vec3 _7523;\n        if (_7520 > 1.0000000133514319600180897396058e-10)\n        {\n            _7523 = perp * inversesqrt(_7520);\n        }\n        else\n        {\n            _7523 = _7482;\n        }\n        perp = _7523;\n        up = _7523 * _7484;\n    }\n    float _7544 = max(_7490, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7554 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7554;\n    vec3 param_10 = n;\n    vec3 param_11 = _7449;\n    vec3 param_12 = _7554;\n    vec3 param_13 = n;\n    vec3 param_14 = _7474 * (_7476 * _7471);\n    vec3 param_15 = _7554;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7585 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7585;\n    vec2 param_21 = _7585 + vec2(64.0, 0.0);\n    vec4 _7595 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7444;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7607 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7607.x) + (((f0 * _7595.x) + ((vec3(f90) - f0) * _7595.y)) * _7607.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7449, _7449)) + _7544) / _7544) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5501 = 1.0 / alpha;\n    return ((2.0 + _5501) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5501)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5536 = max(dot(L.nc, l), 0.0);\n    float _5542 = max(dot(L.nc, h), 0.0);\n    float _5551 = ((_5542 * _5542) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5551) * _5551)) * (0.5 / max(mix((2.0 * _5536) * L.coat_ndv, _5536 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5536)) * _5536;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7644;\n    if (L.sheen_on)\n    {\n        _7644 = L.sheen_scale;\n    }\n    else\n    {\n        _7644 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7644);\n    vec3 _7657 = normalize(l + v);\n    int param = li;\n    vec3 _7668 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7677 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7657), 0.0);\n        float param_3 = _7677;\n        float param_4 = ndv;\n        result += ((L.sheen * _7668) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7677)) * _7677) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7657;\n        float param_8 = max(dot(v, _7657), 0.0);\n        result += (_7668 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5404 = tdh / at;\n    float _5408 = bdh / ab;\n    float _5420 = ((_5404 * _5404) + (_5408 * _5408)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5420) * _5420);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5600 = step(9.9999997473787516355514526367188e-05, ndl);\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5679 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5679) * _5679);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + (((f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0))) * ((d_ggx * vis) * 3.1415927410125732421875)) * _5600);\n    if (L.sheen_on)\n    {\n        float param_13 = L.sheen_alpha;\n        float param_14 = ndh;\n        float param_15 = ndl;\n        float param_16 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_13, param_14) * fa_v_ashikhmin(param_15, param_16)) * 3.1415927410125732421875) * _5600));\n    }\n    vec3 result = base * (L.keep * ndl);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_17 = L;\n        vec3 param_18 = l;\n        vec3 param_19 = h;\n        float param_20 = vdh;\n        result += vec3(fa_layers_coat(param_17, param_18, param_19, param_20));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4807 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4810 = _4807.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4810 * _4810, exp2((-9.27999973297119140625) * ndv)) * _4810) + _4807.y)) + _4807.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4250 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4257 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4264 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4270 = dot(bx.xyz, d);\n    float _4274 = dot(by.xyz, d);\n    float _4278 = dot(bz.xyz, d);\n    float _4284;\n    if (_4270 > 9.9999999747524270787835121154785e-07)\n    {\n        _4284 = (1.0 - _4250) / _4270;\n    }\n    else\n    {\n        float _4298;\n        if (_4270 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4298 = ((-1.0) - _4250) / _4270;\n        }\n        else\n        {\n            _4298 = 1000000015047466219876688855040.0;\n        }\n        _4284 = _4298;\n    }\n    float tx = _4284;\n    float _4315;\n    if (_4274 > 9.9999999747524270787835121154785e-07)\n    {\n        _4315 = (1.0 - _4257) / _4274;\n    }\n    else\n    {\n        float _4328;\n        if (_4274 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4328 = ((-1.0) - _4257) / _4274;\n        }\n        else\n        {\n            _4328 = 1000000015047466219876688855040.0;\n        }\n        _4315 = _4328;\n    }\n    float ty = _4315;\n    float _4344;\n    if (_4278 > 9.9999999747524270787835121154785e-07)\n    {\n        _4344 = (1.0 - _4264) / _4278;\n    }\n    else\n    {\n        float _4357;\n        if (_4278 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4357 = ((-1.0) - _4264) / _4278;\n        }\n        else\n        {\n            _4357 = 1000000015047466219876688855040.0;\n        }\n        _4344 = _4357;\n    }\n    float _4369 = tx;\n    float _4372 = (_4369 > 0.0) ? _4369 : 1000000015047466219876688855040.0;\n    tx = _4372;\n    float _4373 = ty;\n    float _4376 = (_4373 > 0.0) ? _4373 : 1000000015047466219876688855040.0;\n    ty = _4376;\n    float _4386 = min(_4372, min(_4376, (_4344 > 0.0) ? _4344 : 1000000015047466219876688855040.0));\n    if (_4386 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4402 = (fa_world_pos + (d * _4386)) - posw.xyz;\n    vec3 _4407;\n    if (dot(_4402, _4402) > 1.0000000133514319600180897396058e-10)\n    {\n        _4407 = normalize(_4402);\n    }\n    else\n    {\n        _4407 = d;\n    }\n    return _4407;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4082;\n    if (lv == 0)\n    {\n        _4082 = 0.0;\n    }\n    else\n    {\n        _4082 = res + 2.0;\n    }\n    float _4092;\n    if (lv == 0)\n    {\n        _4092 = 0.0;\n    }\n    else\n    {\n        _4092 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4082, _4092)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4138;\n    if (res > 64.5)\n    {\n        _4138 = 5.0;\n    }\n    else\n    {\n        _4138 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4153 = clamp(rough, 0.0, 1.0) * (_4138 - 1.0);\n    int _4160 = int(min(floor(_4153), _4138 - 2.0));\n    float _4165 = _4153 - float(_4160);\n    vec3 param = d;\n    vec2 _4169 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4160;\n    vec2 param_4 = _4169;\n    vec3 _4179 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4165 < 0.00200000009499490261077880859375)\n    {\n        return _4179;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4160 + 1;\n    vec2 param_8 = _4169;\n    return mix(_4179, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4165));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4425 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4429 = _4425 > 0.0005000000237487256526947021484375;\n    bool _4436;\n    if (_4429)\n    {\n        _4436 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4436 = _4429;\n    }\n    if (_4436)\n    {\n        float _4442 = rough * rough;\n        float _4473 = 0.60000002384185791015625 * _4442;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4442)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4473, 0.0500000007450580596923828125 + _4473, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4442 * 0.60000002384185791015625)) * _4425;\n    }\n    vec4 _4537;\n    vec4 _4558;\n    vec4 _4572;\n    vec4 _4586;\n    vec4 _4600;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4425;\n        bool _4527;\n        if (_4429)\n        {\n            _4527 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4527 = _4429;\n        }\n        bool run = _4527;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4537 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4537 = fa_mesh_fs_params[47];\n            }\n            origin = _4537.xy;\n            res = _4537.z;\n            wgt = _4537.w;\n            run = _4537.w > 0.0;\n            if (t == 1)\n            {\n                _4558 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4558 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4572 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4572 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4586 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4586 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4600 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4600 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4558;\n                vec4 param_2 = _4572;\n                vec4 param_3 = _4586;\n                vec4 param_4 = _4600;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _5252;\n        if (L.aniso >= 0.0)\n        {\n            _5252 = L.b;\n        }\n        else\n        {\n            _5252 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_5252, v), _5252), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5283 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5283.x) + (vec3(L.f90) * _5283.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5353 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5353.x) + _5353.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6077 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6081 = fa_xm_origin(param_1);\n    vec2 _6087 = (uv * _6077) - vec2(0.5);\n    vec2 _6090 = fract(_6087);\n    vec2 _6093 = floor(_6087);\n    vec2 param_2 = _6077;\n    vec2 param_3 = _6081;\n    vec2 param_4 = _6093;\n    vec2 param_5 = _6077;\n    vec2 param_6 = _6081;\n    vec2 param_7 = _6093 + vec2(1.0, 0.0);\n    vec2 param_8 = _6077;\n    vec2 param_9 = _6081;\n    vec2 param_10 = _6093 + vec2(0.0, 1.0);\n    vec2 param_11 = _6077;\n    vec2 param_12 = _6081;\n    vec2 param_13 = _6093 + vec2(1.0);\n    vec3 _6135 = vec3(_6090.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6135), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6135), vec3(_6090.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6154 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6158 = clamp(lod, 0.0, _6154);\n    int _6162 = int(floor(_6158));\n    int param = _6162;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6172 = float(_6162);\n    float _6173 = _6158 - _6172;\n    bool _6175 = _6173 > 0.001000000047497451305389404296875;\n    bool _6182;\n    if (_6175)\n    {\n        _6182 = _6172 < _6154;\n    }\n    else\n    {\n        _6182 = _6175;\n    }\n    if (_6182)\n    {\n        int param_2 = _6162 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6173));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6208 = fa_env_brdf(param, param_1);\n    vec3 _6232 = ((vec3(1.0) - clamp((f0 * _6208.x) + (vec3(f90) * _6208.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6232;\n    float _6238 = max(s.thickness, 0.0);\n    bool _6243 = _6238 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6243)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6238);\n    }\n    bool _6268 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6274;\n    if (_6268)\n    {\n        _6274 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6274 = _6268;\n    }\n    bool _6281;\n    if (!_6274)\n    {\n        _6281 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6281 = _6274;\n    }\n    if (_6281)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6296 = vec4(fa_world_pos, 1.0);\n    float _6301 = dot(fa_mesh_fs_params[28], _6296);\n    vec2 uv0 = vec2(0.5);\n    if (_6301 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6319 = vec2(dot(fa_mesh_fs_params[26], _6296), dot(fa_mesh_fs_params[27], _6296)) / vec2(_6301);\n        float _6327;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6327 = (_6319.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6327 = 0.5 - (_6319.y * 0.5);\n        }\n        uv0 = vec2((_6319.x * 0.5) + 0.5, _6327);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6348 = fa_xm_size(param_2);\n        vec2 _6356 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6348);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6356), 0).w > 0.5)\n        {\n            int _6376 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6399 = abs(dx) > _6376;\n                    bool _6407;\n                    if (!_6399)\n                    {\n                        _6407 = abs(dy) > _6376;\n                    }\n                    else\n                    {\n                        _6407 = _6399;\n                    }\n                    if (_6407)\n                    {\n                        continue;\n                    }\n                    vec4 _6428 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6356 + vec2(float(dx), float(dy)), vec2(0.0), _6348 - vec2(1.0))), 0);\n                    if (_6428.w > 0.5)\n                    {\n                        acc += _6428.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6232 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6243)\n    {\n        vec4 _6476 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6238), 1.0);\n        float _6481 = dot(fa_mesh_fs_params[28], _6476);\n        uv = vec2(0.5);\n        if (_6481 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6498 = vec2(dot(fa_mesh_fs_params[26], _6476), dot(fa_mesh_fs_params[27], _6476)) / vec2(_6481);\n            float _6506;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6506 = (_6498.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6506 = 0.5 - (_6498.y * 0.5);\n            }\n            uv = vec2((_6498.x * 0.5) + 0.5, _6506);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3279 = int(fa_shadows[25].x + 0.5);\n    float _3289 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _3294 = _3279 > 0;\n    bool _3303;\n    if (_3294)\n    {\n        int param = _3279 - 1;\n        _3303 = _3289 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3303 = _3294;\n    }\n    if (_3303)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3309 = _3279 > 1;\n        bool _3316;\n        if (_3309)\n        {\n            _3316 = _3289 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3316 = _3309;\n        }\n        if (_3316)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3322 = _3279 > 2;\n        bool _3329;\n        if (_3322)\n        {\n            _3329 = _3289 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3329 = _3322;\n        }\n        if (_3329)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3335 = _3279 > 3;\n        bool _3342;\n        if (_3335)\n        {\n            _3342 = _3289 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3342 = _3335;\n        }\n        if (_3342)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _9578 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9578 = -_9578;\n    }\n    vec3 _8895 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _9578, fa_world_tangent, fa_uv, fa_vertex_color, _8895, gl_FrontFacing);\n    Surface _8903 = fa_standard_surface(param_1);\n    vec3 _9609 = _8903.albedo;\n    float _9610 = _8903.alpha;\n    vec3 _9611 = _8903.normal;\n    float _9612 = _8903.metallic;\n    float _9613 = _8903.roughness;\n    float _9614 = _8903.occlusion;\n    vec3 _9615 = _8903.emission;\n    float _9616 = _8903.clearcoat;\n    float _9617 = _8903.clearcoat_roughness;\n    vec3 _9618 = _8903.sheen_color;\n    float _9619 = _8903.sheen_roughness;\n    float _9620 = _8903.anisotropy;\n    float _9621 = _8903.anisotropy_rotation;\n    float _9622 = _8903.specular;\n    float _9623 = _8903.ior;\n    vec3 _9624 = _8903.specular_color;\n    float _9625 = _8903.transmission;\n    float _9626 = _8903.thickness;\n    vec3 _9627 = _8903.attenuation_color;\n    float _9628 = _8903.attenuation_distance;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9578, fa_world_tangent, fa_uv, fa_vertex_color, _8895, gl_FrontFacing);\n    Surface param_3 = _8903;\n    surface(param_2, param_3);\n    _9609 = param_3.albedo;\n    _9610 = param_3.alpha;\n    _9611 = param_3.normal;\n    _9612 = param_3.metallic;\n    _9613 = param_3.roughness;\n    _9614 = param_3.occlusion;\n    _9615 = param_3.emission;\n    _9616 = param_3.clearcoat;\n    _9617 = param_3.clearcoat_roughness;\n    _9618 = param_3.sheen_color;\n    _9619 = param_3.sheen_roughness;\n    _9620 = param_3.anisotropy;\n    _9621 = param_3.anisotropy_rotation;\n    _9622 = param_3.specular;\n    _9623 = param_3.ior;\n    _9624 = param_3.specular_color;\n    _9625 = param_3.transmission;\n    _9626 = param_3.thickness;\n    _9627 = param_3.attenuation_color;\n    _9628 = param_3.attenuation_distance;\n    vec3 param_4 = fa_world_pos;\n    vec3 param_5 = _9578;\n    vec3 param_6 = param_3.albedo;\n    vec3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _9609 = param_6;\n    _9611 = param_7;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9609;\n    }\n    else\n    {\n        vec3 _8943 = normalize(_9611);\n        float _8950 = clamp(_9612, 0.0, 1.0);\n        float _8954 = clamp(_9613, 0.0500000007450580596923828125, 1.0);\n        float _8958 = _8954 * _8954;\n        float _8962 = _8958 * _8958;\n        float _8967 = max(dot(_8943, _8895), 9.9999997473787516355514526367188e-05);\n        float _8973 = 1.0 - _8950;\n        float _8974 = clamp(_9625, 0.0, 1.0) * _8973;\n        vec3 _8983 = (_9609 * _8973) * (1.0 - _8974);\n        vec3 _8990 = mix(vec3(0.039999999105930328369140625), _9609, vec3(_8950));\n        vec3 f0 = _8990;\n        SurfaceInput param_8 = SurfaceInput(fa_world_pos, _9578, fa_world_tangent, fa_uv, fa_vertex_color, _8895, gl_FrontFacing);\n        Surface param_9 = Surface(_9609, _9610, _9611, _9612, _9613, _9614, _9615, _9616, _9617, _9618, _9619, _9620, _9621, _9622, _9623, _9624, _9625, _9626, _9627, _9628);\n        vec3 param_10 = _8943;\n        vec3 param_11 = _8895;\n        float param_12 = _8950;\n        float param_13 = _8954;\n        vec3 param_14 = _8990;\n        FaLayers _9006 = fa_layers_setup(param_8, param_9, param_10, param_11, param_12, param_13, param_14);\n        f0 = param_14;\n        vec3 param_15 = _8943;\n        vec3 lit = (fa_indirect_diffuse(param_15) * _8983) * _9614;\n        if (_9006.on)\n        {\n            lit *= _9006.base_scale;\n        }\n        int _9028 = fa_cl_ndir + fa_cl_local;\n        float _9093;\n        for (int ln = 0; ln < _9028; ln++)\n        {\n            int param_16 = ln;\n            int _9041 = fa_cl_light(param_16);\n            int param_17 = _9041;\n            if (fa_baked_keep(param_17) <= 0.0)\n            {\n                continue;\n            }\n            int param_18 = _9041;\n            vec3 param_19 = fa_world_pos;\n            vec3 param_20 = _9578;\n            LightSample _9057 = fa_light_shadowed(param_18, param_19, param_20);\n            float _9065 = max(dot(_8943, _9057.direction), 0.0);\n            float _9071 = _9057.attenuation * _9057.shadow;\n            vec3 _9076 = normalize(_9057.direction + _8895);\n            float _9081 = max(dot(_8943, _9076), 0.0);\n            float _9086 = max(dot(_8895, _9076), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9006.on)\n                {\n                    _9093 = _9006.f90;\n                }\n                else\n                {\n                    _9093 = 1.0;\n                }\n                int param_21 = _9041;\n                vec3 param_22 = fa_world_pos;\n                vec3 param_23 = _8943;\n                vec3 param_24 = _8895;\n                vec3 param_25 = _8983;\n                vec3 param_26 = f0;\n                float param_27 = _9093;\n                float param_28 = _8954;\n                float param_29 = _8967;\n                float param_30 = _9071;\n                vec3 area = fa_area_shade(param_21, param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n                if (_9006.on)\n                {\n                    FaLayers param_31 = _9006;\n                    vec3 param_32 = area;\n                    int param_33 = _9041;\n                    vec3 param_34 = _8943;\n                    vec3 param_35 = _8895;\n                    vec3 param_36 = _9057.direction;\n                    float param_37 = _8967;\n                    float param_38 = _9071;\n                    area = fa_area_layers(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9006.on)\n                {\n                    FaLayers param_39 = _9006;\n                    vec3 param_40 = _8983;\n                    vec3 param_41 = f0;\n                    vec3 param_42 = _8943;\n                    vec3 param_43 = _8895;\n                    vec3 param_44 = _9057.direction;\n                    vec3 param_45 = _9076;\n                    float param_46 = _9065;\n                    float param_47 = _8967;\n                    float param_48 = _9081;\n                    float param_49 = _9086;\n                    float param_50 = _8958;\n                    float param_51 = _8962;\n                    int param_52 = _9041;\n                    lit += (fa_layers_light(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51) * ((fa_light_rgb(param_52) * fa_light_tint) * _9071));\n                }\n                else\n                {\n                    float _9195 = ((_9081 * _9081) * (_8962 - 1.0)) + 1.0;\n                    int param_53 = _9041;\n                    lit += (((_8983 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9086, 5.0))) * (((_8962 / ((3.1415927410125732421875 * _9195) * _9195)) * (0.5 / max(mix((2.0 * _9065) * _8967, _9065 + _8967, _8958), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9065))) * (fa_light_rgb(param_53) * fa_light_tint)) * (_9065 * _9071));\n                }\n            }\n        }\n        FaLayers param_54 = _9006;\n        vec3 param_55 = _8943;\n        vec3 param_56 = _8895;\n        vec3 param_57 = f0;\n        float param_58 = _8954;\n        float param_59 = _9614;\n        lit += fa_layers_ibl(param_54, param_55, param_56, param_57, param_58, param_59);\n        if (_8974 > 0.0)\n        {\n            float _9274;\n            if (_9006.on)\n            {\n                _9274 = _9006.f90;\n            }\n            else\n            {\n                _9274 = 1.0;\n            }\n            float _9282;\n            if (_9006.on)\n            {\n                _9282 = _9006.base_scale;\n            }\n            else\n            {\n                _9282 = 1.0;\n            }\n            Surface param_60 = Surface(_9609, _9610, _9611, _9612, _9613, _9614, _9615, _9616, _9617, _9618, _9619, _9620, _9621, _9622, _9623, _9624, _9625, _9626, _9627, _9628);\n            vec3 param_61 = _8943;\n            vec3 param_62 = _8895;\n            float param_63 = _8954;\n            vec3 param_64 = f0;\n            float param_65 = _9274;\n            float param_66 = _9282;\n            float param_67 = _8974;\n            float param_68 = fa_tr_blend;\n            vec3 _9306 = fa_transmitted(param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68);\n            fa_tr_blend = param_68;\n            lit += _9306;\n        }\n        result = lit;\n    }\n    vec3 _9313 = result;\n    vec3 _9314 = _9313 + _9615;\n    result = _9314;\n    vec3 param_69 = _9314;\n    vec3 param_70 = fa_world_pos;\n    result = fa_shadow_debug(param_69, param_70);\n    bool _9323 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9330;\n    if (!_9323)\n    {\n        _9330 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9330 = _9323;\n    }\n    if (_9330)\n    {\n        vec3 _9339 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9345 = dot(_9339, fa_mesh_fs_params[9].xyz);\n        bool _9349 = fa_mesh_fs_params[9].w > 0.5;\n        float _9350;\n        if (_9349)\n        {\n            _9350 = _9345;\n        }\n        else\n        {\n            _9350 = length(_9339);\n        }\n        float _9362 = _9350 - fa_mesh_fs_params[8].x;\n        if (_9362 > 0.0)\n        {\n            float _9371 = fa_mesh_fs_params[7].w * _9362;\n            float tau = _9371 * _9371;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9387;\n                if (_9349)\n                {\n                    _9387 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9345);\n                }\n                else\n                {\n                    _9387 = fa_mesh_fs_params[0].y;\n                }\n                float _9408 = mix(_9387, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9350, 0.0, 1.0));\n                float _9412 = fa_world_pos.y - _9408;\n                float _9417 = _9408 - fa_mesh_fs_params[8].z;\n                float _9422 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9425 = _9417 <= 0.0;\n                bool _9426 = !_9425;\n                bool _9432;\n                if (_9426)\n                {\n                    _9432 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9432 = _9425;\n                }\n                float _9433;\n                if (_9432)\n                {\n                    _9433 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9433 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9417, 80.0));\n                }\n                bool _9460;\n                if (_9426)\n                {\n                    _9460 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9460 = _9425;\n                }\n                float _9461;\n                if (_9460)\n                {\n                    _9461 = fa_mesh_fs_params[8].y * _9417;\n                }\n                else\n                {\n                    _9461 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9417, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9486 = _9422 <= 0.0;\n                bool _9493;\n                if (!_9486)\n                {\n                    _9493 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9493 = _9486;\n                }\n                float _9494;\n                if (_9493)\n                {\n                    _9494 = fa_mesh_fs_params[8].y * _9422;\n                }\n                else\n                {\n                    _9494 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9422, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9521;\n                if (abs(_9412) < 0.001000000047497451305389404296875)\n                {\n                    _9521 = _9433;\n                }\n                else\n                {\n                    _9521 = (_9494 - _9461) / _9412;\n                }\n                tau += (_9362 * max(_9521, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9557 = 1.0 - fa_tr_blend;\n        result /= vec3(_9557);\n        _9610 *= _9557;\n    }\n    fa_frag_color = vec4(result, _9610);\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_158",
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
            "inst_name": "_205",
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
            "inst_name": "_658",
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
            "inst_name": "_2320",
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
            "inst_name": "_7745",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_vel_params[9];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _125 = (dot(model[0].xyz, _121) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _125, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _125), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _252;\n    if (has_prev)\n    {\n        _252 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _252 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    mat4 _275 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _282 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_uv = param_6.uv;\n    fa_vertex_color = param_6.color;\n    fa_pre_depth = -(_275 * _282).z;\n    fa_pre_r0 = vec3(_275[0].x, _275[1].x, _275[2].x);\n    fa_pre_r1 = vec3(_275[0].y, _275[1].y, _275[2].y);\n    fa_pre_r2 = vec3(_275[0].z, _275[1].z, _275[2].z);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _282;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_252)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_7 = fa_prev_model();\n        vec3 param_8 = position;\n        vec3 param_9 = normal;\n        vec4 param_10 = tangent;\n        vec2 param_11 = texcoord0;\n        vec4 param_12 = color;\n        VertexData param_13 = fa_vertex_data(param_7, param_8, param_9, param_10, param_11, param_12);\n        vertex(param_13);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _282).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_13.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[54];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _212 = fa_linear_to_srgb(param);\n        c = _212;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _221 = fa_srgb_to_linear(param_1);\n            c = _221;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _63;\n    if (i.front_facing)\n    {\n        _63 = i.world_normal;\n    }\n    else\n    {\n        _63 = -i.world_normal;\n    }\n    vec3 _87 = normalize(i.world_tangent.xyz - (_63 * dot(_63, i.world_tangent.xyz)));\n    vec3 _115 = normalize(((_87 * m.x) + ((cross(_63, _87) * i.world_tangent.w) * m.y)) + (_63 * m.z));\n    vec3 _118;\n    if (i.front_facing)\n    {\n        _118 = _115;\n    }\n    else\n    {\n        _118 = -_115;\n    }\n    return _118;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _269 = fa_tex_fix(param_2, param_3);\n    vec4 _876 = base_t;\n    _876.x = _269.x;\n    _876.y = _269.y;\n    _876.z = _269.z;\n    base_t = _876;\n    vec4 _285 = (_876 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _831 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _320 = fa_tex_fix(param_6, param_7);\n        vec3 _324 = (_320 * 2.0) - vec3(1.0);\n        vec2 _329 = _324.xy * fa_mesh_fs_params[6].x;\n        vec3 _884 = _324;\n        _884.x = _329.x;\n        _884.y = _329.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _884;\n        _831 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _360 = fa_tex_fix(param_12, param_13);\n    vec4 _887 = mrt;\n    _887.x = _360.x;\n    _887.y = _360.y;\n    _887.z = _360.z;\n    mrt = _887;\n    vec4 _392 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _392.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _404 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _436 = fa_tex_fix(param_20, param_21);\n    float _836 = fa_mesh_fs_params[20].x;\n    float _837 = fa_mesh_fs_params[20].y;\n    float _840 = fa_mesh_fs_params[20].z;\n    float _839 = fa_mesh_fs_params[21].w;\n    float _842 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _836 *= _404.y;\n            _837 *= _404.z;\n            _839 *= _392.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _840 *= mrt.x;\n            _842 *= mrt.w;\n        }\n    }\n    return Surface(_285.xyz, _285.w, _831, clamp(fa_mesh_fs_params[5].x * _360.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _360.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_404.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _436), _836, _837, fa_mesh_fs_params[21].xyz, _839, _840, fa_mesh_fs_params[20].w, _842, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _726 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _726 = -_726;\n    }\n    vec3 _587 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _726, fa_world_tangent, fa_uv, fa_vertex_color, _587, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _726, fa_world_tangent, fa_uv, fa_vertex_color, _587, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    vec3 _602 = normalize(param_2.normal);\n    vec3 _617 = normalize(vec3(dot(fa_pre_r0, _602), dot(fa_pre_r1, _602), dot(fa_pre_r2, _602)));\n    float _629 = _617.z;\n    vec2 e = _617.xy / vec2((abs(_617.x) + abs(_617.y)) + abs(_629));\n    if (_629 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _673 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _680;\n    if (_673)\n    {\n        _680 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _680 = _673;\n    }\n    if (_680)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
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
            "inst_name": "_68",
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
            "inst_name": "_246",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_142",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_254",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_skin[192];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_prev_pal_tex_fa_prev_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _225 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_225 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_225 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_225 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _137 = cross(model[1].xyz, model[2].xyz);\n    float _141 = (dot(model[0].xyz, _137) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_137 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _141, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _141), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_prev_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _353 = base + (int((joints[i] * 255.0) + 0.5) * 3);\n        int param = _353;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _353 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _353 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _496;\n    if (has_prev)\n    {\n        _496 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _496 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    mat4 _519 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _526 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_uv = param_6.uv;\n    fa_vertex_color = param_6.color;\n    fa_pre_depth = -(_519 * _526).z;\n    fa_pre_r0 = vec3(_519[0].x, _519[1].x, _519[2].x);\n    fa_pre_r1 = vec3(_519[0].y, _519[1].y, _519[2].y);\n    fa_pre_r2 = vec3(_519[0].z, _519[1].z, _519[2].z);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _526;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_496)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_7 = fa_prev_model();\n        vec3 param_8 = position;\n        vec3 param_9 = normal;\n        vec4 param_10 = tangent;\n        vec2 param_11 = texcoord0;\n        vec4 param_12 = color;\n        VertexData param_13 = fa_vertex_data(param_7, param_8, param_9, param_10, param_11, param_12);\n        vertex(param_13);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _526).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_13.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[54];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _212 = fa_linear_to_srgb(param);\n        c = _212;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _221 = fa_srgb_to_linear(param_1);\n            c = _221;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _63;\n    if (i.front_facing)\n    {\n        _63 = i.world_normal;\n    }\n    else\n    {\n        _63 = -i.world_normal;\n    }\n    vec3 _87 = normalize(i.world_tangent.xyz - (_63 * dot(_63, i.world_tangent.xyz)));\n    vec3 _115 = normalize(((_87 * m.x) + ((cross(_63, _87) * i.world_tangent.w) * m.y)) + (_63 * m.z));\n    vec3 _118;\n    if (i.front_facing)\n    {\n        _118 = _115;\n    }\n    else\n    {\n        _118 = -_115;\n    }\n    return _118;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _269 = fa_tex_fix(param_2, param_3);\n    vec4 _876 = base_t;\n    _876.x = _269.x;\n    _876.y = _269.y;\n    _876.z = _269.z;\n    base_t = _876;\n    vec4 _285 = (_876 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _831 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _320 = fa_tex_fix(param_6, param_7);\n        vec3 _324 = (_320 * 2.0) - vec3(1.0);\n        vec2 _329 = _324.xy * fa_mesh_fs_params[6].x;\n        vec3 _884 = _324;\n        _884.x = _329.x;\n        _884.y = _329.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _884;\n        _831 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _360 = fa_tex_fix(param_12, param_13);\n    vec4 _887 = mrt;\n    _887.x = _360.x;\n    _887.y = _360.y;\n    _887.z = _360.z;\n    mrt = _887;\n    vec4 _392 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _392.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _404 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _436 = fa_tex_fix(param_20, param_21);\n    float _836 = fa_mesh_fs_params[20].x;\n    float _837 = fa_mesh_fs_params[20].y;\n    float _840 = fa_mesh_fs_params[20].z;\n    float _839 = fa_mesh_fs_params[21].w;\n    float _842 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _836 *= _404.y;\n            _837 *= _404.z;\n            _839 *= _392.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _840 *= mrt.x;\n            _842 *= mrt.w;\n        }\n    }\n    return Surface(_285.xyz, _285.w, _831, clamp(fa_mesh_fs_params[5].x * _360.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _360.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_404.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _436), _836, _837, fa_mesh_fs_params[21].xyz, _839, _840, fa_mesh_fs_params[20].w, _842, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _726 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _726 = -_726;\n    }\n    vec3 _587 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _726, fa_world_tangent, fa_uv, fa_vertex_color, _587, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _726, fa_world_tangent, fa_uv, fa_vertex_color, _587, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    vec3 _602 = normalize(param_2.normal);\n    vec3 _617 = normalize(vec3(dot(fa_pre_r0, _602), dot(fa_pre_r1, _602), dot(fa_pre_r2, _602)));\n    float _629 = _617.z;\n    vec2 e = _617.xy / vec2((abs(_617.x) + abs(_617.y)) + abs(_629));\n    if (_629 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _673 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _680;\n    if (_673)\n    {\n        _680 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _680 = _673;\n    }\n    if (_680)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 15,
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
            "inst_name": "_85",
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
            "inst_name": "_234",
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
            "inst_name": "_491",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_142",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_254",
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
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _85 = cross(model[1].xyz, model[2].xyz);\n    float _91 = (dot(model[0].xyz, _85) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_85 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _91, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _91), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
      "fs": "#version 430\n\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid main()\n{\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 5,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_144",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 11,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          }
        ]
      }
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_skin[192];\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nfloat raise;\nvec4 tint;\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _187 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_187 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_187 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_187 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _90 = cross(model[1].xyz, model[2].xyz);\n    float _96 = (dot(model[0].xyz, _90) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_90 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _96, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _96), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    fa_inst_begin();\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    VertexData param_8 = fa_vertex_data(param_2, param_3, param_4, param_5, param_6, param_7);\n    vertex(param_8);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_8.world_pos, 1.0);\n}\n\n",
      "fs": "#version 430\n\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid main()\n{\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_weights"
          },
          {
            "slot": 7,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 8,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_149",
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
            "inst_name": "_196",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 192,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          }
        ]
      }
    }
  }
}
