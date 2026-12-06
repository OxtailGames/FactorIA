{
  "format": "factoria.shader/1",
  "engine": "0.45.0",
  "template": "f7875a9e51072bafd104e1fd3899dd358d7c362452671a50a2f43719057907a2",
  "slang": "glsl430",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _150 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _150) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_150 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _57 = fa_mesh_vs_params[11].x > 0.0;\n    bool _65;\n    if (_57)\n    {\n        _65 = p.w > 0.0;\n    }\n    else\n    {\n        _65 = _57;\n    }\n    if (_65)\n    {\n        vec2 _79 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _80 = p;\n        float _83 = p.w;\n        float _94 = p.w;\n        vec2 _95 = (floor(((_80.xy / vec2(_83)) * _79) + vec2(0.5)) / _79) * _94;\n        p.x = _95.x;\n        p.y = _95.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _107;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _107 = uv * p.w;\n    }\n    else\n    {\n        _107 = uv;\n    }\n    return _107;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _230 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _354 = _230.world_pos;\n    fa_world_pos = _354;\n    fa_world_normal = _230.world_normal;\n    fa_world_tangent = _230.world_tangent;\n    fa_vertex_color = _230.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_354, 1.0);\n    vec4 _259 = fa_retro_snap(param_6);\n    vec2 param_7 = _230.uv;\n    vec4 param_8 = _259;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _259;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4956[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[56];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7833;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _7833 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7833 = uv;\n    }\n    return _7833;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1640 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1647;\n    if (!_1640)\n    {\n        _1647 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1647 = _1640;\n    }\n    bool _1655;\n    if (!_1647)\n    {\n        _1655 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1655 = _1647;\n    }\n    bool _1662;\n    if (!_1655)\n    {\n        _1662 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1662 = _1655;\n    }\n    bool _1669;\n    if (!_1662)\n    {\n        _1669 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1669 = _1662;\n    }\n    if (_1669)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1679 = vec4(world_pos, 1.0);\n    float _1685 = dot(fa_mesh_fs_params[16], _1679);\n    if (!(_1685 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1707 = vec2(dot(fa_mesh_fs_params[14], _1679), dot(fa_mesh_fs_params[15], _1679)) / vec2(_1685);\n    int _1711 = int(fa_mesh_fs_params[18].x);\n    int _1715 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1715) + clamp(int(floor(((_1707.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1715 - 1)) * _1711)) + clamp(int(floor(((_1707.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1711 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1791 = fa_cluster_texel(param);\n    return ivec2(int(_1791.x), int(_1791.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6618 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6621 = fwidth(_6618);\n    bool _6624 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6631;\n    if (!_6624)\n    {\n        _6631 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6631 = _6624;\n    }\n    if (_6631)\n    {\n        fa_rt_slope = min(1.5 * _6621, 0.100000001490116119384765625 * _6618);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6647 = fa_cluster_lookup(param);\n    fa_cl_slot = _6647.x;\n    fa_cl_local = _6647.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7817 = fa_linear_to_srgb(param);\n        c = _7817;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7825 = fa_srgb_to_linear(param_1);\n            c = _7825;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _547;\n    if (i.front_facing)\n    {\n        _547 = i.world_normal;\n    }\n    else\n    {\n        _547 = -i.world_normal;\n    }\n    vec3 _571 = normalize(i.world_tangent.xyz - (_547 * dot(_547, i.world_tangent.xyz)));\n    vec3 _598 = normalize(((_571 * m.x) + ((cross(_547, _571) * i.world_tangent.w) * m.y)) + (_547 * m.z));\n    vec3 _601;\n    if (i.front_facing)\n    {\n        _601 = _598;\n    }\n    else\n    {\n        _601 = -_598;\n    }\n    return _601;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7965 = fa_tex_fix(param_2, param_3);\n    vec4 _10364 = base_t;\n    _10364.x = _7965.x;\n    _10364.y = _7965.y;\n    _10364.z = _7965.z;\n    base_t = _10364;\n    vec4 _7979 = (_10364 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10105 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8013 = fa_tex_fix(param_6, param_7);\n        vec3 _8016 = (_8013 * 2.0) - vec3(1.0);\n        vec2 _8021 = _8016.xy * fa_mesh_fs_params[6].x;\n        vec3 _10372 = _8016;\n        _10372.x = _8021.x;\n        _10372.y = _8021.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _10372;\n        _10105 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8051 = fa_tex_fix(param_12, param_13);\n    vec4 _10375 = mrt;\n    _10375.x = _8051.x;\n    _10375.y = _8051.y;\n    _10375.z = _8051.z;\n    mrt = _10375;\n    vec4 _8081 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8081.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8092 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8124 = fa_tex_fix(param_20, param_21);\n    float _10110 = fa_mesh_fs_params[20].x;\n    float _10111 = fa_mesh_fs_params[20].y;\n    float _10114 = fa_mesh_fs_params[20].z;\n    float _10113 = fa_mesh_fs_params[21].w;\n    float _10116 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10110 *= _8092.y;\n            _10111 *= _8092.z;\n            _10113 *= _8081.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10114 *= mrt.x;\n            _10116 *= mrt.w;\n        }\n    }\n    return Surface(_7979.xyz, _7979.w, _10105, clamp(fa_mesh_fs_params[5].x * _8051.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8051.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8092.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8124), _10110, _10111, fa_mesh_fs_params[21].xyz, _10113, _10114, fa_mesh_fs_params[20].w, _10116, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1871 = rect.zw - rect.xy;\n    vec2 _1875 = _1871 * atlas;\n    vec2 _1879 = ddx * _1875;\n    vec2 _1883 = ddy * _1875;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1871), clamp(0.5 * log2(max(max(dot(_1879, _1879), dot(_1883, _1883)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1916 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1923;\n    if (!_1916)\n    {\n        _1923 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1923 = _1916;\n    }\n    if (_1923)\n    {\n        return;\n    }\n    vec3 _1929 = dFdx(world_pos);\n    vec3 _1932 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1936 = fa_cluster_texel(param);\n    int _1940 = int(_1936.w);\n    if (_1940 < 1)\n    {\n        return;\n    }\n    int _1950 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1950;\n    vec4 _1954 = fa_light_texel(param_1);\n    vec2 _1957 = _1954.yz;\n    int _1961 = int(_1954.w);\n    int param_2 = _1950 + 1;\n    vec4 _1966 = fa_light_texel(param_2);\n    float _1967 = _1966.x;\n    int _1973 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1977 = int(_1936.z);\n    vec3 _2242;\n    for (int k = 0; k < _1940; k++)\n    {\n        int _1990 = _1977 + k;\n        int param_3 = _1961 + (_1990 >> 2);\n        int _2007 = (_1950 + 2) + (int(fa_light_texel(param_3)[_1990 & 3]) * 7);\n        int param_4 = _2007 + 6;\n        vec4 _2012 = fa_light_texel(param_4);\n        if (((int(_2012.w + 0.5) >> _1973) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2007;\n        vec4 _2027 = fa_light_texel(param_5);\n        int param_6 = _2007 + 1;\n        vec4 _2032 = fa_light_texel(param_6);\n        int param_7 = _2007 + 2;\n        vec4 _2037 = fa_light_texel(param_7);\n        vec3 _2040 = _2027.xyz;\n        float _2045 = dot(_2040, world_pos) + _2027.w;\n        vec3 _2047 = _2032.xyz;\n        float _2052 = dot(_2047, world_pos) + _2032.w;\n        vec3 _2054 = _2037.xyz;\n        float _2059 = dot(_2054, world_pos) + _2037.w;\n        bool _2064 = abs(_2045) > 0.5;\n        bool _2072;\n        if (!_2064)\n        {\n            _2072 = abs(_2052) > 0.5;\n        }\n        else\n        {\n            _2072 = _2064;\n        }\n        bool _2080;\n        if (!_2072)\n        {\n            _2080 = abs(_2059) > 0.5;\n        }\n        else\n        {\n            _2080 = _2072;\n        }\n        if (_2080)\n        {\n            continue;\n        }\n        float _2095 = clamp(dot(geo_normal, normalize(_2054)) * _2012.z, 0.0, 1.0);\n        if (_2095 <= 0.0)\n        {\n            continue;\n        }\n        float _2115 = (clamp((0.5 - abs(_2059)) * 10.0, 0.0, 1.0) * _2095) * _2012.x;\n        vec2 _2123 = vec2(_2045 + 0.5, 0.5 - _2052);\n        vec2 _2133 = vec2(dot(_2040, _1929), dot(_2047, _1929));\n        vec2 _2143 = vec2(dot(_2040, _1932), dot(_2047, _1932));\n        int param_8 = _2007 + 5;\n        vec4 _2148 = fa_light_texel(param_8);\n        int param_9 = _2007 + 3;\n        vec4 _2153 = fa_light_texel(param_9);\n        int param_10 = _2007 + 4;\n        vec4 _2158 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2148.xyz;\n        bool _2168 = _2153.z > _2153.x;\n        if (_2168)\n        {\n            vec4 param_11 = _2153;\n            vec2 param_12 = _2123;\n            vec2 param_13 = _1957;\n            vec2 param_14 = _2133;\n            vec2 param_15 = _2143;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1967 > 0.5) && (_1967 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2194 = fa_dc_to_linear(param_16);\n                vec4 _10193 = tx;\n                _10193.x = _2194.x;\n                _10193.y = _2194.y;\n                _10193.z = _2194.z;\n                tx = _10193;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2115 * tex_a) * _2148.w, 0.0, 1.0)));\n        if (_2158.z > _2158.x)\n        {\n            vec4 param_17 = _2158;\n            vec2 param_18 = _2123;\n            vec2 param_19 = _1957;\n            vec2 param_20 = _2133;\n            vec2 param_21 = _2143;\n            vec4 _2238 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1967 > 1.5)\n            {\n                vec3 param_22 = _2238.xyz;\n                vec3 _2248 = fa_dc_to_srgb(param_22);\n                _2242 = _2248;\n            }\n            else\n            {\n                _2242 = _2238.xyz;\n            }\n            vec3 _2257 = (_2242 * 2.0) - vec3(1.0);\n            vec2 _2262 = _2257.xy * _2012.y;\n            vec3 _2284 = (normalize(_2040) * _2262.x) + (normalize(_2047) * _2262.y);\n            vec3 _2287 = normalize(normal);\n            normal = normalize(mix(_2287, normalize((_2287 * max(_2257.z, 0.0500000007450580596923828125)) + (_2284 - (_2287 * dot(_2287, _2284)))), vec3(clamp(_2115 * (_2168 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _636 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _639;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _639 = _636 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _639 = _636 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_639)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4881 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4889 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4892 = int(_4881);\n    int _4895 = int(_4889);\n    float _4905 = _4889 - float(_4895);\n    int _4960 = (_4892 * 9) + _4895;\n    int _4980 = ((_4892 + 1) * 9) + _4895;\n    return mix(mix(_4956[_4960], _4956[_4960 + 1], _4905), mix(_4956[_4980], _4956[_4980 + 1], _4905), _4881 - float(_4892));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10028 = false;\n    float _10029 = 1.0;\n    float _10030 = 1.0;\n    float _10031 = 1.0;\n    float _10032 = 0.0;\n    float _10033 = 0.0;\n    float _10034 = 0.0;\n    float _10035 = 0.0;\n    float _10037 = 1.0;\n    bool _10038 = false;\n    vec3 _10039 = vec3(0.0);\n    float _10040 = 1.0;\n    float _10041 = 1.0;\n    float _10042 = 1.0;\n    float _10043 = 0.0;\n    float _10044 = 0.0;\n    vec3 _10045 = vec3(1.0, 0.0, 0.0);\n    vec3 _10046 = vec3(0.0, 0.0, 1.0);\n    float _10047 = 1.0;\n    float _10048 = 1.0;\n    float _5030 = clamp(s.specular, 0.0, 1.0);\n    float _5034 = clamp(s.ior, 1.0, 3.0);\n    bool _5039 = (_5030 != 1.0) || (_5034 != 1.5);\n    bool _5048;\n    if (!_5039)\n    {\n        _5048 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5048 = _5039;\n    }\n    if (_5048)\n    {\n        float _5056 = (_5034 - 1.0) / (_5034 + 1.0);\n        f0 = mix(min(vec3(_5056 * _5056) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5030, s.albedo, vec3(metallic));\n        _10029 = mix(_5030, 1.0, metallic);\n        _10028 = true;\n    }\n    float _5083 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5083 > 0.0)\n    {\n        float _5091 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10032 = _5083;\n        _10033 = _5091;\n        float _5098 = _5091 * _5091;\n        _10034 = _5098;\n        _10035 = _5098 * _5098;\n        float _5110 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10037 = _5110;\n        _10030 = 1.0 - (_5083 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5110, 0.0, 1.0), 5.0))));\n        _10028 = true;\n    }\n    vec3 _5129 = max(s.sheen_color, vec3(0.0));\n    float _5138 = max(_5129.x, max(_5129.y, _5129.z));\n    if (_5138 > 0.0)\n    {\n        float _5146 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10038 = true;\n        _10039 = _5129;\n        _10040 = _5146;\n        _10041 = _5146 * _5146;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5146;\n        float _5163 = fa_sheen_albedo(param, param_1);\n        _10043 = _5163;\n        _10042 = 1.0 - min(_5138 * _5163, 1.0);\n        _10028 = true;\n    }\n    _10031 = _10030 * _10042;\n    float _5182 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5182 != 0.0)\n    {\n        vec3 _5197 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5197;\n        if (dot(_5197, _5197) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5209 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5209.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5209.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5209.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5213 = t;\n        vec3 _5214 = normalize(_5213);\n        t = _5214;\n        vec3 _5239 = normalize((_5214 * cos(s.anisotropy_rotation)) + ((cross(n, _5214) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10045 = _5239;\n        _10046 = cross(n, _5239);\n        float _5249 = roughness * roughness;\n        float _5255 = mix(_5249, 1.0, _5182 * _5182);\n        bool _5257 = _5182 > 0.0;\n        _10047 = _5257 ? _5255 : _5249;\n        _10048 = _5257 ? _5249 : _5255;\n        _10044 = _5182;\n        _10028 = true;\n    }\n    return FaLayers(_10028, _10029, _10030, _10031, _10032, _10033, _10034, _10035, i.world_normal, _10037, _10038, _10039, _10040, _10041, _10042, _10043, _10044, _10045, _10046, _10047, _10048);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4048 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4048;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4694 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4699 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4694 > 0.0005000000237487256526947021484375)\n    {\n        if (_4699)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4694;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4694;\n        }\n    }\n    bool _4750 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4750)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4781 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4781)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4699 || _4750) || _4781)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4068 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4071 = _4068.x;\n    float _4073 = _4068.z;\n    vec2 e = vec2(_4071, _4073);\n    if (_4068.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4073)) * ((_4071 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4071)) * ((_4073 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8234 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8239 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8244 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8249 = fa_light_texel(param_3);\n    bool _8252 = _8249.z < 0.5;\n    bool _8260;\n    if (!_8252)\n    {\n        _8260 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8260 = _8252;\n    }\n    if (_8260)\n    {\n        return vec3(0.0);\n    }\n    float _8267 = max(_8234.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8270 = _8239.xyz;\n    vec3 _8274 = _8234.xyz;\n    vec3 _8278 = (fa_world_pos - _8274) / vec3(_8267);\n    vec3 _8287 = min(_8278 + vec3(0.5), (_8270 - vec3(0.5)) - _8278);\n    float _8296 = min(_8287.x, min(_8287.y, _8287.z));\n    if (!(_8296 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8311 = _8270 - vec3(1.0);\n    vec3 _8312 = clamp(_8278, vec3(0.0), _8311);\n    vec3 _8320 = min(floor(_8312), max(_8270 - vec3(2.0), vec3(0.0)));\n    vec3 _8324 = _8312 - _8320;\n    vec3 _8335 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8267));\n    int _8340 = int(_8244.y + 0.5);\n    float _8345 = 0.3257350027561187744140625 * n.y;\n    float _8349 = 0.3257350027561187744140625 * n.z;\n    float _8353 = 0.3257350027561187744140625 * n.x;\n    float _8360 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8367 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8376 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8383 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8396 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8403 = 8 + int(_8249.w);\n    float _8430;\n    float _8443;\n    float _8457;\n    for (int k = 0; k < _8403; k++)\n    {\n        float _8416 = float(k & 1);\n        float _8420 = float((k >> 1) & 1);\n        float _8424 = float((k >> 2) & 1);\n        if (_8416 > 0.5)\n        {\n            _8430 = _8324.x;\n        }\n        else\n        {\n            _8430 = 1.0 - _8324.x;\n        }\n        if (_8420 > 0.5)\n        {\n            _8443 = _8324.y;\n        }\n        else\n        {\n            _8443 = 1.0 - _8324.y;\n        }\n        if (_8424 > 0.5)\n        {\n            _8457 = _8324.z;\n        }\n        else\n        {\n            _8457 = 1.0 - _8324.z;\n        }\n        float _8467 = (_8430 * _8443) * _8457;\n        if (!(_8467 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8480 = min(_8320 + vec3(_8416, _8420, _8424), _8311);\n        int _8500 = int(((_8244.x + _8480.x) + (_8239.x * (_8480.y + (_8239.y * _8480.z)))) + 0.5);\n        vec2 _8515 = vec2(float(_8500 % _8340) * 10.0, 1024.0 + (float(_8500 / _8340) * 11.0));\n        vec2 param_4 = _8515 + vec2(9.5, 10.5);\n        vec4 _8523 = fa_gi_fetch(param_4);\n        bool _8526 = _8523.y < 0.5;\n        bool _8535;\n        if (!_8526)\n        {\n            _8535 = _8523.x > _8249.y;\n        }\n        else\n        {\n            _8535 = _8526;\n        }\n        if (_8535)\n        {\n            continue;\n        }\n        vec3 _8547 = _8335 - (_8274 + (_8480 * _8267));\n        float _8550 = length(_8547);\n        vec3 _8556 = _8547 / vec3(max(_8550, 9.9999997473787516355514526367188e-05));\n        float _8566 = max(9.9999997473787516355514526367188e-05, (dot(-_8556, n) + 1.0) * 0.5);\n        float w = _8467 * (_8566 * _8566);\n        vec3 param_5 = _8556;\n        vec2 param_6 = (_8515 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8585 = fa_gi_fetch(param_6);\n        float _8592 = _8550 / max(_8244.z, 9.9999997473787516355514526367188e-05);\n        float _8595 = _8585.x;\n        if (_8592 > _8595)\n        {\n            float _8608 = max(_8585.y - (_8595 * _8595), 0.0);\n            float _8613 = _8592 - _8595;\n            float _8622 = _8608 / max(_8608 + (_8613 * _8613), 9.9999999600419720025001879548654e-13);\n            w *= ((_8622 * _8622) * _8622);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8515 + vec2(0.5, 10.5);\n        vec2 param_8 = _8515 + vec2(1.5, 10.5);\n        vec2 param_9 = _8515 + vec2(2.5, 10.5);\n        vec2 param_10 = _8515 + vec2(3.5, 10.5);\n        vec2 param_11 = _8515 + vec2(4.5, 10.5);\n        vec2 param_12 = _8515 + vec2(5.5, 10.5);\n        vec2 param_13 = _8515 + vec2(6.5, 10.5);\n        vec2 param_14 = _8515 + vec2(7.5, 10.5);\n        vec2 param_15 = _8515 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8345)) + (fa_gi_fetch(param_9).xyz * _8349)) + (fa_gi_fetch(param_10).xyz * _8353)) + (fa_gi_fetch(param_11).xyz * _8360)) + (fa_gi_fetch(param_12).xyz * _8367)) + (fa_gi_fetch(param_13).xyz * _8376)) + (fa_gi_fetch(param_14).xyz * _8383)) + (fa_gi_fetch(param_15).xyz * _8396)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8296 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8746;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8746 = _8249.x;\n    }\n    else\n    {\n        _8746 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8244.w * _8746);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _8770 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _8775 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8780 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8780) && (k < 8); k++)\n    {\n        int param = _8775 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8770;\n        vec3 _8805 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8810 = param_3 * left;\n        acc += (_8805 * _8810);\n        left -= _8810;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _8839 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8839;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _8881 = vec4(fa_world_pos, 1.0);\n        vec2 _8900 = vec2(dot(fa_mesh_fs_params[26], _8881), dot(fa_mesh_fs_params[27], _8881)) / vec2(max(dot(fa_mesh_fs_params[28], _8881), 9.9999997473787516355514526367188e-05));\n        float _8909;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8909 = (_8900.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8909 = 0.5 - (_8900.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_8900.x * 0.5) + 0.5, _8909) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6588;\n    if (fa_lm.z > 0.5)\n    {\n        _6588 = 0.0;\n    }\n    else\n    {\n        _6588 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6599 = _6588 < 1.0;\n    bool _6605;\n    if (_6599)\n    {\n        int param = li;\n        _6605 = fa_light_baked(param);\n    }\n    else\n    {\n        _6605 = _6599;\n    }\n    return _6605 ? _6588 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _889 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _902 = (c - (ru * hx)) - p;\n        vec3 _908 = ru * (2.0 * hx);\n        float _914 = max(dot(_908, _908), 9.9999999392252902907785028219223e-09);\n        float _918 = dot(_902, _908);\n        float t = clamp((-_918) / _914, 0.0, 1.0);\n        if (_889)\n        {\n            float _933 = dot(r, _908);\n            float _939 = _914 - (_933 * _933);\n            if (abs(_939) > (9.9999997473787516355514526367188e-06 * _914))\n            {\n                t = clamp(((dot(r, _902) * _933) - _918) / _939, 0.0, 1.0);\n            }\n        }\n        return (p + _902) + (_908 * t);\n    }\n    vec3 q = p;\n    float _971 = dot(r, axis);\n    bool _979;\n    if (_889)\n    {\n        _979 = abs(_971) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _979 = _889;\n    }\n    if (_979)\n    {\n        float _989 = dot(c - p, axis) / _971;\n        if (_989 > 0.0)\n        {\n            q = p + (r * _989);\n        }\n    }\n    vec3 _1002 = q - c;\n    vec2 xy = vec2(dot(_1002, ru), dot(_1002, uu));\n    if (shape > 0.5)\n    {\n        float _1017 = length(xy);\n        if (_1017 > hx)\n        {\n            xy *= (hx / _1017);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _656 = abs(d);\n    float _658 = _656.x;\n    float _660 = _656.y;\n    bool _661 = _658 >= _660;\n    bool _669;\n    if (_661)\n    {\n        _669 = _658 >= _656.z;\n    }\n    else\n    {\n        _669 = _661;\n    }\n    int _670;\n    if (_669)\n    {\n        _670 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _684;\n        if (_660 >= _656.z)\n        {\n            _684 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _684 = (d.z > 0.0) ? 4 : 5;\n        }\n        _670 = _684;\n    }\n    return _670;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _809 = dot(d, right);\n    float _813 = dot(d, up);\n    float _824;\n    if (((_809 * _809) + (_813 * _813)) > 1.0000000133514319600180897396058e-10)\n    {\n        _824 = atan(_813, _809) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _824 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_824 - floor(_824)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1055 = fa_light_base(param);\n    bool _1059 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1055;\n    vec4 _1063 = fa_light_texel(param_1);\n    int param_2 = _1055 + 1;\n    vec4 _1068 = fa_light_texel(param_2);\n    float _1071 = _1068.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1083 = _1059 && (_1071 > 2.5);\n    fa_light_is_area = _1083;\n    bool _1085 = _1071 < 0.5;\n    vec3 l;\n    if (_1085)\n    {\n        l = normalize(_1063.xyz);\n        if (_1059)\n        {\n            int param_3 = _1055 + 6;\n            vec4 _1099 = fa_light_texel(param_3);\n            if (_1099.z > 0.5)\n            {\n                int param_4 = _1055 + 4;\n                vec4 _1109 = fa_light_texel(param_4);\n                int param_5 = _1055 + 5;\n                vec4 _1114 = fa_light_texel(param_5);\n                vec2 param_6 = _1099.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1109.xyz) * _1109.w, (-dot(world_pos, _1114.xyz)) * _1114.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1144 = _1063.xyz;\n        vec3 _1146 = _1144 - world_pos;\n        vec3 to_light = _1146;\n        float _1149 = length(_1146);\n        float reach = _1149;\n        bool front = true;\n        if (_1083)\n        {\n            int param_8 = _1055 + 7;\n            reach = max(_1149 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1055 + 4;\n            vec4 _1173 = fa_light_texel(param_9);\n            int param_10 = _1055 + 5;\n            vec4 _1178 = fa_light_texel(param_10);\n            int param_11 = _1055 + 6;\n            vec4 _1183 = fa_light_texel(param_11);\n            float _1184 = _1183.w;\n            int param_12 = _1055 + 2;\n            vec3 _1191 = normalize(fa_light_texel(param_12).xyz);\n            bool _1193 = _1184 > 1.5;\n            bool _1201;\n            if (!_1193)\n            {\n                _1201 = dot(_1191, to_light) < 0.0;\n            }\n            else\n            {\n                _1201 = _1193;\n            }\n            front = _1201;\n            vec3 r = vec3(0.0);\n            vec3 _1210 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1214 = dot(n, n) > 0.5;\n            bool _1222;\n            if (_1214)\n            {\n                _1222 = dot(_1210, _1210) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1222 = _1214;\n            }\n            if (_1222)\n            {\n                r = reflect(-normalize(_1210), normalize(n));\n            }\n            vec3 param_13 = _1144;\n            vec3 param_14 = _1191;\n            vec3 param_15 = _1173.xyz;\n            vec3 param_16 = _1178.xyz;\n            float param_17 = _1173.w;\n            float param_18 = _1178.w;\n            float param_19 = _1184;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1258 = length(to_light);\n        dist = _1258;\n        l = to_light / vec3(max(_1258, 9.9999997473787516355514526367188e-05));\n        float _1272 = reach / max(_1063.w, 0.001000000047497451305389404296875);\n        float _1278 = clamp(1.0 - (_1272 * _1272), 0.0, 1.0);\n        float _1280;\n        if (front)\n        {\n            _1280 = _1278 * _1278;\n        }\n        else\n        {\n            _1280 = 0.0;\n        }\n        atten = _1280;\n        bool _1291 = _1071 < 2.5;\n        if ((_1071 > 1.5) && _1291)\n        {\n            int param_22 = _1055 + 2;\n            vec4 _1299 = fa_light_texel(param_22);\n            float _1309 = _1299.w;\n            int param_23 = _1055 + 3;\n            vec4 _1314 = fa_light_texel(param_23);\n            float _1315 = _1314.x;\n            float cos_inner = _1315;\n            if (_1315 > 1.5)\n            {\n                cos_inner = mix(_1309, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1309, cos_inner, dot(-l, normalize(_1299.xyz)));\n        }\n        if (_1059 && (_1071 < 1.5))\n        {\n            int param_24 = _1055 + 6;\n            vec4 _1339 = fa_light_texel(param_24);\n            if (_1339.z > 0.5)\n            {\n                vec3 _1347 = -to_light;\n                int param_25 = _1055 + 4;\n                int param_26 = _1055 + 5;\n                vec3 _1361 = fa_light_texel(param_25).xyz;\n                vec3 _1365 = fa_light_texel(param_26).xyz;\n                vec3 _1374 = vec3(dot(_1347, _1361), dot(_1347, _1365), dot(_1347, cross(_1361, _1365)));\n                vec3 param_27 = _1374;\n                int _1378 = fa_cube_face(param_27);\n                int param_28 = _1378;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1405 = vec2(dot(_1374, cross(param_29, param_30)), dot(_1374, param_30)) / vec2(max(dot(_1374, param_29), 9.9999997473787516355514526367188e-05));\n                int _1409 = _1378 / 3;\n                vec2 param_31 = _1339.xy + (vec2(float(_1378 - (_1409 * 3)), float(_1409)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1405.x), 0.5 - (0.5 * _1405.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1055 + 7;\n            vec4 _1439 = fa_light_texel(param_33);\n            if (_1439.z > 0.5)\n            {\n                int param_34 = _1055 + 2;\n                int param_35 = _1055 + 4;\n                int param_36 = _1055 + 5;\n                vec2 param_37 = _1439.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1059 && _1291)\n            {\n                int param_42 = _1055 + 6;\n                vec4 _1486 = fa_light_texel(param_42);\n                int param_43 = _1055 + 7;\n                vec4 _1491 = fa_light_texel(param_43);\n                bool _1494 = _1486.z > 0.5;\n                bool _1501;\n                if (!_1494)\n                {\n                    _1501 = _1491.z > 0.5;\n                }\n                else\n                {\n                    _1501 = _1494;\n                }\n                if (_1501)\n                {\n                    int param_44 = _1055 + 2;\n                    vec4 _1508 = fa_light_texel(param_44);\n                    vec3 _1512 = normalize(_1508.xyz);\n                    int param_45 = _1055 + 4;\n                    vec4 _1517 = fa_light_texel(param_45);\n                    int param_46 = _1055 + 5;\n                    vec4 _1522 = fa_light_texel(param_46);\n                    if (_1494)\n                    {\n                        vec3 _1530 = -to_light;\n                        float _1537 = _1508.w;\n                        float _1553 = 0.5 / max(dot(_1530, _1512) * (sqrt(max(1.0 - (_1537 * _1537), 0.0)) / max(_1537, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1486.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1530, _1517.xyz) * _1553), 0.5 - (dot(_1530, _1522.xyz) * _1553));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1491.z > 0.5)\n                    {\n                        vec2 param_49 = _1491.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1512;\n                        vec3 param_52 = _1517.xyz;\n                        vec3 param_53 = _1522.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10016 = _1068.xyz * atten;\n    if (_1059)\n    {\n        _10016 *= fa_light_tint;\n    }\n    int _1622;\n    if (_1085)\n    {\n        _1622 = 0;\n    }\n    else\n    {\n        _1622 = ((_1071 > 1.5) && (_1071 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10016, atten, 1.0, dist, _1622);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2348;\n    if (i == 0)\n    {\n        _2348 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2364;\n        if (i == 1)\n        {\n            _2364 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2372;\n            if (i == 2)\n            {\n                _2372 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2372 = fa_shadows[24].w;\n            }\n            _2364 = _2372;\n        }\n        _2348 = _2364;\n    }\n    return _2348;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2405 = fa_shadow_depth(param, param_1);\n    float _2409;\n    if (conv.x < 0.5)\n    {\n        _2409 = _2405;\n    }\n    else\n    {\n        _2409 = (conv.y * conv.z) / (conv.z - (_2405 * (conv.z - conv.y)));\n    }\n    return _2409;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2455 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2461 = vec2(cos(_2455), sin(_2455));\n    vec2 dir = _2461;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2470;\n        if (k < 0.0)\n        {\n            _2470 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2470 = k;\n        }\n        float _2489 = clamp((_2470 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2508 = sqrt((float(i) + 0.5) * 0.0625) * _2489;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2508));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2522 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2522 < (zr - (_2508 * plane)))\n            {\n                sum += _2522;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2550 = sum / cnt;\n        float _2560;\n        if (k < 0.0)\n        {\n            _2560 = (-k) / max(_2550, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2560 = k;\n        }\n        radius = clamp(((max(zr - _2550, 0.0) * unit) * _2560) / texel_m, 1.5, 16.0);\n        dir = _2461;\n    }\n    float lit = 0.0;\n    int _2586 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2586; i_1++)\n    {\n        float _2605 = sqrt((float(i_1) + 0.5) / float(_2586)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2605));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2605 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2586);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2651 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2656 = clamp(dot(n, l), 0.0, 1.0);\n    float _2662 = sqrt(1.0 - (_2656 * _2656));\n    float _2670 = min(_2662 / max(_2656, 0.20000000298023223876953125), 4.0);\n    float _2675;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2675 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2675 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2700 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2675 * _2662)), 1.0);\n    float _2707 = _2700.x;\n    bool _2710 = _2707 < fa_shadows[ci * 1 + 16].x;\n    bool _2719;\n    if (!_2710)\n    {\n        _2719 = _2707 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2719 = _2710;\n    }\n    bool _2728;\n    if (!_2719)\n    {\n        _2728 = _2700.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2728 = _2719;\n    }\n    bool _2737;\n    if (!_2728)\n    {\n        _2737 = _2700.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2737 = _2728;\n    }\n    bool _2744;\n    if (!_2737)\n    {\n        _2744 = _2700.z > 1.0;\n    }\n    else\n    {\n        _2744 = _2737;\n    }\n    if (_2744)\n    {\n        return -1.0;\n    }\n    float _2752;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2752 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2752 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2700.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2700.z - ((_2752 * (1.0 + (0.5 * _2670))) / _2651);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2651;\n    float param_5 = _2651 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2670, 3.0)) * 0.5) / _2651;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3130 = int(fa_shadows[25].x + 0.5);\n    if (_3130 < 1)\n    {\n        return 1.0;\n    }\n    float _3145 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3130 - 1;\n    if (_3145 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3157 = _3130 > 1;\n    bool _3164;\n    if (_3157)\n    {\n        _3164 = _3145 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3164 = _3157;\n    }\n    if (_3164)\n    {\n        ci = 1;\n    }\n    bool _3168 = _3130 > 2;\n    bool _3175;\n    if (_3168)\n    {\n        _3175 = _3145 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3175 = _3168;\n    }\n    if (_3175)\n    {\n        ci = 2;\n    }\n    bool _3179 = _3130 > 3;\n    bool _3186;\n    if (_3179)\n    {\n        _3186 = _3145 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3186 = _3179;\n    }\n    if (_3186)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3197 = min(_3130, 4);\n    float _3238;\n    for (int c = ci; c < _3197; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3217 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3217;\n            break;\n        }\n        if (_3217 < 0.0)\n        {\n            continue;\n        }\n        s = _3217;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3238 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3238 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3257 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3238, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3145 - (fa_shadow_split_at(param_7) - _3257)) / _3257, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3289;\n        if ((ci + 1) < _3130)\n        {\n            _3289 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3289 = 1.0;\n        }\n        s = mix(s, _3289, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3397 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3403;\n    if (_3397)\n    {\n        _3403 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3403 = _3397;\n    }\n    if (_3403)\n    {\n        float _3417 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3425 = vec4(fa_world_pos, 1.0);\n        float _3431 = dot(fa_mesh_fs_params[28], _3425);\n        if (_3431 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3450 = vec2(dot(fa_mesh_fs_params[26], _3425), dot(fa_mesh_fs_params[27], _3425)) / vec2(_3431);\n            float _3455 = (_3450.x * 0.5) + 0.5;\n            float _3459;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3459 = (_3450.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3459 = 0.5 - (_3450.y * 0.5);\n            }\n            bool _3475 = _3455 >= 0.0;\n            bool _3481;\n            if (_3475)\n            {\n                _3481 = _3455 < 1.0;\n            }\n            else\n            {\n                _3481 = _3475;\n            }\n            bool _3487;\n            if (_3481)\n            {\n                _3487 = _3459 >= 0.0;\n            }\n            else\n            {\n                _3487 = _3481;\n            }\n            bool _3493;\n            if (_3487)\n            {\n                _3493 = _3459 < 1.0;\n            }\n            else\n            {\n                _3493 = _3487;\n            }\n            if (_3493)\n            {\n                vec4 _3518 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3455, _3459) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3521 = _3518.w > 0.5;\n                bool _3537;\n                if (_3521)\n                {\n                    _3537 = abs(_3417 - _3518.x) <= (((0.00200000009499490261077880859375 * _3417) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3537 = _3521;\n                }\n                if (_3537)\n                {\n                    rt_hit = true;\n                    rt_vis = _3518.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3544 = !rt_hit;\n    bool _3551;\n    if (!_3544)\n    {\n        _3551 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3551 = _3544;\n    }\n    if (_3551)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3567;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3567 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3567 = rt_vis;\n        }\n        return _3567;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3590 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3593 = _3590.w > 0.5;\n    bool _3603;\n    if (_3593)\n    {\n        _3603 = abs(d - _3590.x) <= tol;\n    }\n    else\n    {\n        _3603 = _3593;\n    }\n    if (_3603)\n    {\n        best = min(best, mod(floor(_3590.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2810 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2817;\n    if (!_2810)\n    {\n        _2817 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2817 = _2810;\n    }\n    if (_2817)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2830 = fa_light_texel(param);\n    float _2831 = _2830.x;\n    if (_2831 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2840 = int(_2831 + 0.5);\n    int param_1 = _2840;\n    vec4 _2844 = fa_light_texel(param_1);\n    int param_2 = _2840 + 1;\n    vec4 _2849 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2852 = _2844.y;\n    if (_2852 > 0.0)\n    {\n        float _2869 = 1.0 - smoothstep(0.75 * _2852, _2852, length(world - fa_shadows[27].xyz));\n        fade = _2869;\n        if (_2869 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2844.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2893 = (_2840 + 2) + (face * 6);\n    int param_4 = _2893;\n    int param_5 = _2893 + 1;\n    int param_6 = _2893 + 3;\n    vec4 _2907 = fa_light_texel(param_6);\n    int param_7 = _2893 + 4;\n    vec4 _2912 = fa_light_texel(param_7);\n    int param_8 = _2893 + 5;\n    vec4 _2917 = fa_light_texel(param_8);\n    float _2929 = _2917.x * max(dot(_2907, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2934 = clamp(dot(n, l), 0.0, 1.0);\n    float _2957 = clamp(dot(n, _2907.xyz), -1.0, 1.0);\n    float _2976 = min(sqrt(1.0 - (_2957 * _2957)) / max(abs(dot(n, world - lpos)) / max(dot(_2907, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2979 = _2849.y;\n    float _2981;\n    if (_2979 > 0.0)\n    {\n        _2981 = _2979;\n    }\n    else\n    {\n        _2981 = 1.5 * _2929;\n    }\n    vec4 _3001 = vec4(world + (n * (_2981 * sqrt(1.0 - (_2934 * _2934)))), 1.0);\n    float _3005 = dot(_2907, _3001);\n    float _3008 = _2917.y;\n    if (_3005 < _3008)\n    {\n        return 1.0;\n    }\n    vec2 _3023 = vec2(dot(fa_light_texel(param_4), _3001), dot(fa_light_texel(param_5), _3001)) / vec2(_3005);\n    float _3025 = _3023.x;\n    bool _3028 = _3025 < _2912.x;\n    bool _3037;\n    if (!_3028)\n    {\n        _3037 = _3025 > _2912.z;\n    }\n    else\n    {\n        _3037 = _3028;\n    }\n    bool _3046;\n    if (!_3037)\n    {\n        _3046 = _3023.y < _2912.y;\n    }\n    else\n    {\n        _3046 = _3037;\n    }\n    bool _3055;\n    if (!_3046)\n    {\n        _3055 = _3023.y > _2912.w;\n    }\n    else\n    {\n        _3055 = _3046;\n    }\n    if (_3055)\n    {\n        return 1.0;\n    }\n    float _3061 = _2849.x;\n    float _3063;\n    if (_3061 > 0.0)\n    {\n        _3063 = _3061;\n    }\n    else\n    {\n        _3063 = 1.5 * _2929;\n    }\n    vec2 param_9 = _3023;\n    vec4 param_10 = _2912;\n    float param_11 = _3005 - (_3063 * (1.0 + (0.5 * _2976)));\n    float param_12 = _2929;\n    float param_13 = 1.0;\n    float param_14 = _2917.z * 0.25;\n    float param_15 = (_2929 * min(_2976, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3008, _2917.z);\n    int param_17 = int(_2844.z + 0.5);\n    float param_18 = _2844.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3623 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3629;\n    if (_3623)\n    {\n        _3629 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3629 = _3623;\n    }\n    bool _3635;\n    if (_3629)\n    {\n        _3635 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3635 = _3629;\n    }\n    if (_3635)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3647 = fa_light_texel(param);\n        float _3648 = _3647.z;\n        if (_3648 > 0.5)\n        {\n            traced = true;\n            float _3661 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3667 = ((0.00200000009499490261077880859375 * _3661) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3673 = vec4(world, 1.0);\n            float _3678 = dot(fa_mesh_fs_params[28], _3673);\n            if (_3678 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3695 = vec2(dot(fa_mesh_fs_params[26], _3673), dot(fa_mesh_fs_params[27], _3673)) / vec2(_3678);\n                float _3700 = (_3695.x * 0.5) + 0.5;\n                float _3704;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3704 = (_3695.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3704 = 0.5 - (_3695.y * 0.5);\n                }\n                bool _3720 = _3700 >= 0.0;\n                bool _3726;\n                if (_3720)\n                {\n                    _3726 = _3700 < 1.0;\n                }\n                else\n                {\n                    _3726 = _3720;\n                }\n                bool _3732;\n                if (_3726)\n                {\n                    _3732 = _3704 >= 0.0;\n                }\n                else\n                {\n                    _3732 = _3726;\n                }\n                bool _3738;\n                if (_3732)\n                {\n                    _3738 = _3704 < 1.0;\n                }\n                else\n                {\n                    _3738 = _3732;\n                }\n                if (_3738)\n                {\n                    ivec2 _3745 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3756 = clamp(ivec2(vec2(_3700, _3704) * fa_mesh_fs_params[24].zw), ivec2(0), _3745 - ivec2(1));\n                    float _3760;\n                    if (_3648 < 1.5)\n                    {\n                        _3760 = 1.0;\n                    }\n                    else\n                    {\n                        _3760 = (_3648 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3775 = texelFetch(fa_screen_tex_fa_shadow_smp, _3756, 0);\n                    bool _3778 = _3775.w > 0.5;\n                    bool _3788;\n                    if (_3778)\n                    {\n                        _3788 = abs(_3661 - _3775.x) <= _3667;\n                    }\n                    else\n                    {\n                        _3788 = _3778;\n                    }\n                    if (_3788)\n                    {\n                        best = mod(floor(_3775.z / _3760), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3756 + ivec2(-1);\n                        ivec2 param_2 = _3745;\n                        float param_3 = _3661;\n                        float param_4 = _3667;\n                        float param_5 = _3760;\n                        float param_6 = best;\n                        float _3814 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3814;\n                        ivec2 param_7 = _3756 + ivec2(0, -1);\n                        ivec2 param_8 = _3745;\n                        float param_9 = _3661;\n                        float param_10 = _3667;\n                        float param_11 = _3760;\n                        float param_12 = _3814;\n                        float _3829 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3829;\n                        ivec2 param_13 = _3756 + ivec2(1, -1);\n                        ivec2 param_14 = _3745;\n                        float param_15 = _3661;\n                        float param_16 = _3667;\n                        float param_17 = _3760;\n                        float param_18 = _3829;\n                        float _3844 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3844;\n                        ivec2 param_19 = _3756 + ivec2(-1, 0);\n                        ivec2 param_20 = _3745;\n                        float param_21 = _3661;\n                        float param_22 = _3667;\n                        float param_23 = _3760;\n                        float param_24 = _3844;\n                        float _3859 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3859;\n                        ivec2 param_25 = _3756 + ivec2(1, 0);\n                        ivec2 param_26 = _3745;\n                        float param_27 = _3661;\n                        float param_28 = _3667;\n                        float param_29 = _3760;\n                        float param_30 = _3859;\n                        float _3874 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3874;\n                        ivec2 param_31 = _3756 + ivec2(-1, 1);\n                        ivec2 param_32 = _3745;\n                        float param_33 = _3661;\n                        float param_34 = _3667;\n                        float param_35 = _3760;\n                        float param_36 = _3874;\n                        float _3889 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3889;\n                        ivec2 param_37 = _3756 + ivec2(0, 1);\n                        ivec2 param_38 = _3745;\n                        float param_39 = _3661;\n                        float param_40 = _3667;\n                        float param_41 = _3760;\n                        float param_42 = _3889;\n                        float _3904 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3904;\n                        ivec2 param_43 = _3756 + ivec2(1);\n                        ivec2 param_44 = _3745;\n                        float param_45 = _3661;\n                        float param_46 = _3667;\n                        float param_47 = _3760;\n                        float param_48 = _3904;\n                        float _3919 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3919;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3922 = !traced;\n    bool _3929;\n    if (!_3922)\n    {\n        _3929 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3929 = _3922;\n    }\n    if (_3929)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5802 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5809;\n    if (!_5802)\n    {\n        _5809 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5809 = _5802;\n    }\n    if (_5809)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5822 = fa_light_texel(param);\n    float _5823 = _5822.y;\n    float len = _5823;\n    if (_5823 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5835 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5844 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5835);\n    if (_5844 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5850 = len;\n    float _5853 = min(_5850, 0.89999997615814208984375 * dist);\n    len = _5853;\n    float _5858 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5835);\n    float _5863 = _5858 + (0.5 * _5853);\n    vec3 _5869 = world + (gn * _5858);\n    float _5871 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5932;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5886 = (float(k) + _5871) * 0.083333335816860198974609375;\n        vec3 _5894 = _5869 + (l * (_5886 * len));\n        vec4 _5900 = vec4(_5894, 1.0);\n        float _5905 = dot(fa_mesh_fs_params[28], _5900);\n        if (_5905 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5923 = vec2(dot(fa_mesh_fs_params[26], _5900), dot(fa_mesh_fs_params[27], _5900)) / vec2(_5905);\n        float _5927 = _5923.x * 0.5;\n        float _5928 = _5927 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5932 = (_5923.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5932 = 0.5 - (_5923.y * 0.5);\n        }\n        bool _5948 = _5928 < 0.0;\n        bool _5955;\n        if (!_5948)\n        {\n            _5955 = _5928 >= 1.0;\n        }\n        else\n        {\n            _5955 = _5948;\n        }\n        bool _5962;\n        if (!_5955)\n        {\n            _5962 = _5932 < 0.0;\n        }\n        else\n        {\n            _5962 = _5955;\n        }\n        bool _5969;\n        if (!_5962)\n        {\n            _5969 = _5932 >= 1.0;\n        }\n        else\n        {\n            _5969 = _5962;\n        }\n        if (_5969)\n        {\n            break;\n        }\n        vec4 _5993 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5928, _5932) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5993.w < 0.5)\n        {\n            continue;\n        }\n        float _6011 = (dot(fa_mesh_fs_params[29].xyz, _5894) + fa_mesh_fs_params[29].w) - _5993.x;\n        if ((_6011 > _5858) && (_6011 < _5863))\n        {\n            occ = max(occ, (1.0 - (_5886 * _5886)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5928, 0.5 - _5927), min(_5932, 1.0 - _5932))));\n        }\n    }\n    return 1.0 - (occ * _5844);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6673 = fa_baked_keep(param);\n    if (_6673 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6699 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10085 = _6699.color;\n    float _10086 = _6699.attenuation;\n    float _10087 = _6699.shadow;\n    bool _6702 = _6699.type == 0;\n    if (_6702 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6699.direction;\n        float _6713 = fa_shadow_factor(param_5, param_6);\n        _10087 = _6713;\n        _10085 *= _6713;\n    }\n    else\n    {\n        bool _6724 = _6699.type != 0;\n        bool _6730;\n        if (_6724)\n        {\n            _6730 = _10086 > 0.0;\n        }\n        else\n        {\n            _6730 = _6724;\n        }\n        if (_6730)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6699.direction;\n            float _6749 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10087 = _6749;\n            _10085 *= _6749;\n        }\n    }\n    bool _6759 = fa_mesh_fs_params[24].x > 0.5;\n    bool _6765;\n    if (_6759)\n    {\n        _6765 = _10086 > 0.0;\n    }\n    else\n    {\n        _6765 = _6759;\n    }\n    if (_6765)\n    {\n        float _6772;\n        if (_6702)\n        {\n            _6772 = 1000000000.0;\n        }\n        else\n        {\n            _6772 = _6699._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6699.direction;\n        float param_18 = _6772;\n        float _6790 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10087 *= _6790;\n        _10085 *= _6790;\n    }\n    float _6803 = _10086;\n    float _6804 = _6803 * _6673;\n    _10086 = _6804;\n    vec3 _6808 = _10085;\n    vec3 _6809 = _6808 * _6673;\n    _10085 = _6809;\n    return LightSample(_6699.direction, _6809, _6804, _10087, _6699._distance, _6699.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _6843 = v - (n * dot(v, n));\n    vec3 t = _6843;\n    float _6847 = dot(_6843, _6843);\n    float l2 = _6847;\n    if (_6847 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _6857;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _6857 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _6857 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _6857;\n        l2 = dot(_6857, _6857);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7244;\n    if ((j == 0) || (j == 7))\n    {\n        _7244 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7254;\n        if ((j == 3) || (j == 4))\n        {\n            _7254 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7254 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7244 = _7254;\n    }\n    float _7275;\n    if ((j == 1) || (j == 2))\n    {\n        _7275 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7284;\n        if ((j == 5) || (j == 6))\n        {\n            _7284 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7284 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7275 = _7284;\n    }\n    return (pc + (ex * _7244)) + (ey * _7275);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _6892 = dot(a, a);\n    float _6896 = dot(b, b);\n    if ((_6892 < 1.0000000195414813782625560981111e-24) || (_6896 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6910 = a * inversesqrt(_6892);\n    vec3 _6915 = b * inversesqrt(_6896);\n    float _6919 = dot(_6910, _6915);\n    float _6922 = abs(_6919);\n    float g = (((((((((((0.0416471660137176513671875 * _6922) - 0.1924748718738555908203125) * _6922) + 0.4179156124591827392578125) * _6922) - 0.616057217121124267578125) * _6922) + 0.777722418308258056640625) * _6922) - 0.999542415142059326171875) * _6922) + 1.570791721343994140625;\n    if (_6919 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_6919 * _6919), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_6910, _6915) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _6979 = a.z > 0.0;\n    bool _6983 = b.z > 0.0;\n    if (_6979 && _6983)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_6979 != _6983)\n        {\n            vec3 _7018 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7018.z = 0.0;\n            if (_6979)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7018;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7018;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7018;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7018;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7067 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7093 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7119 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7145 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7067;\n    vec3 param_1 = _7093;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7093;\n    vec3 param_7 = _7119;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7119;\n    vec3 param_13 = _7145;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7145;\n    vec3 param_19 = _7067;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7313 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7331;\n    for (int k = 0; k < (2 * _7313); k++)\n    {\n        bool _7328 = k >= _7313;\n        if (_7328)\n        {\n            _7331 = k - _7313;\n        }\n        else\n        {\n            _7331 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7313 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7377 = 2 * _7331;\n            int param_4 = _7377 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7377 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7377 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7414 = bvec4(_7328);\n        vec4 param_16 = vec4(_7414.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7414.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7414.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7414.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7425 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7328)\n        {\n            vec2 _10341 = sum;\n            _10341.y = _10341.y + _7425;\n            sum = _10341;\n        }\n        else\n        {\n            vec2 _10344 = sum;\n            _10344.x = _10344.x + _7425;\n            sum = _10344;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7449 = fa_light_base(param);\n    int param_1 = _7449;\n    int param_2 = _7449 + 1;\n    int param_3 = _7449 + 2;\n    int param_4 = _7449 + 4;\n    vec4 _7471 = fa_light_texel(param_4);\n    int param_5 = _7449 + 5;\n    vec4 _7476 = fa_light_texel(param_5);\n    int param_6 = _7449 + 6;\n    vec4 _7481 = fa_light_texel(param_6);\n    float _7482 = _7481.w;\n    vec3 _7487 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7489 = _7482 < 1.5;\n    bool _7496;\n    if (_7489)\n    {\n        _7496 = dot(normalize(fa_light_texel(param_3).xyz), _7487) >= 0.0;\n    }\n    else\n    {\n        _7496 = _7489;\n    }\n    if (_7496)\n    {\n        return vec3(0.0);\n    }\n    bool _7505 = (_7482 > 0.5) && _7489;\n    float _7509 = _7505 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7512 = _7471.xyz;\n    float _7514 = _7471.w;\n    vec3 _7520 = _7476.xyz;\n    float _7522 = _7476.w;\n    vec3 up = _7520 * (_7522 * _7509);\n    float _7528;\n    if (_7505)\n    {\n        _7528 = (3.1415927410125732421875 * _7514) * _7514;\n    }\n    else\n    {\n        _7528 = (4.0 * _7514) * _7522;\n    }\n    if (_7482 > 1.5)\n    {\n        vec3 _7554 = cross(_7512, -_7487);\n        vec3 perp = _7554;\n        float _7558 = dot(_7554, _7554);\n        vec3 _7561;\n        if (_7558 > 1.0000000133514319600180897396058e-10)\n        {\n            _7561 = perp * inversesqrt(_7558);\n        }\n        else\n        {\n            _7561 = _7520;\n        }\n        perp = _7561;\n        up = _7561 * _7522;\n    }\n    float _7582 = max(_7528, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7592 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7592;\n    vec3 param_10 = n;\n    vec3 param_11 = _7487;\n    vec3 param_12 = _7592;\n    vec3 param_13 = n;\n    vec3 param_14 = _7512 * (_7514 * _7509);\n    vec3 param_15 = _7592;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7623 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7623;\n    vec2 param_21 = _7623 + vec2(64.0, 0.0);\n    vec4 _7633 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7482;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7645 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7645.x) + (((f0 * _7633.x) + ((vec3(f90) - f0) * _7633.y)) * _7645.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7487, _7487)) + _7582) / _7582) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5539 = 1.0 / alpha;\n    return ((2.0 + _5539) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5539)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5574 = max(dot(L.nc, l), 0.0);\n    float _5580 = max(dot(L.nc, h), 0.0);\n    float _5589 = ((_5580 * _5580) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5589) * _5589)) * (0.5 / max(mix((2.0 * _5574) * L.coat_ndv, _5574 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5574)) * _5574;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7682;\n    if (L.sheen_on)\n    {\n        _7682 = L.sheen_scale;\n    }\n    else\n    {\n        _7682 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7682);\n    vec3 _7695 = normalize(l + v);\n    int param = li;\n    vec3 _7706 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7715 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7695), 0.0);\n        float param_3 = _7715;\n        float param_4 = ndv;\n        result += ((L.sheen * _7706) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7715)) * _7715) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7695;\n        float param_8 = max(dot(v, _7695), 0.0);\n        result += (_7706 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5442 = tdh / at;\n    float _5446 = bdh / ab;\n    float _5458 = ((_5442 * _5442) + (_5446 * _5446)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5458) * _5458);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5638 = step(9.9999997473787516355514526367188e-05, ndl);\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5717 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5717) * _5717);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + (((f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0))) * ((d_ggx * vis) * 3.1415927410125732421875)) * _5638);\n    if (L.sheen_on)\n    {\n        float param_13 = L.sheen_alpha;\n        float param_14 = ndh;\n        float param_15 = ndl;\n        float param_16 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_13, param_14) * fa_v_ashikhmin(param_15, param_16)) * 3.1415927410125732421875) * _5638));\n    }\n    vec3 result = base * (L.keep * ndl);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_17 = L;\n        vec3 param_18 = l;\n        vec3 param_19 = h;\n        float param_20 = vdh;\n        result += vec3(fa_layers_coat(param_17, param_18, param_19, param_20));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4845 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4848 = _4845.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4848 * _4848, exp2((-9.27999973297119140625) * ndv)) * _4848) + _4845.y)) + _4845.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4288 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4295 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4302 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4308 = dot(bx.xyz, d);\n    float _4312 = dot(by.xyz, d);\n    float _4316 = dot(bz.xyz, d);\n    float _4322;\n    if (_4308 > 9.9999999747524270787835121154785e-07)\n    {\n        _4322 = (1.0 - _4288) / _4308;\n    }\n    else\n    {\n        float _4336;\n        if (_4308 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4336 = ((-1.0) - _4288) / _4308;\n        }\n        else\n        {\n            _4336 = 1000000015047466219876688855040.0;\n        }\n        _4322 = _4336;\n    }\n    float tx = _4322;\n    float _4353;\n    if (_4312 > 9.9999999747524270787835121154785e-07)\n    {\n        _4353 = (1.0 - _4295) / _4312;\n    }\n    else\n    {\n        float _4366;\n        if (_4312 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4366 = ((-1.0) - _4295) / _4312;\n        }\n        else\n        {\n            _4366 = 1000000015047466219876688855040.0;\n        }\n        _4353 = _4366;\n    }\n    float ty = _4353;\n    float _4382;\n    if (_4316 > 9.9999999747524270787835121154785e-07)\n    {\n        _4382 = (1.0 - _4302) / _4316;\n    }\n    else\n    {\n        float _4395;\n        if (_4316 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4395 = ((-1.0) - _4302) / _4316;\n        }\n        else\n        {\n            _4395 = 1000000015047466219876688855040.0;\n        }\n        _4382 = _4395;\n    }\n    float _4407 = tx;\n    float _4410 = (_4407 > 0.0) ? _4407 : 1000000015047466219876688855040.0;\n    tx = _4410;\n    float _4411 = ty;\n    float _4414 = (_4411 > 0.0) ? _4411 : 1000000015047466219876688855040.0;\n    ty = _4414;\n    float _4424 = min(_4410, min(_4414, (_4382 > 0.0) ? _4382 : 1000000015047466219876688855040.0));\n    if (_4424 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4440 = (fa_world_pos + (d * _4424)) - posw.xyz;\n    vec3 _4445;\n    if (dot(_4440, _4440) > 1.0000000133514319600180897396058e-10)\n    {\n        _4445 = normalize(_4440);\n    }\n    else\n    {\n        _4445 = d;\n    }\n    return _4445;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4120;\n    if (lv == 0)\n    {\n        _4120 = 0.0;\n    }\n    else\n    {\n        _4120 = res + 2.0;\n    }\n    float _4130;\n    if (lv == 0)\n    {\n        _4130 = 0.0;\n    }\n    else\n    {\n        _4130 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4120, _4130)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4176;\n    if (res > 64.5)\n    {\n        _4176 = 5.0;\n    }\n    else\n    {\n        _4176 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4191 = clamp(rough, 0.0, 1.0) * (_4176 - 1.0);\n    int _4198 = int(min(floor(_4191), _4176 - 2.0));\n    float _4203 = _4191 - float(_4198);\n    vec3 param = d;\n    vec2 _4207 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4198;\n    vec2 param_4 = _4207;\n    vec3 _4217 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4203 < 0.00200000009499490261077880859375)\n    {\n        return _4217;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4198 + 1;\n    vec2 param_8 = _4207;\n    return mix(_4217, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4203));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4463 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4467 = _4463 > 0.0005000000237487256526947021484375;\n    bool _4474;\n    if (_4467)\n    {\n        _4474 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4474 = _4467;\n    }\n    if (_4474)\n    {\n        float _4480 = rough * rough;\n        float _4511 = 0.60000002384185791015625 * _4480;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4480)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4511, 0.0500000007450580596923828125 + _4511, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4480 * 0.60000002384185791015625)) * _4463;\n    }\n    vec4 _4575;\n    vec4 _4596;\n    vec4 _4610;\n    vec4 _4624;\n    vec4 _4638;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4463;\n        bool _4565;\n        if (_4467)\n        {\n            _4565 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4565 = _4467;\n        }\n        bool run = _4565;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4575 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4575 = fa_mesh_fs_params[47];\n            }\n            origin = _4575.xy;\n            res = _4575.z;\n            wgt = _4575.w;\n            run = _4575.w > 0.0;\n            if (t == 1)\n            {\n                _4596 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4596 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4610 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4610 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4624 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4624 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4638 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4638 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4596;\n                vec4 param_2 = _4610;\n                vec4 param_3 = _4624;\n                vec4 param_4 = _4638;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _5290;\n        if (L.aniso >= 0.0)\n        {\n            _5290 = L.b;\n        }\n        else\n        {\n            _5290 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_5290, v), _5290), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5321 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5321.x) + (vec3(L.f90) * _5321.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5391 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5391.x) + _5391.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6115 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6119 = fa_xm_origin(param_1);\n    vec2 _6125 = (uv * _6115) - vec2(0.5);\n    vec2 _6128 = fract(_6125);\n    vec2 _6131 = floor(_6125);\n    vec2 param_2 = _6115;\n    vec2 param_3 = _6119;\n    vec2 param_4 = _6131;\n    vec2 param_5 = _6115;\n    vec2 param_6 = _6119;\n    vec2 param_7 = _6131 + vec2(1.0, 0.0);\n    vec2 param_8 = _6115;\n    vec2 param_9 = _6119;\n    vec2 param_10 = _6131 + vec2(0.0, 1.0);\n    vec2 param_11 = _6115;\n    vec2 param_12 = _6119;\n    vec2 param_13 = _6131 + vec2(1.0);\n    vec3 _6173 = vec3(_6128.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6173), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6173), vec3(_6128.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6192 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6196 = clamp(lod, 0.0, _6192);\n    int _6200 = int(floor(_6196));\n    int param = _6200;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6210 = float(_6200);\n    float _6211 = _6196 - _6210;\n    bool _6213 = _6211 > 0.001000000047497451305389404296875;\n    bool _6220;\n    if (_6213)\n    {\n        _6220 = _6210 < _6192;\n    }\n    else\n    {\n        _6220 = _6213;\n    }\n    if (_6220)\n    {\n        int param_2 = _6200 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6211));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6246 = fa_env_brdf(param, param_1);\n    vec3 _6270 = ((vec3(1.0) - clamp((f0 * _6246.x) + (vec3(f90) * _6246.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6270;\n    float _6276 = max(s.thickness, 0.0);\n    bool _6281 = _6276 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6281)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6276);\n    }\n    bool _6306 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6312;\n    if (_6306)\n    {\n        _6312 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6312 = _6306;\n    }\n    bool _6319;\n    if (!_6312)\n    {\n        _6319 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6319 = _6312;\n    }\n    if (_6319)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6334 = vec4(fa_world_pos, 1.0);\n    float _6339 = dot(fa_mesh_fs_params[28], _6334);\n    vec2 uv0 = vec2(0.5);\n    if (_6339 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6357 = vec2(dot(fa_mesh_fs_params[26], _6334), dot(fa_mesh_fs_params[27], _6334)) / vec2(_6339);\n        float _6365;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6365 = (_6357.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6365 = 0.5 - (_6357.y * 0.5);\n        }\n        uv0 = vec2((_6357.x * 0.5) + 0.5, _6365);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6386 = fa_xm_size(param_2);\n        vec2 _6394 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6386);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6394), 0).w > 0.5)\n        {\n            int _6414 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6437 = abs(dx) > _6414;\n                    bool _6445;\n                    if (!_6437)\n                    {\n                        _6445 = abs(dy) > _6414;\n                    }\n                    else\n                    {\n                        _6445 = _6437;\n                    }\n                    if (_6445)\n                    {\n                        continue;\n                    }\n                    vec4 _6466 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6394 + vec2(float(dx), float(dy)), vec2(0.0), _6386 - vec2(1.0))), 0);\n                    if (_6466.w > 0.5)\n                    {\n                        acc += _6466.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6270 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6281)\n    {\n        vec4 _6514 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6276), 1.0);\n        float _6519 = dot(fa_mesh_fs_params[28], _6514);\n        uv = vec2(0.5);\n        if (_6519 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6536 = vec2(dot(fa_mesh_fs_params[26], _6514), dot(fa_mesh_fs_params[27], _6514)) / vec2(_6519);\n            float _6544;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6544 = (_6536.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6544 = 0.5 - (_6536.y * 0.5);\n            }\n            uv = vec2((_6536.x * 0.5) + 0.5, _6544);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3317 = int(fa_shadows[25].x + 0.5);\n    float _3327 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3332 = _3317 > 0;\n    bool _3341;\n    if (_3332)\n    {\n        int param = _3317 - 1;\n        _3341 = _3327 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3341 = _3332;\n    }\n    if (_3341)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3347 = _3317 > 1;\n        bool _3354;\n        if (_3347)\n        {\n            _3354 = _3327 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3354 = _3347;\n        }\n        if (_3354)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3360 = _3317 > 2;\n        bool _3367;\n        if (_3360)\n        {\n            _3367 = _3327 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3367 = _3360;\n        }\n        if (_3367)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3373 = _3317 > 3;\n        bool _3380;\n        if (_3373)\n        {\n            _3380 = _3327 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3380 = _3373;\n        }\n        if (_3380)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7849 = ivec2(frag) & ivec2(3);\n    int _7852 = _7849.x;\n    int _7855 = _7849.y;\n    int _7856 = _7855 & 1;\n    int _7869 = _7855 >> 1;\n    return (float((4 * ((2 * ((_7852 & 1) ^ _7856)) + _7856)) + ((2 * ((_7852 >> 1) ^ _7869)) + _7869)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7892 = fa_mesh_fs_params[54].z > 0.5;\n    if (_7892)\n    {\n        vec3 param = c;\n        vec3 _7897 = fa_linear_to_srgb(param);\n        c = _7897;\n    }\n    float _7902 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _7907;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _7907 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7907 = 0.5;\n    }\n    c = floor((c * _7902) + vec3(_7907)) / vec3(_7902);\n    if (_7892)\n    {\n        vec3 param_2 = c;\n        vec3 _7933 = fa_srgb_to_linear(param_2);\n        c = _7933;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _9744 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9744 = -_9744;\n    }\n    vec2 param = fa_uv;\n    vec2 _9014 = fa_retro_uv(param);\n    vec3 _9024 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9744, fa_world_tangent, _9014, fa_vertex_color, _9024, gl_FrontFacing);\n    Surface _9032 = fa_standard_surface(param_2);\n    vec3 _9775 = _9032.albedo;\n    float _9776 = _9032.alpha;\n    vec3 _9777 = _9032.normal;\n    float _9778 = _9032.metallic;\n    float _9779 = _9032.roughness;\n    float _9780 = _9032.occlusion;\n    vec3 _9781 = _9032.emission;\n    float _9782 = _9032.clearcoat;\n    float _9783 = _9032.clearcoat_roughness;\n    vec3 _9784 = _9032.sheen_color;\n    float _9785 = _9032.sheen_roughness;\n    float _9786 = _9032.anisotropy;\n    float _9787 = _9032.anisotropy_rotation;\n    float _9788 = _9032.specular;\n    float _9789 = _9032.ior;\n    vec3 _9790 = _9032.specular_color;\n    float _9791 = _9032.transmission;\n    float _9792 = _9032.thickness;\n    vec3 _9793 = _9032.attenuation_color;\n    float _9794 = _9032.attenuation_distance;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _9744, fa_world_tangent, _9014, fa_vertex_color, _9024, gl_FrontFacing);\n    Surface param_4 = _9032;\n    surface(param_3, param_4);\n    _9775 = param_4.albedo;\n    _9776 = param_4.alpha;\n    _9777 = param_4.normal;\n    _9778 = param_4.metallic;\n    _9779 = param_4.roughness;\n    _9780 = param_4.occlusion;\n    _9781 = param_4.emission;\n    _9782 = param_4.clearcoat;\n    _9783 = param_4.clearcoat_roughness;\n    _9784 = param_4.sheen_color;\n    _9785 = param_4.sheen_roughness;\n    _9786 = param_4.anisotropy;\n    _9787 = param_4.anisotropy_rotation;\n    _9788 = param_4.specular;\n    _9789 = param_4.ior;\n    _9790 = param_4.specular_color;\n    _9791 = param_4.transmission;\n    _9792 = param_4.thickness;\n    _9793 = param_4.attenuation_color;\n    _9794 = param_4.attenuation_distance;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _9744;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9775 = param_7;\n    _9777 = param_8;\n    if (_9776 < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9775;\n    }\n    else\n    {\n        vec3 _9084 = normalize(_9777);\n        float _9091 = clamp(_9778, 0.0, 1.0);\n        float _9095 = clamp(_9779, 0.0500000007450580596923828125, 1.0);\n        float _9099 = _9095 * _9095;\n        float _9103 = _9099 * _9099;\n        float _9108 = max(dot(_9084, _9024), 9.9999997473787516355514526367188e-05);\n        float _9114 = 1.0 - _9091;\n        float _9115 = clamp(_9791, 0.0, 1.0) * _9114;\n        vec3 _9124 = (_9775 * _9114) * (1.0 - _9115);\n        vec3 _9131 = mix(vec3(0.039999999105930328369140625), _9775, vec3(_9091));\n        vec3 f0 = _9131;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _9744, fa_world_tangent, _9014, fa_vertex_color, _9024, gl_FrontFacing);\n        Surface param_10 = Surface(_9775, _9776, _9777, _9778, _9779, _9780, _9781, _9782, _9783, _9784, _9785, _9786, _9787, _9788, _9789, _9790, _9791, _9792, _9793, _9794);\n        vec3 param_11 = _9084;\n        vec3 param_12 = _9024;\n        float param_13 = _9091;\n        float param_14 = _9095;\n        vec3 param_15 = _9131;\n        FaLayers _9147 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9084;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9124) * _9780;\n        if (_9147.on)\n        {\n            lit *= _9147.base_scale;\n        }\n        int _9169 = fa_cl_ndir + fa_cl_local;\n        float _9234;\n        for (int ln = 0; ln < _9169; ln++)\n        {\n            int param_17 = ln;\n            int _9182 = fa_cl_light(param_17);\n            int param_18 = _9182;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9182;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _9744;\n            LightSample _9198 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9206 = max(dot(_9084, _9198.direction), 0.0);\n            float _9212 = _9198.attenuation * _9198.shadow;\n            vec3 _9217 = normalize(_9198.direction + _9024);\n            float _9222 = max(dot(_9084, _9217), 0.0);\n            float _9227 = max(dot(_9024, _9217), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9147.on)\n                {\n                    _9234 = _9147.f90;\n                }\n                else\n                {\n                    _9234 = 1.0;\n                }\n                int param_22 = _9182;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9084;\n                vec3 param_25 = _9024;\n                vec3 param_26 = _9124;\n                vec3 param_27 = f0;\n                float param_28 = _9234;\n                float param_29 = _9095;\n                float param_30 = _9108;\n                float param_31 = _9212;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9147.on)\n                {\n                    FaLayers param_32 = _9147;\n                    vec3 param_33 = area;\n                    int param_34 = _9182;\n                    vec3 param_35 = _9084;\n                    vec3 param_36 = _9024;\n                    vec3 param_37 = _9198.direction;\n                    float param_38 = _9108;\n                    float param_39 = _9212;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9147.on)\n                {\n                    FaLayers param_40 = _9147;\n                    vec3 param_41 = _9124;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9084;\n                    vec3 param_44 = _9024;\n                    vec3 param_45 = _9198.direction;\n                    vec3 param_46 = _9217;\n                    float param_47 = _9206;\n                    float param_48 = _9108;\n                    float param_49 = _9222;\n                    float param_50 = _9227;\n                    float param_51 = _9099;\n                    float param_52 = _9103;\n                    int param_53 = _9182;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9212));\n                }\n                else\n                {\n                    float _9336 = ((_9222 * _9222) * (_9103 - 1.0)) + 1.0;\n                    int param_54 = _9182;\n                    lit += (((_9124 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9227, 5.0))) * (((_9103 / ((3.1415927410125732421875 * _9336) * _9336)) * (0.5 / max(mix((2.0 * _9206) * _9108, _9206 + _9108, _9099), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9206))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9206 * _9212));\n                }\n            }\n        }\n        FaLayers param_55 = _9147;\n        vec3 param_56 = _9084;\n        vec3 param_57 = _9024;\n        vec3 param_58 = f0;\n        float param_59 = _9095;\n        float param_60 = _9780;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9115 > 0.0)\n        {\n            float _9415;\n            if (_9147.on)\n            {\n                _9415 = _9147.f90;\n            }\n            else\n            {\n                _9415 = 1.0;\n            }\n            float _9423;\n            if (_9147.on)\n            {\n                _9423 = _9147.base_scale;\n            }\n            else\n            {\n                _9423 = 1.0;\n            }\n            Surface param_61 = Surface(_9775, _9776, _9777, _9778, _9779, _9780, _9781, _9782, _9783, _9784, _9785, _9786, _9787, _9788, _9789, _9790, _9791, _9792, _9793, _9794);\n            vec3 param_62 = _9084;\n            vec3 param_63 = _9024;\n            float param_64 = _9095;\n            vec3 param_65 = f0;\n            float param_66 = _9415;\n            float param_67 = _9423;\n            float param_68 = _9115;\n            float param_69 = fa_tr_blend;\n            vec3 _9447 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9447;\n        }\n        result = lit;\n    }\n    vec3 _9454 = result;\n    vec3 _9455 = _9454 + _9781;\n    result = _9455;\n    vec3 param_70 = _9455;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9464 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9471;\n    if (!_9464)\n    {\n        _9471 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9471 = _9464;\n    }\n    if (_9471)\n    {\n        vec3 _9480 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9486 = dot(_9480, fa_mesh_fs_params[9].xyz);\n        bool _9490 = fa_mesh_fs_params[9].w > 0.5;\n        float _9491;\n        if (_9490)\n        {\n            _9491 = _9486;\n        }\n        else\n        {\n            _9491 = length(_9480);\n        }\n        float _9503 = _9491 - fa_mesh_fs_params[8].x;\n        if (_9503 > 0.0)\n        {\n            float _9512 = fa_mesh_fs_params[7].w * _9503;\n            float tau = _9512 * _9512;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9528;\n                if (_9490)\n                {\n                    _9528 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9486);\n                }\n                else\n                {\n                    _9528 = fa_mesh_fs_params[0].y;\n                }\n                float _9549 = mix(_9528, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9491, 0.0, 1.0));\n                float _9553 = fa_world_pos.y - _9549;\n                float _9558 = _9549 - fa_mesh_fs_params[8].z;\n                float _9563 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9566 = _9558 <= 0.0;\n                bool _9567 = !_9566;\n                bool _9573;\n                if (_9567)\n                {\n                    _9573 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9573 = _9566;\n                }\n                float _9574;\n                if (_9573)\n                {\n                    _9574 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9574 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9558, 80.0));\n                }\n                bool _9601;\n                if (_9567)\n                {\n                    _9601 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9601 = _9566;\n                }\n                float _9602;\n                if (_9601)\n                {\n                    _9602 = fa_mesh_fs_params[8].y * _9558;\n                }\n                else\n                {\n                    _9602 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9558, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9627 = _9563 <= 0.0;\n                bool _9634;\n                if (!_9627)\n                {\n                    _9634 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9634 = _9627;\n                }\n                float _9635;\n                if (_9634)\n                {\n                    _9635 = fa_mesh_fs_params[8].y * _9563;\n                }\n                else\n                {\n                    _9635 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9563, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9662;\n                if (abs(_9553) < 0.001000000047497451305389404296875)\n                {\n                    _9662 = _9574;\n                }\n                else\n                {\n                    _9662 = (_9635 - _9602) / _9553;\n                }\n                tau += (_9503 * max(_9662, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9491 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9715 = 1.0 - fa_tr_blend;\n        result /= vec3(_9715);\n        _9776 *= _9715;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _9732 = fa_retro_depth(param_72);\n        result = _9732;\n    }\n    fa_frag_color = vec4(result, _9776);\n}\n\n",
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
            "size": 896,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_615",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 56,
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
            "inst_name": "_2358",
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
            "inst_name": "_9060",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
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
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[192];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _243 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_243 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_243 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_243 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _155 = cross(model[1].xyz, model[2].xyz);\n    float _159 = (dot(model[0].xyz, _155) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_155 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _159, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _159), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _62 = fa_mesh_vs_params[11].x > 0.0;\n    bool _70;\n    if (_62)\n    {\n        _70 = p.w > 0.0;\n    }\n    else\n    {\n        _70 = _62;\n    }\n    if (_70)\n    {\n        vec2 _84 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _85 = p;\n        float _88 = p.w;\n        float _99 = p.w;\n        vec2 _100 = (floor(((_85.xy / vec2(_88)) * _84) + vec2(0.5)) / _84) * _99;\n        p.x = _100.x;\n        p.y = _100.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _112;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _112 = uv * p.w;\n    }\n    else\n    {\n        _112 = uv;\n    }\n    return _112;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _342 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _474 = _342.world_pos;\n    fa_world_pos = _474;\n    fa_world_normal = _342.world_normal;\n    fa_world_tangent = _342.world_tangent;\n    fa_vertex_color = _342.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_474, 1.0);\n    vec4 _371 = fa_retro_snap(param_6);\n    vec2 param_7 = _342.uv;\n    vec4 param_8 = _371;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _371;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4956[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[56];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7833;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _7833 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7833 = uv;\n    }\n    return _7833;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1640 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1647;\n    if (!_1640)\n    {\n        _1647 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1647 = _1640;\n    }\n    bool _1655;\n    if (!_1647)\n    {\n        _1655 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1655 = _1647;\n    }\n    bool _1662;\n    if (!_1655)\n    {\n        _1662 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1662 = _1655;\n    }\n    bool _1669;\n    if (!_1662)\n    {\n        _1669 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1669 = _1662;\n    }\n    if (_1669)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1679 = vec4(world_pos, 1.0);\n    float _1685 = dot(fa_mesh_fs_params[16], _1679);\n    if (!(_1685 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1707 = vec2(dot(fa_mesh_fs_params[14], _1679), dot(fa_mesh_fs_params[15], _1679)) / vec2(_1685);\n    int _1711 = int(fa_mesh_fs_params[18].x);\n    int _1715 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1715) + clamp(int(floor(((_1707.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1715 - 1)) * _1711)) + clamp(int(floor(((_1707.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1711 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1791 = fa_cluster_texel(param);\n    return ivec2(int(_1791.x), int(_1791.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6618 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6621 = fwidth(_6618);\n    bool _6624 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6631;\n    if (!_6624)\n    {\n        _6631 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6631 = _6624;\n    }\n    if (_6631)\n    {\n        fa_rt_slope = min(1.5 * _6621, 0.100000001490116119384765625 * _6618);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6647 = fa_cluster_lookup(param);\n    fa_cl_slot = _6647.x;\n    fa_cl_local = _6647.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7817 = fa_linear_to_srgb(param);\n        c = _7817;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7825 = fa_srgb_to_linear(param_1);\n            c = _7825;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _547;\n    if (i.front_facing)\n    {\n        _547 = i.world_normal;\n    }\n    else\n    {\n        _547 = -i.world_normal;\n    }\n    vec3 _571 = normalize(i.world_tangent.xyz - (_547 * dot(_547, i.world_tangent.xyz)));\n    vec3 _598 = normalize(((_571 * m.x) + ((cross(_547, _571) * i.world_tangent.w) * m.y)) + (_547 * m.z));\n    vec3 _601;\n    if (i.front_facing)\n    {\n        _601 = _598;\n    }\n    else\n    {\n        _601 = -_598;\n    }\n    return _601;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7965 = fa_tex_fix(param_2, param_3);\n    vec4 _10364 = base_t;\n    _10364.x = _7965.x;\n    _10364.y = _7965.y;\n    _10364.z = _7965.z;\n    base_t = _10364;\n    vec4 _7979 = (_10364 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10105 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8013 = fa_tex_fix(param_6, param_7);\n        vec3 _8016 = (_8013 * 2.0) - vec3(1.0);\n        vec2 _8021 = _8016.xy * fa_mesh_fs_params[6].x;\n        vec3 _10372 = _8016;\n        _10372.x = _8021.x;\n        _10372.y = _8021.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _10372;\n        _10105 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8051 = fa_tex_fix(param_12, param_13);\n    vec4 _10375 = mrt;\n    _10375.x = _8051.x;\n    _10375.y = _8051.y;\n    _10375.z = _8051.z;\n    mrt = _10375;\n    vec4 _8081 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8081.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8092 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8124 = fa_tex_fix(param_20, param_21);\n    float _10110 = fa_mesh_fs_params[20].x;\n    float _10111 = fa_mesh_fs_params[20].y;\n    float _10114 = fa_mesh_fs_params[20].z;\n    float _10113 = fa_mesh_fs_params[21].w;\n    float _10116 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10110 *= _8092.y;\n            _10111 *= _8092.z;\n            _10113 *= _8081.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10114 *= mrt.x;\n            _10116 *= mrt.w;\n        }\n    }\n    return Surface(_7979.xyz, _7979.w, _10105, clamp(fa_mesh_fs_params[5].x * _8051.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8051.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8092.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8124), _10110, _10111, fa_mesh_fs_params[21].xyz, _10113, _10114, fa_mesh_fs_params[20].w, _10116, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1871 = rect.zw - rect.xy;\n    vec2 _1875 = _1871 * atlas;\n    vec2 _1879 = ddx * _1875;\n    vec2 _1883 = ddy * _1875;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1871), clamp(0.5 * log2(max(max(dot(_1879, _1879), dot(_1883, _1883)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1916 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1923;\n    if (!_1916)\n    {\n        _1923 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1923 = _1916;\n    }\n    if (_1923)\n    {\n        return;\n    }\n    vec3 _1929 = dFdx(world_pos);\n    vec3 _1932 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1936 = fa_cluster_texel(param);\n    int _1940 = int(_1936.w);\n    if (_1940 < 1)\n    {\n        return;\n    }\n    int _1950 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1950;\n    vec4 _1954 = fa_light_texel(param_1);\n    vec2 _1957 = _1954.yz;\n    int _1961 = int(_1954.w);\n    int param_2 = _1950 + 1;\n    vec4 _1966 = fa_light_texel(param_2);\n    float _1967 = _1966.x;\n    int _1973 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1977 = int(_1936.z);\n    vec3 _2242;\n    for (int k = 0; k < _1940; k++)\n    {\n        int _1990 = _1977 + k;\n        int param_3 = _1961 + (_1990 >> 2);\n        int _2007 = (_1950 + 2) + (int(fa_light_texel(param_3)[_1990 & 3]) * 7);\n        int param_4 = _2007 + 6;\n        vec4 _2012 = fa_light_texel(param_4);\n        if (((int(_2012.w + 0.5) >> _1973) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2007;\n        vec4 _2027 = fa_light_texel(param_5);\n        int param_6 = _2007 + 1;\n        vec4 _2032 = fa_light_texel(param_6);\n        int param_7 = _2007 + 2;\n        vec4 _2037 = fa_light_texel(param_7);\n        vec3 _2040 = _2027.xyz;\n        float _2045 = dot(_2040, world_pos) + _2027.w;\n        vec3 _2047 = _2032.xyz;\n        float _2052 = dot(_2047, world_pos) + _2032.w;\n        vec3 _2054 = _2037.xyz;\n        float _2059 = dot(_2054, world_pos) + _2037.w;\n        bool _2064 = abs(_2045) > 0.5;\n        bool _2072;\n        if (!_2064)\n        {\n            _2072 = abs(_2052) > 0.5;\n        }\n        else\n        {\n            _2072 = _2064;\n        }\n        bool _2080;\n        if (!_2072)\n        {\n            _2080 = abs(_2059) > 0.5;\n        }\n        else\n        {\n            _2080 = _2072;\n        }\n        if (_2080)\n        {\n            continue;\n        }\n        float _2095 = clamp(dot(geo_normal, normalize(_2054)) * _2012.z, 0.0, 1.0);\n        if (_2095 <= 0.0)\n        {\n            continue;\n        }\n        float _2115 = (clamp((0.5 - abs(_2059)) * 10.0, 0.0, 1.0) * _2095) * _2012.x;\n        vec2 _2123 = vec2(_2045 + 0.5, 0.5 - _2052);\n        vec2 _2133 = vec2(dot(_2040, _1929), dot(_2047, _1929));\n        vec2 _2143 = vec2(dot(_2040, _1932), dot(_2047, _1932));\n        int param_8 = _2007 + 5;\n        vec4 _2148 = fa_light_texel(param_8);\n        int param_9 = _2007 + 3;\n        vec4 _2153 = fa_light_texel(param_9);\n        int param_10 = _2007 + 4;\n        vec4 _2158 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2148.xyz;\n        bool _2168 = _2153.z > _2153.x;\n        if (_2168)\n        {\n            vec4 param_11 = _2153;\n            vec2 param_12 = _2123;\n            vec2 param_13 = _1957;\n            vec2 param_14 = _2133;\n            vec2 param_15 = _2143;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1967 > 0.5) && (_1967 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2194 = fa_dc_to_linear(param_16);\n                vec4 _10193 = tx;\n                _10193.x = _2194.x;\n                _10193.y = _2194.y;\n                _10193.z = _2194.z;\n                tx = _10193;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2115 * tex_a) * _2148.w, 0.0, 1.0)));\n        if (_2158.z > _2158.x)\n        {\n            vec4 param_17 = _2158;\n            vec2 param_18 = _2123;\n            vec2 param_19 = _1957;\n            vec2 param_20 = _2133;\n            vec2 param_21 = _2143;\n            vec4 _2238 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1967 > 1.5)\n            {\n                vec3 param_22 = _2238.xyz;\n                vec3 _2248 = fa_dc_to_srgb(param_22);\n                _2242 = _2248;\n            }\n            else\n            {\n                _2242 = _2238.xyz;\n            }\n            vec3 _2257 = (_2242 * 2.0) - vec3(1.0);\n            vec2 _2262 = _2257.xy * _2012.y;\n            vec3 _2284 = (normalize(_2040) * _2262.x) + (normalize(_2047) * _2262.y);\n            vec3 _2287 = normalize(normal);\n            normal = normalize(mix(_2287, normalize((_2287 * max(_2257.z, 0.0500000007450580596923828125)) + (_2284 - (_2287 * dot(_2287, _2284)))), vec3(clamp(_2115 * (_2168 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _636 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _639;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _639 = _636 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _639 = _636 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_639)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4881 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4889 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4892 = int(_4881);\n    int _4895 = int(_4889);\n    float _4905 = _4889 - float(_4895);\n    int _4960 = (_4892 * 9) + _4895;\n    int _4980 = ((_4892 + 1) * 9) + _4895;\n    return mix(mix(_4956[_4960], _4956[_4960 + 1], _4905), mix(_4956[_4980], _4956[_4980 + 1], _4905), _4881 - float(_4892));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10028 = false;\n    float _10029 = 1.0;\n    float _10030 = 1.0;\n    float _10031 = 1.0;\n    float _10032 = 0.0;\n    float _10033 = 0.0;\n    float _10034 = 0.0;\n    float _10035 = 0.0;\n    float _10037 = 1.0;\n    bool _10038 = false;\n    vec3 _10039 = vec3(0.0);\n    float _10040 = 1.0;\n    float _10041 = 1.0;\n    float _10042 = 1.0;\n    float _10043 = 0.0;\n    float _10044 = 0.0;\n    vec3 _10045 = vec3(1.0, 0.0, 0.0);\n    vec3 _10046 = vec3(0.0, 0.0, 1.0);\n    float _10047 = 1.0;\n    float _10048 = 1.0;\n    float _5030 = clamp(s.specular, 0.0, 1.0);\n    float _5034 = clamp(s.ior, 1.0, 3.0);\n    bool _5039 = (_5030 != 1.0) || (_5034 != 1.5);\n    bool _5048;\n    if (!_5039)\n    {\n        _5048 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5048 = _5039;\n    }\n    if (_5048)\n    {\n        float _5056 = (_5034 - 1.0) / (_5034 + 1.0);\n        f0 = mix(min(vec3(_5056 * _5056) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5030, s.albedo, vec3(metallic));\n        _10029 = mix(_5030, 1.0, metallic);\n        _10028 = true;\n    }\n    float _5083 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5083 > 0.0)\n    {\n        float _5091 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10032 = _5083;\n        _10033 = _5091;\n        float _5098 = _5091 * _5091;\n        _10034 = _5098;\n        _10035 = _5098 * _5098;\n        float _5110 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10037 = _5110;\n        _10030 = 1.0 - (_5083 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5110, 0.0, 1.0), 5.0))));\n        _10028 = true;\n    }\n    vec3 _5129 = max(s.sheen_color, vec3(0.0));\n    float _5138 = max(_5129.x, max(_5129.y, _5129.z));\n    if (_5138 > 0.0)\n    {\n        float _5146 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10038 = true;\n        _10039 = _5129;\n        _10040 = _5146;\n        _10041 = _5146 * _5146;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5146;\n        float _5163 = fa_sheen_albedo(param, param_1);\n        _10043 = _5163;\n        _10042 = 1.0 - min(_5138 * _5163, 1.0);\n        _10028 = true;\n    }\n    _10031 = _10030 * _10042;\n    float _5182 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5182 != 0.0)\n    {\n        vec3 _5197 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5197;\n        if (dot(_5197, _5197) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5209 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5209.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5209.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5209.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5213 = t;\n        vec3 _5214 = normalize(_5213);\n        t = _5214;\n        vec3 _5239 = normalize((_5214 * cos(s.anisotropy_rotation)) + ((cross(n, _5214) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10045 = _5239;\n        _10046 = cross(n, _5239);\n        float _5249 = roughness * roughness;\n        float _5255 = mix(_5249, 1.0, _5182 * _5182);\n        bool _5257 = _5182 > 0.0;\n        _10047 = _5257 ? _5255 : _5249;\n        _10048 = _5257 ? _5249 : _5255;\n        _10044 = _5182;\n        _10028 = true;\n    }\n    return FaLayers(_10028, _10029, _10030, _10031, _10032, _10033, _10034, _10035, i.world_normal, _10037, _10038, _10039, _10040, _10041, _10042, _10043, _10044, _10045, _10046, _10047, _10048);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4048 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4048;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4694 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4699 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4694 > 0.0005000000237487256526947021484375)\n    {\n        if (_4699)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4694;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4694;\n        }\n    }\n    bool _4750 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4750)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4781 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4781)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4699 || _4750) || _4781)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4068 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4071 = _4068.x;\n    float _4073 = _4068.z;\n    vec2 e = vec2(_4071, _4073);\n    if (_4068.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4073)) * ((_4071 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4071)) * ((_4073 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8234 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8239 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8244 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8249 = fa_light_texel(param_3);\n    bool _8252 = _8249.z < 0.5;\n    bool _8260;\n    if (!_8252)\n    {\n        _8260 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8260 = _8252;\n    }\n    if (_8260)\n    {\n        return vec3(0.0);\n    }\n    float _8267 = max(_8234.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8270 = _8239.xyz;\n    vec3 _8274 = _8234.xyz;\n    vec3 _8278 = (fa_world_pos - _8274) / vec3(_8267);\n    vec3 _8287 = min(_8278 + vec3(0.5), (_8270 - vec3(0.5)) - _8278);\n    float _8296 = min(_8287.x, min(_8287.y, _8287.z));\n    if (!(_8296 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8311 = _8270 - vec3(1.0);\n    vec3 _8312 = clamp(_8278, vec3(0.0), _8311);\n    vec3 _8320 = min(floor(_8312), max(_8270 - vec3(2.0), vec3(0.0)));\n    vec3 _8324 = _8312 - _8320;\n    vec3 _8335 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8267));\n    int _8340 = int(_8244.y + 0.5);\n    float _8345 = 0.3257350027561187744140625 * n.y;\n    float _8349 = 0.3257350027561187744140625 * n.z;\n    float _8353 = 0.3257350027561187744140625 * n.x;\n    float _8360 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8367 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8376 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8383 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8396 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8403 = 8 + int(_8249.w);\n    float _8430;\n    float _8443;\n    float _8457;\n    for (int k = 0; k < _8403; k++)\n    {\n        float _8416 = float(k & 1);\n        float _8420 = float((k >> 1) & 1);\n        float _8424 = float((k >> 2) & 1);\n        if (_8416 > 0.5)\n        {\n            _8430 = _8324.x;\n        }\n        else\n        {\n            _8430 = 1.0 - _8324.x;\n        }\n        if (_8420 > 0.5)\n        {\n            _8443 = _8324.y;\n        }\n        else\n        {\n            _8443 = 1.0 - _8324.y;\n        }\n        if (_8424 > 0.5)\n        {\n            _8457 = _8324.z;\n        }\n        else\n        {\n            _8457 = 1.0 - _8324.z;\n        }\n        float _8467 = (_8430 * _8443) * _8457;\n        if (!(_8467 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8480 = min(_8320 + vec3(_8416, _8420, _8424), _8311);\n        int _8500 = int(((_8244.x + _8480.x) + (_8239.x * (_8480.y + (_8239.y * _8480.z)))) + 0.5);\n        vec2 _8515 = vec2(float(_8500 % _8340) * 10.0, 1024.0 + (float(_8500 / _8340) * 11.0));\n        vec2 param_4 = _8515 + vec2(9.5, 10.5);\n        vec4 _8523 = fa_gi_fetch(param_4);\n        bool _8526 = _8523.y < 0.5;\n        bool _8535;\n        if (!_8526)\n        {\n            _8535 = _8523.x > _8249.y;\n        }\n        else\n        {\n            _8535 = _8526;\n        }\n        if (_8535)\n        {\n            continue;\n        }\n        vec3 _8547 = _8335 - (_8274 + (_8480 * _8267));\n        float _8550 = length(_8547);\n        vec3 _8556 = _8547 / vec3(max(_8550, 9.9999997473787516355514526367188e-05));\n        float _8566 = max(9.9999997473787516355514526367188e-05, (dot(-_8556, n) + 1.0) * 0.5);\n        float w = _8467 * (_8566 * _8566);\n        vec3 param_5 = _8556;\n        vec2 param_6 = (_8515 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8585 = fa_gi_fetch(param_6);\n        float _8592 = _8550 / max(_8244.z, 9.9999997473787516355514526367188e-05);\n        float _8595 = _8585.x;\n        if (_8592 > _8595)\n        {\n            float _8608 = max(_8585.y - (_8595 * _8595), 0.0);\n            float _8613 = _8592 - _8595;\n            float _8622 = _8608 / max(_8608 + (_8613 * _8613), 9.9999999600419720025001879548654e-13);\n            w *= ((_8622 * _8622) * _8622);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8515 + vec2(0.5, 10.5);\n        vec2 param_8 = _8515 + vec2(1.5, 10.5);\n        vec2 param_9 = _8515 + vec2(2.5, 10.5);\n        vec2 param_10 = _8515 + vec2(3.5, 10.5);\n        vec2 param_11 = _8515 + vec2(4.5, 10.5);\n        vec2 param_12 = _8515 + vec2(5.5, 10.5);\n        vec2 param_13 = _8515 + vec2(6.5, 10.5);\n        vec2 param_14 = _8515 + vec2(7.5, 10.5);\n        vec2 param_15 = _8515 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8345)) + (fa_gi_fetch(param_9).xyz * _8349)) + (fa_gi_fetch(param_10).xyz * _8353)) + (fa_gi_fetch(param_11).xyz * _8360)) + (fa_gi_fetch(param_12).xyz * _8367)) + (fa_gi_fetch(param_13).xyz * _8376)) + (fa_gi_fetch(param_14).xyz * _8383)) + (fa_gi_fetch(param_15).xyz * _8396)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8296 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8746;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8746 = _8249.x;\n    }\n    else\n    {\n        _8746 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8244.w * _8746);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _8770 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _8775 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8780 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8780) && (k < 8); k++)\n    {\n        int param = _8775 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8770;\n        vec3 _8805 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8810 = param_3 * left;\n        acc += (_8805 * _8810);\n        left -= _8810;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _8839 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8839;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _8881 = vec4(fa_world_pos, 1.0);\n        vec2 _8900 = vec2(dot(fa_mesh_fs_params[26], _8881), dot(fa_mesh_fs_params[27], _8881)) / vec2(max(dot(fa_mesh_fs_params[28], _8881), 9.9999997473787516355514526367188e-05));\n        float _8909;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8909 = (_8900.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8909 = 0.5 - (_8900.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_8900.x * 0.5) + 0.5, _8909) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6588;\n    if (fa_lm.z > 0.5)\n    {\n        _6588 = 0.0;\n    }\n    else\n    {\n        _6588 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6599 = _6588 < 1.0;\n    bool _6605;\n    if (_6599)\n    {\n        int param = li;\n        _6605 = fa_light_baked(param);\n    }\n    else\n    {\n        _6605 = _6599;\n    }\n    return _6605 ? _6588 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _889 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _902 = (c - (ru * hx)) - p;\n        vec3 _908 = ru * (2.0 * hx);\n        float _914 = max(dot(_908, _908), 9.9999999392252902907785028219223e-09);\n        float _918 = dot(_902, _908);\n        float t = clamp((-_918) / _914, 0.0, 1.0);\n        if (_889)\n        {\n            float _933 = dot(r, _908);\n            float _939 = _914 - (_933 * _933);\n            if (abs(_939) > (9.9999997473787516355514526367188e-06 * _914))\n            {\n                t = clamp(((dot(r, _902) * _933) - _918) / _939, 0.0, 1.0);\n            }\n        }\n        return (p + _902) + (_908 * t);\n    }\n    vec3 q = p;\n    float _971 = dot(r, axis);\n    bool _979;\n    if (_889)\n    {\n        _979 = abs(_971) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _979 = _889;\n    }\n    if (_979)\n    {\n        float _989 = dot(c - p, axis) / _971;\n        if (_989 > 0.0)\n        {\n            q = p + (r * _989);\n        }\n    }\n    vec3 _1002 = q - c;\n    vec2 xy = vec2(dot(_1002, ru), dot(_1002, uu));\n    if (shape > 0.5)\n    {\n        float _1017 = length(xy);\n        if (_1017 > hx)\n        {\n            xy *= (hx / _1017);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _656 = abs(d);\n    float _658 = _656.x;\n    float _660 = _656.y;\n    bool _661 = _658 >= _660;\n    bool _669;\n    if (_661)\n    {\n        _669 = _658 >= _656.z;\n    }\n    else\n    {\n        _669 = _661;\n    }\n    int _670;\n    if (_669)\n    {\n        _670 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _684;\n        if (_660 >= _656.z)\n        {\n            _684 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _684 = (d.z > 0.0) ? 4 : 5;\n        }\n        _670 = _684;\n    }\n    return _670;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _809 = dot(d, right);\n    float _813 = dot(d, up);\n    float _824;\n    if (((_809 * _809) + (_813 * _813)) > 1.0000000133514319600180897396058e-10)\n    {\n        _824 = atan(_813, _809) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _824 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_824 - floor(_824)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1055 = fa_light_base(param);\n    bool _1059 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1055;\n    vec4 _1063 = fa_light_texel(param_1);\n    int param_2 = _1055 + 1;\n    vec4 _1068 = fa_light_texel(param_2);\n    float _1071 = _1068.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1083 = _1059 && (_1071 > 2.5);\n    fa_light_is_area = _1083;\n    bool _1085 = _1071 < 0.5;\n    vec3 l;\n    if (_1085)\n    {\n        l = normalize(_1063.xyz);\n        if (_1059)\n        {\n            int param_3 = _1055 + 6;\n            vec4 _1099 = fa_light_texel(param_3);\n            if (_1099.z > 0.5)\n            {\n                int param_4 = _1055 + 4;\n                vec4 _1109 = fa_light_texel(param_4);\n                int param_5 = _1055 + 5;\n                vec4 _1114 = fa_light_texel(param_5);\n                vec2 param_6 = _1099.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1109.xyz) * _1109.w, (-dot(world_pos, _1114.xyz)) * _1114.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1144 = _1063.xyz;\n        vec3 _1146 = _1144 - world_pos;\n        vec3 to_light = _1146;\n        float _1149 = length(_1146);\n        float reach = _1149;\n        bool front = true;\n        if (_1083)\n        {\n            int param_8 = _1055 + 7;\n            reach = max(_1149 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1055 + 4;\n            vec4 _1173 = fa_light_texel(param_9);\n            int param_10 = _1055 + 5;\n            vec4 _1178 = fa_light_texel(param_10);\n            int param_11 = _1055 + 6;\n            vec4 _1183 = fa_light_texel(param_11);\n            float _1184 = _1183.w;\n            int param_12 = _1055 + 2;\n            vec3 _1191 = normalize(fa_light_texel(param_12).xyz);\n            bool _1193 = _1184 > 1.5;\n            bool _1201;\n            if (!_1193)\n            {\n                _1201 = dot(_1191, to_light) < 0.0;\n            }\n            else\n            {\n                _1201 = _1193;\n            }\n            front = _1201;\n            vec3 r = vec3(0.0);\n            vec3 _1210 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1214 = dot(n, n) > 0.5;\n            bool _1222;\n            if (_1214)\n            {\n                _1222 = dot(_1210, _1210) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1222 = _1214;\n            }\n            if (_1222)\n            {\n                r = reflect(-normalize(_1210), normalize(n));\n            }\n            vec3 param_13 = _1144;\n            vec3 param_14 = _1191;\n            vec3 param_15 = _1173.xyz;\n            vec3 param_16 = _1178.xyz;\n            float param_17 = _1173.w;\n            float param_18 = _1178.w;\n            float param_19 = _1184;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1258 = length(to_light);\n        dist = _1258;\n        l = to_light / vec3(max(_1258, 9.9999997473787516355514526367188e-05));\n        float _1272 = reach / max(_1063.w, 0.001000000047497451305389404296875);\n        float _1278 = clamp(1.0 - (_1272 * _1272), 0.0, 1.0);\n        float _1280;\n        if (front)\n        {\n            _1280 = _1278 * _1278;\n        }\n        else\n        {\n            _1280 = 0.0;\n        }\n        atten = _1280;\n        bool _1291 = _1071 < 2.5;\n        if ((_1071 > 1.5) && _1291)\n        {\n            int param_22 = _1055 + 2;\n            vec4 _1299 = fa_light_texel(param_22);\n            float _1309 = _1299.w;\n            int param_23 = _1055 + 3;\n            vec4 _1314 = fa_light_texel(param_23);\n            float _1315 = _1314.x;\n            float cos_inner = _1315;\n            if (_1315 > 1.5)\n            {\n                cos_inner = mix(_1309, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1309, cos_inner, dot(-l, normalize(_1299.xyz)));\n        }\n        if (_1059 && (_1071 < 1.5))\n        {\n            int param_24 = _1055 + 6;\n            vec4 _1339 = fa_light_texel(param_24);\n            if (_1339.z > 0.5)\n            {\n                vec3 _1347 = -to_light;\n                int param_25 = _1055 + 4;\n                int param_26 = _1055 + 5;\n                vec3 _1361 = fa_light_texel(param_25).xyz;\n                vec3 _1365 = fa_light_texel(param_26).xyz;\n                vec3 _1374 = vec3(dot(_1347, _1361), dot(_1347, _1365), dot(_1347, cross(_1361, _1365)));\n                vec3 param_27 = _1374;\n                int _1378 = fa_cube_face(param_27);\n                int param_28 = _1378;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1405 = vec2(dot(_1374, cross(param_29, param_30)), dot(_1374, param_30)) / vec2(max(dot(_1374, param_29), 9.9999997473787516355514526367188e-05));\n                int _1409 = _1378 / 3;\n                vec2 param_31 = _1339.xy + (vec2(float(_1378 - (_1409 * 3)), float(_1409)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1405.x), 0.5 - (0.5 * _1405.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1055 + 7;\n            vec4 _1439 = fa_light_texel(param_33);\n            if (_1439.z > 0.5)\n            {\n                int param_34 = _1055 + 2;\n                int param_35 = _1055 + 4;\n                int param_36 = _1055 + 5;\n                vec2 param_37 = _1439.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1059 && _1291)\n            {\n                int param_42 = _1055 + 6;\n                vec4 _1486 = fa_light_texel(param_42);\n                int param_43 = _1055 + 7;\n                vec4 _1491 = fa_light_texel(param_43);\n                bool _1494 = _1486.z > 0.5;\n                bool _1501;\n                if (!_1494)\n                {\n                    _1501 = _1491.z > 0.5;\n                }\n                else\n                {\n                    _1501 = _1494;\n                }\n                if (_1501)\n                {\n                    int param_44 = _1055 + 2;\n                    vec4 _1508 = fa_light_texel(param_44);\n                    vec3 _1512 = normalize(_1508.xyz);\n                    int param_45 = _1055 + 4;\n                    vec4 _1517 = fa_light_texel(param_45);\n                    int param_46 = _1055 + 5;\n                    vec4 _1522 = fa_light_texel(param_46);\n                    if (_1494)\n                    {\n                        vec3 _1530 = -to_light;\n                        float _1537 = _1508.w;\n                        float _1553 = 0.5 / max(dot(_1530, _1512) * (sqrt(max(1.0 - (_1537 * _1537), 0.0)) / max(_1537, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1486.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1530, _1517.xyz) * _1553), 0.5 - (dot(_1530, _1522.xyz) * _1553));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1491.z > 0.5)\n                    {\n                        vec2 param_49 = _1491.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1512;\n                        vec3 param_52 = _1517.xyz;\n                        vec3 param_53 = _1522.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10016 = _1068.xyz * atten;\n    if (_1059)\n    {\n        _10016 *= fa_light_tint;\n    }\n    int _1622;\n    if (_1085)\n    {\n        _1622 = 0;\n    }\n    else\n    {\n        _1622 = ((_1071 > 1.5) && (_1071 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10016, atten, 1.0, dist, _1622);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2348;\n    if (i == 0)\n    {\n        _2348 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2364;\n        if (i == 1)\n        {\n            _2364 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2372;\n            if (i == 2)\n            {\n                _2372 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2372 = fa_shadows[24].w;\n            }\n            _2364 = _2372;\n        }\n        _2348 = _2364;\n    }\n    return _2348;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2405 = fa_shadow_depth(param, param_1);\n    float _2409;\n    if (conv.x < 0.5)\n    {\n        _2409 = _2405;\n    }\n    else\n    {\n        _2409 = (conv.y * conv.z) / (conv.z - (_2405 * (conv.z - conv.y)));\n    }\n    return _2409;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2455 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2461 = vec2(cos(_2455), sin(_2455));\n    vec2 dir = _2461;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2470;\n        if (k < 0.0)\n        {\n            _2470 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2470 = k;\n        }\n        float _2489 = clamp((_2470 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2508 = sqrt((float(i) + 0.5) * 0.0625) * _2489;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2508));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2522 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2522 < (zr - (_2508 * plane)))\n            {\n                sum += _2522;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2550 = sum / cnt;\n        float _2560;\n        if (k < 0.0)\n        {\n            _2560 = (-k) / max(_2550, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2560 = k;\n        }\n        radius = clamp(((max(zr - _2550, 0.0) * unit) * _2560) / texel_m, 1.5, 16.0);\n        dir = _2461;\n    }\n    float lit = 0.0;\n    int _2586 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2586; i_1++)\n    {\n        float _2605 = sqrt((float(i_1) + 0.5) / float(_2586)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2605));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2605 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2586);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2651 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2656 = clamp(dot(n, l), 0.0, 1.0);\n    float _2662 = sqrt(1.0 - (_2656 * _2656));\n    float _2670 = min(_2662 / max(_2656, 0.20000000298023223876953125), 4.0);\n    float _2675;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2675 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2675 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2700 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2675 * _2662)), 1.0);\n    float _2707 = _2700.x;\n    bool _2710 = _2707 < fa_shadows[ci * 1 + 16].x;\n    bool _2719;\n    if (!_2710)\n    {\n        _2719 = _2707 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2719 = _2710;\n    }\n    bool _2728;\n    if (!_2719)\n    {\n        _2728 = _2700.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2728 = _2719;\n    }\n    bool _2737;\n    if (!_2728)\n    {\n        _2737 = _2700.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2737 = _2728;\n    }\n    bool _2744;\n    if (!_2737)\n    {\n        _2744 = _2700.z > 1.0;\n    }\n    else\n    {\n        _2744 = _2737;\n    }\n    if (_2744)\n    {\n        return -1.0;\n    }\n    float _2752;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2752 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2752 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2700.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2700.z - ((_2752 * (1.0 + (0.5 * _2670))) / _2651);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2651;\n    float param_5 = _2651 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2670, 3.0)) * 0.5) / _2651;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3130 = int(fa_shadows[25].x + 0.5);\n    if (_3130 < 1)\n    {\n        return 1.0;\n    }\n    float _3145 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3130 - 1;\n    if (_3145 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3157 = _3130 > 1;\n    bool _3164;\n    if (_3157)\n    {\n        _3164 = _3145 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3164 = _3157;\n    }\n    if (_3164)\n    {\n        ci = 1;\n    }\n    bool _3168 = _3130 > 2;\n    bool _3175;\n    if (_3168)\n    {\n        _3175 = _3145 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3175 = _3168;\n    }\n    if (_3175)\n    {\n        ci = 2;\n    }\n    bool _3179 = _3130 > 3;\n    bool _3186;\n    if (_3179)\n    {\n        _3186 = _3145 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3186 = _3179;\n    }\n    if (_3186)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3197 = min(_3130, 4);\n    float _3238;\n    for (int c = ci; c < _3197; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3217 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3217;\n            break;\n        }\n        if (_3217 < 0.0)\n        {\n            continue;\n        }\n        s = _3217;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3238 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3238 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3257 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3238, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3145 - (fa_shadow_split_at(param_7) - _3257)) / _3257, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3289;\n        if ((ci + 1) < _3130)\n        {\n            _3289 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3289 = 1.0;\n        }\n        s = mix(s, _3289, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3397 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3403;\n    if (_3397)\n    {\n        _3403 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3403 = _3397;\n    }\n    if (_3403)\n    {\n        float _3417 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3425 = vec4(fa_world_pos, 1.0);\n        float _3431 = dot(fa_mesh_fs_params[28], _3425);\n        if (_3431 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3450 = vec2(dot(fa_mesh_fs_params[26], _3425), dot(fa_mesh_fs_params[27], _3425)) / vec2(_3431);\n            float _3455 = (_3450.x * 0.5) + 0.5;\n            float _3459;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3459 = (_3450.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3459 = 0.5 - (_3450.y * 0.5);\n            }\n            bool _3475 = _3455 >= 0.0;\n            bool _3481;\n            if (_3475)\n            {\n                _3481 = _3455 < 1.0;\n            }\n            else\n            {\n                _3481 = _3475;\n            }\n            bool _3487;\n            if (_3481)\n            {\n                _3487 = _3459 >= 0.0;\n            }\n            else\n            {\n                _3487 = _3481;\n            }\n            bool _3493;\n            if (_3487)\n            {\n                _3493 = _3459 < 1.0;\n            }\n            else\n            {\n                _3493 = _3487;\n            }\n            if (_3493)\n            {\n                vec4 _3518 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3455, _3459) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3521 = _3518.w > 0.5;\n                bool _3537;\n                if (_3521)\n                {\n                    _3537 = abs(_3417 - _3518.x) <= (((0.00200000009499490261077880859375 * _3417) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3537 = _3521;\n                }\n                if (_3537)\n                {\n                    rt_hit = true;\n                    rt_vis = _3518.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3544 = !rt_hit;\n    bool _3551;\n    if (!_3544)\n    {\n        _3551 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3551 = _3544;\n    }\n    if (_3551)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3567;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3567 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3567 = rt_vis;\n        }\n        return _3567;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3590 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3593 = _3590.w > 0.5;\n    bool _3603;\n    if (_3593)\n    {\n        _3603 = abs(d - _3590.x) <= tol;\n    }\n    else\n    {\n        _3603 = _3593;\n    }\n    if (_3603)\n    {\n        best = min(best, mod(floor(_3590.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2810 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2817;\n    if (!_2810)\n    {\n        _2817 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2817 = _2810;\n    }\n    if (_2817)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2830 = fa_light_texel(param);\n    float _2831 = _2830.x;\n    if (_2831 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2840 = int(_2831 + 0.5);\n    int param_1 = _2840;\n    vec4 _2844 = fa_light_texel(param_1);\n    int param_2 = _2840 + 1;\n    vec4 _2849 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2852 = _2844.y;\n    if (_2852 > 0.0)\n    {\n        float _2869 = 1.0 - smoothstep(0.75 * _2852, _2852, length(world - fa_shadows[27].xyz));\n        fade = _2869;\n        if (_2869 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2844.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2893 = (_2840 + 2) + (face * 6);\n    int param_4 = _2893;\n    int param_5 = _2893 + 1;\n    int param_6 = _2893 + 3;\n    vec4 _2907 = fa_light_texel(param_6);\n    int param_7 = _2893 + 4;\n    vec4 _2912 = fa_light_texel(param_7);\n    int param_8 = _2893 + 5;\n    vec4 _2917 = fa_light_texel(param_8);\n    float _2929 = _2917.x * max(dot(_2907, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2934 = clamp(dot(n, l), 0.0, 1.0);\n    float _2957 = clamp(dot(n, _2907.xyz), -1.0, 1.0);\n    float _2976 = min(sqrt(1.0 - (_2957 * _2957)) / max(abs(dot(n, world - lpos)) / max(dot(_2907, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2979 = _2849.y;\n    float _2981;\n    if (_2979 > 0.0)\n    {\n        _2981 = _2979;\n    }\n    else\n    {\n        _2981 = 1.5 * _2929;\n    }\n    vec4 _3001 = vec4(world + (n * (_2981 * sqrt(1.0 - (_2934 * _2934)))), 1.0);\n    float _3005 = dot(_2907, _3001);\n    float _3008 = _2917.y;\n    if (_3005 < _3008)\n    {\n        return 1.0;\n    }\n    vec2 _3023 = vec2(dot(fa_light_texel(param_4), _3001), dot(fa_light_texel(param_5), _3001)) / vec2(_3005);\n    float _3025 = _3023.x;\n    bool _3028 = _3025 < _2912.x;\n    bool _3037;\n    if (!_3028)\n    {\n        _3037 = _3025 > _2912.z;\n    }\n    else\n    {\n        _3037 = _3028;\n    }\n    bool _3046;\n    if (!_3037)\n    {\n        _3046 = _3023.y < _2912.y;\n    }\n    else\n    {\n        _3046 = _3037;\n    }\n    bool _3055;\n    if (!_3046)\n    {\n        _3055 = _3023.y > _2912.w;\n    }\n    else\n    {\n        _3055 = _3046;\n    }\n    if (_3055)\n    {\n        return 1.0;\n    }\n    float _3061 = _2849.x;\n    float _3063;\n    if (_3061 > 0.0)\n    {\n        _3063 = _3061;\n    }\n    else\n    {\n        _3063 = 1.5 * _2929;\n    }\n    vec2 param_9 = _3023;\n    vec4 param_10 = _2912;\n    float param_11 = _3005 - (_3063 * (1.0 + (0.5 * _2976)));\n    float param_12 = _2929;\n    float param_13 = 1.0;\n    float param_14 = _2917.z * 0.25;\n    float param_15 = (_2929 * min(_2976, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3008, _2917.z);\n    int param_17 = int(_2844.z + 0.5);\n    float param_18 = _2844.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3623 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3629;\n    if (_3623)\n    {\n        _3629 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3629 = _3623;\n    }\n    bool _3635;\n    if (_3629)\n    {\n        _3635 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3635 = _3629;\n    }\n    if (_3635)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3647 = fa_light_texel(param);\n        float _3648 = _3647.z;\n        if (_3648 > 0.5)\n        {\n            traced = true;\n            float _3661 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3667 = ((0.00200000009499490261077880859375 * _3661) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3673 = vec4(world, 1.0);\n            float _3678 = dot(fa_mesh_fs_params[28], _3673);\n            if (_3678 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3695 = vec2(dot(fa_mesh_fs_params[26], _3673), dot(fa_mesh_fs_params[27], _3673)) / vec2(_3678);\n                float _3700 = (_3695.x * 0.5) + 0.5;\n                float _3704;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3704 = (_3695.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3704 = 0.5 - (_3695.y * 0.5);\n                }\n                bool _3720 = _3700 >= 0.0;\n                bool _3726;\n                if (_3720)\n                {\n                    _3726 = _3700 < 1.0;\n                }\n                else\n                {\n                    _3726 = _3720;\n                }\n                bool _3732;\n                if (_3726)\n                {\n                    _3732 = _3704 >= 0.0;\n                }\n                else\n                {\n                    _3732 = _3726;\n                }\n                bool _3738;\n                if (_3732)\n                {\n                    _3738 = _3704 < 1.0;\n                }\n                else\n                {\n                    _3738 = _3732;\n                }\n                if (_3738)\n                {\n                    ivec2 _3745 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3756 = clamp(ivec2(vec2(_3700, _3704) * fa_mesh_fs_params[24].zw), ivec2(0), _3745 - ivec2(1));\n                    float _3760;\n                    if (_3648 < 1.5)\n                    {\n                        _3760 = 1.0;\n                    }\n                    else\n                    {\n                        _3760 = (_3648 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3775 = texelFetch(fa_screen_tex_fa_shadow_smp, _3756, 0);\n                    bool _3778 = _3775.w > 0.5;\n                    bool _3788;\n                    if (_3778)\n                    {\n                        _3788 = abs(_3661 - _3775.x) <= _3667;\n                    }\n                    else\n                    {\n                        _3788 = _3778;\n                    }\n                    if (_3788)\n                    {\n                        best = mod(floor(_3775.z / _3760), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3756 + ivec2(-1);\n                        ivec2 param_2 = _3745;\n                        float param_3 = _3661;\n                        float param_4 = _3667;\n                        float param_5 = _3760;\n                        float param_6 = best;\n                        float _3814 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3814;\n                        ivec2 param_7 = _3756 + ivec2(0, -1);\n                        ivec2 param_8 = _3745;\n                        float param_9 = _3661;\n                        float param_10 = _3667;\n                        float param_11 = _3760;\n                        float param_12 = _3814;\n                        float _3829 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3829;\n                        ivec2 param_13 = _3756 + ivec2(1, -1);\n                        ivec2 param_14 = _3745;\n                        float param_15 = _3661;\n                        float param_16 = _3667;\n                        float param_17 = _3760;\n                        float param_18 = _3829;\n                        float _3844 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3844;\n                        ivec2 param_19 = _3756 + ivec2(-1, 0);\n                        ivec2 param_20 = _3745;\n                        float param_21 = _3661;\n                        float param_22 = _3667;\n                        float param_23 = _3760;\n                        float param_24 = _3844;\n                        float _3859 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3859;\n                        ivec2 param_25 = _3756 + ivec2(1, 0);\n                        ivec2 param_26 = _3745;\n                        float param_27 = _3661;\n                        float param_28 = _3667;\n                        float param_29 = _3760;\n                        float param_30 = _3859;\n                        float _3874 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3874;\n                        ivec2 param_31 = _3756 + ivec2(-1, 1);\n                        ivec2 param_32 = _3745;\n                        float param_33 = _3661;\n                        float param_34 = _3667;\n                        float param_35 = _3760;\n                        float param_36 = _3874;\n                        float _3889 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3889;\n                        ivec2 param_37 = _3756 + ivec2(0, 1);\n                        ivec2 param_38 = _3745;\n                        float param_39 = _3661;\n                        float param_40 = _3667;\n                        float param_41 = _3760;\n                        float param_42 = _3889;\n                        float _3904 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3904;\n                        ivec2 param_43 = _3756 + ivec2(1);\n                        ivec2 param_44 = _3745;\n                        float param_45 = _3661;\n                        float param_46 = _3667;\n                        float param_47 = _3760;\n                        float param_48 = _3904;\n                        float _3919 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3919;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3922 = !traced;\n    bool _3929;\n    if (!_3922)\n    {\n        _3929 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3929 = _3922;\n    }\n    if (_3929)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5802 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5809;\n    if (!_5802)\n    {\n        _5809 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5809 = _5802;\n    }\n    if (_5809)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5822 = fa_light_texel(param);\n    float _5823 = _5822.y;\n    float len = _5823;\n    if (_5823 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5835 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5844 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5835);\n    if (_5844 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5850 = len;\n    float _5853 = min(_5850, 0.89999997615814208984375 * dist);\n    len = _5853;\n    float _5858 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5835);\n    float _5863 = _5858 + (0.5 * _5853);\n    vec3 _5869 = world + (gn * _5858);\n    float _5871 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5932;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5886 = (float(k) + _5871) * 0.083333335816860198974609375;\n        vec3 _5894 = _5869 + (l * (_5886 * len));\n        vec4 _5900 = vec4(_5894, 1.0);\n        float _5905 = dot(fa_mesh_fs_params[28], _5900);\n        if (_5905 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5923 = vec2(dot(fa_mesh_fs_params[26], _5900), dot(fa_mesh_fs_params[27], _5900)) / vec2(_5905);\n        float _5927 = _5923.x * 0.5;\n        float _5928 = _5927 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5932 = (_5923.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5932 = 0.5 - (_5923.y * 0.5);\n        }\n        bool _5948 = _5928 < 0.0;\n        bool _5955;\n        if (!_5948)\n        {\n            _5955 = _5928 >= 1.0;\n        }\n        else\n        {\n            _5955 = _5948;\n        }\n        bool _5962;\n        if (!_5955)\n        {\n            _5962 = _5932 < 0.0;\n        }\n        else\n        {\n            _5962 = _5955;\n        }\n        bool _5969;\n        if (!_5962)\n        {\n            _5969 = _5932 >= 1.0;\n        }\n        else\n        {\n            _5969 = _5962;\n        }\n        if (_5969)\n        {\n            break;\n        }\n        vec4 _5993 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5928, _5932) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5993.w < 0.5)\n        {\n            continue;\n        }\n        float _6011 = (dot(fa_mesh_fs_params[29].xyz, _5894) + fa_mesh_fs_params[29].w) - _5993.x;\n        if ((_6011 > _5858) && (_6011 < _5863))\n        {\n            occ = max(occ, (1.0 - (_5886 * _5886)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5928, 0.5 - _5927), min(_5932, 1.0 - _5932))));\n        }\n    }\n    return 1.0 - (occ * _5844);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6673 = fa_baked_keep(param);\n    if (_6673 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6699 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10085 = _6699.color;\n    float _10086 = _6699.attenuation;\n    float _10087 = _6699.shadow;\n    bool _6702 = _6699.type == 0;\n    if (_6702 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6699.direction;\n        float _6713 = fa_shadow_factor(param_5, param_6);\n        _10087 = _6713;\n        _10085 *= _6713;\n    }\n    else\n    {\n        bool _6724 = _6699.type != 0;\n        bool _6730;\n        if (_6724)\n        {\n            _6730 = _10086 > 0.0;\n        }\n        else\n        {\n            _6730 = _6724;\n        }\n        if (_6730)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6699.direction;\n            float _6749 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10087 = _6749;\n            _10085 *= _6749;\n        }\n    }\n    bool _6759 = fa_mesh_fs_params[24].x > 0.5;\n    bool _6765;\n    if (_6759)\n    {\n        _6765 = _10086 > 0.0;\n    }\n    else\n    {\n        _6765 = _6759;\n    }\n    if (_6765)\n    {\n        float _6772;\n        if (_6702)\n        {\n            _6772 = 1000000000.0;\n        }\n        else\n        {\n            _6772 = _6699._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6699.direction;\n        float param_18 = _6772;\n        float _6790 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10087 *= _6790;\n        _10085 *= _6790;\n    }\n    float _6803 = _10086;\n    float _6804 = _6803 * _6673;\n    _10086 = _6804;\n    vec3 _6808 = _10085;\n    vec3 _6809 = _6808 * _6673;\n    _10085 = _6809;\n    return LightSample(_6699.direction, _6809, _6804, _10087, _6699._distance, _6699.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _6843 = v - (n * dot(v, n));\n    vec3 t = _6843;\n    float _6847 = dot(_6843, _6843);\n    float l2 = _6847;\n    if (_6847 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _6857;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _6857 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _6857 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _6857;\n        l2 = dot(_6857, _6857);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7244;\n    if ((j == 0) || (j == 7))\n    {\n        _7244 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7254;\n        if ((j == 3) || (j == 4))\n        {\n            _7254 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7254 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7244 = _7254;\n    }\n    float _7275;\n    if ((j == 1) || (j == 2))\n    {\n        _7275 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7284;\n        if ((j == 5) || (j == 6))\n        {\n            _7284 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7284 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7275 = _7284;\n    }\n    return (pc + (ex * _7244)) + (ey * _7275);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _6892 = dot(a, a);\n    float _6896 = dot(b, b);\n    if ((_6892 < 1.0000000195414813782625560981111e-24) || (_6896 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6910 = a * inversesqrt(_6892);\n    vec3 _6915 = b * inversesqrt(_6896);\n    float _6919 = dot(_6910, _6915);\n    float _6922 = abs(_6919);\n    float g = (((((((((((0.0416471660137176513671875 * _6922) - 0.1924748718738555908203125) * _6922) + 0.4179156124591827392578125) * _6922) - 0.616057217121124267578125) * _6922) + 0.777722418308258056640625) * _6922) - 0.999542415142059326171875) * _6922) + 1.570791721343994140625;\n    if (_6919 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_6919 * _6919), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_6910, _6915) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _6979 = a.z > 0.0;\n    bool _6983 = b.z > 0.0;\n    if (_6979 && _6983)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_6979 != _6983)\n        {\n            vec3 _7018 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7018.z = 0.0;\n            if (_6979)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7018;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7018;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7018;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7018;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7067 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7093 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7119 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7145 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7067;\n    vec3 param_1 = _7093;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7093;\n    vec3 param_7 = _7119;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7119;\n    vec3 param_13 = _7145;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7145;\n    vec3 param_19 = _7067;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7313 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7331;\n    for (int k = 0; k < (2 * _7313); k++)\n    {\n        bool _7328 = k >= _7313;\n        if (_7328)\n        {\n            _7331 = k - _7313;\n        }\n        else\n        {\n            _7331 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7313 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7377 = 2 * _7331;\n            int param_4 = _7377 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7377 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7377 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7414 = bvec4(_7328);\n        vec4 param_16 = vec4(_7414.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7414.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7414.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7414.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7425 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7328)\n        {\n            vec2 _10341 = sum;\n            _10341.y = _10341.y + _7425;\n            sum = _10341;\n        }\n        else\n        {\n            vec2 _10344 = sum;\n            _10344.x = _10344.x + _7425;\n            sum = _10344;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7449 = fa_light_base(param);\n    int param_1 = _7449;\n    int param_2 = _7449 + 1;\n    int param_3 = _7449 + 2;\n    int param_4 = _7449 + 4;\n    vec4 _7471 = fa_light_texel(param_4);\n    int param_5 = _7449 + 5;\n    vec4 _7476 = fa_light_texel(param_5);\n    int param_6 = _7449 + 6;\n    vec4 _7481 = fa_light_texel(param_6);\n    float _7482 = _7481.w;\n    vec3 _7487 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7489 = _7482 < 1.5;\n    bool _7496;\n    if (_7489)\n    {\n        _7496 = dot(normalize(fa_light_texel(param_3).xyz), _7487) >= 0.0;\n    }\n    else\n    {\n        _7496 = _7489;\n    }\n    if (_7496)\n    {\n        return vec3(0.0);\n    }\n    bool _7505 = (_7482 > 0.5) && _7489;\n    float _7509 = _7505 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7512 = _7471.xyz;\n    float _7514 = _7471.w;\n    vec3 _7520 = _7476.xyz;\n    float _7522 = _7476.w;\n    vec3 up = _7520 * (_7522 * _7509);\n    float _7528;\n    if (_7505)\n    {\n        _7528 = (3.1415927410125732421875 * _7514) * _7514;\n    }\n    else\n    {\n        _7528 = (4.0 * _7514) * _7522;\n    }\n    if (_7482 > 1.5)\n    {\n        vec3 _7554 = cross(_7512, -_7487);\n        vec3 perp = _7554;\n        float _7558 = dot(_7554, _7554);\n        vec3 _7561;\n        if (_7558 > 1.0000000133514319600180897396058e-10)\n        {\n            _7561 = perp * inversesqrt(_7558);\n        }\n        else\n        {\n            _7561 = _7520;\n        }\n        perp = _7561;\n        up = _7561 * _7522;\n    }\n    float _7582 = max(_7528, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7592 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7592;\n    vec3 param_10 = n;\n    vec3 param_11 = _7487;\n    vec3 param_12 = _7592;\n    vec3 param_13 = n;\n    vec3 param_14 = _7512 * (_7514 * _7509);\n    vec3 param_15 = _7592;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7623 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7623;\n    vec2 param_21 = _7623 + vec2(64.0, 0.0);\n    vec4 _7633 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7482;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7645 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7645.x) + (((f0 * _7633.x) + ((vec3(f90) - f0) * _7633.y)) * _7645.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7487, _7487)) + _7582) / _7582) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5539 = 1.0 / alpha;\n    return ((2.0 + _5539) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5539)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5574 = max(dot(L.nc, l), 0.0);\n    float _5580 = max(dot(L.nc, h), 0.0);\n    float _5589 = ((_5580 * _5580) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5589) * _5589)) * (0.5 / max(mix((2.0 * _5574) * L.coat_ndv, _5574 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5574)) * _5574;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7682;\n    if (L.sheen_on)\n    {\n        _7682 = L.sheen_scale;\n    }\n    else\n    {\n        _7682 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7682);\n    vec3 _7695 = normalize(l + v);\n    int param = li;\n    vec3 _7706 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7715 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7695), 0.0);\n        float param_3 = _7715;\n        float param_4 = ndv;\n        result += ((L.sheen * _7706) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7715)) * _7715) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7695;\n        float param_8 = max(dot(v, _7695), 0.0);\n        result += (_7706 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5442 = tdh / at;\n    float _5446 = bdh / ab;\n    float _5458 = ((_5442 * _5442) + (_5446 * _5446)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5458) * _5458);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5638 = step(9.9999997473787516355514526367188e-05, ndl);\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5717 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5717) * _5717);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + (((f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0))) * ((d_ggx * vis) * 3.1415927410125732421875)) * _5638);\n    if (L.sheen_on)\n    {\n        float param_13 = L.sheen_alpha;\n        float param_14 = ndh;\n        float param_15 = ndl;\n        float param_16 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_13, param_14) * fa_v_ashikhmin(param_15, param_16)) * 3.1415927410125732421875) * _5638));\n    }\n    vec3 result = base * (L.keep * ndl);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_17 = L;\n        vec3 param_18 = l;\n        vec3 param_19 = h;\n        float param_20 = vdh;\n        result += vec3(fa_layers_coat(param_17, param_18, param_19, param_20));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4845 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4848 = _4845.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4848 * _4848, exp2((-9.27999973297119140625) * ndv)) * _4848) + _4845.y)) + _4845.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4288 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4295 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4302 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4308 = dot(bx.xyz, d);\n    float _4312 = dot(by.xyz, d);\n    float _4316 = dot(bz.xyz, d);\n    float _4322;\n    if (_4308 > 9.9999999747524270787835121154785e-07)\n    {\n        _4322 = (1.0 - _4288) / _4308;\n    }\n    else\n    {\n        float _4336;\n        if (_4308 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4336 = ((-1.0) - _4288) / _4308;\n        }\n        else\n        {\n            _4336 = 1000000015047466219876688855040.0;\n        }\n        _4322 = _4336;\n    }\n    float tx = _4322;\n    float _4353;\n    if (_4312 > 9.9999999747524270787835121154785e-07)\n    {\n        _4353 = (1.0 - _4295) / _4312;\n    }\n    else\n    {\n        float _4366;\n        if (_4312 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4366 = ((-1.0) - _4295) / _4312;\n        }\n        else\n        {\n            _4366 = 1000000015047466219876688855040.0;\n        }\n        _4353 = _4366;\n    }\n    float ty = _4353;\n    float _4382;\n    if (_4316 > 9.9999999747524270787835121154785e-07)\n    {\n        _4382 = (1.0 - _4302) / _4316;\n    }\n    else\n    {\n        float _4395;\n        if (_4316 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4395 = ((-1.0) - _4302) / _4316;\n        }\n        else\n        {\n            _4395 = 1000000015047466219876688855040.0;\n        }\n        _4382 = _4395;\n    }\n    float _4407 = tx;\n    float _4410 = (_4407 > 0.0) ? _4407 : 1000000015047466219876688855040.0;\n    tx = _4410;\n    float _4411 = ty;\n    float _4414 = (_4411 > 0.0) ? _4411 : 1000000015047466219876688855040.0;\n    ty = _4414;\n    float _4424 = min(_4410, min(_4414, (_4382 > 0.0) ? _4382 : 1000000015047466219876688855040.0));\n    if (_4424 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4440 = (fa_world_pos + (d * _4424)) - posw.xyz;\n    vec3 _4445;\n    if (dot(_4440, _4440) > 1.0000000133514319600180897396058e-10)\n    {\n        _4445 = normalize(_4440);\n    }\n    else\n    {\n        _4445 = d;\n    }\n    return _4445;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4120;\n    if (lv == 0)\n    {\n        _4120 = 0.0;\n    }\n    else\n    {\n        _4120 = res + 2.0;\n    }\n    float _4130;\n    if (lv == 0)\n    {\n        _4130 = 0.0;\n    }\n    else\n    {\n        _4130 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4120, _4130)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4176;\n    if (res > 64.5)\n    {\n        _4176 = 5.0;\n    }\n    else\n    {\n        _4176 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4191 = clamp(rough, 0.0, 1.0) * (_4176 - 1.0);\n    int _4198 = int(min(floor(_4191), _4176 - 2.0));\n    float _4203 = _4191 - float(_4198);\n    vec3 param = d;\n    vec2 _4207 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4198;\n    vec2 param_4 = _4207;\n    vec3 _4217 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4203 < 0.00200000009499490261077880859375)\n    {\n        return _4217;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4198 + 1;\n    vec2 param_8 = _4207;\n    return mix(_4217, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4203));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4463 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4467 = _4463 > 0.0005000000237487256526947021484375;\n    bool _4474;\n    if (_4467)\n    {\n        _4474 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4474 = _4467;\n    }\n    if (_4474)\n    {\n        float _4480 = rough * rough;\n        float _4511 = 0.60000002384185791015625 * _4480;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4480)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4511, 0.0500000007450580596923828125 + _4511, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4480 * 0.60000002384185791015625)) * _4463;\n    }\n    vec4 _4575;\n    vec4 _4596;\n    vec4 _4610;\n    vec4 _4624;\n    vec4 _4638;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4463;\n        bool _4565;\n        if (_4467)\n        {\n            _4565 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4565 = _4467;\n        }\n        bool run = _4565;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4575 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4575 = fa_mesh_fs_params[47];\n            }\n            origin = _4575.xy;\n            res = _4575.z;\n            wgt = _4575.w;\n            run = _4575.w > 0.0;\n            if (t == 1)\n            {\n                _4596 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4596 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4610 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4610 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4624 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4624 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4638 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4638 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4596;\n                vec4 param_2 = _4610;\n                vec4 param_3 = _4624;\n                vec4 param_4 = _4638;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _5290;\n        if (L.aniso >= 0.0)\n        {\n            _5290 = L.b;\n        }\n        else\n        {\n            _5290 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_5290, v), _5290), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5321 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5321.x) + (vec3(L.f90) * _5321.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5391 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5391.x) + _5391.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6115 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6119 = fa_xm_origin(param_1);\n    vec2 _6125 = (uv * _6115) - vec2(0.5);\n    vec2 _6128 = fract(_6125);\n    vec2 _6131 = floor(_6125);\n    vec2 param_2 = _6115;\n    vec2 param_3 = _6119;\n    vec2 param_4 = _6131;\n    vec2 param_5 = _6115;\n    vec2 param_6 = _6119;\n    vec2 param_7 = _6131 + vec2(1.0, 0.0);\n    vec2 param_8 = _6115;\n    vec2 param_9 = _6119;\n    vec2 param_10 = _6131 + vec2(0.0, 1.0);\n    vec2 param_11 = _6115;\n    vec2 param_12 = _6119;\n    vec2 param_13 = _6131 + vec2(1.0);\n    vec3 _6173 = vec3(_6128.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6173), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6173), vec3(_6128.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6192 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6196 = clamp(lod, 0.0, _6192);\n    int _6200 = int(floor(_6196));\n    int param = _6200;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6210 = float(_6200);\n    float _6211 = _6196 - _6210;\n    bool _6213 = _6211 > 0.001000000047497451305389404296875;\n    bool _6220;\n    if (_6213)\n    {\n        _6220 = _6210 < _6192;\n    }\n    else\n    {\n        _6220 = _6213;\n    }\n    if (_6220)\n    {\n        int param_2 = _6200 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6211));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6246 = fa_env_brdf(param, param_1);\n    vec3 _6270 = ((vec3(1.0) - clamp((f0 * _6246.x) + (vec3(f90) * _6246.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6270;\n    float _6276 = max(s.thickness, 0.0);\n    bool _6281 = _6276 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6281)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6276);\n    }\n    bool _6306 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6312;\n    if (_6306)\n    {\n        _6312 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6312 = _6306;\n    }\n    bool _6319;\n    if (!_6312)\n    {\n        _6319 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6319 = _6312;\n    }\n    if (_6319)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6334 = vec4(fa_world_pos, 1.0);\n    float _6339 = dot(fa_mesh_fs_params[28], _6334);\n    vec2 uv0 = vec2(0.5);\n    if (_6339 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6357 = vec2(dot(fa_mesh_fs_params[26], _6334), dot(fa_mesh_fs_params[27], _6334)) / vec2(_6339);\n        float _6365;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6365 = (_6357.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6365 = 0.5 - (_6357.y * 0.5);\n        }\n        uv0 = vec2((_6357.x * 0.5) + 0.5, _6365);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6386 = fa_xm_size(param_2);\n        vec2 _6394 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6386);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6394), 0).w > 0.5)\n        {\n            int _6414 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6437 = abs(dx) > _6414;\n                    bool _6445;\n                    if (!_6437)\n                    {\n                        _6445 = abs(dy) > _6414;\n                    }\n                    else\n                    {\n                        _6445 = _6437;\n                    }\n                    if (_6445)\n                    {\n                        continue;\n                    }\n                    vec4 _6466 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6394 + vec2(float(dx), float(dy)), vec2(0.0), _6386 - vec2(1.0))), 0);\n                    if (_6466.w > 0.5)\n                    {\n                        acc += _6466.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6270 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6281)\n    {\n        vec4 _6514 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6276), 1.0);\n        float _6519 = dot(fa_mesh_fs_params[28], _6514);\n        uv = vec2(0.5);\n        if (_6519 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6536 = vec2(dot(fa_mesh_fs_params[26], _6514), dot(fa_mesh_fs_params[27], _6514)) / vec2(_6519);\n            float _6544;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6544 = (_6536.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6544 = 0.5 - (_6536.y * 0.5);\n            }\n            uv = vec2((_6536.x * 0.5) + 0.5, _6544);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3317 = int(fa_shadows[25].x + 0.5);\n    float _3327 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3332 = _3317 > 0;\n    bool _3341;\n    if (_3332)\n    {\n        int param = _3317 - 1;\n        _3341 = _3327 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3341 = _3332;\n    }\n    if (_3341)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3347 = _3317 > 1;\n        bool _3354;\n        if (_3347)\n        {\n            _3354 = _3327 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3354 = _3347;\n        }\n        if (_3354)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3360 = _3317 > 2;\n        bool _3367;\n        if (_3360)\n        {\n            _3367 = _3327 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3367 = _3360;\n        }\n        if (_3367)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3373 = _3317 > 3;\n        bool _3380;\n        if (_3373)\n        {\n            _3380 = _3327 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3380 = _3373;\n        }\n        if (_3380)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7849 = ivec2(frag) & ivec2(3);\n    int _7852 = _7849.x;\n    int _7855 = _7849.y;\n    int _7856 = _7855 & 1;\n    int _7869 = _7855 >> 1;\n    return (float((4 * ((2 * ((_7852 & 1) ^ _7856)) + _7856)) + ((2 * ((_7852 >> 1) ^ _7869)) + _7869)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7892 = fa_mesh_fs_params[54].z > 0.5;\n    if (_7892)\n    {\n        vec3 param = c;\n        vec3 _7897 = fa_linear_to_srgb(param);\n        c = _7897;\n    }\n    float _7902 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _7907;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _7907 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7907 = 0.5;\n    }\n    c = floor((c * _7902) + vec3(_7907)) / vec3(_7902);\n    if (_7892)\n    {\n        vec3 param_2 = c;\n        vec3 _7933 = fa_srgb_to_linear(param_2);\n        c = _7933;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _9744 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9744 = -_9744;\n    }\n    vec2 param = fa_uv;\n    vec2 _9014 = fa_retro_uv(param);\n    vec3 _9024 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9744, fa_world_tangent, _9014, fa_vertex_color, _9024, gl_FrontFacing);\n    Surface _9032 = fa_standard_surface(param_2);\n    vec3 _9775 = _9032.albedo;\n    float _9776 = _9032.alpha;\n    vec3 _9777 = _9032.normal;\n    float _9778 = _9032.metallic;\n    float _9779 = _9032.roughness;\n    float _9780 = _9032.occlusion;\n    vec3 _9781 = _9032.emission;\n    float _9782 = _9032.clearcoat;\n    float _9783 = _9032.clearcoat_roughness;\n    vec3 _9784 = _9032.sheen_color;\n    float _9785 = _9032.sheen_roughness;\n    float _9786 = _9032.anisotropy;\n    float _9787 = _9032.anisotropy_rotation;\n    float _9788 = _9032.specular;\n    float _9789 = _9032.ior;\n    vec3 _9790 = _9032.specular_color;\n    float _9791 = _9032.transmission;\n    float _9792 = _9032.thickness;\n    vec3 _9793 = _9032.attenuation_color;\n    float _9794 = _9032.attenuation_distance;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _9744, fa_world_tangent, _9014, fa_vertex_color, _9024, gl_FrontFacing);\n    Surface param_4 = _9032;\n    surface(param_3, param_4);\n    _9775 = param_4.albedo;\n    _9776 = param_4.alpha;\n    _9777 = param_4.normal;\n    _9778 = param_4.metallic;\n    _9779 = param_4.roughness;\n    _9780 = param_4.occlusion;\n    _9781 = param_4.emission;\n    _9782 = param_4.clearcoat;\n    _9783 = param_4.clearcoat_roughness;\n    _9784 = param_4.sheen_color;\n    _9785 = param_4.sheen_roughness;\n    _9786 = param_4.anisotropy;\n    _9787 = param_4.anisotropy_rotation;\n    _9788 = param_4.specular;\n    _9789 = param_4.ior;\n    _9790 = param_4.specular_color;\n    _9791 = param_4.transmission;\n    _9792 = param_4.thickness;\n    _9793 = param_4.attenuation_color;\n    _9794 = param_4.attenuation_distance;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _9744;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9775 = param_7;\n    _9777 = param_8;\n    if (_9776 < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9775;\n    }\n    else\n    {\n        vec3 _9084 = normalize(_9777);\n        float _9091 = clamp(_9778, 0.0, 1.0);\n        float _9095 = clamp(_9779, 0.0500000007450580596923828125, 1.0);\n        float _9099 = _9095 * _9095;\n        float _9103 = _9099 * _9099;\n        float _9108 = max(dot(_9084, _9024), 9.9999997473787516355514526367188e-05);\n        float _9114 = 1.0 - _9091;\n        float _9115 = clamp(_9791, 0.0, 1.0) * _9114;\n        vec3 _9124 = (_9775 * _9114) * (1.0 - _9115);\n        vec3 _9131 = mix(vec3(0.039999999105930328369140625), _9775, vec3(_9091));\n        vec3 f0 = _9131;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _9744, fa_world_tangent, _9014, fa_vertex_color, _9024, gl_FrontFacing);\n        Surface param_10 = Surface(_9775, _9776, _9777, _9778, _9779, _9780, _9781, _9782, _9783, _9784, _9785, _9786, _9787, _9788, _9789, _9790, _9791, _9792, _9793, _9794);\n        vec3 param_11 = _9084;\n        vec3 param_12 = _9024;\n        float param_13 = _9091;\n        float param_14 = _9095;\n        vec3 param_15 = _9131;\n        FaLayers _9147 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9084;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9124) * _9780;\n        if (_9147.on)\n        {\n            lit *= _9147.base_scale;\n        }\n        int _9169 = fa_cl_ndir + fa_cl_local;\n        float _9234;\n        for (int ln = 0; ln < _9169; ln++)\n        {\n            int param_17 = ln;\n            int _9182 = fa_cl_light(param_17);\n            int param_18 = _9182;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9182;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _9744;\n            LightSample _9198 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9206 = max(dot(_9084, _9198.direction), 0.0);\n            float _9212 = _9198.attenuation * _9198.shadow;\n            vec3 _9217 = normalize(_9198.direction + _9024);\n            float _9222 = max(dot(_9084, _9217), 0.0);\n            float _9227 = max(dot(_9024, _9217), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9147.on)\n                {\n                    _9234 = _9147.f90;\n                }\n                else\n                {\n                    _9234 = 1.0;\n                }\n                int param_22 = _9182;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9084;\n                vec3 param_25 = _9024;\n                vec3 param_26 = _9124;\n                vec3 param_27 = f0;\n                float param_28 = _9234;\n                float param_29 = _9095;\n                float param_30 = _9108;\n                float param_31 = _9212;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9147.on)\n                {\n                    FaLayers param_32 = _9147;\n                    vec3 param_33 = area;\n                    int param_34 = _9182;\n                    vec3 param_35 = _9084;\n                    vec3 param_36 = _9024;\n                    vec3 param_37 = _9198.direction;\n                    float param_38 = _9108;\n                    float param_39 = _9212;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9147.on)\n                {\n                    FaLayers param_40 = _9147;\n                    vec3 param_41 = _9124;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9084;\n                    vec3 param_44 = _9024;\n                    vec3 param_45 = _9198.direction;\n                    vec3 param_46 = _9217;\n                    float param_47 = _9206;\n                    float param_48 = _9108;\n                    float param_49 = _9222;\n                    float param_50 = _9227;\n                    float param_51 = _9099;\n                    float param_52 = _9103;\n                    int param_53 = _9182;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9212));\n                }\n                else\n                {\n                    float _9336 = ((_9222 * _9222) * (_9103 - 1.0)) + 1.0;\n                    int param_54 = _9182;\n                    lit += (((_9124 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9227, 5.0))) * (((_9103 / ((3.1415927410125732421875 * _9336) * _9336)) * (0.5 / max(mix((2.0 * _9206) * _9108, _9206 + _9108, _9099), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9206))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9206 * _9212));\n                }\n            }\n        }\n        FaLayers param_55 = _9147;\n        vec3 param_56 = _9084;\n        vec3 param_57 = _9024;\n        vec3 param_58 = f0;\n        float param_59 = _9095;\n        float param_60 = _9780;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9115 > 0.0)\n        {\n            float _9415;\n            if (_9147.on)\n            {\n                _9415 = _9147.f90;\n            }\n            else\n            {\n                _9415 = 1.0;\n            }\n            float _9423;\n            if (_9147.on)\n            {\n                _9423 = _9147.base_scale;\n            }\n            else\n            {\n                _9423 = 1.0;\n            }\n            Surface param_61 = Surface(_9775, _9776, _9777, _9778, _9779, _9780, _9781, _9782, _9783, _9784, _9785, _9786, _9787, _9788, _9789, _9790, _9791, _9792, _9793, _9794);\n            vec3 param_62 = _9084;\n            vec3 param_63 = _9024;\n            float param_64 = _9095;\n            vec3 param_65 = f0;\n            float param_66 = _9415;\n            float param_67 = _9423;\n            float param_68 = _9115;\n            float param_69 = fa_tr_blend;\n            vec3 _9447 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9447;\n        }\n        result = lit;\n    }\n    vec3 _9454 = result;\n    vec3 _9455 = _9454 + _9781;\n    result = _9455;\n    vec3 param_70 = _9455;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9464 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9471;\n    if (!_9464)\n    {\n        _9471 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9471 = _9464;\n    }\n    if (_9471)\n    {\n        vec3 _9480 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9486 = dot(_9480, fa_mesh_fs_params[9].xyz);\n        bool _9490 = fa_mesh_fs_params[9].w > 0.5;\n        float _9491;\n        if (_9490)\n        {\n            _9491 = _9486;\n        }\n        else\n        {\n            _9491 = length(_9480);\n        }\n        float _9503 = _9491 - fa_mesh_fs_params[8].x;\n        if (_9503 > 0.0)\n        {\n            float _9512 = fa_mesh_fs_params[7].w * _9503;\n            float tau = _9512 * _9512;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9528;\n                if (_9490)\n                {\n                    _9528 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9486);\n                }\n                else\n                {\n                    _9528 = fa_mesh_fs_params[0].y;\n                }\n                float _9549 = mix(_9528, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9491, 0.0, 1.0));\n                float _9553 = fa_world_pos.y - _9549;\n                float _9558 = _9549 - fa_mesh_fs_params[8].z;\n                float _9563 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9566 = _9558 <= 0.0;\n                bool _9567 = !_9566;\n                bool _9573;\n                if (_9567)\n                {\n                    _9573 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9573 = _9566;\n                }\n                float _9574;\n                if (_9573)\n                {\n                    _9574 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9574 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9558, 80.0));\n                }\n                bool _9601;\n                if (_9567)\n                {\n                    _9601 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9601 = _9566;\n                }\n                float _9602;\n                if (_9601)\n                {\n                    _9602 = fa_mesh_fs_params[8].y * _9558;\n                }\n                else\n                {\n                    _9602 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9558, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9627 = _9563 <= 0.0;\n                bool _9634;\n                if (!_9627)\n                {\n                    _9634 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9634 = _9627;\n                }\n                float _9635;\n                if (_9634)\n                {\n                    _9635 = fa_mesh_fs_params[8].y * _9563;\n                }\n                else\n                {\n                    _9635 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9563, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9662;\n                if (abs(_9553) < 0.001000000047497451305389404296875)\n                {\n                    _9662 = _9574;\n                }\n                else\n                {\n                    _9662 = (_9635 - _9602) / _9553;\n                }\n                tau += (_9503 * max(_9662, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9491 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9715 = 1.0 - fa_tr_blend;\n        result /= vec3(_9715);\n        _9776 *= _9715;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _9732 = fa_retro_depth(param_72);\n        result = _9732;\n    }\n    fa_frag_color = vec4(result, _9776);\n}\n\n",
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
            "inst_name": "_53",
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
            "size": 3072,
            "struct_name": "fa_skin",
            "inst_name": "_252",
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
            "size": 896,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_615",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 56,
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
            "inst_name": "_2358",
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
            "inst_name": "_9060",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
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
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _177 = (dot(model[0].xyz, _173) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _177, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _177), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _74 = fa_mesh_vs_params[11].x > 0.0;\n    bool _82;\n    if (_74)\n    {\n        _82 = p.w > 0.0;\n    }\n    else\n    {\n        _82 = _74;\n    }\n    if (_82)\n    {\n        vec2 _96 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _97 = p;\n        float _100 = p.w;\n        float _111 = p.w;\n        vec2 _112 = (floor(((_97.xy / vec2(_100)) * _96) + vec2(0.5)) / _96) * _111;\n        p.x = _112.x;\n        p.y = _112.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _124;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _124 = uv * p.w;\n    }\n    else\n    {\n        _124 = uv;\n    }\n    return _124;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _299;\n    if (has_prev)\n    {\n        _299 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _299 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _314 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _540 = _314.world_pos;\n    mat4 _318 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _325 = vec4(_540, 1.0);\n    fa_world_pos = _540;\n    fa_world_normal = _314.world_normal;\n    fa_world_tangent = _314.world_tangent;\n    fa_vertex_color = _314.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _325;\n    vec4 _346 = fa_retro_snap(param_6);\n    vec2 param_7 = _314.uv;\n    vec4 param_8 = _346;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_318 * _325).z;\n    fa_pre_r0 = vec3(_318[0].x, _318[1].x, _318[2].x);\n    fa_pre_r1 = vec3(_318[0].y, _318[1].y, _318[2].y);\n    fa_pre_r2 = vec3(_318[0].z, _318[1].z, _318[2].z);\n    gl_Position = _346;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_299)\n    {\n        vec4 _406 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _325).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_540 + (fa_prev_model() * _406).xyz) - (model * _406).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[56];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _258;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _258 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _258 = uv;\n    }\n    return _258;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _241 = fa_linear_to_srgb(param);\n        c = _241;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _250 = fa_srgb_to_linear(param_1);\n            c = _250;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _63;\n    if (i.front_facing)\n    {\n        _63 = i.world_normal;\n    }\n    else\n    {\n        _63 = -i.world_normal;\n    }\n    vec3 _88 = normalize(i.world_tangent.xyz - (_63 * dot(_63, i.world_tangent.xyz)));\n    vec3 _116 = normalize(((_88 * m.x) + ((cross(_63, _88) * i.world_tangent.w) * m.y)) + (_63 * m.z));\n    vec3 _119;\n    if (i.front_facing)\n    {\n        _119 = _116;\n    }\n    else\n    {\n        _119 = -_116;\n    }\n    return _119;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _303 = fa_tex_fix(param_2, param_3);\n    vec4 _923 = base_t;\n    _923.x = _303.x;\n    _923.y = _303.y;\n    _923.z = _303.z;\n    base_t = _923;\n    vec4 _319 = (_923 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _878 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _355 = fa_tex_fix(param_6, param_7);\n        vec3 _358 = (_355 * 2.0) - vec3(1.0);\n        vec2 _363 = _358.xy * fa_mesh_fs_params[6].x;\n        vec3 _931 = _358;\n        _931.x = _363.x;\n        _931.y = _363.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _931;\n        _878 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _394 = fa_tex_fix(param_12, param_13);\n    vec4 _934 = mrt;\n    _934.x = _394.x;\n    _934.y = _394.y;\n    _934.z = _394.z;\n    mrt = _934;\n    vec4 _426 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _426.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _438 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _470 = fa_tex_fix(param_20, param_21);\n    float _883 = fa_mesh_fs_params[20].x;\n    float _884 = fa_mesh_fs_params[20].y;\n    float _887 = fa_mesh_fs_params[20].z;\n    float _886 = fa_mesh_fs_params[21].w;\n    float _889 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _883 *= _438.y;\n            _884 *= _438.z;\n            _886 *= _426.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _887 *= mrt.x;\n            _889 *= mrt.w;\n        }\n    }\n    return Surface(_319.xyz, _319.w, _878, clamp(fa_mesh_fs_params[5].x * _394.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _394.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_438.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _470), _883, _884, fa_mesh_fs_params[21].xyz, _886, _887, fa_mesh_fs_params[20].w, _889, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _156 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _159;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _159 = _156 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _159 = _156 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_159)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _773 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _773 = -_773;\n    }\n    vec2 param = fa_uv;\n    vec2 _613 = fa_retro_uv(param);\n    vec3 _623 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _773, fa_world_tangent, _613, fa_vertex_color, _623, gl_FrontFacing);\n    Surface _628 = fa_standard_surface(param_1);\n    vec3 _797 = _628.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _773, fa_world_tangent, _613, fa_vertex_color, _623, gl_FrontFacing);\n    Surface param_3 = _628;\n    surface(param_2, param_3);\n    _797 = param_3.normal;\n    if (param_3.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    vec3 _650 = normalize(_797);\n    vec3 _665 = normalize(vec3(dot(fa_pre_r0, _650), dot(fa_pre_r1, _650), dot(fa_pre_r2, _650)));\n    float _677 = _665.z;\n    vec2 e = _665.xy / vec2((abs(_665.x) + abs(_665.y)) + abs(_677));\n    if (_677 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _720 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _727;\n    if (_720)\n    {\n        _727 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _727 = _720;\n    }\n    if (_727)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 896,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_134",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 56,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_639",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[192];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_prev_pal_tex_fa_prev_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _273 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_273 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_273 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_273 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _90 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_90)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _90;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_prev_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _401 = base + (int((joints[i] * 255.0) + 0.5) * 3);\n        int param = _401;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _401 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _401 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _543;\n    if (has_prev)\n    {\n        _543 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _543 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _558 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _801 = _558.world_pos;\n    mat4 _562 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _569 = vec4(_801, 1.0);\n    fa_world_pos = _801;\n    fa_world_normal = _558.world_normal;\n    fa_world_tangent = _558.world_tangent;\n    fa_vertex_color = _558.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _569;\n    vec4 _590 = fa_retro_snap(param_6);\n    vec2 param_7 = _558.uv;\n    vec4 param_8 = _590;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_562 * _569).z;\n    fa_pre_r0 = vec3(_562[0].x, _562[1].x, _562[2].x);\n    fa_pre_r1 = vec3(_562[0].y, _562[1].y, _562[2].y);\n    fa_pre_r2 = vec3(_562[0].z, _562[1].z, _562[2].z);\n    gl_Position = _590;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_543)\n    {\n        vec4 _650 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _569).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_801 + (fa_prev_model() * _650).xyz) - (model * _650).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[56];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _258;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _258 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _258 = uv;\n    }\n    return _258;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _241 = fa_linear_to_srgb(param);\n        c = _241;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _250 = fa_srgb_to_linear(param_1);\n            c = _250;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _63;\n    if (i.front_facing)\n    {\n        _63 = i.world_normal;\n    }\n    else\n    {\n        _63 = -i.world_normal;\n    }\n    vec3 _88 = normalize(i.world_tangent.xyz - (_63 * dot(_63, i.world_tangent.xyz)));\n    vec3 _116 = normalize(((_88 * m.x) + ((cross(_63, _88) * i.world_tangent.w) * m.y)) + (_63 * m.z));\n    vec3 _119;\n    if (i.front_facing)\n    {\n        _119 = _116;\n    }\n    else\n    {\n        _119 = -_116;\n    }\n    return _119;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _303 = fa_tex_fix(param_2, param_3);\n    vec4 _923 = base_t;\n    _923.x = _303.x;\n    _923.y = _303.y;\n    _923.z = _303.z;\n    base_t = _923;\n    vec4 _319 = (_923 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _878 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _355 = fa_tex_fix(param_6, param_7);\n        vec3 _358 = (_355 * 2.0) - vec3(1.0);\n        vec2 _363 = _358.xy * fa_mesh_fs_params[6].x;\n        vec3 _931 = _358;\n        _931.x = _363.x;\n        _931.y = _363.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _931;\n        _878 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _394 = fa_tex_fix(param_12, param_13);\n    vec4 _934 = mrt;\n    _934.x = _394.x;\n    _934.y = _394.y;\n    _934.z = _394.z;\n    mrt = _934;\n    vec4 _426 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _426.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _438 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _470 = fa_tex_fix(param_20, param_21);\n    float _883 = fa_mesh_fs_params[20].x;\n    float _884 = fa_mesh_fs_params[20].y;\n    float _887 = fa_mesh_fs_params[20].z;\n    float _886 = fa_mesh_fs_params[21].w;\n    float _889 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _883 *= _438.y;\n            _884 *= _438.z;\n            _886 *= _426.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _887 *= mrt.x;\n            _889 *= mrt.w;\n        }\n    }\n    return Surface(_319.xyz, _319.w, _878, clamp(fa_mesh_fs_params[5].x * _394.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _394.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_438.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _470), _883, _884, fa_mesh_fs_params[21].xyz, _886, _887, fa_mesh_fs_params[20].w, _889, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _156 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _159;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _159 = _156 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _159 = _156 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_159)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _773 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _773 = -_773;\n    }\n    vec2 param = fa_uv;\n    vec2 _613 = fa_retro_uv(param);\n    vec3 _623 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _773, fa_world_tangent, _613, fa_vertex_color, _623, gl_FrontFacing);\n    Surface _628 = fa_standard_surface(param_1);\n    vec3 _797 = _628.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _773, fa_world_tangent, _613, fa_vertex_color, _623, gl_FrontFacing);\n    Surface param_3 = _628;\n    surface(param_2, param_3);\n    _797 = param_3.normal;\n    if (param_3.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    vec3 _650 = normalize(_797);\n    vec3 _665 = normalize(vec3(dot(fa_pre_r0, _650), dot(fa_pre_r1, _650), dot(fa_pre_r2, _650)));\n    float _677 = _665.z;\n    vec2 e = _665.xy / vec2((abs(_665.x) + abs(_665.y)) + abs(_677));\n    if (_677 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _720 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _727;\n    if (_720)\n    {\n        _727 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _727 = _720;\n    }\n    if (_727)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_83",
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
            "size": 3072,
            "struct_name": "fa_skin",
            "inst_name": "_282",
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
            "inst_name": "_539",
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
            "size": 896,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_134",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 56,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_639",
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
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _60 = cross(model[1].xyz, model[2].xyz);\n    float _66 = (dot(model[0].xyz, _60) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_60 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _66, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _66), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData _190 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _239 = _190.world_pos;\n    fa_world_pos = _239;\n    fa_world_normal = _190.world_normal;\n    fa_world_tangent = _190.world_tangent;\n    fa_uv = _190.uv;\n    fa_vertex_color = _190.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_239, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[56];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _191 = fa_linear_to_srgb(param);\n        c = _191;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _200 = fa_srgb_to_linear(param_1);\n            c = _200;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _242 = fa_tex_fix(param_2, param_3);\n    vec4 _744 = base_t;\n    _744.x = _242.x;\n    _744.y = _242.y;\n    _744.z = _242.z;\n    base_t = _744;\n    vec4 _258 = (_744 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _705 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _294 = fa_tex_fix(param_6, param_7);\n        vec3 _297 = (_294 * 2.0) - vec3(1.0);\n        vec2 _302 = _297.xy * fa_mesh_fs_params[6].x;\n        vec3 _752 = _297;\n        _752.x = _302.x;\n        _752.y = _302.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _752;\n        _705 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _333 = fa_tex_fix(param_12, param_13);\n    vec4 _755 = mrt;\n    _755.x = _333.x;\n    _755.y = _333.y;\n    _755.z = _333.z;\n    mrt = _755;\n    vec4 _365 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _365.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _377 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _409 = fa_tex_fix(param_20, param_21);\n    float _710 = fa_mesh_fs_params[20].x;\n    float _711 = fa_mesh_fs_params[20].y;\n    float _714 = fa_mesh_fs_params[20].z;\n    float _713 = fa_mesh_fs_params[21].w;\n    float _716 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _710 *= _377.y;\n            _711 *= _377.z;\n            _713 *= _365.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _714 *= mrt.x;\n            _716 *= mrt.w;\n        }\n    }\n    return Surface(_258.xyz, _258.w, _705, clamp(fa_mesh_fs_params[5].x * _333.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _333.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_377.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _409), _710, _711, fa_mesh_fs_params[21].xyz, _713, _714, fa_mesh_fs_params[20].w, _716, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _600 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _600 = -_600;\n    }\n    vec3 _561 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _600, fa_world_tangent, fa_uv, fa_vertex_color, _561, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _600, fa_world_tangent, fa_uv, fa_vertex_color, _561, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_122",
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
            "size": 896,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 56,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_577",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[192];\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _165 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_165 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_165 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_165 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _65 = cross(model[1].xyz, model[2].xyz);\n    float _71 = (dot(model[0].xyz, _65) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_65 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _71, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _71), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid main()\n{\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    fa_inst_begin();\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    VertexData _311 = fa_vertex_data(param_2, param_3, param_4, param_5, param_6, param_7);\n    vec3 _360 = _311.world_pos;\n    fa_world_pos = _360;\n    fa_world_normal = _311.world_normal;\n    fa_world_tangent = _311.world_tangent;\n    fa_uv = _311.uv;\n    fa_vertex_color = _311.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_360, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[56];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _191 = fa_linear_to_srgb(param);\n        c = _191;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _200 = fa_srgb_to_linear(param_1);\n            c = _200;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _242 = fa_tex_fix(param_2, param_3);\n    vec4 _744 = base_t;\n    _744.x = _242.x;\n    _744.y = _242.y;\n    _744.z = _242.z;\n    base_t = _744;\n    vec4 _258 = (_744 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _705 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _294 = fa_tex_fix(param_6, param_7);\n        vec3 _297 = (_294 * 2.0) - vec3(1.0);\n        vec2 _302 = _297.xy * fa_mesh_fs_params[6].x;\n        vec3 _752 = _297;\n        _752.x = _302.x;\n        _752.y = _302.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _752;\n        _705 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _333 = fa_tex_fix(param_12, param_13);\n    vec4 _755 = mrt;\n    _755.x = _333.x;\n    _755.y = _333.y;\n    _755.z = _333.z;\n    mrt = _755;\n    vec4 _365 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _365.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _377 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _409 = fa_tex_fix(param_20, param_21);\n    float _710 = fa_mesh_fs_params[20].x;\n    float _711 = fa_mesh_fs_params[20].y;\n    float _714 = fa_mesh_fs_params[20].z;\n    float _713 = fa_mesh_fs_params[21].w;\n    float _716 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _710 *= _377.y;\n            _711 *= _377.z;\n            _713 *= _365.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _714 *= mrt.x;\n            _716 *= mrt.w;\n        }\n    }\n    return Surface(_258.xyz, _258.w, _705, clamp(fa_mesh_fs_params[5].x * _333.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _333.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_377.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _409), _710, _711, fa_mesh_fs_params[21].xyz, _713, _714, fa_mesh_fs_params[20].w, _716, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _600 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _600 = -_600;\n    }\n    vec3 _561 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _600, fa_world_tangent, fa_uv, fa_vertex_color, _561, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _600, fa_world_tangent, fa_uv, fa_vertex_color, _561, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_127",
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
            "size": 3072,
            "struct_name": "fa_skin",
            "inst_name": "_174",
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
            "size": 896,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 56,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_577",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    }
  }
}
