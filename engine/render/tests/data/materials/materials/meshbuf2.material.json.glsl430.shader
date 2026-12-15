{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "1dbad4e820db6524126c578bd9cbe142b867dd5035582af2455d70aa941db19e",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _206 = (dot(model[0].xyz, _203) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _206, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _206), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _143 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _157;\n    if (!_143)\n    {\n        _157 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _157 = _143;\n    }\n    if (_157)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _74;\n    if (_66)\n    {\n        _74 = p.w > 0.0;\n    }\n    else\n    {\n        _74 = _66;\n    }\n    if (_74)\n    {\n        vec2 _88 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _89 = p;\n        float _92 = p.w;\n        float _103 = p.w;\n        vec2 _104 = (floor(((_89.xy / vec2(_92)) * _88) + vec2(0.5)) / _88) * _103;\n        p.x = _104.x;\n        p.y = _104.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _116;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _116 = uv * p.w;\n    }\n    else\n    {\n        _116 = uv;\n    }\n    return _116;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _289 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _385 = _289.uv;\n    VertexData param_6 = _289;\n    vertex(param_6);\n    _385 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _322 = fa_retro_snap(param_7);\n    vec2 param_8 = _385;\n    vec4 param_9 = _322;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _322;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4960[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_fs_params[60];\nuniform vec4 fa_shadows[30];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8108;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8108 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8108 = uv;\n    }\n    return _8108;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1626 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1633;\n    if (!_1626)\n    {\n        _1633 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1633 = _1626;\n    }\n    bool _1641;\n    if (!_1633)\n    {\n        _1641 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1641 = _1633;\n    }\n    bool _1648;\n    if (!_1641)\n    {\n        _1648 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1648 = _1641;\n    }\n    bool _1655;\n    if (!_1648)\n    {\n        _1655 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1655 = _1648;\n    }\n    if (_1655)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1665 = vec4(world_pos, 1.0);\n    float _1671 = dot(fa_mesh_fs_params[16], _1665);\n    if (!(_1671 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1693 = vec2(dot(fa_mesh_fs_params[14], _1665), dot(fa_mesh_fs_params[15], _1665)) / vec2(_1671);\n    int _1697 = int(fa_mesh_fs_params[18].x);\n    int _1701 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1701) + clamp(int(floor(((_1693.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1701 - 1)) * _1697)) + clamp(int(floor(((_1693.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1697 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1777 = fa_cluster_texel(param);\n    return ivec2(int(_1777.x), int(_1777.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6889 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6892 = fwidth(_6889);\n    bool _6895 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6902;\n    if (!_6895)\n    {\n        _6902 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6902 = _6895;\n    }\n    if (_6902)\n    {\n        fa_rt_slope = min(1.5 * _6892, 0.100000001490116119384765625 * _6889);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6918 = fa_cluster_lookup(param);\n    fa_cl_slot = _6918.x;\n    fa_cl_local = _6918.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8092 = fa_linear_to_srgb(param);\n        c = _8092;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8100 = fa_srgb_to_linear(param_1);\n            c = _8100;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _571;\n    if (i.front_facing)\n    {\n        _571 = i.world_normal;\n    }\n    else\n    {\n        _571 = -i.world_normal;\n    }\n    vec3 _595 = normalize(i.world_tangent.xyz - (_571 * dot(_571, i.world_tangent.xyz)));\n    vec3 _622 = normalize(((_595 * m.x) + ((cross(_571, _595) * i.world_tangent.w) * m.y)) + (_571 * m.z));\n    vec3 _625;\n    if (i.front_facing)\n    {\n        _625 = _622;\n    }\n    else\n    {\n        _625 = -_622;\n    }\n    return _625;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8240 = fa_tex_fix(param_2, param_3);\n    vec4 _11215 = base_t;\n    _11215.x = _8240.x;\n    _11215.y = _8240.y;\n    _11215.z = _8240.z;\n    base_t = _11215;\n    vec4 _8254 = (_11215 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10942 = i.world_normal;\n    vec2 _10965 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8289 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8289 * 2.0) - vec3(1.0);\n        bool _8296 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8303;\n        if (_8296)\n        {\n            _8303 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8303 = _8296;\n        }\n        if (_8303)\n        {\n            _10965 = m.xy;\n        }\n        else\n        {\n            vec3 _8312 = m;\n            vec2 _8314 = _8312.xy * fa_mesh_fs_params[6].x;\n            vec3 _11223 = _8312;\n            _11223.x = _8314.x;\n            _11223.y = _8314.y;\n            m = _11223;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11223;\n            _10942 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8344 = fa_tex_fix(param_12, param_13);\n    vec4 _11226 = mrt;\n    _11226.x = _8344.x;\n    _11226.y = _8344.y;\n    _11226.z = _8344.z;\n    mrt = _11226;\n    vec4 _8374 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8374.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8385 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8417 = fa_tex_fix(param_20, param_21);\n    float _10947 = fa_mesh_fs_params[20].x;\n    float _10948 = fa_mesh_fs_params[20].y;\n    float _10951 = fa_mesh_fs_params[20].z;\n    float _10950 = fa_mesh_fs_params[21].w;\n    float _10953 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10947 *= _8385.y;\n            _10948 *= _8385.z;\n            _10950 *= _8374.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10951 *= mrt.x;\n            _10953 *= mrt.w;\n        }\n    }\n    return Surface(_8254.xyz, _8254.w, _10942, clamp(fa_mesh_fs_params[5].x * _8344.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8344.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8385.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8417), _10947, _10948, fa_mesh_fs_params[21].xyz, _10950, _10951, fa_mesh_fs_params[20].w, _10953, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10965);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1857 = rect.zw - rect.xy;\n    vec2 _1861 = _1857 * atlas;\n    vec2 _1865 = ddx * _1861;\n    vec2 _1869 = ddy * _1861;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1857), clamp(0.5 * log2(max(max(dot(_1865, _1865), dot(_1869, _1869)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1902 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1909;\n    if (!_1902)\n    {\n        _1909 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1909 = _1902;\n    }\n    if (_1909)\n    {\n        return;\n    }\n    vec3 _1915 = dFdx(world_pos);\n    vec3 _1918 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1922 = fa_cluster_texel(param);\n    int _1926 = int(_1922.w);\n    if (_1926 < 1)\n    {\n        return;\n    }\n    int _1936 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1936;\n    vec4 _1940 = fa_light_texel(param_1);\n    vec2 _1943 = _1940.yz;\n    int _1947 = int(_1940.w);\n    int param_2 = _1936 + 1;\n    vec4 _1952 = fa_light_texel(param_2);\n    float _1953 = _1952.x;\n    int _1959 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1963 = int(_1922.z);\n    vec3 _2228;\n    for (int k = 0; k < _1926; k++)\n    {\n        int _1976 = _1963 + k;\n        int param_3 = _1947 + (_1976 >> 2);\n        int _1993 = (_1936 + 2) + (int(fa_light_texel(param_3)[_1976 & 3]) * 7);\n        int param_4 = _1993 + 6;\n        vec4 _1998 = fa_light_texel(param_4);\n        if (((int(_1998.w + 0.5) >> _1959) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1993;\n        vec4 _2013 = fa_light_texel(param_5);\n        int param_6 = _1993 + 1;\n        vec4 _2018 = fa_light_texel(param_6);\n        int param_7 = _1993 + 2;\n        vec4 _2023 = fa_light_texel(param_7);\n        vec3 _2026 = _2013.xyz;\n        float _2031 = dot(_2026, world_pos) + _2013.w;\n        vec3 _2033 = _2018.xyz;\n        float _2038 = dot(_2033, world_pos) + _2018.w;\n        vec3 _2040 = _2023.xyz;\n        float _2045 = dot(_2040, world_pos) + _2023.w;\n        bool _2050 = abs(_2031) > 0.5;\n        bool _2058;\n        if (!_2050)\n        {\n            _2058 = abs(_2038) > 0.5;\n        }\n        else\n        {\n            _2058 = _2050;\n        }\n        bool _2066;\n        if (!_2058)\n        {\n            _2066 = abs(_2045) > 0.5;\n        }\n        else\n        {\n            _2066 = _2058;\n        }\n        if (_2066)\n        {\n            continue;\n        }\n        float _2081 = clamp(dot(geo_normal, normalize(_2040)) * _1998.z, 0.0, 1.0);\n        if (_2081 <= 0.0)\n        {\n            continue;\n        }\n        float _2101 = (clamp((0.5 - abs(_2045)) * 10.0, 0.0, 1.0) * _2081) * _1998.x;\n        vec2 _2109 = vec2(_2031 + 0.5, 0.5 - _2038);\n        vec2 _2119 = vec2(dot(_2026, _1915), dot(_2033, _1915));\n        vec2 _2129 = vec2(dot(_2026, _1918), dot(_2033, _1918));\n        int param_8 = _1993 + 5;\n        vec4 _2134 = fa_light_texel(param_8);\n        int param_9 = _1993 + 3;\n        vec4 _2139 = fa_light_texel(param_9);\n        int param_10 = _1993 + 4;\n        vec4 _2144 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2134.xyz;\n        bool _2154 = _2139.z > _2139.x;\n        if (_2154)\n        {\n            vec4 param_11 = _2139;\n            vec2 param_12 = _2109;\n            vec2 param_13 = _1943;\n            vec2 param_14 = _2119;\n            vec2 param_15 = _2129;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1953 > 0.5) && (_1953 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2180 = fa_dc_to_linear(param_16);\n                vec4 _11042 = tx;\n                _11042.x = _2180.x;\n                _11042.y = _2180.y;\n                _11042.z = _2180.z;\n                tx = _11042;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2101 * tex_a) * _2134.w, 0.0, 1.0)));\n        if (_2144.z > _2144.x)\n        {\n            vec4 param_17 = _2144;\n            vec2 param_18 = _2109;\n            vec2 param_19 = _1943;\n            vec2 param_20 = _2119;\n            vec2 param_21 = _2129;\n            vec4 _2224 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1953 > 1.5)\n            {\n                vec3 param_22 = _2224.xyz;\n                vec3 _2234 = fa_dc_to_srgb(param_22);\n                _2228 = _2234;\n            }\n            else\n            {\n                _2228 = _2224.xyz;\n            }\n            vec3 _2243 = (_2228 * 2.0) - vec3(1.0);\n            vec2 _2248 = _2243.xy * _1998.y;\n            vec3 _2270 = (normalize(_2026) * _2248.x) + (normalize(_2033) * _2248.y);\n            vec3 _2273 = normalize(normal);\n            normal = normalize(mix(_2273, normalize((_2273 * max(_2243.z, 0.0500000007450580596923828125)) + (_2270 - (_2273 * dot(_2273, _2270)))), vec3(clamp(_2101 * (_2154 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8533 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8543 = _8533 + vec3(dot(_8533, _8533.yzx + vec3(33.3300018310546875)));\n    return fract((_8543.x + _8543.y) * _8543.z);\n}\n\nfloat fa_vnoise(vec2 p)\n{\n    vec2 _8557 = floor(p);\n    vec2 _8560 = fract(p);\n    vec2 _8568 = (_8560 * _8560) * (vec2(3.0) - (_8560 * 2.0));\n    vec2 param = _8557;\n    vec2 param_1 = _8557 + vec2(1.0, 0.0);\n    float _8577 = _8568.x;\n    vec2 param_2 = _8557 + vec2(0.0, 1.0);\n    vec2 param_3 = _8557 + vec2(1.0);\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8577), mix(fa_hash21(param_2), fa_hash21(param_3), _8577), _8568.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain)\n{\n    vec2 _8597 = xz * 3.0;\n    vec2 _8600 = floor(_8597);\n    vec2 param = _8600 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8618 = fract(_8597) - vec2(0.5);\n    vec2 param_1 = _8600 + vec2(3.0);\n    vec2 param_2 = _8600 + vec2(29.0);\n    vec2 _8636 = _8618 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8600 + vec2(17.0);\n    float _8648 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8651 = length(_8636);\n    float _8656 = _8651 - (_8648 * 0.3499999940395355224609375);\n    return (_8636 / vec2(max(_8651, 9.9999997473787516355514526367188e-05))) * (sin(_8656 * 70.0) * (((1.0 - _8648) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8656)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8618.x), abs(_8618.y)))));\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8695 = clamp(fa_mesh_fs_params[58].x, 0.0, 1.0);\n    float _8699 = clamp(fa_mesh_fs_params[58].y, 0.0, 1.0);\n    float _8703 = clamp(fa_mesh_fs_params[58].w, 0.0, 1.0);\n    if (((_8695 <= 0.0) && (_8699 <= 0.0)) && (_8703 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8718 = s.normal;\n    float _8722 = _8699 * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8718).y);\n    float _8725 = s.metallic;\n    float _8727 = 1.0 - clamp(_8725, 0.0, 1.0);\n    float _8731 = 1.0 - _8722;\n    float _8732 = _8695 * _8731;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8732) * _8727));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8732);\n    float _8755 = (0.300000011920928955078125 * _8732) * _8727;\n    if (_8755 > s.clearcoat)\n    {\n        s.clearcoat = _8755;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8768;\n    if (_8703 > 0.0)\n    {\n        _8768 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8768 = 0.0;\n    }\n    if (_8768 > 0.0)\n    {\n        vec2 param = fa_world_pos.xz * 0.4000000059604644775390625;\n        vec2 param_1 = (fa_world_pos.xz * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float _8814 = (smoothstep(0.0, 0.07999999821186065673828125, (_8703 * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param) * 0.64999997615814208984375) + (fa_vnoise(param_1) * 0.3499999940395355224609375))) * _8768) * _8731;\n        if (_8814 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8814));\n            float _8829 = clamp(fa_mesh_fs_params[59].x, 0.0, 1.0);\n            if (_8829 > 0.0)\n            {\n                vec2 param_2 = fa_world_pos.xz;\n                float param_3 = _8829;\n                vec2 _8839 = fa_ripples(param_2, param_3);\n                n += (vec3(_8839.x, 0.0, _8839.y) * _8814);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8814));\n            s.metallic *= (1.0 - _8814);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8814);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8814);\n            s.clearcoat = max(s.clearcoat, _8814);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8722 * 0.949999988079071044921875));\n    s.metallic *= _8731;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8722);\n    s.clearcoat *= _8731;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4885 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4893 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4896 = int(_4885);\n    int _4899 = int(_4893);\n    float _4909 = _4893 - float(_4899);\n    int _4964 = (_4896 * 9) + _4899;\n    int _4984 = ((_4896 + 1) * 9) + _4899;\n    return mix(mix(_4960[_4964], _4960[_4964 + 1], _4909), mix(_4960[_4984], _4960[_4984 + 1], _4909), _4885 - float(_4896));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10851 = false;\n    float _10852 = 1.0;\n    float _10853 = 1.0;\n    float _10854 = 1.0;\n    float _10855 = 0.0;\n    float _10856 = 0.0;\n    float _10857 = 0.0;\n    float _10858 = 0.0;\n    float _10860 = 1.0;\n    bool _10861 = false;\n    vec3 _10862 = vec3(0.0);\n    float _10863 = 1.0;\n    float _10864 = 1.0;\n    float _10865 = 1.0;\n    float _10866 = 0.0;\n    float _10867 = 0.0;\n    vec3 _10868 = vec3(1.0, 0.0, 0.0);\n    vec3 _10869 = vec3(0.0, 0.0, 1.0);\n    float _10870 = 1.0;\n    float _10871 = 1.0;\n    bool _10872 = false;\n    float _10873 = 0.0;\n    vec3 _10874 = vec3(1.0, 0.0, 0.0);\n    float _10875 = 0.0;\n    float _10876 = 0.0;\n    vec3 _10877 = vec3(1.0);\n    float _10878 = 0.0;\n    float _5044 = clamp(s.specular, 0.0, 1.0);\n    float _5048 = clamp(s.ior, 1.0, 3.0);\n    bool _5053 = (_5044 != 1.0) || (_5048 != 1.5);\n    bool _5062;\n    if (!_5053)\n    {\n        _5062 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5062 = _5053;\n    }\n    if (_5062)\n    {\n        float _5070 = (_5048 - 1.0) / (_5048 + 1.0);\n        f0 = mix(min(vec3(_5070 * _5070) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5044, s.albedo, vec3(metallic));\n        _10852 = mix(_5044, 1.0, metallic);\n        _10851 = true;\n    }\n    float _5097 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5097 > 0.0)\n    {\n        float _5105 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10855 = _5097;\n        _10856 = _5105;\n        float _5112 = _5105 * _5105;\n        _10857 = _5112;\n        _10858 = _5112 * _5112;\n        float _5124 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10860 = _5124;\n        _10853 = 1.0 - (_5097 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5124, 0.0, 1.0), 5.0))));\n        _10851 = true;\n    }\n    vec3 _5143 = max(s.sheen_color, vec3(0.0));\n    float _5152 = max(_5143.x, max(_5143.y, _5143.z));\n    if (_5152 > 0.0)\n    {\n        float _5160 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10861 = true;\n        _10862 = _5143;\n        _10863 = _5160;\n        _10864 = _5160 * _5160;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5160;\n        float _5177 = fa_sheen_albedo(param, param_1);\n        _10866 = _5177;\n        _10865 = 1.0 - min(_5152 * _5177, 1.0);\n        _10851 = true;\n    }\n    _10854 = _10853 * _10865;\n    float _5196 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5196 != 0.0)\n    {\n        vec3 _5211 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5211;\n        if (dot(_5211, _5211) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5223 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5223.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5223.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5223.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5227 = t;\n        vec3 _5228 = normalize(_5227);\n        t = _5228;\n        vec3 _5253 = normalize((_5228 * cos(s.anisotropy_rotation)) + ((cross(n, _5228) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10868 = _5253;\n        _10869 = cross(n, _5253);\n        float _5263 = roughness * roughness;\n        float _5269 = mix(_5263, 1.0, _5196 * _5196);\n        bool _5271 = _5196 > 0.0;\n        _10870 = _5271 ? _5269 : _5263;\n        _10871 = _5271 ? _5263 : _5269;\n        _10867 = _5196;\n        _10851 = true;\n    }\n    float _5288 = clamp(s.hair, 0.0, 1.0);\n    if (_5288 > 0.0)\n    {\n        vec3 _5303 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5303;\n        if (dot(_5303, _5303) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5314 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5314.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5314.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5314.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5318 = t_1;\n        vec3 _5319 = normalize(_5318);\n        t_1 = _5319;\n        vec3 _5328 = cross(n, _5319) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10874 = normalize((t_1 * s.hair_flow.x) + (_5328 * s.hair_flow.y));\n        }\n        else\n        {\n            _10874 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5328 * sin(s.anisotropy_rotation)));\n        }\n        _10872 = true;\n        _10873 = _5288;\n        _10875 = clamp(s.hair_shift, -1.0, 1.0);\n        _10876 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10877 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10878 = clamp(s.hair_wrap, 0.0, 1.0) * _5288;\n        _10851 = true;\n    }\n    return FaLayers(_10851, _10852, _10853, _10854, _10855, _10856, _10857, _10858, i.world_normal, _10860, _10861, _10862, _10863, _10864, _10865, _10866, _10867, _10868, _10869, _10870, _10871, _10872, _10873, _10874, _10875, _10876, _10877, _10878);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4040 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4040;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[58].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4696 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4701 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4696 > 0.0005000000237487256526947021484375)\n    {\n        if (_4701)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4696;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4696;\n        }\n    }\n    bool _4752 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4752)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4783 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4783)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4701 || _4752) || _4783)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4060 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4063 = _4060.x;\n    float _4065 = _4060.z;\n    vec2 e = vec2(_4063, _4065);\n    if (_4060.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4065)) * ((_4063 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4063)) * ((_4065 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8928 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8933 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8938 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8943 = fa_light_texel(param_3);\n    bool _8946 = _8943.z < 0.5;\n    bool _8954;\n    if (!_8946)\n    {\n        _8954 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8954 = _8946;\n    }\n    if (_8954)\n    {\n        return vec3(0.0);\n    }\n    float _8961 = max(_8928.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8964 = _8933.xyz;\n    vec3 _8968 = _8928.xyz;\n    vec3 _8972 = (fa_world_pos - _8968) / vec3(_8961);\n    vec3 _8981 = min(_8972 + vec3(0.5), (_8964 - vec3(0.5)) - _8972);\n    float _8990 = min(_8981.x, min(_8981.y, _8981.z));\n    if (!(_8990 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9005 = _8964 - vec3(1.0);\n    vec3 _9006 = clamp(_8972, vec3(0.0), _9005);\n    vec3 _9014 = min(floor(_9006), max(_8964 - vec3(2.0), vec3(0.0)));\n    vec3 _9018 = _9006 - _9014;\n    vec3 _9029 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8961));\n    int _9034 = int(_8938.y + 0.5);\n    float _9039 = 0.3257350027561187744140625 * n.y;\n    float _9043 = 0.3257350027561187744140625 * n.z;\n    float _9047 = 0.3257350027561187744140625 * n.x;\n    float _9054 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9061 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9070 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9077 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9090 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9097 = 8 + int(_8943.w);\n    float _9124;\n    float _9137;\n    float _9151;\n    for (int k = 0; k < _9097; k++)\n    {\n        float _9110 = float(k & 1);\n        float _9114 = float((k >> 1) & 1);\n        float _9118 = float((k >> 2) & 1);\n        if (_9110 > 0.5)\n        {\n            _9124 = _9018.x;\n        }\n        else\n        {\n            _9124 = 1.0 - _9018.x;\n        }\n        if (_9114 > 0.5)\n        {\n            _9137 = _9018.y;\n        }\n        else\n        {\n            _9137 = 1.0 - _9018.y;\n        }\n        if (_9118 > 0.5)\n        {\n            _9151 = _9018.z;\n        }\n        else\n        {\n            _9151 = 1.0 - _9018.z;\n        }\n        float _9161 = (_9124 * _9137) * _9151;\n        if (!(_9161 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9174 = min(_9014 + vec3(_9110, _9114, _9118), _9005);\n        int _9194 = int(((_8938.x + _9174.x) + (_8933.x * (_9174.y + (_8933.y * _9174.z)))) + 0.5);\n        vec2 _9209 = vec2(float(_9194 % _9034) * 10.0, 1024.0 + (float(_9194 / _9034) * 11.0));\n        vec2 param_4 = _9209 + vec2(9.5, 10.5);\n        vec4 _9217 = fa_gi_fetch(param_4);\n        bool _9220 = _9217.y < 0.5;\n        bool _9229;\n        if (!_9220)\n        {\n            _9229 = _9217.x > _8943.y;\n        }\n        else\n        {\n            _9229 = _9220;\n        }\n        if (_9229)\n        {\n            continue;\n        }\n        vec3 _9241 = _9029 - (_8968 + (_9174 * _8961));\n        float _9244 = length(_9241);\n        vec3 _9250 = _9241 / vec3(max(_9244, 9.9999997473787516355514526367188e-05));\n        float _9260 = max(9.9999997473787516355514526367188e-05, (dot(-_9250, n) + 1.0) * 0.5);\n        float w = _9161 * (_9260 * _9260);\n        vec3 param_5 = _9250;\n        vec2 param_6 = (_9209 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9279 = fa_gi_fetch(param_6);\n        float _9286 = _9244 / max(_8938.z, 9.9999997473787516355514526367188e-05);\n        float _9289 = _9279.x;\n        if (_9286 > _9289)\n        {\n            float _9302 = max(_9279.y - (_9289 * _9289), 0.0);\n            float _9307 = _9286 - _9289;\n            float _9316 = _9302 / max(_9302 + (_9307 * _9307), 9.9999999600419720025001879548654e-13);\n            w *= ((_9316 * _9316) * _9316);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9209 + vec2(0.5, 10.5);\n        vec2 param_8 = _9209 + vec2(1.5, 10.5);\n        vec2 param_9 = _9209 + vec2(2.5, 10.5);\n        vec2 param_10 = _9209 + vec2(3.5, 10.5);\n        vec2 param_11 = _9209 + vec2(4.5, 10.5);\n        vec2 param_12 = _9209 + vec2(5.5, 10.5);\n        vec2 param_13 = _9209 + vec2(6.5, 10.5);\n        vec2 param_14 = _9209 + vec2(7.5, 10.5);\n        vec2 param_15 = _9209 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9039)) + (fa_gi_fetch(param_9).xyz * _9043)) + (fa_gi_fetch(param_10).xyz * _9047)) + (fa_gi_fetch(param_11).xyz * _9054)) + (fa_gi_fetch(param_12).xyz * _9061)) + (fa_gi_fetch(param_13).xyz * _9070)) + (fa_gi_fetch(param_14).xyz * _9077)) + (fa_gi_fetch(param_15).xyz * _9090)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8990 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9440;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9440 = _8943.x;\n    }\n    else\n    {\n        _9440 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8938.w * _9440);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9464 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9469 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9474 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9474) && (k < 8); k++)\n    {\n        int param = _9469 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9464;\n        vec3 _9499 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9504 = param_3 * left;\n        acc += (_9499 * _9504);\n        left -= _9504;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9533 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9533;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9575 = vec4(fa_world_pos, 1.0);\n        vec2 _9594 = vec2(dot(fa_mesh_fs_params[26], _9575), dot(fa_mesh_fs_params[27], _9575)) / vec2(max(dot(fa_mesh_fs_params[28], _9575), 9.9999997473787516355514526367188e-05));\n        float _9603;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9603 = (_9594.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9603 = 0.5 - (_9594.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9594.x * 0.5) + 0.5, _9603) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6859;\n    if (fa_lm.z > 0.5)\n    {\n        _6859 = 0.0;\n    }\n    else\n    {\n        _6859 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6870 = _6859 < 1.0;\n    bool _6876;\n    if (_6870)\n    {\n        int param = li;\n        _6876 = fa_light_baked(param);\n    }\n    else\n    {\n        _6876 = _6870;\n    }\n    return _6876 ? _6859 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _875 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _888 = (c - (ru * hx)) - p;\n        vec3 _894 = ru * (2.0 * hx);\n        float _900 = max(dot(_894, _894), 9.9999999392252902907785028219223e-09);\n        float _904 = dot(_888, _894);\n        float t = clamp((-_904) / _900, 0.0, 1.0);\n        if (_875)\n        {\n            float _919 = dot(r, _894);\n            float _925 = _900 - (_919 * _919);\n            if (abs(_925) > (9.9999997473787516355514526367188e-06 * _900))\n            {\n                t = clamp(((dot(r, _888) * _919) - _904) / _925, 0.0, 1.0);\n            }\n        }\n        return (p + _888) + (_894 * t);\n    }\n    vec3 q = p;\n    float _957 = dot(r, axis);\n    bool _965;\n    if (_875)\n    {\n        _965 = abs(_957) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _965 = _875;\n    }\n    if (_965)\n    {\n        float _975 = dot(c - p, axis) / _957;\n        if (_975 > 0.0)\n        {\n            q = p + (r * _975);\n        }\n    }\n    vec3 _988 = q - c;\n    vec2 xy = vec2(dot(_988, ru), dot(_988, uu));\n    if (shape > 0.5)\n    {\n        float _1003 = length(xy);\n        if (_1003 > hx)\n        {\n            xy *= (hx / _1003);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _637 = abs(d);\n    float _639 = _637.x;\n    float _641 = _637.y;\n    bool _642 = _639 >= _641;\n    bool _650;\n    if (_642)\n    {\n        _650 = _639 >= _637.z;\n    }\n    else\n    {\n        _650 = _642;\n    }\n    int _651;\n    if (_650)\n    {\n        _651 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _665;\n        if (_641 >= _637.z)\n        {\n            _665 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _665 = (d.z > 0.0) ? 4 : 5;\n        }\n        _651 = _665;\n    }\n    return _651;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _795 = dot(d, right);\n    float _799 = dot(d, up);\n    float _810;\n    if (((_795 * _795) + (_799 * _799)) > 1.0000000133514319600180897396058e-10)\n    {\n        _810 = atan(_799, _795) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _810 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_810 - floor(_810)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1041 = fa_light_base(param);\n    bool _1045 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1041;\n    vec4 _1049 = fa_light_texel(param_1);\n    int param_2 = _1041 + 1;\n    vec4 _1054 = fa_light_texel(param_2);\n    float _1057 = _1054.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1069 = _1045 && (_1057 > 2.5);\n    fa_light_is_area = _1069;\n    bool _1071 = _1057 < 0.5;\n    vec3 l;\n    if (_1071)\n    {\n        l = normalize(_1049.xyz);\n        if (_1045)\n        {\n            int param_3 = _1041 + 6;\n            vec4 _1085 = fa_light_texel(param_3);\n            if (_1085.z > 0.5)\n            {\n                int param_4 = _1041 + 4;\n                vec4 _1095 = fa_light_texel(param_4);\n                int param_5 = _1041 + 5;\n                vec4 _1100 = fa_light_texel(param_5);\n                vec2 param_6 = _1085.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1095.xyz) * _1095.w, (-dot(world_pos, _1100.xyz)) * _1100.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1130 = _1049.xyz;\n        vec3 _1132 = _1130 - world_pos;\n        vec3 to_light = _1132;\n        float _1135 = length(_1132);\n        float reach = _1135;\n        bool front = true;\n        if (_1069)\n        {\n            int param_8 = _1041 + 7;\n            reach = max(_1135 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1041 + 4;\n            vec4 _1159 = fa_light_texel(param_9);\n            int param_10 = _1041 + 5;\n            vec4 _1164 = fa_light_texel(param_10);\n            int param_11 = _1041 + 6;\n            vec4 _1169 = fa_light_texel(param_11);\n            float _1170 = _1169.w;\n            int param_12 = _1041 + 2;\n            vec3 _1177 = normalize(fa_light_texel(param_12).xyz);\n            bool _1179 = _1170 > 1.5;\n            bool _1187;\n            if (!_1179)\n            {\n                _1187 = dot(_1177, to_light) < 0.0;\n            }\n            else\n            {\n                _1187 = _1179;\n            }\n            front = _1187;\n            vec3 r = vec3(0.0);\n            vec3 _1196 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1200 = dot(n, n) > 0.5;\n            bool _1208;\n            if (_1200)\n            {\n                _1208 = dot(_1196, _1196) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1208 = _1200;\n            }\n            if (_1208)\n            {\n                r = reflect(-normalize(_1196), normalize(n));\n            }\n            vec3 param_13 = _1130;\n            vec3 param_14 = _1177;\n            vec3 param_15 = _1159.xyz;\n            vec3 param_16 = _1164.xyz;\n            float param_17 = _1159.w;\n            float param_18 = _1164.w;\n            float param_19 = _1170;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1244 = length(to_light);\n        dist = _1244;\n        l = to_light / vec3(max(_1244, 9.9999997473787516355514526367188e-05));\n        float _1258 = reach / max(_1049.w, 0.001000000047497451305389404296875);\n        float _1264 = clamp(1.0 - (_1258 * _1258), 0.0, 1.0);\n        float _1266;\n        if (front)\n        {\n            _1266 = _1264 * _1264;\n        }\n        else\n        {\n            _1266 = 0.0;\n        }\n        atten = _1266;\n        bool _1277 = _1057 < 2.5;\n        if ((_1057 > 1.5) && _1277)\n        {\n            int param_22 = _1041 + 2;\n            vec4 _1285 = fa_light_texel(param_22);\n            float _1295 = _1285.w;\n            int param_23 = _1041 + 3;\n            vec4 _1300 = fa_light_texel(param_23);\n            float _1301 = _1300.x;\n            float cos_inner = _1301;\n            if (_1301 > 1.5)\n            {\n                cos_inner = mix(_1295, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1295, cos_inner, dot(-l, normalize(_1285.xyz)));\n        }\n        if (_1045 && (_1057 < 1.5))\n        {\n            int param_24 = _1041 + 6;\n            vec4 _1325 = fa_light_texel(param_24);\n            if (_1325.z > 0.5)\n            {\n                vec3 _1333 = -to_light;\n                int param_25 = _1041 + 4;\n                int param_26 = _1041 + 5;\n                vec3 _1347 = fa_light_texel(param_25).xyz;\n                vec3 _1351 = fa_light_texel(param_26).xyz;\n                vec3 _1360 = vec3(dot(_1333, _1347), dot(_1333, _1351), dot(_1333, cross(_1347, _1351)));\n                vec3 param_27 = _1360;\n                int _1364 = fa_cube_face(param_27);\n                int param_28 = _1364;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1391 = vec2(dot(_1360, cross(param_29, param_30)), dot(_1360, param_30)) / vec2(max(dot(_1360, param_29), 9.9999997473787516355514526367188e-05));\n                int _1395 = _1364 / 3;\n                vec2 param_31 = _1325.xy + (vec2(float(_1364 - (_1395 * 3)), float(_1395)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1391.x), 0.5 - (0.5 * _1391.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1041 + 7;\n            vec4 _1425 = fa_light_texel(param_33);\n            if (_1425.z > 0.5)\n            {\n                int param_34 = _1041 + 2;\n                int param_35 = _1041 + 4;\n                int param_36 = _1041 + 5;\n                vec2 param_37 = _1425.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1045 && _1277)\n            {\n                int param_42 = _1041 + 6;\n                vec4 _1472 = fa_light_texel(param_42);\n                int param_43 = _1041 + 7;\n                vec4 _1477 = fa_light_texel(param_43);\n                bool _1480 = _1472.z > 0.5;\n                bool _1487;\n                if (!_1480)\n                {\n                    _1487 = _1477.z > 0.5;\n                }\n                else\n                {\n                    _1487 = _1480;\n                }\n                if (_1487)\n                {\n                    int param_44 = _1041 + 2;\n                    vec4 _1494 = fa_light_texel(param_44);\n                    vec3 _1498 = normalize(_1494.xyz);\n                    int param_45 = _1041 + 4;\n                    vec4 _1503 = fa_light_texel(param_45);\n                    int param_46 = _1041 + 5;\n                    vec4 _1508 = fa_light_texel(param_46);\n                    if (_1480)\n                    {\n                        vec3 _1516 = -to_light;\n                        float _1523 = _1494.w;\n                        float _1539 = 0.5 / max(dot(_1516, _1498) * (sqrt(max(1.0 - (_1523 * _1523), 0.0)) / max(_1523, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1472.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1516, _1503.xyz) * _1539), 0.5 - (dot(_1516, _1508.xyz) * _1539));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1477.z > 0.5)\n                    {\n                        vec2 param_49 = _1477.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1498;\n                        vec3 param_52 = _1503.xyz;\n                        vec3 param_53 = _1508.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10839 = _1054.xyz * atten;\n    if (_1045)\n    {\n        _10839 *= fa_light_tint;\n    }\n    int _1608;\n    if (_1071)\n    {\n        _1608 = 0;\n    }\n    else\n    {\n        _1608 = ((_1057 > 1.5) && (_1057 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10839, atten, 1.0, dist, _1608);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2340;\n    if (i == 0)\n    {\n        _2340 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2356;\n        if (i == 1)\n        {\n            _2356 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2364;\n            if (i == 2)\n            {\n                _2364 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2364 = fa_shadows[24].w;\n            }\n            _2356 = _2364;\n        }\n        _2340 = _2356;\n    }\n    return _2340;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2397 = fa_shadow_depth(param, param_1);\n    float _2401;\n    if (conv.x < 0.5)\n    {\n        _2401 = _2397;\n    }\n    else\n    {\n        _2401 = (conv.y * conv.z) / (conv.z - (_2397 * (conv.z - conv.y)));\n    }\n    return _2401;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2447 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2453 = vec2(cos(_2447), sin(_2447));\n    vec2 dir = _2453;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2462;\n        if (k < 0.0)\n        {\n            _2462 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2462 = k;\n        }\n        float _2481 = clamp((_2462 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2500 = sqrt((float(i) + 0.5) * 0.0625) * _2481;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2500));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2514 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2514 < (zr - (_2500 * plane)))\n            {\n                sum += _2514;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2542 = sum / cnt;\n        float _2552;\n        if (k < 0.0)\n        {\n            _2552 = (-k) / max(_2542, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2552 = k;\n        }\n        radius = clamp(((max(zr - _2542, 0.0) * unit) * _2552) / texel_m, 1.5, 16.0);\n        dir = _2453;\n    }\n    float lit = 0.0;\n    int _2578 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2578; i_1++)\n    {\n        float _2597 = sqrt((float(i_1) + 0.5) / float(_2578)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2597));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2597 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2578);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2643 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2648 = clamp(dot(n, l), 0.0, 1.0);\n    float _2654 = sqrt(1.0 - (_2648 * _2648));\n    float _2662 = min(_2654 / max(_2648, 0.20000000298023223876953125), 4.0);\n    float _2667;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2667 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2667 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2692 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2667 * _2654)), 1.0);\n    float _2699 = _2692.x;\n    bool _2702 = _2699 < fa_shadows[ci * 1 + 16].x;\n    bool _2711;\n    if (!_2702)\n    {\n        _2711 = _2699 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2711 = _2702;\n    }\n    bool _2720;\n    if (!_2711)\n    {\n        _2720 = _2692.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2720 = _2711;\n    }\n    bool _2729;\n    if (!_2720)\n    {\n        _2729 = _2692.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2729 = _2720;\n    }\n    bool _2736;\n    if (!_2729)\n    {\n        _2736 = _2692.z > 1.0;\n    }\n    else\n    {\n        _2736 = _2729;\n    }\n    if (_2736)\n    {\n        return -1.0;\n    }\n    float _2744;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2744 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2744 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2692.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2692.z - ((_2744 * (1.0 + (0.5 * _2662))) / _2643);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2643;\n    float param_5 = _2643 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2662, 3.0)) * 0.5) / _2643;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3122 = int(fa_shadows[25].x + 0.5);\n    if (_3122 < 1)\n    {\n        return 1.0;\n    }\n    float _3137 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3122 - 1;\n    if (_3137 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3149 = _3122 > 1;\n    bool _3156;\n    if (_3149)\n    {\n        _3156 = _3137 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3156 = _3149;\n    }\n    if (_3156)\n    {\n        ci = 1;\n    }\n    bool _3160 = _3122 > 2;\n    bool _3167;\n    if (_3160)\n    {\n        _3167 = _3137 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3167 = _3160;\n    }\n    if (_3167)\n    {\n        ci = 2;\n    }\n    bool _3171 = _3122 > 3;\n    bool _3178;\n    if (_3171)\n    {\n        _3178 = _3137 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3178 = _3171;\n    }\n    if (_3178)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3189 = min(_3122, 4);\n    float _3230;\n    for (int c = ci; c < _3189; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3209 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3209;\n            break;\n        }\n        if (_3209 < 0.0)\n        {\n            continue;\n        }\n        s = _3209;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3230 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3230 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3249 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3230, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3137 - (fa_shadow_split_at(param_7) - _3249)) / _3249, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3281;\n        if ((ci + 1) < _3122)\n        {\n            _3281 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3281 = 1.0;\n        }\n        s = mix(s, _3281, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3389 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3395;\n    if (_3389)\n    {\n        _3395 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3395 = _3389;\n    }\n    if (_3395)\n    {\n        float _3409 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3417 = vec4(fa_world_pos, 1.0);\n        float _3423 = dot(fa_mesh_fs_params[28], _3417);\n        if (_3423 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3442 = vec2(dot(fa_mesh_fs_params[26], _3417), dot(fa_mesh_fs_params[27], _3417)) / vec2(_3423);\n            float _3447 = (_3442.x * 0.5) + 0.5;\n            float _3451;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3451 = (_3442.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3451 = 0.5 - (_3442.y * 0.5);\n            }\n            bool _3467 = _3447 >= 0.0;\n            bool _3473;\n            if (_3467)\n            {\n                _3473 = _3447 < 1.0;\n            }\n            else\n            {\n                _3473 = _3467;\n            }\n            bool _3479;\n            if (_3473)\n            {\n                _3479 = _3451 >= 0.0;\n            }\n            else\n            {\n                _3479 = _3473;\n            }\n            bool _3485;\n            if (_3479)\n            {\n                _3485 = _3451 < 1.0;\n            }\n            else\n            {\n                _3485 = _3479;\n            }\n            if (_3485)\n            {\n                vec4 _3510 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3447, _3451) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3513 = _3510.w > 0.5;\n                bool _3529;\n                if (_3513)\n                {\n                    _3529 = abs(_3409 - _3510.x) <= (((0.00200000009499490261077880859375 * _3409) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3529 = _3513;\n                }\n                if (_3529)\n                {\n                    rt_hit = true;\n                    rt_vis = _3510.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3536 = !rt_hit;\n    bool _3543;\n    if (!_3536)\n    {\n        _3543 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3543 = _3536;\n    }\n    if (_3543)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3559;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3559 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3559 = rt_vis;\n        }\n        return _3559;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3582 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3585 = _3582.w > 0.5;\n    bool _3595;\n    if (_3585)\n    {\n        _3595 = abs(d - _3582.x) <= tol;\n    }\n    else\n    {\n        _3595 = _3585;\n    }\n    if (_3595)\n    {\n        best = min(best, mod(floor(_3582.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2802 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2809;\n    if (!_2802)\n    {\n        _2809 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2809 = _2802;\n    }\n    if (_2809)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2822 = fa_light_texel(param);\n    float _2823 = _2822.x;\n    if (_2823 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2832 = int(_2823 + 0.5);\n    int param_1 = _2832;\n    vec4 _2836 = fa_light_texel(param_1);\n    int param_2 = _2832 + 1;\n    vec4 _2841 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2844 = _2836.y;\n    if (_2844 > 0.0)\n    {\n        float _2861 = 1.0 - smoothstep(0.75 * _2844, _2844, length(world - fa_shadows[27].xyz));\n        fade = _2861;\n        if (_2861 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2836.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2885 = (_2832 + 2) + (face * 6);\n    int param_4 = _2885;\n    int param_5 = _2885 + 1;\n    int param_6 = _2885 + 3;\n    vec4 _2899 = fa_light_texel(param_6);\n    int param_7 = _2885 + 4;\n    vec4 _2904 = fa_light_texel(param_7);\n    int param_8 = _2885 + 5;\n    vec4 _2909 = fa_light_texel(param_8);\n    float _2921 = _2909.x * max(dot(_2899, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2926 = clamp(dot(n, l), 0.0, 1.0);\n    float _2949 = clamp(dot(n, _2899.xyz), -1.0, 1.0);\n    float _2968 = min(sqrt(1.0 - (_2949 * _2949)) / max(abs(dot(n, world - lpos)) / max(dot(_2899, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2971 = _2841.y;\n    float _2973;\n    if (_2971 > 0.0)\n    {\n        _2973 = _2971;\n    }\n    else\n    {\n        _2973 = 1.5 * _2921;\n    }\n    vec4 _2993 = vec4(world + (n * (_2973 * sqrt(1.0 - (_2926 * _2926)))), 1.0);\n    float _2997 = dot(_2899, _2993);\n    float _3000 = _2909.y;\n    if (_2997 < _3000)\n    {\n        return 1.0;\n    }\n    vec2 _3015 = vec2(dot(fa_light_texel(param_4), _2993), dot(fa_light_texel(param_5), _2993)) / vec2(_2997);\n    float _3017 = _3015.x;\n    bool _3020 = _3017 < _2904.x;\n    bool _3029;\n    if (!_3020)\n    {\n        _3029 = _3017 > _2904.z;\n    }\n    else\n    {\n        _3029 = _3020;\n    }\n    bool _3038;\n    if (!_3029)\n    {\n        _3038 = _3015.y < _2904.y;\n    }\n    else\n    {\n        _3038 = _3029;\n    }\n    bool _3047;\n    if (!_3038)\n    {\n        _3047 = _3015.y > _2904.w;\n    }\n    else\n    {\n        _3047 = _3038;\n    }\n    if (_3047)\n    {\n        return 1.0;\n    }\n    float _3053 = _2841.x;\n    float _3055;\n    if (_3053 > 0.0)\n    {\n        _3055 = _3053;\n    }\n    else\n    {\n        _3055 = 1.5 * _2921;\n    }\n    vec2 param_9 = _3015;\n    vec4 param_10 = _2904;\n    float param_11 = _2997 - (_3055 * (1.0 + (0.5 * _2968)));\n    float param_12 = _2921;\n    float param_13 = 1.0;\n    float param_14 = _2909.z * 0.25;\n    float param_15 = (_2921 * min(_2968, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3000, _2909.z);\n    int param_17 = int(_2836.z + 0.5);\n    float param_18 = _2836.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3615 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3621;\n    if (_3615)\n    {\n        _3621 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3621 = _3615;\n    }\n    bool _3627;\n    if (_3621)\n    {\n        _3627 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3627 = _3621;\n    }\n    if (_3627)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3639 = fa_light_texel(param);\n        float _3640 = _3639.z;\n        if (_3640 > 0.5)\n        {\n            traced = true;\n            float _3653 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3659 = ((0.00200000009499490261077880859375 * _3653) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3665 = vec4(world, 1.0);\n            float _3670 = dot(fa_mesh_fs_params[28], _3665);\n            if (_3670 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3687 = vec2(dot(fa_mesh_fs_params[26], _3665), dot(fa_mesh_fs_params[27], _3665)) / vec2(_3670);\n                float _3692 = (_3687.x * 0.5) + 0.5;\n                float _3696;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3696 = (_3687.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3696 = 0.5 - (_3687.y * 0.5);\n                }\n                bool _3712 = _3692 >= 0.0;\n                bool _3718;\n                if (_3712)\n                {\n                    _3718 = _3692 < 1.0;\n                }\n                else\n                {\n                    _3718 = _3712;\n                }\n                bool _3724;\n                if (_3718)\n                {\n                    _3724 = _3696 >= 0.0;\n                }\n                else\n                {\n                    _3724 = _3718;\n                }\n                bool _3730;\n                if (_3724)\n                {\n                    _3730 = _3696 < 1.0;\n                }\n                else\n                {\n                    _3730 = _3724;\n                }\n                if (_3730)\n                {\n                    ivec2 _3737 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3748 = clamp(ivec2(vec2(_3692, _3696) * fa_mesh_fs_params[24].zw), ivec2(0), _3737 - ivec2(1));\n                    float _3752;\n                    if (_3640 < 1.5)\n                    {\n                        _3752 = 1.0;\n                    }\n                    else\n                    {\n                        _3752 = (_3640 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3767 = texelFetch(fa_screen_tex_fa_shadow_smp, _3748, 0);\n                    bool _3770 = _3767.w > 0.5;\n                    bool _3780;\n                    if (_3770)\n                    {\n                        _3780 = abs(_3653 - _3767.x) <= _3659;\n                    }\n                    else\n                    {\n                        _3780 = _3770;\n                    }\n                    if (_3780)\n                    {\n                        best = mod(floor(_3767.z / _3752), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3748 + ivec2(-1);\n                        ivec2 param_2 = _3737;\n                        float param_3 = _3653;\n                        float param_4 = _3659;\n                        float param_5 = _3752;\n                        float param_6 = best;\n                        float _3806 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3806;\n                        ivec2 param_7 = _3748 + ivec2(0, -1);\n                        ivec2 param_8 = _3737;\n                        float param_9 = _3653;\n                        float param_10 = _3659;\n                        float param_11 = _3752;\n                        float param_12 = _3806;\n                        float _3821 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3821;\n                        ivec2 param_13 = _3748 + ivec2(1, -1);\n                        ivec2 param_14 = _3737;\n                        float param_15 = _3653;\n                        float param_16 = _3659;\n                        float param_17 = _3752;\n                        float param_18 = _3821;\n                        float _3836 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3836;\n                        ivec2 param_19 = _3748 + ivec2(-1, 0);\n                        ivec2 param_20 = _3737;\n                        float param_21 = _3653;\n                        float param_22 = _3659;\n                        float param_23 = _3752;\n                        float param_24 = _3836;\n                        float _3851 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3851;\n                        ivec2 param_25 = _3748 + ivec2(1, 0);\n                        ivec2 param_26 = _3737;\n                        float param_27 = _3653;\n                        float param_28 = _3659;\n                        float param_29 = _3752;\n                        float param_30 = _3851;\n                        float _3866 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3866;\n                        ivec2 param_31 = _3748 + ivec2(-1, 1);\n                        ivec2 param_32 = _3737;\n                        float param_33 = _3653;\n                        float param_34 = _3659;\n                        float param_35 = _3752;\n                        float param_36 = _3866;\n                        float _3881 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3881;\n                        ivec2 param_37 = _3748 + ivec2(0, 1);\n                        ivec2 param_38 = _3737;\n                        float param_39 = _3653;\n                        float param_40 = _3659;\n                        float param_41 = _3752;\n                        float param_42 = _3881;\n                        float _3896 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3896;\n                        ivec2 param_43 = _3748 + ivec2(1);\n                        ivec2 param_44 = _3737;\n                        float param_45 = _3653;\n                        float param_46 = _3659;\n                        float param_47 = _3752;\n                        float param_48 = _3896;\n                        float _3911 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3911;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3914 = !traced;\n    bool _3921;\n    if (!_3914)\n    {\n        _3921 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3921 = _3914;\n    }\n    if (_3921)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6073 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6080;\n    if (!_6073)\n    {\n        _6080 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6080 = _6073;\n    }\n    if (_6080)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6093 = fa_light_texel(param);\n    float _6094 = _6093.y;\n    float len = _6094;\n    if (_6094 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6106 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6115 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6106);\n    if (_6115 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6121 = len;\n    float _6124 = min(_6121, 0.89999997615814208984375 * dist);\n    len = _6124;\n    float _6129 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6106);\n    float _6134 = _6129 + (0.5 * _6124);\n    vec3 _6140 = world + (gn * _6129);\n    float _6142 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6203;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6157 = (float(k) + _6142) * 0.083333335816860198974609375;\n        vec3 _6165 = _6140 + (l * (_6157 * len));\n        vec4 _6171 = vec4(_6165, 1.0);\n        float _6176 = dot(fa_mesh_fs_params[28], _6171);\n        if (_6176 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6194 = vec2(dot(fa_mesh_fs_params[26], _6171), dot(fa_mesh_fs_params[27], _6171)) / vec2(_6176);\n        float _6198 = _6194.x * 0.5;\n        float _6199 = _6198 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6203 = (_6194.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6203 = 0.5 - (_6194.y * 0.5);\n        }\n        bool _6219 = _6199 < 0.0;\n        bool _6226;\n        if (!_6219)\n        {\n            _6226 = _6199 >= 1.0;\n        }\n        else\n        {\n            _6226 = _6219;\n        }\n        bool _6233;\n        if (!_6226)\n        {\n            _6233 = _6203 < 0.0;\n        }\n        else\n        {\n            _6233 = _6226;\n        }\n        bool _6240;\n        if (!_6233)\n        {\n            _6240 = _6203 >= 1.0;\n        }\n        else\n        {\n            _6240 = _6233;\n        }\n        if (_6240)\n        {\n            break;\n        }\n        vec4 _6264 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6199, _6203) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6264.w < 0.5)\n        {\n            continue;\n        }\n        float _6282 = (dot(fa_mesh_fs_params[29].xyz, _6165) + fa_mesh_fs_params[29].w) - _6264.x;\n        if ((_6282 > _6129) && (_6282 < _6134))\n        {\n            occ = max(occ, (1.0 - (_6157 * _6157)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6199, 0.5 - _6198), min(_6203, 1.0 - _6203))));\n        }\n    }\n    return 1.0 - (occ * _6115);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6944 = fa_baked_keep(param);\n    if (_6944 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6970 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10922 = _6970.color;\n    float _10923 = _6970.attenuation;\n    float _10924 = _6970.shadow;\n    bool _6973 = _6970.type == 0;\n    if (_6973 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6970.direction;\n        float _6984 = fa_shadow_factor(param_5, param_6);\n        _10924 = _6984;\n        _10922 *= _6984;\n    }\n    else\n    {\n        bool _6995 = _6970.type != 0;\n        bool _7001;\n        if (_6995)\n        {\n            _7001 = _10923 > 0.0;\n        }\n        else\n        {\n            _7001 = _6995;\n        }\n        if (_7001)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6970.direction;\n            float _7020 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10924 = _7020;\n            _10922 *= _7020;\n        }\n    }\n    bool _7030 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7036;\n    if (_7030)\n    {\n        _7036 = _10923 > 0.0;\n    }\n    else\n    {\n        _7036 = _7030;\n    }\n    if (_7036)\n    {\n        float _7043;\n        if (_6973)\n        {\n            _7043 = 1000000000.0;\n        }\n        else\n        {\n            _7043 = _6970._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6970.direction;\n        float param_18 = _7043;\n        float _7061 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10924 *= _7061;\n        _10922 *= _7061;\n    }\n    float _7074 = _10923;\n    float _7075 = _7074 * _6944;\n    _10923 = _7075;\n    vec3 _7079 = _10922;\n    vec3 _7080 = _7079 * _6944;\n    _10922 = _7080;\n    return LightSample(_6970.direction, _7080, _7075, _10924, _6970._distance, _6970.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7114 = v - (n * dot(v, n));\n    vec3 t = _7114;\n    float _7118 = dot(_7114, _7114);\n    float l2 = _7118;\n    if (_7118 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7128;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7128 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7128 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7128;\n        l2 = dot(_7128, _7128);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7515;\n    if ((j == 0) || (j == 7))\n    {\n        _7515 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7525;\n        if ((j == 3) || (j == 4))\n        {\n            _7525 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7525 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7515 = _7525;\n    }\n    float _7546;\n    if ((j == 1) || (j == 2))\n    {\n        _7546 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7555;\n        if ((j == 5) || (j == 6))\n        {\n            _7555 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7555 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7546 = _7555;\n    }\n    return (pc + (ex * _7515)) + (ey * _7546);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7163 = dot(a, a);\n    float _7167 = dot(b, b);\n    if ((_7163 < 1.0000000195414813782625560981111e-24) || (_7167 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7181 = a * inversesqrt(_7163);\n    vec3 _7186 = b * inversesqrt(_7167);\n    float _7190 = dot(_7181, _7186);\n    float _7193 = abs(_7190);\n    float g = (((((((((((0.0416471660137176513671875 * _7193) - 0.1924748718738555908203125) * _7193) + 0.4179156124591827392578125) * _7193) - 0.616057217121124267578125) * _7193) + 0.777722418308258056640625) * _7193) - 0.999542415142059326171875) * _7193) + 1.570791721343994140625;\n    if (_7190 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7190 * _7190), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7181, _7186) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7250 = a.z > 0.0;\n    bool _7254 = b.z > 0.0;\n    if (_7250 && _7254)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7250 != _7254)\n        {\n            vec3 _7289 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7289.z = 0.0;\n            if (_7250)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7289;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7289;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7289;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7289;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7338 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7364 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7390 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7416 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7338;\n    vec3 param_1 = _7364;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7364;\n    vec3 param_7 = _7390;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7390;\n    vec3 param_13 = _7416;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7416;\n    vec3 param_19 = _7338;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7584 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7602;\n    for (int k = 0; k < (2 * _7584); k++)\n    {\n        bool _7599 = k >= _7584;\n        if (_7599)\n        {\n            _7602 = k - _7584;\n        }\n        else\n        {\n            _7602 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7584 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7648 = 2 * _7602;\n            int param_4 = _7648 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7648 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7648 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7685 = bvec4(_7599);\n        vec4 param_16 = vec4(_7685.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7685.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7685.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7685.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7696 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7599)\n        {\n            vec2 _11192 = sum;\n            _11192.y = _11192.y + _7696;\n            sum = _11192;\n        }\n        else\n        {\n            vec2 _11195 = sum;\n            _11195.x = _11195.x + _7696;\n            sum = _11195;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7720 = fa_light_base(param);\n    int param_1 = _7720;\n    int param_2 = _7720 + 1;\n    int param_3 = _7720 + 2;\n    int param_4 = _7720 + 4;\n    vec4 _7742 = fa_light_texel(param_4);\n    int param_5 = _7720 + 5;\n    vec4 _7747 = fa_light_texel(param_5);\n    int param_6 = _7720 + 6;\n    vec4 _7752 = fa_light_texel(param_6);\n    float _7753 = _7752.w;\n    vec3 _7758 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7760 = _7753 < 1.5;\n    bool _7767;\n    if (_7760)\n    {\n        _7767 = dot(normalize(fa_light_texel(param_3).xyz), _7758) >= 0.0;\n    }\n    else\n    {\n        _7767 = _7760;\n    }\n    if (_7767)\n    {\n        return vec3(0.0);\n    }\n    bool _7776 = (_7753 > 0.5) && _7760;\n    float _7780 = _7776 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7783 = _7742.xyz;\n    float _7785 = _7742.w;\n    vec3 _7791 = _7747.xyz;\n    float _7793 = _7747.w;\n    vec3 up = _7791 * (_7793 * _7780);\n    float _7799;\n    if (_7776)\n    {\n        _7799 = (3.1415927410125732421875 * _7785) * _7785;\n    }\n    else\n    {\n        _7799 = (4.0 * _7785) * _7793;\n    }\n    if (_7753 > 1.5)\n    {\n        vec3 _7825 = cross(_7783, -_7758);\n        vec3 perp = _7825;\n        float _7829 = dot(_7825, _7825);\n        vec3 _7832;\n        if (_7829 > 1.0000000133514319600180897396058e-10)\n        {\n            _7832 = perp * inversesqrt(_7829);\n        }\n        else\n        {\n            _7832 = _7791;\n        }\n        perp = _7832;\n        up = _7832 * _7793;\n    }\n    float _7853 = max(_7799, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7863 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7863;\n    vec3 param_10 = n;\n    vec3 param_11 = _7758;\n    vec3 param_12 = _7863;\n    vec3 param_13 = n;\n    vec3 param_14 = _7783 * (_7785 * _7780);\n    vec3 param_15 = _7863;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7894 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7894;\n    vec2 param_21 = _7894 + vec2(64.0, 0.0);\n    vec4 _7904 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7753;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7916 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7916.x) + (((f0 * _7904.x) + ((vec3(f90) - f0) * _7904.y)) * _7916.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7758, _7758)) + _7853) / _7853) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5684 = 1.0 / alpha;\n    return ((2.0 + _5684) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5684)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5719 = max(dot(L.nc, l), 0.0);\n    float _5725 = max(dot(L.nc, h), 0.0);\n    float _5734 = ((_5725 * _5725) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5734) * _5734)) * (0.5 / max(mix((2.0 * _5719) * L.coat_ndv, _5719 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5719)) * _5719;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7953;\n    if (L.sheen_on)\n    {\n        _7953 = L.sheen_scale;\n    }\n    else\n    {\n        _7953 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7953);\n    vec3 _7966 = normalize(l + v);\n    int param = li;\n    vec3 _7977 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7986 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7966), 0.0);\n        float param_3 = _7986;\n        float param_4 = ndv;\n        result += ((L.sheen * _7977) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7986)) * _7986) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7966;\n        float param_8 = max(dot(v, _7966), 0.0);\n        result += (_7977 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5587 = tdh / at;\n    float _5591 = bdh / ab;\n    float _5603 = ((_5587 * _5587) + (_5591 * _5591)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5603) * _5603);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5787 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5791 = max(_5787 * 0.25, 1.0);\n    float _5813 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5817 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5813) * pow(sqrt(max(1.0 - (_5813 * _5813), 0.0)), _5787)) * (_5787 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5817) * pow(sqrt(max(1.0 - (_5817 * _5817), 0.0)), _5791)) * (_5791 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5864 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5877 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5943 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5943) * _5943);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5877 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5864);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5877;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5877 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5864, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5864));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4849 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4852 = _4849.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4852 * _4852, exp2((-9.27999973297119140625) * ndv)) * _4852) + _4849.y)) + _4849.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4280 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4287 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4294 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4300 = dot(bx.xyz, d);\n    float _4304 = dot(by.xyz, d);\n    float _4308 = dot(bz.xyz, d);\n    float _4314;\n    if (_4300 > 9.9999999747524270787835121154785e-07)\n    {\n        _4314 = (1.0 - _4280) / _4300;\n    }\n    else\n    {\n        float _4328;\n        if (_4300 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4328 = ((-1.0) - _4280) / _4300;\n        }\n        else\n        {\n            _4328 = 1000000015047466219876688855040.0;\n        }\n        _4314 = _4328;\n    }\n    float tx = _4314;\n    float _4345;\n    if (_4304 > 9.9999999747524270787835121154785e-07)\n    {\n        _4345 = (1.0 - _4287) / _4304;\n    }\n    else\n    {\n        float _4358;\n        if (_4304 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4358 = ((-1.0) - _4287) / _4304;\n        }\n        else\n        {\n            _4358 = 1000000015047466219876688855040.0;\n        }\n        _4345 = _4358;\n    }\n    float ty = _4345;\n    float _4374;\n    if (_4308 > 9.9999999747524270787835121154785e-07)\n    {\n        _4374 = (1.0 - _4294) / _4308;\n    }\n    else\n    {\n        float _4387;\n        if (_4308 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4387 = ((-1.0) - _4294) / _4308;\n        }\n        else\n        {\n            _4387 = 1000000015047466219876688855040.0;\n        }\n        _4374 = _4387;\n    }\n    float _4399 = tx;\n    float _4402 = (_4399 > 0.0) ? _4399 : 1000000015047466219876688855040.0;\n    tx = _4402;\n    float _4403 = ty;\n    float _4406 = (_4403 > 0.0) ? _4403 : 1000000015047466219876688855040.0;\n    ty = _4406;\n    float _4416 = min(_4402, min(_4406, (_4374 > 0.0) ? _4374 : 1000000015047466219876688855040.0));\n    if (_4416 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4432 = (fa_world_pos + (d * _4416)) - posw.xyz;\n    vec3 _4437;\n    if (dot(_4432, _4432) > 1.0000000133514319600180897396058e-10)\n    {\n        _4437 = normalize(_4432);\n    }\n    else\n    {\n        _4437 = d;\n    }\n    return _4437;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4112;\n    if (lv == 0)\n    {\n        _4112 = 0.0;\n    }\n    else\n    {\n        _4112 = res + 2.0;\n    }\n    float _4122;\n    if (lv == 0)\n    {\n        _4122 = 0.0;\n    }\n    else\n    {\n        _4122 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4112, _4122)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4168;\n    if (res > 64.5)\n    {\n        _4168 = 5.0;\n    }\n    else\n    {\n        _4168 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4183 = clamp(rough, 0.0, 1.0) * (_4168 - 1.0);\n    int _4190 = int(min(floor(_4183), _4168 - 2.0));\n    float _4195 = _4183 - float(_4190);\n    vec3 param = d;\n    vec2 _4199 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4190;\n    vec2 param_4 = _4199;\n    vec3 _4209 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4195 < 0.00200000009499490261077880859375)\n    {\n        return _4209;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4190 + 1;\n    vec2 param_8 = _4199;\n    return mix(_4209, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4195));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4463 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4467 = _4463 > 0.0005000000237487256526947021484375;\n    bool _4474;\n    if (_4467)\n    {\n        _4474 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4474 = _4467;\n    }\n    if (_4474)\n    {\n        float _4480 = rough * rough;\n        float _4511 = 0.60000002384185791015625 * _4480;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4480)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4511, 0.0500000007450580596923828125 + _4511, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4480 * 0.60000002384185791015625)) * _4463;\n    }\n    vec4 _4575;\n    vec4 _4596;\n    vec4 _4610;\n    vec4 _4624;\n    vec4 _4638;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4463;\n        bool _4565;\n        if (_4467)\n        {\n            _4565 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4565 = _4467;\n        }\n        bool run = _4565;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4575 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4575 = fa_mesh_fs_params[47];\n            }\n            origin = _4575.xy;\n            res = _4575.z;\n            wgt = _4575.w;\n            run = _4575.w > 0.0;\n            if (t == 1)\n            {\n                _4596 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4596 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4610 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4610 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4624 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4624 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4638 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4638 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4596;\n                vec4 param_2 = _4610;\n                vec4 param_3 = _4624;\n                vec4 param_4 = _4638;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5407 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5407, _5407) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5407), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5435;\n            if (L.aniso >= 0.0)\n            {\n                _5435 = L.b;\n            }\n            else\n            {\n                _5435 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5435, v), _5435), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5466 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5466.x) + (vec3(L.f90) * _5466.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5536 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5536.x) + _5536.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6386 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6390 = fa_xm_origin(param_1);\n    vec2 _6396 = (uv * _6386) - vec2(0.5);\n    vec2 _6399 = fract(_6396);\n    vec2 _6402 = floor(_6396);\n    vec2 param_2 = _6386;\n    vec2 param_3 = _6390;\n    vec2 param_4 = _6402;\n    vec2 param_5 = _6386;\n    vec2 param_6 = _6390;\n    vec2 param_7 = _6402 + vec2(1.0, 0.0);\n    vec2 param_8 = _6386;\n    vec2 param_9 = _6390;\n    vec2 param_10 = _6402 + vec2(0.0, 1.0);\n    vec2 param_11 = _6386;\n    vec2 param_12 = _6390;\n    vec2 param_13 = _6402 + vec2(1.0);\n    vec3 _6444 = vec3(_6399.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6444), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6444), vec3(_6399.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6463 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6467 = clamp(lod, 0.0, _6463);\n    int _6471 = int(floor(_6467));\n    int param = _6471;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6481 = float(_6471);\n    float _6482 = _6467 - _6481;\n    bool _6484 = _6482 > 0.001000000047497451305389404296875;\n    bool _6491;\n    if (_6484)\n    {\n        _6491 = _6481 < _6463;\n    }\n    else\n    {\n        _6491 = _6484;\n    }\n    if (_6491)\n    {\n        int param_2 = _6471 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6482));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6517 = fa_env_brdf(param, param_1);\n    vec3 _6541 = ((vec3(1.0) - clamp((f0 * _6517.x) + (vec3(f90) * _6517.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6541;\n    float _6547 = max(s.thickness, 0.0);\n    bool _6552 = _6547 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6552)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6547);\n    }\n    bool _6577 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6583;\n    if (_6577)\n    {\n        _6583 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6583 = _6577;\n    }\n    bool _6590;\n    if (!_6583)\n    {\n        _6590 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6590 = _6583;\n    }\n    if (_6590)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6605 = vec4(fa_world_pos, 1.0);\n    float _6610 = dot(fa_mesh_fs_params[28], _6605);\n    vec2 uv0 = vec2(0.5);\n    if (_6610 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6628 = vec2(dot(fa_mesh_fs_params[26], _6605), dot(fa_mesh_fs_params[27], _6605)) / vec2(_6610);\n        float _6636;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6636 = (_6628.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6636 = 0.5 - (_6628.y * 0.5);\n        }\n        uv0 = vec2((_6628.x * 0.5) + 0.5, _6636);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6657 = fa_xm_size(param_2);\n        vec2 _6665 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6657);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6665), 0).w > 0.5)\n        {\n            int _6685 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6708 = abs(dx) > _6685;\n                    bool _6716;\n                    if (!_6708)\n                    {\n                        _6716 = abs(dy) > _6685;\n                    }\n                    else\n                    {\n                        _6716 = _6708;\n                    }\n                    if (_6716)\n                    {\n                        continue;\n                    }\n                    vec4 _6737 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6665 + vec2(float(dx), float(dy)), vec2(0.0), _6657 - vec2(1.0))), 0);\n                    if (_6737.w > 0.5)\n                    {\n                        acc += _6737.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6541 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6552)\n    {\n        vec4 _6785 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6547), 1.0);\n        float _6790 = dot(fa_mesh_fs_params[28], _6785);\n        uv = vec2(0.5);\n        if (_6790 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6807 = vec2(dot(fa_mesh_fs_params[26], _6785), dot(fa_mesh_fs_params[27], _6785)) / vec2(_6790);\n            float _6815;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6815 = (_6807.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6815 = 0.5 - (_6807.y * 0.5);\n            }\n            uv = vec2((_6807.x * 0.5) + 0.5, _6815);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3309 = int(fa_shadows[25].x + 0.5);\n    float _3319 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3324 = _3309 > 0;\n    bool _3333;\n    if (_3324)\n    {\n        int param = _3309 - 1;\n        _3333 = _3319 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3333 = _3324;\n    }\n    if (_3333)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3339 = _3309 > 1;\n        bool _3346;\n        if (_3339)\n        {\n            _3346 = _3319 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3346 = _3339;\n        }\n        if (_3346)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3352 = _3309 > 2;\n        bool _3359;\n        if (_3352)\n        {\n            _3359 = _3319 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3359 = _3352;\n        }\n        if (_3359)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3365 = _3309 > 3;\n        bool _3372;\n        if (_3365)\n        {\n            _3372 = _3319 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3372 = _3365;\n        }\n        if (_3372)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8124 = ivec2(frag) & ivec2(3);\n    int _8127 = _8124.x;\n    int _8130 = _8124.y;\n    int _8131 = _8130 & 1;\n    int _8144 = _8130 >> 1;\n    return (float((4 * ((2 * ((_8127 & 1) ^ _8131)) + _8131)) + ((2 * ((_8127 >> 1) ^ _8144)) + _8144)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8167 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8167)\n    {\n        vec3 param = c;\n        vec3 _8172 = fa_linear_to_srgb(param);\n        c = _8172;\n    }\n    float _8177 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8182;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8182 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8182 = 0.5;\n    }\n    c = floor((c * _8177) + vec3(_8182)) / vec3(_8177);\n    if (_8167)\n    {\n        vec3 param_2 = c;\n        vec3 _8208 = fa_srgb_to_linear(param_2);\n        c = _8208;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10443 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10443 = -_10443;\n    }\n    vec2 param = fa_uv;\n    vec2 _9708 = fa_retro_uv(param);\n    vec3 _9718 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10443, fa_world_tangent, _9708, fa_vertex_color, _9718, gl_FrontFacing);\n    Surface _9726 = fa_standard_surface(param_2);\n    vec3 _10474 = _9726.albedo;\n    float _10475 = _9726.alpha;\n    vec3 _10476 = _9726.normal;\n    float _10477 = _9726.metallic;\n    float _10478 = _9726.roughness;\n    float _10479 = _9726.occlusion;\n    vec3 _10480 = _9726.emission;\n    float _10481 = _9726.clearcoat;\n    float _10482 = _9726.clearcoat_roughness;\n    vec3 _10483 = _9726.sheen_color;\n    float _10484 = _9726.sheen_roughness;\n    float _10485 = _9726.anisotropy;\n    float _10486 = _9726.anisotropy_rotation;\n    float _10487 = _9726.specular;\n    float _10488 = _9726.ior;\n    vec3 _10489 = _9726.specular_color;\n    float _10490 = _9726.transmission;\n    float _10491 = _9726.thickness;\n    vec3 _10492 = _9726.attenuation_color;\n    float _10493 = _9726.attenuation_distance;\n    float _10494 = _9726.hair;\n    float _10495 = _9726.hair_shift;\n    float _10496 = _9726.hair_secondary_shift;\n    vec3 _10497 = _9726.hair_secondary_color;\n    float _10498 = _9726.hair_wrap;\n    vec2 _10499 = _9726.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10443, fa_world_tangent, _9708, fa_vertex_color, _9718, gl_FrontFacing);\n    Surface param_4 = _9726;\n    surface(param_3, param_4);\n    _10474 = param_4.albedo;\n    _10475 = param_4.alpha;\n    _10476 = param_4.normal;\n    _10477 = param_4.metallic;\n    _10478 = param_4.roughness;\n    _10479 = param_4.occlusion;\n    _10480 = param_4.emission;\n    _10481 = param_4.clearcoat;\n    _10482 = param_4.clearcoat_roughness;\n    _10483 = param_4.sheen_color;\n    _10484 = param_4.sheen_roughness;\n    _10485 = param_4.anisotropy;\n    _10486 = param_4.anisotropy_rotation;\n    _10487 = param_4.specular;\n    _10488 = param_4.ior;\n    _10489 = param_4.specular_color;\n    _10490 = param_4.transmission;\n    _10491 = param_4.thickness;\n    _10492 = param_4.attenuation_color;\n    _10493 = param_4.attenuation_distance;\n    _10494 = param_4.hair;\n    _10495 = param_4.hair_shift;\n    _10496 = param_4.hair_secondary_shift;\n    _10497 = param_4.hair_secondary_color;\n    _10498 = param_4.hair_wrap;\n    _10499 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10443;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10474 = param_7;\n    _10476 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10474, _10475, _10476, _10477, _10478, _10479, _10480, _10481, _10482, _10483, _10484, _10485, _10486, _10487, _10488, _10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499);\n        vec3 param_10 = _10443;\n        fa_apply_weather(param_9, param_10);\n        _10474 = param_9.albedo;\n        _10475 = param_9.alpha;\n        _10476 = param_9.normal;\n        _10477 = param_9.metallic;\n        _10478 = param_9.roughness;\n        _10479 = param_9.occlusion;\n        _10480 = param_9.emission;\n        _10481 = param_9.clearcoat;\n        _10482 = param_9.clearcoat_roughness;\n        _10483 = param_9.sheen_color;\n        _10484 = param_9.sheen_roughness;\n        _10485 = param_9.anisotropy;\n        _10486 = param_9.anisotropy_rotation;\n        _10487 = param_9.specular;\n        _10488 = param_9.ior;\n        _10489 = param_9.specular_color;\n        _10490 = param_9.transmission;\n        _10491 = param_9.thickness;\n        _10492 = param_9.attenuation_color;\n        _10493 = param_9.attenuation_distance;\n        _10494 = param_9.hair;\n        _10495 = param_9.hair_shift;\n        _10496 = param_9.hair_secondary_shift;\n        _10497 = param_9.hair_secondary_color;\n        _10498 = param_9.hair_wrap;\n        _10499 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10474;\n    }\n    else\n    {\n        vec3 _9778 = normalize(_10476);\n        float _9785 = clamp(_10477, 0.0, 1.0);\n        float _9789 = clamp(_10478, 0.0500000007450580596923828125, 1.0);\n        float _9793 = _9789 * _9789;\n        float _9797 = _9793 * _9793;\n        float _9802 = max(dot(_9778, _9718), 9.9999997473787516355514526367188e-05);\n        float _9808 = 1.0 - _9785;\n        float _9809 = clamp(_10490, 0.0, 1.0) * _9808;\n        vec3 _9818 = (_10474 * _9808) * (1.0 - _9809);\n        vec3 _9825 = mix(vec3(0.039999999105930328369140625), _10474, vec3(_9785));\n        vec3 f0 = _9825;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _10443, fa_world_tangent, _9708, fa_vertex_color, _9718, gl_FrontFacing);\n        Surface param_12 = Surface(_10474, _10475, _10476, _10477, _10478, _10479, _10480, _10481, _10482, _10483, _10484, _10485, _10486, _10487, _10488, _10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499);\n        vec3 param_13 = _9778;\n        vec3 param_14 = _9718;\n        float param_15 = _9785;\n        float param_16 = _9789;\n        vec3 param_17 = _9825;\n        FaLayers _9841 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _9778;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _9818) * _10479;\n        if (_9841.on)\n        {\n            lit *= _9841.base_scale;\n        }\n        int _9863 = fa_cl_ndir + fa_cl_local;\n        float _9928;\n        for (int ln = 0; ln < _9863; ln++)\n        {\n            int param_19 = ln;\n            int _9876 = fa_cl_light(param_19);\n            int param_20 = _9876;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _9876;\n            vec3 param_22 = fa_world_pos;\n            vec3 param_23 = _10443;\n            LightSample _9892 = fa_light_shadowed(param_21, param_22, param_23);\n            float _9900 = max(dot(_9778, _9892.direction), 0.0);\n            float _9906 = _9892.attenuation * _9892.shadow;\n            vec3 _9911 = normalize(_9892.direction + _9718);\n            float _9916 = max(dot(_9778, _9911), 0.0);\n            float _9921 = max(dot(_9718, _9911), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9841.on)\n                {\n                    _9928 = _9841.f90;\n                }\n                else\n                {\n                    _9928 = 1.0;\n                }\n                int param_24 = _9876;\n                vec3 param_25 = fa_world_pos;\n                vec3 param_26 = _9778;\n                vec3 param_27 = _9718;\n                vec3 param_28 = _9818;\n                vec3 param_29 = f0;\n                float param_30 = _9928;\n                float param_31 = _9789;\n                float param_32 = _9802;\n                float param_33 = _9906;\n                vec3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_9841.on)\n                {\n                    FaLayers param_34 = _9841;\n                    vec3 param_35 = area;\n                    int param_36 = _9876;\n                    vec3 param_37 = _9778;\n                    vec3 param_38 = _9718;\n                    vec3 param_39 = _9892.direction;\n                    float param_40 = _9802;\n                    float param_41 = _9906;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9841.on)\n                {\n                    FaLayers param_42 = _9841;\n                    vec3 param_43 = _9818;\n                    vec3 param_44 = f0;\n                    vec3 param_45 = _9778;\n                    vec3 param_46 = _9718;\n                    vec3 param_47 = _9892.direction;\n                    vec3 param_48 = _9911;\n                    float param_49 = _9900;\n                    float param_50 = _9802;\n                    float param_51 = _9916;\n                    float param_52 = _9921;\n                    float param_53 = _9793;\n                    float param_54 = _9797;\n                    int param_55 = _9876;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _9906));\n                }\n                else\n                {\n                    float _10030 = ((_9916 * _9916) * (_9797 - 1.0)) + 1.0;\n                    int param_56 = _9876;\n                    lit += (((_9818 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9921, 5.0))) * (((_9797 / ((3.1415927410125732421875 * _10030) * _10030)) * (0.5 / max(mix((2.0 * _9900) * _9802, _9900 + _9802, _9793), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9900))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_9900 * _9906));\n                }\n            }\n        }\n        FaLayers param_57 = _9841;\n        vec3 param_58 = _9778;\n        vec3 param_59 = _9718;\n        vec3 param_60 = f0;\n        float param_61 = _9789;\n        float param_62 = _10479;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_9809 > 0.0)\n        {\n            float _10109;\n            if (_9841.on)\n            {\n                _10109 = _9841.f90;\n            }\n            else\n            {\n                _10109 = 1.0;\n            }\n            float _10117;\n            if (_9841.on)\n            {\n                _10117 = _9841.base_scale;\n            }\n            else\n            {\n                _10117 = 1.0;\n            }\n            Surface param_63 = Surface(_10474, _10475, _10476, _10477, _10478, _10479, _10480, _10481, _10482, _10483, _10484, _10485, _10486, _10487, _10488, _10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499);\n            vec3 param_64 = _9778;\n            vec3 param_65 = _9718;\n            float param_66 = _9789;\n            vec3 param_67 = f0;\n            float param_68 = _10109;\n            float param_69 = _10117;\n            float param_70 = _9809;\n            float param_71 = fa_tr_blend;\n            vec3 _10141 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _10141;\n        }\n        result = lit;\n    }\n    vec3 _10148 = result;\n    vec3 _10149 = _10148 + _10480;\n    result = _10149;\n    vec3 param_72 = _10149;\n    vec3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _10158 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10165;\n    if (!_10158)\n    {\n        _10165 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10165 = _10158;\n    }\n    if (_10165)\n    {\n        vec3 _10174 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _10180 = dot(_10174, fa_mesh_fs_params[9].xyz);\n        bool _10184 = fa_mesh_fs_params[9].w > 0.5;\n        float _10185;\n        if (_10184)\n        {\n            _10185 = _10180;\n        }\n        else\n        {\n            _10185 = length(_10174);\n        }\n        float _10197 = _10185 - fa_mesh_fs_params[8].x;\n        if (_10197 > 0.0)\n        {\n            float _10206 = fa_mesh_fs_params[7].w * _10197;\n            float tau = _10206 * _10206;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10222;\n                if (_10184)\n                {\n                    _10222 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10180);\n                }\n                else\n                {\n                    _10222 = fa_mesh_fs_params[0].y;\n                }\n                float _10243 = mix(_10222, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10185, 0.0, 1.0));\n                float _10247 = fa_world_pos.y - _10243;\n                float _10252 = _10243 - fa_mesh_fs_params[8].z;\n                float _10257 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10260 = _10252 <= 0.0;\n                bool _10261 = !_10260;\n                bool _10267;\n                if (_10261)\n                {\n                    _10267 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10267 = _10260;\n                }\n                float _10268;\n                if (_10267)\n                {\n                    _10268 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10268 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10252, 80.0));\n                }\n                bool _10295;\n                if (_10261)\n                {\n                    _10295 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10295 = _10260;\n                }\n                float _10296;\n                if (_10295)\n                {\n                    _10296 = fa_mesh_fs_params[8].y * _10252;\n                }\n                else\n                {\n                    _10296 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10252, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10321 = _10257 <= 0.0;\n                bool _10328;\n                if (!_10321)\n                {\n                    _10328 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10328 = _10321;\n                }\n                float _10329;\n                if (_10328)\n                {\n                    _10329 = fa_mesh_fs_params[8].y * _10257;\n                }\n                else\n                {\n                    _10329 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10257, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10356;\n                if (abs(_10247) < 0.001000000047497451305389404296875)\n                {\n                    _10356 = _10268;\n                }\n                else\n                {\n                    _10356 = (_10329 - _10296) / _10247;\n                }\n                tau += (_10197 * max(_10356, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10185 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10409 = 1.0 - fa_tr_blend;\n        result /= vec3(_10409);\n        _10475 *= _10409;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_74 = result;\n        vec3 _10426 = fa_retro_depth(param_74);\n        result = _10426;\n    }\n    fa_frag_color = vec4(result, _10475);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_340",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_688",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 60,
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
            "inst_name": "_2350",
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
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _343 = int(fa_skin[0].y);\n    if (_343 < 0)\n    {\n        return;\n    }\n    int param = _343;\n    vec4 _352 = fa_pal_texel(param);\n    int _358 = min(int(_352.x), 64);\n    int _362 = int(_352.y);\n    int _367 = max(int(_352.z), 1);\n    int _371 = int(_352.w);\n    int _374 = _371 & 1;\n    int _375 = 1 + _374;\n    int _379 = _375 + ((_371 >> 1) & 1);\n    if (gl_VertexID >= _362)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _418;\n    for (int i = 0; i < _358; i++)\n    {\n        int param_1 = (_343 + 1) + (i >> 1);\n        vec4 _413 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _418 = _413.xy;\n        }\n        else\n        {\n            _418 = _413.zw;\n        }\n        int _436 = ((int(_418.x) * _362) + gl_VertexID) * _379;\n        int param_2 = _436;\n        int param_3 = _367;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _418.y);\n        if (shading)\n        {\n            if (_374 != 0)\n            {\n                int param_4 = _436 + 1;\n                int param_5 = _367;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _418.y);\n            }\n            if ((_371 & 2) != 0)\n            {\n                int param_6 = _436 + _375;\n                int param_7 = _367;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _418.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _495 = tangent;\n    vec3 _497 = _495.xyz + dt;\n    tangent.x = _497.x;\n    tangent.y = _497.y;\n    tangent.z = _497.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _227 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _227) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_227 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _167 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _181;\n    if (!_167)\n    {\n        _181 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _181 = _167;\n    }\n    if (_181)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _90 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_90)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _90;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _529 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _640 = _529.uv;\n    VertexData param_6 = _529;\n    vertex(param_6);\n    _640 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _562 = fa_retro_snap(param_7);\n    vec2 param_8 = _640;\n    vec4 param_9 = _562;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _562;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_82",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_601",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_688",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 60,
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
            "inst_name": "_2350",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _351 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _351;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _351 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _351 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _214 = cross(model[1].xyz, model[2].xyz);\n    float _217 = (dot(model[0].xyz, _214) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_214 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _217, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _217), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _154 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _168;\n    if (!_154)\n    {\n        _168 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _168 = _154;\n    }\n    if (_168)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _77 = fa_mesh_vs_params[11].x > 0.0;\n    bool _85;\n    if (_77)\n    {\n        _85 = p.w > 0.0;\n    }\n    else\n    {\n        _85 = _77;\n    }\n    if (_85)\n    {\n        vec2 _99 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _100 = p;\n        float _103 = p.w;\n        float _114 = p.w;\n        vec2 _115 = (floor(((_100.xy / vec2(_103)) * _99) + vec2(0.5)) / _99) * _114;\n        p.x = _115.x;\n        p.y = _115.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _127;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _127 = uv * p.w;\n    }\n    else\n    {\n        _127 = uv;\n    }\n    return _127;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _445 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _553 = _445.uv;\n    VertexData param_6 = _445;\n    vertex(param_6);\n    _553 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _478 = fa_retro_snap(param_7);\n    vec2 param_8 = _553;\n    vec4 param_9 = _478;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _478;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_skin[0].w);\n    mat4 _510 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _510;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_69",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_496",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_688",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 60,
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
            "inst_name": "_2350",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _469 = int(fa_skin[0].y);\n    if (_469 < 0)\n    {\n        return;\n    }\n    int param = _469;\n    vec4 _478 = fa_pal_texel(param);\n    int _484 = min(int(_478.x), 64);\n    int _488 = int(_478.y);\n    int _493 = max(int(_478.z), 1);\n    int _497 = int(_478.w);\n    int _500 = _497 & 1;\n    int _501 = 1 + _500;\n    int _505 = _501 + ((_497 >> 1) & 1);\n    if (gl_VertexID >= _488)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _544;\n    for (int i = 0; i < _484; i++)\n    {\n        int param_1 = (_469 + 1) + (i >> 1);\n        vec4 _539 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _544 = _539.xy;\n        }\n        else\n        {\n            _544 = _539.zw;\n        }\n        int _562 = ((int(_544.x) * _488) + gl_VertexID) * _505;\n        int param_2 = _562;\n        int param_3 = _493;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _544.y);\n        if (shading)\n        {\n            if (_500 != 0)\n            {\n                int param_4 = _562 + 1;\n                int param_5 = _493;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _544.y);\n            }\n            if ((_497 & 2) != 0)\n            {\n                int param_6 = _562 + _501;\n                int param_7 = _493;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _544.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _621 = tangent;\n    vec3 _623 = _621.xyz + dt;\n    tangent.x = _623.x;\n    tangent.y = _623.y;\n    tangent.z = _623.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _370 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _370;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _370 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _370 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _236 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _236, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _236), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _173 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _187;\n    if (!_173)\n    {\n        _187 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _187 = _173;\n    }\n    if (_187)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _96 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_96)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _96;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _655 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _778 = _655.uv;\n    VertexData param_6 = _655;\n    vertex(param_6);\n    _778 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _688 = fa_retro_snap(param_7);\n    vec2 param_8 = _778;\n    vec4 param_9 = _688;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _688;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_skin[0].w);\n    mat4 _740 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _740;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_88",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_727",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_688",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 60,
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
            "inst_name": "_2350",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _159 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _173;\n    if (!_159)\n    {\n        _173 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _173 = _159;\n    }\n    if (_173)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _77 = fa_mesh_vs_params[11].x > 0.0;\n    bool _85;\n    if (_77)\n    {\n        _85 = p.w > 0.0;\n    }\n    else\n    {\n        _85 = _77;\n    }\n    if (_85)\n    {\n        vec2 _99 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _100 = p;\n        float _103 = p.w;\n        float _114 = p.w;\n        vec2 _115 = (floor(((_100.xy / vec2(_103)) * _99) + vec2(0.5)) / _99) * _114;\n        p.x = _115.x;\n        p.y = _115.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _127;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _127 = uv * p.w;\n    }\n    else\n    {\n        _127 = uv;\n    }\n    return _127;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _301;\n    if (has_prev)\n    {\n        _301 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _301 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _316 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _515 = _316.uv;\n    VertexData param_6 = _316;\n    vertex(param_6);\n    _515 = param_6.uv;\n    mat4 _324 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _331 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _331;\n    vec4 _352 = fa_retro_snap(param_7);\n    vec2 param_8 = _515;\n    vec4 param_9 = _352;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_324 * _331).z;\n    fa_pre_r0 = vec3(_324[0].x, _324[1].x, _324[2].x);\n    fa_pre_r1 = vec3(_324[0].y, _324[1].y, _324[2].y);\n    fa_pre_r2 = vec3(_324[0].z, _324[1].z, _324[2].z);\n    gl_Position = _352;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_301)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _331).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nuniform vec4 fa_mesh_fs_params[60];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _217;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _217 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _217 = uv;\n    }\n    return _217;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _195 = fa_linear_to_srgb(param);\n        c = _195;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _270 = fa_tex_fix(param_2, param_3);\n    vec4 _955 = base_t;\n    _955.x = _270.x;\n    _955.y = _270.y;\n    _955.z = _270.z;\n    base_t = _955;\n    vec4 _285 = (_955 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _898 = i.world_normal;\n    vec2 _921 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _323 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_323 * 2.0) - vec3(1.0);\n        bool _331 = fa_mesh_fs_params[57].w > 0.5;\n        bool _338;\n        if (_331)\n        {\n            _338 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _338 = _331;\n        }\n        if (_338)\n        {\n            _921 = m.xy;\n        }\n        else\n        {\n            vec3 _347 = m;\n            vec2 _349 = _347.xy * fa_mesh_fs_params[6].x;\n            vec3 _963 = _347;\n            _963.x = _349.x;\n            _963.y = _349.y;\n            m = _963;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _963;\n            _898 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _380 = fa_tex_fix(param_12, param_13);\n    vec4 _966 = mrt;\n    _966.x = _380.x;\n    _966.y = _380.y;\n    _966.z = _380.z;\n    mrt = _966;\n    vec4 _412 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _412.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _424 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _456 = fa_tex_fix(param_20, param_21);\n    float _903 = fa_mesh_fs_params[20].x;\n    float _904 = fa_mesh_fs_params[20].y;\n    float _907 = fa_mesh_fs_params[20].z;\n    float _906 = fa_mesh_fs_params[21].w;\n    float _909 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _903 *= _424.y;\n            _904 *= _424.z;\n            _906 *= _412.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _907 *= mrt.x;\n            _909 *= mrt.w;\n        }\n    }\n    return Surface(_285.xyz, _285.w, _898, clamp(fa_mesh_fs_params[5].x * _380.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _380.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_424.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _456), _903, _904, fa_mesh_fs_params[21].xyz, _906, _907, fa_mesh_fs_params[20].w, _909, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _921);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _769 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _769 = -_769;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    vec3 _626 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _641 = normalize(param_3.normal);\n    vec3 _656 = normalize(vec3(dot(fa_pre_r0, _641), dot(fa_pre_r1, _641), dot(fa_pre_r2, _641)));\n    float _668 = _656.z;\n    vec2 e = _656.xy / vec2((abs(_656.x) + abs(_656.y)) + abs(_668));\n    if (_668 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _711 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _718;\n    if (_711)\n    {\n        _718 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _718 = _711;\n    }\n    if (_718)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_69",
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
            "inst_name": "_297",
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
            "inst_name": "_470",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 60,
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
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _357 = int(fa_skin[0].y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    vec4 _366 = fa_pal_texel(param);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (gl_VertexID >= _376)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _432;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        vec4 _427 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _432 = _427.xy;\n        }\n        else\n        {\n            _432 = _427.zw;\n        }\n        int _450 = ((int(_432.x) * _376) + gl_VertexID) * _393;\n        int param_2 = _450;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _432.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _450 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _432.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _450 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _432.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _509 = tangent;\n    vec3 _511 = _509.xyz + dt;\n    tangent.x = _511.x;\n    tangent.y = _511.y;\n    tangent.z = _511.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _242 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _242) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_242 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _182 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _196;\n    if (!_182)\n    {\n        _196 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _196 = _182;\n    }\n    if (_196)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _100 = fa_mesh_vs_params[11].x > 0.0;\n    bool _108;\n    if (_100)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _100;\n    }\n    if (_108)\n    {\n        vec2 _122 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        vec2 _138 = (floor(((_123.xy / vec2(_126)) * _122) + vec2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _150;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _540;\n    if (has_prev)\n    {\n        _540 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _540 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _555 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _769 = _555.uv;\n    VertexData param_6 = _555;\n    vertex(param_6);\n    _769 = param_6.uv;\n    mat4 _563 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _570 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _570;\n    vec4 _591 = fa_retro_snap(param_7);\n    vec2 param_8 = _769;\n    vec4 param_9 = _591;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_563 * _570).z;\n    fa_pre_r0 = vec3(_563[0].x, _563[1].x, _563[2].x);\n    fa_pre_r1 = vec3(_563[0].y, _563[1].y, _563[2].y);\n    fa_pre_r2 = vec3(_563[0].z, _563[1].z, _563[2].z);\n    gl_Position = _591;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_540)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _570).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_354",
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
            "inst_name": "_536",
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
            "inst_name": "_729",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 60,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _365 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _365;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _365 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _365 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _230) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _170 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _184;\n    if (!_170)\n    {\n        _184 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _184 = _170;\n    }\n    if (_184)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _96;\n    if (_88)\n    {\n        _96 = p.w > 0.0;\n    }\n    else\n    {\n        _96 = _88;\n    }\n    if (_96)\n    {\n        vec2 _110 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _111 = p;\n        float _114 = p.w;\n        float _125 = p.w;\n        vec2 _126 = (floor(((_111.xy / vec2(_114)) * _110) + vec2(0.5)) / _110) * _125;\n        p.x = _126.x;\n        p.y = _126.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _138;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _138 = uv * p.w;\n    }\n    else\n    {\n        _138 = uv;\n    }\n    return _138;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _456;\n    if (has_prev)\n    {\n        _456 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _456 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _471 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _678 = _471.uv;\n    VertexData param_6 = _471;\n    vertex(param_6);\n    _678 = param_6.uv;\n    mat4 _479 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _486 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _486;\n    vec4 _507 = fa_retro_snap(param_7);\n    vec2 param_8 = _678;\n    vec4 param_9 = _507;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_479 * _486).z;\n    fa_pre_r0 = vec3(_479[0].x, _479[1].x, _479[2].x);\n    fa_pre_r1 = vec3(_479[0].y, _479[1].y, _479[2].y);\n    fa_pre_r2 = vec3(_479[0].z, _479[1].z, _479[2].z);\n    gl_Position = _507;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_456)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _486).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_skin[0].w);\n    mat4 _634 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _634;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_81",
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
            "inst_name": "_336",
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
            "inst_name": "_452",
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
            "inst_name": "_620",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 60,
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
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _482 = int(fa_skin[0].y);\n    if (_482 < 0)\n    {\n        return;\n    }\n    int param = _482;\n    vec4 _491 = fa_pal_texel(param);\n    int _497 = min(int(_491.x), 64);\n    int _501 = int(_491.y);\n    int _506 = max(int(_491.z), 1);\n    int _510 = int(_491.w);\n    int _513 = _510 & 1;\n    int _514 = 1 + _513;\n    int _518 = _514 + ((_510 >> 1) & 1);\n    if (gl_VertexID >= _501)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _557;\n    for (int i = 0; i < _497; i++)\n    {\n        int param_1 = (_482 + 1) + (i >> 1);\n        vec4 _552 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _557 = _552.xy;\n        }\n        else\n        {\n            _557 = _552.zw;\n        }\n        int _575 = ((int(_557.x) * _501) + gl_VertexID) * _518;\n        int param_2 = _575;\n        int param_3 = _506;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _557.y);\n        if (shading)\n        {\n            if (_513 != 0)\n            {\n                int param_4 = _575 + 1;\n                int param_5 = _506;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _557.y);\n            }\n            if ((_510 & 2) != 0)\n            {\n                int param_6 = _575 + _514;\n                int param_7 = _506;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _557.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _634 = tangent;\n    vec3 _636 = _634.xyz + dt;\n    tangent.x = _636.x;\n    tangent.y = _636.y;\n    tangent.z = _636.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _383 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _383;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _383 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _383 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _188 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _202;\n    if (!_188)\n    {\n        _202 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _202 = _188;\n    }\n    if (_202)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _106 = fa_mesh_vs_params[11].x > 0.0;\n    bool _114;\n    if (_106)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _106;\n    }\n    if (_114)\n    {\n        vec2 _128 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        vec2 _144 = (floor(((_129.xy / vec2(_132)) * _128) + vec2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _156;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _665;\n    if (has_prev)\n    {\n        _665 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _665 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _680 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _902 = _680.uv;\n    VertexData param_6 = _680;\n    vertex(param_6);\n    _902 = param_6.uv;\n    mat4 _688 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _695 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _695;\n    vec4 _716 = fa_retro_snap(param_7);\n    vec2 param_8 = _902;\n    vec4 param_9 = _716;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_688 * _695).z;\n    fa_pre_r0 = vec3(_688[0].x, _688[1].x, _688[2].x);\n    fa_pre_r1 = vec3(_688[0].y, _688[1].y, _688[2].y);\n    fa_pre_r2 = vec3(_688[0].z, _688[1].z, _688[2].z);\n    gl_Position = _716;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_665)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _695).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_skin[0].w);\n    mat4 _862 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _862;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_99",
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
            "inst_name": "_354",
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
            "inst_name": "_661",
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
            "inst_name": "_849",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 60,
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
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _118 = cross(model[1].xyz, model[2].xyz);\n    float _122 = (dot(model[0].xyz, _118) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_118 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _122, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _122), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _57 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _72;\n    if (!_57)\n    {\n        _72 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _72 = _57;\n    }\n    if (_72)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_176",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_202",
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
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _266 = int(fa_skin[0].y);\n    if (_266 < 0)\n    {\n        return;\n    }\n    int param = _266;\n    vec4 _275 = fa_pal_texel(param);\n    int _281 = min(int(_275.x), 64);\n    int _285 = int(_275.y);\n    int _290 = max(int(_275.z), 1);\n    int _294 = int(_275.w);\n    int _297 = _294 & 1;\n    int _298 = 1 + _297;\n    int _302 = _298 + ((_294 >> 1) & 1);\n    if (gl_VertexID >= _285)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _341;\n    for (int i = 0; i < _281; i++)\n    {\n        int param_1 = (_266 + 1) + (i >> 1);\n        vec4 _336 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _341 = _336.xy;\n        }\n        else\n        {\n            _341 = _336.zw;\n        }\n        int _359 = ((int(_341.x) * _285) + gl_VertexID) * _302;\n        int param_2 = _359;\n        int param_3 = _290;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _341.y);\n        if (shading)\n        {\n            if (_297 != 0)\n            {\n                int param_4 = _359 + 1;\n                int param_5 = _290;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _341.y);\n            }\n            if ((_294 & 2) != 0)\n            {\n                int param_6 = _359 + _298;\n                int param_7 = _290;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _341.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _418 = tangent;\n    vec3 _420 = _418.xyz + dt;\n    tangent.x = _420.x;\n    tangent.y = _420.y;\n    tangent.z = _420.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _142 = cross(model[1].xyz, model[2].xyz);\n    float _146 = (dot(model[0].xyz, _142) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_142 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _146, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _146), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _81 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _96;\n    if (!_81)\n    {\n        _96 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _96 = _81;\n    }\n    if (_96)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_200",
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
            "inst_name": "_263",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_442",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _274 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _274;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _274 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _274 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _129 = cross(model[1].xyz, model[2].xyz);\n    float _133 = (dot(model[0].xyz, _129) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_129 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _133, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _133), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _68 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _83;\n    if (!_68)\n    {\n        _83 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _83 = _68;\n    }\n    if (_83)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_skin[0].w);\n    mat4 _373 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _373;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_187",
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
            "inst_name": "_244",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_358",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _293 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _293;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _293 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _293 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _392 = int(fa_skin[0].y);\n    if (_392 < 0)\n    {\n        return;\n    }\n    int param = _392;\n    vec4 _401 = fa_pal_texel(param);\n    int _407 = min(int(_401.x), 64);\n    int _411 = int(_401.y);\n    int _416 = max(int(_401.z), 1);\n    int _420 = int(_401.w);\n    int _423 = _420 & 1;\n    int _424 = 1 + _423;\n    int _428 = _424 + ((_420 >> 1) & 1);\n    if (gl_VertexID >= _411)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _467;\n    for (int i = 0; i < _407; i++)\n    {\n        int param_1 = (_392 + 1) + (i >> 1);\n        vec4 _462 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _411) + gl_VertexID) * _428;\n        int param_2 = _485;\n        int param_3 = _416;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _467.y);\n        if (shading)\n        {\n            if (_423 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _416;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _467.y);\n            }\n            if ((_420 & 2) != 0)\n            {\n                int param_6 = _485 + _424;\n                int param_7 = _416;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _544 = tangent;\n    vec3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _148 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _148) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_148 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _87 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _102;\n    if (!_87)\n    {\n        _102 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _102 = _87;\n    }\n    if (_102)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_skin[0].w);\n    mat4 _583 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _583;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_206",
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
            "inst_name": "_263",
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
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_568",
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
