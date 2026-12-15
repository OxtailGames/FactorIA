{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "4735049bb062cda108f407d64039113bcbd435494fd20e9ba698d3ddf76d1f42",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "vertexAttributes": [
    "color1",
    "uv1"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _207 = (dot(model[0].xyz, _203) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _207, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _207), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _290 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _450 = _290.uv;\n    VertexData param_6 = _290;\n    vertex(param_6);\n    _450 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _323 = fa_retro_snap(param_7);\n    vec2 param_8 = _450;\n    vec4 param_9 = _323;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _323;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3((fa_attr_uv1 * fa_mesh_vs_params[10].xy) + fa_mesh_vs_params[10].zw, float(fa_mesh_vs_params[10].x > 0.0));\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4980[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[62];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8124;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8124 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8124 = uv;\n    }\n    return _8124;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1646 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1653;\n    if (!_1646)\n    {\n        _1653 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1653 = _1646;\n    }\n    bool _1661;\n    if (!_1653)\n    {\n        _1661 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1661 = _1653;\n    }\n    bool _1668;\n    if (!_1661)\n    {\n        _1668 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1668 = _1661;\n    }\n    bool _1675;\n    if (!_1668)\n    {\n        _1675 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1675 = _1668;\n    }\n    if (_1675)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1685 = vec4(world_pos, 1.0);\n    float _1691 = dot(fa_mesh_fs_params[16], _1685);\n    if (!(_1691 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1713 = vec2(dot(fa_mesh_fs_params[14], _1685), dot(fa_mesh_fs_params[15], _1685)) / vec2(_1691);\n    int _1717 = int(fa_mesh_fs_params[18].x);\n    int _1721 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1721) + clamp(int(floor(((_1713.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1721 - 1)) * _1717)) + clamp(int(floor(((_1713.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1717 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1797 = fa_cluster_texel(param);\n    return ivec2(int(_1797.x), int(_1797.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6909 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6912 = fwidth(_6909);\n    bool _6915 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6922;\n    if (!_6915)\n    {\n        _6922 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6922 = _6915;\n    }\n    if (_6922)\n    {\n        fa_rt_slope = min(1.5 * _6912, 0.100000001490116119384765625 * _6909);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6938 = fa_cluster_lookup(param);\n    fa_cl_slot = _6938.x;\n    fa_cl_local = _6938.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8108 = fa_linear_to_srgb(param);\n        c = _8108;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8116 = fa_srgb_to_linear(param_1);\n            c = _8116;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _591;\n    if (i.front_facing)\n    {\n        _591 = i.world_normal;\n    }\n    else\n    {\n        _591 = -i.world_normal;\n    }\n    vec3 _615 = normalize(i.world_tangent.xyz - (_591 * dot(_591, i.world_tangent.xyz)));\n    vec3 _642 = normalize(((_615 * m.x) + ((cross(_591, _615) * i.world_tangent.w) * m.y)) + (_591 * m.z));\n    vec3 _645;\n    if (i.front_facing)\n    {\n        _645 = _642;\n    }\n    else\n    {\n        _645 = -_642;\n    }\n    return _645;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8256 = fa_tex_fix(param_2, param_3);\n    vec4 _11525 = base_t;\n    _11525.x = _8256.x;\n    _11525.y = _8256.y;\n    _11525.z = _8256.z;\n    base_t = _11525;\n    vec4 _8270 = (_11525 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11252 = i.world_normal;\n    vec2 _11275 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8305 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8305 * 2.0) - vec3(1.0);\n        bool _8312 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8319;\n        if (_8312)\n        {\n            _8319 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8319 = _8312;\n        }\n        if (_8319)\n        {\n            _11275 = m.xy;\n        }\n        else\n        {\n            vec3 _8328 = m;\n            vec2 _8330 = _8328.xy * fa_mesh_fs_params[6].x;\n            vec3 _11533 = _8328;\n            _11533.x = _8330.x;\n            _11533.y = _8330.y;\n            m = _11533;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11533;\n            _11252 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8360 = fa_tex_fix(param_12, param_13);\n    vec4 _11536 = mrt;\n    _11536.x = _8360.x;\n    _11536.y = _8360.y;\n    _11536.z = _8360.z;\n    mrt = _11536;\n    vec4 _8390 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8390.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8401 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8433 = fa_tex_fix(param_20, param_21);\n    float _11257 = fa_mesh_fs_params[20].x;\n    float _11258 = fa_mesh_fs_params[20].y;\n    float _11261 = fa_mesh_fs_params[20].z;\n    float _11260 = fa_mesh_fs_params[21].w;\n    float _11263 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11257 *= _8401.y;\n            _11258 *= _8401.z;\n            _11260 *= _8390.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11261 *= mrt.x;\n            _11263 *= mrt.w;\n        }\n    }\n    return Surface(_8270.xyz, _8270.w, _11252, clamp(fa_mesh_fs_params[5].x * _8360.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8360.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8401.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8433), _11257, _11258, fa_mesh_fs_params[21].xyz, _11260, _11261, fa_mesh_fs_params[20].w, _11263, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11275);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1877 = rect.zw - rect.xy;\n    vec2 _1881 = _1877 * atlas;\n    vec2 _1885 = ddx * _1881;\n    vec2 _1889 = ddy * _1881;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1877), clamp(0.5 * log2(max(max(dot(_1885, _1885), dot(_1889, _1889)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1922 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1929;\n    if (!_1922)\n    {\n        _1929 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1929 = _1922;\n    }\n    if (_1929)\n    {\n        return;\n    }\n    vec3 _1935 = dFdx(world_pos);\n    vec3 _1938 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1942 = fa_cluster_texel(param);\n    int _1946 = int(_1942.w);\n    if (_1946 < 1)\n    {\n        return;\n    }\n    int _1956 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1956;\n    vec4 _1960 = fa_light_texel(param_1);\n    vec2 _1963 = _1960.yz;\n    int _1967 = int(_1960.w);\n    int param_2 = _1956 + 1;\n    vec4 _1972 = fa_light_texel(param_2);\n    float _1973 = _1972.x;\n    int _1979 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1983 = int(_1942.z);\n    vec3 _2248;\n    for (int k = 0; k < _1946; k++)\n    {\n        int _1996 = _1983 + k;\n        int param_3 = _1967 + (_1996 >> 2);\n        int _2013 = (_1956 + 2) + (int(fa_light_texel(param_3)[_1996 & 3]) * 7);\n        int param_4 = _2013 + 6;\n        vec4 _2018 = fa_light_texel(param_4);\n        if (((int(_2018.w + 0.5) >> _1979) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2013;\n        vec4 _2033 = fa_light_texel(param_5);\n        int param_6 = _2013 + 1;\n        vec4 _2038 = fa_light_texel(param_6);\n        int param_7 = _2013 + 2;\n        vec4 _2043 = fa_light_texel(param_7);\n        vec3 _2046 = _2033.xyz;\n        float _2051 = dot(_2046, world_pos) + _2033.w;\n        vec3 _2053 = _2038.xyz;\n        float _2058 = dot(_2053, world_pos) + _2038.w;\n        vec3 _2060 = _2043.xyz;\n        float _2065 = dot(_2060, world_pos) + _2043.w;\n        bool _2070 = abs(_2051) > 0.5;\n        bool _2078;\n        if (!_2070)\n        {\n            _2078 = abs(_2058) > 0.5;\n        }\n        else\n        {\n            _2078 = _2070;\n        }\n        bool _2086;\n        if (!_2078)\n        {\n            _2086 = abs(_2065) > 0.5;\n        }\n        else\n        {\n            _2086 = _2078;\n        }\n        if (_2086)\n        {\n            continue;\n        }\n        float _2101 = clamp(dot(geo_normal, normalize(_2060)) * _2018.z, 0.0, 1.0);\n        if (_2101 <= 0.0)\n        {\n            continue;\n        }\n        float _2121 = (clamp((0.5 - abs(_2065)) * 10.0, 0.0, 1.0) * _2101) * _2018.x;\n        vec2 _2129 = vec2(_2051 + 0.5, 0.5 - _2058);\n        vec2 _2139 = vec2(dot(_2046, _1935), dot(_2053, _1935));\n        vec2 _2149 = vec2(dot(_2046, _1938), dot(_2053, _1938));\n        int param_8 = _2013 + 5;\n        vec4 _2154 = fa_light_texel(param_8);\n        int param_9 = _2013 + 3;\n        vec4 _2159 = fa_light_texel(param_9);\n        int param_10 = _2013 + 4;\n        vec4 _2164 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2154.xyz;\n        bool _2174 = _2159.z > _2159.x;\n        if (_2174)\n        {\n            vec4 param_11 = _2159;\n            vec2 param_12 = _2129;\n            vec2 param_13 = _1963;\n            vec2 param_14 = _2139;\n            vec2 param_15 = _2149;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1973 > 0.5) && (_1973 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2200 = fa_dc_to_linear(param_16);\n                vec4 _11352 = tx;\n                _11352.x = _2200.x;\n                _11352.y = _2200.y;\n                _11352.z = _2200.z;\n                tx = _11352;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2121 * tex_a) * _2154.w, 0.0, 1.0)));\n        if (_2164.z > _2164.x)\n        {\n            vec4 param_17 = _2164;\n            vec2 param_18 = _2129;\n            vec2 param_19 = _1963;\n            vec2 param_20 = _2139;\n            vec2 param_21 = _2149;\n            vec4 _2244 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1973 > 1.5)\n            {\n                vec3 param_22 = _2244.xyz;\n                vec3 _2254 = fa_dc_to_srgb(param_22);\n                _2248 = _2254;\n            }\n            else\n            {\n                _2248 = _2244.xyz;\n            }\n            vec3 _2263 = (_2248 * 2.0) - vec3(1.0);\n            vec2 _2268 = _2263.xy * _2018.y;\n            vec3 _2290 = (normalize(_2046) * _2268.x) + (normalize(_2053) * _2268.y);\n            vec3 _2293 = normalize(normal);\n            normal = normalize(mix(_2293, normalize((_2293 * max(_2263.z, 0.0500000007450580596923828125)) + (_2290 - (_2293 * dot(_2293, _2290)))), vec3(clamp(_2121 * (_2174 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8762 = ix < org.x;\n    bool _8771;\n    if (!_8762)\n    {\n        _8771 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8771 = _8762;\n    }\n    bool _8779;\n    if (!_8771)\n    {\n        _8779 = iz < org.y;\n    }\n    else\n    {\n        _8779 = _8771;\n    }\n    bool _8788;\n    if (!_8779)\n    {\n        _8788 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8788 = _8779;\n    }\n    if (_8788)\n    {\n        return 0.0;\n    }\n    int _8798 = ((ix & 31) * 32) + (iz & 31);\n    int _8803 = base + (_8798 >> 2);\n    vec4 _8814 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8803 & 1023, _8803 >> 10), 0);\n    int _8817 = _8798 & 3;\n    float _8821;\n    if (_8817 == 0)\n    {\n        _8821 = _8814.x;\n    }\n    else\n    {\n        float _8829;\n        if (_8817 == 1)\n        {\n            _8829 = _8814.y;\n        }\n        else\n        {\n            float _8837;\n            if (_8817 == 2)\n            {\n                _8837 = _8814.z;\n            }\n            else\n            {\n                _8837 = _8814.w;\n            }\n            _8829 = _8837;\n        }\n        _8821 = _8829;\n    }\n    return float(y < (_8821 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[60].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8867 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8872 = _8867.xz - vec2(0.5);\n    vec2 _8875 = floor(_8872);\n    vec2 _8879 = _8872 - _8875;\n    int _8883 = int(_8875.x);\n    int _8887 = int(_8875.y);\n    int _8891 = int(fa_mesh_fs_params[60].x);\n    ivec2 _8899 = ivec2(int(fa_mesh_fs_params[60].y), int(fa_mesh_fs_params[60].z));\n    int param = _8883;\n    int param_1 = _8887;\n    float _8907 = _8867.y;\n    float param_2 = _8907;\n    int param_3 = _8891;\n    ivec2 param_4 = _8899;\n    int _8915 = _8883 + 1;\n    int param_5 = _8915;\n    int param_6 = _8887;\n    float param_7 = _8907;\n    int param_8 = _8891;\n    ivec2 param_9 = _8899;\n    int _8929 = _8887 + 1;\n    int param_10 = _8883;\n    int param_11 = _8929;\n    float param_12 = _8907;\n    int param_13 = _8891;\n    ivec2 param_14 = _8899;\n    int param_15 = _8915;\n    int param_16 = _8929;\n    float param_17 = _8907;\n    int param_18 = _8891;\n    ivec2 param_19 = _8899;\n    float _8959 = _8879.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8959), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8959), _8879.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[61].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8549 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8559 = _8549 + vec3(dot(_8549, _8549.yzx + vec3(33.3300018310546875)));\n    return fract((_8559.x + _8559.y) * _8559.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8573 = floor(p);\n    vec2 _8576 = fract(p);\n    vec2 _8584 = (_8576 * _8576) * (vec2(3.0) - (_8576 * 2.0));\n    vec2 _8589 = mod(_8573, vec2(period));\n    vec2 _8596 = mod(_8573 + vec2(1.0), vec2(period));\n    vec2 param = _8589;\n    vec2 param_1 = vec2(_8596.x, _8589.y);\n    float _8608 = _8584.x;\n    vec2 param_2 = vec2(_8589.x, _8596.y);\n    vec2 param_3 = _8596;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8608), mix(fa_hash21(param_2), fa_hash21(param_3), _8608), _8584.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8651 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8651 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8659 = xz * 3.0;\n    vec2 _8665 = mod(floor(_8659), vec2(3840.0));\n    vec2 param = _8665 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8683 = fract(_8659) - vec2(0.5);\n    vec2 param_1 = _8665 + vec2(3.0);\n    vec2 param_2 = _8665 + vec2(29.0);\n    vec2 _8701 = _8683 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8665 + vec2(17.0);\n    float _8713 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8716 = length(_8701);\n    float _8721 = _8716 - (_8713 * 0.3499999940395355224609375);\n    return (_8701 / vec2(max(_8716, 9.9999997473787516355514526367188e-05))) * ((sin(_8721 * 70.0) * (((1.0 - _8713) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8721)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8683.x), abs(_8683.y))))) * _8651);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8975 = clamp(fa_mesh_fs_params[58].x, 0.0, 1.0);\n    float wet = _8975;\n    float _8979 = clamp(fa_mesh_fs_params[58].y, 0.0, 1.0);\n    float snow = _8979;\n    float _8983 = clamp(fa_mesh_fs_params[58].w, 0.0, 1.0);\n    float pud = _8983;\n    if (((_8975 <= 0.0) && (_8979 <= 0.0)) && (_8983 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9001 = 1.0 - fa_shelter(param);\n    float _9003 = wet;\n    float _9004 = _9003 * _9001;\n    wet = _9004;\n    float _9006 = snow;\n    float _9007 = _9006 * _9001;\n    snow = _9007;\n    float _9009 = pud;\n    float _9010 = _9009 * _9001;\n    pud = _9010;\n    if (((_9004 <= 0.0) && (_9007 <= 0.0)) && (_9010 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9025 = s.normal;\n    float _9029 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9025).y);\n    float _9032 = s.metallic;\n    float _9034 = 1.0 - clamp(_9032, 0.0, 1.0);\n    float _9038 = 1.0 - _9029;\n    float _9039 = wet * _9038;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9039) * _9034));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9039);\n    float _9062 = (0.300000011920928955078125 * _9039) * _9034;\n    if (_9062 > s.clearcoat)\n    {\n        s.clearcoat = _9062;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9075;\n    if (pud > 0.0)\n    {\n        _9075 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9075 = 0.0;\n    }\n    if (_9075 > 0.0)\n    {\n        vec2 _9093 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9093 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9093 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9126 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9075) * _9038;\n        if (_9126 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9126));\n            float _9141 = clamp(fa_mesh_fs_params[59].x, 0.0, 1.0);\n            if (_9141 > 0.0)\n            {\n                vec2 param_5 = _9093;\n                float param_6 = _9141;\n                float param_7 = fa_footprint;\n                vec2 _9153 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9153.x, 0.0, _9153.y) * _9126);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9126));\n            s.metallic *= (1.0 - _9126);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9126);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9126);\n            s.clearcoat = max(s.clearcoat, _9126);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9029 * 0.949999988079071044921875));\n    s.metallic *= _9038;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9029);\n    s.clearcoat *= _9038;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4905 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4913 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4916 = int(_4905);\n    int _4919 = int(_4913);\n    float _4929 = _4913 - float(_4919);\n    int _4984 = (_4916 * 9) + _4919;\n    int _5004 = ((_4916 + 1) * 9) + _4919;\n    return mix(mix(_4980[_4984], _4980[_4984 + 1], _4929), mix(_4980[_5004], _4980[_5004 + 1], _4929), _4905 - float(_4916));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11161 = false;\n    float _11162 = 1.0;\n    float _11163 = 1.0;\n    float _11164 = 1.0;\n    float _11165 = 0.0;\n    float _11166 = 0.0;\n    float _11167 = 0.0;\n    float _11168 = 0.0;\n    float _11170 = 1.0;\n    bool _11171 = false;\n    vec3 _11172 = vec3(0.0);\n    float _11173 = 1.0;\n    float _11174 = 1.0;\n    float _11175 = 1.0;\n    float _11176 = 0.0;\n    float _11177 = 0.0;\n    vec3 _11178 = vec3(1.0, 0.0, 0.0);\n    vec3 _11179 = vec3(0.0, 0.0, 1.0);\n    float _11180 = 1.0;\n    float _11181 = 1.0;\n    bool _11182 = false;\n    float _11183 = 0.0;\n    vec3 _11184 = vec3(1.0, 0.0, 0.0);\n    float _11185 = 0.0;\n    float _11186 = 0.0;\n    vec3 _11187 = vec3(1.0);\n    float _11188 = 0.0;\n    float _5064 = clamp(s.specular, 0.0, 1.0);\n    float _5068 = clamp(s.ior, 1.0, 3.0);\n    bool _5073 = (_5064 != 1.0) || (_5068 != 1.5);\n    bool _5082;\n    if (!_5073)\n    {\n        _5082 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5082 = _5073;\n    }\n    if (_5082)\n    {\n        float _5090 = (_5068 - 1.0) / (_5068 + 1.0);\n        f0 = mix(min(vec3(_5090 * _5090) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5064, s.albedo, vec3(metallic));\n        _11162 = mix(_5064, 1.0, metallic);\n        _11161 = true;\n    }\n    float _5117 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5117 > 0.0)\n    {\n        float _5125 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11165 = _5117;\n        _11166 = _5125;\n        float _5132 = _5125 * _5125;\n        _11167 = _5132;\n        _11168 = _5132 * _5132;\n        float _5144 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11170 = _5144;\n        _11163 = 1.0 - (_5117 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5144, 0.0, 1.0), 5.0))));\n        _11161 = true;\n    }\n    vec3 _5163 = max(s.sheen_color, vec3(0.0));\n    float _5172 = max(_5163.x, max(_5163.y, _5163.z));\n    if (_5172 > 0.0)\n    {\n        float _5180 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11171 = true;\n        _11172 = _5163;\n        _11173 = _5180;\n        _11174 = _5180 * _5180;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5180;\n        float _5197 = fa_sheen_albedo(param, param_1);\n        _11176 = _5197;\n        _11175 = 1.0 - min(_5172 * _5197, 1.0);\n        _11161 = true;\n    }\n    _11164 = _11163 * _11175;\n    float _5216 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5216 != 0.0)\n    {\n        vec3 _5231 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5231;\n        if (dot(_5231, _5231) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5243 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5243.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5243.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5243.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5247 = t;\n        vec3 _5248 = normalize(_5247);\n        t = _5248;\n        vec3 _5273 = normalize((_5248 * cos(s.anisotropy_rotation)) + ((cross(n, _5248) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11178 = _5273;\n        _11179 = cross(n, _5273);\n        float _5283 = roughness * roughness;\n        float _5289 = mix(_5283, 1.0, _5216 * _5216);\n        bool _5291 = _5216 > 0.0;\n        _11180 = _5291 ? _5289 : _5283;\n        _11181 = _5291 ? _5283 : _5289;\n        _11177 = _5216;\n        _11161 = true;\n    }\n    float _5308 = clamp(s.hair, 0.0, 1.0);\n    if (_5308 > 0.0)\n    {\n        vec3 _5323 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5323;\n        if (dot(_5323, _5323) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5334 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5334.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5334.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5334.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5338 = t_1;\n        vec3 _5339 = normalize(_5338);\n        t_1 = _5339;\n        vec3 _5348 = cross(n, _5339) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11184 = normalize((t_1 * s.hair_flow.x) + (_5348 * s.hair_flow.y));\n        }\n        else\n        {\n            _11184 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5348 * sin(s.anisotropy_rotation)));\n        }\n        _11182 = true;\n        _11183 = _5308;\n        _11185 = clamp(s.hair_shift, -1.0, 1.0);\n        _11186 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11187 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11188 = clamp(s.hair_wrap, 0.0, 1.0) * _5308;\n        _11161 = true;\n    }\n    return FaLayers(_11161, _11162, _11163, _11164, _11165, _11166, _11167, _11168, i.world_normal, _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4060 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4060;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[58].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4716 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4721 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4716 > 0.0005000000237487256526947021484375)\n    {\n        if (_4721)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4716;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4716;\n        }\n    }\n    bool _4772 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4772)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4803 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4803)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4721 || _4772) || _4803)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4080 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4083 = _4080.x;\n    float _4085 = _4080.z;\n    vec2 e = vec2(_4083, _4085);\n    if (_4080.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4085)) * ((_4083 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4083)) * ((_4085 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9242 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9247 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9252 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9257 = fa_light_texel(param_3);\n    bool _9260 = _9257.z < 0.5;\n    bool _9268;\n    if (!_9260)\n    {\n        _9268 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9268 = _9260;\n    }\n    if (_9268)\n    {\n        return vec3(0.0);\n    }\n    float _9275 = max(_9242.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9278 = _9247.xyz;\n    vec3 _9282 = _9242.xyz;\n    vec3 _9286 = (fa_world_pos - _9282) / vec3(_9275);\n    vec3 _9295 = min(_9286 + vec3(0.5), (_9278 - vec3(0.5)) - _9286);\n    float _9304 = min(_9295.x, min(_9295.y, _9295.z));\n    if (!(_9304 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9319 = _9278 - vec3(1.0);\n    vec3 _9320 = clamp(_9286, vec3(0.0), _9319);\n    vec3 _9328 = min(floor(_9320), max(_9278 - vec3(2.0), vec3(0.0)));\n    vec3 _9332 = _9320 - _9328;\n    vec3 _9343 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9275));\n    int _9348 = int(_9252.y + 0.5);\n    float _9353 = 0.3257350027561187744140625 * n.y;\n    float _9357 = 0.3257350027561187744140625 * n.z;\n    float _9361 = 0.3257350027561187744140625 * n.x;\n    float _9368 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9375 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9384 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9391 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9404 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9411 = 8 + int(_9257.w);\n    float _9438;\n    float _9451;\n    float _9465;\n    for (int k = 0; k < _9411; k++)\n    {\n        float _9424 = float(k & 1);\n        float _9428 = float((k >> 1) & 1);\n        float _9432 = float((k >> 2) & 1);\n        if (_9424 > 0.5)\n        {\n            _9438 = _9332.x;\n        }\n        else\n        {\n            _9438 = 1.0 - _9332.x;\n        }\n        if (_9428 > 0.5)\n        {\n            _9451 = _9332.y;\n        }\n        else\n        {\n            _9451 = 1.0 - _9332.y;\n        }\n        if (_9432 > 0.5)\n        {\n            _9465 = _9332.z;\n        }\n        else\n        {\n            _9465 = 1.0 - _9332.z;\n        }\n        float _9475 = (_9438 * _9451) * _9465;\n        if (!(_9475 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9488 = min(_9328 + vec3(_9424, _9428, _9432), _9319);\n        int _9508 = int(((_9252.x + _9488.x) + (_9247.x * (_9488.y + (_9247.y * _9488.z)))) + 0.5);\n        vec2 _9523 = vec2(float(_9508 % _9348) * 10.0, 1024.0 + (float(_9508 / _9348) * 11.0));\n        vec2 param_4 = _9523 + vec2(9.5, 10.5);\n        vec4 _9531 = fa_gi_fetch(param_4);\n        bool _9534 = _9531.y < 0.5;\n        bool _9543;\n        if (!_9534)\n        {\n            _9543 = _9531.x > _9257.y;\n        }\n        else\n        {\n            _9543 = _9534;\n        }\n        if (_9543)\n        {\n            continue;\n        }\n        vec3 _9555 = _9343 - (_9282 + (_9488 * _9275));\n        float _9558 = length(_9555);\n        vec3 _9564 = _9555 / vec3(max(_9558, 9.9999997473787516355514526367188e-05));\n        float _9574 = max(9.9999997473787516355514526367188e-05, (dot(-_9564, n) + 1.0) * 0.5);\n        float w = _9475 * (_9574 * _9574);\n        vec3 param_5 = _9564;\n        vec2 param_6 = (_9523 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9593 = fa_gi_fetch(param_6);\n        float _9600 = _9558 / max(_9252.z, 9.9999997473787516355514526367188e-05);\n        float _9603 = _9593.x;\n        if (_9600 > _9603)\n        {\n            float _9616 = max(_9593.y - (_9603 * _9603), 0.0);\n            float _9621 = _9600 - _9603;\n            float _9630 = _9616 / max(_9616 + (_9621 * _9621), 9.9999999600419720025001879548654e-13);\n            w *= ((_9630 * _9630) * _9630);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9523 + vec2(0.5, 10.5);\n        vec2 param_8 = _9523 + vec2(1.5, 10.5);\n        vec2 param_9 = _9523 + vec2(2.5, 10.5);\n        vec2 param_10 = _9523 + vec2(3.5, 10.5);\n        vec2 param_11 = _9523 + vec2(4.5, 10.5);\n        vec2 param_12 = _9523 + vec2(5.5, 10.5);\n        vec2 param_13 = _9523 + vec2(6.5, 10.5);\n        vec2 param_14 = _9523 + vec2(7.5, 10.5);\n        vec2 param_15 = _9523 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9353)) + (fa_gi_fetch(param_9).xyz * _9357)) + (fa_gi_fetch(param_10).xyz * _9361)) + (fa_gi_fetch(param_11).xyz * _9368)) + (fa_gi_fetch(param_12).xyz * _9375)) + (fa_gi_fetch(param_13).xyz * _9384)) + (fa_gi_fetch(param_14).xyz * _9391)) + (fa_gi_fetch(param_15).xyz * _9404)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9304 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9754;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9754 = _9257.x;\n    }\n    else\n    {\n        _9754 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9252.w * _9754);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9778 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9783 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9788 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9788) && (k < 8); k++)\n    {\n        int param = _9783 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9778;\n        vec3 _9813 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9818 = param_3 * left;\n        acc += (_9813 * _9818);\n        left -= _9818;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9847 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9847;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9889 = vec4(fa_world_pos, 1.0);\n        vec2 _9908 = vec2(dot(fa_mesh_fs_params[26], _9889), dot(fa_mesh_fs_params[27], _9889)) / vec2(max(dot(fa_mesh_fs_params[28], _9889), 9.9999997473787516355514526367188e-05));\n        float _9917;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9917 = (_9908.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9917 = 0.5 - (_9908.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9908.x * 0.5) + 0.5, _9917) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6879;\n    if (fa_lm.z > 0.5)\n    {\n        _6879 = 0.0;\n    }\n    else\n    {\n        _6879 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6890 = _6879 < 1.0;\n    bool _6896;\n    if (_6890)\n    {\n        int param = li;\n        _6896 = fa_light_baked(param);\n    }\n    else\n    {\n        _6896 = _6890;\n    }\n    return _6896 ? _6879 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _895 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _908 = (c - (ru * hx)) - p;\n        vec3 _914 = ru * (2.0 * hx);\n        float _920 = max(dot(_914, _914), 9.9999999392252902907785028219223e-09);\n        float _924 = dot(_908, _914);\n        float t = clamp((-_924) / _920, 0.0, 1.0);\n        if (_895)\n        {\n            float _939 = dot(r, _914);\n            float _945 = _920 - (_939 * _939);\n            if (abs(_945) > (9.9999997473787516355514526367188e-06 * _920))\n            {\n                t = clamp(((dot(r, _908) * _939) - _924) / _945, 0.0, 1.0);\n            }\n        }\n        return (p + _908) + (_914 * t);\n    }\n    vec3 q = p;\n    float _977 = dot(r, axis);\n    bool _985;\n    if (_895)\n    {\n        _985 = abs(_977) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _985 = _895;\n    }\n    if (_985)\n    {\n        float _995 = dot(c - p, axis) / _977;\n        if (_995 > 0.0)\n        {\n            q = p + (r * _995);\n        }\n    }\n    vec3 _1008 = q - c;\n    vec2 xy = vec2(dot(_1008, ru), dot(_1008, uu));\n    if (shape > 0.5)\n    {\n        float _1023 = length(xy);\n        if (_1023 > hx)\n        {\n            xy *= (hx / _1023);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _657 = abs(d);\n    float _659 = _657.x;\n    float _661 = _657.y;\n    bool _662 = _659 >= _661;\n    bool _670;\n    if (_662)\n    {\n        _670 = _659 >= _657.z;\n    }\n    else\n    {\n        _670 = _662;\n    }\n    int _671;\n    if (_670)\n    {\n        _671 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _685;\n        if (_661 >= _657.z)\n        {\n            _685 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _685 = (d.z > 0.0) ? 4 : 5;\n        }\n        _671 = _685;\n    }\n    return _671;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _815 = dot(d, right);\n    float _819 = dot(d, up);\n    float _830;\n    if (((_815 * _815) + (_819 * _819)) > 1.0000000133514319600180897396058e-10)\n    {\n        _830 = atan(_819, _815) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _830 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_830 - floor(_830)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1061 = fa_light_base(param);\n    bool _1065 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1061;\n    vec4 _1069 = fa_light_texel(param_1);\n    int param_2 = _1061 + 1;\n    vec4 _1074 = fa_light_texel(param_2);\n    float _1077 = _1074.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1089 = _1065 && (_1077 > 2.5);\n    fa_light_is_area = _1089;\n    bool _1091 = _1077 < 0.5;\n    vec3 l;\n    if (_1091)\n    {\n        l = normalize(_1069.xyz);\n        if (_1065)\n        {\n            int param_3 = _1061 + 6;\n            vec4 _1105 = fa_light_texel(param_3);\n            if (_1105.z > 0.5)\n            {\n                int param_4 = _1061 + 4;\n                vec4 _1115 = fa_light_texel(param_4);\n                int param_5 = _1061 + 5;\n                vec4 _1120 = fa_light_texel(param_5);\n                vec2 param_6 = _1105.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1115.xyz) * _1115.w, (-dot(world_pos, _1120.xyz)) * _1120.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1150 = _1069.xyz;\n        vec3 _1152 = _1150 - world_pos;\n        vec3 to_light = _1152;\n        float _1155 = length(_1152);\n        float reach = _1155;\n        bool front = true;\n        if (_1089)\n        {\n            int param_8 = _1061 + 7;\n            reach = max(_1155 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1061 + 4;\n            vec4 _1179 = fa_light_texel(param_9);\n            int param_10 = _1061 + 5;\n            vec4 _1184 = fa_light_texel(param_10);\n            int param_11 = _1061 + 6;\n            vec4 _1189 = fa_light_texel(param_11);\n            float _1190 = _1189.w;\n            int param_12 = _1061 + 2;\n            vec3 _1197 = normalize(fa_light_texel(param_12).xyz);\n            bool _1199 = _1190 > 1.5;\n            bool _1207;\n            if (!_1199)\n            {\n                _1207 = dot(_1197, to_light) < 0.0;\n            }\n            else\n            {\n                _1207 = _1199;\n            }\n            front = _1207;\n            vec3 r = vec3(0.0);\n            vec3 _1216 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1220 = dot(n, n) > 0.5;\n            bool _1228;\n            if (_1220)\n            {\n                _1228 = dot(_1216, _1216) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1228 = _1220;\n            }\n            if (_1228)\n            {\n                r = reflect(-normalize(_1216), normalize(n));\n            }\n            vec3 param_13 = _1150;\n            vec3 param_14 = _1197;\n            vec3 param_15 = _1179.xyz;\n            vec3 param_16 = _1184.xyz;\n            float param_17 = _1179.w;\n            float param_18 = _1184.w;\n            float param_19 = _1190;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1264 = length(to_light);\n        dist = _1264;\n        l = to_light / vec3(max(_1264, 9.9999997473787516355514526367188e-05));\n        float _1278 = reach / max(_1069.w, 0.001000000047497451305389404296875);\n        float _1284 = clamp(1.0 - (_1278 * _1278), 0.0, 1.0);\n        float _1286;\n        if (front)\n        {\n            _1286 = _1284 * _1284;\n        }\n        else\n        {\n            _1286 = 0.0;\n        }\n        atten = _1286;\n        bool _1297 = _1077 < 2.5;\n        if ((_1077 > 1.5) && _1297)\n        {\n            int param_22 = _1061 + 2;\n            vec4 _1305 = fa_light_texel(param_22);\n            float _1315 = _1305.w;\n            int param_23 = _1061 + 3;\n            vec4 _1320 = fa_light_texel(param_23);\n            float _1321 = _1320.x;\n            float cos_inner = _1321;\n            if (_1321 > 1.5)\n            {\n                cos_inner = mix(_1315, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1315, cos_inner, dot(-l, normalize(_1305.xyz)));\n        }\n        if (_1065 && (_1077 < 1.5))\n        {\n            int param_24 = _1061 + 6;\n            vec4 _1345 = fa_light_texel(param_24);\n            if (_1345.z > 0.5)\n            {\n                vec3 _1353 = -to_light;\n                int param_25 = _1061 + 4;\n                int param_26 = _1061 + 5;\n                vec3 _1367 = fa_light_texel(param_25).xyz;\n                vec3 _1371 = fa_light_texel(param_26).xyz;\n                vec3 _1380 = vec3(dot(_1353, _1367), dot(_1353, _1371), dot(_1353, cross(_1367, _1371)));\n                vec3 param_27 = _1380;\n                int _1384 = fa_cube_face(param_27);\n                int param_28 = _1384;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1411 = vec2(dot(_1380, cross(param_29, param_30)), dot(_1380, param_30)) / vec2(max(dot(_1380, param_29), 9.9999997473787516355514526367188e-05));\n                int _1415 = _1384 / 3;\n                vec2 param_31 = _1345.xy + (vec2(float(_1384 - (_1415 * 3)), float(_1415)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1411.x), 0.5 - (0.5 * _1411.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1061 + 7;\n            vec4 _1445 = fa_light_texel(param_33);\n            if (_1445.z > 0.5)\n            {\n                int param_34 = _1061 + 2;\n                int param_35 = _1061 + 4;\n                int param_36 = _1061 + 5;\n                vec2 param_37 = _1445.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1065 && _1297)\n            {\n                int param_42 = _1061 + 6;\n                vec4 _1492 = fa_light_texel(param_42);\n                int param_43 = _1061 + 7;\n                vec4 _1497 = fa_light_texel(param_43);\n                bool _1500 = _1492.z > 0.5;\n                bool _1507;\n                if (!_1500)\n                {\n                    _1507 = _1497.z > 0.5;\n                }\n                else\n                {\n                    _1507 = _1500;\n                }\n                if (_1507)\n                {\n                    int param_44 = _1061 + 2;\n                    vec4 _1514 = fa_light_texel(param_44);\n                    vec3 _1518 = normalize(_1514.xyz);\n                    int param_45 = _1061 + 4;\n                    vec4 _1523 = fa_light_texel(param_45);\n                    int param_46 = _1061 + 5;\n                    vec4 _1528 = fa_light_texel(param_46);\n                    if (_1500)\n                    {\n                        vec3 _1536 = -to_light;\n                        float _1543 = _1514.w;\n                        float _1559 = 0.5 / max(dot(_1536, _1518) * (sqrt(max(1.0 - (_1543 * _1543), 0.0)) / max(_1543, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1492.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1536, _1523.xyz) * _1559), 0.5 - (dot(_1536, _1528.xyz) * _1559));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1497.z > 0.5)\n                    {\n                        vec2 param_49 = _1497.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1518;\n                        vec3 param_52 = _1523.xyz;\n                        vec3 param_53 = _1528.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11149 = _1074.xyz * atten;\n    if (_1065)\n    {\n        _11149 *= fa_light_tint;\n    }\n    int _1628;\n    if (_1091)\n    {\n        _1628 = 0;\n    }\n    else\n    {\n        _1628 = ((_1077 > 1.5) && (_1077 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11149, atten, 1.0, dist, _1628);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2360;\n    if (i == 0)\n    {\n        _2360 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2376;\n        if (i == 1)\n        {\n            _2376 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2384;\n            if (i == 2)\n            {\n                _2384 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2384 = fa_shadows[24].w;\n            }\n            _2376 = _2384;\n        }\n        _2360 = _2376;\n    }\n    return _2360;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2417 = fa_shadow_depth(param, param_1);\n    float _2421;\n    if (conv.x < 0.5)\n    {\n        _2421 = _2417;\n    }\n    else\n    {\n        _2421 = (conv.y * conv.z) / (conv.z - (_2417 * (conv.z - conv.y)));\n    }\n    return _2421;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2467 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2473 = vec2(cos(_2467), sin(_2467));\n    vec2 dir = _2473;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2482;\n        if (k < 0.0)\n        {\n            _2482 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2482 = k;\n        }\n        float _2501 = clamp((_2482 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2520 = sqrt((float(i) + 0.5) * 0.0625) * _2501;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2520));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2534 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2534 < (zr - (_2520 * plane)))\n            {\n                sum += _2534;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2562 = sum / cnt;\n        float _2572;\n        if (k < 0.0)\n        {\n            _2572 = (-k) / max(_2562, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2572 = k;\n        }\n        radius = clamp(((max(zr - _2562, 0.0) * unit) * _2572) / texel_m, 1.5, 16.0);\n        dir = _2473;\n    }\n    float lit = 0.0;\n    int _2598 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2598; i_1++)\n    {\n        float _2617 = sqrt((float(i_1) + 0.5) / float(_2598)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2617));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2617 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2598);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2663 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2668 = clamp(dot(n, l), 0.0, 1.0);\n    float _2674 = sqrt(1.0 - (_2668 * _2668));\n    float _2682 = min(_2674 / max(_2668, 0.20000000298023223876953125), 4.0);\n    float _2687;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2687 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2687 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2712 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2687 * _2674)), 1.0);\n    float _2719 = _2712.x;\n    bool _2722 = _2719 < fa_shadows[ci * 1 + 16].x;\n    bool _2731;\n    if (!_2722)\n    {\n        _2731 = _2719 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2731 = _2722;\n    }\n    bool _2740;\n    if (!_2731)\n    {\n        _2740 = _2712.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2740 = _2731;\n    }\n    bool _2749;\n    if (!_2740)\n    {\n        _2749 = _2712.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2749 = _2740;\n    }\n    bool _2756;\n    if (!_2749)\n    {\n        _2756 = _2712.z > 1.0;\n    }\n    else\n    {\n        _2756 = _2749;\n    }\n    if (_2756)\n    {\n        return -1.0;\n    }\n    float _2764;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2764 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2764 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2712.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2712.z - ((_2764 * (1.0 + (0.5 * _2682))) / _2663);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2663;\n    float param_5 = _2663 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2682, 3.0)) * 0.5) / _2663;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3142 = int(fa_shadows[25].x + 0.5);\n    if (_3142 < 1)\n    {\n        return 1.0;\n    }\n    float _3157 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3142 - 1;\n    if (_3157 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3169 = _3142 > 1;\n    bool _3176;\n    if (_3169)\n    {\n        _3176 = _3157 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3176 = _3169;\n    }\n    if (_3176)\n    {\n        ci = 1;\n    }\n    bool _3180 = _3142 > 2;\n    bool _3187;\n    if (_3180)\n    {\n        _3187 = _3157 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3187 = _3180;\n    }\n    if (_3187)\n    {\n        ci = 2;\n    }\n    bool _3191 = _3142 > 3;\n    bool _3198;\n    if (_3191)\n    {\n        _3198 = _3157 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3198 = _3191;\n    }\n    if (_3198)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3209 = min(_3142, 4);\n    float _3250;\n    for (int c = ci; c < _3209; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3229 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3229;\n            break;\n        }\n        if (_3229 < 0.0)\n        {\n            continue;\n        }\n        s = _3229;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3250 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3250 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3269 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3250, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3157 - (fa_shadow_split_at(param_7) - _3269)) / _3269, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3301;\n        if ((ci + 1) < _3142)\n        {\n            _3301 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3301 = 1.0;\n        }\n        s = mix(s, _3301, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3409 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3415;\n    if (_3409)\n    {\n        _3415 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3415 = _3409;\n    }\n    if (_3415)\n    {\n        float _3429 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3437 = vec4(fa_world_pos, 1.0);\n        float _3443 = dot(fa_mesh_fs_params[28], _3437);\n        if (_3443 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3462 = vec2(dot(fa_mesh_fs_params[26], _3437), dot(fa_mesh_fs_params[27], _3437)) / vec2(_3443);\n            float _3467 = (_3462.x * 0.5) + 0.5;\n            float _3471;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3471 = (_3462.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3471 = 0.5 - (_3462.y * 0.5);\n            }\n            bool _3487 = _3467 >= 0.0;\n            bool _3493;\n            if (_3487)\n            {\n                _3493 = _3467 < 1.0;\n            }\n            else\n            {\n                _3493 = _3487;\n            }\n            bool _3499;\n            if (_3493)\n            {\n                _3499 = _3471 >= 0.0;\n            }\n            else\n            {\n                _3499 = _3493;\n            }\n            bool _3505;\n            if (_3499)\n            {\n                _3505 = _3471 < 1.0;\n            }\n            else\n            {\n                _3505 = _3499;\n            }\n            if (_3505)\n            {\n                vec4 _3530 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3467, _3471) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3533 = _3530.w > 0.5;\n                bool _3549;\n                if (_3533)\n                {\n                    _3549 = abs(_3429 - _3530.x) <= (((0.00200000009499490261077880859375 * _3429) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3549 = _3533;\n                }\n                if (_3549)\n                {\n                    rt_hit = true;\n                    rt_vis = _3530.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3556 = !rt_hit;\n    bool _3563;\n    if (!_3556)\n    {\n        _3563 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3563 = _3556;\n    }\n    if (_3563)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3579;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3579 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3579 = rt_vis;\n        }\n        return _3579;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3602 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3605 = _3602.w > 0.5;\n    bool _3615;\n    if (_3605)\n    {\n        _3615 = abs(d - _3602.x) <= tol;\n    }\n    else\n    {\n        _3615 = _3605;\n    }\n    if (_3615)\n    {\n        best = min(best, mod(floor(_3602.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2822 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2829;\n    if (!_2822)\n    {\n        _2829 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2829 = _2822;\n    }\n    if (_2829)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2842 = fa_light_texel(param);\n    float _2843 = _2842.x;\n    if (_2843 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2852 = int(_2843 + 0.5);\n    int param_1 = _2852;\n    vec4 _2856 = fa_light_texel(param_1);\n    int param_2 = _2852 + 1;\n    vec4 _2861 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2864 = _2856.y;\n    if (_2864 > 0.0)\n    {\n        float _2881 = 1.0 - smoothstep(0.75 * _2864, _2864, length(world - fa_shadows[27].xyz));\n        fade = _2881;\n        if (_2881 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2856.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2905 = (_2852 + 2) + (face * 6);\n    int param_4 = _2905;\n    int param_5 = _2905 + 1;\n    int param_6 = _2905 + 3;\n    vec4 _2919 = fa_light_texel(param_6);\n    int param_7 = _2905 + 4;\n    vec4 _2924 = fa_light_texel(param_7);\n    int param_8 = _2905 + 5;\n    vec4 _2929 = fa_light_texel(param_8);\n    float _2941 = _2929.x * max(dot(_2919, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2946 = clamp(dot(n, l), 0.0, 1.0);\n    float _2969 = clamp(dot(n, _2919.xyz), -1.0, 1.0);\n    float _2988 = min(sqrt(1.0 - (_2969 * _2969)) / max(abs(dot(n, world - lpos)) / max(dot(_2919, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2991 = _2861.y;\n    float _2993;\n    if (_2991 > 0.0)\n    {\n        _2993 = _2991;\n    }\n    else\n    {\n        _2993 = 1.5 * _2941;\n    }\n    vec4 _3013 = vec4(world + (n * (_2993 * sqrt(1.0 - (_2946 * _2946)))), 1.0);\n    float _3017 = dot(_2919, _3013);\n    float _3020 = _2929.y;\n    if (_3017 < _3020)\n    {\n        return 1.0;\n    }\n    vec2 _3035 = vec2(dot(fa_light_texel(param_4), _3013), dot(fa_light_texel(param_5), _3013)) / vec2(_3017);\n    float _3037 = _3035.x;\n    bool _3040 = _3037 < _2924.x;\n    bool _3049;\n    if (!_3040)\n    {\n        _3049 = _3037 > _2924.z;\n    }\n    else\n    {\n        _3049 = _3040;\n    }\n    bool _3058;\n    if (!_3049)\n    {\n        _3058 = _3035.y < _2924.y;\n    }\n    else\n    {\n        _3058 = _3049;\n    }\n    bool _3067;\n    if (!_3058)\n    {\n        _3067 = _3035.y > _2924.w;\n    }\n    else\n    {\n        _3067 = _3058;\n    }\n    if (_3067)\n    {\n        return 1.0;\n    }\n    float _3073 = _2861.x;\n    float _3075;\n    if (_3073 > 0.0)\n    {\n        _3075 = _3073;\n    }\n    else\n    {\n        _3075 = 1.5 * _2941;\n    }\n    vec2 param_9 = _3035;\n    vec4 param_10 = _2924;\n    float param_11 = _3017 - (_3075 * (1.0 + (0.5 * _2988)));\n    float param_12 = _2941;\n    float param_13 = 1.0;\n    float param_14 = _2929.z * 0.25;\n    float param_15 = (_2941 * min(_2988, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3020, _2929.z);\n    int param_17 = int(_2856.z + 0.5);\n    float param_18 = _2856.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3635 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3641;\n    if (_3635)\n    {\n        _3641 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3641 = _3635;\n    }\n    bool _3647;\n    if (_3641)\n    {\n        _3647 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3647 = _3641;\n    }\n    if (_3647)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3659 = fa_light_texel(param);\n        float _3660 = _3659.z;\n        if (_3660 > 0.5)\n        {\n            traced = true;\n            float _3673 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3679 = ((0.00200000009499490261077880859375 * _3673) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3685 = vec4(world, 1.0);\n            float _3690 = dot(fa_mesh_fs_params[28], _3685);\n            if (_3690 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3707 = vec2(dot(fa_mesh_fs_params[26], _3685), dot(fa_mesh_fs_params[27], _3685)) / vec2(_3690);\n                float _3712 = (_3707.x * 0.5) + 0.5;\n                float _3716;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3716 = (_3707.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3716 = 0.5 - (_3707.y * 0.5);\n                }\n                bool _3732 = _3712 >= 0.0;\n                bool _3738;\n                if (_3732)\n                {\n                    _3738 = _3712 < 1.0;\n                }\n                else\n                {\n                    _3738 = _3732;\n                }\n                bool _3744;\n                if (_3738)\n                {\n                    _3744 = _3716 >= 0.0;\n                }\n                else\n                {\n                    _3744 = _3738;\n                }\n                bool _3750;\n                if (_3744)\n                {\n                    _3750 = _3716 < 1.0;\n                }\n                else\n                {\n                    _3750 = _3744;\n                }\n                if (_3750)\n                {\n                    ivec2 _3757 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3768 = clamp(ivec2(vec2(_3712, _3716) * fa_mesh_fs_params[24].zw), ivec2(0), _3757 - ivec2(1));\n                    float _3772;\n                    if (_3660 < 1.5)\n                    {\n                        _3772 = 1.0;\n                    }\n                    else\n                    {\n                        _3772 = (_3660 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3787 = texelFetch(fa_screen_tex_fa_shadow_smp, _3768, 0);\n                    bool _3790 = _3787.w > 0.5;\n                    bool _3800;\n                    if (_3790)\n                    {\n                        _3800 = abs(_3673 - _3787.x) <= _3679;\n                    }\n                    else\n                    {\n                        _3800 = _3790;\n                    }\n                    if (_3800)\n                    {\n                        best = mod(floor(_3787.z / _3772), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3768 + ivec2(-1);\n                        ivec2 param_2 = _3757;\n                        float param_3 = _3673;\n                        float param_4 = _3679;\n                        float param_5 = _3772;\n                        float param_6 = best;\n                        float _3826 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3826;\n                        ivec2 param_7 = _3768 + ivec2(0, -1);\n                        ivec2 param_8 = _3757;\n                        float param_9 = _3673;\n                        float param_10 = _3679;\n                        float param_11 = _3772;\n                        float param_12 = _3826;\n                        float _3841 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3841;\n                        ivec2 param_13 = _3768 + ivec2(1, -1);\n                        ivec2 param_14 = _3757;\n                        float param_15 = _3673;\n                        float param_16 = _3679;\n                        float param_17 = _3772;\n                        float param_18 = _3841;\n                        float _3856 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3856;\n                        ivec2 param_19 = _3768 + ivec2(-1, 0);\n                        ivec2 param_20 = _3757;\n                        float param_21 = _3673;\n                        float param_22 = _3679;\n                        float param_23 = _3772;\n                        float param_24 = _3856;\n                        float _3871 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3871;\n                        ivec2 param_25 = _3768 + ivec2(1, 0);\n                        ivec2 param_26 = _3757;\n                        float param_27 = _3673;\n                        float param_28 = _3679;\n                        float param_29 = _3772;\n                        float param_30 = _3871;\n                        float _3886 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3886;\n                        ivec2 param_31 = _3768 + ivec2(-1, 1);\n                        ivec2 param_32 = _3757;\n                        float param_33 = _3673;\n                        float param_34 = _3679;\n                        float param_35 = _3772;\n                        float param_36 = _3886;\n                        float _3901 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3901;\n                        ivec2 param_37 = _3768 + ivec2(0, 1);\n                        ivec2 param_38 = _3757;\n                        float param_39 = _3673;\n                        float param_40 = _3679;\n                        float param_41 = _3772;\n                        float param_42 = _3901;\n                        float _3916 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3916;\n                        ivec2 param_43 = _3768 + ivec2(1);\n                        ivec2 param_44 = _3757;\n                        float param_45 = _3673;\n                        float param_46 = _3679;\n                        float param_47 = _3772;\n                        float param_48 = _3916;\n                        float _3931 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3931;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3934 = !traced;\n    bool _3941;\n    if (!_3934)\n    {\n        _3941 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3941 = _3934;\n    }\n    if (_3941)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6093 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6100;\n    if (!_6093)\n    {\n        _6100 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6100 = _6093;\n    }\n    if (_6100)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6113 = fa_light_texel(param);\n    float _6114 = _6113.y;\n    float len = _6114;\n    if (_6114 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6126 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6135 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6126);\n    if (_6135 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6141 = len;\n    float _6144 = min(_6141, 0.89999997615814208984375 * dist);\n    len = _6144;\n    float _6149 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6126);\n    float _6154 = _6149 + (0.5 * _6144);\n    vec3 _6160 = world + (gn * _6149);\n    float _6162 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6223;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6177 = (float(k) + _6162) * 0.083333335816860198974609375;\n        vec3 _6185 = _6160 + (l * (_6177 * len));\n        vec4 _6191 = vec4(_6185, 1.0);\n        float _6196 = dot(fa_mesh_fs_params[28], _6191);\n        if (_6196 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6214 = vec2(dot(fa_mesh_fs_params[26], _6191), dot(fa_mesh_fs_params[27], _6191)) / vec2(_6196);\n        float _6218 = _6214.x * 0.5;\n        float _6219 = _6218 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6223 = (_6214.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6223 = 0.5 - (_6214.y * 0.5);\n        }\n        bool _6239 = _6219 < 0.0;\n        bool _6246;\n        if (!_6239)\n        {\n            _6246 = _6219 >= 1.0;\n        }\n        else\n        {\n            _6246 = _6239;\n        }\n        bool _6253;\n        if (!_6246)\n        {\n            _6253 = _6223 < 0.0;\n        }\n        else\n        {\n            _6253 = _6246;\n        }\n        bool _6260;\n        if (!_6253)\n        {\n            _6260 = _6223 >= 1.0;\n        }\n        else\n        {\n            _6260 = _6253;\n        }\n        if (_6260)\n        {\n            break;\n        }\n        vec4 _6284 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6219, _6223) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6284.w < 0.5)\n        {\n            continue;\n        }\n        float _6302 = (dot(fa_mesh_fs_params[29].xyz, _6185) + fa_mesh_fs_params[29].w) - _6284.x;\n        if ((_6302 > _6149) && (_6302 < _6154))\n        {\n            occ = max(occ, (1.0 - (_6177 * _6177)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6219, 0.5 - _6218), min(_6223, 1.0 - _6223))));\n        }\n    }\n    return 1.0 - (occ * _6135);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6964 = fa_baked_keep(param);\n    if (_6964 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6990 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11232 = _6990.color;\n    float _11233 = _6990.attenuation;\n    float _11234 = _6990.shadow;\n    bool _6993 = _6990.type == 0;\n    if (_6993 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6990.direction;\n        float _7004 = fa_shadow_factor(param_5, param_6);\n        _11234 = _7004;\n        _11232 *= _7004;\n    }\n    else\n    {\n        bool _7015 = _6990.type != 0;\n        bool _7021;\n        if (_7015)\n        {\n            _7021 = _11233 > 0.0;\n        }\n        else\n        {\n            _7021 = _7015;\n        }\n        if (_7021)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6990.direction;\n            float _7040 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11234 = _7040;\n            _11232 *= _7040;\n        }\n    }\n    bool _7050 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7056;\n    if (_7050)\n    {\n        _7056 = _11233 > 0.0;\n    }\n    else\n    {\n        _7056 = _7050;\n    }\n    if (_7056)\n    {\n        float _7063;\n        if (_6993)\n        {\n            _7063 = 1000000000.0;\n        }\n        else\n        {\n            _7063 = _6990._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6990.direction;\n        float param_18 = _7063;\n        float _7081 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11234 *= _7081;\n        _11232 *= _7081;\n    }\n    float _7094 = _11233;\n    float _7095 = _7094 * _6964;\n    _11233 = _7095;\n    vec3 _7099 = _11232;\n    vec3 _7100 = _7099 * _6964;\n    _11232 = _7100;\n    return LightSample(_6990.direction, _7100, _7095, _11234, _6990._distance, _6990.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7134 = v - (n * dot(v, n));\n    vec3 t = _7134;\n    float _7138 = dot(_7134, _7134);\n    float l2 = _7138;\n    if (_7138 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7148;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7148 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7148 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7148;\n        l2 = dot(_7148, _7148);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7535;\n    if ((j == 0) || (j == 7))\n    {\n        _7535 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7545;\n        if ((j == 3) || (j == 4))\n        {\n            _7545 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7545 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7535 = _7545;\n    }\n    float _7566;\n    if ((j == 1) || (j == 2))\n    {\n        _7566 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7575;\n        if ((j == 5) || (j == 6))\n        {\n            _7575 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7575 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7566 = _7575;\n    }\n    return (pc + (ex * _7535)) + (ey * _7566);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7183 = dot(a, a);\n    float _7187 = dot(b, b);\n    if ((_7183 < 1.0000000195414813782625560981111e-24) || (_7187 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7201 = a * inversesqrt(_7183);\n    vec3 _7206 = b * inversesqrt(_7187);\n    float _7210 = dot(_7201, _7206);\n    float _7213 = abs(_7210);\n    float g = (((((((((((0.0416471660137176513671875 * _7213) - 0.1924748718738555908203125) * _7213) + 0.4179156124591827392578125) * _7213) - 0.616057217121124267578125) * _7213) + 0.777722418308258056640625) * _7213) - 0.999542415142059326171875) * _7213) + 1.570791721343994140625;\n    if (_7210 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7210 * _7210), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7201, _7206) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7270 = a.z > 0.0;\n    bool _7274 = b.z > 0.0;\n    if (_7270 && _7274)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7270 != _7274)\n        {\n            vec3 _7309 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7309.z = 0.0;\n            if (_7270)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7309;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7309;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7309;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7309;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7358 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7384 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7410 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7436 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7358;\n    vec3 param_1 = _7384;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7384;\n    vec3 param_7 = _7410;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7410;\n    vec3 param_13 = _7436;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7436;\n    vec3 param_19 = _7358;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7604 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7622;\n    for (int k = 0; k < (2 * _7604); k++)\n    {\n        bool _7619 = k >= _7604;\n        if (_7619)\n        {\n            _7622 = k - _7604;\n        }\n        else\n        {\n            _7622 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7604 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7668 = 2 * _7622;\n            int param_4 = _7668 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7668 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7668 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7705 = bvec4(_7619);\n        vec4 param_16 = vec4(_7705.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7705.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7705.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7705.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7716 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7619)\n        {\n            vec2 _11502 = sum;\n            _11502.y = _11502.y + _7716;\n            sum = _11502;\n        }\n        else\n        {\n            vec2 _11505 = sum;\n            _11505.x = _11505.x + _7716;\n            sum = _11505;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7740 = fa_light_base(param);\n    int param_1 = _7740;\n    int param_2 = _7740 + 1;\n    int param_3 = _7740 + 2;\n    int param_4 = _7740 + 4;\n    vec4 _7762 = fa_light_texel(param_4);\n    int param_5 = _7740 + 5;\n    vec4 _7767 = fa_light_texel(param_5);\n    int param_6 = _7740 + 6;\n    vec4 _7772 = fa_light_texel(param_6);\n    float _7773 = _7772.w;\n    vec3 _7778 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7780 = _7773 < 1.5;\n    bool _7787;\n    if (_7780)\n    {\n        _7787 = dot(normalize(fa_light_texel(param_3).xyz), _7778) >= 0.0;\n    }\n    else\n    {\n        _7787 = _7780;\n    }\n    if (_7787)\n    {\n        return vec3(0.0);\n    }\n    bool _7796 = (_7773 > 0.5) && _7780;\n    float _7800 = _7796 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7803 = _7762.xyz;\n    float _7805 = _7762.w;\n    vec3 _7811 = _7767.xyz;\n    float _7813 = _7767.w;\n    vec3 up = _7811 * (_7813 * _7800);\n    float _7819;\n    if (_7796)\n    {\n        _7819 = (3.1415927410125732421875 * _7805) * _7805;\n    }\n    else\n    {\n        _7819 = (4.0 * _7805) * _7813;\n    }\n    if (_7773 > 1.5)\n    {\n        vec3 _7845 = cross(_7803, -_7778);\n        vec3 perp = _7845;\n        float _7849 = dot(_7845, _7845);\n        vec3 _7852;\n        if (_7849 > 1.0000000133514319600180897396058e-10)\n        {\n            _7852 = perp * inversesqrt(_7849);\n        }\n        else\n        {\n            _7852 = _7811;\n        }\n        perp = _7852;\n        up = _7852 * _7813;\n    }\n    float _7873 = max(_7819, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7883 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7883;\n    vec3 param_10 = n;\n    vec3 param_11 = _7778;\n    vec3 param_12 = _7883;\n    vec3 param_13 = n;\n    vec3 param_14 = _7803 * (_7805 * _7800);\n    vec3 param_15 = _7883;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7914 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7914;\n    vec2 param_21 = _7914 + vec2(64.0, 0.0);\n    vec4 _7924 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7773;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7936 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7936.x) + (((f0 * _7924.x) + ((vec3(f90) - f0) * _7924.y)) * _7936.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7778, _7778)) + _7873) / _7873) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5704 = 1.0 / alpha;\n    return ((2.0 + _5704) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5704)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5739 = max(dot(L.nc, l), 0.0);\n    float _5745 = max(dot(L.nc, h), 0.0);\n    float _5754 = ((_5745 * _5745) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5754) * _5754)) * (0.5 / max(mix((2.0 * _5739) * L.coat_ndv, _5739 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5739)) * _5739;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7973;\n    if (L.sheen_on)\n    {\n        _7973 = L.sheen_scale;\n    }\n    else\n    {\n        _7973 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7973);\n    vec3 _7986 = normalize(l + v);\n    int param = li;\n    vec3 _7997 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8006 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7986), 0.0);\n        float param_3 = _8006;\n        float param_4 = ndv;\n        result += ((L.sheen * _7997) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8006)) * _8006) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7986;\n        float param_8 = max(dot(v, _7986), 0.0);\n        result += (_7997 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5607 = tdh / at;\n    float _5611 = bdh / ab;\n    float _5623 = ((_5607 * _5607) + (_5611 * _5611)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5623) * _5623);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5807 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5811 = max(_5807 * 0.25, 1.0);\n    float _5833 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5837 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5833) * pow(sqrt(max(1.0 - (_5833 * _5833), 0.0)), _5807)) * (_5807 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5837) * pow(sqrt(max(1.0 - (_5837 * _5837), 0.0)), _5811)) * (_5811 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5884 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5897 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5963 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5963) * _5963);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5897 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5884);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5897;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5897 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5884, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5884));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4869 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4872 = _4869.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4872 * _4872, exp2((-9.27999973297119140625) * ndv)) * _4872) + _4869.y)) + _4869.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4300 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4307 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4314 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4320 = dot(bx.xyz, d);\n    float _4324 = dot(by.xyz, d);\n    float _4328 = dot(bz.xyz, d);\n    float _4334;\n    if (_4320 > 9.9999999747524270787835121154785e-07)\n    {\n        _4334 = (1.0 - _4300) / _4320;\n    }\n    else\n    {\n        float _4348;\n        if (_4320 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4348 = ((-1.0) - _4300) / _4320;\n        }\n        else\n        {\n            _4348 = 1000000015047466219876688855040.0;\n        }\n        _4334 = _4348;\n    }\n    float tx = _4334;\n    float _4365;\n    if (_4324 > 9.9999999747524270787835121154785e-07)\n    {\n        _4365 = (1.0 - _4307) / _4324;\n    }\n    else\n    {\n        float _4378;\n        if (_4324 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4378 = ((-1.0) - _4307) / _4324;\n        }\n        else\n        {\n            _4378 = 1000000015047466219876688855040.0;\n        }\n        _4365 = _4378;\n    }\n    float ty = _4365;\n    float _4394;\n    if (_4328 > 9.9999999747524270787835121154785e-07)\n    {\n        _4394 = (1.0 - _4314) / _4328;\n    }\n    else\n    {\n        float _4407;\n        if (_4328 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4407 = ((-1.0) - _4314) / _4328;\n        }\n        else\n        {\n            _4407 = 1000000015047466219876688855040.0;\n        }\n        _4394 = _4407;\n    }\n    float _4419 = tx;\n    float _4422 = (_4419 > 0.0) ? _4419 : 1000000015047466219876688855040.0;\n    tx = _4422;\n    float _4423 = ty;\n    float _4426 = (_4423 > 0.0) ? _4423 : 1000000015047466219876688855040.0;\n    ty = _4426;\n    float _4436 = min(_4422, min(_4426, (_4394 > 0.0) ? _4394 : 1000000015047466219876688855040.0));\n    if (_4436 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4452 = (fa_world_pos + (d * _4436)) - posw.xyz;\n    vec3 _4457;\n    if (dot(_4452, _4452) > 1.0000000133514319600180897396058e-10)\n    {\n        _4457 = normalize(_4452);\n    }\n    else\n    {\n        _4457 = d;\n    }\n    return _4457;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4132;\n    if (lv == 0)\n    {\n        _4132 = 0.0;\n    }\n    else\n    {\n        _4132 = res + 2.0;\n    }\n    float _4142;\n    if (lv == 0)\n    {\n        _4142 = 0.0;\n    }\n    else\n    {\n        _4142 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4132, _4142)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4188;\n    if (res > 64.5)\n    {\n        _4188 = 5.0;\n    }\n    else\n    {\n        _4188 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4203 = clamp(rough, 0.0, 1.0) * (_4188 - 1.0);\n    int _4210 = int(min(floor(_4203), _4188 - 2.0));\n    float _4215 = _4203 - float(_4210);\n    vec3 param = d;\n    vec2 _4219 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4210;\n    vec2 param_4 = _4219;\n    vec3 _4229 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4215 < 0.00200000009499490261077880859375)\n    {\n        return _4229;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4210 + 1;\n    vec2 param_8 = _4219;\n    return mix(_4229, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4215));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4483 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4487 = _4483 > 0.0005000000237487256526947021484375;\n    bool _4494;\n    if (_4487)\n    {\n        _4494 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4494 = _4487;\n    }\n    if (_4494)\n    {\n        float _4500 = rough * rough;\n        float _4531 = 0.60000002384185791015625 * _4500;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4500)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4531, 0.0500000007450580596923828125 + _4531, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4500 * 0.60000002384185791015625)) * _4483;\n    }\n    vec4 _4595;\n    vec4 _4616;\n    vec4 _4630;\n    vec4 _4644;\n    vec4 _4658;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4483;\n        bool _4585;\n        if (_4487)\n        {\n            _4585 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4585 = _4487;\n        }\n        bool run = _4585;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4595 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4595 = fa_mesh_fs_params[47];\n            }\n            origin = _4595.xy;\n            res = _4595.z;\n            wgt = _4595.w;\n            run = _4595.w > 0.0;\n            if (t == 1)\n            {\n                _4616 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4616 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4630 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4630 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4644 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4644 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4658 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4658 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4616;\n                vec4 param_2 = _4630;\n                vec4 param_3 = _4644;\n                vec4 param_4 = _4658;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5427 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5427, _5427) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5427), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5455;\n            if (L.aniso >= 0.0)\n            {\n                _5455 = L.b;\n            }\n            else\n            {\n                _5455 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5455, v), _5455), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5486 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5486.x) + (vec3(L.f90) * _5486.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5556 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5556.x) + _5556.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6406 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6410 = fa_xm_origin(param_1);\n    vec2 _6416 = (uv * _6406) - vec2(0.5);\n    vec2 _6419 = fract(_6416);\n    vec2 _6422 = floor(_6416);\n    vec2 param_2 = _6406;\n    vec2 param_3 = _6410;\n    vec2 param_4 = _6422;\n    vec2 param_5 = _6406;\n    vec2 param_6 = _6410;\n    vec2 param_7 = _6422 + vec2(1.0, 0.0);\n    vec2 param_8 = _6406;\n    vec2 param_9 = _6410;\n    vec2 param_10 = _6422 + vec2(0.0, 1.0);\n    vec2 param_11 = _6406;\n    vec2 param_12 = _6410;\n    vec2 param_13 = _6422 + vec2(1.0);\n    vec3 _6464 = vec3(_6419.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6464), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6464), vec3(_6419.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6483 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6487 = clamp(lod, 0.0, _6483);\n    int _6491 = int(floor(_6487));\n    int param = _6491;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6501 = float(_6491);\n    float _6502 = _6487 - _6501;\n    bool _6504 = _6502 > 0.001000000047497451305389404296875;\n    bool _6511;\n    if (_6504)\n    {\n        _6511 = _6501 < _6483;\n    }\n    else\n    {\n        _6511 = _6504;\n    }\n    if (_6511)\n    {\n        int param_2 = _6491 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6502));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6537 = fa_env_brdf(param, param_1);\n    vec3 _6561 = ((vec3(1.0) - clamp((f0 * _6537.x) + (vec3(f90) * _6537.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6561;\n    float _6567 = max(s.thickness, 0.0);\n    bool _6572 = _6567 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6572)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6567);\n    }\n    bool _6597 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6603;\n    if (_6597)\n    {\n        _6603 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6603 = _6597;\n    }\n    bool _6610;\n    if (!_6603)\n    {\n        _6610 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6610 = _6603;\n    }\n    if (_6610)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6625 = vec4(fa_world_pos, 1.0);\n    float _6630 = dot(fa_mesh_fs_params[28], _6625);\n    vec2 uv0 = vec2(0.5);\n    if (_6630 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6648 = vec2(dot(fa_mesh_fs_params[26], _6625), dot(fa_mesh_fs_params[27], _6625)) / vec2(_6630);\n        float _6656;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6656 = (_6648.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6656 = 0.5 - (_6648.y * 0.5);\n        }\n        uv0 = vec2((_6648.x * 0.5) + 0.5, _6656);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6677 = fa_xm_size(param_2);\n        vec2 _6685 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6677);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6685), 0).w > 0.5)\n        {\n            int _6705 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6728 = abs(dx) > _6705;\n                    bool _6736;\n                    if (!_6728)\n                    {\n                        _6736 = abs(dy) > _6705;\n                    }\n                    else\n                    {\n                        _6736 = _6728;\n                    }\n                    if (_6736)\n                    {\n                        continue;\n                    }\n                    vec4 _6757 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6685 + vec2(float(dx), float(dy)), vec2(0.0), _6677 - vec2(1.0))), 0);\n                    if (_6757.w > 0.5)\n                    {\n                        acc += _6757.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6561 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6572)\n    {\n        vec4 _6805 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6567), 1.0);\n        float _6810 = dot(fa_mesh_fs_params[28], _6805);\n        uv = vec2(0.5);\n        if (_6810 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6827 = vec2(dot(fa_mesh_fs_params[26], _6805), dot(fa_mesh_fs_params[27], _6805)) / vec2(_6810);\n            float _6835;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6835 = (_6827.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6835 = 0.5 - (_6827.y * 0.5);\n            }\n            uv = vec2((_6827.x * 0.5) + 0.5, _6835);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3329 = int(fa_shadows[25].x + 0.5);\n    float _3339 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3344 = _3329 > 0;\n    bool _3353;\n    if (_3344)\n    {\n        int param = _3329 - 1;\n        _3353 = _3339 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3353 = _3344;\n    }\n    if (_3353)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3359 = _3329 > 1;\n        bool _3366;\n        if (_3359)\n        {\n            _3366 = _3339 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3366 = _3359;\n        }\n        if (_3366)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3372 = _3329 > 2;\n        bool _3379;\n        if (_3372)\n        {\n            _3379 = _3339 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3379 = _3372;\n        }\n        if (_3379)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3385 = _3329 > 3;\n        bool _3392;\n        if (_3385)\n        {\n            _3392 = _3339 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3392 = _3385;\n        }\n        if (_3392)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8140 = ivec2(frag) & ivec2(3);\n    int _8143 = _8140.x;\n    int _8146 = _8140.y;\n    int _8147 = _8146 & 1;\n    int _8160 = _8146 >> 1;\n    return (float((4 * ((2 * ((_8143 & 1) ^ _8147)) + _8147)) + ((2 * ((_8143 >> 1) ^ _8160)) + _8160)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8183 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8183)\n    {\n        vec3 param = c;\n        vec3 _8188 = fa_linear_to_srgb(param);\n        c = _8188;\n    }\n    float _8193 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8198;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8198 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8198 = 0.5;\n    }\n    c = floor((c * _8193) + vec3(_8198)) / vec3(_8193);\n    if (_8183)\n    {\n        vec3 param_2 = c;\n        vec3 _8224 = fa_srgb_to_linear(param_2);\n        c = _8224;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _10753 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10753 = -_10753;\n    }\n    vec2 param = fa_uv;\n    vec2 _10023 = fa_retro_uv(param);\n    vec3 _10033 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10753, fa_world_tangent, _10023, fa_vertex_color, _10033, gl_FrontFacing);\n    Surface _10041 = fa_standard_surface(param_2);\n    vec3 _10784 = _10041.albedo;\n    float _10785 = _10041.alpha;\n    vec3 _10786 = _10041.normal;\n    float _10787 = _10041.metallic;\n    float _10788 = _10041.roughness;\n    float _10789 = _10041.occlusion;\n    vec3 _10790 = _10041.emission;\n    float _10791 = _10041.clearcoat;\n    float _10792 = _10041.clearcoat_roughness;\n    vec3 _10793 = _10041.sheen_color;\n    float _10794 = _10041.sheen_roughness;\n    float _10795 = _10041.anisotropy;\n    float _10796 = _10041.anisotropy_rotation;\n    float _10797 = _10041.specular;\n    float _10798 = _10041.ior;\n    vec3 _10799 = _10041.specular_color;\n    float _10800 = _10041.transmission;\n    float _10801 = _10041.thickness;\n    vec3 _10802 = _10041.attenuation_color;\n    float _10803 = _10041.attenuation_distance;\n    float _10804 = _10041.hair;\n    float _10805 = _10041.hair_shift;\n    float _10806 = _10041.hair_secondary_shift;\n    vec3 _10807 = _10041.hair_secondary_color;\n    float _10808 = _10041.hair_wrap;\n    vec2 _10809 = _10041.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10753, fa_world_tangent, _10023, fa_vertex_color, _10033, gl_FrontFacing);\n    Surface param_4 = _10041;\n    surface(param_3, param_4);\n    _10784 = param_4.albedo;\n    _10785 = param_4.alpha;\n    _10786 = param_4.normal;\n    _10787 = param_4.metallic;\n    _10788 = param_4.roughness;\n    _10789 = param_4.occlusion;\n    _10790 = param_4.emission;\n    _10791 = param_4.clearcoat;\n    _10792 = param_4.clearcoat_roughness;\n    _10793 = param_4.sheen_color;\n    _10794 = param_4.sheen_roughness;\n    _10795 = param_4.anisotropy;\n    _10796 = param_4.anisotropy_rotation;\n    _10797 = param_4.specular;\n    _10798 = param_4.ior;\n    _10799 = param_4.specular_color;\n    _10800 = param_4.transmission;\n    _10801 = param_4.thickness;\n    _10802 = param_4.attenuation_color;\n    _10803 = param_4.attenuation_distance;\n    _10804 = param_4.hair;\n    _10805 = param_4.hair_shift;\n    _10806 = param_4.hair_secondary_shift;\n    _10807 = param_4.hair_secondary_color;\n    _10808 = param_4.hair_wrap;\n    _10809 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10753;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10784 = param_7;\n    _10786 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809);\n        vec3 param_10 = _10753;\n        fa_apply_weather(param_9, param_10);\n        _10784 = param_9.albedo;\n        _10785 = param_9.alpha;\n        _10786 = param_9.normal;\n        _10787 = param_9.metallic;\n        _10788 = param_9.roughness;\n        _10789 = param_9.occlusion;\n        _10790 = param_9.emission;\n        _10791 = param_9.clearcoat;\n        _10792 = param_9.clearcoat_roughness;\n        _10793 = param_9.sheen_color;\n        _10794 = param_9.sheen_roughness;\n        _10795 = param_9.anisotropy;\n        _10796 = param_9.anisotropy_rotation;\n        _10797 = param_9.specular;\n        _10798 = param_9.ior;\n        _10799 = param_9.specular_color;\n        _10800 = param_9.transmission;\n        _10801 = param_9.thickness;\n        _10802 = param_9.attenuation_color;\n        _10803 = param_9.attenuation_distance;\n        _10804 = param_9.hair;\n        _10805 = param_9.hair_shift;\n        _10806 = param_9.hair_secondary_shift;\n        _10807 = param_9.hair_secondary_color;\n        _10808 = param_9.hair_wrap;\n        _10809 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10784;\n    }\n    else\n    {\n        vec3 _10093 = normalize(_10786);\n        float _10100 = clamp(_10787, 0.0, 1.0);\n        float _10104 = clamp(_10788, 0.0500000007450580596923828125, 1.0);\n        float _10108 = _10104 * _10104;\n        float _10112 = _10108 * _10108;\n        float _10117 = max(dot(_10093, _10033), 9.9999997473787516355514526367188e-05);\n        float _10123 = 1.0 - _10100;\n        float _10124 = clamp(_10800, 0.0, 1.0) * _10123;\n        vec3 _10133 = (_10784 * _10123) * (1.0 - _10124);\n        vec3 _10140 = mix(vec3(0.039999999105930328369140625), _10784, vec3(_10100));\n        vec3 f0 = _10140;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _10753, fa_world_tangent, _10023, fa_vertex_color, _10033, gl_FrontFacing);\n        Surface param_12 = Surface(_10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809);\n        vec3 param_13 = _10093;\n        vec3 param_14 = _10033;\n        float param_15 = _10100;\n        float param_16 = _10104;\n        vec3 param_17 = _10140;\n        FaLayers _10156 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _10093;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _10133) * _10789;\n        if (_10156.on)\n        {\n            lit *= _10156.base_scale;\n        }\n        int _10178 = fa_cl_ndir + fa_cl_local;\n        float _10243;\n        for (int ln = 0; ln < _10178; ln++)\n        {\n            int param_19 = ln;\n            int _10191 = fa_cl_light(param_19);\n            int param_20 = _10191;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _10191;\n            vec3 param_22 = fa_world_pos;\n            vec3 param_23 = _10753;\n            LightSample _10207 = fa_light_shadowed(param_21, param_22, param_23);\n            float _10215 = max(dot(_10093, _10207.direction), 0.0);\n            float _10221 = _10207.attenuation * _10207.shadow;\n            vec3 _10226 = normalize(_10207.direction + _10033);\n            float _10231 = max(dot(_10093, _10226), 0.0);\n            float _10236 = max(dot(_10033, _10226), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10156.on)\n                {\n                    _10243 = _10156.f90;\n                }\n                else\n                {\n                    _10243 = 1.0;\n                }\n                int param_24 = _10191;\n                vec3 param_25 = fa_world_pos;\n                vec3 param_26 = _10093;\n                vec3 param_27 = _10033;\n                vec3 param_28 = _10133;\n                vec3 param_29 = f0;\n                float param_30 = _10243;\n                float param_31 = _10104;\n                float param_32 = _10117;\n                float param_33 = _10221;\n                vec3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_10156.on)\n                {\n                    FaLayers param_34 = _10156;\n                    vec3 param_35 = area;\n                    int param_36 = _10191;\n                    vec3 param_37 = _10093;\n                    vec3 param_38 = _10033;\n                    vec3 param_39 = _10207.direction;\n                    float param_40 = _10117;\n                    float param_41 = _10221;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10156.on)\n                {\n                    FaLayers param_42 = _10156;\n                    vec3 param_43 = _10133;\n                    vec3 param_44 = f0;\n                    vec3 param_45 = _10093;\n                    vec3 param_46 = _10033;\n                    vec3 param_47 = _10207.direction;\n                    vec3 param_48 = _10226;\n                    float param_49 = _10215;\n                    float param_50 = _10117;\n                    float param_51 = _10231;\n                    float param_52 = _10236;\n                    float param_53 = _10108;\n                    float param_54 = _10112;\n                    int param_55 = _10191;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _10221));\n                }\n                else\n                {\n                    float _10345 = ((_10231 * _10231) * (_10112 - 1.0)) + 1.0;\n                    int param_56 = _10191;\n                    lit += (((_10133 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10236, 5.0))) * (((_10112 / ((3.1415927410125732421875 * _10345) * _10345)) * (0.5 / max(mix((2.0 * _10215) * _10117, _10215 + _10117, _10108), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10215))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_10215 * _10221));\n                }\n            }\n        }\n        FaLayers param_57 = _10156;\n        vec3 param_58 = _10093;\n        vec3 param_59 = _10033;\n        vec3 param_60 = f0;\n        float param_61 = _10104;\n        float param_62 = _10789;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_10124 > 0.0)\n        {\n            float _10424;\n            if (_10156.on)\n            {\n                _10424 = _10156.f90;\n            }\n            else\n            {\n                _10424 = 1.0;\n            }\n            float _10432;\n            if (_10156.on)\n            {\n                _10432 = _10156.base_scale;\n            }\n            else\n            {\n                _10432 = 1.0;\n            }\n            Surface param_63 = Surface(_10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809);\n            vec3 param_64 = _10093;\n            vec3 param_65 = _10033;\n            float param_66 = _10104;\n            vec3 param_67 = f0;\n            float param_68 = _10424;\n            float param_69 = _10432;\n            float param_70 = _10124;\n            float param_71 = fa_tr_blend;\n            vec3 _10456 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _10456;\n        }\n        result = lit;\n    }\n    vec3 _10463 = result;\n    vec3 _10464 = _10463 + _10790;\n    result = _10464;\n    vec3 param_72 = _10464;\n    vec3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _10473 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10480;\n    if (!_10473)\n    {\n        _10480 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10480 = _10473;\n    }\n    if (_10480)\n    {\n        vec3 _10489 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _10495 = dot(_10489, fa_mesh_fs_params[9].xyz);\n        bool _10499 = fa_mesh_fs_params[9].w > 0.5;\n        float _10500;\n        if (_10499)\n        {\n            _10500 = _10495;\n        }\n        else\n        {\n            _10500 = length(_10489);\n        }\n        float _10512 = _10500 - fa_mesh_fs_params[8].x;\n        if (_10512 > 0.0)\n        {\n            float _10521 = fa_mesh_fs_params[7].w * _10512;\n            float tau = _10521 * _10521;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10537;\n                if (_10499)\n                {\n                    _10537 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10495);\n                }\n                else\n                {\n                    _10537 = fa_mesh_fs_params[0].y;\n                }\n                float _10558 = mix(_10537, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10500, 0.0, 1.0));\n                float _10562 = fa_world_pos.y - _10558;\n                float _10567 = _10558 - fa_mesh_fs_params[8].z;\n                float _10572 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10575 = _10567 <= 0.0;\n                bool _10576 = !_10575;\n                bool _10582;\n                if (_10576)\n                {\n                    _10582 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10582 = _10575;\n                }\n                float _10583;\n                if (_10582)\n                {\n                    _10583 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10583 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10567, 80.0));\n                }\n                bool _10610;\n                if (_10576)\n                {\n                    _10610 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10610 = _10575;\n                }\n                float _10611;\n                if (_10610)\n                {\n                    _10611 = fa_mesh_fs_params[8].y * _10567;\n                }\n                else\n                {\n                    _10611 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10567, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10636 = _10572 <= 0.0;\n                bool _10643;\n                if (!_10636)\n                {\n                    _10643 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10643 = _10636;\n                }\n                float _10644;\n                if (_10643)\n                {\n                    _10644 = fa_mesh_fs_params[8].y * _10572;\n                }\n                else\n                {\n                    _10644 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10572, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10671;\n                if (abs(_10562) < 0.001000000047497451305389404296875)\n                {\n                    _10671 = _10583;\n                }\n                else\n                {\n                    _10671 = (_10644 - _10611) / _10562;\n                }\n                tau += (_10512 * max(_10671, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10500 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10724 = 1.0 - fa_tr_blend;\n        result /= vec3(_10724);\n        _10785 *= _10724;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_74 = result;\n        vec3 _10741 = fa_retro_depth(param_74);\n        result = _10741;\n    }\n    fa_frag_color = vec4(result, _10785);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_62",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 62,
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
            "inst_name": "_2370",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _343 = int(fa_skin[0].y);\n    if (_343 < 0)\n    {\n        return;\n    }\n    int param = _343;\n    vec4 _352 = fa_pal_texel(param);\n    int _358 = min(int(_352.x), 64);\n    int _362 = int(_352.y);\n    int _367 = max(int(_352.z), 1);\n    int _371 = int(_352.w);\n    int _374 = _371 & 1;\n    int _375 = 1 + _374;\n    int _379 = _375 + ((_371 >> 1) & 1);\n    if (gl_VertexID >= _362)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _419;\n    for (int i = 0; i < _358; i++)\n    {\n        int param_1 = (_343 + 1) + (i >> 1);\n        vec4 _414 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _419 = _414.xy;\n        }\n        else\n        {\n            _419 = _414.zw;\n        }\n        int _437 = ((int(_419.x) * _362) + gl_VertexID) * _379;\n        int param_2 = _437;\n        int param_3 = _367;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _419.y);\n        if (shading)\n        {\n            if (_374 != 0)\n            {\n                int param_4 = _437 + 1;\n                int param_5 = _367;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _419.y);\n            }\n            if ((_371 & 2) != 0)\n            {\n                int param_6 = _437 + _375;\n                int param_7 = _367;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _419.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _496 = tangent;\n    vec3 _498 = _496.xyz + dt;\n    tangent.x = _498.x;\n    tangent.y = _498.y;\n    tangent.z = _498.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _226 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _226) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_226 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _95 = fa_mesh_vs_params[11].x > 0.0;\n    bool _102;\n    if (_95)\n    {\n        _102 = p.w > 0.0;\n    }\n    else\n    {\n        _102 = _95;\n    }\n    if (_102)\n    {\n        vec2 _116 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _117 = p;\n        float _120 = p.w;\n        float _131 = p.w;\n        vec2 _132 = (floor(((_117.xy / vec2(_120)) * _116) + vec2(0.5)) / _116) * _131;\n        p.x = _132.x;\n        p.y = _132.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _144;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _144 = uv * p.w;\n    }\n    else\n    {\n        _144 = uv;\n    }\n    return _144;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _530 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _706 = _530.uv;\n    VertexData param_6 = _530;\n    vertex(param_6);\n    _706 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _563 = fa_retro_snap(param_7);\n    vec2 param_8 = _706;\n    vec4 param_9 = _563;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _563;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3((fa_attr_uv1 * fa_mesh_vs_params[10].xy) + fa_mesh_vs_params[10].zw, float(fa_mesh_vs_params[10].x > 0.0));\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_87",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_340",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 62,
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
            "inst_name": "_2370",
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _154 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_154 >> 16) & 255), float((_154 >> 8) & 255), float(_154 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _350 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _350;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _350 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _350 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _213 = cross(model[1].xyz, model[2].xyz);\n    float _217 = (dot(model[0].xyz, _213) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_213 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _217, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _217), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _82 = fa_mesh_vs_params[11].x > 0.0;\n    bool _89;\n    if (_82)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _82;\n    }\n    if (_89)\n    {\n        vec2 _103 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        vec2 _119 = (floor(((_104.xy / vec2(_107)) * _103) + vec2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _131;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _444 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _601 = _444.uv;\n    VertexData param_6 = _444;\n    vertex(param_6);\n    _601 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _477 = fa_retro_snap(param_7);\n    vec2 param_8 = _601;\n    vec4 param_9 = _477;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _477;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _563 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _563;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_74",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_321",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 62,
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
            "inst_name": "_2370",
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _468 = int(fa_skin[0].y);\n    if (_468 < 0)\n    {\n        return;\n    }\n    int param = _468;\n    vec4 _477 = fa_pal_texel(param);\n    int _483 = min(int(_477.x), 64);\n    int _487 = int(_477.y);\n    int _492 = max(int(_477.z), 1);\n    int _496 = int(_477.w);\n    int _499 = _496 & 1;\n    int _500 = 1 + _499;\n    int _504 = _500 + ((_496 >> 1) & 1);\n    if (gl_VertexID >= _487)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _544;\n    for (int i = 0; i < _483; i++)\n    {\n        int param_1 = (_468 + 1) + (i >> 1);\n        vec4 _539 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _544 = _539.xy;\n        }\n        else\n        {\n            _544 = _539.zw;\n        }\n        int _562 = ((int(_544.x) * _487) + gl_VertexID) * _504;\n        int param_2 = _562;\n        int param_3 = _492;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _544.y);\n        if (shading)\n        {\n            if (_499 != 0)\n            {\n                int param_4 = _562 + 1;\n                int param_5 = _492;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _544.y);\n            }\n            if ((_496 & 2) != 0)\n            {\n                int param_6 = _562 + _500;\n                int param_7 = _492;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _544.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _621 = tangent;\n    vec3 _623 = _621.xyz + dt;\n    tangent.x = _623.x;\n    tangent.y = _623.y;\n    tangent.z = _623.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _369 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _369;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _369 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _369 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _232 = cross(model[1].xyz, model[2].xyz);\n    float _236 = (dot(model[0].xyz, _232) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_232 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _236, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _236), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _101 = fa_mesh_vs_params[11].x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        vec2 _122 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        vec2 _138 = (floor(((_123.xy / vec2(_126)) * _122) + vec2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _150;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _655 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _827 = _655.uv;\n    VertexData param_6 = _655;\n    vertex(param_6);\n    _827 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _688 = fa_retro_snap(param_7);\n    vec2 param_8 = _827;\n    vec4 param_9 = _688;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _688;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _794 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _794;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_93",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_340",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 62,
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
            "inst_name": "_2370",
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
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _224 = cross(model[1].xyz, model[2].xyz);\n    float _228 = (dot(model[0].xyz, _224) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_224 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _228, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _228), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _358;\n    if (has_prev)\n    {\n        _358 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _358 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _373 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _626 = _373.uv;\n    VertexData param_6 = _373;\n    vertex(param_6);\n    _626 = param_6.uv;\n    mat4 _381 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _388 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _388;\n    vec4 _409 = fa_retro_snap(param_7);\n    vec2 param_8 = _626;\n    vec4 param_9 = _409;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_381 * _388).z;\n    fa_pre_r0 = vec3(_381[0].x, _381[1].x, _381[2].x);\n    fa_pre_r1 = vec3(_381[0].y, _381[1].y, _381[2].y);\n    fa_pre_r2 = vec3(_381[0].z, _381[1].z, _381[2].z);\n    gl_Position = _409;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_358)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _388).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[62];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _219;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _219 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _219 = uv;\n    }\n    return _219;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _196 = fa_linear_to_srgb(param);\n        c = _196;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _205 = fa_srgb_to_linear(param_1);\n            c = _205;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _271 = fa_tex_fix(param_2, param_3);\n    vec4 _961 = base_t;\n    _961.x = _271.x;\n    _961.y = _271.y;\n    _961.z = _271.z;\n    base_t = _961;\n    vec4 _286 = (_961 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _904 = i.world_normal;\n    vec2 _927 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _325 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_325 * 2.0) - vec3(1.0);\n        bool _332 = fa_mesh_fs_params[57].w > 0.5;\n        bool _339;\n        if (_332)\n        {\n            _339 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _339 = _332;\n        }\n        if (_339)\n        {\n            _927 = m.xy;\n        }\n        else\n        {\n            vec3 _348 = m;\n            vec2 _350 = _348.xy * fa_mesh_fs_params[6].x;\n            vec3 _969 = _348;\n            _969.x = _350.x;\n            _969.y = _350.y;\n            m = _969;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _969;\n            _904 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _381 = fa_tex_fix(param_12, param_13);\n    vec4 _972 = mrt;\n    _972.x = _381.x;\n    _972.y = _381.y;\n    _972.z = _381.z;\n    mrt = _972;\n    vec4 _413 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _413.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _425 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _457 = fa_tex_fix(param_20, param_21);\n    float _909 = fa_mesh_fs_params[20].x;\n    float _910 = fa_mesh_fs_params[20].y;\n    float _913 = fa_mesh_fs_params[20].z;\n    float _912 = fa_mesh_fs_params[21].w;\n    float _915 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _909 *= _425.y;\n            _910 *= _425.z;\n            _912 *= _413.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _913 *= mrt.x;\n            _915 *= mrt.w;\n        }\n    }\n    return Surface(_286.xyz, _286.w, _904, clamp(fa_mesh_fs_params[5].x * _381.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _381.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_425.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _457), _909, _910, fa_mesh_fs_params[21].xyz, _912, _913, fa_mesh_fs_params[20].w, _915, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _927);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _775 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _775 = -_775;\n    }\n    vec2 param = fa_uv;\n    vec2 _627 = fa_retro_uv(param);\n    vec3 _637 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _775, fa_world_tangent, _627, fa_vertex_color, _637, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _775, fa_world_tangent, _627, fa_vertex_color, _637, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _652 = normalize(param_3.normal);\n    vec3 _667 = normalize(vec3(dot(fa_pre_r0, _652), dot(fa_pre_r1, _652), dot(fa_pre_r2, _652)));\n    float _679 = _667.z;\n    vec2 e = _667.xy / vec2((abs(_667.x) + abs(_667.y)) + abs(_679));\n    if (_679 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _722 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _729;\n    if (_722)\n    {\n        _729 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _729 = _722;\n    }\n    if (_729)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_80",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_354",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 62,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _368 = int(fa_skin[0].y);\n    if (_368 < 0)\n    {\n        return;\n    }\n    int param = _368;\n    vec4 _377 = fa_pal_texel(param);\n    int _383 = min(int(_377.x), 64);\n    int _387 = int(_377.y);\n    int _392 = max(int(_377.z), 1);\n    int _396 = int(_377.w);\n    int _399 = _396 & 1;\n    int _400 = 1 + _399;\n    int _404 = _400 + ((_396 >> 1) & 1);\n    if (gl_VertexID >= _387)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _444;\n    for (int i = 0; i < _383; i++)\n    {\n        int param_1 = (_368 + 1) + (i >> 1);\n        vec4 _439 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _444 = _439.xy;\n        }\n        else\n        {\n            _444 = _439.zw;\n        }\n        int _462 = ((int(_444.x) * _387) + gl_VertexID) * _404;\n        int param_2 = _462;\n        int param_3 = _392;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _444.y);\n        if (shading)\n        {\n            if (_399 != 0)\n            {\n                int param_4 = _462 + 1;\n                int param_5 = _392;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _444.y);\n            }\n            if ((_396 & 2) != 0)\n            {\n                int param_6 = _462 + _400;\n                int param_7 = _392;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _444.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _521 = tangent;\n    vec3 _523 = _521.xyz + dt;\n    tangent.x = _523.x;\n    tangent.y = _523.y;\n    tangent.z = _523.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _252 = cross(model[1].xyz, model[2].xyz);\n    float _256 = (dot(model[0].xyz, _252) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_252 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _256, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _256), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _550 = fa_pal_texel(param);\n    int _555 = min(int(_550.x), 64);\n    int _559 = int(_550.y);\n    int _564 = max(int(_550.z), 1);\n    int _568 = int(_550.w);\n    int _576 = (1 + (_568 & 1)) + ((_568 >> 1) & 1);\n    if (gl_VertexID >= _559)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _607;\n    for (int i = 0; i < _555; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _602 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _607 = _602.xy;\n        }\n        else\n        {\n            _607 = _602.zw;\n        }\n        int param_2 = ((int(_607.x) * _559) + gl_VertexID) * _576;\n        int param_3 = _564;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _607.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _643 = int(fa_skin[0].z);\n    if (_643 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _643;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _753;\n    if (has_prev)\n    {\n        _753 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _753 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _768 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1037 = _768.uv;\n    VertexData param_6 = _768;\n    vertex(param_6);\n    _1037 = param_6.uv;\n    mat4 _776 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _783 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _783;\n    vec4 _804 = fa_retro_snap(param_7);\n    vec2 param_8 = _1037;\n    vec4 param_9 = _804;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_776 * _783).z;\n    fa_pre_r0 = vec3(_776[0].x, _776[1].x, _776[2].x);\n    fa_pre_r1 = vec3(_776[0].y, _776[1].y, _776[2].y);\n    fa_pre_r2 = vec3(_776[0].z, _776[1].z, _776[2].z);\n    gl_Position = _804;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_753)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _783).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_365",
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
            "inst_name": "_749",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 62,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _377 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _377;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _377 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _377 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _242 = cross(model[1].xyz, model[2].xyz);\n    float _246 = (dot(model[0].xyz, _242) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_242 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _246, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _246), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _107 = fa_mesh_vs_params[11].x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        vec2 _128 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        vec2 _144 = (floor(((_129.xy / vec2(_132)) * _128) + vec2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _156;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _497 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _497;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _497 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _497 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _831 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _831;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _639;\n    if (has_prev)\n    {\n        _639 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _639 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _654 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _932 = _654.uv;\n    VertexData param_6 = _654;\n    vertex(param_6);\n    _932 = param_6.uv;\n    mat4 _662 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _669 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _669;\n    vec4 _690 = fa_retro_snap(param_7);\n    vec2 param_8 = _932;\n    vec4 param_9 = _690;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_662 * _669).z;\n    fa_pre_r0 = vec3(_662[0].x, _662[1].x, _662[2].x);\n    fa_pre_r1 = vec3(_662[0].y, _662[1].y, _662[2].y);\n    fa_pre_r2 = vec3(_662[0].z, _662[1].z, _662[2].z);\n    gl_Position = _690;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_639)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _669).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _891 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _891;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_100",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_349",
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
            "inst_name": "_635",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 62,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _203 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_203 >> 16) & 255), float((_203 >> 8) & 255), float(_203 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _620 = int(fa_skin[0].y);\n    if (_620 < 0)\n    {\n        return;\n    }\n    int param = _620;\n    vec4 _629 = fa_pal_texel(param);\n    int _635 = min(int(_629.x), 64);\n    int _639 = int(_629.y);\n    int _644 = max(int(_629.z), 1);\n    int _648 = int(_629.w);\n    int _651 = _648 & 1;\n    int _652 = 1 + _651;\n    int _656 = _652 + ((_648 >> 1) & 1);\n    if (gl_VertexID >= _639)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _696;\n    for (int i = 0; i < _635; i++)\n    {\n        int param_1 = (_620 + 1) + (i >> 1);\n        vec4 _691 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _696 = _691.xy;\n        }\n        else\n        {\n            _696 = _691.zw;\n        }\n        int _714 = ((int(_696.x) * _639) + gl_VertexID) * _656;\n        int param_2 = _714;\n        int param_3 = _644;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _696.y);\n        if (shading)\n        {\n            if (_651 != 0)\n            {\n                int param_4 = _714 + 1;\n                int param_5 = _644;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _696.y);\n            }\n            if ((_648 & 2) != 0)\n            {\n                int param_6 = _714 + _652;\n                int param_7 = _644;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _696.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _773 = tangent;\n    vec3 _775 = _773.xyz + dt;\n    tangent.x = _775.x;\n    tangent.y = _775.y;\n    tangent.z = _775.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _401 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _401;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _401 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _401 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _266 = cross(model[1].xyz, model[2].xyz);\n    float _270 = (dot(model[0].xyz, _266) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_266 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _270, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _270), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _131 = fa_mesh_vs_params[11].x > 0.0;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        vec2 _152 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _153 = p;\n        float _156 = p.w;\n        float _167 = p.w;\n        vec2 _168 = (floor(((_153.xy / vec2(_156)) * _152) + vec2(0.5)) / _152) * _167;\n        p.x = _168.x;\n        p.y = _168.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _180;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _180 = uv * p.w;\n    }\n    else\n    {\n        _180 = uv;\n    }\n    return _180;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _521 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _521;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _521 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _521 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _802 = fa_pal_texel(param);\n    int _807 = min(int(_802.x), 64);\n    int _811 = int(_802.y);\n    int _816 = max(int(_802.z), 1);\n    int _820 = int(_802.w);\n    int _828 = (1 + (_820 & 1)) + ((_820 >> 1) & 1);\n    if (gl_VertexID >= _811)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _859;\n    for (int i = 0; i < _807; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _854 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _859 = _854.xy;\n        }\n        else\n        {\n            _859 = _854.zw;\n        }\n        int param_2 = ((int(_859.x) * _811) + gl_VertexID) * _828;\n        int param_3 = _816;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _859.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _895 = int(fa_skin[0].z);\n    if (_895 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _895;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1191 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1191) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1000;\n    if (has_prev)\n    {\n        _1000 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1000 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1015 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1310 = _1015.uv;\n    VertexData param_6 = _1015;\n    vertex(param_6);\n    _1310 = param_6.uv;\n    mat4 _1023 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1030 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1030;\n    vec4 _1051 = fa_retro_snap(param_7);\n    vec2 param_8 = _1310;\n    vec4 param_9 = _1051;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1023 * _1030).z;\n    fa_pre_r0 = vec3(_1023[0].x, _1023[1].x, _1023[2].x);\n    fa_pre_r1 = vec3(_1023[0].y, _1023[1].y, _1023[2].y);\n    fa_pre_r2 = vec3(_1023[0].z, _1023[1].z, _1023[2].z);\n    gl_Position = _1051;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1000)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1030).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1273 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1273;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_124",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_373",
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
            "inst_name": "_996",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 62,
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
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_175",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _79 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_79 >> 16) & 255), float((_79 >> 8) & 255), float(_79 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _266 = int(fa_skin[0].y);\n    if (_266 < 0)\n    {\n        return;\n    }\n    int param = _266;\n    vec4 _275 = fa_pal_texel(param);\n    int _281 = min(int(_275.x), 64);\n    int _285 = int(_275.y);\n    int _290 = max(int(_275.z), 1);\n    int _294 = int(_275.w);\n    int _297 = _294 & 1;\n    int _298 = 1 + _297;\n    int _302 = _298 + ((_294 >> 1) & 1);\n    if (gl_VertexID >= _285)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _342;\n    for (int i = 0; i < _281; i++)\n    {\n        int param_1 = (_266 + 1) + (i >> 1);\n        vec4 _337 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _342 = _337.xy;\n        }\n        else\n        {\n            _342 = _337.zw;\n        }\n        int _360 = ((int(_342.x) * _285) + gl_VertexID) * _302;\n        int param_2 = _360;\n        int param_3 = _290;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _342.y);\n        if (shading)\n        {\n            if (_297 != 0)\n            {\n                int param_4 = _360 + 1;\n                int param_5 = _290;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _342.y);\n            }\n            if ((_294 & 2) != 0)\n            {\n                int param_6 = _360 + _298;\n                int param_7 = _290;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _342.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _419 = tangent;\n    vec3 _421 = _419.xyz + dt;\n    tangent.x = _421.x;\n    tangent.y = _421.y;\n    tangent.z = _421.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _138 = cross(model[1].xyz, model[2].xyz);\n    float _143 = (dot(model[0].xyz, _138) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_138 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _143, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _143), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_198",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_262",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _273 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _273;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _273 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _273 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _66 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_66 >> 16) & 255), float((_66 >> 8) & 255), float(_66 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _125 = cross(model[1].xyz, model[2].xyz);\n    float _130 = (dot(model[0].xyz, _125) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_125 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _130, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _130), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _425 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _425;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_185",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_243",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _292 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _292;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _292 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _292 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _391 = int(fa_skin[0].y);\n    if (_391 < 0)\n    {\n        return;\n    }\n    int param = _391;\n    vec4 _400 = fa_pal_texel(param);\n    int _406 = min(int(_400.x), 64);\n    int _410 = int(_400.y);\n    int _415 = max(int(_400.z), 1);\n    int _419 = int(_400.w);\n    int _422 = _419 & 1;\n    int _423 = 1 + _422;\n    int _427 = _423 + ((_419 >> 1) & 1);\n    if (gl_VertexID >= _410)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _467;\n    for (int i = 0; i < _406; i++)\n    {\n        int param_1 = (_391 + 1) + (i >> 1);\n        vec4 _462 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _410) + gl_VertexID) * _427;\n        int param_2 = _485;\n        int param_3 = _415;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _467.y);\n        if (shading)\n        {\n            if (_422 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _415;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _467.y);\n            }\n            if ((_419 & 2) != 0)\n            {\n                int param_6 = _485 + _423;\n                int param_7 = _415;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _544 = tangent;\n    vec3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _144 = cross(model[1].xyz, model[2].xyz);\n    float _149 = (dot(model[0].xyz, _144) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_144 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _149, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _149), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _636 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _636;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_204",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "inst_name": "_262",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
