{
  "format": "factoria.shader/1",
  "engine": "0.45.0",
  "template": "f7875a9e51072bafd104e1fd3899dd358d7c362452671a50a2f43719057907a2",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "buffers": [
    {
      "name": "extra",
      "binding": 0,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    },
    {
      "name": "points",
      "binding": 1,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    }
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _200 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _200) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_200 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _139 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _153;\n    if (!_139)\n    {\n        _153 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _153 = _139;\n    }\n    if (_153)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _62 = fa_mesh_vs_params[11].x > 0.0;\n    bool _70;\n    if (_62)\n    {\n        _70 = p.w > 0.0;\n    }\n    else\n    {\n        _70 = _62;\n    }\n    if (_70)\n    {\n        vec2 _84 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _85 = p;\n        float _88 = p.w;\n        float _99 = p.w;\n        vec2 _100 = (floor(((_85.xy / vec2(_88)) * _84) + vec2(0.5)) / _84) * _99;\n        p.x = _100.x;\n        p.y = _100.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _112;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _112 = uv * p.w;\n    }\n    else\n    {\n        _112 = uv;\n    }\n    return _112;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _277 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _373 = _277.uv;\n    VertexData param_6 = _277;\n    vertex(param_6);\n    _373 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _310 = fa_retro_snap(param_7);\n    vec2 param_8 = _373;\n    vec4 param_9 = _310;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _310;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4922[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_fs_params[56];\nuniform vec4 fa_shadows[30];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7803;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _7803 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7803 = uv;\n    }\n    return _7803;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1600 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1607;\n    if (!_1600)\n    {\n        _1607 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1607 = _1600;\n    }\n    bool _1615;\n    if (!_1607)\n    {\n        _1615 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1615 = _1607;\n    }\n    bool _1622;\n    if (!_1615)\n    {\n        _1622 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1622 = _1615;\n    }\n    bool _1629;\n    if (!_1622)\n    {\n        _1629 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1629 = _1622;\n    }\n    if (_1629)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1639 = vec4(world_pos, 1.0);\n    float _1645 = dot(fa_mesh_fs_params[16], _1639);\n    if (!(_1645 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1667 = vec2(dot(fa_mesh_fs_params[14], _1639), dot(fa_mesh_fs_params[15], _1639)) / vec2(_1645);\n    int _1671 = int(fa_mesh_fs_params[18].x);\n    int _1675 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1675) + clamp(int(floor(((_1667.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1675 - 1)) * _1671)) + clamp(int(floor(((_1667.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1671 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1751 = fa_cluster_texel(param);\n    return ivec2(int(_1751.x), int(_1751.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6584 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6587 = fwidth(_6584);\n    bool _6590 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6597;\n    if (!_6590)\n    {\n        _6597 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6597 = _6590;\n    }\n    if (_6597)\n    {\n        fa_rt_slope = min(1.5 * _6587, 0.100000001490116119384765625 * _6584);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6613 = fa_cluster_lookup(param);\n    fa_cl_slot = _6613.x;\n    fa_cl_local = _6613.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7787 = fa_linear_to_srgb(param);\n        c = _7787;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7795 = fa_srgb_to_linear(param_1);\n            c = _7795;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _545;\n    if (i.front_facing)\n    {\n        _545 = i.world_normal;\n    }\n    else\n    {\n        _545 = -i.world_normal;\n    }\n    vec3 _569 = normalize(i.world_tangent.xyz - (_545 * dot(_545, i.world_tangent.xyz)));\n    vec3 _596 = normalize(((_569 * m.x) + ((cross(_545, _569) * i.world_tangent.w) * m.y)) + (_545 * m.z));\n    vec3 _599;\n    if (i.front_facing)\n    {\n        _599 = _596;\n    }\n    else\n    {\n        _599 = -_596;\n    }\n    return _599;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7935 = fa_tex_fix(param_2, param_3);\n    vec4 _10328 = base_t;\n    _10328.x = _7935.x;\n    _10328.y = _7935.y;\n    _10328.z = _7935.z;\n    base_t = _10328;\n    vec4 _7949 = (_10328 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10069 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7983 = fa_tex_fix(param_6, param_7);\n        vec3 _7986 = (_7983 * 2.0) - vec3(1.0);\n        vec2 _7991 = _7986.xy * fa_mesh_fs_params[6].x;\n        vec3 _10336 = _7986;\n        _10336.x = _7991.x;\n        _10336.y = _7991.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _10336;\n        _10069 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8021 = fa_tex_fix(param_12, param_13);\n    vec4 _10339 = mrt;\n    _10339.x = _8021.x;\n    _10339.y = _8021.y;\n    _10339.z = _8021.z;\n    mrt = _10339;\n    vec4 _8051 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8051.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8062 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8094 = fa_tex_fix(param_20, param_21);\n    float _10074 = fa_mesh_fs_params[20].x;\n    float _10075 = fa_mesh_fs_params[20].y;\n    float _10078 = fa_mesh_fs_params[20].z;\n    float _10077 = fa_mesh_fs_params[21].w;\n    float _10080 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10074 *= _8062.y;\n            _10075 *= _8062.z;\n            _10077 *= _8051.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10078 *= mrt.x;\n            _10080 *= mrt.w;\n        }\n    }\n    return Surface(_7949.xyz, _7949.w, _10069, clamp(fa_mesh_fs_params[5].x * _8021.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8021.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8062.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8094), _10074, _10075, fa_mesh_fs_params[21].xyz, _10077, _10078, fa_mesh_fs_params[20].w, _10080, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1831 = rect.zw - rect.xy;\n    vec2 _1835 = _1831 * atlas;\n    vec2 _1839 = ddx * _1835;\n    vec2 _1843 = ddy * _1835;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1831), clamp(0.5 * log2(max(max(dot(_1839, _1839), dot(_1843, _1843)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1876 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1883;\n    if (!_1876)\n    {\n        _1883 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1883 = _1876;\n    }\n    if (_1883)\n    {\n        return;\n    }\n    vec3 _1889 = dFdx(world_pos);\n    vec3 _1892 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1896 = fa_cluster_texel(param);\n    int _1900 = int(_1896.w);\n    if (_1900 < 1)\n    {\n        return;\n    }\n    int _1910 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1910;\n    vec4 _1914 = fa_light_texel(param_1);\n    vec2 _1917 = _1914.yz;\n    int _1921 = int(_1914.w);\n    int param_2 = _1910 + 1;\n    vec4 _1926 = fa_light_texel(param_2);\n    float _1927 = _1926.x;\n    int _1933 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1937 = int(_1896.z);\n    vec3 _2202;\n    for (int k = 0; k < _1900; k++)\n    {\n        int _1950 = _1937 + k;\n        int param_3 = _1921 + (_1950 >> 2);\n        int _1967 = (_1910 + 2) + (int(fa_light_texel(param_3)[_1950 & 3]) * 7);\n        int param_4 = _1967 + 6;\n        vec4 _1972 = fa_light_texel(param_4);\n        if (((int(_1972.w + 0.5) >> _1933) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1967;\n        vec4 _1987 = fa_light_texel(param_5);\n        int param_6 = _1967 + 1;\n        vec4 _1992 = fa_light_texel(param_6);\n        int param_7 = _1967 + 2;\n        vec4 _1997 = fa_light_texel(param_7);\n        vec3 _2000 = _1987.xyz;\n        float _2005 = dot(_2000, world_pos) + _1987.w;\n        vec3 _2007 = _1992.xyz;\n        float _2012 = dot(_2007, world_pos) + _1992.w;\n        vec3 _2014 = _1997.xyz;\n        float _2019 = dot(_2014, world_pos) + _1997.w;\n        bool _2024 = abs(_2005) > 0.5;\n        bool _2032;\n        if (!_2024)\n        {\n            _2032 = abs(_2012) > 0.5;\n        }\n        else\n        {\n            _2032 = _2024;\n        }\n        bool _2040;\n        if (!_2032)\n        {\n            _2040 = abs(_2019) > 0.5;\n        }\n        else\n        {\n            _2040 = _2032;\n        }\n        if (_2040)\n        {\n            continue;\n        }\n        float _2055 = clamp(dot(geo_normal, normalize(_2014)) * _1972.z, 0.0, 1.0);\n        if (_2055 <= 0.0)\n        {\n            continue;\n        }\n        float _2075 = (clamp((0.5 - abs(_2019)) * 10.0, 0.0, 1.0) * _2055) * _1972.x;\n        vec2 _2083 = vec2(_2005 + 0.5, 0.5 - _2012);\n        vec2 _2093 = vec2(dot(_2000, _1889), dot(_2007, _1889));\n        vec2 _2103 = vec2(dot(_2000, _1892), dot(_2007, _1892));\n        int param_8 = _1967 + 5;\n        vec4 _2108 = fa_light_texel(param_8);\n        int param_9 = _1967 + 3;\n        vec4 _2113 = fa_light_texel(param_9);\n        int param_10 = _1967 + 4;\n        vec4 _2118 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2108.xyz;\n        bool _2128 = _2113.z > _2113.x;\n        if (_2128)\n        {\n            vec4 param_11 = _2113;\n            vec2 param_12 = _2083;\n            vec2 param_13 = _1917;\n            vec2 param_14 = _2093;\n            vec2 param_15 = _2103;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1927 > 0.5) && (_1927 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2154 = fa_dc_to_linear(param_16);\n                vec4 _10157 = tx;\n                _10157.x = _2154.x;\n                _10157.y = _2154.y;\n                _10157.z = _2154.z;\n                tx = _10157;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2075 * tex_a) * _2108.w, 0.0, 1.0)));\n        if (_2118.z > _2118.x)\n        {\n            vec4 param_17 = _2118;\n            vec2 param_18 = _2083;\n            vec2 param_19 = _1917;\n            vec2 param_20 = _2093;\n            vec2 param_21 = _2103;\n            vec4 _2198 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1927 > 1.5)\n            {\n                vec3 param_22 = _2198.xyz;\n                vec3 _2208 = fa_dc_to_srgb(param_22);\n                _2202 = _2208;\n            }\n            else\n            {\n                _2202 = _2198.xyz;\n            }\n            vec3 _2217 = (_2202 * 2.0) - vec3(1.0);\n            vec2 _2222 = _2217.xy * _1972.y;\n            vec3 _2244 = (normalize(_2000) * _2222.x) + (normalize(_2007) * _2222.y);\n            vec3 _2247 = normalize(normal);\n            normal = normalize(mix(_2247, normalize((_2247 * max(_2217.z, 0.0500000007450580596923828125)) + (_2244 - (_2247 * dot(_2247, _2244)))), vec3(clamp(_2075 * (_2128 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4847 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4855 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4858 = int(_4847);\n    int _4861 = int(_4855);\n    float _4871 = _4855 - float(_4861);\n    int _4926 = (_4858 * 9) + _4861;\n    int _4946 = ((_4858 + 1) * 9) + _4861;\n    return mix(mix(_4922[_4926], _4922[_4926 + 1], _4871), mix(_4922[_4946], _4922[_4946 + 1], _4871), _4847 - float(_4858));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _9992 = false;\n    float _9993 = 1.0;\n    float _9994 = 1.0;\n    float _9995 = 1.0;\n    float _9996 = 0.0;\n    float _9997 = 0.0;\n    float _9998 = 0.0;\n    float _9999 = 0.0;\n    float _10001 = 1.0;\n    bool _10002 = false;\n    vec3 _10003 = vec3(0.0);\n    float _10004 = 1.0;\n    float _10005 = 1.0;\n    float _10006 = 1.0;\n    float _10007 = 0.0;\n    float _10008 = 0.0;\n    vec3 _10009 = vec3(1.0, 0.0, 0.0);\n    vec3 _10010 = vec3(0.0, 0.0, 1.0);\n    float _10011 = 1.0;\n    float _10012 = 1.0;\n    float _4996 = clamp(s.specular, 0.0, 1.0);\n    float _5000 = clamp(s.ior, 1.0, 3.0);\n    bool _5005 = (_4996 != 1.0) || (_5000 != 1.5);\n    bool _5014;\n    if (!_5005)\n    {\n        _5014 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5014 = _5005;\n    }\n    if (_5014)\n    {\n        float _5022 = (_5000 - 1.0) / (_5000 + 1.0);\n        f0 = mix(min(vec3(_5022 * _5022) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4996, s.albedo, vec3(metallic));\n        _9993 = mix(_4996, 1.0, metallic);\n        _9992 = true;\n    }\n    float _5049 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5049 > 0.0)\n    {\n        float _5057 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _9996 = _5049;\n        _9997 = _5057;\n        float _5064 = _5057 * _5057;\n        _9998 = _5064;\n        _9999 = _5064 * _5064;\n        float _5076 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10001 = _5076;\n        _9994 = 1.0 - (_5049 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5076, 0.0, 1.0), 5.0))));\n        _9992 = true;\n    }\n    vec3 _5095 = max(s.sheen_color, vec3(0.0));\n    float _5104 = max(_5095.x, max(_5095.y, _5095.z));\n    if (_5104 > 0.0)\n    {\n        float _5112 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10002 = true;\n        _10003 = _5095;\n        _10004 = _5112;\n        _10005 = _5112 * _5112;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5112;\n        float _5129 = fa_sheen_albedo(param, param_1);\n        _10007 = _5129;\n        _10006 = 1.0 - min(_5104 * _5129, 1.0);\n        _9992 = true;\n    }\n    _9995 = _9994 * _10006;\n    float _5148 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5148 != 0.0)\n    {\n        vec3 _5163 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5163;\n        if (dot(_5163, _5163) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5175 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5175.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5175.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5175.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5179 = t;\n        vec3 _5180 = normalize(_5179);\n        t = _5180;\n        vec3 _5205 = normalize((_5180 * cos(s.anisotropy_rotation)) + ((cross(n, _5180) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10009 = _5205;\n        _10010 = cross(n, _5205);\n        float _5215 = roughness * roughness;\n        float _5221 = mix(_5215, 1.0, _5148 * _5148);\n        bool _5223 = _5148 > 0.0;\n        _10011 = _5223 ? _5221 : _5215;\n        _10012 = _5223 ? _5215 : _5221;\n        _10008 = _5148;\n        _9992 = true;\n    }\n    return FaLayers(_9992, _9993, _9994, _9995, _9996, _9997, _9998, _9999, i.world_normal, _10001, _10002, _10003, _10004, _10005, _10006, _10007, _10008, _10009, _10010, _10011, _10012);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4014 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4014;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4660 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4665 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4660 > 0.0005000000237487256526947021484375)\n    {\n        if (_4665)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4660;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4660;\n        }\n    }\n    bool _4716 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4716)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4747 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4747)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4665 || _4716) || _4747)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4034 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4037 = _4034.x;\n    float _4039 = _4034.z;\n    vec2 e = vec2(_4037, _4039);\n    if (_4034.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4039)) * ((_4037 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4037)) * ((_4039 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8204 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8209 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8214 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8219 = fa_light_texel(param_3);\n    bool _8222 = _8219.z < 0.5;\n    bool _8230;\n    if (!_8222)\n    {\n        _8230 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8230 = _8222;\n    }\n    if (_8230)\n    {\n        return vec3(0.0);\n    }\n    float _8237 = max(_8204.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8240 = _8209.xyz;\n    vec3 _8244 = _8204.xyz;\n    vec3 _8248 = (fa_world_pos - _8244) / vec3(_8237);\n    vec3 _8257 = min(_8248 + vec3(0.5), (_8240 - vec3(0.5)) - _8248);\n    float _8266 = min(_8257.x, min(_8257.y, _8257.z));\n    if (!(_8266 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8281 = _8240 - vec3(1.0);\n    vec3 _8282 = clamp(_8248, vec3(0.0), _8281);\n    vec3 _8290 = min(floor(_8282), max(_8240 - vec3(2.0), vec3(0.0)));\n    vec3 _8294 = _8282 - _8290;\n    vec3 _8305 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8237));\n    int _8310 = int(_8214.y + 0.5);\n    float _8315 = 0.3257350027561187744140625 * n.y;\n    float _8319 = 0.3257350027561187744140625 * n.z;\n    float _8323 = 0.3257350027561187744140625 * n.x;\n    float _8330 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8337 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8346 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8353 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8366 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8373 = 8 + int(_8219.w);\n    float _8400;\n    float _8413;\n    float _8427;\n    for (int k = 0; k < _8373; k++)\n    {\n        float _8386 = float(k & 1);\n        float _8390 = float((k >> 1) & 1);\n        float _8394 = float((k >> 2) & 1);\n        if (_8386 > 0.5)\n        {\n            _8400 = _8294.x;\n        }\n        else\n        {\n            _8400 = 1.0 - _8294.x;\n        }\n        if (_8390 > 0.5)\n        {\n            _8413 = _8294.y;\n        }\n        else\n        {\n            _8413 = 1.0 - _8294.y;\n        }\n        if (_8394 > 0.5)\n        {\n            _8427 = _8294.z;\n        }\n        else\n        {\n            _8427 = 1.0 - _8294.z;\n        }\n        float _8437 = (_8400 * _8413) * _8427;\n        if (!(_8437 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8450 = min(_8290 + vec3(_8386, _8390, _8394), _8281);\n        int _8470 = int(((_8214.x + _8450.x) + (_8209.x * (_8450.y + (_8209.y * _8450.z)))) + 0.5);\n        vec2 _8485 = vec2(float(_8470 % _8310) * 10.0, 1024.0 + (float(_8470 / _8310) * 11.0));\n        vec2 param_4 = _8485 + vec2(9.5, 10.5);\n        vec4 _8493 = fa_gi_fetch(param_4);\n        bool _8496 = _8493.y < 0.5;\n        bool _8505;\n        if (!_8496)\n        {\n            _8505 = _8493.x > _8219.y;\n        }\n        else\n        {\n            _8505 = _8496;\n        }\n        if (_8505)\n        {\n            continue;\n        }\n        vec3 _8517 = _8305 - (_8244 + (_8450 * _8237));\n        float _8520 = length(_8517);\n        vec3 _8526 = _8517 / vec3(max(_8520, 9.9999997473787516355514526367188e-05));\n        float _8536 = max(9.9999997473787516355514526367188e-05, (dot(-_8526, n) + 1.0) * 0.5);\n        float w = _8437 * (_8536 * _8536);\n        vec3 param_5 = _8526;\n        vec2 param_6 = (_8485 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8555 = fa_gi_fetch(param_6);\n        float _8562 = _8520 / max(_8214.z, 9.9999997473787516355514526367188e-05);\n        float _8565 = _8555.x;\n        if (_8562 > _8565)\n        {\n            float _8578 = max(_8555.y - (_8565 * _8565), 0.0);\n            float _8583 = _8562 - _8565;\n            float _8592 = _8578 / max(_8578 + (_8583 * _8583), 9.9999999600419720025001879548654e-13);\n            w *= ((_8592 * _8592) * _8592);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8485 + vec2(0.5, 10.5);\n        vec2 param_8 = _8485 + vec2(1.5, 10.5);\n        vec2 param_9 = _8485 + vec2(2.5, 10.5);\n        vec2 param_10 = _8485 + vec2(3.5, 10.5);\n        vec2 param_11 = _8485 + vec2(4.5, 10.5);\n        vec2 param_12 = _8485 + vec2(5.5, 10.5);\n        vec2 param_13 = _8485 + vec2(6.5, 10.5);\n        vec2 param_14 = _8485 + vec2(7.5, 10.5);\n        vec2 param_15 = _8485 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8315)) + (fa_gi_fetch(param_9).xyz * _8319)) + (fa_gi_fetch(param_10).xyz * _8323)) + (fa_gi_fetch(param_11).xyz * _8330)) + (fa_gi_fetch(param_12).xyz * _8337)) + (fa_gi_fetch(param_13).xyz * _8346)) + (fa_gi_fetch(param_14).xyz * _8353)) + (fa_gi_fetch(param_15).xyz * _8366)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8266 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8717;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8717 = _8219.x;\n    }\n    else\n    {\n        _8717 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8214.w * _8717);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _8741 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _8746 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8751 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8751) && (k < 8); k++)\n    {\n        int param = _8746 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8741;\n        vec3 _8776 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8781 = param_3 * left;\n        acc += (_8776 * _8781);\n        left -= _8781;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _8810 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8810;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _8852 = vec4(fa_world_pos, 1.0);\n        vec2 _8871 = vec2(dot(fa_mesh_fs_params[26], _8852), dot(fa_mesh_fs_params[27], _8852)) / vec2(max(dot(fa_mesh_fs_params[28], _8852), 9.9999997473787516355514526367188e-05));\n        float _8880;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8880 = (_8871.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8880 = 0.5 - (_8871.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_8871.x * 0.5) + 0.5, _8880) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6554;\n    if (fa_lm.z > 0.5)\n    {\n        _6554 = 0.0;\n    }\n    else\n    {\n        _6554 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6565 = _6554 < 1.0;\n    bool _6571;\n    if (_6565)\n    {\n        int param = li;\n        _6571 = fa_light_baked(param);\n    }\n    else\n    {\n        _6571 = _6565;\n    }\n    return _6571 ? _6554 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _849 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _862 = (c - (ru * hx)) - p;\n        vec3 _868 = ru * (2.0 * hx);\n        float _874 = max(dot(_868, _868), 9.9999999392252902907785028219223e-09);\n        float _878 = dot(_862, _868);\n        float t = clamp((-_878) / _874, 0.0, 1.0);\n        if (_849)\n        {\n            float _893 = dot(r, _868);\n            float _899 = _874 - (_893 * _893);\n            if (abs(_899) > (9.9999997473787516355514526367188e-06 * _874))\n            {\n                t = clamp(((dot(r, _862) * _893) - _878) / _899, 0.0, 1.0);\n            }\n        }\n        return (p + _862) + (_868 * t);\n    }\n    vec3 q = p;\n    float _931 = dot(r, axis);\n    bool _939;\n    if (_849)\n    {\n        _939 = abs(_931) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _939 = _849;\n    }\n    if (_939)\n    {\n        float _949 = dot(c - p, axis) / _931;\n        if (_949 > 0.0)\n        {\n            q = p + (r * _949);\n        }\n    }\n    vec3 _962 = q - c;\n    vec2 xy = vec2(dot(_962, ru), dot(_962, uu));\n    if (shape > 0.5)\n    {\n        float _977 = length(xy);\n        if (_977 > hx)\n        {\n            xy *= (hx / _977);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _611 = abs(d);\n    float _613 = _611.x;\n    float _615 = _611.y;\n    bool _616 = _613 >= _615;\n    bool _624;\n    if (_616)\n    {\n        _624 = _613 >= _611.z;\n    }\n    else\n    {\n        _624 = _616;\n    }\n    int _625;\n    if (_624)\n    {\n        _625 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _639;\n        if (_615 >= _611.z)\n        {\n            _639 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _639 = (d.z > 0.0) ? 4 : 5;\n        }\n        _625 = _639;\n    }\n    return _625;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _769 = dot(d, right);\n    float _773 = dot(d, up);\n    float _784;\n    if (((_769 * _769) + (_773 * _773)) > 1.0000000133514319600180897396058e-10)\n    {\n        _784 = atan(_773, _769) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _784 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_784 - floor(_784)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1015 = fa_light_base(param);\n    bool _1019 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1015;\n    vec4 _1023 = fa_light_texel(param_1);\n    int param_2 = _1015 + 1;\n    vec4 _1028 = fa_light_texel(param_2);\n    float _1031 = _1028.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1043 = _1019 && (_1031 > 2.5);\n    fa_light_is_area = _1043;\n    bool _1045 = _1031 < 0.5;\n    vec3 l;\n    if (_1045)\n    {\n        l = normalize(_1023.xyz);\n        if (_1019)\n        {\n            int param_3 = _1015 + 6;\n            vec4 _1059 = fa_light_texel(param_3);\n            if (_1059.z > 0.5)\n            {\n                int param_4 = _1015 + 4;\n                vec4 _1069 = fa_light_texel(param_4);\n                int param_5 = _1015 + 5;\n                vec4 _1074 = fa_light_texel(param_5);\n                vec2 param_6 = _1059.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1069.xyz) * _1069.w, (-dot(world_pos, _1074.xyz)) * _1074.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1104 = _1023.xyz;\n        vec3 _1106 = _1104 - world_pos;\n        vec3 to_light = _1106;\n        float _1109 = length(_1106);\n        float reach = _1109;\n        bool front = true;\n        if (_1043)\n        {\n            int param_8 = _1015 + 7;\n            reach = max(_1109 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1015 + 4;\n            vec4 _1133 = fa_light_texel(param_9);\n            int param_10 = _1015 + 5;\n            vec4 _1138 = fa_light_texel(param_10);\n            int param_11 = _1015 + 6;\n            vec4 _1143 = fa_light_texel(param_11);\n            float _1144 = _1143.w;\n            int param_12 = _1015 + 2;\n            vec3 _1151 = normalize(fa_light_texel(param_12).xyz);\n            bool _1153 = _1144 > 1.5;\n            bool _1161;\n            if (!_1153)\n            {\n                _1161 = dot(_1151, to_light) < 0.0;\n            }\n            else\n            {\n                _1161 = _1153;\n            }\n            front = _1161;\n            vec3 r = vec3(0.0);\n            vec3 _1170 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1174 = dot(n, n) > 0.5;\n            bool _1182;\n            if (_1174)\n            {\n                _1182 = dot(_1170, _1170) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1182 = _1174;\n            }\n            if (_1182)\n            {\n                r = reflect(-normalize(_1170), normalize(n));\n            }\n            vec3 param_13 = _1104;\n            vec3 param_14 = _1151;\n            vec3 param_15 = _1133.xyz;\n            vec3 param_16 = _1138.xyz;\n            float param_17 = _1133.w;\n            float param_18 = _1138.w;\n            float param_19 = _1144;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1218 = length(to_light);\n        dist = _1218;\n        l = to_light / vec3(max(_1218, 9.9999997473787516355514526367188e-05));\n        float _1232 = reach / max(_1023.w, 0.001000000047497451305389404296875);\n        float _1238 = clamp(1.0 - (_1232 * _1232), 0.0, 1.0);\n        float _1240;\n        if (front)\n        {\n            _1240 = _1238 * _1238;\n        }\n        else\n        {\n            _1240 = 0.0;\n        }\n        atten = _1240;\n        bool _1251 = _1031 < 2.5;\n        if ((_1031 > 1.5) && _1251)\n        {\n            int param_22 = _1015 + 2;\n            vec4 _1259 = fa_light_texel(param_22);\n            float _1269 = _1259.w;\n            int param_23 = _1015 + 3;\n            vec4 _1274 = fa_light_texel(param_23);\n            float _1275 = _1274.x;\n            float cos_inner = _1275;\n            if (_1275 > 1.5)\n            {\n                cos_inner = mix(_1269, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1269, cos_inner, dot(-l, normalize(_1259.xyz)));\n        }\n        if (_1019 && (_1031 < 1.5))\n        {\n            int param_24 = _1015 + 6;\n            vec4 _1299 = fa_light_texel(param_24);\n            if (_1299.z > 0.5)\n            {\n                vec3 _1307 = -to_light;\n                int param_25 = _1015 + 4;\n                int param_26 = _1015 + 5;\n                vec3 _1321 = fa_light_texel(param_25).xyz;\n                vec3 _1325 = fa_light_texel(param_26).xyz;\n                vec3 _1334 = vec3(dot(_1307, _1321), dot(_1307, _1325), dot(_1307, cross(_1321, _1325)));\n                vec3 param_27 = _1334;\n                int _1338 = fa_cube_face(param_27);\n                int param_28 = _1338;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1365 = vec2(dot(_1334, cross(param_29, param_30)), dot(_1334, param_30)) / vec2(max(dot(_1334, param_29), 9.9999997473787516355514526367188e-05));\n                int _1369 = _1338 / 3;\n                vec2 param_31 = _1299.xy + (vec2(float(_1338 - (_1369 * 3)), float(_1369)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1365.x), 0.5 - (0.5 * _1365.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1015 + 7;\n            vec4 _1399 = fa_light_texel(param_33);\n            if (_1399.z > 0.5)\n            {\n                int param_34 = _1015 + 2;\n                int param_35 = _1015 + 4;\n                int param_36 = _1015 + 5;\n                vec2 param_37 = _1399.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1019 && _1251)\n            {\n                int param_42 = _1015 + 6;\n                vec4 _1446 = fa_light_texel(param_42);\n                int param_43 = _1015 + 7;\n                vec4 _1451 = fa_light_texel(param_43);\n                bool _1454 = _1446.z > 0.5;\n                bool _1461;\n                if (!_1454)\n                {\n                    _1461 = _1451.z > 0.5;\n                }\n                else\n                {\n                    _1461 = _1454;\n                }\n                if (_1461)\n                {\n                    int param_44 = _1015 + 2;\n                    vec4 _1468 = fa_light_texel(param_44);\n                    vec3 _1472 = normalize(_1468.xyz);\n                    int param_45 = _1015 + 4;\n                    vec4 _1477 = fa_light_texel(param_45);\n                    int param_46 = _1015 + 5;\n                    vec4 _1482 = fa_light_texel(param_46);\n                    if (_1454)\n                    {\n                        vec3 _1490 = -to_light;\n                        float _1497 = _1468.w;\n                        float _1513 = 0.5 / max(dot(_1490, _1472) * (sqrt(max(1.0 - (_1497 * _1497), 0.0)) / max(_1497, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1446.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1490, _1477.xyz) * _1513), 0.5 - (dot(_1490, _1482.xyz) * _1513));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1451.z > 0.5)\n                    {\n                        vec2 param_49 = _1451.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1472;\n                        vec3 param_52 = _1477.xyz;\n                        vec3 param_53 = _1482.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _9980 = _1028.xyz * atten;\n    if (_1019)\n    {\n        _9980 *= fa_light_tint;\n    }\n    int _1582;\n    if (_1045)\n    {\n        _1582 = 0;\n    }\n    else\n    {\n        _1582 = ((_1031 > 1.5) && (_1031 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _9980, atten, 1.0, dist, _1582);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2314;\n    if (i == 0)\n    {\n        _2314 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2330;\n        if (i == 1)\n        {\n            _2330 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2338;\n            if (i == 2)\n            {\n                _2338 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2338 = fa_shadows[24].w;\n            }\n            _2330 = _2338;\n        }\n        _2314 = _2330;\n    }\n    return _2314;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2371 = fa_shadow_depth(param, param_1);\n    float _2375;\n    if (conv.x < 0.5)\n    {\n        _2375 = _2371;\n    }\n    else\n    {\n        _2375 = (conv.y * conv.z) / (conv.z - (_2371 * (conv.z - conv.y)));\n    }\n    return _2375;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2421 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2427 = vec2(cos(_2421), sin(_2421));\n    vec2 dir = _2427;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2436;\n        if (k < 0.0)\n        {\n            _2436 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2436 = k;\n        }\n        float _2455 = clamp((_2436 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2474 = sqrt((float(i) + 0.5) * 0.0625) * _2455;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2474));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2488 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2488 < (zr - (_2474 * plane)))\n            {\n                sum += _2488;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2516 = sum / cnt;\n        float _2526;\n        if (k < 0.0)\n        {\n            _2526 = (-k) / max(_2516, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2526 = k;\n        }\n        radius = clamp(((max(zr - _2516, 0.0) * unit) * _2526) / texel_m, 1.5, 16.0);\n        dir = _2427;\n    }\n    float lit = 0.0;\n    int _2552 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2552; i_1++)\n    {\n        float _2571 = sqrt((float(i_1) + 0.5) / float(_2552)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2571));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2571 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2552);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2617 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2622 = clamp(dot(n, l), 0.0, 1.0);\n    float _2628 = sqrt(1.0 - (_2622 * _2622));\n    float _2636 = min(_2628 / max(_2622, 0.20000000298023223876953125), 4.0);\n    float _2641;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2641 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2641 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2666 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2641 * _2628)), 1.0);\n    float _2673 = _2666.x;\n    bool _2676 = _2673 < fa_shadows[ci * 1 + 16].x;\n    bool _2685;\n    if (!_2676)\n    {\n        _2685 = _2673 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2685 = _2676;\n    }\n    bool _2694;\n    if (!_2685)\n    {\n        _2694 = _2666.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2694 = _2685;\n    }\n    bool _2703;\n    if (!_2694)\n    {\n        _2703 = _2666.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2703 = _2694;\n    }\n    bool _2710;\n    if (!_2703)\n    {\n        _2710 = _2666.z > 1.0;\n    }\n    else\n    {\n        _2710 = _2703;\n    }\n    if (_2710)\n    {\n        return -1.0;\n    }\n    float _2718;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2718 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2718 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2666.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2666.z - ((_2718 * (1.0 + (0.5 * _2636))) / _2617);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2617;\n    float param_5 = _2617 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2636, 3.0)) * 0.5) / _2617;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3096 = int(fa_shadows[25].x + 0.5);\n    if (_3096 < 1)\n    {\n        return 1.0;\n    }\n    float _3111 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3096 - 1;\n    if (_3111 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3123 = _3096 > 1;\n    bool _3130;\n    if (_3123)\n    {\n        _3130 = _3111 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3130 = _3123;\n    }\n    if (_3130)\n    {\n        ci = 1;\n    }\n    bool _3134 = _3096 > 2;\n    bool _3141;\n    if (_3134)\n    {\n        _3141 = _3111 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3141 = _3134;\n    }\n    if (_3141)\n    {\n        ci = 2;\n    }\n    bool _3145 = _3096 > 3;\n    bool _3152;\n    if (_3145)\n    {\n        _3152 = _3111 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3152 = _3145;\n    }\n    if (_3152)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3163 = min(_3096, 4);\n    float _3204;\n    for (int c = ci; c < _3163; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3183 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3183;\n            break;\n        }\n        if (_3183 < 0.0)\n        {\n            continue;\n        }\n        s = _3183;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3204 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3204 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3223 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3204, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3111 - (fa_shadow_split_at(param_7) - _3223)) / _3223, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3255;\n        if ((ci + 1) < _3096)\n        {\n            _3255 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3255 = 1.0;\n        }\n        s = mix(s, _3255, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3363 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3369;\n    if (_3363)\n    {\n        _3369 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3369 = _3363;\n    }\n    if (_3369)\n    {\n        float _3383 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3391 = vec4(fa_world_pos, 1.0);\n        float _3397 = dot(fa_mesh_fs_params[28], _3391);\n        if (_3397 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3416 = vec2(dot(fa_mesh_fs_params[26], _3391), dot(fa_mesh_fs_params[27], _3391)) / vec2(_3397);\n            float _3421 = (_3416.x * 0.5) + 0.5;\n            float _3425;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3425 = (_3416.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3425 = 0.5 - (_3416.y * 0.5);\n            }\n            bool _3441 = _3421 >= 0.0;\n            bool _3447;\n            if (_3441)\n            {\n                _3447 = _3421 < 1.0;\n            }\n            else\n            {\n                _3447 = _3441;\n            }\n            bool _3453;\n            if (_3447)\n            {\n                _3453 = _3425 >= 0.0;\n            }\n            else\n            {\n                _3453 = _3447;\n            }\n            bool _3459;\n            if (_3453)\n            {\n                _3459 = _3425 < 1.0;\n            }\n            else\n            {\n                _3459 = _3453;\n            }\n            if (_3459)\n            {\n                vec4 _3484 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3421, _3425) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3487 = _3484.w > 0.5;\n                bool _3503;\n                if (_3487)\n                {\n                    _3503 = abs(_3383 - _3484.x) <= (((0.00200000009499490261077880859375 * _3383) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3503 = _3487;\n                }\n                if (_3503)\n                {\n                    rt_hit = true;\n                    rt_vis = _3484.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3510 = !rt_hit;\n    bool _3517;\n    if (!_3510)\n    {\n        _3517 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3517 = _3510;\n    }\n    if (_3517)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3533;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3533 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3533 = rt_vis;\n        }\n        return _3533;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3556 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3559 = _3556.w > 0.5;\n    bool _3569;\n    if (_3559)\n    {\n        _3569 = abs(d - _3556.x) <= tol;\n    }\n    else\n    {\n        _3569 = _3559;\n    }\n    if (_3569)\n    {\n        best = min(best, mod(floor(_3556.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2776 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2783;\n    if (!_2776)\n    {\n        _2783 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2783 = _2776;\n    }\n    if (_2783)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2796 = fa_light_texel(param);\n    float _2797 = _2796.x;\n    if (_2797 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2806 = int(_2797 + 0.5);\n    int param_1 = _2806;\n    vec4 _2810 = fa_light_texel(param_1);\n    int param_2 = _2806 + 1;\n    vec4 _2815 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2818 = _2810.y;\n    if (_2818 > 0.0)\n    {\n        float _2835 = 1.0 - smoothstep(0.75 * _2818, _2818, length(world - fa_shadows[27].xyz));\n        fade = _2835;\n        if (_2835 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2810.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2859 = (_2806 + 2) + (face * 6);\n    int param_4 = _2859;\n    int param_5 = _2859 + 1;\n    int param_6 = _2859 + 3;\n    vec4 _2873 = fa_light_texel(param_6);\n    int param_7 = _2859 + 4;\n    vec4 _2878 = fa_light_texel(param_7);\n    int param_8 = _2859 + 5;\n    vec4 _2883 = fa_light_texel(param_8);\n    float _2895 = _2883.x * max(dot(_2873, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2900 = clamp(dot(n, l), 0.0, 1.0);\n    float _2923 = clamp(dot(n, _2873.xyz), -1.0, 1.0);\n    float _2942 = min(sqrt(1.0 - (_2923 * _2923)) / max(abs(dot(n, world - lpos)) / max(dot(_2873, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2945 = _2815.y;\n    float _2947;\n    if (_2945 > 0.0)\n    {\n        _2947 = _2945;\n    }\n    else\n    {\n        _2947 = 1.5 * _2895;\n    }\n    vec4 _2967 = vec4(world + (n * (_2947 * sqrt(1.0 - (_2900 * _2900)))), 1.0);\n    float _2971 = dot(_2873, _2967);\n    float _2974 = _2883.y;\n    if (_2971 < _2974)\n    {\n        return 1.0;\n    }\n    vec2 _2989 = vec2(dot(fa_light_texel(param_4), _2967), dot(fa_light_texel(param_5), _2967)) / vec2(_2971);\n    float _2991 = _2989.x;\n    bool _2994 = _2991 < _2878.x;\n    bool _3003;\n    if (!_2994)\n    {\n        _3003 = _2991 > _2878.z;\n    }\n    else\n    {\n        _3003 = _2994;\n    }\n    bool _3012;\n    if (!_3003)\n    {\n        _3012 = _2989.y < _2878.y;\n    }\n    else\n    {\n        _3012 = _3003;\n    }\n    bool _3021;\n    if (!_3012)\n    {\n        _3021 = _2989.y > _2878.w;\n    }\n    else\n    {\n        _3021 = _3012;\n    }\n    if (_3021)\n    {\n        return 1.0;\n    }\n    float _3027 = _2815.x;\n    float _3029;\n    if (_3027 > 0.0)\n    {\n        _3029 = _3027;\n    }\n    else\n    {\n        _3029 = 1.5 * _2895;\n    }\n    vec2 param_9 = _2989;\n    vec4 param_10 = _2878;\n    float param_11 = _2971 - (_3029 * (1.0 + (0.5 * _2942)));\n    float param_12 = _2895;\n    float param_13 = 1.0;\n    float param_14 = _2883.z * 0.25;\n    float param_15 = (_2895 * min(_2942, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2974, _2883.z);\n    int param_17 = int(_2810.z + 0.5);\n    float param_18 = _2810.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3589 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3595;\n    if (_3589)\n    {\n        _3595 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3595 = _3589;\n    }\n    bool _3601;\n    if (_3595)\n    {\n        _3601 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3601 = _3595;\n    }\n    if (_3601)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3613 = fa_light_texel(param);\n        float _3614 = _3613.z;\n        if (_3614 > 0.5)\n        {\n            traced = true;\n            float _3627 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3633 = ((0.00200000009499490261077880859375 * _3627) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3639 = vec4(world, 1.0);\n            float _3644 = dot(fa_mesh_fs_params[28], _3639);\n            if (_3644 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3661 = vec2(dot(fa_mesh_fs_params[26], _3639), dot(fa_mesh_fs_params[27], _3639)) / vec2(_3644);\n                float _3666 = (_3661.x * 0.5) + 0.5;\n                float _3670;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3670 = (_3661.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3670 = 0.5 - (_3661.y * 0.5);\n                }\n                bool _3686 = _3666 >= 0.0;\n                bool _3692;\n                if (_3686)\n                {\n                    _3692 = _3666 < 1.0;\n                }\n                else\n                {\n                    _3692 = _3686;\n                }\n                bool _3698;\n                if (_3692)\n                {\n                    _3698 = _3670 >= 0.0;\n                }\n                else\n                {\n                    _3698 = _3692;\n                }\n                bool _3704;\n                if (_3698)\n                {\n                    _3704 = _3670 < 1.0;\n                }\n                else\n                {\n                    _3704 = _3698;\n                }\n                if (_3704)\n                {\n                    ivec2 _3711 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3722 = clamp(ivec2(vec2(_3666, _3670) * fa_mesh_fs_params[24].zw), ivec2(0), _3711 - ivec2(1));\n                    float _3726;\n                    if (_3614 < 1.5)\n                    {\n                        _3726 = 1.0;\n                    }\n                    else\n                    {\n                        _3726 = (_3614 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3741 = texelFetch(fa_screen_tex_fa_shadow_smp, _3722, 0);\n                    bool _3744 = _3741.w > 0.5;\n                    bool _3754;\n                    if (_3744)\n                    {\n                        _3754 = abs(_3627 - _3741.x) <= _3633;\n                    }\n                    else\n                    {\n                        _3754 = _3744;\n                    }\n                    if (_3754)\n                    {\n                        best = mod(floor(_3741.z / _3726), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3722 + ivec2(-1);\n                        ivec2 param_2 = _3711;\n                        float param_3 = _3627;\n                        float param_4 = _3633;\n                        float param_5 = _3726;\n                        float param_6 = best;\n                        float _3780 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3780;\n                        ivec2 param_7 = _3722 + ivec2(0, -1);\n                        ivec2 param_8 = _3711;\n                        float param_9 = _3627;\n                        float param_10 = _3633;\n                        float param_11 = _3726;\n                        float param_12 = _3780;\n                        float _3795 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3795;\n                        ivec2 param_13 = _3722 + ivec2(1, -1);\n                        ivec2 param_14 = _3711;\n                        float param_15 = _3627;\n                        float param_16 = _3633;\n                        float param_17 = _3726;\n                        float param_18 = _3795;\n                        float _3810 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3810;\n                        ivec2 param_19 = _3722 + ivec2(-1, 0);\n                        ivec2 param_20 = _3711;\n                        float param_21 = _3627;\n                        float param_22 = _3633;\n                        float param_23 = _3726;\n                        float param_24 = _3810;\n                        float _3825 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3825;\n                        ivec2 param_25 = _3722 + ivec2(1, 0);\n                        ivec2 param_26 = _3711;\n                        float param_27 = _3627;\n                        float param_28 = _3633;\n                        float param_29 = _3726;\n                        float param_30 = _3825;\n                        float _3840 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3840;\n                        ivec2 param_31 = _3722 + ivec2(-1, 1);\n                        ivec2 param_32 = _3711;\n                        float param_33 = _3627;\n                        float param_34 = _3633;\n                        float param_35 = _3726;\n                        float param_36 = _3840;\n                        float _3855 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3855;\n                        ivec2 param_37 = _3722 + ivec2(0, 1);\n                        ivec2 param_38 = _3711;\n                        float param_39 = _3627;\n                        float param_40 = _3633;\n                        float param_41 = _3726;\n                        float param_42 = _3855;\n                        float _3870 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3870;\n                        ivec2 param_43 = _3722 + ivec2(1);\n                        ivec2 param_44 = _3711;\n                        float param_45 = _3627;\n                        float param_46 = _3633;\n                        float param_47 = _3726;\n                        float param_48 = _3870;\n                        float _3885 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3885;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3888 = !traced;\n    bool _3895;\n    if (!_3888)\n    {\n        _3895 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3895 = _3888;\n    }\n    if (_3895)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5768 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5775;\n    if (!_5768)\n    {\n        _5775 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5775 = _5768;\n    }\n    if (_5775)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5788 = fa_light_texel(param);\n    float _5789 = _5788.y;\n    float len = _5789;\n    if (_5789 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5801 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5810 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5801);\n    if (_5810 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5816 = len;\n    float _5819 = min(_5816, 0.89999997615814208984375 * dist);\n    len = _5819;\n    float _5824 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5801);\n    float _5829 = _5824 + (0.5 * _5819);\n    vec3 _5835 = world + (gn * _5824);\n    float _5837 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5898;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5852 = (float(k) + _5837) * 0.083333335816860198974609375;\n        vec3 _5860 = _5835 + (l * (_5852 * len));\n        vec4 _5866 = vec4(_5860, 1.0);\n        float _5871 = dot(fa_mesh_fs_params[28], _5866);\n        if (_5871 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5889 = vec2(dot(fa_mesh_fs_params[26], _5866), dot(fa_mesh_fs_params[27], _5866)) / vec2(_5871);\n        float _5893 = _5889.x * 0.5;\n        float _5894 = _5893 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5898 = (_5889.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5898 = 0.5 - (_5889.y * 0.5);\n        }\n        bool _5914 = _5894 < 0.0;\n        bool _5921;\n        if (!_5914)\n        {\n            _5921 = _5894 >= 1.0;\n        }\n        else\n        {\n            _5921 = _5914;\n        }\n        bool _5928;\n        if (!_5921)\n        {\n            _5928 = _5898 < 0.0;\n        }\n        else\n        {\n            _5928 = _5921;\n        }\n        bool _5935;\n        if (!_5928)\n        {\n            _5935 = _5898 >= 1.0;\n        }\n        else\n        {\n            _5935 = _5928;\n        }\n        if (_5935)\n        {\n            break;\n        }\n        vec4 _5959 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5894, _5898) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5959.w < 0.5)\n        {\n            continue;\n        }\n        float _5977 = (dot(fa_mesh_fs_params[29].xyz, _5860) + fa_mesh_fs_params[29].w) - _5959.x;\n        if ((_5977 > _5824) && (_5977 < _5829))\n        {\n            occ = max(occ, (1.0 - (_5852 * _5852)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5894, 0.5 - _5893), min(_5898, 1.0 - _5898))));\n        }\n    }\n    return 1.0 - (occ * _5810);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6639 = fa_baked_keep(param);\n    if (_6639 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6665 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10049 = _6665.color;\n    float _10050 = _6665.attenuation;\n    float _10051 = _6665.shadow;\n    bool _6668 = _6665.type == 0;\n    if (_6668 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6665.direction;\n        float _6679 = fa_shadow_factor(param_5, param_6);\n        _10051 = _6679;\n        _10049 *= _6679;\n    }\n    else\n    {\n        bool _6690 = _6665.type != 0;\n        bool _6696;\n        if (_6690)\n        {\n            _6696 = _10050 > 0.0;\n        }\n        else\n        {\n            _6696 = _6690;\n        }\n        if (_6696)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6665.direction;\n            float _6715 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10051 = _6715;\n            _10049 *= _6715;\n        }\n    }\n    bool _6725 = fa_mesh_fs_params[24].x > 0.5;\n    bool _6731;\n    if (_6725)\n    {\n        _6731 = _10050 > 0.0;\n    }\n    else\n    {\n        _6731 = _6725;\n    }\n    if (_6731)\n    {\n        float _6738;\n        if (_6668)\n        {\n            _6738 = 1000000000.0;\n        }\n        else\n        {\n            _6738 = _6665._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6665.direction;\n        float param_18 = _6738;\n        float _6756 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10051 *= _6756;\n        _10049 *= _6756;\n    }\n    float _6769 = _10050;\n    float _6770 = _6769 * _6639;\n    _10050 = _6770;\n    vec3 _6774 = _10049;\n    vec3 _6775 = _6774 * _6639;\n    _10049 = _6775;\n    return LightSample(_6665.direction, _6775, _6770, _10051, _6665._distance, _6665.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _6809 = v - (n * dot(v, n));\n    vec3 t = _6809;\n    float _6813 = dot(_6809, _6809);\n    float l2 = _6813;\n    if (_6813 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _6823;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _6823 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _6823 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _6823;\n        l2 = dot(_6823, _6823);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7210;\n    if ((j == 0) || (j == 7))\n    {\n        _7210 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7220;\n        if ((j == 3) || (j == 4))\n        {\n            _7220 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7220 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7210 = _7220;\n    }\n    float _7241;\n    if ((j == 1) || (j == 2))\n    {\n        _7241 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7250;\n        if ((j == 5) || (j == 6))\n        {\n            _7250 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7250 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7241 = _7250;\n    }\n    return (pc + (ex * _7210)) + (ey * _7241);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _6858 = dot(a, a);\n    float _6862 = dot(b, b);\n    if ((_6858 < 1.0000000195414813782625560981111e-24) || (_6862 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6876 = a * inversesqrt(_6858);\n    vec3 _6881 = b * inversesqrt(_6862);\n    float _6885 = dot(_6876, _6881);\n    float _6888 = abs(_6885);\n    float g = (((((((((((0.0416471660137176513671875 * _6888) - 0.1924748718738555908203125) * _6888) + 0.4179156124591827392578125) * _6888) - 0.616057217121124267578125) * _6888) + 0.777722418308258056640625) * _6888) - 0.999542415142059326171875) * _6888) + 1.570791721343994140625;\n    if (_6885 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_6885 * _6885), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_6876, _6881) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _6945 = a.z > 0.0;\n    bool _6949 = b.z > 0.0;\n    if (_6945 && _6949)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_6945 != _6949)\n        {\n            vec3 _6984 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _6984.z = 0.0;\n            if (_6945)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _6984;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _6984;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _6984;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _6984;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7033 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7059 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7085 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7111 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7033;\n    vec3 param_1 = _7059;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7059;\n    vec3 param_7 = _7085;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7085;\n    vec3 param_13 = _7111;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7111;\n    vec3 param_19 = _7033;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7279 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7297;\n    for (int k = 0; k < (2 * _7279); k++)\n    {\n        bool _7294 = k >= _7279;\n        if (_7294)\n        {\n            _7297 = k - _7279;\n        }\n        else\n        {\n            _7297 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7279 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7343 = 2 * _7297;\n            int param_4 = _7343 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7343 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7343 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7380 = bvec4(_7294);\n        vec4 param_16 = vec4(_7380.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7380.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7380.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7380.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7391 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7294)\n        {\n            vec2 _10305 = sum;\n            _10305.y = _10305.y + _7391;\n            sum = _10305;\n        }\n        else\n        {\n            vec2 _10308 = sum;\n            _10308.x = _10308.x + _7391;\n            sum = _10308;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7415 = fa_light_base(param);\n    int param_1 = _7415;\n    int param_2 = _7415 + 1;\n    int param_3 = _7415 + 2;\n    int param_4 = _7415 + 4;\n    vec4 _7437 = fa_light_texel(param_4);\n    int param_5 = _7415 + 5;\n    vec4 _7442 = fa_light_texel(param_5);\n    int param_6 = _7415 + 6;\n    vec4 _7447 = fa_light_texel(param_6);\n    float _7448 = _7447.w;\n    vec3 _7453 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7455 = _7448 < 1.5;\n    bool _7462;\n    if (_7455)\n    {\n        _7462 = dot(normalize(fa_light_texel(param_3).xyz), _7453) >= 0.0;\n    }\n    else\n    {\n        _7462 = _7455;\n    }\n    if (_7462)\n    {\n        return vec3(0.0);\n    }\n    bool _7471 = (_7448 > 0.5) && _7455;\n    float _7475 = _7471 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7478 = _7437.xyz;\n    float _7480 = _7437.w;\n    vec3 _7486 = _7442.xyz;\n    float _7488 = _7442.w;\n    vec3 up = _7486 * (_7488 * _7475);\n    float _7494;\n    if (_7471)\n    {\n        _7494 = (3.1415927410125732421875 * _7480) * _7480;\n    }\n    else\n    {\n        _7494 = (4.0 * _7480) * _7488;\n    }\n    if (_7448 > 1.5)\n    {\n        vec3 _7520 = cross(_7478, -_7453);\n        vec3 perp = _7520;\n        float _7524 = dot(_7520, _7520);\n        vec3 _7527;\n        if (_7524 > 1.0000000133514319600180897396058e-10)\n        {\n            _7527 = perp * inversesqrt(_7524);\n        }\n        else\n        {\n            _7527 = _7486;\n        }\n        perp = _7527;\n        up = _7527 * _7488;\n    }\n    float _7548 = max(_7494, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7558 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7558;\n    vec3 param_10 = n;\n    vec3 param_11 = _7453;\n    vec3 param_12 = _7558;\n    vec3 param_13 = n;\n    vec3 param_14 = _7478 * (_7480 * _7475);\n    vec3 param_15 = _7558;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7589 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7589;\n    vec2 param_21 = _7589 + vec2(64.0, 0.0);\n    vec4 _7599 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7448;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7611 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7611.x) + (((f0 * _7599.x) + ((vec3(f90) - f0) * _7599.y)) * _7611.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7453, _7453)) + _7548) / _7548) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5505 = 1.0 / alpha;\n    return ((2.0 + _5505) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5505)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5540 = max(dot(L.nc, l), 0.0);\n    float _5546 = max(dot(L.nc, h), 0.0);\n    float _5555 = ((_5546 * _5546) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5555) * _5555)) * (0.5 / max(mix((2.0 * _5540) * L.coat_ndv, _5540 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5540)) * _5540;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7648;\n    if (L.sheen_on)\n    {\n        _7648 = L.sheen_scale;\n    }\n    else\n    {\n        _7648 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7648);\n    vec3 _7661 = normalize(l + v);\n    int param = li;\n    vec3 _7672 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7681 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7661), 0.0);\n        float param_3 = _7681;\n        float param_4 = ndv;\n        result += ((L.sheen * _7672) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7681)) * _7681) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7661;\n        float param_8 = max(dot(v, _7661), 0.0);\n        result += (_7672 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5408 = tdh / at;\n    float _5412 = bdh / ab;\n    float _5424 = ((_5408 * _5408) + (_5412 * _5412)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5424) * _5424);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5604 = step(9.9999997473787516355514526367188e-05, ndl);\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5683 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5683) * _5683);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + (((f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0))) * ((d_ggx * vis) * 3.1415927410125732421875)) * _5604);\n    if (L.sheen_on)\n    {\n        float param_13 = L.sheen_alpha;\n        float param_14 = ndh;\n        float param_15 = ndl;\n        float param_16 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_13, param_14) * fa_v_ashikhmin(param_15, param_16)) * 3.1415927410125732421875) * _5604));\n    }\n    vec3 result = base * (L.keep * ndl);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_17 = L;\n        vec3 param_18 = l;\n        vec3 param_19 = h;\n        float param_20 = vdh;\n        result += vec3(fa_layers_coat(param_17, param_18, param_19, param_20));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4811 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4814 = _4811.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4814 * _4814, exp2((-9.27999973297119140625) * ndv)) * _4814) + _4811.y)) + _4811.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4254 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4261 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4268 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4274 = dot(bx.xyz, d);\n    float _4278 = dot(by.xyz, d);\n    float _4282 = dot(bz.xyz, d);\n    float _4288;\n    if (_4274 > 9.9999999747524270787835121154785e-07)\n    {\n        _4288 = (1.0 - _4254) / _4274;\n    }\n    else\n    {\n        float _4302;\n        if (_4274 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4302 = ((-1.0) - _4254) / _4274;\n        }\n        else\n        {\n            _4302 = 1000000015047466219876688855040.0;\n        }\n        _4288 = _4302;\n    }\n    float tx = _4288;\n    float _4319;\n    if (_4278 > 9.9999999747524270787835121154785e-07)\n    {\n        _4319 = (1.0 - _4261) / _4278;\n    }\n    else\n    {\n        float _4332;\n        if (_4278 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4332 = ((-1.0) - _4261) / _4278;\n        }\n        else\n        {\n            _4332 = 1000000015047466219876688855040.0;\n        }\n        _4319 = _4332;\n    }\n    float ty = _4319;\n    float _4348;\n    if (_4282 > 9.9999999747524270787835121154785e-07)\n    {\n        _4348 = (1.0 - _4268) / _4282;\n    }\n    else\n    {\n        float _4361;\n        if (_4282 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4361 = ((-1.0) - _4268) / _4282;\n        }\n        else\n        {\n            _4361 = 1000000015047466219876688855040.0;\n        }\n        _4348 = _4361;\n    }\n    float _4373 = tx;\n    float _4376 = (_4373 > 0.0) ? _4373 : 1000000015047466219876688855040.0;\n    tx = _4376;\n    float _4377 = ty;\n    float _4380 = (_4377 > 0.0) ? _4377 : 1000000015047466219876688855040.0;\n    ty = _4380;\n    float _4390 = min(_4376, min(_4380, (_4348 > 0.0) ? _4348 : 1000000015047466219876688855040.0));\n    if (_4390 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4406 = (fa_world_pos + (d * _4390)) - posw.xyz;\n    vec3 _4411;\n    if (dot(_4406, _4406) > 1.0000000133514319600180897396058e-10)\n    {\n        _4411 = normalize(_4406);\n    }\n    else\n    {\n        _4411 = d;\n    }\n    return _4411;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4086;\n    if (lv == 0)\n    {\n        _4086 = 0.0;\n    }\n    else\n    {\n        _4086 = res + 2.0;\n    }\n    float _4096;\n    if (lv == 0)\n    {\n        _4096 = 0.0;\n    }\n    else\n    {\n        _4096 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4086, _4096)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4142;\n    if (res > 64.5)\n    {\n        _4142 = 5.0;\n    }\n    else\n    {\n        _4142 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4157 = clamp(rough, 0.0, 1.0) * (_4142 - 1.0);\n    int _4164 = int(min(floor(_4157), _4142 - 2.0));\n    float _4169 = _4157 - float(_4164);\n    vec3 param = d;\n    vec2 _4173 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4164;\n    vec2 param_4 = _4173;\n    vec3 _4183 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4169 < 0.00200000009499490261077880859375)\n    {\n        return _4183;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4164 + 1;\n    vec2 param_8 = _4173;\n    return mix(_4183, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4169));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4429 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4433 = _4429 > 0.0005000000237487256526947021484375;\n    bool _4440;\n    if (_4433)\n    {\n        _4440 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4440 = _4433;\n    }\n    if (_4440)\n    {\n        float _4446 = rough * rough;\n        float _4477 = 0.60000002384185791015625 * _4446;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4446)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4477, 0.0500000007450580596923828125 + _4477, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4446 * 0.60000002384185791015625)) * _4429;\n    }\n    vec4 _4541;\n    vec4 _4562;\n    vec4 _4576;\n    vec4 _4590;\n    vec4 _4604;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4429;\n        bool _4531;\n        if (_4433)\n        {\n            _4531 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4531 = _4433;\n        }\n        bool run = _4531;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4541 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4541 = fa_mesh_fs_params[47];\n            }\n            origin = _4541.xy;\n            res = _4541.z;\n            wgt = _4541.w;\n            run = _4541.w > 0.0;\n            if (t == 1)\n            {\n                _4562 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4562 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4576 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4576 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4590 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4590 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4604 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4604 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4562;\n                vec4 param_2 = _4576;\n                vec4 param_3 = _4590;\n                vec4 param_4 = _4604;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _5256;\n        if (L.aniso >= 0.0)\n        {\n            _5256 = L.b;\n        }\n        else\n        {\n            _5256 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_5256, v), _5256), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5287 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5287.x) + (vec3(L.f90) * _5287.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5357 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5357.x) + _5357.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6081 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6085 = fa_xm_origin(param_1);\n    vec2 _6091 = (uv * _6081) - vec2(0.5);\n    vec2 _6094 = fract(_6091);\n    vec2 _6097 = floor(_6091);\n    vec2 param_2 = _6081;\n    vec2 param_3 = _6085;\n    vec2 param_4 = _6097;\n    vec2 param_5 = _6081;\n    vec2 param_6 = _6085;\n    vec2 param_7 = _6097 + vec2(1.0, 0.0);\n    vec2 param_8 = _6081;\n    vec2 param_9 = _6085;\n    vec2 param_10 = _6097 + vec2(0.0, 1.0);\n    vec2 param_11 = _6081;\n    vec2 param_12 = _6085;\n    vec2 param_13 = _6097 + vec2(1.0);\n    vec3 _6139 = vec3(_6094.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6139), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6139), vec3(_6094.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6158 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6162 = clamp(lod, 0.0, _6158);\n    int _6166 = int(floor(_6162));\n    int param = _6166;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6176 = float(_6166);\n    float _6177 = _6162 - _6176;\n    bool _6179 = _6177 > 0.001000000047497451305389404296875;\n    bool _6186;\n    if (_6179)\n    {\n        _6186 = _6176 < _6158;\n    }\n    else\n    {\n        _6186 = _6179;\n    }\n    if (_6186)\n    {\n        int param_2 = _6166 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6177));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6212 = fa_env_brdf(param, param_1);\n    vec3 _6236 = ((vec3(1.0) - clamp((f0 * _6212.x) + (vec3(f90) * _6212.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6236;\n    float _6242 = max(s.thickness, 0.0);\n    bool _6247 = _6242 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6247)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6242);\n    }\n    bool _6272 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6278;\n    if (_6272)\n    {\n        _6278 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6278 = _6272;\n    }\n    bool _6285;\n    if (!_6278)\n    {\n        _6285 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6285 = _6278;\n    }\n    if (_6285)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6300 = vec4(fa_world_pos, 1.0);\n    float _6305 = dot(fa_mesh_fs_params[28], _6300);\n    vec2 uv0 = vec2(0.5);\n    if (_6305 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6323 = vec2(dot(fa_mesh_fs_params[26], _6300), dot(fa_mesh_fs_params[27], _6300)) / vec2(_6305);\n        float _6331;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6331 = (_6323.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6331 = 0.5 - (_6323.y * 0.5);\n        }\n        uv0 = vec2((_6323.x * 0.5) + 0.5, _6331);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6352 = fa_xm_size(param_2);\n        vec2 _6360 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6352);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6360), 0).w > 0.5)\n        {\n            int _6380 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6403 = abs(dx) > _6380;\n                    bool _6411;\n                    if (!_6403)\n                    {\n                        _6411 = abs(dy) > _6380;\n                    }\n                    else\n                    {\n                        _6411 = _6403;\n                    }\n                    if (_6411)\n                    {\n                        continue;\n                    }\n                    vec4 _6432 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6360 + vec2(float(dx), float(dy)), vec2(0.0), _6352 - vec2(1.0))), 0);\n                    if (_6432.w > 0.5)\n                    {\n                        acc += _6432.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6236 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6247)\n    {\n        vec4 _6480 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6242), 1.0);\n        float _6485 = dot(fa_mesh_fs_params[28], _6480);\n        uv = vec2(0.5);\n        if (_6485 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6502 = vec2(dot(fa_mesh_fs_params[26], _6480), dot(fa_mesh_fs_params[27], _6480)) / vec2(_6485);\n            float _6510;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6510 = (_6502.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6510 = 0.5 - (_6502.y * 0.5);\n            }\n            uv = vec2((_6502.x * 0.5) + 0.5, _6510);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3283 = int(fa_shadows[25].x + 0.5);\n    float _3293 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3298 = _3283 > 0;\n    bool _3307;\n    if (_3298)\n    {\n        int param = _3283 - 1;\n        _3307 = _3293 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3307 = _3298;\n    }\n    if (_3307)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3313 = _3283 > 1;\n        bool _3320;\n        if (_3313)\n        {\n            _3320 = _3293 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3320 = _3313;\n        }\n        if (_3320)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3326 = _3283 > 2;\n        bool _3333;\n        if (_3326)\n        {\n            _3333 = _3293 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3333 = _3326;\n        }\n        if (_3333)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3339 = _3283 > 3;\n        bool _3346;\n        if (_3339)\n        {\n            _3346 = _3293 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3346 = _3339;\n        }\n        if (_3346)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7819 = ivec2(frag) & ivec2(3);\n    int _7822 = _7819.x;\n    int _7825 = _7819.y;\n    int _7826 = _7825 & 1;\n    int _7839 = _7825 >> 1;\n    return (float((4 * ((2 * ((_7822 & 1) ^ _7826)) + _7826)) + ((2 * ((_7822 >> 1) ^ _7839)) + _7839)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7862 = fa_mesh_fs_params[54].z > 0.5;\n    if (_7862)\n    {\n        vec3 param = c;\n        vec3 _7867 = fa_linear_to_srgb(param);\n        c = _7867;\n    }\n    float _7872 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _7877;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _7877 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7877 = 0.5;\n    }\n    c = floor((c * _7872) + vec3(_7877)) / vec3(_7872);\n    if (_7862)\n    {\n        vec3 param_2 = c;\n        vec3 _7903 = fa_srgb_to_linear(param_2);\n        c = _7903;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _9708 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9708 = -_9708;\n    }\n    vec2 param = fa_uv;\n    vec2 _8985 = fa_retro_uv(param);\n    vec3 _8995 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9708, fa_world_tangent, _8985, fa_vertex_color, _8995, gl_FrontFacing);\n    Surface _9003 = fa_standard_surface(param_2);\n    vec3 _9739 = _9003.albedo;\n    float _9740 = _9003.alpha;\n    vec3 _9741 = _9003.normal;\n    float _9742 = _9003.metallic;\n    float _9743 = _9003.roughness;\n    float _9744 = _9003.occlusion;\n    vec3 _9745 = _9003.emission;\n    float _9746 = _9003.clearcoat;\n    float _9747 = _9003.clearcoat_roughness;\n    vec3 _9748 = _9003.sheen_color;\n    float _9749 = _9003.sheen_roughness;\n    float _9750 = _9003.anisotropy;\n    float _9751 = _9003.anisotropy_rotation;\n    float _9752 = _9003.specular;\n    float _9753 = _9003.ior;\n    vec3 _9754 = _9003.specular_color;\n    float _9755 = _9003.transmission;\n    float _9756 = _9003.thickness;\n    vec3 _9757 = _9003.attenuation_color;\n    float _9758 = _9003.attenuation_distance;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _9708, fa_world_tangent, _8985, fa_vertex_color, _8995, gl_FrontFacing);\n    Surface param_4 = _9003;\n    surface(param_3, param_4);\n    _9739 = param_4.albedo;\n    _9740 = param_4.alpha;\n    _9741 = param_4.normal;\n    _9742 = param_4.metallic;\n    _9743 = param_4.roughness;\n    _9744 = param_4.occlusion;\n    _9745 = param_4.emission;\n    _9746 = param_4.clearcoat;\n    _9747 = param_4.clearcoat_roughness;\n    _9748 = param_4.sheen_color;\n    _9749 = param_4.sheen_roughness;\n    _9750 = param_4.anisotropy;\n    _9751 = param_4.anisotropy_rotation;\n    _9752 = param_4.specular;\n    _9753 = param_4.ior;\n    _9754 = param_4.specular_color;\n    _9755 = param_4.transmission;\n    _9756 = param_4.thickness;\n    _9757 = param_4.attenuation_color;\n    _9758 = param_4.attenuation_distance;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _9708;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9739 = param_7;\n    _9741 = param_8;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9739;\n    }\n    else\n    {\n        vec3 _9043 = normalize(_9741);\n        float _9050 = clamp(_9742, 0.0, 1.0);\n        float _9054 = clamp(_9743, 0.0500000007450580596923828125, 1.0);\n        float _9058 = _9054 * _9054;\n        float _9062 = _9058 * _9058;\n        float _9067 = max(dot(_9043, _8995), 9.9999997473787516355514526367188e-05);\n        float _9073 = 1.0 - _9050;\n        float _9074 = clamp(_9755, 0.0, 1.0) * _9073;\n        vec3 _9083 = (_9739 * _9073) * (1.0 - _9074);\n        vec3 _9090 = mix(vec3(0.039999999105930328369140625), _9739, vec3(_9050));\n        vec3 f0 = _9090;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _9708, fa_world_tangent, _8985, fa_vertex_color, _8995, gl_FrontFacing);\n        Surface param_10 = Surface(_9739, _9740, _9741, _9742, _9743, _9744, _9745, _9746, _9747, _9748, _9749, _9750, _9751, _9752, _9753, _9754, _9755, _9756, _9757, _9758);\n        vec3 param_11 = _9043;\n        vec3 param_12 = _8995;\n        float param_13 = _9050;\n        float param_14 = _9054;\n        vec3 param_15 = _9090;\n        FaLayers _9106 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9043;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9083) * _9744;\n        if (_9106.on)\n        {\n            lit *= _9106.base_scale;\n        }\n        int _9128 = fa_cl_ndir + fa_cl_local;\n        float _9193;\n        for (int ln = 0; ln < _9128; ln++)\n        {\n            int param_17 = ln;\n            int _9141 = fa_cl_light(param_17);\n            int param_18 = _9141;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9141;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _9708;\n            LightSample _9157 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9165 = max(dot(_9043, _9157.direction), 0.0);\n            float _9171 = _9157.attenuation * _9157.shadow;\n            vec3 _9176 = normalize(_9157.direction + _8995);\n            float _9181 = max(dot(_9043, _9176), 0.0);\n            float _9186 = max(dot(_8995, _9176), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9106.on)\n                {\n                    _9193 = _9106.f90;\n                }\n                else\n                {\n                    _9193 = 1.0;\n                }\n                int param_22 = _9141;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9043;\n                vec3 param_25 = _8995;\n                vec3 param_26 = _9083;\n                vec3 param_27 = f0;\n                float param_28 = _9193;\n                float param_29 = _9054;\n                float param_30 = _9067;\n                float param_31 = _9171;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9106.on)\n                {\n                    FaLayers param_32 = _9106;\n                    vec3 param_33 = area;\n                    int param_34 = _9141;\n                    vec3 param_35 = _9043;\n                    vec3 param_36 = _8995;\n                    vec3 param_37 = _9157.direction;\n                    float param_38 = _9067;\n                    float param_39 = _9171;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9106.on)\n                {\n                    FaLayers param_40 = _9106;\n                    vec3 param_41 = _9083;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9043;\n                    vec3 param_44 = _8995;\n                    vec3 param_45 = _9157.direction;\n                    vec3 param_46 = _9176;\n                    float param_47 = _9165;\n                    float param_48 = _9067;\n                    float param_49 = _9181;\n                    float param_50 = _9186;\n                    float param_51 = _9058;\n                    float param_52 = _9062;\n                    int param_53 = _9141;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9171));\n                }\n                else\n                {\n                    float _9295 = ((_9181 * _9181) * (_9062 - 1.0)) + 1.0;\n                    int param_54 = _9141;\n                    lit += (((_9083 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9186, 5.0))) * (((_9062 / ((3.1415927410125732421875 * _9295) * _9295)) * (0.5 / max(mix((2.0 * _9165) * _9067, _9165 + _9067, _9058), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9165))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9165 * _9171));\n                }\n            }\n        }\n        FaLayers param_55 = _9106;\n        vec3 param_56 = _9043;\n        vec3 param_57 = _8995;\n        vec3 param_58 = f0;\n        float param_59 = _9054;\n        float param_60 = _9744;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9074 > 0.0)\n        {\n            float _9374;\n            if (_9106.on)\n            {\n                _9374 = _9106.f90;\n            }\n            else\n            {\n                _9374 = 1.0;\n            }\n            float _9382;\n            if (_9106.on)\n            {\n                _9382 = _9106.base_scale;\n            }\n            else\n            {\n                _9382 = 1.0;\n            }\n            Surface param_61 = Surface(_9739, _9740, _9741, _9742, _9743, _9744, _9745, _9746, _9747, _9748, _9749, _9750, _9751, _9752, _9753, _9754, _9755, _9756, _9757, _9758);\n            vec3 param_62 = _9043;\n            vec3 param_63 = _8995;\n            float param_64 = _9054;\n            vec3 param_65 = f0;\n            float param_66 = _9374;\n            float param_67 = _9382;\n            float param_68 = _9074;\n            float param_69 = fa_tr_blend;\n            vec3 _9406 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9406;\n        }\n        result = lit;\n    }\n    vec3 _9413 = result;\n    vec3 _9414 = _9413 + _9745;\n    result = _9414;\n    vec3 param_70 = _9414;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9423 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9430;\n    if (!_9423)\n    {\n        _9430 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9430 = _9423;\n    }\n    if (_9430)\n    {\n        vec3 _9439 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9445 = dot(_9439, fa_mesh_fs_params[9].xyz);\n        bool _9449 = fa_mesh_fs_params[9].w > 0.5;\n        float _9450;\n        if (_9449)\n        {\n            _9450 = _9445;\n        }\n        else\n        {\n            _9450 = length(_9439);\n        }\n        float _9462 = _9450 - fa_mesh_fs_params[8].x;\n        if (_9462 > 0.0)\n        {\n            float _9471 = fa_mesh_fs_params[7].w * _9462;\n            float tau = _9471 * _9471;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9487;\n                if (_9449)\n                {\n                    _9487 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9445);\n                }\n                else\n                {\n                    _9487 = fa_mesh_fs_params[0].y;\n                }\n                float _9508 = mix(_9487, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9450, 0.0, 1.0));\n                float _9512 = fa_world_pos.y - _9508;\n                float _9517 = _9508 - fa_mesh_fs_params[8].z;\n                float _9522 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9525 = _9517 <= 0.0;\n                bool _9526 = !_9525;\n                bool _9532;\n                if (_9526)\n                {\n                    _9532 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9532 = _9525;\n                }\n                float _9533;\n                if (_9532)\n                {\n                    _9533 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9533 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9517, 80.0));\n                }\n                bool _9560;\n                if (_9526)\n                {\n                    _9560 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9560 = _9525;\n                }\n                float _9561;\n                if (_9560)\n                {\n                    _9561 = fa_mesh_fs_params[8].y * _9517;\n                }\n                else\n                {\n                    _9561 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9517, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9586 = _9522 <= 0.0;\n                bool _9593;\n                if (!_9586)\n                {\n                    _9593 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9593 = _9586;\n                }\n                float _9594;\n                if (_9593)\n                {\n                    _9594 = fa_mesh_fs_params[8].y * _9522;\n                }\n                else\n                {\n                    _9594 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9522, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9621;\n                if (abs(_9512) < 0.001000000047497451305389404296875)\n                {\n                    _9621 = _9533;\n                }\n                else\n                {\n                    _9621 = (_9594 - _9561) / _9512;\n                }\n                tau += (_9462 * max(_9621, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9450 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9674 = 1.0 - fa_tr_blend;\n        result /= vec3(_9674);\n        _9740 *= _9674;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _9691 = fa_retro_depth(param_72);\n        result = _9691;\n    }\n    fa_frag_color = vec4(result, _9740);\n}\n\n",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_328",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 4,
                "offset": 0,
                "glsl_name": "fa_inst_base"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 896,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_662",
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
            "inst_name": "_2324",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "glsl_binding_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 3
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[192];\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\n\nvoid fa_inst_begin()\n{\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _290 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_290 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_290 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_290 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _205 = cross(model[1].xyz, model[2].xyz);\n    float _208 = (dot(model[0].xyz, _205) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_205 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _208, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _208), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _144 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _158;\n    if (!_144)\n    {\n        _158 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _158 = _144;\n    }\n    if (_158)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _67 = fa_mesh_vs_params[11].x > 0.0;\n    bool _75;\n    if (_67)\n    {\n        _75 = p.w > 0.0;\n    }\n    else\n    {\n        _75 = _67;\n    }\n    if (_75)\n    {\n        vec2 _89 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _90 = p;\n        float _93 = p.w;\n        float _104 = p.w;\n        vec2 _105 = (floor(((_90.xy / vec2(_93)) * _89) + vec2(0.5)) / _89) * _104;\n        p.x = _105.x;\n        p.y = _105.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _117;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _117 = uv * p.w;\n    }\n    else\n    {\n        _117 = uv;\n    }\n    return _117;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _389 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _493 = _389.uv;\n    VertexData param_6 = _389;\n    vertex(param_6);\n    _493 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _422 = fa_retro_snap(param_7);\n    vec2 param_8 = _493;\n    vec4 param_9 = _422;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _422;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4922[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_fs_params[56];\nuniform vec4 fa_shadows[30];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7803;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _7803 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7803 = uv;\n    }\n    return _7803;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1600 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1607;\n    if (!_1600)\n    {\n        _1607 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1607 = _1600;\n    }\n    bool _1615;\n    if (!_1607)\n    {\n        _1615 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1615 = _1607;\n    }\n    bool _1622;\n    if (!_1615)\n    {\n        _1622 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1622 = _1615;\n    }\n    bool _1629;\n    if (!_1622)\n    {\n        _1629 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1629 = _1622;\n    }\n    if (_1629)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1639 = vec4(world_pos, 1.0);\n    float _1645 = dot(fa_mesh_fs_params[16], _1639);\n    if (!(_1645 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1667 = vec2(dot(fa_mesh_fs_params[14], _1639), dot(fa_mesh_fs_params[15], _1639)) / vec2(_1645);\n    int _1671 = int(fa_mesh_fs_params[18].x);\n    int _1675 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1675) + clamp(int(floor(((_1667.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1675 - 1)) * _1671)) + clamp(int(floor(((_1667.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1671 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1751 = fa_cluster_texel(param);\n    return ivec2(int(_1751.x), int(_1751.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6584 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6587 = fwidth(_6584);\n    bool _6590 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6597;\n    if (!_6590)\n    {\n        _6597 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6597 = _6590;\n    }\n    if (_6597)\n    {\n        fa_rt_slope = min(1.5 * _6587, 0.100000001490116119384765625 * _6584);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6613 = fa_cluster_lookup(param);\n    fa_cl_slot = _6613.x;\n    fa_cl_local = _6613.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7787 = fa_linear_to_srgb(param);\n        c = _7787;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7795 = fa_srgb_to_linear(param_1);\n            c = _7795;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _545;\n    if (i.front_facing)\n    {\n        _545 = i.world_normal;\n    }\n    else\n    {\n        _545 = -i.world_normal;\n    }\n    vec3 _569 = normalize(i.world_tangent.xyz - (_545 * dot(_545, i.world_tangent.xyz)));\n    vec3 _596 = normalize(((_569 * m.x) + ((cross(_545, _569) * i.world_tangent.w) * m.y)) + (_545 * m.z));\n    vec3 _599;\n    if (i.front_facing)\n    {\n        _599 = _596;\n    }\n    else\n    {\n        _599 = -_596;\n    }\n    return _599;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7935 = fa_tex_fix(param_2, param_3);\n    vec4 _10328 = base_t;\n    _10328.x = _7935.x;\n    _10328.y = _7935.y;\n    _10328.z = _7935.z;\n    base_t = _10328;\n    vec4 _7949 = (_10328 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10069 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7983 = fa_tex_fix(param_6, param_7);\n        vec3 _7986 = (_7983 * 2.0) - vec3(1.0);\n        vec2 _7991 = _7986.xy * fa_mesh_fs_params[6].x;\n        vec3 _10336 = _7986;\n        _10336.x = _7991.x;\n        _10336.y = _7991.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _10336;\n        _10069 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8021 = fa_tex_fix(param_12, param_13);\n    vec4 _10339 = mrt;\n    _10339.x = _8021.x;\n    _10339.y = _8021.y;\n    _10339.z = _8021.z;\n    mrt = _10339;\n    vec4 _8051 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8051.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8062 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8094 = fa_tex_fix(param_20, param_21);\n    float _10074 = fa_mesh_fs_params[20].x;\n    float _10075 = fa_mesh_fs_params[20].y;\n    float _10078 = fa_mesh_fs_params[20].z;\n    float _10077 = fa_mesh_fs_params[21].w;\n    float _10080 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10074 *= _8062.y;\n            _10075 *= _8062.z;\n            _10077 *= _8051.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10078 *= mrt.x;\n            _10080 *= mrt.w;\n        }\n    }\n    return Surface(_7949.xyz, _7949.w, _10069, clamp(fa_mesh_fs_params[5].x * _8021.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8021.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8062.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8094), _10074, _10075, fa_mesh_fs_params[21].xyz, _10077, _10078, fa_mesh_fs_params[20].w, _10080, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1831 = rect.zw - rect.xy;\n    vec2 _1835 = _1831 * atlas;\n    vec2 _1839 = ddx * _1835;\n    vec2 _1843 = ddy * _1835;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1831), clamp(0.5 * log2(max(max(dot(_1839, _1839), dot(_1843, _1843)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1876 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1883;\n    if (!_1876)\n    {\n        _1883 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1883 = _1876;\n    }\n    if (_1883)\n    {\n        return;\n    }\n    vec3 _1889 = dFdx(world_pos);\n    vec3 _1892 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1896 = fa_cluster_texel(param);\n    int _1900 = int(_1896.w);\n    if (_1900 < 1)\n    {\n        return;\n    }\n    int _1910 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1910;\n    vec4 _1914 = fa_light_texel(param_1);\n    vec2 _1917 = _1914.yz;\n    int _1921 = int(_1914.w);\n    int param_2 = _1910 + 1;\n    vec4 _1926 = fa_light_texel(param_2);\n    float _1927 = _1926.x;\n    int _1933 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1937 = int(_1896.z);\n    vec3 _2202;\n    for (int k = 0; k < _1900; k++)\n    {\n        int _1950 = _1937 + k;\n        int param_3 = _1921 + (_1950 >> 2);\n        int _1967 = (_1910 + 2) + (int(fa_light_texel(param_3)[_1950 & 3]) * 7);\n        int param_4 = _1967 + 6;\n        vec4 _1972 = fa_light_texel(param_4);\n        if (((int(_1972.w + 0.5) >> _1933) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1967;\n        vec4 _1987 = fa_light_texel(param_5);\n        int param_6 = _1967 + 1;\n        vec4 _1992 = fa_light_texel(param_6);\n        int param_7 = _1967 + 2;\n        vec4 _1997 = fa_light_texel(param_7);\n        vec3 _2000 = _1987.xyz;\n        float _2005 = dot(_2000, world_pos) + _1987.w;\n        vec3 _2007 = _1992.xyz;\n        float _2012 = dot(_2007, world_pos) + _1992.w;\n        vec3 _2014 = _1997.xyz;\n        float _2019 = dot(_2014, world_pos) + _1997.w;\n        bool _2024 = abs(_2005) > 0.5;\n        bool _2032;\n        if (!_2024)\n        {\n            _2032 = abs(_2012) > 0.5;\n        }\n        else\n        {\n            _2032 = _2024;\n        }\n        bool _2040;\n        if (!_2032)\n        {\n            _2040 = abs(_2019) > 0.5;\n        }\n        else\n        {\n            _2040 = _2032;\n        }\n        if (_2040)\n        {\n            continue;\n        }\n        float _2055 = clamp(dot(geo_normal, normalize(_2014)) * _1972.z, 0.0, 1.0);\n        if (_2055 <= 0.0)\n        {\n            continue;\n        }\n        float _2075 = (clamp((0.5 - abs(_2019)) * 10.0, 0.0, 1.0) * _2055) * _1972.x;\n        vec2 _2083 = vec2(_2005 + 0.5, 0.5 - _2012);\n        vec2 _2093 = vec2(dot(_2000, _1889), dot(_2007, _1889));\n        vec2 _2103 = vec2(dot(_2000, _1892), dot(_2007, _1892));\n        int param_8 = _1967 + 5;\n        vec4 _2108 = fa_light_texel(param_8);\n        int param_9 = _1967 + 3;\n        vec4 _2113 = fa_light_texel(param_9);\n        int param_10 = _1967 + 4;\n        vec4 _2118 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2108.xyz;\n        bool _2128 = _2113.z > _2113.x;\n        if (_2128)\n        {\n            vec4 param_11 = _2113;\n            vec2 param_12 = _2083;\n            vec2 param_13 = _1917;\n            vec2 param_14 = _2093;\n            vec2 param_15 = _2103;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1927 > 0.5) && (_1927 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2154 = fa_dc_to_linear(param_16);\n                vec4 _10157 = tx;\n                _10157.x = _2154.x;\n                _10157.y = _2154.y;\n                _10157.z = _2154.z;\n                tx = _10157;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2075 * tex_a) * _2108.w, 0.0, 1.0)));\n        if (_2118.z > _2118.x)\n        {\n            vec4 param_17 = _2118;\n            vec2 param_18 = _2083;\n            vec2 param_19 = _1917;\n            vec2 param_20 = _2093;\n            vec2 param_21 = _2103;\n            vec4 _2198 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1927 > 1.5)\n            {\n                vec3 param_22 = _2198.xyz;\n                vec3 _2208 = fa_dc_to_srgb(param_22);\n                _2202 = _2208;\n            }\n            else\n            {\n                _2202 = _2198.xyz;\n            }\n            vec3 _2217 = (_2202 * 2.0) - vec3(1.0);\n            vec2 _2222 = _2217.xy * _1972.y;\n            vec3 _2244 = (normalize(_2000) * _2222.x) + (normalize(_2007) * _2222.y);\n            vec3 _2247 = normalize(normal);\n            normal = normalize(mix(_2247, normalize((_2247 * max(_2217.z, 0.0500000007450580596923828125)) + (_2244 - (_2247 * dot(_2247, _2244)))), vec3(clamp(_2075 * (_2128 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4847 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4855 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4858 = int(_4847);\n    int _4861 = int(_4855);\n    float _4871 = _4855 - float(_4861);\n    int _4926 = (_4858 * 9) + _4861;\n    int _4946 = ((_4858 + 1) * 9) + _4861;\n    return mix(mix(_4922[_4926], _4922[_4926 + 1], _4871), mix(_4922[_4946], _4922[_4946 + 1], _4871), _4847 - float(_4858));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _9992 = false;\n    float _9993 = 1.0;\n    float _9994 = 1.0;\n    float _9995 = 1.0;\n    float _9996 = 0.0;\n    float _9997 = 0.0;\n    float _9998 = 0.0;\n    float _9999 = 0.0;\n    float _10001 = 1.0;\n    bool _10002 = false;\n    vec3 _10003 = vec3(0.0);\n    float _10004 = 1.0;\n    float _10005 = 1.0;\n    float _10006 = 1.0;\n    float _10007 = 0.0;\n    float _10008 = 0.0;\n    vec3 _10009 = vec3(1.0, 0.0, 0.0);\n    vec3 _10010 = vec3(0.0, 0.0, 1.0);\n    float _10011 = 1.0;\n    float _10012 = 1.0;\n    float _4996 = clamp(s.specular, 0.0, 1.0);\n    float _5000 = clamp(s.ior, 1.0, 3.0);\n    bool _5005 = (_4996 != 1.0) || (_5000 != 1.5);\n    bool _5014;\n    if (!_5005)\n    {\n        _5014 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5014 = _5005;\n    }\n    if (_5014)\n    {\n        float _5022 = (_5000 - 1.0) / (_5000 + 1.0);\n        f0 = mix(min(vec3(_5022 * _5022) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4996, s.albedo, vec3(metallic));\n        _9993 = mix(_4996, 1.0, metallic);\n        _9992 = true;\n    }\n    float _5049 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5049 > 0.0)\n    {\n        float _5057 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _9996 = _5049;\n        _9997 = _5057;\n        float _5064 = _5057 * _5057;\n        _9998 = _5064;\n        _9999 = _5064 * _5064;\n        float _5076 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10001 = _5076;\n        _9994 = 1.0 - (_5049 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5076, 0.0, 1.0), 5.0))));\n        _9992 = true;\n    }\n    vec3 _5095 = max(s.sheen_color, vec3(0.0));\n    float _5104 = max(_5095.x, max(_5095.y, _5095.z));\n    if (_5104 > 0.0)\n    {\n        float _5112 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10002 = true;\n        _10003 = _5095;\n        _10004 = _5112;\n        _10005 = _5112 * _5112;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5112;\n        float _5129 = fa_sheen_albedo(param, param_1);\n        _10007 = _5129;\n        _10006 = 1.0 - min(_5104 * _5129, 1.0);\n        _9992 = true;\n    }\n    _9995 = _9994 * _10006;\n    float _5148 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5148 != 0.0)\n    {\n        vec3 _5163 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5163;\n        if (dot(_5163, _5163) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5175 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5175.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5175.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5175.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5179 = t;\n        vec3 _5180 = normalize(_5179);\n        t = _5180;\n        vec3 _5205 = normalize((_5180 * cos(s.anisotropy_rotation)) + ((cross(n, _5180) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10009 = _5205;\n        _10010 = cross(n, _5205);\n        float _5215 = roughness * roughness;\n        float _5221 = mix(_5215, 1.0, _5148 * _5148);\n        bool _5223 = _5148 > 0.0;\n        _10011 = _5223 ? _5221 : _5215;\n        _10012 = _5223 ? _5215 : _5221;\n        _10008 = _5148;\n        _9992 = true;\n    }\n    return FaLayers(_9992, _9993, _9994, _9995, _9996, _9997, _9998, _9999, i.world_normal, _10001, _10002, _10003, _10004, _10005, _10006, _10007, _10008, _10009, _10010, _10011, _10012);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4014 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4014;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4660 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4665 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4660 > 0.0005000000237487256526947021484375)\n    {\n        if (_4665)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4660;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4660;\n        }\n    }\n    bool _4716 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4716)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4747 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4747)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4665 || _4716) || _4747)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4034 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4037 = _4034.x;\n    float _4039 = _4034.z;\n    vec2 e = vec2(_4037, _4039);\n    if (_4034.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4039)) * ((_4037 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4037)) * ((_4039 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8204 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8209 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8214 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8219 = fa_light_texel(param_3);\n    bool _8222 = _8219.z < 0.5;\n    bool _8230;\n    if (!_8222)\n    {\n        _8230 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8230 = _8222;\n    }\n    if (_8230)\n    {\n        return vec3(0.0);\n    }\n    float _8237 = max(_8204.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8240 = _8209.xyz;\n    vec3 _8244 = _8204.xyz;\n    vec3 _8248 = (fa_world_pos - _8244) / vec3(_8237);\n    vec3 _8257 = min(_8248 + vec3(0.5), (_8240 - vec3(0.5)) - _8248);\n    float _8266 = min(_8257.x, min(_8257.y, _8257.z));\n    if (!(_8266 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8281 = _8240 - vec3(1.0);\n    vec3 _8282 = clamp(_8248, vec3(0.0), _8281);\n    vec3 _8290 = min(floor(_8282), max(_8240 - vec3(2.0), vec3(0.0)));\n    vec3 _8294 = _8282 - _8290;\n    vec3 _8305 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8237));\n    int _8310 = int(_8214.y + 0.5);\n    float _8315 = 0.3257350027561187744140625 * n.y;\n    float _8319 = 0.3257350027561187744140625 * n.z;\n    float _8323 = 0.3257350027561187744140625 * n.x;\n    float _8330 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8337 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8346 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8353 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8366 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8373 = 8 + int(_8219.w);\n    float _8400;\n    float _8413;\n    float _8427;\n    for (int k = 0; k < _8373; k++)\n    {\n        float _8386 = float(k & 1);\n        float _8390 = float((k >> 1) & 1);\n        float _8394 = float((k >> 2) & 1);\n        if (_8386 > 0.5)\n        {\n            _8400 = _8294.x;\n        }\n        else\n        {\n            _8400 = 1.0 - _8294.x;\n        }\n        if (_8390 > 0.5)\n        {\n            _8413 = _8294.y;\n        }\n        else\n        {\n            _8413 = 1.0 - _8294.y;\n        }\n        if (_8394 > 0.5)\n        {\n            _8427 = _8294.z;\n        }\n        else\n        {\n            _8427 = 1.0 - _8294.z;\n        }\n        float _8437 = (_8400 * _8413) * _8427;\n        if (!(_8437 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8450 = min(_8290 + vec3(_8386, _8390, _8394), _8281);\n        int _8470 = int(((_8214.x + _8450.x) + (_8209.x * (_8450.y + (_8209.y * _8450.z)))) + 0.5);\n        vec2 _8485 = vec2(float(_8470 % _8310) * 10.0, 1024.0 + (float(_8470 / _8310) * 11.0));\n        vec2 param_4 = _8485 + vec2(9.5, 10.5);\n        vec4 _8493 = fa_gi_fetch(param_4);\n        bool _8496 = _8493.y < 0.5;\n        bool _8505;\n        if (!_8496)\n        {\n            _8505 = _8493.x > _8219.y;\n        }\n        else\n        {\n            _8505 = _8496;\n        }\n        if (_8505)\n        {\n            continue;\n        }\n        vec3 _8517 = _8305 - (_8244 + (_8450 * _8237));\n        float _8520 = length(_8517);\n        vec3 _8526 = _8517 / vec3(max(_8520, 9.9999997473787516355514526367188e-05));\n        float _8536 = max(9.9999997473787516355514526367188e-05, (dot(-_8526, n) + 1.0) * 0.5);\n        float w = _8437 * (_8536 * _8536);\n        vec3 param_5 = _8526;\n        vec2 param_6 = (_8485 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8555 = fa_gi_fetch(param_6);\n        float _8562 = _8520 / max(_8214.z, 9.9999997473787516355514526367188e-05);\n        float _8565 = _8555.x;\n        if (_8562 > _8565)\n        {\n            float _8578 = max(_8555.y - (_8565 * _8565), 0.0);\n            float _8583 = _8562 - _8565;\n            float _8592 = _8578 / max(_8578 + (_8583 * _8583), 9.9999999600419720025001879548654e-13);\n            w *= ((_8592 * _8592) * _8592);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8485 + vec2(0.5, 10.5);\n        vec2 param_8 = _8485 + vec2(1.5, 10.5);\n        vec2 param_9 = _8485 + vec2(2.5, 10.5);\n        vec2 param_10 = _8485 + vec2(3.5, 10.5);\n        vec2 param_11 = _8485 + vec2(4.5, 10.5);\n        vec2 param_12 = _8485 + vec2(5.5, 10.5);\n        vec2 param_13 = _8485 + vec2(6.5, 10.5);\n        vec2 param_14 = _8485 + vec2(7.5, 10.5);\n        vec2 param_15 = _8485 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8315)) + (fa_gi_fetch(param_9).xyz * _8319)) + (fa_gi_fetch(param_10).xyz * _8323)) + (fa_gi_fetch(param_11).xyz * _8330)) + (fa_gi_fetch(param_12).xyz * _8337)) + (fa_gi_fetch(param_13).xyz * _8346)) + (fa_gi_fetch(param_14).xyz * _8353)) + (fa_gi_fetch(param_15).xyz * _8366)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8266 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8717;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8717 = _8219.x;\n    }\n    else\n    {\n        _8717 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8214.w * _8717);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _8741 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _8746 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8751 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8751) && (k < 8); k++)\n    {\n        int param = _8746 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8741;\n        vec3 _8776 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8781 = param_3 * left;\n        acc += (_8776 * _8781);\n        left -= _8781;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _8810 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8810;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _8852 = vec4(fa_world_pos, 1.0);\n        vec2 _8871 = vec2(dot(fa_mesh_fs_params[26], _8852), dot(fa_mesh_fs_params[27], _8852)) / vec2(max(dot(fa_mesh_fs_params[28], _8852), 9.9999997473787516355514526367188e-05));\n        float _8880;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8880 = (_8871.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8880 = 0.5 - (_8871.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_8871.x * 0.5) + 0.5, _8880) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6554;\n    if (fa_lm.z > 0.5)\n    {\n        _6554 = 0.0;\n    }\n    else\n    {\n        _6554 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6565 = _6554 < 1.0;\n    bool _6571;\n    if (_6565)\n    {\n        int param = li;\n        _6571 = fa_light_baked(param);\n    }\n    else\n    {\n        _6571 = _6565;\n    }\n    return _6571 ? _6554 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _849 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _862 = (c - (ru * hx)) - p;\n        vec3 _868 = ru * (2.0 * hx);\n        float _874 = max(dot(_868, _868), 9.9999999392252902907785028219223e-09);\n        float _878 = dot(_862, _868);\n        float t = clamp((-_878) / _874, 0.0, 1.0);\n        if (_849)\n        {\n            float _893 = dot(r, _868);\n            float _899 = _874 - (_893 * _893);\n            if (abs(_899) > (9.9999997473787516355514526367188e-06 * _874))\n            {\n                t = clamp(((dot(r, _862) * _893) - _878) / _899, 0.0, 1.0);\n            }\n        }\n        return (p + _862) + (_868 * t);\n    }\n    vec3 q = p;\n    float _931 = dot(r, axis);\n    bool _939;\n    if (_849)\n    {\n        _939 = abs(_931) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _939 = _849;\n    }\n    if (_939)\n    {\n        float _949 = dot(c - p, axis) / _931;\n        if (_949 > 0.0)\n        {\n            q = p + (r * _949);\n        }\n    }\n    vec3 _962 = q - c;\n    vec2 xy = vec2(dot(_962, ru), dot(_962, uu));\n    if (shape > 0.5)\n    {\n        float _977 = length(xy);\n        if (_977 > hx)\n        {\n            xy *= (hx / _977);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _611 = abs(d);\n    float _613 = _611.x;\n    float _615 = _611.y;\n    bool _616 = _613 >= _615;\n    bool _624;\n    if (_616)\n    {\n        _624 = _613 >= _611.z;\n    }\n    else\n    {\n        _624 = _616;\n    }\n    int _625;\n    if (_624)\n    {\n        _625 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _639;\n        if (_615 >= _611.z)\n        {\n            _639 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _639 = (d.z > 0.0) ? 4 : 5;\n        }\n        _625 = _639;\n    }\n    return _625;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _769 = dot(d, right);\n    float _773 = dot(d, up);\n    float _784;\n    if (((_769 * _769) + (_773 * _773)) > 1.0000000133514319600180897396058e-10)\n    {\n        _784 = atan(_773, _769) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _784 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_784 - floor(_784)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1015 = fa_light_base(param);\n    bool _1019 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1015;\n    vec4 _1023 = fa_light_texel(param_1);\n    int param_2 = _1015 + 1;\n    vec4 _1028 = fa_light_texel(param_2);\n    float _1031 = _1028.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1043 = _1019 && (_1031 > 2.5);\n    fa_light_is_area = _1043;\n    bool _1045 = _1031 < 0.5;\n    vec3 l;\n    if (_1045)\n    {\n        l = normalize(_1023.xyz);\n        if (_1019)\n        {\n            int param_3 = _1015 + 6;\n            vec4 _1059 = fa_light_texel(param_3);\n            if (_1059.z > 0.5)\n            {\n                int param_4 = _1015 + 4;\n                vec4 _1069 = fa_light_texel(param_4);\n                int param_5 = _1015 + 5;\n                vec4 _1074 = fa_light_texel(param_5);\n                vec2 param_6 = _1059.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1069.xyz) * _1069.w, (-dot(world_pos, _1074.xyz)) * _1074.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1104 = _1023.xyz;\n        vec3 _1106 = _1104 - world_pos;\n        vec3 to_light = _1106;\n        float _1109 = length(_1106);\n        float reach = _1109;\n        bool front = true;\n        if (_1043)\n        {\n            int param_8 = _1015 + 7;\n            reach = max(_1109 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1015 + 4;\n            vec4 _1133 = fa_light_texel(param_9);\n            int param_10 = _1015 + 5;\n            vec4 _1138 = fa_light_texel(param_10);\n            int param_11 = _1015 + 6;\n            vec4 _1143 = fa_light_texel(param_11);\n            float _1144 = _1143.w;\n            int param_12 = _1015 + 2;\n            vec3 _1151 = normalize(fa_light_texel(param_12).xyz);\n            bool _1153 = _1144 > 1.5;\n            bool _1161;\n            if (!_1153)\n            {\n                _1161 = dot(_1151, to_light) < 0.0;\n            }\n            else\n            {\n                _1161 = _1153;\n            }\n            front = _1161;\n            vec3 r = vec3(0.0);\n            vec3 _1170 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1174 = dot(n, n) > 0.5;\n            bool _1182;\n            if (_1174)\n            {\n                _1182 = dot(_1170, _1170) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1182 = _1174;\n            }\n            if (_1182)\n            {\n                r = reflect(-normalize(_1170), normalize(n));\n            }\n            vec3 param_13 = _1104;\n            vec3 param_14 = _1151;\n            vec3 param_15 = _1133.xyz;\n            vec3 param_16 = _1138.xyz;\n            float param_17 = _1133.w;\n            float param_18 = _1138.w;\n            float param_19 = _1144;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1218 = length(to_light);\n        dist = _1218;\n        l = to_light / vec3(max(_1218, 9.9999997473787516355514526367188e-05));\n        float _1232 = reach / max(_1023.w, 0.001000000047497451305389404296875);\n        float _1238 = clamp(1.0 - (_1232 * _1232), 0.0, 1.0);\n        float _1240;\n        if (front)\n        {\n            _1240 = _1238 * _1238;\n        }\n        else\n        {\n            _1240 = 0.0;\n        }\n        atten = _1240;\n        bool _1251 = _1031 < 2.5;\n        if ((_1031 > 1.5) && _1251)\n        {\n            int param_22 = _1015 + 2;\n            vec4 _1259 = fa_light_texel(param_22);\n            float _1269 = _1259.w;\n            int param_23 = _1015 + 3;\n            vec4 _1274 = fa_light_texel(param_23);\n            float _1275 = _1274.x;\n            float cos_inner = _1275;\n            if (_1275 > 1.5)\n            {\n                cos_inner = mix(_1269, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1269, cos_inner, dot(-l, normalize(_1259.xyz)));\n        }\n        if (_1019 && (_1031 < 1.5))\n        {\n            int param_24 = _1015 + 6;\n            vec4 _1299 = fa_light_texel(param_24);\n            if (_1299.z > 0.5)\n            {\n                vec3 _1307 = -to_light;\n                int param_25 = _1015 + 4;\n                int param_26 = _1015 + 5;\n                vec3 _1321 = fa_light_texel(param_25).xyz;\n                vec3 _1325 = fa_light_texel(param_26).xyz;\n                vec3 _1334 = vec3(dot(_1307, _1321), dot(_1307, _1325), dot(_1307, cross(_1321, _1325)));\n                vec3 param_27 = _1334;\n                int _1338 = fa_cube_face(param_27);\n                int param_28 = _1338;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1365 = vec2(dot(_1334, cross(param_29, param_30)), dot(_1334, param_30)) / vec2(max(dot(_1334, param_29), 9.9999997473787516355514526367188e-05));\n                int _1369 = _1338 / 3;\n                vec2 param_31 = _1299.xy + (vec2(float(_1338 - (_1369 * 3)), float(_1369)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1365.x), 0.5 - (0.5 * _1365.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1015 + 7;\n            vec4 _1399 = fa_light_texel(param_33);\n            if (_1399.z > 0.5)\n            {\n                int param_34 = _1015 + 2;\n                int param_35 = _1015 + 4;\n                int param_36 = _1015 + 5;\n                vec2 param_37 = _1399.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1019 && _1251)\n            {\n                int param_42 = _1015 + 6;\n                vec4 _1446 = fa_light_texel(param_42);\n                int param_43 = _1015 + 7;\n                vec4 _1451 = fa_light_texel(param_43);\n                bool _1454 = _1446.z > 0.5;\n                bool _1461;\n                if (!_1454)\n                {\n                    _1461 = _1451.z > 0.5;\n                }\n                else\n                {\n                    _1461 = _1454;\n                }\n                if (_1461)\n                {\n                    int param_44 = _1015 + 2;\n                    vec4 _1468 = fa_light_texel(param_44);\n                    vec3 _1472 = normalize(_1468.xyz);\n                    int param_45 = _1015 + 4;\n                    vec4 _1477 = fa_light_texel(param_45);\n                    int param_46 = _1015 + 5;\n                    vec4 _1482 = fa_light_texel(param_46);\n                    if (_1454)\n                    {\n                        vec3 _1490 = -to_light;\n                        float _1497 = _1468.w;\n                        float _1513 = 0.5 / max(dot(_1490, _1472) * (sqrt(max(1.0 - (_1497 * _1497), 0.0)) / max(_1497, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1446.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1490, _1477.xyz) * _1513), 0.5 - (dot(_1490, _1482.xyz) * _1513));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1451.z > 0.5)\n                    {\n                        vec2 param_49 = _1451.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1472;\n                        vec3 param_52 = _1477.xyz;\n                        vec3 param_53 = _1482.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _9980 = _1028.xyz * atten;\n    if (_1019)\n    {\n        _9980 *= fa_light_tint;\n    }\n    int _1582;\n    if (_1045)\n    {\n        _1582 = 0;\n    }\n    else\n    {\n        _1582 = ((_1031 > 1.5) && (_1031 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _9980, atten, 1.0, dist, _1582);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2314;\n    if (i == 0)\n    {\n        _2314 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2330;\n        if (i == 1)\n        {\n            _2330 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2338;\n            if (i == 2)\n            {\n                _2338 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2338 = fa_shadows[24].w;\n            }\n            _2330 = _2338;\n        }\n        _2314 = _2330;\n    }\n    return _2314;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2371 = fa_shadow_depth(param, param_1);\n    float _2375;\n    if (conv.x < 0.5)\n    {\n        _2375 = _2371;\n    }\n    else\n    {\n        _2375 = (conv.y * conv.z) / (conv.z - (_2371 * (conv.z - conv.y)));\n    }\n    return _2375;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2421 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2427 = vec2(cos(_2421), sin(_2421));\n    vec2 dir = _2427;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2436;\n        if (k < 0.0)\n        {\n            _2436 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2436 = k;\n        }\n        float _2455 = clamp((_2436 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2474 = sqrt((float(i) + 0.5) * 0.0625) * _2455;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2474));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2488 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2488 < (zr - (_2474 * plane)))\n            {\n                sum += _2488;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2516 = sum / cnt;\n        float _2526;\n        if (k < 0.0)\n        {\n            _2526 = (-k) / max(_2516, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2526 = k;\n        }\n        radius = clamp(((max(zr - _2516, 0.0) * unit) * _2526) / texel_m, 1.5, 16.0);\n        dir = _2427;\n    }\n    float lit = 0.0;\n    int _2552 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2552; i_1++)\n    {\n        float _2571 = sqrt((float(i_1) + 0.5) / float(_2552)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2571));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2571 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2552);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2617 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2622 = clamp(dot(n, l), 0.0, 1.0);\n    float _2628 = sqrt(1.0 - (_2622 * _2622));\n    float _2636 = min(_2628 / max(_2622, 0.20000000298023223876953125), 4.0);\n    float _2641;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2641 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2641 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2666 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2641 * _2628)), 1.0);\n    float _2673 = _2666.x;\n    bool _2676 = _2673 < fa_shadows[ci * 1 + 16].x;\n    bool _2685;\n    if (!_2676)\n    {\n        _2685 = _2673 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2685 = _2676;\n    }\n    bool _2694;\n    if (!_2685)\n    {\n        _2694 = _2666.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2694 = _2685;\n    }\n    bool _2703;\n    if (!_2694)\n    {\n        _2703 = _2666.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2703 = _2694;\n    }\n    bool _2710;\n    if (!_2703)\n    {\n        _2710 = _2666.z > 1.0;\n    }\n    else\n    {\n        _2710 = _2703;\n    }\n    if (_2710)\n    {\n        return -1.0;\n    }\n    float _2718;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2718 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2718 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2666.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2666.z - ((_2718 * (1.0 + (0.5 * _2636))) / _2617);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2617;\n    float param_5 = _2617 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2636, 3.0)) * 0.5) / _2617;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3096 = int(fa_shadows[25].x + 0.5);\n    if (_3096 < 1)\n    {\n        return 1.0;\n    }\n    float _3111 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3096 - 1;\n    if (_3111 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3123 = _3096 > 1;\n    bool _3130;\n    if (_3123)\n    {\n        _3130 = _3111 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3130 = _3123;\n    }\n    if (_3130)\n    {\n        ci = 1;\n    }\n    bool _3134 = _3096 > 2;\n    bool _3141;\n    if (_3134)\n    {\n        _3141 = _3111 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3141 = _3134;\n    }\n    if (_3141)\n    {\n        ci = 2;\n    }\n    bool _3145 = _3096 > 3;\n    bool _3152;\n    if (_3145)\n    {\n        _3152 = _3111 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3152 = _3145;\n    }\n    if (_3152)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3163 = min(_3096, 4);\n    float _3204;\n    for (int c = ci; c < _3163; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3183 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3183;\n            break;\n        }\n        if (_3183 < 0.0)\n        {\n            continue;\n        }\n        s = _3183;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3204 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3204 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3223 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3204, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3111 - (fa_shadow_split_at(param_7) - _3223)) / _3223, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3255;\n        if ((ci + 1) < _3096)\n        {\n            _3255 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3255 = 1.0;\n        }\n        s = mix(s, _3255, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3363 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3369;\n    if (_3363)\n    {\n        _3369 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3369 = _3363;\n    }\n    if (_3369)\n    {\n        float _3383 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3391 = vec4(fa_world_pos, 1.0);\n        float _3397 = dot(fa_mesh_fs_params[28], _3391);\n        if (_3397 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3416 = vec2(dot(fa_mesh_fs_params[26], _3391), dot(fa_mesh_fs_params[27], _3391)) / vec2(_3397);\n            float _3421 = (_3416.x * 0.5) + 0.5;\n            float _3425;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3425 = (_3416.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3425 = 0.5 - (_3416.y * 0.5);\n            }\n            bool _3441 = _3421 >= 0.0;\n            bool _3447;\n            if (_3441)\n            {\n                _3447 = _3421 < 1.0;\n            }\n            else\n            {\n                _3447 = _3441;\n            }\n            bool _3453;\n            if (_3447)\n            {\n                _3453 = _3425 >= 0.0;\n            }\n            else\n            {\n                _3453 = _3447;\n            }\n            bool _3459;\n            if (_3453)\n            {\n                _3459 = _3425 < 1.0;\n            }\n            else\n            {\n                _3459 = _3453;\n            }\n            if (_3459)\n            {\n                vec4 _3484 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3421, _3425) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3487 = _3484.w > 0.5;\n                bool _3503;\n                if (_3487)\n                {\n                    _3503 = abs(_3383 - _3484.x) <= (((0.00200000009499490261077880859375 * _3383) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3503 = _3487;\n                }\n                if (_3503)\n                {\n                    rt_hit = true;\n                    rt_vis = _3484.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3510 = !rt_hit;\n    bool _3517;\n    if (!_3510)\n    {\n        _3517 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3517 = _3510;\n    }\n    if (_3517)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3533;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3533 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3533 = rt_vis;\n        }\n        return _3533;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3556 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3559 = _3556.w > 0.5;\n    bool _3569;\n    if (_3559)\n    {\n        _3569 = abs(d - _3556.x) <= tol;\n    }\n    else\n    {\n        _3569 = _3559;\n    }\n    if (_3569)\n    {\n        best = min(best, mod(floor(_3556.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2776 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2783;\n    if (!_2776)\n    {\n        _2783 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2783 = _2776;\n    }\n    if (_2783)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2796 = fa_light_texel(param);\n    float _2797 = _2796.x;\n    if (_2797 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2806 = int(_2797 + 0.5);\n    int param_1 = _2806;\n    vec4 _2810 = fa_light_texel(param_1);\n    int param_2 = _2806 + 1;\n    vec4 _2815 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2818 = _2810.y;\n    if (_2818 > 0.0)\n    {\n        float _2835 = 1.0 - smoothstep(0.75 * _2818, _2818, length(world - fa_shadows[27].xyz));\n        fade = _2835;\n        if (_2835 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2810.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2859 = (_2806 + 2) + (face * 6);\n    int param_4 = _2859;\n    int param_5 = _2859 + 1;\n    int param_6 = _2859 + 3;\n    vec4 _2873 = fa_light_texel(param_6);\n    int param_7 = _2859 + 4;\n    vec4 _2878 = fa_light_texel(param_7);\n    int param_8 = _2859 + 5;\n    vec4 _2883 = fa_light_texel(param_8);\n    float _2895 = _2883.x * max(dot(_2873, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2900 = clamp(dot(n, l), 0.0, 1.0);\n    float _2923 = clamp(dot(n, _2873.xyz), -1.0, 1.0);\n    float _2942 = min(sqrt(1.0 - (_2923 * _2923)) / max(abs(dot(n, world - lpos)) / max(dot(_2873, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2945 = _2815.y;\n    float _2947;\n    if (_2945 > 0.0)\n    {\n        _2947 = _2945;\n    }\n    else\n    {\n        _2947 = 1.5 * _2895;\n    }\n    vec4 _2967 = vec4(world + (n * (_2947 * sqrt(1.0 - (_2900 * _2900)))), 1.0);\n    float _2971 = dot(_2873, _2967);\n    float _2974 = _2883.y;\n    if (_2971 < _2974)\n    {\n        return 1.0;\n    }\n    vec2 _2989 = vec2(dot(fa_light_texel(param_4), _2967), dot(fa_light_texel(param_5), _2967)) / vec2(_2971);\n    float _2991 = _2989.x;\n    bool _2994 = _2991 < _2878.x;\n    bool _3003;\n    if (!_2994)\n    {\n        _3003 = _2991 > _2878.z;\n    }\n    else\n    {\n        _3003 = _2994;\n    }\n    bool _3012;\n    if (!_3003)\n    {\n        _3012 = _2989.y < _2878.y;\n    }\n    else\n    {\n        _3012 = _3003;\n    }\n    bool _3021;\n    if (!_3012)\n    {\n        _3021 = _2989.y > _2878.w;\n    }\n    else\n    {\n        _3021 = _3012;\n    }\n    if (_3021)\n    {\n        return 1.0;\n    }\n    float _3027 = _2815.x;\n    float _3029;\n    if (_3027 > 0.0)\n    {\n        _3029 = _3027;\n    }\n    else\n    {\n        _3029 = 1.5 * _2895;\n    }\n    vec2 param_9 = _2989;\n    vec4 param_10 = _2878;\n    float param_11 = _2971 - (_3029 * (1.0 + (0.5 * _2942)));\n    float param_12 = _2895;\n    float param_13 = 1.0;\n    float param_14 = _2883.z * 0.25;\n    float param_15 = (_2895 * min(_2942, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2974, _2883.z);\n    int param_17 = int(_2810.z + 0.5);\n    float param_18 = _2810.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3589 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3595;\n    if (_3589)\n    {\n        _3595 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3595 = _3589;\n    }\n    bool _3601;\n    if (_3595)\n    {\n        _3601 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3601 = _3595;\n    }\n    if (_3601)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3613 = fa_light_texel(param);\n        float _3614 = _3613.z;\n        if (_3614 > 0.5)\n        {\n            traced = true;\n            float _3627 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3633 = ((0.00200000009499490261077880859375 * _3627) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3639 = vec4(world, 1.0);\n            float _3644 = dot(fa_mesh_fs_params[28], _3639);\n            if (_3644 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3661 = vec2(dot(fa_mesh_fs_params[26], _3639), dot(fa_mesh_fs_params[27], _3639)) / vec2(_3644);\n                float _3666 = (_3661.x * 0.5) + 0.5;\n                float _3670;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3670 = (_3661.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3670 = 0.5 - (_3661.y * 0.5);\n                }\n                bool _3686 = _3666 >= 0.0;\n                bool _3692;\n                if (_3686)\n                {\n                    _3692 = _3666 < 1.0;\n                }\n                else\n                {\n                    _3692 = _3686;\n                }\n                bool _3698;\n                if (_3692)\n                {\n                    _3698 = _3670 >= 0.0;\n                }\n                else\n                {\n                    _3698 = _3692;\n                }\n                bool _3704;\n                if (_3698)\n                {\n                    _3704 = _3670 < 1.0;\n                }\n                else\n                {\n                    _3704 = _3698;\n                }\n                if (_3704)\n                {\n                    ivec2 _3711 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3722 = clamp(ivec2(vec2(_3666, _3670) * fa_mesh_fs_params[24].zw), ivec2(0), _3711 - ivec2(1));\n                    float _3726;\n                    if (_3614 < 1.5)\n                    {\n                        _3726 = 1.0;\n                    }\n                    else\n                    {\n                        _3726 = (_3614 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3741 = texelFetch(fa_screen_tex_fa_shadow_smp, _3722, 0);\n                    bool _3744 = _3741.w > 0.5;\n                    bool _3754;\n                    if (_3744)\n                    {\n                        _3754 = abs(_3627 - _3741.x) <= _3633;\n                    }\n                    else\n                    {\n                        _3754 = _3744;\n                    }\n                    if (_3754)\n                    {\n                        best = mod(floor(_3741.z / _3726), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3722 + ivec2(-1);\n                        ivec2 param_2 = _3711;\n                        float param_3 = _3627;\n                        float param_4 = _3633;\n                        float param_5 = _3726;\n                        float param_6 = best;\n                        float _3780 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3780;\n                        ivec2 param_7 = _3722 + ivec2(0, -1);\n                        ivec2 param_8 = _3711;\n                        float param_9 = _3627;\n                        float param_10 = _3633;\n                        float param_11 = _3726;\n                        float param_12 = _3780;\n                        float _3795 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3795;\n                        ivec2 param_13 = _3722 + ivec2(1, -1);\n                        ivec2 param_14 = _3711;\n                        float param_15 = _3627;\n                        float param_16 = _3633;\n                        float param_17 = _3726;\n                        float param_18 = _3795;\n                        float _3810 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3810;\n                        ivec2 param_19 = _3722 + ivec2(-1, 0);\n                        ivec2 param_20 = _3711;\n                        float param_21 = _3627;\n                        float param_22 = _3633;\n                        float param_23 = _3726;\n                        float param_24 = _3810;\n                        float _3825 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3825;\n                        ivec2 param_25 = _3722 + ivec2(1, 0);\n                        ivec2 param_26 = _3711;\n                        float param_27 = _3627;\n                        float param_28 = _3633;\n                        float param_29 = _3726;\n                        float param_30 = _3825;\n                        float _3840 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3840;\n                        ivec2 param_31 = _3722 + ivec2(-1, 1);\n                        ivec2 param_32 = _3711;\n                        float param_33 = _3627;\n                        float param_34 = _3633;\n                        float param_35 = _3726;\n                        float param_36 = _3840;\n                        float _3855 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3855;\n                        ivec2 param_37 = _3722 + ivec2(0, 1);\n                        ivec2 param_38 = _3711;\n                        float param_39 = _3627;\n                        float param_40 = _3633;\n                        float param_41 = _3726;\n                        float param_42 = _3855;\n                        float _3870 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3870;\n                        ivec2 param_43 = _3722 + ivec2(1);\n                        ivec2 param_44 = _3711;\n                        float param_45 = _3627;\n                        float param_46 = _3633;\n                        float param_47 = _3726;\n                        float param_48 = _3870;\n                        float _3885 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3885;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3888 = !traced;\n    bool _3895;\n    if (!_3888)\n    {\n        _3895 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3895 = _3888;\n    }\n    if (_3895)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5768 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5775;\n    if (!_5768)\n    {\n        _5775 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5775 = _5768;\n    }\n    if (_5775)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5788 = fa_light_texel(param);\n    float _5789 = _5788.y;\n    float len = _5789;\n    if (_5789 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5801 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5810 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5801);\n    if (_5810 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5816 = len;\n    float _5819 = min(_5816, 0.89999997615814208984375 * dist);\n    len = _5819;\n    float _5824 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5801);\n    float _5829 = _5824 + (0.5 * _5819);\n    vec3 _5835 = world + (gn * _5824);\n    float _5837 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5898;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5852 = (float(k) + _5837) * 0.083333335816860198974609375;\n        vec3 _5860 = _5835 + (l * (_5852 * len));\n        vec4 _5866 = vec4(_5860, 1.0);\n        float _5871 = dot(fa_mesh_fs_params[28], _5866);\n        if (_5871 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5889 = vec2(dot(fa_mesh_fs_params[26], _5866), dot(fa_mesh_fs_params[27], _5866)) / vec2(_5871);\n        float _5893 = _5889.x * 0.5;\n        float _5894 = _5893 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5898 = (_5889.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5898 = 0.5 - (_5889.y * 0.5);\n        }\n        bool _5914 = _5894 < 0.0;\n        bool _5921;\n        if (!_5914)\n        {\n            _5921 = _5894 >= 1.0;\n        }\n        else\n        {\n            _5921 = _5914;\n        }\n        bool _5928;\n        if (!_5921)\n        {\n            _5928 = _5898 < 0.0;\n        }\n        else\n        {\n            _5928 = _5921;\n        }\n        bool _5935;\n        if (!_5928)\n        {\n            _5935 = _5898 >= 1.0;\n        }\n        else\n        {\n            _5935 = _5928;\n        }\n        if (_5935)\n        {\n            break;\n        }\n        vec4 _5959 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5894, _5898) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5959.w < 0.5)\n        {\n            continue;\n        }\n        float _5977 = (dot(fa_mesh_fs_params[29].xyz, _5860) + fa_mesh_fs_params[29].w) - _5959.x;\n        if ((_5977 > _5824) && (_5977 < _5829))\n        {\n            occ = max(occ, (1.0 - (_5852 * _5852)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5894, 0.5 - _5893), min(_5898, 1.0 - _5898))));\n        }\n    }\n    return 1.0 - (occ * _5810);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6639 = fa_baked_keep(param);\n    if (_6639 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6665 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10049 = _6665.color;\n    float _10050 = _6665.attenuation;\n    float _10051 = _6665.shadow;\n    bool _6668 = _6665.type == 0;\n    if (_6668 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6665.direction;\n        float _6679 = fa_shadow_factor(param_5, param_6);\n        _10051 = _6679;\n        _10049 *= _6679;\n    }\n    else\n    {\n        bool _6690 = _6665.type != 0;\n        bool _6696;\n        if (_6690)\n        {\n            _6696 = _10050 > 0.0;\n        }\n        else\n        {\n            _6696 = _6690;\n        }\n        if (_6696)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6665.direction;\n            float _6715 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10051 = _6715;\n            _10049 *= _6715;\n        }\n    }\n    bool _6725 = fa_mesh_fs_params[24].x > 0.5;\n    bool _6731;\n    if (_6725)\n    {\n        _6731 = _10050 > 0.0;\n    }\n    else\n    {\n        _6731 = _6725;\n    }\n    if (_6731)\n    {\n        float _6738;\n        if (_6668)\n        {\n            _6738 = 1000000000.0;\n        }\n        else\n        {\n            _6738 = _6665._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6665.direction;\n        float param_18 = _6738;\n        float _6756 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10051 *= _6756;\n        _10049 *= _6756;\n    }\n    float _6769 = _10050;\n    float _6770 = _6769 * _6639;\n    _10050 = _6770;\n    vec3 _6774 = _10049;\n    vec3 _6775 = _6774 * _6639;\n    _10049 = _6775;\n    return LightSample(_6665.direction, _6775, _6770, _10051, _6665._distance, _6665.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _6809 = v - (n * dot(v, n));\n    vec3 t = _6809;\n    float _6813 = dot(_6809, _6809);\n    float l2 = _6813;\n    if (_6813 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _6823;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _6823 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _6823 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _6823;\n        l2 = dot(_6823, _6823);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7210;\n    if ((j == 0) || (j == 7))\n    {\n        _7210 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7220;\n        if ((j == 3) || (j == 4))\n        {\n            _7220 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7220 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7210 = _7220;\n    }\n    float _7241;\n    if ((j == 1) || (j == 2))\n    {\n        _7241 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7250;\n        if ((j == 5) || (j == 6))\n        {\n            _7250 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7250 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7241 = _7250;\n    }\n    return (pc + (ex * _7210)) + (ey * _7241);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _6858 = dot(a, a);\n    float _6862 = dot(b, b);\n    if ((_6858 < 1.0000000195414813782625560981111e-24) || (_6862 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6876 = a * inversesqrt(_6858);\n    vec3 _6881 = b * inversesqrt(_6862);\n    float _6885 = dot(_6876, _6881);\n    float _6888 = abs(_6885);\n    float g = (((((((((((0.0416471660137176513671875 * _6888) - 0.1924748718738555908203125) * _6888) + 0.4179156124591827392578125) * _6888) - 0.616057217121124267578125) * _6888) + 0.777722418308258056640625) * _6888) - 0.999542415142059326171875) * _6888) + 1.570791721343994140625;\n    if (_6885 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_6885 * _6885), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_6876, _6881) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _6945 = a.z > 0.0;\n    bool _6949 = b.z > 0.0;\n    if (_6945 && _6949)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_6945 != _6949)\n        {\n            vec3 _6984 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _6984.z = 0.0;\n            if (_6945)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _6984;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _6984;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _6984;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _6984;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7033 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7059 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7085 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7111 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7033;\n    vec3 param_1 = _7059;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7059;\n    vec3 param_7 = _7085;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7085;\n    vec3 param_13 = _7111;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7111;\n    vec3 param_19 = _7033;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7279 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7297;\n    for (int k = 0; k < (2 * _7279); k++)\n    {\n        bool _7294 = k >= _7279;\n        if (_7294)\n        {\n            _7297 = k - _7279;\n        }\n        else\n        {\n            _7297 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7279 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7343 = 2 * _7297;\n            int param_4 = _7343 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7343 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7343 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7380 = bvec4(_7294);\n        vec4 param_16 = vec4(_7380.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7380.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7380.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7380.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7391 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7294)\n        {\n            vec2 _10305 = sum;\n            _10305.y = _10305.y + _7391;\n            sum = _10305;\n        }\n        else\n        {\n            vec2 _10308 = sum;\n            _10308.x = _10308.x + _7391;\n            sum = _10308;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7415 = fa_light_base(param);\n    int param_1 = _7415;\n    int param_2 = _7415 + 1;\n    int param_3 = _7415 + 2;\n    int param_4 = _7415 + 4;\n    vec4 _7437 = fa_light_texel(param_4);\n    int param_5 = _7415 + 5;\n    vec4 _7442 = fa_light_texel(param_5);\n    int param_6 = _7415 + 6;\n    vec4 _7447 = fa_light_texel(param_6);\n    float _7448 = _7447.w;\n    vec3 _7453 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7455 = _7448 < 1.5;\n    bool _7462;\n    if (_7455)\n    {\n        _7462 = dot(normalize(fa_light_texel(param_3).xyz), _7453) >= 0.0;\n    }\n    else\n    {\n        _7462 = _7455;\n    }\n    if (_7462)\n    {\n        return vec3(0.0);\n    }\n    bool _7471 = (_7448 > 0.5) && _7455;\n    float _7475 = _7471 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7478 = _7437.xyz;\n    float _7480 = _7437.w;\n    vec3 _7486 = _7442.xyz;\n    float _7488 = _7442.w;\n    vec3 up = _7486 * (_7488 * _7475);\n    float _7494;\n    if (_7471)\n    {\n        _7494 = (3.1415927410125732421875 * _7480) * _7480;\n    }\n    else\n    {\n        _7494 = (4.0 * _7480) * _7488;\n    }\n    if (_7448 > 1.5)\n    {\n        vec3 _7520 = cross(_7478, -_7453);\n        vec3 perp = _7520;\n        float _7524 = dot(_7520, _7520);\n        vec3 _7527;\n        if (_7524 > 1.0000000133514319600180897396058e-10)\n        {\n            _7527 = perp * inversesqrt(_7524);\n        }\n        else\n        {\n            _7527 = _7486;\n        }\n        perp = _7527;\n        up = _7527 * _7488;\n    }\n    float _7548 = max(_7494, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7558 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7558;\n    vec3 param_10 = n;\n    vec3 param_11 = _7453;\n    vec3 param_12 = _7558;\n    vec3 param_13 = n;\n    vec3 param_14 = _7478 * (_7480 * _7475);\n    vec3 param_15 = _7558;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7589 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7589;\n    vec2 param_21 = _7589 + vec2(64.0, 0.0);\n    vec4 _7599 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7448;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7611 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7611.x) + (((f0 * _7599.x) + ((vec3(f90) - f0) * _7599.y)) * _7611.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7453, _7453)) + _7548) / _7548) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5505 = 1.0 / alpha;\n    return ((2.0 + _5505) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5505)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5540 = max(dot(L.nc, l), 0.0);\n    float _5546 = max(dot(L.nc, h), 0.0);\n    float _5555 = ((_5546 * _5546) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5555) * _5555)) * (0.5 / max(mix((2.0 * _5540) * L.coat_ndv, _5540 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5540)) * _5540;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7648;\n    if (L.sheen_on)\n    {\n        _7648 = L.sheen_scale;\n    }\n    else\n    {\n        _7648 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7648);\n    vec3 _7661 = normalize(l + v);\n    int param = li;\n    vec3 _7672 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7681 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7661), 0.0);\n        float param_3 = _7681;\n        float param_4 = ndv;\n        result += ((L.sheen * _7672) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7681)) * _7681) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7661;\n        float param_8 = max(dot(v, _7661), 0.0);\n        result += (_7672 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5408 = tdh / at;\n    float _5412 = bdh / ab;\n    float _5424 = ((_5408 * _5408) + (_5412 * _5412)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5424) * _5424);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5604 = step(9.9999997473787516355514526367188e-05, ndl);\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5683 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5683) * _5683);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + (((f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0))) * ((d_ggx * vis) * 3.1415927410125732421875)) * _5604);\n    if (L.sheen_on)\n    {\n        float param_13 = L.sheen_alpha;\n        float param_14 = ndh;\n        float param_15 = ndl;\n        float param_16 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_13, param_14) * fa_v_ashikhmin(param_15, param_16)) * 3.1415927410125732421875) * _5604));\n    }\n    vec3 result = base * (L.keep * ndl);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_17 = L;\n        vec3 param_18 = l;\n        vec3 param_19 = h;\n        float param_20 = vdh;\n        result += vec3(fa_layers_coat(param_17, param_18, param_19, param_20));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4811 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4814 = _4811.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4814 * _4814, exp2((-9.27999973297119140625) * ndv)) * _4814) + _4811.y)) + _4811.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4254 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4261 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4268 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4274 = dot(bx.xyz, d);\n    float _4278 = dot(by.xyz, d);\n    float _4282 = dot(bz.xyz, d);\n    float _4288;\n    if (_4274 > 9.9999999747524270787835121154785e-07)\n    {\n        _4288 = (1.0 - _4254) / _4274;\n    }\n    else\n    {\n        float _4302;\n        if (_4274 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4302 = ((-1.0) - _4254) / _4274;\n        }\n        else\n        {\n            _4302 = 1000000015047466219876688855040.0;\n        }\n        _4288 = _4302;\n    }\n    float tx = _4288;\n    float _4319;\n    if (_4278 > 9.9999999747524270787835121154785e-07)\n    {\n        _4319 = (1.0 - _4261) / _4278;\n    }\n    else\n    {\n        float _4332;\n        if (_4278 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4332 = ((-1.0) - _4261) / _4278;\n        }\n        else\n        {\n            _4332 = 1000000015047466219876688855040.0;\n        }\n        _4319 = _4332;\n    }\n    float ty = _4319;\n    float _4348;\n    if (_4282 > 9.9999999747524270787835121154785e-07)\n    {\n        _4348 = (1.0 - _4268) / _4282;\n    }\n    else\n    {\n        float _4361;\n        if (_4282 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4361 = ((-1.0) - _4268) / _4282;\n        }\n        else\n        {\n            _4361 = 1000000015047466219876688855040.0;\n        }\n        _4348 = _4361;\n    }\n    float _4373 = tx;\n    float _4376 = (_4373 > 0.0) ? _4373 : 1000000015047466219876688855040.0;\n    tx = _4376;\n    float _4377 = ty;\n    float _4380 = (_4377 > 0.0) ? _4377 : 1000000015047466219876688855040.0;\n    ty = _4380;\n    float _4390 = min(_4376, min(_4380, (_4348 > 0.0) ? _4348 : 1000000015047466219876688855040.0));\n    if (_4390 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4406 = (fa_world_pos + (d * _4390)) - posw.xyz;\n    vec3 _4411;\n    if (dot(_4406, _4406) > 1.0000000133514319600180897396058e-10)\n    {\n        _4411 = normalize(_4406);\n    }\n    else\n    {\n        _4411 = d;\n    }\n    return _4411;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4086;\n    if (lv == 0)\n    {\n        _4086 = 0.0;\n    }\n    else\n    {\n        _4086 = res + 2.0;\n    }\n    float _4096;\n    if (lv == 0)\n    {\n        _4096 = 0.0;\n    }\n    else\n    {\n        _4096 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4086, _4096)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4142;\n    if (res > 64.5)\n    {\n        _4142 = 5.0;\n    }\n    else\n    {\n        _4142 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4157 = clamp(rough, 0.0, 1.0) * (_4142 - 1.0);\n    int _4164 = int(min(floor(_4157), _4142 - 2.0));\n    float _4169 = _4157 - float(_4164);\n    vec3 param = d;\n    vec2 _4173 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4164;\n    vec2 param_4 = _4173;\n    vec3 _4183 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4169 < 0.00200000009499490261077880859375)\n    {\n        return _4183;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4164 + 1;\n    vec2 param_8 = _4173;\n    return mix(_4183, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4169));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4429 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4433 = _4429 > 0.0005000000237487256526947021484375;\n    bool _4440;\n    if (_4433)\n    {\n        _4440 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4440 = _4433;\n    }\n    if (_4440)\n    {\n        float _4446 = rough * rough;\n        float _4477 = 0.60000002384185791015625 * _4446;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4446)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4477, 0.0500000007450580596923828125 + _4477, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4446 * 0.60000002384185791015625)) * _4429;\n    }\n    vec4 _4541;\n    vec4 _4562;\n    vec4 _4576;\n    vec4 _4590;\n    vec4 _4604;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4429;\n        bool _4531;\n        if (_4433)\n        {\n            _4531 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4531 = _4433;\n        }\n        bool run = _4531;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4541 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4541 = fa_mesh_fs_params[47];\n            }\n            origin = _4541.xy;\n            res = _4541.z;\n            wgt = _4541.w;\n            run = _4541.w > 0.0;\n            if (t == 1)\n            {\n                _4562 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4562 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4576 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4576 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4590 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4590 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4604 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4604 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4562;\n                vec4 param_2 = _4576;\n                vec4 param_3 = _4590;\n                vec4 param_4 = _4604;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _5256;\n        if (L.aniso >= 0.0)\n        {\n            _5256 = L.b;\n        }\n        else\n        {\n            _5256 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_5256, v), _5256), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5287 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5287.x) + (vec3(L.f90) * _5287.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5357 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5357.x) + _5357.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6081 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6085 = fa_xm_origin(param_1);\n    vec2 _6091 = (uv * _6081) - vec2(0.5);\n    vec2 _6094 = fract(_6091);\n    vec2 _6097 = floor(_6091);\n    vec2 param_2 = _6081;\n    vec2 param_3 = _6085;\n    vec2 param_4 = _6097;\n    vec2 param_5 = _6081;\n    vec2 param_6 = _6085;\n    vec2 param_7 = _6097 + vec2(1.0, 0.0);\n    vec2 param_8 = _6081;\n    vec2 param_9 = _6085;\n    vec2 param_10 = _6097 + vec2(0.0, 1.0);\n    vec2 param_11 = _6081;\n    vec2 param_12 = _6085;\n    vec2 param_13 = _6097 + vec2(1.0);\n    vec3 _6139 = vec3(_6094.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6139), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6139), vec3(_6094.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6158 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6162 = clamp(lod, 0.0, _6158);\n    int _6166 = int(floor(_6162));\n    int param = _6166;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6176 = float(_6166);\n    float _6177 = _6162 - _6176;\n    bool _6179 = _6177 > 0.001000000047497451305389404296875;\n    bool _6186;\n    if (_6179)\n    {\n        _6186 = _6176 < _6158;\n    }\n    else\n    {\n        _6186 = _6179;\n    }\n    if (_6186)\n    {\n        int param_2 = _6166 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6177));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6212 = fa_env_brdf(param, param_1);\n    vec3 _6236 = ((vec3(1.0) - clamp((f0 * _6212.x) + (vec3(f90) * _6212.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6236;\n    float _6242 = max(s.thickness, 0.0);\n    bool _6247 = _6242 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6247)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6242);\n    }\n    bool _6272 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6278;\n    if (_6272)\n    {\n        _6278 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6278 = _6272;\n    }\n    bool _6285;\n    if (!_6278)\n    {\n        _6285 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6285 = _6278;\n    }\n    if (_6285)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6300 = vec4(fa_world_pos, 1.0);\n    float _6305 = dot(fa_mesh_fs_params[28], _6300);\n    vec2 uv0 = vec2(0.5);\n    if (_6305 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6323 = vec2(dot(fa_mesh_fs_params[26], _6300), dot(fa_mesh_fs_params[27], _6300)) / vec2(_6305);\n        float _6331;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6331 = (_6323.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6331 = 0.5 - (_6323.y * 0.5);\n        }\n        uv0 = vec2((_6323.x * 0.5) + 0.5, _6331);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6352 = fa_xm_size(param_2);\n        vec2 _6360 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6352);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6360), 0).w > 0.5)\n        {\n            int _6380 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6403 = abs(dx) > _6380;\n                    bool _6411;\n                    if (!_6403)\n                    {\n                        _6411 = abs(dy) > _6380;\n                    }\n                    else\n                    {\n                        _6411 = _6403;\n                    }\n                    if (_6411)\n                    {\n                        continue;\n                    }\n                    vec4 _6432 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6360 + vec2(float(dx), float(dy)), vec2(0.0), _6352 - vec2(1.0))), 0);\n                    if (_6432.w > 0.5)\n                    {\n                        acc += _6432.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6236 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6247)\n    {\n        vec4 _6480 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6242), 1.0);\n        float _6485 = dot(fa_mesh_fs_params[28], _6480);\n        uv = vec2(0.5);\n        if (_6485 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6502 = vec2(dot(fa_mesh_fs_params[26], _6480), dot(fa_mesh_fs_params[27], _6480)) / vec2(_6485);\n            float _6510;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6510 = (_6502.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6510 = 0.5 - (_6502.y * 0.5);\n            }\n            uv = vec2((_6502.x * 0.5) + 0.5, _6510);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3283 = int(fa_shadows[25].x + 0.5);\n    float _3293 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3298 = _3283 > 0;\n    bool _3307;\n    if (_3298)\n    {\n        int param = _3283 - 1;\n        _3307 = _3293 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3307 = _3298;\n    }\n    if (_3307)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3313 = _3283 > 1;\n        bool _3320;\n        if (_3313)\n        {\n            _3320 = _3293 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3320 = _3313;\n        }\n        if (_3320)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3326 = _3283 > 2;\n        bool _3333;\n        if (_3326)\n        {\n            _3333 = _3293 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3333 = _3326;\n        }\n        if (_3333)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3339 = _3283 > 3;\n        bool _3346;\n        if (_3339)\n        {\n            _3346 = _3293 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3346 = _3339;\n        }\n        if (_3346)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7819 = ivec2(frag) & ivec2(3);\n    int _7822 = _7819.x;\n    int _7825 = _7819.y;\n    int _7826 = _7825 & 1;\n    int _7839 = _7825 >> 1;\n    return (float((4 * ((2 * ((_7822 & 1) ^ _7826)) + _7826)) + ((2 * ((_7822 >> 1) ^ _7839)) + _7839)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7862 = fa_mesh_fs_params[54].z > 0.5;\n    if (_7862)\n    {\n        vec3 param = c;\n        vec3 _7867 = fa_linear_to_srgb(param);\n        c = _7867;\n    }\n    float _7872 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _7877;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _7877 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7877 = 0.5;\n    }\n    c = floor((c * _7872) + vec3(_7877)) / vec3(_7872);\n    if (_7862)\n    {\n        vec3 param_2 = c;\n        vec3 _7903 = fa_srgb_to_linear(param_2);\n        c = _7903;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _9708 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9708 = -_9708;\n    }\n    vec2 param = fa_uv;\n    vec2 _8985 = fa_retro_uv(param);\n    vec3 _8995 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9708, fa_world_tangent, _8985, fa_vertex_color, _8995, gl_FrontFacing);\n    Surface _9003 = fa_standard_surface(param_2);\n    vec3 _9739 = _9003.albedo;\n    float _9740 = _9003.alpha;\n    vec3 _9741 = _9003.normal;\n    float _9742 = _9003.metallic;\n    float _9743 = _9003.roughness;\n    float _9744 = _9003.occlusion;\n    vec3 _9745 = _9003.emission;\n    float _9746 = _9003.clearcoat;\n    float _9747 = _9003.clearcoat_roughness;\n    vec3 _9748 = _9003.sheen_color;\n    float _9749 = _9003.sheen_roughness;\n    float _9750 = _9003.anisotropy;\n    float _9751 = _9003.anisotropy_rotation;\n    float _9752 = _9003.specular;\n    float _9753 = _9003.ior;\n    vec3 _9754 = _9003.specular_color;\n    float _9755 = _9003.transmission;\n    float _9756 = _9003.thickness;\n    vec3 _9757 = _9003.attenuation_color;\n    float _9758 = _9003.attenuation_distance;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _9708, fa_world_tangent, _8985, fa_vertex_color, _8995, gl_FrontFacing);\n    Surface param_4 = _9003;\n    surface(param_3, param_4);\n    _9739 = param_4.albedo;\n    _9740 = param_4.alpha;\n    _9741 = param_4.normal;\n    _9742 = param_4.metallic;\n    _9743 = param_4.roughness;\n    _9744 = param_4.occlusion;\n    _9745 = param_4.emission;\n    _9746 = param_4.clearcoat;\n    _9747 = param_4.clearcoat_roughness;\n    _9748 = param_4.sheen_color;\n    _9749 = param_4.sheen_roughness;\n    _9750 = param_4.anisotropy;\n    _9751 = param_4.anisotropy_rotation;\n    _9752 = param_4.specular;\n    _9753 = param_4.ior;\n    _9754 = param_4.specular_color;\n    _9755 = param_4.transmission;\n    _9756 = param_4.thickness;\n    _9757 = param_4.attenuation_color;\n    _9758 = param_4.attenuation_distance;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _9708;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9739 = param_7;\n    _9741 = param_8;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9739;\n    }\n    else\n    {\n        vec3 _9043 = normalize(_9741);\n        float _9050 = clamp(_9742, 0.0, 1.0);\n        float _9054 = clamp(_9743, 0.0500000007450580596923828125, 1.0);\n        float _9058 = _9054 * _9054;\n        float _9062 = _9058 * _9058;\n        float _9067 = max(dot(_9043, _8995), 9.9999997473787516355514526367188e-05);\n        float _9073 = 1.0 - _9050;\n        float _9074 = clamp(_9755, 0.0, 1.0) * _9073;\n        vec3 _9083 = (_9739 * _9073) * (1.0 - _9074);\n        vec3 _9090 = mix(vec3(0.039999999105930328369140625), _9739, vec3(_9050));\n        vec3 f0 = _9090;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _9708, fa_world_tangent, _8985, fa_vertex_color, _8995, gl_FrontFacing);\n        Surface param_10 = Surface(_9739, _9740, _9741, _9742, _9743, _9744, _9745, _9746, _9747, _9748, _9749, _9750, _9751, _9752, _9753, _9754, _9755, _9756, _9757, _9758);\n        vec3 param_11 = _9043;\n        vec3 param_12 = _8995;\n        float param_13 = _9050;\n        float param_14 = _9054;\n        vec3 param_15 = _9090;\n        FaLayers _9106 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9043;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9083) * _9744;\n        if (_9106.on)\n        {\n            lit *= _9106.base_scale;\n        }\n        int _9128 = fa_cl_ndir + fa_cl_local;\n        float _9193;\n        for (int ln = 0; ln < _9128; ln++)\n        {\n            int param_17 = ln;\n            int _9141 = fa_cl_light(param_17);\n            int param_18 = _9141;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9141;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _9708;\n            LightSample _9157 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9165 = max(dot(_9043, _9157.direction), 0.0);\n            float _9171 = _9157.attenuation * _9157.shadow;\n            vec3 _9176 = normalize(_9157.direction + _8995);\n            float _9181 = max(dot(_9043, _9176), 0.0);\n            float _9186 = max(dot(_8995, _9176), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9106.on)\n                {\n                    _9193 = _9106.f90;\n                }\n                else\n                {\n                    _9193 = 1.0;\n                }\n                int param_22 = _9141;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9043;\n                vec3 param_25 = _8995;\n                vec3 param_26 = _9083;\n                vec3 param_27 = f0;\n                float param_28 = _9193;\n                float param_29 = _9054;\n                float param_30 = _9067;\n                float param_31 = _9171;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9106.on)\n                {\n                    FaLayers param_32 = _9106;\n                    vec3 param_33 = area;\n                    int param_34 = _9141;\n                    vec3 param_35 = _9043;\n                    vec3 param_36 = _8995;\n                    vec3 param_37 = _9157.direction;\n                    float param_38 = _9067;\n                    float param_39 = _9171;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9106.on)\n                {\n                    FaLayers param_40 = _9106;\n                    vec3 param_41 = _9083;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9043;\n                    vec3 param_44 = _8995;\n                    vec3 param_45 = _9157.direction;\n                    vec3 param_46 = _9176;\n                    float param_47 = _9165;\n                    float param_48 = _9067;\n                    float param_49 = _9181;\n                    float param_50 = _9186;\n                    float param_51 = _9058;\n                    float param_52 = _9062;\n                    int param_53 = _9141;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9171));\n                }\n                else\n                {\n                    float _9295 = ((_9181 * _9181) * (_9062 - 1.0)) + 1.0;\n                    int param_54 = _9141;\n                    lit += (((_9083 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9186, 5.0))) * (((_9062 / ((3.1415927410125732421875 * _9295) * _9295)) * (0.5 / max(mix((2.0 * _9165) * _9067, _9165 + _9067, _9058), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9165))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9165 * _9171));\n                }\n            }\n        }\n        FaLayers param_55 = _9106;\n        vec3 param_56 = _9043;\n        vec3 param_57 = _8995;\n        vec3 param_58 = f0;\n        float param_59 = _9054;\n        float param_60 = _9744;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9074 > 0.0)\n        {\n            float _9374;\n            if (_9106.on)\n            {\n                _9374 = _9106.f90;\n            }\n            else\n            {\n                _9374 = 1.0;\n            }\n            float _9382;\n            if (_9106.on)\n            {\n                _9382 = _9106.base_scale;\n            }\n            else\n            {\n                _9382 = 1.0;\n            }\n            Surface param_61 = Surface(_9739, _9740, _9741, _9742, _9743, _9744, _9745, _9746, _9747, _9748, _9749, _9750, _9751, _9752, _9753, _9754, _9755, _9756, _9757, _9758);\n            vec3 param_62 = _9043;\n            vec3 param_63 = _8995;\n            float param_64 = _9054;\n            vec3 param_65 = f0;\n            float param_66 = _9374;\n            float param_67 = _9382;\n            float param_68 = _9074;\n            float param_69 = fa_tr_blend;\n            vec3 _9406 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9406;\n        }\n        result = lit;\n    }\n    vec3 _9413 = result;\n    vec3 _9414 = _9413 + _9745;\n    result = _9414;\n    vec3 param_70 = _9414;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9423 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9430;\n    if (!_9423)\n    {\n        _9430 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9430 = _9423;\n    }\n    if (_9430)\n    {\n        vec3 _9439 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9445 = dot(_9439, fa_mesh_fs_params[9].xyz);\n        bool _9449 = fa_mesh_fs_params[9].w > 0.5;\n        float _9450;\n        if (_9449)\n        {\n            _9450 = _9445;\n        }\n        else\n        {\n            _9450 = length(_9439);\n        }\n        float _9462 = _9450 - fa_mesh_fs_params[8].x;\n        if (_9462 > 0.0)\n        {\n            float _9471 = fa_mesh_fs_params[7].w * _9462;\n            float tau = _9471 * _9471;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9487;\n                if (_9449)\n                {\n                    _9487 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9445);\n                }\n                else\n                {\n                    _9487 = fa_mesh_fs_params[0].y;\n                }\n                float _9508 = mix(_9487, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9450, 0.0, 1.0));\n                float _9512 = fa_world_pos.y - _9508;\n                float _9517 = _9508 - fa_mesh_fs_params[8].z;\n                float _9522 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9525 = _9517 <= 0.0;\n                bool _9526 = !_9525;\n                bool _9532;\n                if (_9526)\n                {\n                    _9532 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9532 = _9525;\n                }\n                float _9533;\n                if (_9532)\n                {\n                    _9533 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9533 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9517, 80.0));\n                }\n                bool _9560;\n                if (_9526)\n                {\n                    _9560 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9560 = _9525;\n                }\n                float _9561;\n                if (_9560)\n                {\n                    _9561 = fa_mesh_fs_params[8].y * _9517;\n                }\n                else\n                {\n                    _9561 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9517, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9586 = _9522 <= 0.0;\n                bool _9593;\n                if (!_9586)\n                {\n                    _9593 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9593 = _9586;\n                }\n                float _9594;\n                if (_9593)\n                {\n                    _9594 = fa_mesh_fs_params[8].y * _9522;\n                }\n                else\n                {\n                    _9594 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9522, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9621;\n                if (abs(_9512) < 0.001000000047497451305389404296875)\n                {\n                    _9621 = _9533;\n                }\n                else\n                {\n                    _9621 = (_9594 - _9561) / _9512;\n                }\n                tau += (_9462 * max(_9621, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9450 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9674 = 1.0 - fa_tr_blend;\n        result /= vec3(_9674);\n        _9740 *= _9674;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _9691 = fa_retro_depth(param_72);\n        result = _9691;\n    }\n    fa_frag_color = vec4(result, _9740);\n}\n\n",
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
            "inst_name": "_58",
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
            "inst_name": "_299",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_440",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 4,
                "offset": 0,
                "glsl_name": "fa_inst_base"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 896,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_662",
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
            "inst_name": "_2324",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "glsl_binding_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 3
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _216 = cross(model[1].xyz, model[2].xyz);\n    float _219 = (dot(model[0].xyz, _216) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_216 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _219, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _219), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _155 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _169;\n    if (!_155)\n    {\n        _169 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _169 = _155;\n    }\n    if (_169)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _73 = fa_mesh_vs_params[11].x > 0.0;\n    bool _81;\n    if (_73)\n    {\n        _81 = p.w > 0.0;\n    }\n    else\n    {\n        _81 = _73;\n    }\n    if (_81)\n    {\n        vec2 _95 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _96 = p;\n        float _99 = p.w;\n        float _110 = p.w;\n        vec2 _111 = (floor(((_96.xy / vec2(_99)) * _95) + vec2(0.5)) / _95) * _110;\n        p.x = _111.x;\n        p.y = _111.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _123;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _123 = uv * p.w;\n    }\n    else\n    {\n        _123 = uv;\n    }\n    return _123;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _289;\n    if (has_prev)\n    {\n        _289 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _289 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _304 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _503 = _304.uv;\n    VertexData param_6 = _304;\n    vertex(param_6);\n    _503 = param_6.uv;\n    mat4 _312 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _319 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _319;\n    vec4 _340 = fa_retro_snap(param_7);\n    vec2 param_8 = _503;\n    vec4 param_9 = _340;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_312 * _319).z;\n    fa_pre_r0 = vec3(_312[0].x, _312[1].x, _312[2].x);\n    fa_pre_r1 = vec3(_312[0].y, _312[1].y, _312[2].y);\n    fa_pre_r2 = vec3(_312[0].z, _312[1].z, _312[2].z);\n    gl_Position = _340;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_289)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _319).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nuniform vec4 fa_mesh_fs_params[56];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _217;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _217 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _217 = uv;\n    }\n    return _217;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _195 = fa_linear_to_srgb(param);\n        c = _195;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _270 = fa_tex_fix(param_2, param_3);\n    vec4 _882 = base_t;\n    _882.x = _270.x;\n    _882.y = _270.y;\n    _882.z = _270.z;\n    base_t = _882;\n    vec4 _285 = (_882 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _837 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _320 = fa_tex_fix(param_6, param_7);\n        vec3 _324 = (_320 * 2.0) - vec3(1.0);\n        vec2 _329 = _324.xy * fa_mesh_fs_params[6].x;\n        vec3 _890 = _324;\n        _890.x = _329.x;\n        _890.y = _329.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _890;\n        _837 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _360 = fa_tex_fix(param_12, param_13);\n    vec4 _893 = mrt;\n    _893.x = _360.x;\n    _893.y = _360.y;\n    _893.z = _360.z;\n    mrt = _893;\n    vec4 _392 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _392.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _404 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _436 = fa_tex_fix(param_20, param_21);\n    float _842 = fa_mesh_fs_params[20].x;\n    float _843 = fa_mesh_fs_params[20].y;\n    float _846 = fa_mesh_fs_params[20].z;\n    float _845 = fa_mesh_fs_params[21].w;\n    float _848 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _842 *= _404.y;\n            _843 *= _404.z;\n            _845 *= _392.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _846 *= mrt.x;\n            _848 *= mrt.w;\n        }\n    }\n    return Surface(_285.xyz, _285.w, _837, clamp(fa_mesh_fs_params[5].x * _360.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _360.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_404.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _436), _842, _843, fa_mesh_fs_params[21].xyz, _845, _846, fa_mesh_fs_params[20].w, _848, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _732 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _732 = -_732;\n    }\n    vec2 param = fa_uv;\n    vec2 _579 = fa_retro_uv(param);\n    vec3 _589 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _732, fa_world_tangent, _579, fa_vertex_color, _589, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _732, fa_world_tangent, _579, fa_vertex_color, _589, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _604 = normalize(param_3.normal);\n    vec3 _619 = normalize(vec3(dot(fa_pre_r0, _604), dot(fa_pre_r1, _604), dot(fa_pre_r2, _604)));\n    float _631 = _619.z;\n    vec2 e = _619.xy / vec2((abs(_619.x) + abs(_619.y)) + abs(_631));\n    if (_631 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _674 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _681;\n    if (_674)\n    {\n        _681 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _681 = _674;\n    }\n    if (_681)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_65",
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
            "inst_name": "_285",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_458",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 4,
                "offset": 0,
                "glsl_name": "fa_inst_base"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 896,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 56,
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "glsl_binding_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 3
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[192];\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _304 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_304 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_304 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_304 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _221 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _221) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_221 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _160 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _174;\n    if (!_160)\n    {\n        _174 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _174 = _160;\n    }\n    if (_174)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _78 = fa_mesh_vs_params[11].x > 0.0;\n    bool _86;\n    if (_78)\n    {\n        _86 = p.w > 0.0;\n    }\n    else\n    {\n        _86 = _78;\n    }\n    if (_86)\n    {\n        vec2 _100 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _101 = p;\n        float _104 = p.w;\n        float _115 = p.w;\n        vec2 _116 = (floor(((_101.xy / vec2(_104)) * _100) + vec2(0.5)) / _100) * _115;\n        p.x = _116.x;\n        p.y = _116.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _128;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _128 = uv * p.w;\n    }\n    else\n    {\n        _128 = uv;\n    }\n    return _128;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _400;\n    if (has_prev)\n    {\n        _400 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _400 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _415 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _628 = _415.uv;\n    VertexData param_6 = _415;\n    vertex(param_6);\n    _628 = param_6.uv;\n    mat4 _423 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _430 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _430;\n    vec4 _451 = fa_retro_snap(param_7);\n    vec2 param_8 = _628;\n    vec4 param_9 = _451;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_423 * _430).z;\n    fa_pre_r0 = vec3(_423[0].x, _423[1].x, _423[2].x);\n    fa_pre_r1 = vec3(_423[0].y, _423[1].y, _423[2].y);\n    fa_pre_r2 = vec3(_423[0].z, _423[1].z, _423[2].z);\n    gl_Position = _451;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_400)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _430).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = false;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nuniform vec4 fa_mesh_fs_params[56];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _217;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _217 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _217 = uv;\n    }\n    return _217;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _195 = fa_linear_to_srgb(param);\n        c = _195;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _270 = fa_tex_fix(param_2, param_3);\n    vec4 _882 = base_t;\n    _882.x = _270.x;\n    _882.y = _270.y;\n    _882.z = _270.z;\n    base_t = _882;\n    vec4 _285 = (_882 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _837 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _320 = fa_tex_fix(param_6, param_7);\n        vec3 _324 = (_320 * 2.0) - vec3(1.0);\n        vec2 _329 = _324.xy * fa_mesh_fs_params[6].x;\n        vec3 _890 = _324;\n        _890.x = _329.x;\n        _890.y = _329.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _890;\n        _837 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _360 = fa_tex_fix(param_12, param_13);\n    vec4 _893 = mrt;\n    _893.x = _360.x;\n    _893.y = _360.y;\n    _893.z = _360.z;\n    mrt = _893;\n    vec4 _392 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _392.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _404 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _436 = fa_tex_fix(param_20, param_21);\n    float _842 = fa_mesh_fs_params[20].x;\n    float _843 = fa_mesh_fs_params[20].y;\n    float _846 = fa_mesh_fs_params[20].z;\n    float _845 = fa_mesh_fs_params[21].w;\n    float _848 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _842 *= _404.y;\n            _843 *= _404.z;\n            _845 *= _392.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _846 *= mrt.x;\n            _848 *= mrt.w;\n        }\n    }\n    return Surface(_285.xyz, _285.w, _837, clamp(fa_mesh_fs_params[5].x * _360.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _360.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_404.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _436), _842, _843, fa_mesh_fs_params[21].xyz, _845, _846, fa_mesh_fs_params[20].w, _848, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _732 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _732 = -_732;\n    }\n    vec2 param = fa_uv;\n    vec2 _579 = fa_retro_uv(param);\n    vec3 _589 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _732, fa_world_tangent, _579, fa_vertex_color, _589, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _732, fa_world_tangent, _579, fa_vertex_color, _589, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _604 = normalize(param_3.normal);\n    vec3 _619 = normalize(vec3(dot(fa_pre_r0, _604), dot(fa_pre_r1, _604), dot(fa_pre_r2, _604)));\n    float _631 = _619.z;\n    vec2 e = _619.xy / vec2((abs(_619.x) + abs(_619.y)) + abs(_631));\n    if (_631 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _674 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _681;\n    if (_674)\n    {\n        _681 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _681 = _674;\n    }\n    if (_681)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_70",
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
            "inst_name": "_313",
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
            "inst_name": "_396",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_569",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 4,
                "offset": 0,
                "glsl_name": "fa_inst_base"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 896,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 56,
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "glsl_binding_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 3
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
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _119 = (dot(model[0].xyz, _115) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _119, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _119), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _53 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _68;\n    if (!_53)\n    {\n        _68 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _68 = _53;\n    }\n    if (_68)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_173",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_190",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 4,
                "offset": 0,
                "glsl_name": "fa_inst_base"
              }
            ]
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "glsl_binding_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 1
            }
          }
        ]
      }
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[192];\nuniform vec4 fa_inst_base[4];\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _213 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_213 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_213 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_213 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _120 = cross(model[1].xyz, model[2].xyz);\n    float _124 = (dot(model[0].xyz, _120) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_120 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _124, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _124), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _58 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _73;\n    if (!_58)\n    {\n        _73 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _73 = _58;\n    }\n    if (_73)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvoid main()\n{\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    fa_inst_begin();\n    mat4 param_2 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    VertexData param_8 = fa_vertex_data(param_2, param_3, param_4, param_5, param_6, param_7);\n    vertex(param_8);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_8.world_pos, 1.0);\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_178",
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
            "inst_name": "_222",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_302",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 4,
                "offset": 0,
                "glsl_name": "fa_inst_base"
              }
            ]
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "glsl_binding_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "glsl_binding_n": 1
            }
          }
        ]
      }
    }
  }
}
